import 'dart:async';
import 'dart:io';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/features.dart';
import '../../../app/routes.dart';
import '../../../app/theme/palette_provider.dart';
import '../../../app/theme/player_backgrounds.dart';
import '../../../app/theme/zema_colors.dart';
import '../../../app/theme/zema_spacing.dart';
import '../../../app/theme/zema_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/format_duration.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../library/application/artwork_provider.dart';
import '../../library/application/song_info.dart';
import '../../library/presentation/song_menu.dart';
import '../../library/presentation/widgets/track_art.dart';
import '../../lyrics/application/track_lyrics.dart';
import '../../lyrics/presentation/lyrics_contribute_sheet.dart';
import '../../lyrics/presentation/translation_language_sheet.dart';
import '../../lyrics/presentation/lyrics_view.dart';
import '../../lyrics/presentation/song_credits.dart';
import '../../../app/lyrics_prefs.dart';
import '../application/player_providers.dart';
import '../data/player_snapshot.dart';
import '../data/sleep_timer.dart';
import 'player_progress.dart';
import 'sleep_timer_sheet.dart';

/// Whether the transport controls are put away, so the lyrics fill Now
/// Playing. Lasts for the session.
final nowPlayingFullScreenProvider =
    NotifierProvider<NowPlayingFullScreen, bool>(NowPlayingFullScreen.new);

class NowPlayingFullScreen extends Notifier<bool> {
  @override
  bool build() => false;

  void set({required bool on}) => state = on;
}

/// S08, lyrics first: the song's title, artist and small cover at the top,
/// its lyrics filling the screen over the dimmed, blurred cover, and under
/// them the seek bar, transport controls, lyrics options, Contribute and
/// the song menu. Dragging the handle down puts the controls away. Closes
/// with the back arrow, back, or a swipe down. Over a gradient background
/// (chosen in the song menu) it is all white (see [PlayerBackground]).
class NowPlayingScreen extends ConsumerWidget {
  const NowPlayingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final background = ref.watch(
      lyricsDisplayProvider.select((d) => d.background),
    );
    const player = _Player();
    final colors = background.palette;
    if (colors == null) return player;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: _SheetHost(
        host: context,
        child: Theme(
          data: buildThemeWith(
            colors,
            inverse: ref.watch(paletteProvider).light,
            brightness: Brightness.dark,
          ),
          child: player,
        ),
      ),
    );
  }
}

/// Where sheets opened from the player take their look: outside a
/// gradient's white colours, so they look as everywhere else.
class _SheetHost extends InheritedWidget {
  const _SheetHost({required this.host, required super.child});

  final BuildContext host;

  /// The context to open a sheet from, for [context] inside the player.
  static BuildContext of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_SheetHost>()?.host ?? context;

  @override
  bool updateShouldNotify(_SheetHost old) => host != old.host;
}

class _Player extends ConsumerWidget {
  const _Player();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final listen = ref.watch(listenEnabledProvider);
    final colors = context.zemaColors;
    final snapshot = ref.watch(playerStateProvider).value;
    final track = snapshot?.current;
    final fullScreen = track != null && ref.watch(nowPlayingFullScreenProvider);

    void close() => Navigator.of(context).maybePop();

    return PopScope(
      // Back brings the controls back first.
      canPop: !fullScreen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          ref.read(nowPlayingFullScreenProvider.notifier).set(on: false);
        }
      },
      child: Scaffold(
        backgroundColor: colors.bg,
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (track != null) _Backdrop(track: track),
            SafeArea(
              child: GestureDetector(
                onVerticalDragEnd: (details) {
                  if ((details.primaryVelocity ?? 0) > 400) close();
                },
                child: Column(
                  children: [
                    _Header(track: track, onClose: close),
                    Expanded(
                      child: snapshot == null || track == null
                          ? EmptyState(
                              kind: EmptyStateKind.empty,
                              icon: Icons.music_off_rounded,
                              title: l10n.playerNothingTitle,
                              message: l10n.playerNothingMessage,
                              actionLabel: listen ? l10n.listenTitle : null,
                              onAction: listen
                                  ? () => context.push(AppRoutes.listen)
                                  : null,
                            )
                          : _Body(snapshot: snapshot, track: track),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The chosen gradient, or [track]'s cover blurred and dimmed to sit
/// behind the lyrics; a gradient of the palette when it has none.
class _Backdrop extends ConsumerWidget {
  const _Backdrop({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.zemaColors;
    final chosen = ref.watch(
      lyricsDisplayProvider.select((d) => d.background.gradient),
    );
    if (chosen != null) {
      return ExcludeSemantics(
        child: DecoratedBox(decoration: BoxDecoration(gradient: chosen)),
      );
    }
    final cover = ref.watch(
      coversProvider.select((covers) => covers.value?[track.id]),
    );
    final bytes = cover != null
        ? null
        : ref.watch(artworkProvider(track.mediaStoreId)).value;
    final ImageProvider? image = cover != null
        ? ResizeImage(FileImage(File(cover)), width: 200)
        : bytes != null
        ? ResizeImage(MemoryImage(bytes), width: 200)
        : null;
    return ExcludeSemantics(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: image == null
            ? DecoratedBox(
                key: const ValueKey('gradient'),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [colors.bg, colors.surface],
                  ),
                ),
              )
            : Stack(
                key: ValueKey(cover ?? track.mediaStoreId),
                fit: StackFit.expand,
                children: [
                  ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                    child: Image(
                      image: image,
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                  ColoredBox(color: colors.bg.withValues(alpha: 0.72)),
                ],
              ),
      ),
    );
  }
}

/// Back, then [track]'s small cover, title and artist, who made the
/// lyrics, and the time left while a sleep timer runs.
class _Header extends StatelessWidget {
  const _Header({required this.track, required this.onClose});

  final Track? track;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    final track = this.track;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, ZemaSpacing.screenSide, 4),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.playerClose,
            icon: Icon(Icons.arrow_back, color: colors.text),
            onPressed: onClose,
          ),
          if (track != null) ...[
            const SizedBox(width: 4),
            TrackArt(track: track, size: 44, radius: 6),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      track.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        color: colors.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    track.artist ?? l10n.unknownArtist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(color: colors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            CreditsPill(
              trackId: track.id,
              onOpen: (credits) => openCredits(_SheetHost.of(context), credits),
            ),
            const _SleepChip(),
          ],
        ],
      ),
    );
  }
}

/// While a sleep timer runs, the time left (or "End of song"); tapping it
/// opens the sleep timer.
class _SleepChip extends ConsumerWidget {
  const _SleepChip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final timer = ref.watch(sleepTimerProvider);
    if (timer == null) return const SizedBox.shrink();
    final label = switch (timer) {
      final TimedSleep timed => SleepCountdown(
        timer: timed,
        builder: (context, left) => Text(formatDuration(left)),
      ),
      EndOfTrackSleep() => Text(l10n.sleepEndOfSongShort),
    };
    return Tooltip(
      message: l10n.sleepTitle,
      child: TextButton.icon(
        style: TextButton.styleFrom(foregroundColor: colors.primaryText),
        onPressed: () => unawaited(showSleepTimerSheet(_SheetHost.of(context))),
        icon: const Icon(Icons.bedtime),
        label: label,
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.snapshot, required this.track});

  final PlayerSnapshot snapshot;
  final Track track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fullScreen = ref.watch(nowPlayingFullScreenProvider);
    final controller = ref.read(nowPlayingFullScreenProvider.notifier);
    return Column(
      children: [
        Expanded(
          // A new view per track, so it starts at the top.
          child: LyricsView(key: ValueKey(track.id), track: track),
        ),
        if (!fullScreen) _SyncInvite(track: track),
        _Handle(
          hidden: fullScreen,
          onHidden: (hidden) => controller.set(on: hidden),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: fullScreen
              ? const SizedBox(width: double.infinity, height: 8)
              : Column(
                  children: [
                    SeekBar(duration: snapshot.duration ?? track.duration),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                      child: _Controls(snapshot: snapshot),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        ZemaSpacing.screenSide,
                        4,
                        ZemaSpacing.screenSide,
                        12,
                      ),
                      child: _BottomActions(track: track),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// Over lyrics without timings: an invitation to sync them, until it is
/// put away.
class _SyncInvite extends ConsumerWidget {
  const _SyncInvite({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lyrics = ref.watch(trackLyricsProvider(track.id)).value;
    if (lyrics == null ||
        ref.watch(syncInviteDismissedProvider).contains(track.id)) {
      return const SizedBox.shrink();
    }
    final sync = lyricsSyncAction(context, ref, track, lyrics);
    if (sync == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(
        ZemaSpacing.screenSide,
        8,
        ZemaSpacing.screenSide,
        0,
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(ZemaRadius.large),
        boxShadow: [BoxShadow(color: colors.shadow, blurRadius: 16)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.playerSyncInvite,
            style: textTheme.titleMedium?.copyWith(
              color: colors.text,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          OverflowBar(
            alignment: MainAxisAlignment.end,
            overflowAlignment: OverflowBarAlignment.end,
            spacing: 8,
            children: [
              TextButton(
                onPressed: () => ref
                    .read(syncInviteDismissedProvider.notifier)
                    .dismiss(track.id),
                child: Text(l10n.signInPromptNotNow),
              ),
              FilledButton(
                onPressed: sync,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  shape: const StadiumBorder(),
                ),
                child: Text(l10n.playerSyncAction),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The grab handle over the controls: dragging down (or tapping) puts them
/// away, dragging up (or tapping) brings them back.
class _Handle extends StatefulWidget {
  const _Handle({required this.hidden, required this.onHidden});

  final bool hidden;
  final ValueChanged<bool> onHidden;

  @override
  State<_Handle> createState() => _HandleState();
}

class _HandleState extends State<_Handle> {
  /// How far the current drag has gone, down positive.
  var _dragged = 0.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    return Semantics(
      button: true,
      label: widget.hidden ? l10n.lyricsExitFullScreen : l10n.lyricsFullScreen,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => widget.onHidden(!widget.hidden),
        onVerticalDragStart: (_) => _dragged = 0,
        onVerticalDragUpdate: (details) => _dragged += details.delta.dy,
        onVerticalDragEnd: (details) {
          final velocity = details.primaryVelocity ?? 0;
          if (_dragged > 16 || velocity > 200) widget.onHidden(true);
          if (_dragged < -16 || velocity < -200) widget.onHidden(false);
        },
        child: SizedBox(
          width: double.infinity,
          height: ZemaSpacing.minTap,
          child: Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: colors.muted.withValues(alpha: colors.muted.a * 0.5),
                borderRadius: BorderRadius.circular(ZemaRadius.pill),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Translation (when there are lyrics), Contribute (when there is
/// something to do with them, or their status to see) and the song menu.
class _BottomActions extends ConsumerWidget {
  const _BottomActions({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final lyrics = switch (ref.watch(trackLyricsProvider(track.id)).value) {
      final TrackLyrics l when l.lines.isNotEmpty => l,
      _ => null,
    };
    final actions = lyrics == null
        ? const <LyricsContributeAction>[]
        : lyricsContributeActions(context, ref, track, lyrics);
    final translate = lyrics == null
        ? null
        : lyricsTranslateAction(context, ref, track, lyrics);
    final style = IconButton.styleFrom(
      backgroundColor: colors.line.withValues(alpha: colors.line.a * 0.7),
      foregroundColor: colors.text,
      fixedSize: const Size.square(52),
    );
    return Row(
      children: [
        SizedBox.square(
          dimension: 52,
          child: lyrics == null
              ? null
              : IconButton(
                  tooltip: l10n.lyricsTranslation,
                  style: style,
                  icon: const Icon(Icons.translate),
                  onPressed: () => unawaited(
                    showLyricsTranslationSheet(
                      _SheetHost.of(context),
                      ref,
                      lyrics,
                      onTranslate: translate,
                    ),
                  ),
                ),
        ),
        Expanded(
          child: Center(
            child:
                lyrics == null ||
                    (actions.isEmpty && lyricsStatus(l10n, lyrics).isEmpty)
                ? null
                : FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.line.withValues(
                        alpha: colors.line.a * 0.7,
                      ),
                      foregroundColor: colors.text,
                      minimumSize: const Size(0, 52),
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      textStyle: Theme.of(context).textTheme.titleMedium,
                    ),
                    onPressed: () => unawaited(
                      showLyricsContributeSheet(
                        _SheetHost.of(context),
                        lyrics,
                        actions,
                      ),
                    ),
                    child: Text(l10n.navContribute),
                  ),
          ),
        ),
        IconButton(
          tooltip: l10n.songMenu(track.title),
          style: style,
          icon: const Icon(Icons.more_horiz),
          onPressed: () => unawaited(
            showSongMenu(_SheetHost.of(context), track, inPlayer: true),
          ),
        ),
      ],
    );
  }
}

class _Controls extends ConsumerWidget {
  const _Controls({required this.snapshot});

  final PlayerSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final player = ref.read(playerControllerProvider);
    final repeatOn = snapshot.repeat != QueueRepeat.off;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          tooltip: snapshot.shuffle
              ? l10n.playerShuffleOn
              : l10n.playerShuffleOff,
          isSelected: snapshot.shuffle,
          icon: Icon(
            Icons.shuffle,
            color: snapshot.shuffle ? colors.primaryText : colors.muted,
          ),
          onPressed: () => unawaited(player.toggleShuffle()),
        ),
        IconButton(
          tooltip: l10n.playerPrevious,
          iconSize: 36,
          icon: Icon(Icons.skip_previous, color: colors.text),
          onPressed: () => unawaited(player.previous()),
        ),
        SizedBox.square(
          dimension: 68,
          child: IconButton.filled(
            tooltip: snapshot.playing ? l10n.playerPause : l10n.playerPlay,
            iconSize: 38,
            style: IconButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
            ),
            icon: Icon(snapshot.playing ? Icons.pause : Icons.play_arrow),
            onPressed: () => unawaited(player.togglePlay()),
          ),
        ),
        IconButton(
          tooltip: l10n.playerNext,
          iconSize: 36,
          icon: Icon(Icons.skip_next, color: colors.text),
          onPressed: () => unawaited(player.next()),
        ),
        IconButton(
          tooltip: switch (snapshot.repeat) {
            QueueRepeat.off => l10n.playerRepeatOff,
            QueueRepeat.all => l10n.playerRepeatAll,
            QueueRepeat.one => l10n.playerRepeatOne,
          },
          isSelected: repeatOn,
          icon: Icon(
            snapshot.repeat == QueueRepeat.one
                ? Icons.repeat_one
                : Icons.repeat,
            color: repeatOn ? colors.primaryText : colors.muted,
          ),
          onPressed: () => unawaited(player.cycleRepeat()),
        ),
      ],
    );
  }
}
