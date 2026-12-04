import 'package:flutter/painting.dart';

import 'zema_colors.dart';

/// What Now Playing shows behind the lyrics: the song's blurred cover, or
/// a bright gradient (top, bottom). Over a gradient everything is white:
/// the sung line solid, the rest see-through so the colour shows in them.
enum PlayerBackground {
  cover(null),
  violet((Color(0xFF9D4FCF), Color(0xFF3B30B6))),
  teal((Color(0xFF184A52), Color(0xFF13977F))),
  sunset((Color(0xFFFF5A36), Color(0xFFDD2C78))),
  lilac((Color(0xFFB67CEB), Color(0xFFE6537E))),
  ocean((Color(0xFF2F86D8), Color(0xFF1A3A80))),
  midnight((Color(0xFF1A2742), Color(0xFF070C16))),
  slate((Color(0xFF2B3746), Color(0xFF5A6E80)));

  const PlayerBackground(this.colors);

  /// The gradient's top and bottom; null for [cover].
  final (Color, Color)? colors;

  /// The gradient to paint; null for [cover].
  LinearGradient? get gradient => switch (colors) {
    null => null,
    (final top, final bottom) => LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [top, bottom],
    ),
  };

  /// The player's colours over this gradient; null for [cover].
  ZemaColors? get palette => switch (colors) {
    null => null,
    (final top, final bottom) => _overGradient(Color.lerp(top, bottom, 0.5)!),
  };
}

const _white = Color(0xFFFFFFFF);

ZemaColors _overGradient(Color middle) => ZemaColors(
  bg: middle,
  surface: _white.withValues(alpha: 0.12),
  line: _white.withValues(alpha: 0.24),
  text: _white,
  muted: _white.withValues(alpha: 0.75),
  faint: _white.withValues(alpha: 0.42),
  primary: _white,
  onPrimary: middle,
  primaryText: _white,
  accent: _white,
  accentText: _white,
  soft: _white.withValues(alpha: 0.16),
  tile: _white.withValues(alpha: 0.18),
  tileFg: _white,
  shadow: const Color(0x40000000),
);
