import 'package:flutter_test/flutter_test.dart';
import 'package:zema/features/contribute/data/sync_player.dart';
import 'package:zema/features/contribute/data/youtube_sync_player.dart';

void main() {
  group('a message from the player', () {
    test('progress', () {
      final at =
          YoutubeEvent.parse('{"e":"at","t":12.345,"d":200.5,"s":1,"r":0.75}')!
              as YoutubeProgress;
      expect(at.position, const Duration(milliseconds: 12345));
      expect(at.duration, const Duration(milliseconds: 200500));
      expect(at.playing, isTrue);
      expect(at.speed, 0.75);
    });

    test('a length of 0 is not known yet; buffering is not playing', () {
      final at =
          YoutubeEvent.parse('{"e":"at","t":0,"d":0,"s":3,"r":1}')!
              as YoutubeProgress;
      expect(at.duration, isNull);
      expect(at.playing, isFalse);
    });

    test('problems by their code', () {
      VideoProblem of(Object code) =>
          (YoutubeEvent.parse('{"e":"error","code":$code}')! as YoutubeProblem)
              .problem;
      expect(of(101), VideoProblem.notEmbeddable);
      expect(of(150), VideoProblem.notEmbeddable);
      expect(of(100), VideoProblem.notFound);
      expect(of(153), VideoProblem.other);
      expect(of('"offline"'), VideoProblem.offline);
    });

    test('anything else is ignored', () {
      for (final m in [
        '',
        'x',
        '[]',
        '{}',
        '{"e":"at","t":-1}',
        '{"e":"at"}',
      ]) {
        expect(YoutubeEvent.parse(m), isNull, reason: m);
      }
    });
  });

  test('the clock runs on between reports, at the speed, to the end', () {
    final at = DateTime(2026);
    final clock = VideoClock(
      playing: true,
      position: const Duration(seconds: 10),
      speed: 0.75,
      at: at,
    );
    final later = at.add(const Duration(seconds: 4));
    expect(clock.positionAt(later), const Duration(seconds: 13));
    expect(
      clock.positionAt(later, duration: const Duration(seconds: 12)),
      const Duration(seconds: 12),
    );
    expect(
      const VideoClock(position: Duration(seconds: 5)).positionAt(later),
      const Duration(seconds: 5),
    );
  });

  test(
    "the page names Zema, keeps YouTube's controls and doesn't autoplay",
    () {
      final page = youtubePlayerPage('dQw4w9WgXcQ');
      expect(page, contains("origin: 'https://com.zemaapp.zema'"));
      expect(page, contains('https://www.youtube-nocookie.com'));
      expect(page, isNot(contains('autoplay')));
      expect(page, isNot(contains('controls')));
    },
  );
}
