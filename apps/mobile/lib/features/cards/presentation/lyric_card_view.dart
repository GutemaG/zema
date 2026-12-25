import 'package:flutter/material.dart';

import '../../../app/links.dart';
import '../../../app/theme/zema_typography.dart';
import '../application/card_background.dart';
import '../application/lyric_card.dart';

/// The picture itself, laid out at [shape]'s size whatever the phone's text
/// size is.
class LyricCardView extends StatelessWidget {
  const LyricCardView({
    super.key,
    required this.lines,
    required this.title,
    required this.background,
    required this.shape,
    this.artist,
    this.songId,
    this.greeting,
  });

  final List<String> lines;
  final String title;
  final String? artist;

  /// The catalog song whose address is printed; null for none.
  final String? songId;
  final String? greeting;
  final CardBackground background;
  final CardShape shape;

  /// A longer address wouldn't fit on one line, and nobody would type it.
  static const _longestAddress = 44;

  @override
  Widget build(BuildContext context) {
    final color = background.text;
    TextStyle style(double size, FontWeight weight, {double alpha = 1}) =>
        TextStyle(
          fontFamily: ZemaTypography.latinFamily,
          fontFamilyFallback: ZemaTypography.fallback,
          fontSize: size,
          fontWeight: weight,
          height: ZemaTypography.ethiopicLineHeight,
          color: color.withValues(alpha: alpha),
        );
    final link = songId == null ? null : ZemaLinks.song(songId!);
    final address = link == null ? null : '${link.host}${link.path}';
    final tall = shape == CardShape.tall;
    return MediaQuery.withNoTextScaling(
      child: SizedBox(
        width: shape.width,
        height: shape.height,
        child: CustomPaint(
          painter: CardBackgroundPainter(background),
          child: Padding(
            // Clear of the woven bands, and of the buttons stories put on top.
            padding: EdgeInsets.fromLTRB(
              28,
              tall ? 72 : 40,
              28,
              tall ? 64 : 38,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (greeting case final greeting?)
                  Text(greeting, style: style(15, FontWeight.w600)),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: shape.width - 56),
                        child: Text(
                          lines.join('\n'),
                          style: style(
                            (lines.length <= 2 ? 30 : 25) + (tall ? 5 : 0),
                            FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: style(14, FontWeight.w600),
                          ),
                          if (artist case final artist?)
                            Text(
                              artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: style(12, FontWeight.w400, alpha: 0.85),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Image.asset(
                      'assets/icon/mark.png',
                      height: 30,
                      color: color,
                      excludeFromSemantics: true,
                    ),
                  ],
                ),
                if (address != null && address.length <= _longestAddress)
                  Text(
                    address,
                    maxLines: 1,
                    style: style(10.5, FontWeight.w400, alpha: 0.85),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
