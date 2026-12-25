import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zema/app/theme/clip_colors.dart';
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
  List<String?> photos = const [],
  Size size = const Size(400, 860),
  double textScale = 1,
}) async {
  useScreen(tester, size: size, textScale: textScale);
  final encoder = _Encoder();
  final folder = Directory.systemTemp.createTempSync('cards');
  addTearDown(() => folder.deleteSync(recursive: true));
  if (photos.isNotEmpty) {
    File('${folder.path}/bad.png').writeAsStringSync('not a picture');
    await tester.runAsync(() async {
      final image = await _photo(200, 100);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('${folder.path}/good.png')
          .writeAsBytesSync(bytes!.buffer.asUint8List());
      image.dispose();
    });
  }
  await pumpZemaApp(
    tester,
    location: AppRoutes.library,
    catalog: _Catalog(),
    overrides: [
      clipEncoderProvider.overrideWithValue(encoder),
      clipFolderProvider.overrideWith((ref) async => folder),
      clipPicturePickerProvider.overrideWithValue(() async {
        final name = photos.removeAt(0);
        return name == null ? null : '${folder.path}/$name';
      }),
    ],
  );
  await _steps(tester);
  GoRouter.of(tester.element(find.byType(Scaffold).first))
      .go(AppRoutes.card(id));
  await _steps(tester);
  return encoder;
}

Future<ui.Image> _photo(int width, int height) {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawColor(Colors.teal, BlendMode.src);
  return recorder.endRecording().toImage(width, height);
}

Future<void> _tab(WidgetTester tester, String name) async {
  await tester.tap(find.widgetWithText(Tab, name));
  await tester.pumpAndSettle();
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

  testWidgets('text grows with its size until it fills the card, never '
      'breaking a word', (tester) async {
    const style = TextStyle(fontSize: 1);
    const box = Size(300, 200);
    expect(fittedCardText('a b', style, 20, box), 20);
    final long = fittedCardText('wonderful' * 3, style, 64, box);
    expect(long, inInclusiveRange(9, 12));
    var last = 0.0;
    for (var size = 14.0; size <= 64; size += 5) {
      final shown = fittedCardText('one two three four five', style, size, box);
      expect(shown, greaterThanOrEqualTo(last - 0.25));
      last = shown;
    }
  });

  testWidgets('the largest text is never cut off, whatever the app text is '
      'like', (tester) async {
    useScreen(tester, size: const Size(400, 860));
    for (final shape in CardShape.values) {
      for (final lines in [
        ['ብዙ ሃያላን ነበሩ', 'በአምላኬ ላይ የተኩራሩ'],
        ['Rise up this morning', 'Smiled with the rising sun', 'Three birds'],
      ]) {
        for (var size = 14.0; size <= CardLook.maxTextSize; size += 2) {
          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(boldText: true),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: DefaultTextStyle(
                  style: const TextStyle(letterSpacing: 3, wordSpacing: 4),
                  child: Center(
                    child: LyricCardView(
                      lines: lines,
                      title: 'Title',
                      look: CardLook(
                        shape: shape,
                        textSize: size,
                        ownText: 'For Sara',
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          final text = find.text(lines.join('\n'));
          final drawn = tester.renderObject<RenderParagraph>(
            find.descendant(of: text, matching: find.byType(RichText)),
          );
          final box = tester.getSize(
            find.ancestor(of: text, matching: find.byType(Align)).first,
          );
          expect(
            drawn.getMinIntrinsicHeight(box.width),
            lessThanOrEqualTo(box.height + 0.01),
            reason: '$shape $size',
          );
        }
      }
    }
  });

  testWidgets('a dragged photo stays over the whole card', (tester) async {
    await tester.runAsync(() async {
      final wide = await _photo(200, 100);
      final photo = PhotoBackground(wide);
      const card = Size(360, 360);
      // 720 wide on the card, so 180 either way.
      expect(photo.moved(const Offset(90, 50), card).place.x, -0.5);
      expect(photo.moved(const Offset(90, 50), card).place.y, 0);
      expect(photo.moved(const Offset(-999, 0), card).place.x, 1);
      wide.dispose();
    });
  });

  testWidgets('the chosen lines are shared as a picture with the link', (
    tester,
  ) async {
    final encoder = await _open(tester);
    expect(_card(tester).lines, ['ክቡር ክቡር ሃያል ክቡር', 'አምላካችን እግዚአብሔር']);
    expect(_card(tester).look.ownText, isEmpty);

    await tester.tap(find.widgetWithText(CheckboxListTile, 'አምላካችን እግዚአብሔር'));
    await tester.tap(find.widgetWithText(CheckboxListTile, 'ለዘለዓለም የምትኖር'));
    await tester.pumpAndSettle();
    await _tab(tester, _l10n.clipBackground);
    await tester.tap(find.text(_l10n.cardShapeTall));
    await tester.pumpAndSettle();
    expect(_card(tester).lines, ['ክቡር ክቡር ሃያል ክቡር', 'ለዘለዓለም የምትኖር']);
    expect(_card(tester).look.shape, CardShape.tall);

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

  testWidgets('mixed colours in each style, and plain ones', (tester) async {
    await _open(tester);
    await _tab(tester, _l10n.clipBackground);
    final list = find.byKey(const PageStorageKey('card-background'));
    await tester.dragUntilVisible(
      find.text(_l10n.clipMixWaves),
      list,
      const Offset(0, -60),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.clipMixWaves));
    await tester.pumpAndSettle();
    expect(
      _card(tester).look.background,
      const MixedBackground(0, ClipGradientStyle.waves),
    );
    await tester.tap(find.bySemanticsLabel(_l10n.clipColorNumber(3)));
    await tester.pumpAndSettle();
    expect(
      _card(tester).look.background,
      const MixedBackground(2, ClipGradientStyle.waves),
    );
    final plain = find.bySemanticsLabel(
      _l10n.clipColorNumber(clipMixedColors.length + 2),
    );
    await tester.dragUntilVisible(plain, list, const Offset(0, -60));
    await tester.pumpAndSettle();
    await tester.tap(plain);
    await tester.pumpAndSettle();
    expect(_card(tester).look.background, const PlainBackground(1));
  });

  testWidgets('a photo from the phone, moved and shared; a bad one says so', (
    tester,
  ) async {
    final photos = [null, 'bad.png', 'good.png'];
    final encoder = await _open(tester, photos: photos);
    await _tab(tester, _l10n.clipBackground);
    Future<void> pick() async {
      await tester.tap(find.text(_l10n.clipPictureChoose));
      await _steps(tester);
    }

    await pick();
    expect(_card(tester).look.background, isA<MixedBackground>());
    await pick();
    expect(find.text(_l10n.cardPhotoFailed), findsOneWidget);
    await pick();
    PhotoBackground photo() => _card(tester).look.background as PhotoBackground;
    expect((photo().dim, photo().place), (0.4, Alignment.center));

    await tester.drag(find.byType(LyricCardView), const Offset(60, 0));
    await tester.pumpAndSettle();
    expect(photo().place.x, lessThan(0));

    await tester.tap(find.text(_l10n.clipShare));
    await _steps(tester);
    expect(encoder.shared.single.bytes, greaterThan(1000));

    // Another one replaces it.
    photos.add('good.png');
    await pick();
    expect(photo().place, Alignment.center);
    expect(tester.takeException(), isNull);
  });

  testWidgets('text size, side, colour and own words', (tester) async {
    await _open(tester);
    await _tab(tester, _l10n.clipText);
    double shown() => tester
        .widget<Text>(find.text('ክቡር ክቡር ሃያል ክቡር\nአምላካችን እግዚአብሔር'))
        .style!
        .fontSize!;
    final before = shown();
    await tester.drag(find.byType(Slider), const Offset(-120, 0));
    await tester.pumpAndSettle();
    expect(shown(), lessThan(before));

    await tester.tap(find.text(_l10n.clipTextCenter));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(_l10n.clipTextColorNumber(3)));
    await tester.pumpAndSettle();
    expect(
      (_card(tester).look.centered, _card(tester).look.textColor),
      (true, 2),
    );

    await tester.dragUntilVisible(
      find.text(_l10n.cardOwnText),
      find.byKey(const PageStorageKey('card-text')),
      const Offset(0, -60),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.cardOwnText));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), ' Happy birthday Sara ');
    await tester.tap(find.widgetWithText(FilledButton, _l10n.actionSave).last);
    await tester.pumpAndSettle();
    expect(_card(tester).look.ownText, 'Happy birthday Sara');
  });

  testWidgets('the address can be taken off; Share still sends the link', (
    tester,
  ) async {
    final encoder = await _open(tester);
    final printed = find.descendant(
      of: find.byType(LyricCardView),
      matching: find.textContaining('/s/kebur-kebur'),
    );
    expect(printed, findsOneWidget);
    await _tab(tester, _l10n.clipText);
    final link = find.text(_l10n.cardShowLink);
    await tester.dragUntilVisible(
      link,
      find.byKey(const PageStorageKey('card-text')),
      const Offset(0, -60),
    );
    await tester.pumpAndSettle();
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(printed, findsNothing);
    await tester.tap(find.text(_l10n.clipShare));
    await _steps(tester);
    expect(encoder.shared.single.text, contains('/s/kebur-kebur'));
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(printed, findsOneWidget);
  });

  testWidgets('fits at 1.3× on a small phone', (tester) async {
    await _open(tester, size: const Size(360, 640), textScale: 1.3);
    expect(find.byType(LyricCardScreen), findsOneWidget);
    for (final tab in [_l10n.clipText, _l10n.clipBackground]) {
      await _tab(tester, tab);
    }
    await tester.tap(find.text(_l10n.cardShapeTall));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('an unknown song says so', (tester) async {
    await _open(tester, id: 'nope');
    expect(find.byType(NotFoundScreen), findsOneWidget);
  });
}
