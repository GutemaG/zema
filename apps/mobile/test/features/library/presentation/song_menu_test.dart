import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zema/features/library/data/music_file_tags.dart';
import 'package:zema/app/database/own_copies_dao.dart';
import 'package:zema/app/database/zema_database.dart' show ZemaDatabase;
import 'package:zema/app/routes.dart';
import 'package:zema/app/theme/player_backgrounds.dart';
import 'package:zema/app/theme/zema_colors.dart';
import 'package:zema/features/cards/presentation/lyric_card_view.dart';
import 'package:zema/features/clips/application/clip_controller.dart';
import 'package:zema/features/clips/data/clip_encoder.dart';
import 'package:zema/features/library/application/library_access_controller.dart';
import 'package:zema/features/library/presentation/add_to_playlist_sheet.dart';
import 'package:zema/app/lyrics_prefs.dart';
import 'package:zema/features/library/presentation/album_screen.dart';
import 'package:zema/features/library/presentation/artist_screen.dart';
import 'package:zema/features/library/presentation/song_info_screen.dart';
import 'package:zema/features/library/presentation/song_menu.dart';
import 'package:zema/features/library/presentation/widgets/track_row.dart';
import 'package:zema/features/player/data/zema_audio_handler.dart';
import 'package:zema/features/player/presentation/mini_player.dart';
import 'package:zema/features/player/presentation/now_playing_screen.dart';
import 'package:zema/l10n/generated/app_localizations.dart';
import 'package:zema_core/zema_core.dart';

import '../../../helpers/fake_music_file_tags.dart';
import '../../../helpers/fake_library.dart';
import '../../../helpers/fake_player.dart';
import '../../../helpers/pump_app.dart';

final _l10n = lookupAppLocalizations(const Locale('en'));

List<ScannedAudio> _files() => [
  scannedAudio(1, '/m/1.mp3', title: 'Amlak', artist: 'Zerfe', album: 'Vol 1'),
  scannedAudio(2, '/m/2.mp3', title: 'Kidus', artist: 'Mahlet'),
  scannedAudio(3, '/m/3.mp3', title: 'Tselot', artist: 'Zerfe'),
];

class _App {
  _App(this.db, this.handler, this.share);

  final ZemaDatabase db;
  final ZemaAudioHandler handler;
  final FakeAudioShareService share;

  List<String> queue() => [for (final t in handler.snapshot.queue) t.title];
}

/// Opens Library → Tracks.
Future<_App> _pump(
  WidgetTester tester, {
  Brightness phoneBrightness = Brightness.dark,
  List<Override> overrides = const [],
  MusicFileTags? fileTags,
}) async {
  useScreen(tester, size: const Size(360, 900));
  final app = _App(
    memoryDatabase(),
    fakeAudioHandler(),
    FakeAudioShareService(),
  );
  await pumpZemaApp(
    tester,
    location: AppRoutes.library,
    libraryScanner: FakeLibraryScanner(_files()),
    database: app.db,
    shareService: app.share,
    audioHandler: app.handler,
    phoneBrightness: phoneBrightness,
    savedPrefs: {LibraryAccessController.explainedKey: true},
    overrides: overrides,
    fileTags: fileTags,
  );
  return app;
}

Future<void> _openMenu(WidgetTester tester, String title) async {
  await tester.tap(find.byTooltip(_l10n.songMenu(title)).first);
  await tester.pumpAndSettle();
}

Future<void> _choose(WidgetTester tester, String title, String item) async {
  await _openMenu(tester, title);
  final menu = find.byType(SongMenu);
  final target = find.descendant(of: menu, matching: find.text(item));
  await tester.scrollUntilVisible(
    target,
    100,
    scrollable: find
        .descendant(of: menu, matching: find.byType(Scrollable))
        .first,
  );
  await tester.tap(target);
  await tester.pumpAndSettle();
}

/// Opens Now Playing from the mini player showing [title].
Future<void> _openPlayer(WidgetTester tester, String title) async {
  await tester.tap(
    find.descendant(of: find.byType(MiniPlayer), matching: find.text(title)),
  );
  await tester.pumpAndSettle();
}

List<String> _rowTitles(WidgetTester tester) => [
  for (final row in tester.widgetList<TrackRow>(find.byType(TrackRow)))
    row.track.title,
];

void main() {
  group('Song menu', () {
    testWidgets('offers every action', (tester) async {
      await _pump(tester);

      await _openMenu(tester, 'Amlak');

      expect(find.byType(SongMenu), findsOneWidget);
      for (final item in [
        _l10n.songPlayNext,
        _l10n.songAddToQueue,
        _l10n.songAddToPlaylist,
        _l10n.songFavorite,
        _l10n.songInfoTitle,
        _l10n.songMatchLyrics,
        _l10n.songGoToAlbum,
        _l10n.songGoToArtist,
        _l10n.songShare,
      ]) {
        expect(find.text(item), findsOneWidget, reason: item);
      }
      expect(find.text(_l10n.songHide), findsNothing);
      // Not linked, so nothing to unlink or change.
      expect(find.text(_l10n.songUnlinkLyrics), findsNothing);
      expect(find.text(_l10n.songChangeLyrics), findsNothing);
    });

    testWidgets(
      'Share clip and card show for lyrics saved on this phone, not yet '
      'approved',
      (tester) async {
        final app = await _pump(
          tester,
          overrides: [
            clipEncoderProvider.overrideWithValue(AndroidClipEncoder()),
          ],
        );
        final tracks = (await tester.runAsync(app.db.libraryDao.allTracks))!;
        await tester.runAsync(
          () => app.db.ownCopiesDao.add(
            OwnCopy(
              contributionId: localCopyId(1),
              kind: ContributionKind.newSong,
              song: const Song(
                id: '',
                title: 'Amlak',
                sections: [
                  LyricSection(
                    id: 'v1',
                    kind: SectionKind.verse,
                    lines: [LyricLine('Line one')],
                  ),
                ],
                playOrder: ['v1'],
              ),
              trackId: tracks.firstWhere((t) => t.title == 'Amlak').id,
              submittedAt: DateTime.utc(2026, 11, 27),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await _openMenu(tester, 'Amlak');
        expect(find.text(_l10n.songShareClip), findsOneWidget);
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        await _openMenu(tester, 'Kidus');
        expect(find.text(_l10n.songShareClip), findsNothing);
        expect(find.text(_l10n.songShareCard), findsNothing);
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        // The card has those lyrics, the file's artist, and no web address:
        // the song isn't in the catalog.
        await _openMenu(tester, 'Amlak');
        await tester.ensureVisible(find.text(_l10n.songShareCard));
        await tester.pumpAndSettle();
        await tester.tap(find.text(_l10n.songShareCard));
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 50));
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
        }
        final card = tester.widget<LyricCardView>(find.byType(LyricCardView));
        expect(card.lines, ['Line one']);
        expect((card.title, card.artist), ('Amlak', 'Zerfe'));
        expect(card.songId, isNull);
      },
    );

    testWidgets('Play next and Add to queue, with a snackbar', (tester) async {
      final app = await _pump(tester);
      await tester.tap(find.text('Amlak'));
      await tester.pumpAndSettle();
      expect(app.queue(), ['Amlak', 'Kidus', 'Tselot']);

      await _choose(tester, 'Tselot', _l10n.songPlayNext);
      expect(app.queue(), ['Amlak', 'Tselot', 'Kidus', 'Tselot']);
      expect(find.text(_l10n.songPlayingNext('Tselot')), findsNothing);

      await _choose(tester, 'Amlak', _l10n.songAddToQueue);
      expect(app.queue(), ['Amlak', 'Tselot', 'Kidus', 'Tselot', 'Amlak']);
      expect(find.text(_l10n.songAddedToQueue('Amlak')), findsNothing);
      expect(app.handler.snapshot.current?.title, 'Amlak');
    });

    testWidgets('Add to queue with nothing playing shows the mini player', (
      tester,
    ) async {
      final app = await _pump(tester);

      await _choose(tester, 'Kidus', _l10n.songAddToQueue);

      expect(app.queue(), ['Kidus']);
      expect(app.handler.snapshot.playing, isFalse);
      expect(find.byTooltip(_l10n.playerPlay), findsOneWidget);
    });

    testWidgets('favorite updates the menu and the Favorites tab', (
      tester,
    ) async {
      await _pump(tester);

      await _choose(tester, 'Kidus', _l10n.songFavorite);
      expect(find.text(_l10n.songFavorited('Kidus')), findsNothing);
      // Let the snackbar time out so it doesn't cover Now Playing's buttons.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await _openMenu(tester, 'Kidus');
      expect(find.text(_l10n.songUnfavorite), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text(_l10n.libraryTabFavorites));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.libraryTabFavorites));
      await tester.pumpAndSettle();
      expect(_rowTitles(tester), ['Kidus']);

      // Unfavoriting from the tab updates it.
      await _choose(tester, 'Kidus', _l10n.songUnfavorite);
      expect(find.text(_l10n.favoritesEmptyTitle), findsOneWidget);
    });

    testWidgets('Delete, once confirmed, deletes the file; the song leaves '
        'the library and the queue', (tester) async {
      final files = FakeMusicFileTags();
      final app = await _pump(tester, fileTags: files);
      await tester.tap(find.text('Kidus'));
      await tester.pumpAndSettle();

      await _choose(tester, 'Kidus', _l10n.songDelete);
      expect(find.text(_l10n.songDeleteMessage('Kidus')), findsOneWidget);
      await tester.tap(find.text(_l10n.actionCancel));
      await tester.pumpAndSettle();
      expect(files.deleted, isEmpty);

      await _choose(tester, 'Kidus', _l10n.songDelete);
      await tester.tap(find.text(_l10n.songDelete).last);
      await tester.pumpAndSettle();
      expect(files.deleted, hasLength(1));
      expect(_rowTitles(tester), ['Amlak', 'Tselot']);
      expect(app.queue(), ['Amlak', 'Tselot']);
      expect(app.handler.snapshot.current?.title, 'Tselot');
    });

    testWidgets('Delete says so when the file could not be deleted', (
      tester,
    ) async {
      final files = FakeMusicFileTags()..deleteAnswer = FileDelete.failed;
      await _pump(tester, fileTags: files);
      await _choose(tester, 'Kidus', _l10n.songDelete);
      await tester.tap(find.text(_l10n.songDelete).last);
      await tester.pumpAndSettle();
      expect(find.text(_l10n.songDeleteFailed), findsOneWidget);
      expect(_rowTitles(tester), ['Amlak', 'Kidus', 'Tselot']);
    });

    testWidgets('Share hands the song to the share sheet', (tester) async {
      final app = await _pump(tester);

      await _choose(tester, 'Amlak', _l10n.songShare);
      expect([for (final t in app.share.shared) t.title], ['Amlak']);

      app.share.fails = true;
      await _choose(tester, 'Amlak', _l10n.songShare);
      expect(find.text(_l10n.songShareFailed), findsOneWidget);
    });

    testWidgets('Go to album and Go to artist open S12a and S13a', (
      tester,
    ) async {
      await _pump(tester);

      await _choose(tester, 'Amlak', _l10n.songGoToAlbum);
      expect(find.byType(AlbumScreen), findsOneWidget);
      expect(find.text('Vol 1'), findsOneWidget);

      await _choose(tester, 'Amlak', _l10n.songGoToArtist);
      expect(find.byType(ArtistScreen), findsOneWidget);
      expect(find.text('Zerfe'), findsWidgets);
    });

    testWidgets('from Now Playing, Go to album closes the player', (
      tester,
    ) async {
      await _pump(tester);
      await tester.tap(find.text('Amlak'));
      await tester.pumpAndSettle();
      await _openPlayer(tester, 'Amlak');

      await _choose(tester, 'Amlak', _l10n.songGoToAlbum);

      expect(find.byType(NowPlayingScreen), findsNothing);
      expect(find.byType(AlbumScreen), findsOneWidget);
    });
    testWidgets('from Now Playing: text size and background, kept', (
      tester,
    ) async {
      await _pump(tester, phoneBrightness: Brightness.light);
      await tester.tap(find.text('Amlak'));
      await tester.pumpAndSettle();
      await _openPlayer(tester, 'Amlak');
      await _openMenu(tester, 'Amlak');

      for (final heading in [
        _l10n.songDetailLyricsTab,
        _l10n.playerMenuBackground,
        _l10n.playerMenuMore,
      ]) {
        expect(find.text(heading), findsOneWidget, reason: heading);
      }
      await tester.tap(find.byTooltip(_l10n.lyricsTextLarger));
      await tester.pump();
      await tester.tap(find.byTooltip(_l10n.lyricsTextLarger));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel(_l10n.playerBackgroundColor(2)));
      await tester.pumpAndSettle();

      final prefs = await savedPreferences();
      expect(prefs.getDouble(LyricsDisplayController.scaleKey), 1.2);
      expect(
        prefs.getString(LyricsDisplayController.backgroundKey),
        PlayerBackground.values[2].name,
      );
      final player = find.byType(NowPlayingScreen);
      expect(
        find.descendant(
          of: player,
          matching: find.byWidgetPredicate(
            (w) =>
                w is DecoratedBox &&
                w.decoration is BoxDecoration &&
                (w.decoration as BoxDecoration).gradient ==
                    PlayerBackground.values[2].gradient,
          ),
        ),
        findsOneWidget,
      );
      // Over a gradient the player is all white, even with the phone light.
      final header = tester.element(
        find.descendant(of: player, matching: find.text('Amlak')).first,
      );
      expect(header.zemaColors.text, PlayerBackground.values[2].palette!.text);
      expect(header.zemaColors.faint, isNot(ZemaColors.navy.faint));
    });

    testWidgets('from Now Playing, Edit song info opens its page', (
      tester,
    ) async {
      await _pump(tester);
      await tester.tap(find.text('Amlak'));
      await tester.pumpAndSettle();
      await _openPlayer(tester, 'Amlak');

      await _choose(tester, 'Amlak', _l10n.songInfoTitle);

      expect(find.byType(SongInfoScreen), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Amlak'), findsOneWidget);
    });
  });

  group('Add to playlist sheet', () {
    testWidgets('checkmarks show membership; a tap adds or removes', (
      tester,
    ) async {
      final app = await _pump(tester);
      final ids = {
        for (final t in (await tester.runAsync(app.db.libraryDao.allTracks))!)
          t.title: t.id,
      };
      final kidase = await app.db.collectionsDao.createPlaylist('Kidase');
      await app.db.collectionsDao.createPlaylist('Timket');
      await app.db.collectionsDao.addToPlaylist(kidase, [ids['Amlak']!]);
      await tester.pumpAndSettle();

      await _choose(tester, 'Amlak', _l10n.songAddToPlaylist);
      expect(find.byType(AddToPlaylistSheet), findsOneWidget);
      expect(find.text(_l10n.playlistNew), findsOneWidget);
      bool checked(String name) => tester
          .widget<CheckboxListTile>(
            find.ancestor(
              of: find.text(name),
              matching: find.byType(CheckboxListTile),
            ),
          )
          .value!;
      expect(checked('Kidase'), isTrue);
      expect(checked('Timket'), isFalse);

      await tester.tap(find.text('Timket'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kidase'));
      await tester.pumpAndSettle();

      expect(find.byType(AddToPlaylistSheet), findsOneWidget);
      expect(checked('Kidase'), isFalse);
      expect(checked('Timket'), isTrue);
    });

    testWidgets('New playlist creates it with the song in it', (tester) async {
      final app = await _pump(tester);

      await _choose(tester, 'Kidus', _l10n.songAddToPlaylist);
      await tester.tap(find.text(_l10n.playlistNew));
      await tester.pumpAndSettle();
      await tester.enterText(
        find
            .descendant(
              of: find.byType(AlertDialog),
              matching: find.byType(TextField),
            )
            .first,
        'Timket',
      );
      await tester.pump();
      await tester.tap(find.text(_l10n.actionCreate));
      await tester.pumpAndSettle();

      expect(find.byType(AddToPlaylistSheet), findsOneWidget);
      expect(
        tester
            .widget<CheckboxListTile>(
              find.ancestor(
                of: find.text('Timket'),
                matching: find.byType(CheckboxListTile),
              ),
            )
            .value,
        isTrue,
      );
      final playlists = await tester.runAsync(
        () => app.db.collectionsDao.watchPlaylists().first,
      );
      expect(playlists!.single.trackIds, hasLength(1));
    });
  });

  testWidgets('menu and sheet fit at 1.3× on a small phone, light and dark', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      final app = await _pump(tester, phoneBrightness: brightness);
      useScreen(tester, size: const Size(320, 640), textScale: 1.3);
      await app.db.collectionsDao.createPlaylist('ቅዳሴ የሰንበት መዝሙሮች ለጥምቀት በዓል');
      await tester.pumpAndSettle();

      await _openMenu(tester, 'Amlak');
      expect(tester.takeException(), isNull, reason: '$brightness menu');
      await tester.tap(find.text(_l10n.songAddToPlaylist));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$brightness sheet');
      await tester.pumpWidget(const SizedBox());
    }
  });
}
