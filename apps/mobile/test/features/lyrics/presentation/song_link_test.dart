import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zema/app/links.dart';
import 'package:zema/app/not_found_screen.dart';
import 'package:zema/features/home/presentation/home_screen.dart';
import 'package:zema/features/lyrics/presentation/song_detail_screen.dart';
import 'package:zema/l10n/generated/app_localizations.dart';

import '../../../helpers/bundled_lyrics_repository.dart';
import '../../../helpers/fake_catalog.dart';
import '../../../helpers/fake_library.dart';
import '../../../helpers/pump_app.dart';

final _l10n = lookupAppLocalizations(const Locale('en'));

Future<void> _settle(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

/// The app started on [link], as Android starts it from a tapped link.
Future<FakeAudioShareService> _open(WidgetTester tester, String link) async {
  useScreen(tester, size: const Size(400, 860));
  final share = FakeAudioShareService();
  await pumpZemaApp(
    tester,
    location: link,
    shareService: share,
    catalog: FakeCatalogRepository(
      lyrics: BundledLyricsRepository(DiskAssetBundle()),
    ),
  );
  await _settle(tester);
  return share;
}

void main() {
  test('what is shared names the song and links to its page', () {
    expect(
      ZemaLinks.songText(id: 'kebur-kebur', title: 'ክቡር', artist: 'Addisu'),
      'ክቡር – Addisu\nhttps://zema-admin.pages.dev/s/kebur-kebur',
    );
    expect(
      ZemaLinks.songText(id: 'a', title: 'A'),
      'A\nhttps://zema-admin.pages.dev/s/a',
    );
  });

  testWidgets("a song's link opens it over Home, and shares the same link", (
    tester,
  ) async {
    final share = await _open(tester, ZemaLinks.song('birhan-honlin').path);
    expect(find.byType(SongDetailScreen), findsOneWidget);
    expect(find.text('ብርሃን ሆንልን'), findsWidgets);

    await tester.tap(find.byTooltip(_l10n.songShareLink));
    await _settle(tester);
    expect(
      share.sharedTexts.single,
      endsWith('\n${ZemaLinks.song('birhan-honlin')}'),
    );

    share.fails = true;
    await tester.tap(find.byTooltip(_l10n.songShareLink));
    await _settle(tester);
    expect(find.text(_l10n.songShareLinkFailed), findsOneWidget);

    GoRouter.of(tester.element(find.byType(SongDetailScreen))).pop();
    await _settle(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('a link to an unknown song says so', (tester) async {
    await _open(tester, '/s/not-a-song');
    expect(find.byType(NotFoundScreen), findsOneWidget);
  });
}
