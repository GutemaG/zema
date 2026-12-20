import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zema/features/catalog/application/catalog_index.dart';
import 'package:zema/features/library/application/library_providers.dart';
import 'package:zema/features/lyrics/application/lyrics_links.dart';
import 'package:zema/features/lyrics/data/lyrics_links_repository.dart';
import 'package:zema_core/zema_core.dart';

import '../../../helpers/fake_library.dart';

class _Links extends LyricsLinksRepository {
  _Links() : super(memoryDatabase().lyricsLinksDao);

  final saved = <Map<int, String>>[];

  @override
  Future<void> replaceAutomatic(Map<int, String> links) async =>
      saved.add(links);
}

Track _track(int id, String title) => Track(
  id: id,
  mediaStoreId: id,
  uri: 'content://media/$id',
  path: '/m/$id.mp3',
  title: title,
  duration: const Duration(minutes: 4),
  sizeBytes: 1000,
  dateAdded: DateTime.utc(2026),
);

CatalogEntry _song(String id, String title) => CatalogEntry(
  id: id,
  title: title,
  synced: false,
  version: 1,
  approvedAt: DateTime.utc(2026),
);

void main() {
  test('a library larger than a batch is linked whole, once', () async {
    final links = _Links();
    final tracks = [
      for (var i = 0; i < linkBatch * 2 + 7; i++)
        _track(i, i.isEven ? 'ሰላም ለዚህ ቤት' : 'Track $i'),
    ];
    final container = ProviderContainer(
      overrides: [
        libraryTracksProvider.overrideWith((ref) => Stream.value(tracks)),
        catalogEntriesProvider.overrideWith(
          (ref) => Stream.value([_song('selam', 'ሰላም ለዚህ ቤት')]),
        ),
        lyricsLinksRepositoryProvider.overrideWithValue(links),
      ],
    );
    addTearDown(container.dispose);
    container.listen(libraryTracksProvider, (_, _) {});
    container.listen(catalogEntriesProvider, (_, _) {});
    await container.read(libraryTracksProvider.future);
    await container.read(catalogEntriesProvider.future);
    container.listen(lyricsLinkSyncProvider, (_, _) {});
    for (var i = 0; i < 20 && links.saved.isEmpty; i++) {
      await Future<void>.delayed(Duration.zero);
    }

    expect(links.saved, hasLength(1));
    expect(links.saved.single.keys, [
      for (final t in tracks)
        if (t.id.isEven) t.id,
    ]);
    expect(links.saved.single.values.toSet(), {'selam'});
  });
}
