import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/backend/backend_providers.dart';
import '../../account/application/account_providers.dart';

/// The signed-in user's level and points; null signed out, offline, or
/// without a backend.
final standingProvider = FutureProvider<Standing?>((ref) async {
  final userId = ref.watch(authUserProvider.select((u) => u.value?.id));
  final repository = ref.watch(contributionRepositoryProvider);
  if (userId == null || repository == null) return null;
  try {
    return await repository.standing();
  } on ZemaFailure {
    return null;
  }
});

/// The signed-in user's level; New until it is known.
final contributorLevelProvider = Provider<ContributorLevel>(
  (ref) =>
      ref.watch(standingProvider).value?.level ?? ContributorLevel.newcomer,
);

/// The backend's thresholds; the defaults offline.
final contributionSettingsProvider = FutureProvider<ContributionSettings>((
  ref,
) async {
  final catalog = ref.watch(catalogRepositoryProvider);
  if (catalog == null) return ContributionSettings.defaults;
  try {
    return await catalog.contributionSettings();
  } on ZemaFailure {
    return ContributionSettings.defaults;
  }
});

/// The state of each part of catalog song [songId]; empty (all open)
/// offline.
final partStatesProvider = FutureProvider.autoDispose
    .family<Map<String, PartState>, String>((ref, songId) async {
      final catalog = ref.watch(catalogRepositoryProvider);
      if (catalog == null) return const {};
      try {
        return await catalog.partStates(songId);
      } on ZemaFailure {
        return const {};
      }
    });

/// The signed-in user's points, newest first.
final pointsProvider = FutureProvider.autoDispose<List<PointsEntry>>((
  ref,
) async {
  final userId = ref.watch(authUserProvider.select((u) => u.value?.id));
  final repository = ref.watch(contributionRepositoryProvider);
  if (userId == null || repository == null) return const [];
  return repository.points();
});

/// What sending [draft] does for the signed-in user; null while unknown.
final sendOutcomeProvider = Provider.autoDispose
    .family<SendOutcome?, ContributionDraft>((ref, draft) {
      if (ref.watch(standingProvider).value == null) return null;
      final level = ref.watch(contributorLevelProvider);
      final songId = draft.songId;
      final key = switch (draft.kind) {
        ContributionKind.editLyrics => PartKey.lyrics,
        ContributionKind.syncTiming => switch (draft.recording?.id) {
          final id? => PartKey.sync(id),
          null => null,
        },
        _ => null,
      };
      final part = songId == null || key == null
          ? null
          : ref.watch(partStatesProvider(songId)).value?[key];
      return sendOutcome(level: level, part: part);
    });

/// Catalog songs someone should work on, most fetched first; with
/// [language] (the app's, unless Amharic, the catalog's own), songs without
/// a translation into it too. Empty offline.
final wantedSongsProvider = FutureProvider.autoDispose
    .family<List<WantedSong>, String?>((ref, language) async {
      final catalog = ref.watch(catalogRepositoryProvider);
      if (catalog == null) return const [];
      try {
        return await catalog.wanted(language: language);
      } on ZemaFailure {
        return const [];
      }
    });

/// Who made each part of catalog song [songId]; empty offline.
final songCreditsProvider = FutureProvider.autoDispose
    .family<SongCredits, String>((ref, songId) async {
      final catalog = ref.watch(catalogRepositoryProvider);
      if (catalog == null) return SongCredits.empty;
      try {
        return await catalog.credits(songId);
      } on ZemaFailure {
        return SongCredits.empty;
      }
    });
