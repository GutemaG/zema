import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zema/app/database/own_copies_dao.dart';
import 'package:zema/app/database/zema_database.dart';
import 'package:zema/app/routes.dart';
import 'package:zema/features/account/application/sign_in.dart';
import 'package:zema/features/contribute/application/drafts.dart';
import 'package:zema/features/contribute/presentation/lyrics_editor_screen.dart';
import 'package:zema/features/library/data/music_file_tags.dart';
import 'package:zema/l10n/generated/app_localizations.dart';
import 'package:zema_core/zema_core.dart';

import 'package:zema/features/lyrics/application/translation_languages.dart';

import '../../helpers/fake_auth.dart';
import '../../helpers/fake_catalog.dart';
import '../../helpers/fake_contribute.dart';
import '../../helpers/fake_contributions.dart';
import '../../helpers/fake_library.dart';
import '../../helpers/fake_music_file_tags.dart';
import '../../helpers/pump_app.dart';

final _l10n = lookupAppLocalizations(const Locale('en'));

/// A verse, then its chorus twice.
const _song = Song(
  id: '',
  title: 'Selam',
  sections: [
    LyricSection(
      id: 'v1',
      kind: SectionKind.verse,
      lines: [
        LyricLine('Verse one', transliteration: 'verse-one'),
        LyricLine('Verse two'),
      ],
    ),
    LyricSection(
      id: 'c1',
      kind: SectionKind.chorus,
      lines: [LyricLine('The chorus')],
    ),
  ],
  playOrder: ['v1', 'c1', 'c1'],
);

const _onPhone = Recording(
  id: 'rec-1',
  songId: '',
  source: RecordingSource.localFile,
  fileName: 'Selam.mp3',
);

void main() {
  group('text', () {
    test('the lyrics as sung, an empty line between parts', () {
      expect(
        lyricsTextOf(_song),
        'Verse one\nVerse two\n\nThe chorus\n\nThe chorus',
      );
    });

    test('a part sung again becomes the chorus; lines keep their Latin '
        'letters', () {
      final song = songWithText(
        _song,
        'Verse one\nNew line\n\nRefrain\n\n'
        'Refrain',
      );
      expect(song.title, 'Selam');
      expect(song.playOrder, ['v1', 'c1', 'c1']);
      expect(song.sections[1].kind, SectionKind.chorus);
      expect(song.sections[0].lines[0].transliteration, 'verse-one');
      expect(song.sections[0].lines[1].transliteration, isNull);
    });
  });

  test('YouTube and Telegram drafts and new recordings keep the steps', () {
    expect(opensInEditor(const ContributionDraft()), isTrue);
    expect(opensInEditor(const ContributionDraft(recording: _onPhone)), isTrue);
    expect(
      opensInEditor(
        const ContributionDraft(
          recording: Recording(
            id: 'r',
            songId: '',
            source: RecordingSource.youtube,
          ),
        ),
      ),
      isFalse,
    );
    expect(
      opensInEditor(
        const ContributionDraft(
          recording: Recording(
            id: 'r',
            songId: '',
            source: RecordingSource.telegram,
          ),
        ),
      ),
      isFalse,
    );
    expect(
      opensInEditor(const ContributionDraft(kind: ContributionKind.recording)),
      isFalse,
    );
  });

  group('editor', () {
    late ZemaDatabase db;
    late FakeSyncPlayer player;
    late FakeContributionRepository contributions;

    setUp(() {
      db = memoryDatabase();
      player = FakeSyncPlayer();
      contributions = FakeContributionRepository();
    });

    Future<int> open(
      WidgetTester tester,
      ContributionDraft draft, {
      bool sync = false,
      FakeMusicFileTags? fileTags,
      FakeCatalogRepository? catalog,
    }) async {
      useScreen(tester, size: const Size(400, 900));
      final id = await db.draftsDao.create(
        draft,
        now: DateTime.utc(2026, 11, 2),
      );
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox());
        await tester.pump(draftSaveDelay * 2);
      });
      await pumpZemaApp(
        tester,
        location: AppRoutes.draft(id, sync: sync),
        auth: FakeAuthRepository(user: testUser),
        database: db,
        googlePicker: FakeGoogleAccountPicker(),
        savedPrefs: {AccountChoiceController.key: true},
        syncPlayer: player,
        contributions: contributions,
        fileTags: fileTags,
        catalog: catalog,
        libraryScanner: FakeLibraryScanner([
          scannedAudio(1, '/music/Selam.mp3', title: 'Selam'),
        ]),
      );
      return id;
    }

    // Plain selects: awaiting a Drift stream hangs in widget tests.
    Future<ContributionDraft?> saved(WidgetTester tester) async {
      await tester.pump(draftSaveDelay * 2);
      final row = (await db.select(db.drafts).get()).singleOrNull;
      return row == null
          ? null
          : ContributionDraft.fromJson(jsonDecode(row.draft));
    }

    testWidgets('typed lyrics are saved and show on this phone', (
      tester,
    ) async {
      final id = await open(
        tester,
        const ContributionDraft(
          song: Song(id: '', title: 'Selam', sections: []),
          recording: _onPhone,
          trackId: 1,
        ),
      );
      await tester.enterText(
        find.byType(TextField),
        'Line one\nLine two\n\nChorus\n\nChorus',
      );
      await tester.pumpAndSettle();
      final draft = (await saved(tester))!;
      expect(draft.song.playOrder, ['v1', 'c1', 'c1']);
      expect(sungLineCount(draft.song), 4);
      final copies = await tester.runAsync(db.ownCopiesDao.all);
      expect(copies!.single.contributionId, localCopyId(id));
    });

    testWidgets('the down arrow plays, then times each line; the up arrow '
        'takes the last time off', (tester) async {
      await open(
        tester,
        const ContributionDraft(
          song: _song,
          recording: _onPhone,
          trackId: 1,
          step: DraftStep.sync,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(_l10n.editorSyncStart), findsOneWidget);

      final down = find.byTooltip(_l10n.editorSyncLine);
      await tester.tap(down);
      await tester.pumpAndSettle();
      expect(player.isPlaying, isTrue);
      expect((await saved(tester))!.starts.whereType<Duration>(), isEmpty);

      player.position = const Duration(seconds: 2);
      await tester.tap(down);
      player.position = const Duration(seconds: 5);
      await tester.tap(down);
      await tester.pumpAndSettle();
      // A moment before each tap: people tap just after a line starts.
      expect((await saved(tester))!.starts, [
        const Duration(milliseconds: 1850),
        const Duration(milliseconds: 4850),
        null,
        null,
      ]);

      await tester.tap(find.byTooltip(_l10n.editorSyncBack));
      await tester.pumpAndSettle();
      expect((await saved(tester))!.starts, [
        const Duration(milliseconds: 1850),
        null,
        null,
        null,
      ]);
    });

    testWidgets('removing or adding a line keeps the other lines\' times', (
      tester,
    ) async {
      Duration s(int seconds) => Duration(seconds: seconds);
      await open(
        tester,
        ContributionDraft(
          song: _song,
          recording: _onPhone,
          trackId: 1,
          starts: [s(1), s(3), s(6), s(9)],
        ),
      );
      await tester.pumpAndSettle();
      final box = find.byType(TextField);
      await tester.enterText(box, 'Verse one\n\nThe chorus\n\nThe chorus');
      expect((await saved(tester))!.starts, [s(1), s(6), s(9)]);

      // Emptied, then typed back: the times come back.
      await tester.enterText(box, '');
      expect((await saved(tester))!.starts, isEmpty);
      await tester.enterText(
        box,
        'Verse one\nVerse two\nNew\n\nThe chorus\n\nThe chorus',
      );
      expect((await saved(tester))!.starts, [s(1), s(3), null, s(6), s(9)]);

      await tester.tap(find.text(_l10n.contributionKindSync));
      await tester.pumpAndSettle();
      expect(find.text('0:09.0'), findsOneWidget);
      final down = find.byTooltip(_l10n.editorSyncLine);
      await tester.tap(down);
      await tester.pumpAndSettle();
      // Past the next line: goes back instead of timing it.
      player.position = s(7);
      await tester.tap(down);
      await tester.pumpAndSettle();
      expect(player.seeks.last, Duration.zero);
      expect((await saved(tester))!.starts[2], isNull);
      player.position = const Duration(milliseconds: 4150);
      await tester.tap(down);
      await tester.pumpAndSettle();
      expect((await saved(tester))!.starts, [s(1), s(3), s(4), s(6), s(9)]);
    });

    testWidgets('− and + move a line; Undo takes the change back; its time '
        'plays from there', (tester) async {
      await open(
        tester,
        const ContributionDraft(
          song: _song,
          recording: _onPhone,
          trackId: 1,
          starts: [Duration(seconds: 1), Duration(seconds: 3), null, null],
          step: DraftStep.sync,
        ),
      );
      await tester.pumpAndSettle();
      final later = find.bySemanticsLabel(_l10n.contributeSyncLater).at(1);
      await tester.tap(later);
      await tester.tap(later);
      await tester.pumpAndSettle();
      expect(
        (await saved(tester))!.starts[1],
        const Duration(milliseconds: 3200),
      );

      await tester.tap(find.text(_l10n.actionUndo));
      await tester.pumpAndSettle();
      expect(
        (await saved(tester))!.starts[1],
        const Duration(seconds: 3),
        reason: 'two quick taps are one change',
      );

      await tester.tap(find.text('0:03.0'));
      await tester.pumpAndSettle();
      expect(player.seeks.last, const Duration(seconds: 2));
      expect(player.isPlaying, isTrue);
    });

    testWidgets('the Info tab is filled in and saves as it is typed', (
      tester,
    ) async {
      await open(
        tester,
        const ContributionDraft(song: _song, recording: _onPhone, trackId: 1),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.songDetailInfoTab));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(
              find.widgetWithText(TextField, _l10n.contributeFieldTitle),
            )
            .controller!
            .text,
        'Selam',
      );
      await tester.enterText(
        find.widgetWithText(TextField, _l10n.contributeFieldArtist),
        'Choir',
      );
      await tester.enterText(
        find.widgetWithText(TextField, _l10n.contributeFieldAlbum),
        'Mezmur',
      );
      await tester.pumpAndSettle();
      final song = (await saved(tester))!.song;
      expect(song.artist, 'Choir');
      expect(song.album, 'Mezmur');
      expect(song.sections, _song.sections, reason: 'lyrics kept');
    });

    testWidgets('Info fills an empty genre and year from the music file, '
        'sends them, and can write the file', (tester) async {
      final files = FakeMusicFileTags(
        files: {
          '/music/Selam.mp3': const FileTags(
            album: 'Sik Alegn',
            genre: 'Mezmur',
            year: '2004-05-01',
            albumArtist: 'Choir',
          ),
        },
      );
      await open(
        tester,
        const ContributionDraft(song: _song, recording: _onPhone, trackId: 1),
        fileTags: files,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.songDetailInfoTab));
      await tester.pumpAndSettle();
      final song = (await saved(tester))!.song;
      expect(song.album, 'Sik Alegn');
      expect(song.genre, 'Mezmur');
      expect(song.year, 2004);
      expect(song.toJson()['year'], 2004);

      await tester.enterText(
        find.widgetWithText(TextField, _l10n.contributeFieldYear),
        '99',
      );
      await tester.pumpAndSettle();
      expect(find.text(_l10n.contributeYearInvalid), findsOneWidget);
      expect((await saved(tester))!.song.year, isNull);

      await tester.ensureVisible(find.text(_l10n.fileTagsSave));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.fileTagsSave));
      await tester.pumpAndSettle();
      final (_, tags) = files.writes.single;
      expect(tags.title, 'Selam');
      expect(tags.genre, 'Mezmur');
      expect(tags.year, '99');
      expect(tags.albumArtist, 'Choir');
    });

    testWidgets('leaving without writing anything deletes the empty draft, '
        'without asking', (tester) async {
      await open(
        tester,
        const ContributionDraft(recording: _onPhone, trackId: 1),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.editorLeaveTitle), findsNothing);
      expect(await saved(tester), isNull);
    });

    testWidgets('leaving after changes asks; Keep keeps the draft, Delete '
        'deletes it', (tester) async {
      await open(
        tester,
        const ContributionDraft(recording: _onPhone, trackId: 1),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Line one');
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.editorLeaveKeep));
      await tester.pumpAndSettle();
      expect(find.byType(LyricsEditorScreen), findsNothing);
      expect(sungLineCount((await saved(tester))!.song), 1);
    });

    testWidgets('Delete draft in the leave dialog deletes it', (tester) async {
      await open(
        tester,
        const ContributionDraft(recording: _onPhone, trackId: 1),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Line one');
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.contributeDraftDelete));
      await tester.pumpAndSettle();
      expect(await saved(tester), isNull);
    });

    const catalogSong = Song(
      id: 'selam',
      title: 'Selam',
      sections: [
        LyricSection(
          id: 'v1',
          kind: SectionKind.verse,
          lines: [LyricLine('Verse one'), LyricLine('Verse two')],
        ),
        LyricSection(
          id: 'c1',
          kind: SectionKind.chorus,
          lines: [LyricLine('The chorus')],
        ),
      ],
      playOrder: ['v1', 'c1', 'c1'],
    );

    Future<void> chooseLanguage(WidgetTester tester, String search) async {
      await tester.tap(find.text(_l10n.translateInto));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, search);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ListTile).last);
      await tester.pumpAndSettle();
    }

    testWidgets('a translation: each line once with a box; Send sends the '
        'translated lines and keeps a copy for the player', (tester) async {
      contributions.songs['selam'] = const SongDocument(song: catalogSong);
      await open(
        tester,
        translationDraft(catalogSong, language: 'en', trackId: 1),
      );
      await tester.pumpAndSettle();
      expect(find.text('The chorus'), findsOneWidget, reason: 'once');
      expect(find.byType(TextField), findsNWidgets(3));

      await tester.tap(find.text(_l10n.reviewSend));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.translateNothingYet), findsOneWidget);
      expect(contributions.sent, isEmpty);

      await tester.enterText(find.byType(TextField).at(1), ' Second ');
      await tester.pumpAndSettle();
      expect(find.text(_l10n.translateProgress(1, 3)), findsOneWidget);
      expect((await saved(tester))!.translation!.of('Verse two'), 'Second');
      await tester.tap(find.text(_l10n.reviewSend));
      await tester.pumpAndSettle();
      expect(
        contributions.sent.single.translation,
        const SongTranslation(language: 'en', lines: {'Verse two': 'Second'}),
      );
      final copy = (await tester.runAsync(db.ownCopiesDao.all))!.single;
      expect(copy.kind, ContributionKind.translation);
      expect(copy.translation?.of('Verse two'), 'Second');
      expect(await saved(tester), isNull);
    });

    testWidgets('switching language keeps each language\'s lines; Send asks '
        'which to send and sends each on its own', (tester) async {
      contributions.songs['selam'] = const SongDocument(song: catalogSong);
      await open(
        tester,
        translationDraft(catalogSong, language: 'en', trackId: 1),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'One');
      await tester.pumpAndSettle();

      await chooseLanguage(tester, 'oromo');
      expect(find.text('One'), findsNothing);
      await tester.enterText(find.byType(TextField).first, 'Tokko');
      await tester.pumpAndSettle();

      await chooseLanguage(tester, 'english');
      expect(find.text('One'), findsOneWidget, reason: 'kept');
      expect(
        (await saved(tester))!.translatedLanguages.map((t) => t.language),
        unorderedEquals(['en', 'om']),
      );

      await tester.tap(find.text(_l10n.reviewSend));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.translateSendTitle), findsOneWidget);
      await tester.tap(find.text('Afaan Oromoo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.reviewSend).last);
      await tester.pumpAndSettle();
      expect(contributions.sent.single.translation!.language, 'en');
      expect(
        (await saved(tester))!.translatedLanguages.single.language,
        'om',
        reason: 'the one not sent stays',
      );
    });

    testWidgets('the language list can be searched, and lists one the '
        'catalog added', (tester) async {
      await open(
        tester,
        translationDraft(catalogSong, language: 'en', trackId: 1),
        catalog: FakeCatalogRepository()
          ..languageList = [
            ...builtInLanguages,
            const TranslationLanguage(
              code: 'gru',
              english: 'Gurage',
              native: 'ጉራጊና',
            ),
          ],
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.translateInto));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'gurage');
      await tester.pumpAndSettle();
      expect(find.text('ጉራጊና'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, 'swah');
      await tester.pumpAndSettle();
      expect(find.text('Kiswahili'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, 'zzz');
      await tester.pumpAndSettle();
      expect(find.text(_l10n.translateLanguageNoMatch), findsOneWidget);
    });

    testWidgets('Send sends it for review and the draft is gone', (
      tester,
    ) async {
      await open(
        tester,
        const ContributionDraft(song: _song, recording: _onPhone, trackId: 1),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.reviewSend));
      await tester.pumpAndSettle();
      expect(contributions.all.single.contribution.song!.title, 'Selam');
      expect(await saved(tester), isNull);
      expect(find.text(_l10n.contributeSubmitSent), findsNothing);
    });
  });
}
