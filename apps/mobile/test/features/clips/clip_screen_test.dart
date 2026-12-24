import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zema/app/routes.dart';
import 'package:zema/features/clips/application/clip_controller.dart';
import 'package:zema/l10n/generated/app_localizations.dart';

import '../../helpers/fake_library.dart';
import '../../helpers/pump_app.dart';

final _l10n = lookupAppLocalizations(const Locale('en'));

void main() {
  const s = Duration(seconds: 1);

  Future<void> open(WidgetTester tester) async {
    useScreen(tester, size: const Size(400, 900));
    await pumpZemaApp(
      tester,
      libraryScanner: FakeLibraryScanner([
        scannedAudio(1, '/music/Selam.mp3', title: 'Selam', durationMs: 200000),
      ]),
      overrides: [
        clipLyricsProvider.overrideWith(
          (ref, id) async => (
            texts: ['One', 'Two', 'Three', 'Four'],
            translits: <String?>[null, null, null, null],
            starts: [s * 11, s * 40, s * 90, s * 130],
          ),
        ),
      ],
    );
    unawaited(
      GoRouter.of(tester.element(find.byType(Scaffold).first))
          .push(AppRoutes.clip(1)),
    );
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('− and + move a second, a length chip sets the end, and a line '
      'or the wheels set an exact time', (tester) async {
    await open(tester);
    expect(find.text('0:10'), findsOneWidget);
    expect(find.text('1:10'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(_l10n.clipStartLater));
    await settle(tester);
    expect(find.text('0:11'), findsOneWidget);
    expect(find.text(_l10n.clipLength(59)), findsOneWidget);

    await tester.tap(find.text(_l10n.clipLengthChoice(30)));
    await settle(tester);
    expect(find.text('0:41'), findsOneWidget);

    // The end, after the second line: when the third starts.
    await tester.tap(find.text('0:41'));
    await settle(tester);
    expect(find.text(_l10n.clipEndAfterLine), findsOneWidget);
    await tester.tap(find.text('Two'));
    await settle(tester);
    expect(find.text('1:30'), findsOneWidget);

    // The start, two seconds on with the wheel.
    await tester.tap(find.text('0:11'));
    await settle(tester);
    await tester.drag(find.text('11').last, const Offset(0, -88));
    await settle(tester);
    await tester.tap(find.byType(FilledButton).last);
    await settle(tester);
    expect(find.text('0:13'), findsOneWidget);
    expect(find.text('1:30'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
