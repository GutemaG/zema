import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/links.dart';
import 'catalog_index.dart';

/// What sharing the link of song [songId] sends, or null for a song that
/// isn't in the public catalog (such as someone's own lyrics): it has no page.
final songLinkTextProvider = Provider.family<String?, String>((ref, songId) {
  final entry = ref.watch(
    catalogEntriesProvider.select(
      (index) => index.value?.where((e) => e.id == songId).firstOrNull,
    ),
  );
  return entry == null
      ? null
      : ZemaLinks.songText(
          id: entry.id,
          title: entry.title,
          artist: entry.artist,
        );
});
