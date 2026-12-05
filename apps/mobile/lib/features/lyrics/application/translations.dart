import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/database/drafts_dao.dart';
import '../../../app/database/own_copies_dao.dart';
import '../../catalog/data/catalog_lyrics_repository.dart';
import '../../contribute/application/drafts.dart';
import '../../contribute/application/own_copies.dart';
import 'lyrics_links.dart';
import 'lyrics_prefs.dart';
import 'track_lyrics.dart';

final _log = Logger('lyrics.translations');

/// The catalog's translation of song `key.$1` into language `key.$2`, or
/// null; read from the song's cached document, so it works offline once
/// the song was opened.
final catalogTranslationProvider =
    FutureProvider.family<SongTranslation?, (String, String)>((ref, key) async {
      final (songId, language) = key;
      try {
        await ref.watch(songProvider(songId).future);
        final document = await ref
            .watch(lyricsRepositoryProvider)
            .document(songId);
        return document?.translation(language);
      } on ZemaFailure catch (e) {
        _log.info('No translation of $songId: ${e.message}');
        return null;
      }
    });

/// The translation of song `key.$1` into language `key.$2`: the user's
/// own, newest first (one sent and waiting for review, else one not sent
/// yet with lines in it), else the catalog's; null when there is none.
final songTranslationProvider =
    Provider.family<SongTranslation?, (String, String)>((ref, key) {
      final (songId, language) = key;
      bool same(SongTranslation? t) =>
          t != null && t.language == language && t.lines.isNotEmpty;
      for (final copy
          in ref.watch(ownCopiesProvider).value ?? const <OwnCopy>[]) {
        if (copy.kind == ContributionKind.translation &&
            copy.song.id == songId &&
            same(copy.translation)) {
          return copy.translation;
        }
      }
      for (final saved
          in ref.watch(draftsProvider).value ?? const <SavedDraft>[]) {
        final draft = saved.draft;
        if (draft.kind == ContributionKind.translation &&
            draft.songId == songId &&
            same(draft.translation)) {
          return draft.translation;
        }
      }
      return ref.watch(catalogTranslationProvider(key)).value;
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
