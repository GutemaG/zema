import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme/zema_colors.dart';
import '../../../app/theme/zema_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/empty_state.dart';
import '../application/genre_grouping.dart';
import '../application/library_groups.dart';

/// The name to show for [genre].
String genreName(AppLocalizations l10n, Genre genre) =>
    genre.name ?? l10n.unknownGenre;

/// Every genre with its song count; one opens its songs.
class GenresView extends ConsumerWidget {
  const GenresView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    return switch (ref.watch(genresProvider)) {
      AsyncData(:final value) when value.isNotEmpty => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ZemaSpacing.screenSide,
              12,
              ZemaSpacing.screenSide,
              4,
            ),
            child: Text(
              l10n.genreCount(value.length),
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: colors.muted),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemExtent: ZemaSpacing.listRow,
              itemCount: value.length,
              itemBuilder: (context, index) {
                final genre = value[index];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: ZemaSpacing.screenSide,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: colors.tile,
                    foregroundColor: colors.tileFg,
                    child: const Icon(Icons.category_outlined),
                  ),
                  title: Text(
                    genreName(l10n, genre),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(l10n.librarySongCount(genre.tracks.length)),
                  onTap: () =>
                      unawaited(context.push(AppRoutes.genre(genre.name))),
                );
              },
            ),
          ),
        ],
      ),
      AsyncData() => EmptyState(
        kind: EmptyStateKind.empty,
        icon: Icons.category_outlined,
        title: l10n.genresEmptyTitle,
        message: l10n.genresEmptyMessage,
      ),
      AsyncError() => EmptyState(
        kind: EmptyStateKind.error,
        title: l10n.libraryScanFailedTitle,
        message: l10n.libraryScanFailedMessage,
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}
