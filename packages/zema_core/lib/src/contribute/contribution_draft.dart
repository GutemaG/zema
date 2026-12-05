import '../failures.dart';
import '../lyrics/lyrics_models.dart';
import '../lyrics/translation.dart';
import 'contribution.dart';
import 'contribution_rules.dart';
import 'song_slug.dart';

/// The four steps of contributing, in order.
enum DraftStep { lyrics, recording, sync, review }

/// One contribution in progress, saved on the phone as the user works.
///
/// [song] is the lyrics so far; its id is left empty for a new song until
/// [toContribution] proposes one from the title. [starts] has one start per
/// sung line once syncing begins, null for lines not tapped yet.
class ContributionDraft {
  const ContributionDraft({
    this.kind = ContributionKind.newSong,
    this.songId,
    this.baseVersion,
    this.song = const Song(id: '', title: '', sections: []),
    this.recording,
    this.starts = const [],
    this.trackId,
    this.audioPath,
    this.videoTitle,
    this.step = DraftStep.lyrics,
    this.resubmitId,
    this.translations = const [],
    this.translationLanguage,
  });

  /// Reads [json] (see [toJson]). Throws [LyricsFormatFailure] when it is
  /// malformed or from a newer app.
  factory ContributionDraft.fromJson(Object? json) {
    if (json is! Map) {
      throw const LyricsFormatFailure('A draft must be a JSON object');
    }
    final format = json['format'];
    if (format is! int || format > draftFormat) {
      throw LyricsFormatFailure('Unknown draft format $format');
    }
    final starts = json['startsMs'];
    return ContributionDraft(
      kind: ContributionKind.fromWire(json['kind'] as String? ?? ''),
      songId: json['songId'] as String?,
      baseVersion: json['baseVersion'] as int?,
      song: Song.fromJson(json['song']),
      recording: json['recording'] == null
          ? null
          : Recording.fromJson(json['recording']),
      starts: [
        if (starts is List)
          for (final ms in starts)
            ms is int ? Duration(milliseconds: ms) : null,
      ],
      trackId: json['trackId'] as int?,
      audioPath: json['audioPath'] as String?,
      videoTitle: json['videoTitle'] as String?,
      step: DraftStep.values.asNameMap()[json['step']] ?? DraftStep.lyrics,
      resubmitId: json['resubmitId'] as String?,
      translations: [
        for (final t in switch (json['translations']) {
          final List<Object?> list => list,
          _ => [?json['translation']],
        })
          SongTranslation.fromJson(t),
      ],
      translationLanguage:
          json['translationLanguage'] as String? ??
          (json['translation'] as Map?)?['language'] as String?,
    );
  }

  /// Version of [toJson]'s layout.
  static const draftFormat = 1;

  final ContributionKind kind;

  /// The catalog song it changes; null for a new song.
  final String? songId;

  /// The song version a correction started from.
  final int? baseVersion;
  final Song song;
  final Recording? recording;
  final List<Duration?> starts;

  /// The local track the user started from, if any.
  final int? trackId;

  /// Zema's own copy of an audio file shared to it (Telegram), which the
  /// sync editor plays; deleted with the draft.
  final String? audioPath;

  /// The YouTube video's title, shown on S20; not sent.
  final String? videoTitle;
  final DraftStep step;

  /// The contribution a moderator sent back that this draft sends again;
  /// null for a new one.
  final String? resubmitId;

  /// For a [ContributionKind.translation], each language worked on so far:
  /// one draft can translate the song into several.
  final List<SongTranslation> translations;

  /// The language of [translation], the one being shown.
  final String? translationLanguage;

  /// The translation into [translationLanguage] (empty when nothing is
  /// translated into it yet); null without a language.
  SongTranslation? get translation => switch (translationLanguage) {
    null => null,
    final language =>
      translations.where((t) => t.language == language).firstOrNull ??
          SongTranslation(language: language),
  };

  /// The translations with at least one of the song's lines translated.
  List<SongTranslation> get translatedLanguages => [
    for (final t in translations)
      if (t.forSong(song).lines.isNotEmpty) t.forSong(song),
  ];

  /// What sending the translation into [language] would send.
  Contribution translationContribution(String language) =>
      Contribution.translation(
        songId: songId ?? '',
        translation:
            (translations.where((t) => t.language == language).firstOrNull ??
                    SongTranslation(language: language))
                .forSong(song),
      );

  /// The title as shown in lists; empty until typed.
  String get title => song.title.trim();

  /// Whether every sung line has a start.
  bool get synced =>
      starts.isNotEmpty &&
      starts.length == sungLineCount(song) &&
      starts.every((s) => s != null);

  /// What would be sent: a new song gets an id proposed from its title, and
  /// its recording that song id. Timings are included only when [synced].
  Contribution toContribution() {
    final id = switch (kind) {
      ContributionKind.newSong => proposeSongSlug(
        song.title,
        transliteration: song.transliteration,
      ),
      _ => songId ?? '',
    };
    final lyrics = Song(
      id: id,
      title: song.title.trim(),
      transliteration: _blankToNull(song.transliteration),
      artist: _blankToNull(song.artist),
      album: _blankToNull(song.album),
      genre: _blankToNull(song.genre),
      year: song.year,
      sections: song.sections,
      playOrder: song.playOrder,
    );
    final recording = switch (this.recording) {
      null => null,
      final r => Recording(
        id: r.id,
        songId: id,
        source: r.source,
        artist: _blankToNull(r.artist),
        duration: r.duration,
        youtubeId: r.youtubeId,
        fileName: r.fileName,
      ),
    };
    final timing = recording == null || !synced
        ? null
        : SyncTiming(
            recordingId: recording.id,
            starts: [for (final s in starts) s!],
          );
    return switch (kind) {
      ContributionKind.newSong => Contribution.newSong(
        lyrics,
        recording: recording,
        timing: timing,
      ),
      ContributionKind.editLyrics => Contribution.editLyrics(
        songId: id,
        baseVersion: baseVersion ?? 0,
        song: lyrics,
      ),
      ContributionKind.recording => Contribution.recording(
        songId: id,
        recording: recording!,
        timing: timing,
      ),
      ContributionKind.syncTiming => Contribution.syncTiming(
        songId: id,
        timing:
            timing ??
            SyncTiming(recordingId: recording?.id ?? '', starts: const []),
      ),
      ContributionKind.translation => Contribution.translation(
        songId: id,
        translation: (translation ?? const SongTranslation(language: ''))
            .forSong(song),
      ),
    };
  }

  /// The rules the lyrics break (for a new song or a correction); empty for
  /// the other kinds, whose song is the catalog's.
  List<ContributionError> get lyricsErrors => switch (kind) {
    ContributionKind.newSong ||
    ContributionKind.editLyrics => songErrors(toContribution().song!),
    _ => const [],
  };

  ContributionDraft copyWith({
    Song? song,
    Recording? Function()? recording,
    List<Duration?>? starts,
    int? Function()? trackId,
    String? Function()? audioPath,
    String? Function()? videoTitle,
    DraftStep? step,
    SongTranslation? translation,
  }) => ContributionDraft(
    kind: kind,
    songId: songId,
    baseVersion: baseVersion,
    song: song ?? this.song,
    recording: recording == null ? this.recording : recording(),
    starts: starts ?? this.starts,
    trackId: trackId == null ? this.trackId : trackId(),
    audioPath: audioPath == null ? this.audioPath : audioPath(),
    videoTitle: videoTitle == null ? this.videoTitle : videoTitle(),
    step: step ?? this.step,
    resubmitId: resubmitId,
    translations: translation == null
        ? translations
        : [
            for (final t in translations)
              if (t.language != translation.language) t,
            translation,
          ],
    translationLanguage: translation?.language ?? translationLanguage,
  );

  /// This draft without its translations into [languages] (sent): the
  /// language shown moves to one left, if any.
  ContributionDraft withoutTranslations(Set<String> languages) {
    final left = [
      for (final t in translations)
        if (!languages.contains(t.language)) t,
    ];
    return ContributionDraft(
      kind: kind,
      songId: songId,
      baseVersion: baseVersion,
      song: song,
      recording: recording,
      starts: starts,
      trackId: trackId,
      audioPath: audioPath,
      videoTitle: videoTitle,
      step: step,
      resubmitId: resubmitId,
      translations: left,
      translationLanguage: languages.contains(translationLanguage)
          ? left.firstOrNull?.language
          : translationLanguage,
    );
  }

  Map<String, Object?> toJson() => {
    'format': draftFormat,
    'kind': kind.wire,
    'songId': ?songId,
    'baseVersion': ?baseVersion,
    'song': song.toJson(),
    if (recording case final r?) 'recording': r.toJson(),
    if (starts.isNotEmpty)
      'startsMs': [for (final s in starts) s?.inMilliseconds],
    'trackId': ?trackId,
    'audioPath': ?audioPath,
    'videoTitle': ?videoTitle,
    'step': step.name,
    'resubmitId': ?resubmitId,
    if (translations.isNotEmpty)
      'translations': [for (final t in translations) t.toJson()],
    'translationLanguage': ?translationLanguage,
  };

  @override
  bool operator ==(Object other) =>
      other is ContributionDraft &&
      other.kind == kind &&
      other.songId == songId &&
      other.baseVersion == baseVersion &&
      other.song == song &&
      other.recording == recording &&
      _sameStarts(other.starts, starts) &&
      other.trackId == trackId &&
      other.audioPath == audioPath &&
      other.videoTitle == videoTitle &&
      other.step == step &&
      other.resubmitId == resubmitId &&
      _sameTranslations(other.translations, translations) &&
      other.translationLanguage == translationLanguage;

  @override
  int get hashCode => Object.hash(
    kind,
    songId,
    baseVersion,
    song,
    recording,
    Object.hashAll(starts),
    trackId,
    audioPath,
    videoTitle,
    step,
    resubmitId,
    Object.hashAllUnordered(translations),
    translationLanguage,
  );
}

/// A draft sending [submitted] (sent back for changes) again, with what
/// was sent, at the step its kind starts at. [song] and [recording] stand in
/// for what the contribution doesn't carry (the catalog's song for a
/// recording or a timing; the recording a timing is for); [trackId] and
/// [audioPath] are what the user chose when sending it.
ContributionDraft resubmitDraft(
  SubmittedContribution submitted, {
  Song? song,
  Recording? recording,
  int? trackId,
  String? audioPath,
}) {
  final c = submitted.contribution;
  return ContributionDraft(
    kind: c.kind,
    songId: c.songId,
    baseVersion: c.baseVersion,
    song: c.song ?? song ?? const Song(id: '', title: '', sections: []),
    recording: c.recording ?? recording,
    starts: [...?c.timing?.starts],
    translations: [?c.translation],
    translationLanguage: c.translation?.language,
    trackId: trackId,
    audioPath: audioPath,
    step: switch (c.kind) {
      ContributionKind.newSong ||
      ContributionKind.editLyrics => DraftStep.lyrics,
      ContributionKind.recording => DraftStep.recording,
      ContributionKind.syncTiming => DraftStep.sync,
      ContributionKind.translation => DraftStep.lyrics,
    },
    resubmitId: submitted.id,
  );
}

String? _blankToNull(String? text) {
  final trimmed = text?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

bool _sameTranslations(List<SongTranslation> a, List<SongTranslation> b) =>
    a.length == b.length && a.every(b.contains);

bool _sameStarts(List<Duration?> a, List<Duration?> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
