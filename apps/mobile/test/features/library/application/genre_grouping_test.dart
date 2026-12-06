import 'package:flutter_test/flutter_test.dart';
import 'package:zema/features/library/application/genre_grouping.dart';
import 'package:zema_core/zema_core.dart';

import '../../../helpers/fake_library.dart';

var _nextId = 1;
Track _track(String title, {String? genre}) {
  final id = _nextId++;
  return Track.fromScan(
    id,
    scannedAudio(id, '/m/$id.mp3', title: title, genre: genre),
  );
}

void main() {
  test('groups by genre whatever the case; no genre comes last', () {
    final genres = groupGenres([
      _track('Selam', genre: 'Gospel'),
      _track('Abebe', genre: 'gospel '),
      _track('Tizita', genre: 'Traditional'),
      _track('Ambassel', genre: 'Gospel'),
      _track('Nameless'),
      _track('Blank', genre: '  '),
    ]);
    expect([for (final g in genres) g.name], ['Gospel', 'Traditional', null]);
    expect([for (final t in genres.first.tracks) t.title], [
      'Abebe',
      'Ambassel',
      'Selam',
    ]);
    expect(genres.last.tracks, hasLength(2));
  });
}
