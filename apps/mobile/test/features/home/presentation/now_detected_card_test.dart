import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zema/app/database/zema_database.dart';
import 'package:zema/features/account/application/account_providers.dart';
import 'package:zema/features/contribute/application/contribution_starts.dart';
import 'package:zema/features/lyrics/application/track_lyrics.dart';
import 'package:zema/features/detection/application/detected_song.dart';
import 'package:zema/features/detection/application/detection_providers.dart';
import 'package:zema/features/detection/application/lyrics_overlay_sync.dart';
import 'package:zema/features/detection/data/lyrics_overlay.dart';
import 'package:zema/features/detection/data/playback_detector.dart';
import 'package:zema/features/detection/presentation/detected_lyrics_screen.dart';
import 'package:zema/features/home/presentation/widgets/floating_lyrics_off_card.dart';
import 'package:zema/features/home/presentation/widgets/now_detected_card.dart';
import 'package:zema/features/library/application/library_access_controller.dart';
import 'package:zema_core/zema_core.dart';

import '../../../helpers/fake_library.dart';
import '../../../helpers/pump_app.dart';

class _Overlay extends NoLyricsOverlay {
  final opened = <String>[];

  @override
  Future<bool> canShow() async => true;

  final openedLyrics = <String>[];

  @override
  Future<bool> showOpen(OverlayContent content) async {
    openedLyrics.add(content.key);
    return true;
  }

  @override
  Future<bool> openApp(String package) async {
    opened.add(package);
    return true;
  }
}

class _NoAccess extends NoPlaybackDetector {
  @override
  Future<bool> enabled() async => true;
}

CatalogEntry _entry(String id, String title) => CatalogEntry(
  id: id,
  title: title,
  artist: 'Choir',
  synced: true,
  version: 1,
  approvedAt: DateTime.utc(2026, 10, 1),
);

final _playback = DetectedPlayback(
  source: 'com.google.android.youtube',
  state: DetectedState.paused,
  title: 'ሰላም ለዚህ ቤት | Official',
  duration: const Duration(minutes: 4),
  position: const Duration(minutes: 1),
  positionUpdatedAt: clock.now(),
);

Future<void> _pumpHome(
  WidgetTester tester,
  List<Override> overrides, {
  ZemaDatabase? database,
}) => pumpZemaApp(
  tester,
  database: database,
  libraryScanner: FakeLibraryScanner([scannedAudio(1, '/m/1.mp3')]),
  savedPrefs: {LibraryAccessController.explainedKey: true},
  overrides: overrides,
);

void main() {
  testWidgets('a matched song floats on tap and opens its lyrics', (
    tester,
  ) async {
    final overlay = _Overlay();
    useScreen(tester, size: const Size(400, 1000));
    final match = DetectedMatch(
      _playback,
      song: _entry('selam', 'ሰላም ለዚህ ቤት'),
      how: DetectedHow.title,
    );
    await _pumpHome(tester, [
      otherAppsSupportedProvider.overrideWithValue(true),
      lyricsOverlayProvider.overrideWithValue(overlay),
      detectedSongProvider.overrideWithValue(match),
      detectedLyricsProvider.overrideWith(
        (ref, id) async => DetectedLyrics(
          song: Song(id: id, title: 'ሰላም ለዚህ ቤት', sections: const []),
          lines: const [OverlayLine('ሰላም', at: Duration.zero)],
          sung: const [],
        ),
      ),
    ]);

    expect(find.byType(NowDetectedCard), findsOneWidget);
    expect(find.text('Now detected'), findsOneWidget);
    expect(find.text('YouTube'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(NowDetectedCard),
        matching: find.text('ሰላም ለዚህ ቤት'),
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<LinearProgressIndicator>(
            find.descendant(
              of: find.byType(NowDetectedCard),
              matching: find.byType(LinearProgressIndicator),
            ),
          )
          .value,
      0.25,
    );

    await tester.tap(find.text('Show floating lyrics'));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(NowDetectedCard)),
    );
    expect(container.read(overlayChoicesProvider)[match.key], isTrue);
    // The lyrics float over YouTube, not over Zema: it goes back there.
    expect(overlay.opened, ['com.google.android.youtube']);
    expect(overlay.openedLyrics, [match.key]);

    await tester.tap(find.text('Open lyrics'));
    await tester.pumpAndSettle();
    expect(find.byType(DetectedLyricsScreen), findsOneWidget);
    expect(find.text('Following YouTube'), findsOneWidget);
  });

  testWidgets('a song without lyrics says so, and starts a contribution', (
    tester,
  ) async {
    useScreen(tester, size: const Size(400, 1000));
    final db = memoryDatabase();
    await _pumpHome(tester, [
      detectedSongProvider.overrideWithValue(DetectedUnknown(_playback)),
    ], database: db);

    expect(find.text("Zema doesn't have lyrics for this yet."), findsOneWidget);
    expect(find.text('Find the song'), findsOneWidget);
    await tester.tap(find.text('Add lyrics'));
    await tester.pumpAndSettle();
    final draft = ContributionDraft.fromJson(
      jsonDecode((await db.select(db.drafts).get()).single.draft),
    );
    expect(draft.title, _playback.title);
    expect(draft.recording?.source, RecordingSource.youtube);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a missing permission is said once, until Not now', (
    tester,
  ) async {
    useScreen(tester, size: const Size(400, 1000));
    await _pumpHome(tester, [
      otherAppsSupportedProvider.overrideWithValue(true),
      playbackDetectorProvider.overrideWithValue(_NoAccess()),
      lyricsOverlayProvider.overrideWithValue(_Overlay()),
    ]);
    expect(find.text('Floating lyrics are off'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.text('Floating lyrics are off'), findsNothing);
    expect(
      (await savedPreferences()).getBool(FloatingLyricsOffDismissed.key),
      isTrue,
    );
  });

  testWidgets('an unsure song asks, and Yes remembers it', (tester) async {
    useScreen(tester, size: const Size(400, 1000));
    final unsure = DetectedUnsure(
      _playback,
      candidates: [_entry('selam', 'ሰላም ለዚህ ቤት')],
    );
    final db = memoryDatabase();
    await _pumpHome(tester, [
      detectedSongProvider.overrideWithValue(unsure),
    ], database: db);

    expect(find.text('Is this ሰላም ለዚህ ቤት?'), findsOneWidget);
    expect(find.text('Open lyrics'), findsNothing);
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();
    final rows = (await tester.runAsync(
      () => db.detectedMatchesDao.watchAll().first,
    ))!;
    expect(rows.single.songId, 'selam');
  });

  testWidgets('a wrong match can be changed, and the change is remembered', (
    tester,
  ) async {
    useScreen(tester, size: const Size(400, 1000));
    final wrong = DetectedMatch(
      _playback,
      song: _entry('selam-2', 'ሰላም'),
      how: DetectedHow.remembered,
    );
    final db = memoryDatabase();
    await _pumpHome(tester, [
      detectedSongProvider.overrideWithValue(wrong),
      detectedCandidatesProvider.overrideWith(
        (ref, _) => [_entry('selam', 'ሰላም ለዚህ ቤት'), _entry('selam-2', 'ሰላም')],
      ),
    ], database: db);

    final button = find.text('Wrong song?', skipOffstage: false);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Which song is playing?'), findsOneWidget);
    await tester.tap(find.widgetWithText(ListTile, 'ሰላም ለዚህ ቤት').first);
    await tester.pumpAndSettle();
    final rows = (await tester.runAsync(
      () => db.detectedMatchesDao.watchAll().first,
    ))!;
    expect(rows.single.songId, 'selam');
  });

  testWidgets('a video marked not a mezmur can still get its song', (
    tester,
  ) async {
    useScreen(tester, size: const Size(400, 1000));
    await _pumpHome(tester, [
      detectedSongProvider.overrideWithValue(DetectedNotMezmur(_playback)),
    ]);
    expect(find.text('Wrong song?', skipOffstage: false), findsOneWidget);
  });

  testWidgets('a video stopped when the user left YouTube still opens and '
      'floats', (tester) async {
    useScreen(tester, size: const Size(400, 1000));
    final match = DetectedMatch(
      _playback,
      song: _entry('selam', 'ሰላም ለዚህ ቤት'),
      how: DetectedHow.title,
    );
    await _pumpHome(tester, [
      otherAppsSupportedProvider.overrideWithValue(true),
      lyricsOverlayProvider.overrideWithValue(_Overlay()),
      detectedSongProvider.overrideWithValue(null),
      homeDetectedSongProvider.overrideWithValue(match),
      detectedLyricsProvider.overrideWith((ref, id) async {
        final song = Song(
          id: id,
          title: 'ሰላም ለዚህ ቤት',
          sections: const [
            LyricSection(
              id: 'v1',
              kind: SectionKind.verse,
              lines: [LyricLine('ሰላም ይሁን')],
            ),
          ],
        );
        return DetectedLyrics(
          song: song,
          lines: const [OverlayLine('ሰላም ይሁን')],
          sung: expandPlayOrder(song).occurrences,
        );
      }),
    ]);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(NowDetectedCard)),
    );
    expect(container.read(overlayContentProvider), isNull);

    await tester.tap(find.text('Show floating lyrics'));
    await tester.pumpAndSettle();
    expect(
      container.read(overlayContentProvider),
      isA<OverlaySheet>().having((s) => s.key, 'key', match.key),
    );

    await tester.tap(find.text('Open lyrics'));
    await tester.pumpAndSettle();
    expect(find.byType(DetectedLyricsScreen), findsOneWidget);
    expect(find.text('ሰላም ይሁን'), findsOneWidget);
  });

  testWidgets('Sync lyrics times the song\'s YouTube video without asking '
      'for its link', (tester) async {
    useScreen(tester, size: const Size(400, 1000));
    final db = memoryDatabase();
    final match = DetectedMatch(
      _playback,
      song: _entry('selam', 'ሰላም ለዚህ ቤት'),
      how: DetectedHow.title,
    );
    const video = Recording(
      id: 'r1',
      songId: 'selam',
      source: RecordingSource.youtube,
      youtubeId: 'dQw4w9WgXcQ',
    );
    await _pumpHome(tester, [
      accountsAvailableProvider.overrideWithValue(true),
      catalogEntryProvider.overrideWith((ref, id) => match.song),
      songRecordingsInfoProvider.overrideWith(
        (ref, id) async => [(recording: video, synced: false)],
      ),
      detectedSongProvider.overrideWithValue(match),
      detectedLyricsProvider.overrideWith(
        (ref, id) async => DetectedLyrics(
          song: Song(id: id, title: 'ሰላም ለዚህ ቤት', sections: const []),
          lines: const [OverlayLine('ሰላም')],
          sung: const [],
        ),
      ),
    ], database: db);

    await tester.ensureVisible(find.text('Sync lyrics'));
    await tester.tap(find.text('Sync lyrics'));
    await tester.pumpAndSettle();
    final draft = ContributionDraft.fromJson(
      jsonDecode((await db.select(db.drafts).get()).single.draft),
    );
    expect(draft.kind, ContributionKind.syncTiming);
    expect(draft.step, DraftStep.sync);
    expect(draft.recording?.youtubeId, 'dQw4w9WgXcQ');
    expect(draft.videoTitle, _playback.title);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
