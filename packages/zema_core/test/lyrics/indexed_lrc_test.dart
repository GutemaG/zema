import 'package:test/test.dart';
import 'package:zema_core/zema_core.dart';

const _lrc = '''
[ti:ሰላም]
[ar:Zema]
[offset:+250]
[00:01.00][00:05.00]ሃሌ ሉያ
[00:02.00][00:06.00]ሃሌ
[00:03.00]ሰላም ለኪ
''';

void main() {
  test('an index entry and its LRC become song, recording and timing', () {
    final song = importIndexedLrc({
      'id': 'selam',
      'file': 'selam.lrc',
      'transliteration': 'Selam',
      'durationMs': 30000,
    }, _lrc);
    expect(song.song.id, 'selam');
    expect(song.song.title, 'ሰላም');
    expect(song.song.transliteration, 'Selam');
    expect(song.recording!.id, 'selam');
    expect(song.recording!.duration, const Duration(seconds: 30));
    expect(song.recording!.offset, const Duration(milliseconds: -250));
    expect(song.timing!.starts, hasLength(5));
    expect(song.skipped, isEmpty);
  });

  test('its document is the backend get_song shape', () {
    final song = importIndexedLrc({'id': 'selam', 'file': 'x'}, _lrc);
    final doc = song.toDocument();
    expect(doc.keys, ['song', 'recordings', 'timings']);
    expect(doc['song'], song.song.toJson());
    expect(doc['recordings'], [song.recording!.toJson()]);
    expect(doc['timings'], [song.timing!.toJson()]);
  });

  test('an entry without id or file fails', () {
    for (final entry in [
      <String, Object?>{'file': 'x.lrc'},
      <String, Object?>{'id': 'x'},
      <String, Object?>{'id': 1, 'file': 'x.lrc'},
    ]) {
      expect(
        () => importIndexedLrc(entry, _lrc),
        throwsA(isA<LyricsFormatFailure>()),
        reason: '$entry',
      );
    }
  });

  test('LRC without timed lines fails', () {
    expect(
      () => importIndexedLrc({'id': 'x', 'file': 'x'}, '[ti:Nothing]'),
      throwsA(isA<LyricsFormatFailure>()),
    );
  });

  group('importIndexedLyrics', () {
    const plain = 'ሃሌ ሉያ\nሰላም ለኪ\n\nአሜን\n\nሃሌ ሉያ\nሰላም ለኪ\n';

    test('plain lyrics become a song with no recording yet', () {
      final song = importIndexedLyrics({
        'id': 'selam',
        'file': 'selam.txt',
        'title': ' ሰላም ',
        'artist': 'Zema',
        'album': 'One',
        'genre': 'Mezmur',
        'year': 1999,
        'transliteration': 'Selam',
      }, plain);
      expect(song.song.title, 'ሰላም');
      expect(song.song.artist, 'Zema');
      expect(song.song.album, 'One');
      expect(song.song.genre, 'Mezmur');
      expect(song.song.year, 1999);
      expect(song.song.transliteration, 'Selam');
      expect([for (final s in song.song.sections) s.id], ['c1', 'v1']);
      expect(song.song.playOrder, ['c1', 'v1', 'c1']);
      expect(song.recording, isNull);
      expect(song.toDocument()['recordings'], isEmpty);
      expect(song.toDocument()['timings'], isEmpty);
    });

    test('LRC files still sync, and the entry wins over the file', () {
      final song = importIndexedLyrics({
        'id': 'selam',
        'file': 'selam.LRC',
        'artist': 'Other',
        'genre': 'Mezmur',
      }, _lrc);
      expect(song.song.title, 'ሰላም');
      expect(song.song.artist, 'Other');
      expect(song.song.genre, 'Mezmur');
      expect(song.timing!.starts, hasLength(5));
    });

    test('bad entries and empty lyrics fail', () {
      for (final (entry, text) in [
        (<String, Object?>{'id': 'x', 'file': 'x.txt'}, plain),
        (<String, Object?>{'id': 'x', 'file': 'x.txt', 'title': 'X'}, ' \n'),
        (<String, Object?>{'id': 'x', 'file': 'x.txt', 'title': 3}, plain),
        (
          <String, Object?>{
            'id': 'x',
            'file': 'x.txt',
            'title': 'X',
            'year': '1999',
          },
          plain,
        ),
        (<String, Object?>{'file': 'x.txt', 'title': 'X'}, plain),
      ]) {
        expect(
          () => importIndexedLyrics(entry, text),
          throwsA(isA<LyricsFormatFailure>()),
          reason: '$entry',
        );
      }
    });
  });
}
