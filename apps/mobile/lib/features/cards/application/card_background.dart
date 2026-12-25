import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import '../../../app/theme/clip_colors.dart';
import '../../clips/application/clip_gradient.dart';

/// What a lyric card is drawn on.
sealed class CardBackground {
  const CardBackground();

  void paint(Canvas canvas, Size size);
}

/// One of clipMixedColors, put together in a [style].
class MixedBackground extends CardBackground {
  const MixedBackground(this.mix, this.style);

  final int mix;
  final ClipGradientStyle style;

  @override
  void paint(Canvas canvas, Size size) =>
      paintClipGradient(canvas, size, clipMixedColors[mix], style);

  @override
  bool operator ==(Object other) =>
      other is MixedBackground && other.mix == mix && other.style == style;

  @override
  int get hashCode => Object.hash(mix, style);
}

/// One of clipPlainColors.
class PlainBackground extends CardBackground {
  const PlainBackground(this.color);

  final int color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Offset.zero & size,
    Paint()..color = clipPlainColors[color],
  );

  @override
  bool operator ==(Object other) =>
      other is PlainBackground && other.color == color;

  @override
  int get hashCode => color.hashCode;
}

/// A photo from the phone filling the card, darkened by [dim]. [place] is the
/// part kept where it doesn't fit.
class PhotoBackground extends CardBackground {
  const PhotoBackground(
    this.photo, {
    this.dim = 0.4,
    this.place = Alignment.center,
  });

  static const maxDim = 0.8;

  final ui.Image photo;
  final double dim;
  final Alignment place;

  Size get _size => Size(photo.width.toDouble(), photo.height.toDouble());

  PhotoBackground copyWith({double? dim, Alignment? place}) =>
      PhotoBackground(photo, dim: dim ?? this.dim, place: place ?? this.place);

  /// The photo dragged by [delta] on a card of [size].
  PhotoBackground moved(Offset delta, Size size) {
    final shown = applyBoxFit(BoxFit.cover, _size, size).source;
    final scale = size.width / shown.width;
    double along(double at, double by, double over) =>
        over < 0.5 ? at : (at - 2 * by / over).clamp(-1, 1).toDouble();
    return copyWith(
      place: Alignment(
        along(place.x, delta.dx, _size.width * scale - size.width),
        along(place.y, delta.dy, _size.height * scale - size.height),
      ),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    final shown = applyBoxFit(BoxFit.cover, _size, size).source;
    canvas
      ..drawImageRect(
        photo,
        place.inscribe(shown, Offset.zero & _size),
        area,
        Paint()..filterQuality = FilterQuality.medium,
      )
      ..drawRect(area, Paint()..color = cardShade.withValues(alpha: dim));
  }

  @override
  bool operator ==(Object other) =>
      other is PhotoBackground &&
      other.photo == photo &&
      other.dim == dim &&
      other.place == place;

  @override
  int get hashCode => Object.hash(photo, dim, place);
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
