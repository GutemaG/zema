import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zema/app/not_found_screen.dart';
import 'package:zema/app/routes.dart';
import 'package:zema/features/contribute/data/sync_player.dart';
import 'package:zema/features/lyrics/application/song_video.dart';
import 'package:zema/features/lyrics/application/track_lyrics.dart';
import 'package:zema/features/lyrics/presentation/lyrics_view.dart';
import 'package:zema/features/lyrics/presentation/song_video_screen.dart';
import 'package:zema/l10n/generated/app_localizations.dart';
import 'package:zema_core/zema_core.dart';

import '../../../helpers/fake_catalog.dart';
import '../../../helpers/fake_contribute.dart';
import '../../../helpers/pump_app.dart';

final _l10n = lookupAppLocalizations(const Locale('en'));

const _song = Song(
  id: 'kidus',
  title: 'Kidus',
  artist: 'Choir',
  sections: [
    LyricSection(
      id: 'v1',
      kind: SectionKind.verse,
      lines: [LyricLine('First line'), LyricLine('Second line')],
    ),
  ],
);

Recording _video(String id, {String? youtubeId = 'dQw4w9WgXcQ'}) => Recording(
  id: id,
  songId: 'kidus',
  source: RecordingSource.youtube,
  youtubeId: youtubeId,
);

const _file = Recording(
  id: 'file',
  songId: 'kidus',
  source: RecordingSource.localFile,
  fileName: 'kidus.mp3',
);

SyncTiming _timing(String id) => SyncTiming(
  recordingId: id,
  starts: const [Duration(seconds: 1), Duration(seconds: 5)],
);

class _Catalog extends FakeCatalogRepository {
  _Catalog(this.recordings, this.timings)
    : super(entries: [catalogEntry(_song)]);

  final List<Recording> recordings;
  final List<SyncTiming> timings;

  @override
  Future<SongDocument?> song(String id) async => id == _song.id
      ? SongDocument(song: _song, recordings: recordings, timings: timings)
      : null;
}

/// Lets database work finish, then settles. In small steps: a spinner shows
/// until the recordings and timings are read, and never settles.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
  }
  await tester.pumpAndSettle();
}

Future<void> _openSong(
  WidgetTester tester, {
  required List<Recording> recordings,
  List<SyncTiming> timings = const [],
  FakeVideoPlayer? player,
  Future<bool> Function(Uri url)? openUrl,
  Size size = const Size(400, 860),
  double textScale = 1,
}) async {
  useScreen(tester, size: size, textScale: textScale);
  await pumpZemaApp(
    tester,
    location: AppRoutes.library,
    catalog: _Catalog(recordings, timings),
    syncPlayer: player,
    openUrl: openUrl,
  );
  await _settle(tester);
  GoRouter.of(tester.element(find.byType(Scaffold).first))
      .go(AppRoutes.song('kidus', base: AppRoutes.search));
  await _settle(tester);
}

Future<void> _play(WidgetTester tester) async {
  await tester.tap(find.text(_l10n.songPlayVideo));
  await _settle(tester);
}

LyricsLines _lines(WidgetTester tester) =>
    tester.widget(find.byType(LyricsLines));

void main() {
  test('the timed video comes first, and a bad video ID never', () {
    RecordingInfo info(Recording r, {bool synced = false}) =>
        (recording: r, synced: synced);
    expect(videoToWatch([info(_file, synced: true)]), isNull);
    expect(videoToWatch([info(_video('bad', youtubeId: 'x'))]), isNull);
    expect(videoToWatch([info(_video('none', youtubeId: null))]), isNull);
    expect(videoToWatch([info(_file), info(_video('a'))])?.id, 'a');
    expect(
      videoToWatch([info(_video('a')), info(_video('b'), synced: true)])?.id,
      'b',
    );
  });

  testWidgets('Play video plays it over lyrics that follow it', (tester) async {
    final player = FakeVideoPlayer();
    await _openSong(
      tester,
      recordings: [_file, _video('yt')],
      timings: [_timing('yt')],
      player: player,
    );
    expect(player.loaded, isEmpty);
    await _play(tester);

    expect(player.loaded.single.path, 'dQw4w9WgXcQ');
    expect(player.isPlaying, isTrue);
    expect(find.byKey(FakeVideoPlayer.viewKey), findsOneWidget);
    expect(_lines(tester).synced, isTrue);
    expect(_lines(tester).current, isNull);

    player.position = const Duration(seconds: 6);
    await tester.pumpAndSettle();
    expect(_lines(tester).current, 1);

    await tester.tap(find.text('First line'));
    await tester.pumpAndSettle();
    expect(player.seeks.last, const Duration(seconds: 1));
    expect(_lines(tester).current, 0);
    // Timed already.
    expect(find.text(_l10n.contributeEntrySyncRecording), findsNothing);
  });

  testWidgets("another recording's timing isn't used for the video", (
    tester,
  ) async {
    await _openSong(
      tester,
      recordings: [_file, _video('yt')],
      timings: [_timing('file')],
    );
    await _play(tester);
    expect(_lines(tester).synced, isFalse);
    expect(_lines(tester).onTapLine, isNull);
    // Scrolled by hand, so from the top.
    final list = tester.getTopLeft(find.byType(LyricsLines)).dy;
    expect(tester.getTopLeft(find.text('First line')).dy - list, lessThan(40));
    expect(find.text('Second line'), findsOneWidget);
  });

  testWidgets('leaving the page stops the video', (tester) async {
    final player = FakeVideoPlayer();
    await _openSong(tester, recordings: [_video('yt')], player: player);
    await _play(tester);
    await tester.tap(find.byType(BackButton));
    await _settle(tester);
    expect(find.byType(SongVideoScreen), findsNothing);
    expect(player.disposed, isTrue);
  });

  testWidgets('the video pauses in the background and stays paused', (
    tester,
  ) async {
    final player = FakeVideoPlayer();
    await _openSong(tester, recordings: [_video('yt')], player: player);
    await _play(tester);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    expect(player.isPlaying, isFalse);
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(player.isPlaying, isFalse);
  });

  testWidgets('a dialog takes the video away and pauses it', (tester) async {
    final player = FakeVideoPlayer();
    await _openSong(tester, recordings: [_video('yt')], player: player);
    await _play(tester);
    showDialog<void>(
      context: tester.element(find.byType(LyricsLines)),
      builder: (_) => const AlertDialog(title: Text('Over it')),
    ).ignore();
    await tester.pumpAndSettle();
    expect(find.byKey(FakeVideoPlayer.viewKey), findsNothing);
    expect(player.isPlaying, isFalse);

    Navigator.of(tester.element(find.text('Over it'))).pop();
    await tester.pumpAndSettle();
    expect(find.byKey(FakeVideoPlayer.viewKey), findsOneWidget);
    expect(player.isPlaying, isFalse);
  });

  testWidgets('a video only YouTube may play opens there', (tester) async {
    final opened = <Uri>[];
    await _openSong(
      tester,
      recordings: [_video('yt')],
      player: FakeVideoPlayer()..failure = VideoProblem.notEmbeddable,
      openUrl: (url) async {
        opened.add(url);
        return true;
      },
    );
    await _play(tester);
    expect(find.text(_l10n.contributeVideoNotEmbeddable), findsOneWidget);
    expect(find.text(_l10n.actionTryAgain), findsNothing);
    // The lyrics are still there to read.
    expect(find.text('First line'), findsOneWidget);

    await tester.tap(find.text(_l10n.reviewItemOpenYoutube));
    await tester.pumpAndSettle();
    expect('${opened.single}', 'https://www.youtube.com/watch?v=dQw4w9WgXcQ');
  });

  testWidgets('offline, Try again loads the video again', (tester) async {
    final player = FakeVideoPlayer()..failure = VideoProblem.offline;
    await _openSong(tester, recordings: [_video('yt')], player: player);
    await _play(tester);
    expect(find.text(_l10n.contributeVideoOffline), findsOneWidget);

    player.failure = null;
    await tester.tap(find.text(_l10n.actionTryAgain));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.contributeVideoOffline), findsNothing);
    expect(player.isPlaying, isTrue);
  });

  testWidgets('a slow video that starts after all clears the error', (
    tester,
  ) async {
    final player = FakeVideoPlayer()..failure = VideoProblem.offline;
    await _openSong(tester, recordings: [_video('yt')], player: player);
    await _play(tester);
    expect(find.text(_l10n.contributeVideoOffline), findsOneWidget);
    await player.play();
    await tester.pumpAndSettle();
    expect(find.text(_l10n.contributeVideoOffline), findsNothing);
  });

  testWidgets('the Recordings tab plays a video when tapped', (tester) async {
    final player = FakeVideoPlayer();
    await _openSong(tester, recordings: [_file, _video('yt')], player: player);
    await tester.tap(find.text(_l10n.songDetailRecordingsTab));
    await _settle(tester);
    await tester.tap(find.byIcon(Icons.play_circle_outline));
    await _settle(tester);
    expect(find.byType(SongVideoScreen), findsOneWidget);
    expect(player.isPlaying, isTrue);
  });

  testWidgets('without a video there is no Play video', (tester) async {
    await _openSong(tester, recordings: [_file]);
    expect(find.text(_l10n.songDetailNotOnPhone), findsOneWidget);
    expect(find.text(_l10n.songPlayVideo), findsNothing);
  });

  testWidgets('a recording that is gone shows not found', (tester) async {
    await _openSong(tester, recordings: [_video('yt')]);
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .go(AppRoutes.songVideo('kidus', 'gone'));
    await _settle(tester);
    expect(find.byType(NotFoundScreen), findsOneWidget);
  });

  for (final size in const [Size(360, 640), Size(800, 360)]) {
    testWidgets('fits $size at 1.3× text', (tester) async {
      await _openSong(
        tester,
        recordings: [_video('yt')],
        size: size,
        textScale: 1.3,
        player: FakeVideoPlayer()..failure = VideoProblem.offline,
      );
      await tester.ensureVisible(find.text(_l10n.songPlayVideo));
      await _play(tester);
      expect(tester.takeException(), isNull);
      final video = tester.getSize(find.byKey(FakeVideoPlayer.viewKey));
      expect(video.shortestSide, greaterThanOrEqualTo(200));
    });
  }
}
