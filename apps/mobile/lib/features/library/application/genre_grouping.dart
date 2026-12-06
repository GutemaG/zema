import 'package:zema_core/zema_core.dart';

/// A music genre, by the genre tag (spelled as most of its songs spell it;
/// case and spaces around it don't matter). Songs without one belong to
/// "Unknown genre" ([name] null).
class Genre {
  const Genre({required this.name, required this.tracks});

  final String? name;

  /// Its songs, by title.
  final List<Track> tracks;
}

/// [tracks] grouped by genre, by name, "Unknown genre" last.
List<Genre> groupGenres(List<Track> tracks) {
  final groups = <String?, List<Track>>{};
  for (final track in tracks) {
    final tag = track.genre?.trim();
    final key = tag == null || tag.isEmpty ? null : tag.toLowerCase();
    (groups[key] ??= []).add(track);
  }
  final genres = [
    for (final MapEntry(:key, :value) in groups.entries)
      Genre(
        name: key == null ? null : _mostUsedSpelling(value),
        tracks: [...value]..sort(_byTitle),
      ),
  ];
  return genres..sort((a, b) {
    if ((a.name == null) != (b.name == null)) return a.name == null ? 1 : -1;
    return (a.name ?? '').toLowerCase().compareTo((b.name ?? '').toLowerCase());
  });
}

String _mostUsedSpelling(List<Track> tracks) {
  final counts = <String, int>{};
  for (final t in tracks) {
    final tag = t.genre!.trim();
    counts[tag] = (counts[tag] ?? 0) + 1;
  }
  return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
}

int _byTitle(Track a, Track b) {
  final byTitle = a.title.toLowerCase().compareTo(b.title.toLowerCase());
  return byTitle != 0 ? byTitle : a.id.compareTo(b.id);
}
