import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/theme/zema_colors.dart';
import '../../../app/theme/zema_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'sync_playback.dart';
import 'widgets/hold_to_repeat.dart';
import 'sync_step.dart';

/// The Sync tab: the song plays on its own player; the down arrow gives the
/// "Next line" (outlined) the time now, the up arrow takes the last time
/// off. The line playing now is blue; − and + move a line, and tapping its
/// time plays from there.
class EditorSyncPane extends ConsumerStatefulWidget {
  const EditorSyncPane({
    super.key,
    required this.id,
    required this.draft,
    required this.onWork,
  });

  final int id;
  final ContributionDraft draft;

  /// Called when a time is added, taken off or moved.
  final VoidCallback onWork;

  @override
  ConsumerState<EditorSyncPane> createState() => _SyncPaneState();
}

class _SyncPaneState extends ConsumerState<EditorSyncPane>
    with SyncPlayback<EditorSyncPane> {
  static const _playFromLeadIn = Duration(seconds: 1);

  @override
  int get draftId => widget.id;

  @override
  ContributionDraft get draft => widget.draft;

  /// The starts before each change, latest last, for Undo.
  final _history = <List<Duration?>>[];

  /// The line last moved with − or +, and when: holding or tapping again
  /// soon is one change to undo.
  int? _nudgedLine;
  var _nudgedAt = DateTime(0);

  void _remember() {
    _history.add(lineStarts);
    if (_history.length > 200) _history.removeAt(0);
    _nudgedLine = null;
  }

  void _down() {
    if (!playing) {
      unawaited(player.play());
      return;
    }
    final position = tappedAt(player.position);
    widget.onWork();
    _remember();
    changeStarts((starts) => tapNext(starts, position));
    revealCurrent();
  }

  Future<void> _up() async {
    final before = lineStarts;
    widget.onWork();
    _remember();
    changeStarts(undoLastTap);
    if (backPosition(before) case final at?) {
      setState(() => position = at);
      await player.seek(at);
    }
    revealCurrent();
  }

  void _nudge(int index, Duration by) {
    final now = DateTime.now();
    if (_nudgedLine != index ||
        now.difference(_nudgedAt) > const Duration(seconds: 1)) {
      _remember();
    }
    _nudgedLine = index;
    _nudgedAt = now;
    widget.onWork();
    changeStarts((s) => nudgeStart(s, index, by));
  }

  void _undo() {
    if (_history.isEmpty) return;
    final starts = _history.removeLast();
    _nudgedLine = null;
    widget.onWork();
    changeStarts((_) => starts);
    setState(() {});
  }

  /// Plays from a moment before line [index] starts.
  Future<void> _playFrom(int index) async {
    final start = lineStarts[index];
    if (start == null) return;
    final lead = start - _playFromLeadIn;
    final at = lead < Duration.zero ? Duration.zero : lead;
    setState(() => position = at);
    await player.seek(at);
    await player.play();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    if (audio == SyncAudio.missing) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            l10n.contributeSyncNoAudio,
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(color: colors.muted),
          ),
        ),
      );
    }
    final starts = lineStarts;
    final current = nextUntimed(starts);
    final tapped = starts.lastIndexWhere((s) => s != null);
    final playingLine = playing ? lineAt(starts, position) : null;
    final ready = audio == SyncAudio.ready;
    final anyTimed = starts.any((s) => s != null);

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 120),
            itemCount: lines.length,
            itemBuilder: (context, i) {
              final start = starts[i];
              final highlighted = i == tapped;
              final playing = i == playingLine;
              return Container(
                key: i == current ? currentKey : ValueKey(i),
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                decoration: BoxDecoration(
                  color: highlighted ? colors.soft : null,
                  borderRadius: BorderRadius.circular(ZemaRadius.medium),
                  border: Border.all(
                    color: highlighted ? colors.primary : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: ready && start != null
                                ? () => unawaited(_playFrom(i))
                                : null,
                            child: Text(
                              lines[i].line.text,
                              style: textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: playing && !highlighted
                                    ? colors.primary
                                    : start != null
                                    ? colors.text
                                    : colors.muted,
                              ),
                            ),
                          ),
                        ),
                        if (start != null) ...[
                          const SizedBox(width: 8),
                          _TimePill(
                            time: start,
                            onTap: ready ? () => unawaited(_playFrom(i)) : null,
                          ),
                        ],
                      ],
                    ),
                    if (start != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Spacer(),
                          _Nudge(
                            icon: Icons.remove,
                            label: l10n.contributeSyncEarlier,
                            onStep: () => _nudge(i, -nudgeStep),
                          ),
                          const SizedBox(width: 8),
                          _Nudge(
                            icon: Icons.add,
                            label: l10n.contributeSyncLater,
                            onStep: () => _nudge(i, nudgeStep),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      current == null && anyTimed
                          ? l10n.editorSyncDone
                          : l10n.editorSyncStart,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _history.isEmpty ? null : _undo,
                    icon: const Icon(Icons.undo),
                    label: Text(l10n.actionUndo),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _BigButton(
                      icon: Icons.keyboard_arrow_up,
                      label: l10n.editorSyncBack,
                      onPressed: anyTimed && ready
                          ? () => unawaited(_up())
                          : null,
                      filled: false,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _BigButton(
                      icon: Icons.keyboard_arrow_down,
                      label: l10n.editorSyncLine,
                      onPressed: current != null && ready ? _down : null,
                      filled: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        _PlayerStrip(
          position: position,
          duration: duration,
          playing: playing,
          ready: ready,
          onPlayPause: () => unawaited(playPause()),
          onSkip: (seconds) => unawaited(skip(seconds)),
          onSeek: (at) => unawaited(player.seek(at)),
        ),
      ],
    );
  }
}

/// A line's time; tapping it plays the song from that line.
class _TimePill extends StatelessWidget {
  const _TimePill({required this.time, this.onTap});

  final Duration time;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    return Tooltip(
      message: l10n.editorPlayLine,
      child: Material(
        color: colors.line,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: ZemaSpacing.minTap),
            padding: const EdgeInsets.fromLTRB(10, 0, 14, 0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.play_arrow, size: 20, color: colors.text),
                const SizedBox(width: 4),
                Text(
                  formatSyncTime(time),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: colors.text,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A wide arrow button.
class _BigButton extends StatelessWidget {
  const _BigButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.filled,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final colors = context.zemaColors;
    return Tooltip(
      message: label,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: filled ? colors.primary : colors.line,
          foregroundColor: filled ? colors.onPrimary : colors.text,
          minimumSize: const Size.fromHeight(64),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ZemaRadius.medium),
          ),
        ),
        child: Icon(icon, size: 40, semanticLabel: label),
      ),
    );
  }
}

/// A square button that acts once when tapped and keeps acting while held.
class _Nudge extends StatelessWidget {
  const _Nudge({required this.icon, required this.label, required this.onStep});

  final IconData icon;
  final String label;
  final VoidCallback onStep;

  @override
  Widget build(BuildContext context) {
    final colors = context.zemaColors;
    return HoldToRepeat(
      label: label,
      onStep: onStep,
      child: IconButton(
        onPressed: onStep,
        style: IconButton.styleFrom(
          backgroundColor: colors.line,
          foregroundColor: colors.text,
          fixedSize: const Size.square(ZemaSpacing.minTap),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ZemaRadius.medium),
          ),
        ),
        icon: Icon(icon, size: 24),
      ),
    );
  }
}

/// Play/pause, back and forward 5 s, and where the song is.
class _PlayerStrip extends StatelessWidget {
  const _PlayerStrip({
    required this.position,
    required this.duration,
    required this.playing,
    required this.ready,
    required this.onPlayPause,
    required this.onSkip,
    required this.onSeek,
  });

  final Duration position;
  final Duration? duration;
  final bool playing;
  final bool ready;
  final VoidCallback onPlayPause;
  final ValueChanged<int> onSkip;
  final ValueChanged<Duration> onSeek;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    final total = duration;
    final max = total == null || total == Duration.zero
        ? 1.0
        : total.inMilliseconds.toDouble();
    return Container(
      color: colors.surface,
      padding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
      child: Row(
        children: [
          IconButton(
            tooltip: playing ? l10n.playerPause : l10n.playerPlay,
            onPressed: ready ? onPlayPause : null,
            icon: Icon(playing ? Icons.pause : Icons.play_arrow, size: 32),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                activeTrackColor: colors.primary,
                inactiveTrackColor: colors.line,
                thumbColor: colors.primary,
                overlayShape: SliderComponentShape.noOverlay,
              ),
              child: Slider(
                value: position.inMilliseconds.toDouble().clamp(0, max),
                max: max,
                onChanged: ready && total != null
                    ? (v) => onSeek(Duration(milliseconds: v.round()))
                    : null,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatDurationText(position),
            style: textTheme.labelLarge?.copyWith(
              color: colors.muted,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          IconButton(
            tooltip: l10n.contributeSyncBack5,
            onPressed: ready ? () => onSkip(-5) : null,
            icon: const Icon(Icons.replay_5),
          ),
          IconButton(
            tooltip: l10n.contributeSyncForward5,
            onPressed: ready ? () => onSkip(5) : null,
            icon: const Icon(Icons.forward_5),
          ),
        ],
      ),
    );
  }
}
