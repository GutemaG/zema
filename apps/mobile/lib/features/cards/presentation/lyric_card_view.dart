import 'package:flutter/material.dart';

import '../../../app/links.dart';
import '../../../app/theme/clip_colors.dart';
import '../../../app/theme/zema_typography.dart';
import '../application/lyric_card.dart';

/// The picture itself, laid out at its shape's size whatever the phone's text
/// size is.
class LyricCardView extends StatelessWidget {
  const LyricCardView({
    super.key,
    required this.lines,
    required this.title,
    required this.look,
    this.artist,
    this.songId,
  });

  final List<String> lines;
  final String title;
  final String? artist;

  /// The catalog song whose address is printed; null for none.
  final String? songId;
  final CardLook look;

  /// A longer address wouldn't fit on one line, and nobody would type it.
  static const _longestAddress = 44;

  /// The address printed for the catalog song [songId]; null for none.
  static String? addressOf(String? songId) {
    if (songId == null) return null;
    final link = ZemaLinks.song(songId);
    final address = '${link.host}${link.path}';
    return address.length <= _longestAddress ? address : null;
  }

  @override
  Widget build(BuildContext context) {
    final shape = look.shape;
    final background = look.background;
    final color = clipTextColors[look.textColor];
    final side = look.centered ? TextAlign.center : TextAlign.left;
    TextStyle style(double size, FontWeight weight, {double alpha = 1}) =>
        TextStyle(
          // Nothing from the app's own text, such as letter spacing, so the
          // lines are drawn just as they were measured.
          inherit: false,
          textBaseline: TextBaseline.alphabetic,
          fontFamily: ZemaTypography.latinFamily,
          fontFamilyFallback: ZemaTypography.fallback,
          fontSize: size,
          fontWeight: weight,
          height: ZemaTypography.ethiopicLineHeight,
          color: color.withValues(alpha: alpha),
          shadows: background is PhotoBackground
              ? [Shadow(color: cardShade.withValues(alpha: 0.5), blurRadius: 6)]
              : null,
        );
    final address = look.showLink ? addressOf(songId) : null;
    final tall = shape == CardShape.tall;
    return MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.noScaling, boldText: false),
      child: SizedBox(
        width: shape.width,
        height: shape.height,
        child: CustomPaint(
          painter: CardBackgroundPainter(background),
          child: Padding(
            // Clear of the buttons stories put on top.
            padding: EdgeInsets.fromLTRB(
              28,
              tall ? 72 : 28,
              28,
              tall ? 64 : 26,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (look.ownText.trim() case final own when own.isNotEmpty)
                  Text(
                    own,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    textAlign: side,
                    style: style(16, FontWeight.w600),
                  ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final text = lines.join('\n');
                      final base = style(1, FontWeight.w700);
                      return Align(
                        alignment: look.centered
                            ? Alignment.center
                            : Alignment.centerLeft,
                        child: Text(
                          text,
                          textAlign: side,
                          style: base.copyWith(
                            fontSize: fittedCardText(
                              text,
                              base,
                              look.textSizeFor(lines.length),
                              box.biggest,
                            ),
                          ),
                        ),
                      );
                    },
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
                if (address != null)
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
