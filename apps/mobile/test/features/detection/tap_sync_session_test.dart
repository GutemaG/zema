import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zema/features/detection/application/detection_providers.dart';
import 'package:zema/features/detection/application/tap_sync_session.dart';
import 'package:zema/features/detection/data/playback_detector.dart';
import 'package:zema/features/detection/data/tap_sync.dart';
import 'package:zema/l10n/generated/app_localizations.dart';
import 'package:zema_core/zema_core.dart';

class _Detector extends NoPlaybackDetector {
  final controller = StreamController<DetectedPlayback>.broadcast();

  @override
  Stream<DetectedPlayback> get events => controller.stream;
}

class _Window extends NoTapSync {
  final shown = <TapSyncView>[];
  var hidden = 0;
  final controller = StreamController<TapSyncEvent>.broadcast();

  @override
  Future<bool> show(TapSyncView view) async {
    shown.add(view);
    return true;
  }

  @override
  Future<void> hide() async => hidden++;

  @override
  Stream<TapSyncEvent> get events => controller.stream;
}

DetectedPlayback _video({
  String title = 'Selam (live)',
  Duration? duration = const Duration(minutes: 4),
  DetectedState state = DetectedState.playing,
  String source = youtubePackage,
}) => DetectedPlayback(
  source: source,
  state: state,
  title: title,
  duration: duration,
);

void main() {
  const minutes4 = Duration(minutes: 4);

  group('the video', () {
    TapSyncStatus of(TapSyncVideo video, DetectedPlayback? p) =>
        video.statusOf(p);

    test('waits until it plays', () {
      final video = TapSyncVideo(title: 'Selam (live)');
      expect(of(video, null), TapSyncStatus.waiting);
      expect(
        of(video, _video(state: DetectedState.paused)),
        TapSyncStatus.waiting,
      );
      expect(of(video, _video()), TapSyncStatus.ready);
    });

    test('a translated title with the same length is it', () {
      final video = TapSyncVideo(title: 'ሰላም', duration: minutes4);
      expect(of(video, _video()), TapSyncStatus.ready);
    });

    test('an ad (same title, another length) waits', () {
      final video = TapSyncVideo(title: 'Selam (live)', duration: minutes4);
      expect(
        of(video, _video(duration: const Duration(seconds: 15))),
        TapSyncStatus.waiting,
      );
    });

    test('another video asks, and once chosen only it counts', () {
      final video = TapSyncVideo(title: 'ሰላም');
      expect(of(video, _video()), TapSyncStatus.otherVideo);
      video.use(_video());
      expect(of(video, _video()), TapSyncStatus.ready);
      expect(
        of(video, _video(title: 'Next video')),
        TapSyncStatus.otherVideo,
        reason: 'even as long as the first',
      );
    });
  });

  group('a session', () {
    late _Detector detector;
    late _Window window;
    late TapSyncSession session;
    late List<Duration?> starts;

    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 20));

    setUp(() async {
      detector = _Detector();
      window = _Window();
      starts = [null, null];
      final container = ProviderContainer(
        overrides: [
          playbackDetectorProvider.overrideWithValue(detector),
          tapSyncProvider.overrideWithValue(window),
        ],
      );
      addTearDown(container.dispose);
      const song = Song(
        id: '',
        title: 'Selam',
        sections: [
          LyricSection(
            id: 'v1',
            kind: SectionKind.verse,
            lines: [LyricLine('One'), LyricLine('Two')],
          ),
        ],
        playOrder: ['v1'],
      );
      session = TapSyncSession(
        container: container,
        video: TapSyncVideo(title: 'Selam (live)', duration: minutes4),
        lines: expandPlayOrder(song).occurrences,
        l10n: lookupAppLocalizations(const Locale('en')),
        starts: () => starts,
        change: (change) => starts = change(starts),
      );
      expect(await session.start(), isTrue);
      await settle();
    });

    test('times each line, undoes, and is done', () async {
      expect(window.shown.last.action, isNull);
      detector.controller.add(_video());
      await settle();
      expect(window.shown.last.action, TapSyncAction.tap);
      expect(window.shown.last.line, 'One');
      expect(window.shown.last.next, 'Two');

      window.controller.add(const TapSyncTapped(Duration(seconds: 3)));
      await settle();
      expect(starts, [const Duration(seconds: 3), null]);
      expect(window.shown.last.line, 'Two');
      expect(window.shown.last.header, '1 / 2');

      window.controller.add(const TapSyncUndo());
      await settle();
      expect(starts, [null, null]);

      window.controller
        ..add(const TapSyncTapped(Duration(seconds: 3)))
        ..add(const TapSyncTapped(Duration(seconds: 6)));
      await settle();
      expect(starts, const [Duration(seconds: 3), Duration(seconds: 6)]);
      expect(window.shown.last.action, TapSyncAction.done);
    });

    test('taps during an ad or another app are not times', () async {
      detector.controller.add(_video(duration: const Duration(seconds: 15)));
      await settle();
      window.controller.add(const TapSyncTapped(Duration(seconds: 3)));
      await settle();
      expect(starts, [null, null]);

      detector.controller.add(_video(source: 'org.telegram.messenger'));
      await settle();
      expect(window.shown.last.action, isNull);
    });

    test('closing it stops it', () async {
      window.controller.add(const TapSyncClosed());
      await settle();
      expect(window.hidden, 1);
      final shown = window.shown.length;
      detector.controller.add(_video());
      await settle();
      expect(window.shown, hasLength(shown));
    });
  });
}
