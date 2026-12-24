import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/theme/zema_colors.dart';
import '../../../app/theme/zema_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../contribute/application/contribution_starts.dart';
import '../../contribute/presentation/start_contribution.dart';
import '../../identify/application/track_sound_links.dart';
import '../../player/application/player_providers.dart';
import '../../../app/lyrics_prefs.dart';
import '../application/lyrics_links.dart';
import '../application/track_lyrics.dart';
import '../application/translations.dart';

/// The lyrics of [track] (C06): the line being sung highlighted and kept in
/// view, the others dim; tapping a line seeks to it. Plain lyrics show
/// without highlight; a track without lyrics invites the user to add them;
/// lyrics that can't be downloaded show C07 with Try again.
class LyricsView extends ConsumerWidget {
  const LyricsView({super.key, required this.track});

  final Track track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(trackLyricsProvider(track.id))) {
      AsyncData(value: final lyrics?) when lyrics.lines.isNotEmpty => _Lines(
        track: track,
        lyrics: lyrics,
      ),
      AsyncData() => NoLyrics(track: track),
      AsyncError(:final error) => LyricsUnavailable(error: error),
      _ => const SizedBox.shrink(),
    };
  }
}

/// Whose lyrics these are, when they aren't the catalog's (waiting for
/// review, or not sent yet), and "Not synced" for plain lyrics; empty
/// for synced catalog lyrics.
String lyricsStatus(AppLocalizations l10n, TrackLyrics lyrics) => [
  if (lyrics.pending) l10n.lyricsPendingReview,
  if (lyrics.localDraftId != null) l10n.lyricsNotSent,
  if (lyrics.synced == null) l10n.lyricsNotSynced,
].join(' · ');

/// C07 for lyrics that couldn't be loaded: offline for a
/// [NetworkFailure], an error otherwise. Try again downloads again.
class LyricsUnavailable extends ConsumerWidget {
  const LyricsUnavailable({super.key, required this.error});

  final Object error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final offline = error is NetworkFailure;
    return EmptyState(
      kind: offline ? EmptyStateKind.offline : EmptyStateKind.error,
      title: offline ? l10n.lyricsOfflineTitle : l10n.lyricsLoadFailedTitle,
      message: offline
          ? l10n.lyricsOfflineMessage
          : l10n.lyricsLoadFailedMessage,
      actionLabel: l10n.actionTryAgain,
      // Nothing remembers a failure, so this fetches again.
      onAction: () => ref.invalidate(songProvider),
    );
  }
}

/// The "No lyrics" state: an invitation to be the first to add them, with
/// one Add lyrics button (Match lyrics is in the song menu).
class NoLyrics extends ConsumerWidget {
  const NoLyrics({super.key, required this.track});

  final Track track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.playerNoLyricsInvite,
              textAlign: TextAlign.center,
              style: textTheme.headlineSmall?.copyWith(color: colors.text),
            ),
            if (ref.watch(identifyingTrackProvider) == track.id) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox.square(
                    dimension: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      l10n.playerFindingLyrics,
                      style: textTheme.bodySmall?.copyWith(color: colors.muted),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: colors.line,
                foregroundColor: colors.text,
                minimumSize: const Size(0, 52),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                textStyle: textTheme.titleMedium,
              ),
              icon: const Icon(Icons.add),
              label: Text(l10n.contributeAddLyrics),
              onPressed: () => unawaited(
                startContribution(context, ref, draft: newSongDraftFor(track)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// [lyrics] for [track], following the main player: the current line
/// lights up, and tapping a synced line seeks to it.
class _Lines extends ConsumerWidget {
  const _Lines({required this.track, required this.lyrics});

  final Track track;
  final TrackLyrics lyrics;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final synced = lyrics.synced;
    final shift = ref.watch(lyricsShiftProvider(lyrics));
    return LyricsLines(
      lines: lyrics.lines,
      synced: synced != null,
      current: ref.watch(currentLineProvider(track.id)),
      instrumental: ref.watch(instrumentalProvider(track.id)),
      musicBefore: synced?.engine.musicBefore ?? const {},
      translation: ref.watch(trackTranslationProvider(track.id)),
      display: ref.watch(lyricsDisplayProvider),
      onTapLine: synced == null
          ? null
          : (i) {
              // Lines not timed yet have nowhere to seek to.
              if (!synced.isTimed(i)) return;
              unawaited(
                ref
                    .read(playerControllerProvider)
                    .seek(synced.engine.startOf(i, offset: shift)),
              );
            },
    );
  }
}

/// The shared lyrics view (C06): [lines] large and bold from the start
/// edge, scrolled so the [current] one sits a third of the way down and
/// bright, the others dim, choruses marked; they fade out at the top and
/// bottom. Plain lyrics ([synced] false) are all bright. A dim "• • •"
/// stands before each line in [musicBefore], and lights up while that music
/// plays ([instrumental]).
/// Used for a playing song and for the sync editor's preview.
class LyricsLines extends StatefulWidget {
  const LyricsLines({
    super.key,
    required this.lines,
    required this.synced,
    required this.current,
    required this.display,
    this.instrumental = false,
    this.musicBefore = const {},
    this.translation,
    this.onTapLine,
    this.compact = false,
  });

  final List<LineOccurrence> lines;

  /// Closer lines from the very top, for lyrics scrolled by hand in a small
  /// space: no line has to be kept a third of the way down.
  final bool compact;

  /// Shown under each line it translates.
  final SongTranslation? translation;
  final bool synced;
  final int? current;
  final bool instrumental;

  /// The lines that only music comes before (see [musicBreaks]).
  final Set<int> musicBefore;
  final LyricsDisplay display;
  final ValueChanged<int>? onTapLine;

  @override
  State<LyricsLines> createState() => _LyricsLinesState();
}

class _LyricsLinesState extends State<LyricsLines> {
  /// How long auto-scroll waits after the user last scrolled.
  static const resumeAfter = Duration(seconds: 3);

  /// Where the current line is kept: a third of the way down.
  static const alignment = 0.33;

  /// Height of the fade at the top and bottom.
  static const fadeHeight = 56.0;

  final _scroll = ScrollController();
  late List<GlobalKey> _keys = _newKeys();
  Timer? _resume;

  /// Lines up the current line again once a text size change has animated.
  Timer? _resized;
  var _userScrolling = false;

  List<GlobalKey> _newKeys() => [
    for (var i = 0; i < widget.lines.length; i++) GlobalKey(),
  ];

  @override
  void didUpdateWidget(LyricsLines old) {
    super.didUpdateWidget(old);
    if (old.lines.length != widget.lines.length) {
      _keys = _newKeys();
    }
    if (old.display.textScale != widget.display.textScale) {
      _followSoon(animate: false);
      _resized?.cancel();
      _resized = Timer(
        _Line.resize + const Duration(milliseconds: 50),
        () => _followSoon(animate: false),
      );
    } else if (old.current != widget.current) {
      _followSoon();
    }
  }

  @override
  void initState() {
    super.initState();
    _followSoon(animate: false);
  }

  @override
  void dispose() {
    _resume?.cancel();
    _resized?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  /// Scrolls the current line into place after this frame, unless the user
  /// is scrolling.
  void _followSoon({bool animate = true}) {
    // A frame may not be coming (e.g. paused after a manual scroll).
    WidgetsBinding.instance
      ..scheduleFrame()
      ..addPostFrameCallback((_) {
        if (!mounted || _userScrolling) return;
        final index = widget.current;
        if (index == null || index >= _keys.length) return;
        final line = _keys[index].currentContext;
        if (line == null) return;
        unawaited(
          Scrollable.ensureVisible(
            line,
            alignment: alignment,
            duration: animate
                ? const Duration(milliseconds: 300)
                : Duration.zero,
            curve: Curves.easeOutCubic,
          ),
        );
      });
  }

  bool _onScroll(UserScrollNotification n) {
    if (n.direction == ScrollDirection.idle) {
      _resume?.cancel();
      _resume = Timer(resumeAfter, () {
        if (!mounted) return;
        setState(() => _userScrolling = false);
        _followSoon();
      });
    } else {
      _resume?.cancel();
      if (!_userScrolling) setState(() => _userScrolling = true);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final synced = widget.synced;
    final current = widget.current;
    final music = synced && widget.instrumental;
    final onTapLine = widget.onTapLine;
    return LayoutBuilder(
      builder: (context, constraints) =>
          NotificationListener<UserScrollNotification>(
            onNotification: _onScroll,
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (bounds) {
                final fade = (fadeHeight / bounds.height).clamp(0.0, 0.5);
                return LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    widget.compact ? Colors.black : Colors.transparent,
                    Colors.black,
                    Colors.black,
                    Colors.transparent,
                  ],
                  stops: [0, fade, 1 - fade, 1],
                ).createShader(bounds);
              },
              child: SingleChildScrollView(
                controller: _scroll,
                // Room above the first and below the last line so either can sit
                // where the current line is kept.
                padding: EdgeInsets.fromLTRB(
                  24,
                  widget.compact ? 0 : constraints.maxHeight * alignment,
                  24,
                  widget.compact
                      ? fadeHeight
                      : constraints.maxHeight * (1 - alignment),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, line) in widget.lines.indexed) ...[
                      if (synced && widget.musicBefore.contains(i))
                        _Instrumental(
                          lit: music && i == (current ?? -1) + 1,
                          display: widget.display,
                        ),
                      _Line(
                        key: _keys[i],
                        line: line,
                        state: !synced || current == null
                            ? (!synced ? _LineState.plain : _LineState.ahead)
                            : i == current
                            ? (music ? _LineState.past : _LineState.current)
                            : i < current
                            ? _LineState.past
                            : _LineState.ahead,
                        display: widget.display,
                        compact: widget.compact,
                        translation: widget.translation?.of(line.line.text),
                        onTap: onTapLine == null ? null : () => onTapLine(i),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
    );
  }
}

enum _LineState { plain, past, current, ahead }

class _Line extends StatelessWidget {
  const _Line({
    super.key,
    required this.line,
    required this.state,
    required this.display,
    required this.onTap,
    this.compact = false,
    this.translation,
  });

  /// How long a line takes to change size and colour.
  static const resize = Duration(milliseconds: 200);

  /// Space above and below each line.
  static const gap = 22.0;
  static const compactGap = 8.0;

  final LineOccurrence line;
  final _LineState state;
  final LyricsDisplay display;
  final VoidCallback? onTap;
  final bool compact;

  /// The line in the listener's translation language, shown under it.
  final String? translation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    final base = textTheme.headlineSmall!;
    final color = switch (state) {
      _LineState.plain => colors.text,
      _LineState.current => colors.primaryText,
      _LineState.past || _LineState.ahead => colors.faint,
    };
    final transliteration = line.line.transliteration;
    final chorusStart =
        line.sectionKind == SectionKind.chorus && line.startsSection;
    return Semantics(
      selected: state == _LineState.current,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ZemaRadius.small),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: compact ? compactGap : gap),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (chorusStart)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    l10n.lyricsChorus,
                    style: textTheme.labelMedium?.copyWith(
                      color: colors.muted,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              AnimatedDefaultTextStyle(
                duration: resize,
                style: base.copyWith(
                  color: color,
                  fontSize: base.fontSize! * display.textScale,
                ),
                child: Text(line.line.text),
              ),
              if (display.showTransliteration && transliteration != null)
                Text(
                  transliteration,
                  style: textTheme.bodyMedium?.copyWith(
                    color: color,
                    fontSize:
                        textTheme.bodyMedium!.fontSize! * display.textScale,
                  ),
                ),
              if (translation case final translation?)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: AnimatedDefaultTextStyle(
                    duration: resize,
                    style: textTheme.titleMedium!.copyWith(
                      color:
                          state == _LineState.current ||
                              state == _LineState.plain
                          ? colors.muted
                          : color,
                      fontWeight: FontWeight.w400,
                      fontSize:
                          textTheme.titleMedium!.fontSize! * display.textScale,
                    ),
                    child: Text(translation),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "• • •" where only music plays: dim, and lit while that music plays
/// ([lit]).
class _Instrumental extends StatelessWidget {
  const _Instrumental({required this.lit, required this.display});

  /// The mark; not words, so the same in every language.
  static const dots = '• • •';

  final bool lit;
  final LyricsDisplay display;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final base = Theme.of(context).textTheme.headlineSmall!;
    return Semantics(
      label: l10n.lyricsInstrumental,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: _Line.gap),
        child: AnimatedDefaultTextStyle(
          duration: _Line.resize,
          style: base.copyWith(
            color: lit ? colors.primaryText : colors.faint,
            fontSize: base.fontSize! * display.textScale,
            letterSpacing: 4,
          ),
          child: const Text(dots),
        ),
      ),
    );
  }
}
