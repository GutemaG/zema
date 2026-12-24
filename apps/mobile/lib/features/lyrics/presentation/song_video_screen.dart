import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/lyrics_prefs.dart';
import '../../../app/not_found_screen.dart';
import '../../../app/theme/zema_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../account/application/account_providers.dart';
import '../../contribute/application/contribution_starts.dart';
import '../../contribute/application/moderation.dart';
import '../../contribute/application/recording.dart';
import '../../contribute/data/sync_player.dart';
import '../../contribute/presentation/start_contribution.dart';
import '../../contribute/presentation/video_player_box.dart';
import '../../player/application/player_providers.dart';
import '../application/song_video.dart';
import '../application/track_lyrics.dart';
import '../application/translations.dart';
import 'lyrics_view.dart';

/// A song's YouTube video over its lyrics, opened with Play video. Lyrics
/// timed for the video follow it; others are scrolled by hand.
///
/// It is above the shell, so that no mini player, menu or sheet of the tabs
/// covers YouTube's player (see [VideoSyncPlayer]). The video stops when the
/// page is left or covered, or Zema goes to the background.
class SongVideoScreen extends ConsumerWidget {
  const SongVideoScreen({
    super.key,
    required this.songId,
    required this.recordingId,
  });

  final String? songId;
  final String? recordingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final song = songId;
    final id = recordingId;
    if (song == null || id == null) return const NotFoundScreen();
    return switch (ref.watch(matchedSongLyricsProvider((song, id)))) {
      // Kept on screen while a newer version downloads.
      AsyncValue(value: final lyrics?) => switch (lyrics.recording) {
        final recording? when recording.id == id && isWatchable(recording) =>
          _SongVideo(key: ValueKey(id), lyrics: lyrics, recording: recording),
        _ => const NotFoundScreen(),
      },
      AsyncData() => const NotFoundScreen(),
      AsyncError(:final error) => Scaffold(
        appBar: AppBar(),
        body: SafeArea(child: LyricsUnavailable(error: error)),
      ),
      _ => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
    };
  }
}

class _SongVideo extends ConsumerStatefulWidget {
  const _SongVideo({super.key, required this.lyrics, required this.recording});

  final TrackLyrics lyrics;
  final Recording recording;

  @override
  ConsumerState<_SongVideo> createState() => _SongVideoState();
}

class _SongVideoState extends ConsumerState<_SongVideo> {
  late VideoSyncPlayer _player;
  late final AppLifecycleListener _lifecycle;
  var _subscriptions = <StreamSubscription<Object?>>[];
  VideoProblem? _problem;
  var _position = Duration.zero;

  /// This page is on top, and Zema in front.
  var _onTop = true;
  var _inFront = true;

  String get _videoId => widget.recording.youtubeId!;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onPause: () {
        _inFront = false;
        unawaited(_player.pause());
      },
      onResume: () => _inFront = true,
    );
    _open();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _onTop = ModalRoute.isCurrentOf(context) ?? true;
    if (!_onTop) unawaited(_player.pause());
  }

  void _open() {
    final player = _player = ref.read(videoSyncPlayerProvider)();
    _subscriptions = [
      player.positions.listen(_moved),
      player.playing.listen((playing) {
        // Only one thing plays at a time.
        if (!playing) return;
        unawaited(ref.read(audioHandlerProvider).pause());
        // It was only slow to load.
        if (_problem != null) setState(() => _problem = null);
      }),
      player.problems.listen((p) => setState(() => _problem = p)),
    ];
    unawaited(_load(player));
  }

  Future<void> _load(VideoSyncPlayer player) async {
    bool gone() => !mounted || player != _player;
    try {
      await player.load(Uri(scheme: 'youtube', path: _videoId));
      // Play video was the user's tap; not when they have since left.
      if (!gone() && _onTop && _inFront) await player.play();
    } on Object catch (e) {
      if (gone()) return;
      setState(
        () => _problem = e is VideoFailure ? e.problem : VideoProblem.other,
      );
    }
  }

  void _close() {
    for (final s in _subscriptions) {
      unawaited(s.cancel());
    }
    unawaited(_player.dispose());
  }

  void _retry() {
    _close();
    setState(() {
      _problem = null;
      _position = Duration.zero;
      _open();
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _close();
    super.dispose();
  }

  (int?, bool) _lineAt(Duration position) {
    final engine = widget.lyrics.synced?.engine;
    if (engine == null) return (null, false);
    final shift = ref.read(lyricsShiftProvider(widget.lyrics));
    return (
      engine.at(position, offset: shift).current,
      engine.isInstrumental(position, offset: shift),
    );
  }

  /// Rebuilds only when the line changes, not on every report.
  void _moved(Duration position) {
    final changed = _lineAt(position) != _lineAt(_position);
    _position = position;
    if (changed) setState(() {});
  }

  Future<void> _openInYoutube() async {
    await _player.pause();
    if (!mounted) return;
    await ref.read(openUrlProvider)(
      Uri.https('www.youtube.com', '/watch', {'v': _videoId}),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lyrics = widget.lyrics;
    final song = lyrics.song;
    final size = MediaQuery.sizeOf(context);
    final wide = size.width > size.height;
    return Scaffold(
      appBar: AppBar(title: Text(song.title)),
      body: SafeArea(
        // Beside each other on a phone turned sideways. The same Flex, so
        // turning it doesn't start the video again.
        child: Flex(
          direction: wide ? Axis.horizontal : Axis.vertical,
          children: [
            SizedBox(
              width: wide ? size.width / 2 : double.infinity,
              height: wide ? double.infinity : videoPlayerHeight(size),
              // Nothing may cover the player, so it goes while a dialog is
              // open.
              child: _onTop
                  ? _player.view()
                  : const ColoredBox(color: Colors.black),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_problem case final problem?)
                    _Problem(
                      problem: problem,
                      onRetry: problem == VideoProblem.offline ? _retry : null,
                    ),
                  _actions(context),
                  Expanded(child: _lines()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Under the player, where their tooltips can't cover it.
  Widget _actions(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final song = widget.lyrics.song;
    final display = ref.watch(lyricsDisplayProvider);
    final controller = ref.read(lyricsDisplayProvider.notifier);
    final canSync =
        widget.lyrics.synced == null &&
        ref.watch(accountsAvailableProvider) &&
        ref.watch(catalogEntryProvider(song.id)) != null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              children: [
                TextButton.icon(
                  icon: const Icon(Icons.open_in_new),
                  label: Text(l10n.reviewItemOpenYoutube),
                  onPressed: () => unawaited(_openInYoutube()),
                ),
                if (canSync)
                  TextButton.icon(
                    icon: const Icon(Icons.timer_outlined),
                    label: Text(l10n.contributeEntrySyncRecording),
                    onPressed: () => unawaited(
                      startContribution(
                        context,
                        ref,
                        draft: youtubeSyncDraft(song, known: widget.recording),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.lyricsTextSmaller,
            icon: const Icon(Icons.text_decrease),
            onPressed: display.canShrink
                ? () => unawaited(controller.stepScale(-1))
                : null,
          ),
          IconButton(
            tooltip: l10n.lyricsTextLarger,
            icon: const Icon(Icons.text_increase),
            onPressed: display.canGrow
                ? () => unawaited(controller.stepScale(1))
                : null,
          ),
        ],
      ),
    );
  }

  Widget _lines() {
    final lyrics = widget.lyrics;
    final synced = lyrics.synced;
    final shift = ref.watch(lyricsShiftProvider(lyrics));
    final display = ref.watch(lyricsDisplayProvider);
    final (current, instrumental) = _lineAt(_position);
    return LyricsLines(
      lines: lyrics.lines,
      synced: synced != null,
      compact: synced == null,
      current: current,
      instrumental: instrumental,
      musicBefore: synced?.engine.musicBefore ?? const {},
      translation: switch (display.translationLanguage) {
        final language? => ref.watch(
          songTranslationProvider((lyrics.song.id, language)),
        ),
        null => null,
      },
      display: display,
      onTapLine: synced == null
          ? null
          : (i) => unawaited(
              _player.seek(synced.engine.startOf(i, offset: shift)),
            ),
    );
  }
}

/// Why the video doesn't play, with Try again when that can help.
class _Problem extends StatelessWidget {
  const _Problem({required this.problem, this.onRetry});

  final VideoProblem problem;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        ZemaSpacing.screenSide,
        8,
        ZemaSpacing.screenSide,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(videoProblemText(l10n, problem)),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: Text(l10n.actionTryAgain)),
        ],
      ),
    );
  }
}
