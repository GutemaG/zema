import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zema/app/theme/palette_provider.dart';
import 'package:zema/app/theme/zema_colors.dart';
import 'package:zema/app/theme/zema_palette.dart';
import 'package:zema/features/detection/application/lyrics_overlay_sync.dart';
import 'package:zema/features/detection/data/lyrics_overlay.dart';

class _FakeOverlay extends NoLyricsOverlay {
  final colors = <ZemaColors>[];

  @override
  Future<void> setColors(ZemaColors colors) async => this.colors.add(colors);
}

final _picked = NotifierProvider<_Picked, ZemaPalette>(_Picked.new);

class _Picked extends Notifier<ZemaPalette> {
  @override
  ZemaPalette build() => ZemaPalette.navy;

  void pick(ZemaPalette palette) => state = palette;
}

void main() {
  test('the floating lyrics take the picked palette, in its dark colors', () {
    final overlay = _FakeOverlay();
    final container = ProviderContainer(
      overrides: [
        lyricsOverlayProvider.overrideWithValue(overlay),
        paletteProvider.overrideWith((ref) => ref.watch(_picked)),
      ],
    );
    addTearDown(container.dispose);
    container.listen(overlayColorsSyncProvider, (_, _) {});
    expect(overlay.colors, [ZemaColors.navy]);

    container.read(_picked.notifier).pick(ZemaPalette.wine);
    container.read(overlayColorsSyncProvider);
    expect(overlay.colors, [ZemaColors.navy, ZemaColors.wine]);
  });
}
