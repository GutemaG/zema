import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zema/app/links.dart';
import 'package:zema/app/not_found_screen.dart';
import 'package:zema/app/routes.dart';
import 'package:zema/features/cards/application/lyric_card.dart';
import 'package:zema/features/cards/presentation/lyric_card_screen.dart';
import 'package:zema/features/cards/presentation/lyric_card_view.dart';
import 'package:zema/features/clips/application/clip_controller.dart';
import 'package:zema/features/clips/data/clip_encoder.dart';
import 'package:zema/l10n/generated/app_localizations.dart';
import 'package:zema_core/zema_core.dart';

import '../../helpers/fake_catalog.dart';
import '../../helpers/pump_app.dart';

final _l10n = lookupAppLocalizations(const Locale('en'));

const _song = Song(
  id: 'kebur-kebur',
  title: 'ክቡር ክቡር',
  artist: 'Addisu Worku',
  sections: [
    LyricSection(
      id: 'v1',
      kind: SectionKind.verse,
      lines: [LyricLine('ብዙ ሃያላን ነበሩ'), LyricLine('በአምላኬ ላይ የተኩራሩ')],
    ),
    LyricSection(
      id: 'c1',
      kind: SectionKind.chorus,
      lines: [
        LyricLine('ክቡር ክቡር ሃያል ክቡር'),
        LyricLine('አምላካችን እግዚአብሔር'),
        LyricLine('አምላካችን እግዚአብሔር'),
        LyricLine('ለዘለዓለም የምትኖር'),
      ],
    ),
  ],
  playOrder: ['c1', 'v1', 'c1'],
);

class _Catalog extends FakeCatalogRepository {
  _Catalog() : super(entries: [catalogEntry(_song)]);

  @override
  Future<SongDocument?> song(String id) async => id == _song.id
      ? const SongDocument(song: _song, recordings: [], timings: [])
      : null;
}

class _Encoder extends UnsupportedClipEncoder {
  final shared = <({int bytes, String text})>[];
  final saved = <String>[];
  var fails = false;

  @override
  Future<bool> share(String path, {required String text}) async {
    if (fails) return false;
    shared.add((bytes: File(path).lengthSync(), text: text));
    return true;
  }

  @override
  Future<bool> saveToGallery(String path, {required String name}) async {
    if (fails) return false;
    saved.add(name);
    return true;
  }
}

/// Settles in small steps: a spinner shows until the song is read.
Future<void> _steps(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
  }
  await tester.pumpAndSettle();
}

Future<_Encoder> _open(
  WidgetTester tester, {
  String id = 'kebur-kebur',
  DateTime? today,
  Size size = const Size(400, 860),
  double textScale = 1,
}) async {
  useScreen(tester, size: size, textScale: textScale);
  final encoder = _Encoder();
  final folder = Directory.systemTemp.createTempSync('cards');
  addTearDown(() => folder.deleteSync(recursive: true));
  await pumpZemaApp(
    tester,
    location: AppRoutes.library,
    catalog: _Catalog(),
    overrides: [
      clipEncoderProvider.overrideWithValue(encoder),
      clipFolderProvider.overrideWith((ref) async => folder),
      cardTodayProvider.overrideWithValue(today ?? DateTime(2027, 1, 5)),
    ],
  );
  await _steps(tester);
  GoRouter.of(tester.element(find.byType(Scaffold).first))
      .go(AppRoutes.card(id));
  await _steps(tester);
  return encoder;
}

LyricCardView _card(WidgetTester tester) =>
    tester.widget(find.byType(LyricCardView));

void main() {
  test('each line can be chosen once, in the order sung', () {
    expect(cardLines(_song), [
      'ክቡር ክቡር ሃያል ክቡር',
      'አምላካችን እግዚአብሔር',
      'ለዘለዓለም የምትኖር',
      'ብዙ ሃያላን ነበሩ',
      'በአምላኬ ላይ የተኩራሩ',
    ]);
  });

  test('a card holds four lines', () {
    expect(toggleCardLine({0, 1}, 1), {0});
    expect(toggleCardLine({0, 1}, 4), {0, 1, 4});
    expect(toggleCardLine({0, 1, 2, 3}, 4), {0, 1, 2, 3});
  });

  test('the greeting is offered around Genna only', () {
    expect(isGennaSeason(DateTime(2026, 12, 25)), isTrue);
    expect(isGennaSeason(DateTime(2027, 1, 7)), isTrue);
    expect(isGennaSeason(DateTime(2027, 1, 20)), isFalse);
    expect(isGennaSeason(DateTime(2026, 12, 16)), isFalse);
    expect(isGennaSeason(DateTime(2027, 6, 7)), isFalse);
  });

  testWidgets('the chosen lines are shared as a picture with the link', (
    tester,
  ) async {
    final encoder = await _open(tester);
    expect(_card(tester).lines, ['ክቡር ክቡር ሃያል ክቡር', 'አምላካችን እግዚአብሔር']);
    expect(_card(tester).greeting, _l10n.cardGennaGreeting);

    await tester.tap(find.widgetWithText(CheckboxListTile, 'አምላካችን እግዚአብሔር'));
    await tester.tap(find.widgetWithText(CheckboxListTile, 'ለዘለዓለም የምትኖር'));
    await tester.tap(find.text(_l10n.cardShapeTall));
    await tester.tap(find.widgetWithText(FilterChip, _l10n.cardGennaGreeting));
    await tester.pumpAndSettle();
    expect(_card(tester).lines, ['ክቡር ክቡር ሃያል ክቡር', 'ለዘለዓለም የምትኖር']);
    expect(_card(tester).shape, CardShape.tall);
    expect(_card(tester).greeting, isNull);

    await tester.tap(find.text(_l10n.clipShare));
    await _steps(tester);
    expect(encoder.shared.single.bytes, greaterThan(1000));
    expect(
      encoder.shared.single.text,
      'ክቡር ክቡር – Addisu Worku\n${ZemaLinks.song('kebur-kebur')}',
    );
  });

  testWidgets('Save says so, and a failure too', (tester) async {
    final encoder = await _open(tester);
    await tester.tap(find.text(_l10n.clipSave));
    await _steps(tester);
    expect(encoder.saved, ['ክቡር ክቡር – Addisu Worku']);
    expect(find.text(_l10n.cardSaved), findsOneWidget);

    encoder.fails = true;
    await tester.tap(find.text(_l10n.clipSave));
    await _steps(tester);
    expect(find.text(_l10n.cardSaveFailed), findsOneWidget);
  });

  testWidgets('without a line there is nothing to share', (tester) async {
    await _open(tester);
    for (final line in ['ክቡር ክቡር ሃያል ክቡር', 'አምላካችን እግዚአብሔር']) {
      await tester.tap(find.widgetWithText(CheckboxListTile, line));
    }
    await tester.pumpAndSettle();
    final share = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text(_l10n.clipShare),
        matching: find.bySubtype<FilledButton>(),
      ),
    );
    expect(share.onPressed, isNull);
  });

  testWidgets('no greeting outside the season', (tester) async {
    await _open(tester, today: DateTime(2027, 5));
    expect(find.text(_l10n.cardGennaGreeting), findsNothing);
  });

  testWidgets('fits at 1.3× on a small phone', (tester) async {
    await _open(tester, size: const Size(360, 640), textScale: 1.3);
    expect(find.byType(LyricCardScreen), findsOneWidget);
    await tester.tap(find.text(_l10n.cardShapeTall));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('an unknown song says so', (tester) async {
    await _open(tester, id: 'nope');
    expect(find.byType(NotFoundScreen), findsOneWidget);
  });
}
