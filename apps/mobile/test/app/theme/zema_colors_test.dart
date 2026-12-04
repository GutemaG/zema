import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zema/app/theme/zema_colors.dart';
import 'package:zema/app/theme/zema_palette.dart';

// Expected values copied from the token table in docs/design-system.md, kept
// separate from lib/ so a typo in either place fails the test.
const _navy = {
  'bg': 0xFF131B2A,
  'surface': 0xFF1C2638,
  'line': 0xFF2C3850,
  'text': 0xFFF4F6FA,
  'muted': 0xFF9BA7BA,
  'faint': 0xFF66728A,
  'primary': 0xFF6EA8FF,
  'onPrimary': 0xFF0E1522,
  'primaryText': 0xFFFFFFFF,
  'accent': 0xFF6EA8FF,
  'accentText': 0xFF8DBBFF,
  'soft': 0xFF1F3354,
  'tile': 0xFF243049,
  'tileFg': 0xFF9BB8E8,
  'shadow': 0x80000000,
};

const _wine = {
  'bg': 0xFF15090D,
  'surface': 0xFF22121A,
  'line': 0xFF3A2029,
  'text': 0xFFF4E7DD,
  'muted': 0xFFB3989A,
  'faint': 0xFF876C6F,
  'primary': 0xFFE07A9A,
  'onPrimary': 0xFF15090D,
  'primaryText': 0xFFFFF1F4,
  'accent': 0xFFE07A9A,
  'accentText': 0xFFE891AC,
  'soft': 0xFF3B1826,
  'tile': 0xFF2C141C,
  'tileFg': 0xFFE07A9A,
  'shadow': 0x80000000,
};

// Light versions: draft table in docs/design-system.md (2026-10-24).
const _navyLight = {
  'bg': 0xFFF4F6FA,
  'surface': 0xFFFFFFFF,
  'line': 0xFFDCE2EC,
  'text': 0xFF131B2A,
  'muted': 0xFF56627A,
  'faint': 0xFF7F8A9E,
  'primary': 0xFF2B5FC7,
  'onPrimary': 0xFFFFFFFF,
  'primaryText': 0xFF0B1220,
  'accent': 0xFF2B5FC7,
  'accentText': 0xFF1F4FAF,
  'soft': 0xFFE2EBFB,
  'tile': 0xFFE6EBF3,
  'tileFg': 0xFF1F4FAF,
  'shadow': 0x1F000000,
};

const _wineLight = {
  'bg': 0xFFFAF3F2,
  'surface': 0xFFFFFCFB,
  'line': 0xFFEAD9D8,
  'text': 0xFF24141A,
  'muted': 0xFF735C60,
  'faint': 0xFF9C8689,
  'primary': 0xFFC2456B,
  'onPrimary': 0xFFFFFFFF,
  'primaryText': 0xFF170A0F,
  'accent': 0xFFA8325A,
  'accentText': 0xFF8E2449,
  'soft': 0xFFF7DDE5,
  'tile': 0xFFF2E1E1,
  'tileFg': 0xFF8E2449,
  'shadow': 0x1F000000,
};

/// WCAG contrast ratio between two opaque colors.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final (hi, lo) = la > lb ? (la, lb) : (lb, la);
  return (hi + 0.05) / (lo + 0.05);
}

Map<String, int> _tokens(ZemaColors c) => {
  'bg': c.bg.toARGB32(),
  'surface': c.surface.toARGB32(),
  'line': c.line.toARGB32(),
  'text': c.text.toARGB32(),
  'muted': c.muted.toARGB32(),
  'faint': c.faint.toARGB32(),
  'primary': c.primary.toARGB32(),
  'onPrimary': c.onPrimary.toARGB32(),
  'primaryText': c.primaryText.toARGB32(),
  'accent': c.accent.toARGB32(),
  'accentText': c.accentText.toARGB32(),
  'soft': c.soft.toARGB32(),
  'tile': c.tile.toARGB32(),
  'tileFg': c.tileFg.toARGB32(),
  'shadow': c.shadow.toARGB32(),
};

void main() {
  group('ZemaColors', () {
    test('has all 15 design-system tokens', () {
      expect(_tokens(ZemaColors.navy).keys, unorderedEquals(_wine.keys));
      expect(_tokens(ZemaColors.navy), hasLength(15));
    });

    test('Navy matches the design system', () {
      expect(_tokens(ZemaColors.navy), _navy);
    });

    test('Wine matches the design system', () {
      expect(_tokens(ZemaColors.wine), _wine);
    });

    test('Navy light matches the design system', () {
      expect(_tokens(ZemaColors.navyLight), _navyLight);
    });

    test('Wine light matches the design system', () {
      expect(_tokens(ZemaColors.wineLight), _wineLight);
    });

    const all = {
      'navy': ZemaColors.navy,
      'wine': ZemaColors.wine,
      'navyLight': ZemaColors.navyLight,
      'wineLight': ZemaColors.wineLight,
    };
    for (final MapEntry(key: name, value: c) in all.entries) {
      test('$name meets the contrast rules', () {
        void check(String pair, Color fg, Color bg, double minimum) {
          expect(
            _contrast(fg, bg),
            greaterThanOrEqualTo(minimum),
            reason: '$name $pair',
          );
        }

        for (final (label, bg) in [('bg', c.bg), ('surface', c.surface)]) {
          check('text on $label', c.text, bg, 4.5);
          check('muted on $label', c.muted, bg, 4.5);
          check('primaryText on $label', c.primaryText, bg, 4.5);
        }
        check('onPrimary on primary', c.onPrimary, c.primary, 4.5);
        check('accentText on soft', c.accentText, c.soft, 4.5);
        check('tileFg on tile', c.tileFg, c.tile, 3);
        // Dimmed sung lyrics only, at 17 px or larger.
        check('faint on bg', c.faint, c.bg, 3);
      });
    }

    test('lerp returns the end palettes at t = 0 and t = 1', () {
      const a = ZemaColors.navy;
      const b = ZemaColors.wine;
      expect(_tokens(a.lerp(b, 0)), _navy);
      expect(_tokens(a.lerp(b, 1)), _wine);
    });

    test('lerp interpolates every token when halfway', () {
      final mid = _tokens(ZemaColors.navy.lerp(ZemaColors.wine, 0.5));
      for (final token in _navy.keys) {
        final from = Color(_navy[token]!);
        final to = Color(_wine[token]!);
        expect(
          mid[token],
          Color.lerp(from, to, 0.5)!.toARGB32(),
          reason: token,
        );
      }
    });

    test('lerp keeps this palette when other is null', () {
      expect(_tokens(ZemaColors.wine.lerp(null, 0.5)), _wine);
    });

    test('copyWith replaces only the given token', () {
      final copy = ZemaColors.navy.copyWith(primary: Colors.red);
      expect(copy.primary, Colors.red);
      expect(
        _tokens(copy)..remove('primary'),
        Map.of(_navy)..remove('primary'),
      );
    });
  });

  group('ZemaPalette', () {
    test('falls back to Navy when nothing is saved', () {
      expect(ZemaPalette.fallback, ZemaPalette.navy);
      expect(ZemaPalette.fallback.dark, same(ZemaColors.navy));
    });

    test('maps each palette to its dark and light colors', () {
      expect(ZemaPalette.navy.dark, same(ZemaColors.navy));
      expect(ZemaPalette.wine.dark, same(ZemaColors.wine));
      expect(ZemaPalette.navy.light, same(ZemaColors.navyLight));
      expect(ZemaPalette.wine.light, same(ZemaColors.wineLight));
      expect(
        ZemaPalette.wine.colorsFor(Brightness.light),
        same(ZemaColors.wineLight),
      );
      expect(
        ZemaPalette.wine.colorsFor(Brightness.dark),
        same(ZemaColors.wine),
      );
    });
  });

  group('context.zemaColors', () {
    testWidgets('asserts with a helpful message when no theme has tokens', (
      tester,
    ) async {
      Object? error;
      await tester.pumpWidget(
        Theme(
          data: ThemeData(),
          child: Builder(
            builder: (context) {
              try {
                context.zemaColors;
              } on AssertionError catch (e) {
                error = e;
              }
              return const SizedBox();
            },
          ),
        ),
      );
      expect(error, isA<AssertionError>());
      expect(error.toString(), contains('buildTheme()'));
    });
  });
}
