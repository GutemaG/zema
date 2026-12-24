import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

/// How a mixed background puts its colours together.
enum ClipGradientStyle {
  /// From one corner to the other.
  blend,

  /// Soft lights on the darkest colour.
  glow,

  /// Waves of each colour, one below the other.
  waves,
}

/// Fills [size] with [colors] (darkest first, see clipMixedColors) in
/// [style]. Swatches and the video draw the same.
void paintClipGradient(
  Canvas canvas,
  Size size,
  List<Color> colors,
  ClipGradientStyle style,
) {
  final area = Offset.zero & size;
  final w = size.width;
  final h = size.height;
  final dark = colors.first;
  final middle = colors[1];
  final last = colors.last;

  void linear(Path path, Color from, Color to, double top) => canvas.drawPath(
    path,
    Paint()
      ..isAntiAlias = true
      ..shader = ui.Gradient.linear(Offset(w, top), Offset(0, h), [from, to]),
  );

  switch (style) {
    case ClipGradientStyle.blend:
      canvas.drawRect(
        area,
        Paint()
          ..shader = ui.Gradient.linear(
            area.topRight,
            area.bottomLeft,
            colors.reversed.toList(),
            [for (var i = 0; i < colors.length; i++) i / (colors.length - 1)],
          ),
      );
    case ClipGradientStyle.glow:
      void light(Offset at, double radius, Color color, double strength) =>
          canvas.drawRect(
            area,
            Paint()
              ..shader = ui.Gradient.radial(at, radius, [
                color.withValues(alpha: strength),
                color.withValues(alpha: 0),
              ]),
          );
      canvas.drawRect(area, Paint()..color = dark);
      light(Offset(w * 0.1, h * 0.12), w * 1.05, last, 1);
      light(Offset(w, h * 0.5), w, middle, 1);
      light(Offset(w * 0.1, h * 0.95), w * 0.9, last, 0.6);
    case ClipGradientStyle.waves:
      Path wave(double left, double right, double bend) => Path()
        ..moveTo(0, h * left)
        ..cubicTo(
          w * 0.35,
          h * (left - bend),
          w * 0.6,
          h * (right + bend),
          w,
          h * right,
        )
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
      canvas.drawRect(area, Paint()..color = dark);
      final soft = Color.lerp(dark, middle, 0.45)!;
      linear(wave(0.3, 0.16, 0.12), soft, dark, h * 0.16);
      linear(wave(0.52, 0.42, 0.14), middle, soft, h * 0.42);
      linear(wave(0.72, 0.8, 0.12), last, middle, h * 0.72);
  }
}
