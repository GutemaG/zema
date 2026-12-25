import 'package:flutter/painting.dart';

/// Colours of the lyric picture cards' own designs. The other backgrounds are
/// clipMixedColors.
abstract final class CardColors {
  /// Woven tibeb on white cotton, as on the web pages.
  static const cotton = Color(0xFFF6FAF5);
  static const ink = Color(0xFF13271E);
  static const green = Color(0xFF0B6E4F);
  static const deepGreen = Color(0xFF08402F);
  static const yellow = Color(0xFFF2B01E);
  static const red = Color(0xFFB3261E);

  /// The Genna night: sky from top to bottom, and the hills under it.
  static const night = [
    Color(0xFF0B1238),
    Color(0xFF2A2461),
    Color(0xFF6A3560),
  ];
  static const hills = Color(0xFF0A0E26);
  static const star = Color(0xFFFFE7A8);

  static const light = Color(0xFFFFFFFF);
}
