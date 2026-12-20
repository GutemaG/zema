import 'dart:convert';

import '../contribute/contribution_rules.dart';
import '../contribute/duration_text.dart';
import '../contribute/paste_lyrics.dart';
import '../contribute/song_slug.dart';
import '../contribute/youtube.dart';
import '../failures.dart';
import '../lyrics/lrc_import.dart';
import '../lyrics/lyrics_models.dart';
import '../lyrics/sync_engine.dart';

/// Why a row of an import file can't be added.
enum ImportProblem {
  /// No `title` column value, and no `[ti:]` in its LRC.
  noTitle,

  /// No lyrics.
  noLyrics,

  /// An `id` that isn't lower-case words joined by hyphens.
  badId,

  /// A `year` that isn't four digits.
  badYear,

  /// A `duration` that isn't m:ss.
  badDuration,

  /// A `youtube` value that isn't a YouTube video link or id.
  badYoutube,

  /// LRC whose time tags don't fit its lines, or start past its `duration`.
  badTiming,

  /// A song the catalog's rules refuse (see [SongImportRow.errors]).
  badSong,
}

/// One song read from an import file: ready to send, or with a [problem].
class SongImportRow {
  const SongImportRow({
    required this.number,
    required this.label,
    this.song,
    this.newId = false,
    this.problem,
    this.errors = const [],
  });

  /// Its row in the file, counting from 1 after the header; 1 for a file
  /// that is one song.
  final int number;

  /// Its title, or what identifies it when it has none.
  final String label;

  /// The song to send; null when there is a [problem].
  final CatalogSong? song;

  /// Whether the importer made up its id (the file gave none): the backend
  /// then looks for the same title and artist, and numbers a taken id.
  final bool newId;

  final ImportProblem? problem;

  /// The catalog's rules the song breaks, when [problem] is
  /// [ImportProblem.badSong].
  final List<ContributionError> errors;

  bool get ready => song != null;

  /// What the backend's `import_songs` takes for it.
  Map<String, Object?> toDocument() => {
    ...song!.toDocument(),
    if (newId) 'newId': true,
  };
}

/// What the backend did with one imported song.
enum ImportOutcome { created, replaced, exists, failed }

class SongImportResult {
  const SongImportResult({required this.id, required this.outcome, this.error});

  factory SongImportResult.fromJson(Map<String, Object?> json) =>
      SongImportResult(
        id: json['id'] as String? ?? '',
        outcome: switch (json['result']) {
          'created' => ImportOutcome.created,
          'replaced' => ImportOutcome.replaced,
          'exists' => ImportOutcome.exists,
          _ => ImportOutcome.failed,
        },
        error: json['error'] as String?,
      );

  /// The song's id in the catalog (for [ImportOutcome.exists], the song
  /// already there).
  final String id;
  final ImportOutcome outcome;

  /// The backend's error code when [outcome] is [ImportOutcome.failed], or
  /// `locked` for a song left as it is because its lyrics are locked.
  final String? error;
}

/// The columns an import file can have, and other names for them.
const importColumns = {
  'title': ['title', 'name', 'song', 'song title'],
  'lyrics': ['lyrics', 'lyric', 'words', 'text'],
  'id': ['id', 'slug'],
  'transliteration': ['transliteration', 'latin', 'romanized'],
  'artist': ['artist', 'singer'],
  'album': ['album'],
  'genre': ['genre'],
  'year': ['year'],
  'duration': ['duration', 'length'],
  'youtube': [
    'youtube',
    'youtube id',
    'youtubeid',
    'youtube video id',
    'youtubevideoid',
    'youtube link',
    'youtube url',
  ],
};

final _columnByName = {
  for (final MapEntry(:key, :value) in importColumns.entries)
    for (final name in value) name: key,
};

final _timeTag = RegExp(
  r'^\s*\[\d{1,3}:\d{2}(?:[.:]\d{1,3})?\]',
  multiLine: true,
);
final _titleTag = RegExp(r'^\s*\[ti:(.*)\]\s*$', multiLine: true);

/// The songs in an import file named [fileName] with [text]: CSV (or TSV),
/// JSON (a list of objects, or `{"songs": [...]}`), or one song's LRC or
/// plain lyrics (titled by `[ti:]` or the file's name). Excel sheets come in
/// as a table through [readImportTable].
///
/// Throws [LyricsFormatFailure] when the file can't be read at all.
List<SongImportRow> readImportFile(String fileName, String text) {
  text = text.replaceFirst('﻿', '');
  final dot = fileName.lastIndexOf('.');
  final extension = dot < 0 ? '' : fileName.substring(dot + 1).toLowerCase();
  final stem = dot < 0 ? fileName : fileName.substring(0, dot);
  return switch (extension) {
    'csv' || 'tsv' => readImportTable(parseCsv(text)),
    'json' => [
      for (final (i, record) in _jsonRecords(text).indexed)
        readImportRecord(i + 1, record),
    ],
    _ => [
      readImportRecord(1, {
        'title': _titleTag.firstMatch(text)?.group(1)?.trim() ?? stem,
        'lyrics': text,
      }, fileName: fileName),
    ],
  };
}

/// The songs in [table], whose first row names the columns (see
/// [importColumns]; case and spacing don't matter, unknown ones are
/// ignored). Empty rows are skipped.
///
/// Throws [LyricsFormatFailure] when there is no `lyrics` column.
List<SongImportRow> readImportTable(List<List<String>> table) {
  if (table.isEmpty) return const [];
  final columns = [
    for (final name in table.first)
      _columnByName[name.trim().toLowerCase().replaceAll(
        RegExp(r'[\s_]+'),
        ' ',
      )],
  ];
  if (!columns.contains('lyrics')) {
    throw const LyricsFormatFailure('The file needs a "lyrics" column');
  }
  return [
    for (final (i, cells) in table.skip(1).indexed)
      if (cells.any((c) => c.trim().isNotEmpty))
        readImportRecord(i + 1, {
          for (final (j, column) in columns.indexed)
            if (column != null && j < cells.length) column: cells[j],
        }),
  ];
}

/// One song from [record] (column name to value, see [importColumns]).
/// Lyrics may separate lines with `\n` written out; a blank line starts a
/// new section. Lyrics with LRC time tags are synced, as a recording of a
/// local file named [fileName] (or after the song). A `youtube` link or id
/// makes the recording that video, synced or not.
SongImportRow readImportRecord(
  int number,
  Map<String, String> record, {
  String? fileName,
}) {
  String? field(String key) => switch (record[key]?.trim()) {
    final value? when value.isNotEmpty => value,
    _ => null,
  };
  final lyrics = (record['lyrics'] ?? '')
      .replaceAll(r'\n', '\n')
      .replaceAll('\r\n', '\n');
  final lrc = _timeTag.hasMatch(lyrics);
  final title =
      field('title') ??
      (lrc ? _titleTag.firstMatch(lyrics)?.group(1)?.trim() : null);
  final label = title ?? field('id') ?? '#$number';
  SongImportRow fail(
    ImportProblem problem, [
    List<ContributionError>? errors,
  ]) => SongImportRow(
    number: number,
    label: label,
    problem: problem,
    errors: errors ?? const [],
  );

  if (title == null || title.isEmpty) return fail(ImportProblem.noTitle);
  if (lyrics.trim().isEmpty) return fail(ImportProblem.noLyrics);
  final transliteration = field('transliteration');
  final givenId = field('id');
  if (givenId != null && !isValidSlug(givenId)) {
    return fail(ImportProblem.badId);
  }
  final id =
      givenId ?? proposeSongSlug(title, transliteration: transliteration);
  final year = switch (field('year')) {
    null => null,
    final text => int.tryParse(text),
  };
  if (field('year') != null && (year == null || !isValidYear(year))) {
    return fail(ImportProblem.badYear);
  }
  final duration = switch (field('duration')) {
    null => null,
    final text => parseDurationText(text),
  };
  if (field('duration') != null && duration == null) {
    return fail(ImportProblem.badDuration);
  }
  final youtubeId = switch (field('youtube')) {
    null => null,
    final text => youtubeVideoId(text),
  };
  if (field('youtube') != null && youtubeId == null) {
    return fail(ImportProblem.badYoutube);
  }

  List<LyricSection> sections;
  List<String> playOrder;
  Recording? recording;
  SyncTiming? timing;
  Song? tagged;
  if (lrc) {
    final LrcImport imported;
    try {
      imported = importLrc(
        lyrics,
        songId: id,
        recordingId: newRecordingId(),
        source: RecordingSource.localFile,
      );
      SyncedLyrics.of(imported.song, imported.timing);
      if (duration != null &&
          imported.timing.starts.any((s) => s >= duration)) {
        return fail(ImportProblem.badTiming);
      }
    } on LyricsFormatFailure {
      return fail(ImportProblem.badTiming);
    }
    tagged = imported.song;
    sections = tagged.sections;
    playOrder = tagged.playOrder;
    final r = imported.recording;
    recording = Recording(
      id: r.id,
      songId: id,
      source: youtubeId == null
          ? RecordingSource.localFile
          : RecordingSource.youtube,
      artist: field('artist') ?? tagged.artist,
      duration: duration,
      offset: r.offset,
      youtubeId: youtubeId,
      fileName: youtubeId == null ? fileName ?? '$id.lrc' : null,
    );
    timing = imported.timing;
  } else {
    final pasted = splitPastedLyrics(lyrics);
    sections = pasted.sections;
    playOrder = pasted.playOrder;
    if (youtubeId != null) {
      recording = Recording(
        id: newRecordingId(),
        songId: id,
        source: RecordingSource.youtube,
        artist: field('artist'),
        duration: duration,
        youtubeId: youtubeId,
      );
    }
  }

  final song = Song(
    id: id,
    title: title,
    transliteration: transliteration,
    artist: field('artist') ?? tagged?.artist,
    album: field('album') ?? tagged?.album,
    genre: field('genre'),
    year: year,
    sections: sections,
    playOrder: playOrder,
  );
  final errors = songErrors(song);
  if (errors.isNotEmpty) return fail(ImportProblem.badSong, errors);
  return SongImportRow(
    number: number,
    label: title,
    song: CatalogSong(song: song, recording: recording, timing: timing),
    newId: givenId == null,
  );
}

List<Map<String, String>> _jsonRecords(String text) {
  final Object? json;
  try {
    json = jsonDecode(text);
  } on FormatException catch (e) {
    throw LyricsFormatFailure('Not JSON: ${e.message}');
  }
  final list = switch (json) {
    final List<Object?> list => list,
    {'songs': final List<Object?> list} => list,
    _ => throw const LyricsFormatFailure('JSON needs a list of songs'),
  };
  return [
    for (final item in list)
      if (item is Map<String, Object?>)
        {
          for (final MapEntry(:key, :value) in item.entries)
            ?_columnByName[key.trim().toLowerCase()]: switch (value) {
              null => '',
              final List<Object?> lines => lines.join('\n'),
              _ => '$value',
            },
        }
      else
        const {},
  ];
}

/// The rows of CSV [text], separated by commas, semicolons or tabs
/// (whichever the first line has most of). Quoted cells may hold
/// separators, line breaks and doubled quotes.
List<List<String>> parseCsv(String text) {
  final firstLine = text.split('\n').first;
  final separator = [',', ';', '\t'].reduce(
    (a, b) =>
        b.allMatches(firstLine).length > a.allMatches(firstLine).length ? b : a,
  );
  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var quoted = false;
  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (quoted) {
      if (c == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          quoted = false;
        }
      } else {
        cell.write(c);
      }
    } else if (c == '"') {
      quoted = true;
    } else if (c == separator) {
      row.add(cell.toString());
      cell.clear();
    } else if (c == '\n' || c == '\r') {
      if (c == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
      row.add(cell.toString());
      cell.clear();
      rows.add(row);
      row = [];
    } else {
      cell.write(c);
    }
  }
  if (cell.isNotEmpty || row.isNotEmpty) {
    row.add(cell.toString());
    rows.add(row);
  }
  return rows;
}
