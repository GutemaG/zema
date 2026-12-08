import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zema/app/database/zema_database.dart';
import 'package:zema/app/routes.dart';
import 'package:zema/features/account/application/sign_in.dart';
import 'package:zema/features/contribute/application/drafts.dart';
import 'package:zema/l10n/generated/app_localizations.dart';
import 'package:zema_core/zema_core.dart';

import '../../helpers/fake_auth.dart';
import '../../helpers/fake_catalog.dart';
import '../../helpers/fake_contribute.dart';
import '../../helpers/fake_contributions.dart';
import '../../helpers/fake_library.dart';
import '../../helpers/pump_app.dart';

final _l10n = lookupAppLocalizations(const Locale('en'));

Contribution _newSong(String title) => Contribution.newSong(
  Song(
    id: title.toLowerCase(),
    title: title,
    sections: const [
      LyricSection(
        id: 'v1',
        kind: SectionKind.verse,
        lines: [LyricLine('One')],
      ),
    ],
    playOrder: const ['v1'],
  ),
);

const _trusted = Standing(
  level: ContributorLevel.trusted,
  points: 80,
  accepted: 9,
);

void main() {
  late ZemaDatabase db;
  late FakeContributionRepository contributions;
  late FakeCatalogRepository catalog;

  setUp(() {
    db = memoryDatabase();
    contributions = FakeContributionRepository();
    catalog = FakeCatalogRepository(entries: const []);
  });

  Future<void> open(WidgetTester tester, String location) async {
    useScreen(tester, size: const Size(400, 1000));
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(draftSaveDelay * 2);
    });
    await pumpZemaApp(
      tester,
      location: location,
      auth: FakeAuthRepository(user: testUser),
      database: db,
      googlePicker: FakeGoogleAccountPicker(),
      savedPrefs: {AccountChoiceController.key: true},
      syncPlayer: FakeSyncPlayer(),
      contributions: contributions,
      catalog: catalog,
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('a waiting contribution says when it goes live, and why a '
      'reviewer has it after an objection', (tester) async {
    contributions.wait = const Duration(days: 3);
    final id = await contributions.submit(_newSong('Selam'));
    await open(tester, AppRoutes.myContributions);
    expect(find.textContaining('Goes live '), findsOneWidget);

    contributions
      ..userId = 'someone-trusted'
      ..standingValue = _trusted;
    await contributions.object(id, 'The chorus is missing');
    contributions
      ..userId = testUser.id
      ..standingValue = const Standing(level: ContributorLevel.newcomer);
    await tester.pumpWidget(const SizedBox());
    await open(tester, AppRoutes.myContributions);
    expect(find.text(_l10n.myContributionsReviewerObjection), findsOneWidget);
    expect(find.textContaining('Goes live '), findsNothing);
  });

  testWidgets('a Trusted user\'s contribution is live at once, and they can '
      'undo it', (tester) async {
    contributions
      ..standingValue = _trusted
      ..clock = DateTime.now().toUtc();
    await contributions.submit(_newSong('Selam'));
    await open(tester, AppRoutes.myContributions);
    await tap(tester, find.text(_l10n.myContributionsApproved));
    expect(find.text('Selam'), findsOneWidget);

    await tap(tester, find.text(_l10n.myContributionsUndo));
    expect(find.text(_l10n.myContributionsUndoTitle), findsOneWidget);
    await tap(
      tester,
      find.widgetWithText(FilledButton, _l10n.myContributionsUndo),
    );
    expect(contributions.undone, hasLength(1));
    await tap(tester, find.text(_l10n.myContributionsUndone));
    expect(find.text('Selam'), findsOneWidget);
    expect(find.text(_l10n.myContributionsUndo), findsNothing);
  });

  testWidgets('a New user can\'t undo a live contribution', (tester) async {
    contributions.standingValue = _trusted;
    await contributions.submit(_newSong('Selam'));
    contributions.standingValue = const Standing(
      level: ContributorLevel.newcomer,
    );
    await open(tester, AppRoutes.myContributions);
    await tap(tester, find.text(_l10n.myContributionsApproved));
    expect(find.text('Selam'), findsOneWidget);
    expect(find.text(_l10n.myContributionsUndo), findsNothing);
  });

  testWidgets('Profile shows the points; the points screen the level, what '
      'is left for Trusted, and why each came', (tester) async {
    contributions
      ..standingValue = const Standing(
        level: ContributorLevel.newcomer,
        points: 32,
        accepted: 2,
        decided: 3,
      )
      ..pointsList = [
        PointsEntry(
          points: 10,
          reason: PointsReason.newLyrics,
          createdAt: DateTime.utc(2026, 12, 1),
        ),
        PointsEntry(
          points: -5,
          reason: PointsReason.report,
          createdAt: DateTime.utc(2026, 12, 2),
        ),
      ];
    await open(tester, AppRoutes.profile);
    expect(find.text('32'), findsOneWidget);
    expect(find.text(_l10n.reviewWaitingTitle), findsNothing);

    await tap(tester, find.text(_l10n.pointsTitle));
    expect(find.text(_l10n.profileLevelNew), findsOneWidget);
    expect(find.text(_l10n.profilePoints(32)), findsOneWidget);
    expect(find.text(_l10n.profileToTrustedPoints(18)), findsOneWidget);
    expect(find.text(_l10n.profileToTrustedAccepted(3)), findsOneWidget);
    expect(find.text(_l10n.pointsNewLyrics), findsOneWidget);
    expect(find.text('+10'), findsOneWidget);
    expect(find.text(_l10n.pointsReport), findsOneWidget);
    expect(find.text('-5'), findsOneWidget);
  });

  testWidgets('a Trusted user objects to a waiting contribution', (
    tester,
  ) async {
    contributions
      ..userId = 'someone-new'
      ..wait = const Duration(days: 3);
    final id = await contributions.submit(_newSong('Selam'));
    contributions
      ..userId = testUser.id
      ..standingValue = _trusted;
    await open(tester, AppRoutes.profile);
    await tap(tester, find.text(_l10n.reviewWaitingTitle));
    expect(find.text('Selam'), findsOneWidget);

    await tap(tester, find.text('Selam'));
    expect(find.text('One'), findsOneWidget, reason: 'its lines');
    await tap(tester, find.text(_l10n.reviewObject));
    await tester.enterText(find.byType(TextField), 'Wrong song');
    await tester.pump();
    await tap(tester, find.widgetWithText(FilledButton, _l10n.reviewObject));
    expect(contributions.objections, [(id, 'Wrong song')]);
    expect(find.text(_l10n.reviewObjected), findsOneWidget);
    expect(find.text(_l10n.reviewWaitingEmpty), findsOneWidget);
  });

  testWidgets('Contribute lists wanted songs', (tester) async {
    catalog.wantedList = const [
      WantedSong(
        songId: 'selam',
        title: 'Selam',
        artist: 'Abebe',
        need: WantedNeed.resync,
        partKey: 'sync:selam-rec',
      ),
    ];
    await open(tester, AppRoutes.contribute);
    expect(find.text(_l10n.wantedTitle.toUpperCase()), findsOneWidget);
    expect(find.text('Selam'), findsOneWidget);
    expect(find.text('Abebe · ${_l10n.wantedResync}'), findsOneWidget);
    expect(catalog.wantedLanguages.last, 'en');
  });
}
