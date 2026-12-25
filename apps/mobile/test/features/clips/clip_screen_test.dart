import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zema/app/routes.dart';
import 'package:zema/features/clips/application/clip_controller.dart';
import 'package:zema/features/clips/application/clip_look.dart';
import 'package:zema/features/clips/data/clip_encoder.dart';
import 'package:zema/l10n/generated/app_localizations.dart';

import '../../helpers/fake_auth.dart';
import '../../helpers/fake_library.dart';
import '../../helpers/pump_app.dart';

final _l10n = lookupAppLocalizations(const Locale('en'));

class _Encoder extends UnsupportedClipEncoder {
  _Encoder(this.unreadable);

  final Set<String> unreadable;

  @override
  Future<ClipVideo?> openVideo(String path) async => unreadable.contains(path)
      ? null
      : ClipVideo(
          path: path,
          length: const Duration(seconds: 20),
          poster: testAvatar,
          hasSound: path.endsWith('1.mp4'),
        );
}

void main() {
  const s = Duration(seconds: 1);

  Future<void> open(
    WidgetTester tester, {
    Directory? temp,
    List<String?> videos = const [],
    Set<String> unreadable = const {},
  }) async {
    final picks = [...videos];
    useScreen(tester, size: const Size(400, 900));
    await pumpZemaApp(
      tester,
      libraryScanner: FakeLibraryScanner([
        scannedAudio(1, '/music/Selam.mp3', title: 'Selam', durationMs: 200000),
      ]),
      overrides: [
        if (temp != null)
          clipFolderProvider.overrideWith(
            (ref) async => Directory('${temp.path}/clips'),
          ),
        clipEncoderProvider.overrideWithValue(_Encoder(unreadable)),
        clipVideoPickerProvider.overrideWithValue(
          () async => picks.removeAt(0),
        ),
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

  /// Like [settle], leaving real time for pictures to decode.
  Future<void> settleReal(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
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

  testWidgets('a video from the phone goes behind the lyrics, and its copy is '
      'deleted when replaced and when the screen closes', (tester) async {
    final temp = Directory.systemTemp.createTempSync('clip-video');
    addTearDown(() => temp.deleteSync(recursive: true));
    File copy(String name) =>
        File('${temp.path}/$name')..writeAsBytesSync([1, 2, 3]);
    final (first, bad, second) = (copy('1.mp4'), copy('2.mp4'), copy('3.mp4'));
    await open(
      tester,
      temp: temp,
      videos: [first.path, null, bad.path, second.path],
      unreadable: {bad.path},
    );
    final controller = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).last),
    );
    ClipLook look() => controller.read(clipControllerProvider(1)).look;

    await tester.tap(find.text(_l10n.clipTabLook));
    await settleReal(tester);
    Future<void> tapVideo() async {
      // Back to the top, where the choice is.
      await tester.drag(
        find.byKey(const PageStorageKey('clip-look')),
        const Offset(0, 1000),
      );
      await settleReal(tester);
      await tester.ensureVisible(find.text(_l10n.clipBackgroundVideo));
      await tester.pump();
      await tester.tap(find.text(_l10n.clipBackgroundVideo));
      await settleReal(tester);
    }

    await tapVideo();
    expect(look().background, ClipBackground.video);
    expect(look().video?.path, first.path);
    expect(find.text(_l10n.clipVideoStart('0:00')), findsOneWidget);

    // Muted until it is turned on; then under the song, or alone without it.
    ClipState clip() => controller.read(clipControllerProvider(1));
    (double, double) volumes() => (clip().songVolume, clip().videoVolume);
    expect(volumes(), (1, 0));
    final sound = find.widgetWithText(SwitchListTile, _l10n.clipVideoSound);
    await tester.ensureVisible(sound);
    await tester.pump();
    await tester.tap(sound);
    await settleReal(tester);
    expect(volumes(), (0.8, 0.3));
    expect(find.text(_l10n.clipVideoSoundUnder), findsOneWidget);
    controller
        .read(clipControllerProvider(1).notifier)
        .setWithoutSong(value: true);
    await settleReal(tester);
    expect(volumes(), (0, 1));
    expect(find.text(_l10n.clipVideoSoundOnly), findsOneWidget);
    await tester.tap(sound);
    await settleReal(tester);
    expect(volumes(), (0, 0));
    await tester.tap(sound);
    await settleReal(tester);

    // Picking none keeps the first; so does one that can't be read.
    await tapVideo();
    expect(look().video?.path, first.path);
    expect(find.text(_l10n.clipVideoFailed), findsNothing);
    await tapVideo();
    expect(find.text(_l10n.clipVideoFailed), findsOneWidget);
    expect(look().video?.path, first.path);
    expect((first.existsSync(), bad.existsSync()), (true, false));

    await tapVideo();
    expect(look().video?.path, second.path);
    // This one has no sound to turn on.
    expect(find.text(_l10n.clipVideoNoSound), findsOneWidget);
    expect(volumes(), (0, 0));
    expect((first.existsSync(), second.existsSync()), (false, true));

    GoRouter.of(tester.element(find.byType(Scaffold).last)).pop();
    await settleReal(tester);
    expect(second.existsSync(), isFalse);
    expect(tester.takeException(), isNull);
  });
}
