import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/zema_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../player/application/player_providers.dart';
import '../application/library_groups.dart';
import 'genres_view.dart';
import 'song_menu.dart';
import 'widgets/play_shuffle_bar.dart';
import 'widgets/track_row.dart';

/// A genre's songs, with Play and Shuffle. [name] null is "Unknown genre".
/// Says so when the genre is no longer in the library.
class GenreScreen extends ConsumerWidget {
  const GenreScreen({super.key, required this.name});

  final String? name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final genres = ref.watch(genresProvider);
    final genre = genres.value
        ?.where((g) => g.name?.toLowerCase() == name?.toLowerCase())
        .firstOrNull;
    final currentId = ref.watch(currentTrackProvider.select((t) => t?.id));
    final player = ref.read(playerControllerProvider);
    return Scaffold(
      appBar: AppBar(title: Text(genre == null ? '' : genreName(l10n, genre))),
      body: switch (genres) {
        AsyncData() when genre != null => CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: PlayShuffleBar(
                label: l10n.librarySongCount(genre.tracks.length),
                tracks: genre.tracks,
              ),
            ),
            SliverFixedExtentList(
              itemExtent: TrackRow.height,
              delegate: SliverChildBuilderDelegate(
                childCount: genre.tracks.length,
                (context, index) {
                  final track = genre.tracks[index];
                  return TrackRow(
                    key: ValueKey(track.id),
                    track: track,
                    isCurrent: track.id == currentId,
                    onTap: () =>
                        unawaited(player.playList(genre.tracks, start: index)),
                    trailing: SongMenuButton(track: track),
                  );
                },
              ),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: ZemaSpacing.screenSide),
            ),
          ],
        ),
        AsyncData() => EmptyState(
          kind: EmptyStateKind.empty,
          icon: Icons.category_outlined,
          title: l10n.genreGoneTitle,
          message: l10n.genreGoneMessage,
        ),
        AsyncError() => EmptyState(
          kind: EmptyStateKind.error,
          title: l10n.libraryScanFailedTitle,
          message: l10n.libraryScanFailedMessage,
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}
