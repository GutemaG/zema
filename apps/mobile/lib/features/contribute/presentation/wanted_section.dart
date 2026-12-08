import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/routes.dart';
import '../../../app/theme/zema_colors.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../library/application/library_providers.dart';
import '../../lyrics/application/lyrics_links.dart';
import '../application/contribution_starts.dart';
import '../application/drafts.dart';
import '../application/own_copies.dart';
import '../application/trust.dart';
import 'start_contribution.dart';

/// How many of each list Contribute shows.
const wantedShown = 5;

/// What a wanted song needs, as a line.
String wantedNeedName(AppLocalizations l10n, WantedNeed need) => switch (need) {
  WantedNeed.reported => l10n.wantedReported,
  WantedNeed.resync => l10n.wantedResync,
  WantedNeed.sync => l10n.wantedSync,
  WantedNeed.translation => l10n.wantedTranslation,
};

/// Contribute's Wanted: tracks on this phone without lyrics and not started
/// yet (each opens a new song), then catalog songs that need work (each
/// opens the song, where Sync, Edit and Translate are). Nothing when there
/// is none.
class WantedSection extends ConsumerWidget {
  const WantedSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    final language = Localizations.localeOf(context).languageCode;
    final links = ref.watch(lyricsLinksProvider).value;
    final started = {
      for (final saved in ref.watch(draftsProvider).value ?? const [])
        ?saved.draft.trackId,
      for (final copy in ref.watch(ownCopiesProvider).value ?? const [])
        ?copy.trackId,
    };
    final tracks = [
      if (links != null)
        for (final t
            in ref.watch(libraryTracksProvider).value ?? const <Track>[])
          if (!links.containsKey(t.id) && !started.contains(t.id)) t,
    ].take(wantedShown).toList();
    final wanted = ref.watch(
      wantedSongsProvider(language == 'am' ? null : language),
    );
    final songs = (wanted.value ?? const <WantedSong>[])
        .take(wantedShown)
        .toList();
    if (tracks.isEmpty && songs.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(
          l10n.wantedTitle.toUpperCase(),
          style: textTheme.labelMedium?.copyWith(
            color: colors.muted,
            letterSpacing: 1,
          ),
        ),
        Text(
          l10n.wantedHint,
          style: textTheme.bodySmall?.copyWith(color: colors.muted),
        ),
        const SizedBox(height: 4),
        for (final track in tracks)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.edit_note),
            title: Text(
              track.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(l10n.wantedNeedsLyrics),
            onTap: () =>
                startContribution(context, ref, draft: newSongDraftFor(track)),
          ),
        for (final song in songs)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(switch (song.need) {
              WantedNeed.reported => Icons.flag_outlined,
              WantedNeed.resync || WantedNeed.sync => Icons.touch_app_outlined,
              WantedNeed.translation => Icons.translate,
            }),
            title: Text(
              song.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              [?song.artist, wantedNeedName(l10n, song.need)].join(' · '),
            ),
            onTap: () => context.push<void>(
              AppRoutes.song(song.songId, base: AppRoutes.contribute),
            ),
          ),
      ],
    );
  }
}
