import 'dart:convert';

import 'package:test/test.dart';
import 'package:zema_core/zema_core.dart';

void main() {
  group('parseCsv', () {
    test('quoted cells keep separators, line breaks and quotes', () {
      expect(parseCsv('a,b\r\n"x, ""y""","1\n2"\n'), [
        ['a', 'b'],
        ['x, "y"', '1\n2'],
      ]);
    });

    test('semicolons and tabs work too', () {
      expect(parseCsv('a;b\n1;2'), [
        ['a', 'b'],
        ['1', '2'],
      ]);
      expect(parseCsv('a\tb\n1\t2'), [
        ['a', 'b'],
        ['1', '2'],
      ]);
    });
  });

  group('readImportFile', () {
    test('a CSV row is a song; lyrics lines may be a written-out \\n', () {
      final rows = readImportFile(
        'songs.csv',
        '﻿Title,Song Title Ignored?,Lyrics,Artist,Year,Genre\n'
            r'ሰላም,,ሃሌ ሉያ\nአሜን\n\nሰላም ለኪ,Zema,1999,Mezmur'
            '\n,,,,,\n',
      );
      final row = rows.single;
      expect(row.ready, isTrue);
      expect(row.newId, isTrue);
      final song = row.song!.song;
      expect(song.title, 'ሰላም');
      expect(song.id, proposeSongSlug('ሰላም'));
      expect(song.artist, 'Zema');
      expect(song.year, 1999);
      expect(song.genre, 'Mezmur');
      expect(song.sections, hasLength(2));
      expect(song.sections.first.lines.map((l) => l.text), ['ሃሌ ሉያ', 'አሜን']);
      expect(row.song!.recording, isNull);
      expect(row.toDocument()['newId'], isTrue);
    });

    test('a given id is kept; a repeated section is the chorus', () {
      final rows = readImportFile(
        'songs.json',
        jsonEncode({
          'songs': [
            {
              'id': 'selam',
              'title': 'Selam',
              'lyrics': ['a', 'b', '', 'c', '', 'a', 'b'],
            },
          ],
        }),
      );
      final song = rows.single.song!.song;
      expect(song.id, 'selam');
      expect(rows.single.newId, isFalse);
      expect(song.playOrder, ['c1', 'v1', 'c1']);
      expect(rows.single.toDocument().containsKey('newId'), isFalse);
    });

    test('LRC is synced, titled by [ti:] or the file name', () {
      const lrc = '[ti:Selam]\n[ar:Zema]\n[00:01.00]a\n[00:03.00]b\n';
      final row = readImportFile('x.lrc', lrc).single;
      expect(row.song!.song.title, 'Selam');
      expect(row.song!.song.artist, 'Zema');
      final recording = row.song!.recording!;
      expect(recording.source, RecordingSource.localFile);
      expect(recording.fileName, 'x.lrc');
      expect(recording.songId, row.song!.song.id);
      expect(row.song!.timing!.starts, hasLength(2));
      expect(
        readImportFile('My song.txt', 'a\nb').single.song!.song.title,
        'My song',
      );
    });

    test('a youtube link or id makes the recording that video', () {
      final rows = readImportFile(
        'songs.json',
        jsonEncode([
          {'title': 'A', 'lyrics': 'a', 'youtubeVideoId': 'hfXmqHrOi4I'},
          {
            'title': 'B',
            'lyrics': '[00:01]b',
            'youtube': 'https://youtu.be/hfXmqHrOi4I?t=3',
          },
          {'title': 'C', 'lyrics': 'c', 'youtube': 'https://example.com/x'},
          {'title': 'D', 'lyrics': 'd', 'youtube': null},
        ]),
      );
      final plain = rows[0].song!;
      expect(plain.recording!.source, RecordingSource.youtube);
      expect(plain.recording!.youtubeId, 'hfXmqHrOi4I');
      expect(plain.recording!.songId, plain.song.id);
      expect(plain.timing, isNull);
      final synced = rows[1].song!;
      expect(synced.recording!.youtubeId, 'hfXmqHrOi4I');
      expect(synced.recording!.fileName, isNull);
      expect(synced.timing!.recordingId, synced.recording!.id);
      expect(rows[2].problem, ImportProblem.badYoutube);
      expect(rows[3].song!.recording, isNull);
    });

    test('each problem is named', () {
      final rows = readImportTable([
        ['title', 'lyrics', 'id', 'year', 'duration', 'youtube'],
        ['', 'a', '', '', '', ''],
        ['T', ' ', '', '', '', ''],
        ['T', 'a', 'Not A Slug', '', '', ''],
        ['T', 'a', '', '99', '', ''],
        ['T', 'a', '', '', 'long', ''],
        ['T', 'a', '', '', '', 'not a video'],
        ['T', '[00:05]a\n[01:30]b', '', '', '1:00', ''],
        ['T' * 300, 'a', '', '', '', ''],
      ]);
      expect(
        [for (final r in rows) r.problem],
        [
          ImportProblem.noTitle,
          ImportProblem.noLyrics,
          ImportProblem.badId,
          ImportProblem.badYear,
          ImportProblem.badDuration,
          ImportProblem.badYoutube,
          isNotNull,
          ImportProblem.badSong,
        ],
      );
      expect(rows.last.errors, [ContributionError.titleTooLong]);
      expect(rows.first.number, 1);
    });

    test('a file it can\'t read fails', () {
      expect(
        () => readImportFile('a.csv', 'title,artist\nx,y'),
        throwsA(isA<LyricsFormatFailure>()),
      );
      expect(
        () => readImportFile('a.json', '{'),
        throwsA(isA<LyricsFormatFailure>()),
      );
      expect(
        () => readImportFile('a.json', '{}'),
        throwsA(isA<LyricsFormatFailure>()),
      );
    });
  });

  test('a backend result reads', () {
    final result = SongImportResult.fromJson({
      'id': 'x',
      'result': 'failed',
      'error': 'title_required',
    });
    expect(result.outcome, ImportOutcome.failed);
    expect(result.error, 'title_required');
    expect(
      SongImportResult.fromJson({'id': 'x', 'result': 'exists'}).outcome,
      ImportOutcome.exists,
    );
    expect(
      SongImportResult.fromJson({'id': 'x', 'result': 'replaced'}).outcome,
      ImportOutcome.replaced,
    );
  });
}
