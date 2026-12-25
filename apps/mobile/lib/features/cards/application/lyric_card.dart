import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/database/database_provider.dart';
import '../../clips/application/clip_gradient.dart';
import '../../lyrics/application/lyrics_links.dart';
import '../../lyrics/application/track_lyrics.dart';
import 'card_background.dart';

export '../../clips/application/clip_gradient.dart' show ClipGradientStyle;
export 'card_background.dart';

/// The most lines a card holds: more would be too small to read.
const maxCardLines = 4;

/// A card's shape, at the size it is laid out; pictures are three times that.
enum CardShape {
  /// For chats and posts.
  square(360, 360),

  /// For stories and statuses.
  tall(360, 640);

  const CardShape(this.width, this.height);

  final double width;
  final double height;
}

/// What a card is made of. [linkId] is the catalog song its address and link
/// go to; null for lyrics that are only on this phone.
typedef CardSong = ({Song song, String title, String? artist, String? linkId});

/// The card of the lyrics shown for track [trackId], the user's own included,
/// or null without any.
final trackCardProvider = FutureProvider.autoDispose.family<CardSong?, int>((
  ref,
  trackId,
) async {
  final linkId = ref.watch(trackSongProvider(trackId)).value?.id;
  final lyrics = await ref.watch(trackLyricsProvider(trackId).future);
  if (lyrics == null) return null;
  final track = (await ref.read(databaseProvider).libraryDao.tracksByIds([
    trackId,
  ])).firstOrNull;
  final song = lyrics.song;
  String? filled(String? text) =>
      text == null || text.trim().isEmpty ? null : text;
  return (
    song: song,
    title: filled(song.title) ?? track?.title ?? '',
    artist: filled(song.artist) ?? filled(track?.artist),
    linkId: linkId,
  );
}, retry: (_, _) => null);

/// [song]'s lines to choose from: each different line once, in the order sung.
List<String> cardLines(Song song) {
  final byId = {for (final s in song.sections) s.id: s};
  final order = song.playOrder.isEmpty
      ? song.sections
      : [for (final id in song.playOrder) ?byId[id]];
  return {
    for (final section in order)
      for (final line in section.lines) line.text,
  }.toList();
}

/// [chosen] (positions in cardLines) with [line] added, or removed when it was
/// in. A full card stays as it is.
Set<int> toggleCardLine(Set<int> chosen, int line) {
  if (chosen.contains(line)) return {...chosen}..remove(line);
  if (chosen.length >= maxCardLines) return chosen;
  return {...chosen, line};
}

/// The user's choices for a card's look.
class CardLook {
  const CardLook({
    this.shape = CardShape.square,
    this.background = const MixedBackground(0, ClipGradientStyle.blend),
    this.textSize,
    this.textColor = 0,
    this.centered = false,
    this.ownText = '',
    this.showLink = true,
  });

  static const minTextSize = 14.0;
  static const maxTextSize = 64.0;

  final CardShape shape;
  final CardBackground background;

  /// The size of the lyrics; null for [defaultTextSize]. Words that don't fit
  /// at it are shown as large as they do.
  final double? textSize;

  /// Index into clipTextColors.
  final int textColor;
  final bool centered;

  /// The user's words above the lyrics; empty for none.
  final String ownText;

  /// Whether the song's address is printed, when it has one.
  final bool showLink;

  double textSizeFor(int lines) =>
      textSize ??
      (lines <= 2 ? 30 : 25) + (shape == CardShape.tall ? 5 : 0).toDouble();

  CardLook copyWith({
    CardShape? shape,
    CardBackground? background,
    double? textSize,
    int? textColor,
    bool? centered,
    String? ownText,
    bool? showLink,
  }) => CardLook(
    shape: shape ?? this.shape,
    background: background ?? this.background,
    textSize: textSize ?? this.textSize,
    textColor: textColor ?? this.textColor,
    centered: centered ?? this.centered,
    ownText: ownText ?? this.ownText,
    showLink: showLink ?? this.showLink,
  );
}

/// The largest size up to [wanted] at which [text] fits [box] without
/// breaking a word.
double fittedCardText(String text, TextStyle style, double wanted, Size box) {
  bool fits(double size) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: style.copyWith(fontSize: size),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: box.width);
    final ok =
        painter.height <= box.height && painter.minIntrinsicWidth <= box.width;
    painter.dispose();
    return ok;
  }

  if (fits(wanted)) return wanted;
  var low = 1.0;
  var high = wanted;
  while (high - low > 0.25) {
    final middle = (low + high) / 2;
    fits(middle) ? low = middle : high = middle;
  }
  return low;
}
