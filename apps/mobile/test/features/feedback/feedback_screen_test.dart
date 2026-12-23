import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zema/app/crash_log.dart';
import 'package:zema/app/routes.dart';
import 'package:zema/features/feedback/application/feedback_sender.dart';
import 'package:zema/l10n/generated/app_localizations.dart';
import 'package:zema_core/zema_core.dart';

import '../../helpers/fake_catalog.dart';
import '../../helpers/pump_app.dart';

final _l10n = lookupAppLocalizations(const Locale('en'));

/// Settings, with the backend [catalog] (none when null).
Future<void> _pumpSettings(
  WidgetTester tester,
  FakeCatalogRepository? catalog, {
  CrashLog? crashes,
}) async {
  useScreen(tester, size: const Size(400, 900));
  await pumpZemaApp(
    tester,
    catalog: catalog,
    backendConfigured: catalog != null,
    overrides: [
      crashLogProvider.overrideWith((ref) => crashes),
      feedbackAppInfoProvider.overrideWithValue(
        () async => 'Zema 1.0.0 (3) · Android API 35 · en',
      ),
    ],
  );
  await tester.pumpAndSettle();
  GoRouter.of(tester.element(find.byType(Scaffold).first))
      .go(AppRoutes.settings);
  await tester.pumpAndSettle();
}

Future<void> _openForm(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.text(_l10n.settingsFeedback),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(find.text(_l10n.settingsFeedback));
  await tester.pumpAndSettle();
}

Finder get _send => find.widgetWithText(FilledButton, _l10n.feedbackSend);

Future<void> _fill(WidgetTester tester, {String contact = ''}) async {
  await tester.tap(find.text(_l10n.feedbackKindIdea));
  await tester.enterText(
    find.widgetWithText(TextField, _l10n.feedbackMessage),
    '  Please add Oromo search  ',
  );
  if (contact.isNotEmpty) {
    await tester.enterText(
      find.widgetWithText(TextField, _l10n.feedbackContact),
      contact,
    );
  }
  await tester.pump();
}

void main() {
  testWidgets('sends feedback from Settings and goes back', (tester) async {
    final catalog = FakeCatalogRepository();
    await _pumpSettings(tester, catalog);
    await _openForm(tester);

    expect(tester.widget<FilledButton>(_send).onPressed, isNull);
    await _fill(tester, contact: ' me@example.com ');
    await tester.tap(_send);
    await tester.pumpAndSettle();

    expect(catalog.feedback, hasLength(1));
    final sent = catalog.feedback.single;
    expect(sent.kind, FeedbackKind.idea);
    expect(sent.message, 'Please add Oromo search');
    expect(sent.contact, 'me@example.com');
    expect(sent.appInfo, 'Zema 1.0.0 (3) · Android API 35 · en');
    expect(find.text(_l10n.feedbackSent), findsOneWidget);
    expect(find.text(_l10n.feedbackMessage), findsNothing);
  });

  testWidgets('offline, the message stays and a retry reuses its ID', (
    tester,
  ) async {
    final catalog = FakeCatalogRepository()
      ..feedbackFailure = const NetworkFailure('offline');
    await _pumpSettings(tester, catalog);
    await _openForm(tester);
    await _fill(tester);
    await tester.tap(_send);
    await tester.pumpAndSettle();

    expect(find.text(_l10n.feedbackOffline), findsOneWidget);
    expect(find.text('  Please add Oromo search  '), findsOneWidget);

    catalog.feedbackFailure = null;
    await tester.tap(_send);
    await tester.pumpAndSettle();
    expect(catalog.feedback, hasLength(1));
    expect(catalog.feedbackIds, hasLength(2));
    expect(catalog.feedbackIds.toSet(), hasLength(1));
    expect(catalog.feedback.single.contact, isNull);
  });

  testWidgets('past the daily limit it says so', (tester) async {
    final catalog = FakeCatalogRepository()
      ..feedbackFailure = const RateLimitFailure('limit');
    await _pumpSettings(tester, catalog);
    await _openForm(tester);
    await _fill(tester);
    await tester.tap(_send);
    await tester.pumpAndSettle();

    expect(find.text(_l10n.feedbackLimited), findsOneWidget);
    expect(catalog.feedback, isEmpty);
  });

  group('after a crash', () {
    late Directory folder;
    late CrashLog crashes;

    setUp(() {
      folder = Directory.systemTemp.createTempSync('feedback');
      crashes = CrashLog(folder)..record(StateError('x'), null);
    });
    tearDown(() => folder.deleteSync(recursive: true));

    testWidgets('its details go with the feedback, once', (tester) async {
      final catalog = FakeCatalogRepository();
      await _pumpSettings(tester, catalog, crashes: crashes);
      await _openForm(tester);
      await tester.ensureVisible(find.text(_l10n.feedbackCrashShow));
      await tester.tap(find.text(_l10n.feedbackCrashShow));
      await tester.pumpAndSettle();
      expect(find.textContaining('StateError'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      await _fill(tester);
      await tester.ensureVisible(_send);
      await tester.tap(_send);
      await tester.pumpAndSettle();
      expect(
        catalog.feedback.single.message,
        allOf(startsWith('Please add Oromo search'), contains('StateError')),
      );
      expect(crashes.read(), isNull);
    });

    testWidgets('unticked, they stay on the phone', (tester) async {
      final catalog = FakeCatalogRepository();
      await _pumpSettings(tester, catalog, crashes: crashes);
      await _openForm(tester);
      await _fill(tester);
      await tester.ensureVisible(find.text(_l10n.feedbackCrash));
      await tester.tap(find.text(_l10n.feedbackCrash));
      await tester.pump();
      await tester.ensureVisible(_send);
      await tester.tap(_send);
      await tester.pumpAndSettle();
      expect(catalog.feedback.single.message, 'Please add Oromo search');
    });
  });

  test('a long crash is cut to what the backend takes', () {
    expect(withCrash('hi', 'x' * 5000), hasLength(maxFeedbackLength));
    expect(withCrash('hi', null), 'hi');
  });

  testWidgets('a build without a backend has no feedback row', (tester) async {
    await _pumpSettings(tester, null);
    await tester.scrollUntilVisible(
      find.text(_l10n.settingsTerms),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(_l10n.settingsFeedback), findsNothing);
  });
}
