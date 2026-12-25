import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zema_core/zema_core.dart';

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

/// Whether the Genna greeting is offered: from three weeks before Genna
/// (7 January) to Timkat (19 January).
bool isGennaSeason(DateTime day) =>
    (day.month == 12 && day.day >= 17) || (day.month == 1 && day.day <= 19);

/// Today, replaced in tests.
final cardTodayProvider = Provider<DateTime>((ref) => DateTime.now());
