import 'dart:convert';
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zema_core/zema_core.dart';

import 'session.dart';
import 'strings.dart';

/// A file the moderator picked.
typedef PickedFile = ({String name, Uint8List bytes});

/// The file types the Import page reads.
const importAccept = '.csv,.tsv,.xlsx,.json,.lrc,.txt';

/// Asks the moderator for files to import; the site's is the browser's
/// file picker, tests replace it.
final filePickerProvider = Provider<Future<List<PickedFile>> Function()>(
  (_) => throw UnimplementedError('filePickerProvider'),
);

/// Saves a text file for the moderator (name, text).
final downloadProvider = Provider<void Function(String, String)>(
  (_) => throw UnimplementedError('downloadProvider'),
);

/// The template the Import page offers: the columns, and a song whose lyrics
/// show lines, sections and a repeated chorus.
const importTemplate =
    'title,artist,album,genre,year,transliteration,duration,lyrics\r\n'
    'Song title,Artist,Album,Mezmur,2020,Song title in Latin letters,4:05,'
    '"First line\nSecond line\n\nChorus line one\nChorus line two\n\n'
    'Third line\n\nChorus line one\nChorus line two"\r\n';

/// The songs in [file], or why it can't be read.
({List<SongImportRow> rows, String? error}) readPickedFile(PickedFile file) {
  try {
    if (file.name.toLowerCase().endsWith('.xlsx')) {
      final sheets = Excel.decodeBytes(file.bytes).tables.values;
      final sheet = sheets.firstWhere(
        (s) => s.rows.isNotEmpty,
        orElse: () => sheets.first,
      );
      return (
        rows: readImportTable([
          for (final row in sheet.rows) [for (final cell in row) _cell(cell)],
        ]),
        error: null,
      );
    }
    return (
      rows: readImportFile(
        file.name,
        utf8.decode(file.bytes, allowMalformed: true),
      ),
      error: null,
    );
  } on LyricsFormatFailure catch (e) {
    return (rows: const [], error: '${file.name}: ${e.message}');
  } on Object catch (e) {
    return (rows: const [], error: '${file.name}: $e');
  }
}

String _cell(Data? cell) => switch (cell?.value) {
  null => '',
  DoubleCellValue(:final value) when value == value.roundToDouble() =>
    value.toInt().toString(),
  final value => value.toString(),
};

/// Adds songs in bulk from files, after showing what each row will be.
class ImportPage extends ConsumerStatefulWidget {
  const ImportPage({super.key});

  @override
  ConsumerState<ImportPage> createState() => _ImportPageState();
}

class _ImportPageState extends ConsumerState<ImportPage> {
  var _rows = <SongImportRow>[];
  var _errors = <String>[];
  final _results = <SongImportRow, SongImportResult>{};
  var _importing = false;

  Future<void> _choose() async {
    final files = await ref.read(filePickerProvider)();
    if (files.isEmpty || !mounted) return;
    final rows = <SongImportRow>[];
    final errors = <String>[];
    for (final file in files) {
      final read = readPickedFile(file);
      rows.addAll(read.rows);
      if (read.error case final error?) errors.add(error);
    }
    setState(() {
      _rows = rows;
      _errors = errors;
      _results.clear();
    });
  }

  Future<void> _import() async {
    final ready = [
      for (final row in _rows)
        if (row.ready && !_results.containsKey(row)) row,
    ];
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _importing = true);
    try {
      final results = await ref
          .read(moderationRepositoryProvider)
          .importSongs(ready);
      if (!mounted) return;
      setState(() {
        for (final (i, result) in results.indexed) {
          _results[ready[i]] = result;
        }
      });
      int count(ImportOutcome o) => results.where((r) => r.outcome == o).length;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            Strings.imported(
              count(ImportOutcome.created),
              count(ImportOutcome.exists),
              count(ImportOutcome.failed),
            ),
          ),
        ),
      );
    } on ZemaFailure catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(e is NetworkFailure ? Strings.offline : e.message),
        ),
      );
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = TextStyle(color: theme.colorScheme.onSurfaceVariant);
    final error = TextStyle(color: theme.colorScheme.error);
    final ready = _rows.where((r) => r.ready).length;
    final waiting = _rows
        .where((r) => r.ready && !_results.containsKey(r))
        .length;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(Strings.importHint, style: muted),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: _importing ? null : _choose,
              icon: const Icon(Icons.upload_file),
              label: const Text(Strings.chooseFiles),
            ),
            TextButton(
              onPressed: () =>
                  ref.read(downloadProvider)('zema-songs.csv', importTemplate),
              child: const Text(Strings.downloadTemplate),
            ),
            if (_rows.isNotEmpty || _errors.isNotEmpty)
              TextButton(
                onPressed: _importing
                    ? null
                    : () => setState(() {
                        _rows = [];
                        _errors = [];
                        _results.clear();
                      }),
                child: const Text(Strings.clear),
              ),
          ],
        ),
        for (final message in _errors)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(message, style: error),
          ),
        if (_rows.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(Strings.readyCount(ready, _rows.length - ready)),
              ),
              FilledButton(
                onPressed: _importing || waiting == 0 ? null : _import,
                child: Text(
                  _importing
                      ? Strings.importing
                      : Strings.importButton(waiting),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final row in _rows)
            ListTile(
              leading: Text('${row.number}', style: muted),
              title: Text(row.label),
              subtitle: switch (row.song) {
                final song? => Text(
                  [
                    song.song.id,
                    ?song.song.artist,
                    '${song.song.sections.fold(0, (n, s) => n + s.lines.length)} '
                        '${Strings.lyricsLines}',
                    song.timing == null ? Strings.notSynced : Strings.synced,
                  ].join(' · '),
                  style: muted,
                ),
                null => Text(_problem(row), style: error),
              },
              trailing: switch (_results[row]) {
                null => null,
                final result => Chip(
                  label: Text(switch (result.outcome) {
                    ImportOutcome.created => Strings.added,
                    ImportOutcome.exists => Strings.alreadyThere,
                    ImportOutcome.failed =>
                      '${Strings.failed}: ${result.error ?? ''}',
                  }),
                ),
              },
            ),
        ],
      ],
    );
  }
}

String _problem(SongImportRow row) => switch (row.problem) {
  ImportProblem.noTitle => Strings.problemNoTitle,
  ImportProblem.noLyrics => Strings.problemNoLyrics,
  ImportProblem.badId => Strings.problemBadId,
  ImportProblem.badYear => Strings.problemBadYear,
  ImportProblem.badDuration => Strings.problemBadDuration,
  ImportProblem.badTiming => Strings.problemBadTiming,
  ImportProblem.badSong || null =>
    '${Strings.problemBadSong}: ${row.errors.map((e) => e.code).join(', ')}',
};
