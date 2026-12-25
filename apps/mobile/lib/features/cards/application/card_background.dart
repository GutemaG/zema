import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import '../../../app/theme/card_colors.dart';
import '../../../app/theme/clip_colors.dart';
import '../../clips/application/clip_gradient.dart';

/// What a lyric card is drawn on.
class CardBackground {
  const CardBackground._(this._paint, {this.text = CardColors.light});

  final void Function(Canvas canvas, Size size) _paint;

  /// The colour of the words on it, readable all over it.
  final Color text;

  void paint(Canvas canvas, Size size) => _paint(canvas, size);

  static const gennaNight = CardBackground._(_paintGennaNight);
  static const cotton = CardBackground._(_paintCotton, text: CardColors.ink);
  static const green = CardBackground._(_paintGreen);

  static final values = <CardBackground>[
    gennaNight,
    cotton,
    green,
    for (final colors in clipMixedColors)
      CardBackground._(
        (canvas, size) =>
            paintClipGradient(canvas, size, colors, ClipGradientStyle.glow),
      ),
  ];
}

class CardBackgroundPainter extends CustomPainter {
  const CardBackgroundPainter(this.background);

  final CardBackground background;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    background.paint(canvas, size);
  }

  @override
  bool shouldRepaint(CardBackgroundPainter old) => old.background != background;
}

/// The height of the woven bands, as a part of the card's width.
const _band = 0.075;

void _paintCotton(Canvas canvas, Size size) {
  canvas.drawRect(Offset.zero & size, Paint()..color = CardColors.cotton);
  _paintBands(canvas, size, CardColors.green, CardColors.cotton);
}

void _paintGreen(Canvas canvas, Size size) {
  canvas.drawRect(
    Offset.zero & size,
    Paint()
      ..shader = ui.Gradient.linear(Offset.zero, Offset(0, size.height), [
        CardColors.green,
        CardColors.deepGreen,
      ]),
  );
  _paintBands(canvas, size, CardColors.cotton, CardColors.green);
}

/// Tibeb along the top and bottom: large diamonds with three small ones in
/// between, as many as fit whole.
void _paintBands(Canvas canvas, Size size, Color ground, Color small) {
  final h = size.width * _band;
  final count = (size.width / (h * 3)).round();
  final step = size.width / count;
  void diamond(Offset c, double w, double h, Color color) => canvas.drawPath(
    Path()
      ..moveTo(c.dx, c.dy - h)
      ..lineTo(c.dx + w, c.dy)
      ..lineTo(c.dx, c.dy + h)
      ..lineTo(c.dx - w, c.dy)
      ..close(),
    Paint()..color = color,
  );
  for (final top in [0.0, size.height - h]) {
    canvas.drawRect(
      Rect.fromLTWH(0, top, size.width, h),
      Paint()..color = ground,
    );
    final y = top + h / 2;
    for (var i = 0; i < count; i++) {
      final x = step * (i + 0.5);
      diamond(Offset(x, y), h * 0.56, h * 0.4, CardColors.yellow);
      diamond(Offset(x, y), h * 0.28, h * 0.2, CardColors.red);
    }
    for (var i = 0; i <= count; i++) {
      final x = step * i;
      diamond(Offset(x, y), h * 0.3, h * 0.3, small);
      diamond(Offset(x - h * 0.6, y), h * 0.16, h * 0.16, small);
      diamond(Offset(x + h * 0.6, y), h * 0.16, h * 0.16, small);
    }
  }
}

/// The star over the hills on Genna night.
void _paintGennaNight(Canvas canvas, Size size) {
  final w = size.width;
  final h = size.height;
  canvas.drawRect(
    Offset.zero & size,
    Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(0, h),
        CardColors.night,
        const [0, 0.55, 1],
      ),
  );

  // The same sky every time.
  final random = math.Random(7);
  for (var i = 0; i < 70; i++) {
    canvas.drawCircle(
      Offset(random.nextDouble() * w, random.nextDouble() * h * 0.72),
      w * (0.0012 + random.nextDouble() * 0.0022),
      Paint()
        ..color = CardColors.star.withValues(
          alpha: 0.25 + random.nextDouble() * 0.5,
        ),
    );
  }

  final star = Offset(w * 0.8, w * 0.17);
  canvas.drawCircle(
    star,
    w * 0.24,
    Paint()
      ..shader = ui.Gradient.radial(star, w * 0.24, [
        CardColors.star.withValues(alpha: 0.5),
        CardColors.star.withValues(alpha: 0),
      ]),
  );
  // Eight points: long down, up and across, short between.
  final points = Path();
  for (var i = 0; i < 16; i++) {
    final angle = i * math.pi / 8 - math.pi / 2;
    final reach = i.isOdd
        ? 0.013
        : i == 8
        ? 0.15
        : i % 4 == 0
        ? 0.09
        : 0.04;
    final at = star + Offset(math.cos(angle), math.sin(angle)) * (w * reach);
    i == 0 ? points.moveTo(at.dx, at.dy) : points.lineTo(at.dx, at.dy);
  }
  canvas.drawPath(points..close(), Paint()..color = CardColors.star);

  void hill(double left, double middle, double right, double alpha) =>
      canvas.drawPath(
        Path()
          ..moveTo(0, h - w * left)
          ..quadraticBezierTo(w * 0.45, h - w * middle, w, h - w * right)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close(),
        Paint()..color = CardColors.hills.withValues(alpha: alpha),
      );
  hill(0.1, 0.34, 0.16, 0.55);
  hill(0.17, 0.02, 0.24, 0.8);
}
