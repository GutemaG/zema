import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/routes.dart';
import '../../../app/theme/player_backgrounds.dart';
import '../../../app/theme/zema_colors.dart';
import '../../../app/theme/zema_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../clips/application/clip_controller.dart';
import '../../contribute/application/own_copies.dart';
import '../../detection/application/lyrics_overlay_sync.dart';
import '../../detection/application/player_overlay.dart';
import '../../lyrics/application/lyrics_links.dart';
import '../../lyrics/application/lyrics_prefs.dart';
import '../../lyrics/application/track_lyrics.dart';
import '../../lyrics/presentation/match_lyrics_sheet.dart';
import '../../player/application/player_providers.dart';
import '../../player/presentation/queue_sheet.dart';
import '../../player/presentation/sleep_timer_sheet.dart';
import '../application/album_grouping.dart';
import '../application/favorites.dart';
import '../application/library_providers.dart';
import 'add_to_playlist_sheet.dart';
import 'widgets/track_art.dart';

/// Opens C03, the song menu, for [track]. From Now Playing ([inPlayer]) it
/// starts with the lyrics text size and the player's background, and also
/// has the queue and the sleep timer.
Future<void> showSongMenu(
  BuildContext context,
  Track track, {
  bool inPlayer = false,
}) {
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    // Opens part-way up on every phone; dragging up shows the rest, and
    // dragging down from the top of the list closes it.
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: inPlayer ? 0.8 : 0.6,
      minChildSize: 0.3,
      maxChildSize: 0.92,
      snap: true,
      builder: (_, scroll) => SongMenu(
        track: track,
        host: context,
        messenger: messenger,
        router: router,
        inPlayer: inPlayer,
        scrollController: scroll,
      ),
    ),
  );
}

/// The "More" button on a track row (and Now Playing) that opens C03.
class SongMenuButton extends StatelessWidget {
  const SongMenuButton({super.key, required this.track});

  final Track track;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      tooltip: l10n.songMenu(track.title),
      icon: Icon(Icons.more_vert, color: context.zemaColors.muted),
      onPressed: () => unawaited(showSongMenu(context, track)),
    );
  }
}

/// C03: what can be done with one song. Each action closes the menu first;
/// snackbars and navigation then happen on [host], the page that opened it.
/// Edit song info opens the song info page.
class SongMenu extends ConsumerWidget {
  const SongMenu({
    super.key,
    required this.track,
    required this.host,
    required this.messenger,
    required this.router,
    this.inPlayer = false,
    this.scrollController,
  });

  final Track track;
  final BuildContext host;

  /// [host]'s messenger and router, found when the menu opened: an action
  /// can take [host]'s row away while the menu is still closing.
  final ScaffoldMessengerState messenger;
  final GoRouter router;

  /// Scrolls the menu inside its draggable sheet.
  final ScrollController? scrollController;

  /// Opened from Now Playing: Lyrics and Background come first, then
  /// Queue and Sleep timer.
  final bool inPlayer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    final favorite = ref.watch(isFavoriteProvider(track.id));
    final sharing = ref.watch(audioShareServiceProvider);

    /// Closes the menu, then runs [action].
    VoidCallback close(Future<void> Function() action) => () {
      Navigator.of(context).pop();
      unawaited(action());
    };

    void notify(String message, {SnackBarAction? action}) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          // Undo is only offered briefly.
          SnackBar(content: Text(message), action: action, persist: false),
        );
    }

    Widget item(IconData icon, String label, VoidCallback onTap) => ListTile(
      leading: Icon(icon, color: colors.text),
      title: Text(label),
      onTap: onTap,
    );

    // Read up front: the actions run after the menu is gone.
    final player = ref.read(playerControllerProvider);
    final library = ref.read(libraryRepositoryProvider);
    final favorites = ref.read(favoritesControllerProvider);
    final lyrics = ref.read(lyricsLinksControllerProvider);
    final linkedSong = ref.watch(trackSongProvider(track.id)).value;
    final linked = linkedSong != null;
    final hasLyrics =
        linked || ref.watch(trackOwnCopyProvider(track.id)).value != null;
    final unsentDraft = ref
        .watch(trackLyricsProvider(track.id))
        .value
        ?.localDraftId;
    final overlay = ref.read(lyricsOverlayProvider);
    final choices = ref.read(overlayChoicesProvider.notifier);
    final queue = ref.read(playerStateProvider).value;
    return SafeArea(
      child: SingleChildScrollView(
        controller: scrollController,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                ZemaSpacing.screenSide,
                0,
                ZemaSpacing.screenSide,
                12,
              ),
              child: Row(
                children: [
                  TrackArt(track: track, size: 46),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            track.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium?.copyWith(
                              color: colors.text,
                            ),
                          ),
                        ),
                        Text(
                          track.artist ?? l10n.unknownArtist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: colors.line),
            if (unsentDraft != null)
              ListTile(
                leading: Icon(Icons.send_outlined, color: colors.text),
                title: Text(l10n.lyricsSendAction),
                subtitle: Text(l10n.lyricsNotSent),
                onTap: close(
                  () async =>
                      unawaited(router.push(AppRoutes.draft(unsentDraft))),
                ),
              ),
            if (inPlayer) ...[
              _SectionTitle(l10n.songDetailLyricsTab),
              const _TextSizes(),
              _SectionTitle(l10n.playerMenuBackground),
              _Backgrounds(track: track),
              _SectionTitle(l10n.playerMenuMore),
              item(
                Icons.queue_music,
                l10n.queueTitle,
                close(() async {
                  if (host.mounted) await showQueueSheet(host);
                }),
              ),
              item(
                Icons.bedtime_outlined,
                l10n.sleepTitle,
                close(() async {
                  if (host.mounted) await showSleepTimerSheet(host);
                }),
              ),
            ],
            item(
              Icons.playlist_play,
              l10n.songPlayNext,
              close(() async {
                await player.playNext(track);
                notify(l10n.songPlayingNext(track.title));
              }),
            ),
            item(
              Icons.queue_music,
              l10n.songAddToQueue,
              close(() async {
                await player.addToQueue(track);
                notify(l10n.songAddedToQueue(track.title));
              }),
            ),
            item(
              Icons.playlist_add,
              l10n.songAddToPlaylist,
              close(() async {
                if (host.mounted) await showAddToPlaylistSheet(host, track);
              }),
            ),
            item(
              favorite ? Icons.favorite : Icons.favorite_border,
              favorite ? l10n.songUnfavorite : l10n.songFavorite,
              close(() async {
                await favorites.set(track.id, favorite: !favorite);
                notify(
                  favorite
                      ? l10n.songUnfavorited(track.title)
                      : l10n.songFavorited(track.title),
                );
              }),
            ),
            item(
              Icons.edit_outlined,
              l10n.songInfoTitle,
              close(
                () async =>
                    unawaited(router.push(AppRoutes.songInfo(track.id))),
              ),
            ),
            if (linkedSong != null)
              item(
                Icons.article_outlined,
                l10n.songViewLyrics,
                close(
                  () async => router.go(
                    AppRoutes.song(
                      linkedSong.id,
                      base: AppRoutes.detailBase(
                        router.routerDelegate.currentConfiguration.uri.path,
                      ),
                    ),
                  ),
                ),
              ),
            if (hasLyrics && Platform.isAndroid)
              item(
                Icons.picture_in_picture_alt_outlined,
                l10n.songFloatLyrics,
                close(() async {
                  if (!await overlay.canShow()) {
                    await overlay.openSettings();
                    notify(l10n.songFloatLyricsAllow);
                    return;
                  }
                  choices.open(playerOverlayKey(track.id));
                  if (queue?.current?.id != track.id) {
                    if (queue == null || queue.queue.isEmpty) {
                      await player.playList([track]);
                    } else {
                      await player.playNext(track);
                      await player.next();
                    }
                  }
                  notify(l10n.songFloatLyricsOn);
                }),
              ),
            if (hasLyrics && ref.watch(clipEncoderProvider).isSupported)
              item(
                Icons.movie_outlined,
                l10n.songShareClip,
                close(
                  () async => unawaited(router.push(AppRoutes.clip(track.id))),
                ),
              ),
            item(
              Icons.lyrics_outlined,
              linked ? l10n.songChangeLyrics : l10n.songMatchLyrics,
              close(() async {
                if (!host.mounted) return;
                final song = await showMatchLyricsSheet(host, track);
                if (song != null) notify(l10n.songLyricsLinked(song.title));
              }),
            ),
            if (linked)
              item(
                Icons.link_off,
                l10n.songUnlinkLyrics,
                close(() async {
                  await lyrics.unlink(track);
                  notify(l10n.songLyricsUnlinked(track.title));
                }),
              ),
            item(
              Icons.album_outlined,
              l10n.songGoToAlbum,
              close(() async => router.go(AppRoutes.album(AlbumId.of(track)))),
            ),
            item(
              Icons.person_outline,
              l10n.songGoToArtist,
              close(() async => router.go(AppRoutes.artist(track.artist))),
            ),
            item(
              Icons.visibility_off_outlined,
              l10n.songHide,
              close(() async {
                await library.hideTrack(track.id);
                notify(
                  l10n.songHidden(track.title),
                  action: SnackBarAction(
                    label: l10n.actionUndo,
                    onPressed: () => unawaited(library.unhideTrack(track.id)),
                  ),
                );
              }),
            ),
            if (sharing.isSupported)
              item(
                Icons.share_outlined,
                l10n.songShare,
                close(() async {
                  if (!await sharing.share(track)) {
                    notify(l10n.songShareFailed);
                  }
                }),
              ),
          ],
        ),
      ),
    );
  }
}

/// A section's heading in the player's song menu.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    alignment: AlignmentDirectional.centerStart,
    padding: const EdgeInsets.fromLTRB(
      ZemaSpacing.screenSide,
      20,
      ZemaSpacing.screenSide,
      8,
    ),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: context.zemaColors.text,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}

/// The lyrics text size as three choices: small, medium and large.
class _TextSizes extends ConsumerWidget {
  const _TextSizes();

  static const _sizes = [0.9, 1.0, 1.3];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    final scale = ref.watch(lyricsDisplayProvider.select((d) => d.textScale));
    var chosen = 0;
    for (var i = 1; i < _sizes.length; i++) {
      if ((_sizes[i] - scale).abs() < (_sizes[chosen] - scale).abs()) {
        chosen = i;
      }
    }
    final labels = [
      l10n.lyricsTextSmall,
      l10n.lyricsTextMedium,
      l10n.lyricsTextLarge,
    ];
    return ListTile(
      title: Text(l10n.lyricsTextSize),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, size) in _sizes.indexed)
            Semantics(
              selected: i == chosen,
              child: Tooltip(
                message: labels[i],
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => unawaited(
                    ref.read(lyricsDisplayProvider.notifier).setScale(size),
                  ),
                  child: SizedBox.square(
                    dimension: ZemaSpacing.minTap,
                    child: Center(
                      child: Text(
                        'A',
                        style: textTheme.titleMedium?.copyWith(
                          fontSize: 16.0 + i * 7,
                          fontWeight: i == chosen
                              ? FontWeight.w800
                              : FontWeight.w500,
                          color: i == chosen ? colors.text : colors.faint,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The player's backgrounds as a row of swatches: the song's cover first,
/// then the gradients. Choosing one keeps the menu open.
class _Backgrounds extends ConsumerWidget {
  const _Backgrounds({required this.track});

  final Track track;

  static const _width = 92.0;
  static const _height = 124.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final chosen = ref.watch(lyricsDisplayProvider.select((d) => d.background));
    return SizedBox(
      height: _height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: ZemaSpacing.screenSide),
        itemCount: PlayerBackground.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final background = PlayerBackground.values[i];
          final gradient = background.gradient;
          final selected = background == chosen;
          return Semantics(
            button: true,
            selected: selected,
            label: gradient == null
                ? l10n.playerBackgroundCover
                : l10n.playerBackgroundColor(i),
            excludeSemantics: true,
            child: GestureDetector(
              onTap: () => unawaited(
                ref
                    .read(lyricsDisplayProvider.notifier)
                    .setBackground(background),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: SizedBox(
                  width: _width,
                  height: _height,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (gradient == null)
                        FittedBox(
                          fit: BoxFit.cover,
                          child: TrackArt(track: track, size: _height),
                        )
                      else
                        DecoratedBox(
                          decoration: BoxDecoration(gradient: gradient),
                        ),
                      if (selected)
                        Center(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: colors.primaryText,
                              shape: BoxShape.circle,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(
                                Icons.check,
                                size: 20,
                                color: colors.bg,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
