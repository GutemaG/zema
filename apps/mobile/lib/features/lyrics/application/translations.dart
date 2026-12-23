import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/database/drafts_dao.dart';
import '../../../app/database/own_copies_dao.dart';
import '../../catalog/data/catalog_lyrics_repository.dart';
import '../../contribute/application/drafts.dart';
import '../../contribute/application/own_copies.dart';
import '../../../app/lyrics_prefs.dart';
import 'lyrics_links.dart';
import 'track_lyrics.dart';

final _log = Logger('lyrics.translations');

/// The catalog's translations of song [songId], one per language; read
/// from the song's cached document, so they work offline once the song was
/// opened. Empty when there are none or the song can't be read.
final catalogTranslationsProvider =
    FutureProvider.family<List<SongTranslation>, String>((ref, songId) async {
      try {
        await ref.watch(songProvider(songId).future);
        final document = await ref
            .watch(lyricsRepositoryProvider)
            .document(songId);
        return document?.translations ?? const [];
      } on ZemaFailure catch (e) {
        _log.info('No translations of $songId: ${e.message}');
        return const [];
      }
    });

/// The catalog's translation of song `key.$1` into language `key.$2`, or
/// null.
final catalogTranslationProvider =
    FutureProvider.family<SongTranslation?, (String, String)>((ref, key) async {
      final (songId, language) = key;
      final all = await ref.watch(catalogTranslationsProvider(songId).future);
      return all.where((t) => t.language == language).firstOrNull;
    });

/// The user's own translations of song [songId] with lines in them, newest
/// first: those sent and waiting for review, then those not sent yet.
List<SongTranslation> _own(Ref ref, String songId) => [
  for (final copy in ref.watch(ownCopiesProvider).value ?? const <OwnCopy>[])
    if (copy.kind == ContributionKind.translation && copy.song.id == songId)
      if (copy.translation case final t? when t.lines.isNotEmpty) t,
  for (final saved in ref.watch(draftsProvider).value ?? const <SavedDraft>[])
    if (saved.draft.kind == ContributionKind.translation &&
        saved.draft.songId == songId)
      ...saved.draft.translatedLanguages,
];

/// The languages song [songId] can be shown in: the catalog's translations
/// and the user's own, each once.
final songTranslationLanguagesProvider = Provider.family<List<String>, String>((
  ref,
  songId,
) {
  final catalog = ref.watch(catalogTranslationsProvider(songId)).value;
  return {
    for (final t in _own(ref, songId)) t.language,
    for (final t in catalog ?? const <SongTranslation>[]) t.language,
  }.toList();
});

/// The translation of song `key.$1` into language `key.$2`: the user's
/// own, newest first (one sent and waiting for review, else one not sent
/// yet with lines in it), else the catalog's; null when there is none.
final songTranslationProvider =
    Provider.family<SongTranslation?, (String, String)>((ref, key) {
      final (songId, language) = key;
      return _own(
            ref,
            songId,
          ).where((t) => t.language == language).firstOrNull ??
          ref.watch(catalogTranslationProvider(key)).value;
    });

/// The translation shown under track [trackId]'s lyrics, in the language
/// the listener chose (see [songTranslationProvider]); null when none is
/// chosen or there is none.
final trackTranslationProvider = Provider.family<SongTranslation?, int>((
  ref,
  trackId,
) {
  final language = ref.watch(
    lyricsDisplayProvider.select((d) => d.translationLanguage),
  );
  if (language == null) return null;
  final song = ref.watch(trackLyricsProvider(trackId)).value?.song;
  if (song == null || song.id.isEmpty) return null;
  return ref.watch(songTranslationProvider((song.id, language)));
});
