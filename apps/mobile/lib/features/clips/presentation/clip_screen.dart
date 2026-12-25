import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/clip_colors.dart';
import '../../../app/theme/zema_colors.dart';
import '../../../app/theme/zema_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/format_duration.dart';
import '../application/clip_controller.dart';
import '../application/clip_look.dart';
import '../../../shared/widgets/hold_to_repeat.dart';
import '../application/clip_gradient.dart';
import 'clip_preview.dart';
import 'clip_time_sheet.dart';

/// Share clip: pick the part of the song (to the second, by a lyric line,
/// or with the slider, whose handles snap to lines; Play to hear it with
/// the preview following) and its look, then Make video,
/// Share and Save.
class ClipScreen extends ConsumerWidget {
  const ClipScreen({super.key, required this.trackId});

  final int? trackId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = trackId;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.clipTitle)),
      body: id == null
          ? const SizedBox.shrink()
          : DefaultTabController(length: 2, child: _Body(trackId: id)),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.trackId});

  final int trackId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    final clip = ref.watch(clipControllerProvider(trackId));
    final controller = ref.read(clipControllerProvider(trackId).notifier);
    final messenger = ScaffoldMessenger.of(context);
    final preview = clip.preview;

    void notify(String message) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));

    final making = clip.phase == ClipPhase.making;
    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                ZemaSpacing.screenSide,
                8,
                ZemaSpacing.screenSide,
                8,
              ),
              child: Center(
                child: AspectRatio(
                  aspectRatio: 9 / 16,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: preview == null
                        ? ColoredBox(
                            color: colors.surface,
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          )
                        : Stack(
                            fit: StackFit.expand,
                            children: [
                              Semantics(
                                image: true,
                                label: l10n.clipPreview,
                                onTapHint: l10n.clipReplayMotion,
                                child: GestureDetector(
                                  onTap: controller.replayMotion,
                                  child: ClipPreviewView(
                                    preview: preview,
                                    playing: clip.playing,
                                    videoVolume: clip.videoVolume,
                                    // Making the clip needs the phone's
                                    // video decoder.
                                    videoOn: !making,
                                    onMoved: making
                                        ? null
                                        : (dx, dy) => unawaited(
                                            controller.setLook(
                                              clip.look.copyWith(
                                                position: clip.look.position
                                                    .moved(dx, dy),
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                              if (!making)
                                Align(
                                  alignment: Alignment.bottomRight,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: IconButton.filled(
                                      tooltip: clip.playing
                                          ? l10n.clipStop
                                          : l10n.clipPlay,
                                      icon: Icon(
                                        clip.playing
                                            ? Icons.stop
                                            : Icons.play_arrow,
                                      ),
                                      onPressed: () =>
                                          unawaited(controller.togglePlay()),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
          TabBar(
            tabs: [
              Tab(text: l10n.clipTabClip),
              Tab(text: l10n.clipTabLook),
            ],
          ),
          SizedBox(
            height: 240,
            child: TabBarView(
              children: [
                _RangeTab(trackId: trackId),
                _LookTab(trackId: trackId),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ZemaSpacing.screenSide,
            ),
            child: Column(
              children: [
                const SizedBox(height: 8),
                if (making) ...[
                  LinearProgressIndicator(value: clip.progress),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.clipMaking((clip.progress * 100).floor()),
                          style: textTheme.bodyMedium,
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () => unawaited(controller.cancel()),
                        child: Text(l10n.actionCancel),
                      ),
                    ],
                  ),
                ] else if (clip.phase == ClipPhase.done) ...[
                  for (final note in [
                    if (!(clip.clip?.videoPlayed ?? true)) l10n.clipVideoStill,
                    if (!(clip.clip?.videoHeard ?? true))
                      l10n.clipVideoSoundFailed,
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        note,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium,
                      ),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.download_outlined),
                          label: Text(l10n.clipSave),
                          onPressed: () async {
                            final saved = await controller.save();
                            if (!saved) notify(l10n.clipSaveFailed);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          icon: const Icon(Icons.share_outlined),
                          label: Text(l10n.clipShare),
                          onPressed: () async {
                            if (!await controller.share()) {
                              notify(l10n.clipShareFailed);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  if (clip.phase == ClipPhase.failed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        l10n.clipFailed,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.accentText,
                        ),
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.movie_outlined),
                      label: Text(l10n.clipMake),
                      onPressed: preview == null
                          ? null
                          : () => unawaited(controller.make()),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  l10n.clipCopyright,
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(color: colors.faint),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RangeTab extends ConsumerWidget {
  const _RangeTab({required this.trackId});

  final int trackId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    final clip = ref.watch(clipControllerProvider(trackId));
    final controller = ref.read(clipControllerProvider(trackId).notifier);
    final track = clip.track;
    if (track == null) return const SizedBox.shrink();
    final making = clip.phase == ClipPhase.making;
    return ListView(
      key: const PageStorageKey('clip-range'),
      padding: const EdgeInsets.symmetric(
        horizontal: ZemaSpacing.screenSide,
        vertical: 8,
      ),
      children: [
        Row(
          children: [
            for (final start in [true, false]) ...[
              if (!start) const SizedBox(width: 12),
              Expanded(
                child: _Edge(
                  label: start ? l10n.clipStart : l10n.clipEnd,
                  time: start ? clip.start : clip.end,
                  earlier: start ? l10n.clipStartEarlier : l10n.clipEndEarlier,
                  later: start ? l10n.clipStartLater : l10n.clipEndLater,
                  onStep: making
                      ? null
                      : (forward) =>
                            controller.step(start: start, forward: forward),
                  onPick: making
                      ? null
                      : () async {
                          final time = await showClipTimeSheet(
                            context,
                            start: start,
                            time: start ? clip.start : clip.end,
                            length: track.duration,
                            lines: controller.edgeLines(start: start),
                          );
                          if (time == null) return;
                          start
                              ? controller.setEdge(start: time)
                              : controller.setEdge(end: time);
                        },
                ),
              ),
            ],
          ],
        ),
        if (track.duration > Duration.zero)
          RangeSlider(
            max: track.duration.inMilliseconds.toDouble(),
            values: RangeValues(
              clip.start.inMilliseconds.toDouble(),
              clip.end.inMilliseconds
                  .clamp(0, track.duration.inMilliseconds)
                  .toDouble(),
            ),
            semanticFormatterCallback: (v) =>
                formatDuration(Duration(milliseconds: v.round())),
            onChanged: making
                ? null
                : (v) => controller.setRange(
                    Duration(milliseconds: v.start.round()),
                    Duration(milliseconds: v.end.round()),
                  ),
          ),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.clipLength(clip.length.inSeconds),
                style: textTheme.bodyMedium?.copyWith(color: colors.muted),
              ),
            ),
            for (final seconds in const [15, 30, 60])
              if (track.duration == Duration.zero ||
                  track.duration.inSeconds >= seconds)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ChoiceChip(
                    label: Text(l10n.clipLengthChoice(seconds)),
                    showCheckmark: false,
                    selected: clip.length.inSeconds == seconds,
                    onSelected: making
                        ? null
                        : (_) =>
                              controller.setLength(Duration(seconds: seconds)),
                  ),
                ),
          ],
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.clipWithoutSong),
          subtitle: Text(
            clip.look.hearsVideo
                ? l10n.clipVideoSoundOnly
                : l10n.clipWithoutSongHint,
          ),
          value: clip.withoutSong,
          onChanged: making ? null : (v) => controller.setWithoutSong(value: v),
        ),
        if (!controller.timed && controller.lines.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: Text(l10n.clipLines, style: textTheme.titleSmall),
          ),
          Text(
            l10n.clipLinesHint(ClipController.maxPicked),
            style: textTheme.bodySmall?.copyWith(color: colors.muted),
          ),
          for (final (i, line) in controller.lines.indexed)
            if (line.trim().isNotEmpty)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(line),
                value: clip.picked.contains(i),
                onChanged:
                    making ||
                        (!clip.picked.contains(i) &&
                            clip.picked.length >= ClipController.maxPicked)
                    ? null
                    : (_) => unawaited(controller.toggleLine(i)),
              ),
        ],
      ],
    );
  }
}

/// The clip's start or end: − and + move it a second (held, they keep
/// going), and tapping the time picks another.
class _Edge extends StatelessWidget {
  const _Edge({
    required this.label,
    required this.time,
    required this.earlier,
    required this.later,
    required this.onStep,
    required this.onPick,
  });

  final String label;
  final Duration time;
  final String earlier;
  final String later;
  final ValueChanged<bool>? onStep;
  final VoidCallback? onPick;

  Widget _step(IconData icon, String label, {required bool forward}) {
    final step = onStep;
    final button = IconButton(
      icon: Icon(icon),
      onPressed: step == null ? null : () => step(forward),
    );
    return step == null
        ? button
        : HoldToRepeat(
            label: label,
            onStep: () => step(forward),
            child: button,
          );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ZemaRadius.medium),
        side: BorderSide(color: colors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          _step(Icons.remove, earlier, forward: false),
          Expanded(
            child: InkWell(
              onTap: onPick,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    children: [
                      Text(
                        label,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.muted,
                        ),
                      ),
                      Text(
                        formatDuration(time),
                        style: textTheme.titleLarge?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          _step(Icons.add, later, forward: true),
        ],
      ),
    );
  }
}

/// A small picture of [colors] in [style], to choose it.
class _MixStyle extends StatelessWidget {
  const _MixStyle({
    required this.colors,
    required this.style,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final List<Color> colors;
  final ClipGradientStyle style;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final zema = context.zemaColors;
    final radius = BorderRadius.circular(ZemaRadius.small);
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 72,
              height: 96,
              foregroundDecoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(
                  color: selected ? zema.primary : zema.line,
                  width: selected ? 3 : 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: CustomPaint(painter: _MixPainter(colors, style)),
              ),
            ),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _MixPainter extends CustomPainter {
  const _MixPainter(this.colors, this.style);

  final List<Color> colors;
  final ClipGradientStyle style;

  @override
  void paint(Canvas canvas, Size size) =>
      paintClipGradient(canvas, size, colors, style);

  @override
  bool shouldRepaint(_MixPainter old) =>
      old.colors != colors || old.style != style;
}

/// Picks where in a background video the clip starts, once let go.
class _VideoStart extends StatefulWidget {
  const _VideoStart({
    required this.length,
    required this.start,
    required this.onChanged,
    super.key,
  });

  /// A shorter video always plays from its start.
  static const shortest = Duration(seconds: 3);

  final Duration length;
  final Duration start;
  final ValueChanged<Duration>? onChanged;

  @override
  State<_VideoStart> createState() => _VideoStartState();
}

class _VideoStartState extends State<_VideoStart> {
  late var _at = widget.start.inMilliseconds.toDouble();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final changed = widget.onChanged;
    String label(double ms) =>
        l10n.clipVideoStart(formatDuration(Duration(milliseconds: ms.round())));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(label(_at), style: Theme.of(context).textTheme.bodyMedium),
        Slider(
          // Leaves at least a second to show.
          max: (widget.length.inMilliseconds - 1000).toDouble(),
          value: _at,
          semanticFormatterCallback: label,
          onChanged: changed == null ? null : (v) => setState(() => _at = v),
          onChangeEnd: changed == null
              ? null
              : (v) => changed(Duration(milliseconds: v.round())),
        ),
      ],
    );
  }
}

class _LookTab extends ConsumerWidget {
  const _LookTab({required this.trackId});

  final int trackId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final clip = ref.watch(clipControllerProvider(trackId));
    final controller = ref.read(clipControllerProvider(trackId).notifier);
    final track = clip.track;
    if (track == null) return const SizedBox.shrink();
    final look = clip.look;
    final enabled = clip.phase != ClipPhase.making;

    void set(ClipLook next) {
      if (enabled) unawaited(controller.setLook(next));
    }

    Future<String?> pick() => controller.pickPicture();

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Text(text, style: textTheme.titleSmall),
    );

    Future<void> edit(
      String label,
      String current,
      ClipLook Function(String?) apply,
    ) async {
      final value = await showDialog<String>(
        context: context,
        builder: (context) => _EditName(label: label, initial: current),
      );
      if (value != null) set(apply(value.trim().isEmpty ? null : value));
    }

    Widget detail({
      required String label,
      required String? value,
      required bool on,
      required ValueChanged<bool> toggle,
      required ClipLook Function(String?) apply,
    }) => Row(
      children: [
        Expanded(
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(label),
            subtitle: value == null || value.isEmpty
                ? null
                : Text(value, maxLines: 1, overflow: TextOverflow.ellipsis),
            value: on,
            onChanged: enabled ? toggle : null,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.edit_outlined),
          tooltip: l10n.clipEditName(label),
          onPressed: enabled
              ? () => unawaited(edit(label, value ?? '', apply))
              : null,
        ),
      ],
    );

    return ListView(
      key: const PageStorageKey('clip-look'),
      padding: const EdgeInsets.symmetric(horizontal: ZemaSpacing.screenSide),
      children: [
        if (controller.timed) ...[
          heading(l10n.clipLyricsStyle),
          SegmentedButton<ClipLyricsStyle>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: ClipLyricsStyle.scroll,
                label: Text(l10n.clipStyleScroll),
              ),
              ButtonSegment(
                value: ClipLyricsStyle.line,
                label: Text(l10n.clipStyleLine),
              ),
            ],
            selected: {look.style},
            onSelectionChanged: enabled
                ? (s) => set(look.copyWith(style: s.single))
                : null,
          ),
          if (look.style == ClipLyricsStyle.line) ...[
            heading(l10n.clipAnimation),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final (kind, label) in [
                  (ClipLineAnimation.rise, l10n.clipAnimationRise),
                  (ClipLineAnimation.fade, l10n.clipAnimationFade),
                  (ClipLineAnimation.zoom, l10n.clipAnimationZoom),
                  (ClipLineAnimation.outIn, l10n.clipAnimationOutIn),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: look.animation == kind,
                    onSelected: enabled
                        ? (_) => set(look.copyWith(animation: kind))
                        : null,
                  ),
              ],
            ),
          ],
        ],
        heading(l10n.clipBackground),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final (kind, label) in [
              (ClipBackground.song, l10n.clipBackgroundSong),
              (ClipBackground.cover, l10n.clipBackgroundCover),
              (ClipBackground.photo, l10n.clipBackgroundPhoto),
              (ClipBackground.video, l10n.clipBackgroundVideo),
              (ClipBackground.mixed, l10n.clipBackgroundMixed),
              (ClipBackground.color, l10n.clipBackgroundColor),
            ])
              ChoiceChip(
                label: Text(label),
                selected: look.background == kind,
                onSelected: !enabled
                    ? null
                    : (_) async {
                        if (kind == ClipBackground.video) {
                          final messenger = ScaffoldMessenger.of(context);
                          if (await controller.pickVideo() == false) {
                            messenger
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(content: Text(l10n.clipVideoFailed)),
                              );
                          }
                          return;
                        }
                        if (kind != ClipBackground.photo) {
                          set(look.copyWith(background: kind));
                          return;
                        }
                        final photo = await pick();
                        if (photo != null) {
                          set(
                            look.copyWith(
                              background: ClipBackground.photo,
                              photo: photo,
                            ),
                          );
                        }
                      },
              ),
          ],
        ),
        if (clip.loadingVideo)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: LinearProgressIndicator(),
          ),
        if ((look.background, look.video)
            case (ClipBackground.video, final video?)
            when video.length > _VideoStart.shortest)
          _VideoStart(
            key: ValueKey(video.path),
            length: video.length,
            start: look.videoStart,
            onChanged: enabled
                ? (t) => set(look.copyWith(videoStart: t))
                : null,
          ),
        if ((look.background, look.video) case (
          ClipBackground.video,
          final video?,
        ))
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: Icon(
              look.hearsVideo ? Icons.volume_up : Icons.volume_off,
            ),
            title: Text(l10n.clipVideoSound),
            subtitle: Text(
              !video.hasSound
                  ? l10n.clipVideoNoSound
                  : !look.videoSound
                  ? l10n.clipVideoSoundMuted
                  : clip.withoutSong
                  ? l10n.clipVideoSoundOnly
                  : l10n.clipVideoSoundUnder,
            ),
            value: look.hearsVideo,
            onChanged: enabled && video.hasSound
                ? (v) => set(look.copyWith(videoSound: v))
                : null,
          ),
        if (look.background == ClipBackground.color)
          _Swatches(
            colors: clipPlainColors,
            selected: look.color,
            label: l10n.clipColorNumber,
            onSelected: (i) => set(look.copyWith(color: i)),
          ),
        if (look.background == ClipBackground.mixed) ...[
          _Swatches(
            colors: [for (final mix in clipMixedColors) mix.first],
            mixes: clipMixedColors,
            selected: look.mix,
            label: l10n.clipColorNumber,
            onSelected: (i) => set(look.copyWith(mix: i)),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final (style, label) in [
                (ClipGradientStyle.blend, l10n.clipMixBlend),
                (ClipGradientStyle.glow, l10n.clipMixGlow),
                (ClipGradientStyle.waves, l10n.clipMixWaves),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: _MixStyle(
                    colors: clipMixedColors[look.mix],
                    style: style,
                    label: label,
                    selected: look.mixStyle == style,
                    onTap: () => set(look.copyWith(mixStyle: style)),
                  ),
                ),
            ],
          ),
        ],
        heading(l10n.clipDim),
        Slider(
          max: ClipLook.maxDim,
          divisions: 16,
          value: look.effectiveDim,
          label: l10n.clipDimPercent((look.effectiveDim * 100).round()),
          semanticFormatterCallback: (v) =>
              l10n.clipDimPercent((v * 100).round()),
          onChanged: enabled ? (v) => set(look.copyWith(dim: v)) : null,
        ),
        heading(l10n.clipText),
        SegmentedButton<ClipTextSize>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: ClipTextSize.small,
              label: Text(l10n.clipTextSmall),
            ),
            ButtonSegment(
              value: ClipTextSize.medium,
              label: Text(l10n.clipTextMedium),
            ),
            ButtonSegment(
              value: ClipTextSize.large,
              label: Text(l10n.clipTextLarge),
            ),
          ],
          selected: {look.textSize},
          onSelectionChanged: enabled
              ? (v) => set(look.copyWith(textSize: v.single))
              : null,
        ),
        const SizedBox(height: 8),
        SegmentedButton<ClipTextPosition>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: ClipTextPosition.top,
              label: Text(l10n.clipTextTop),
            ),
            ButtonSegment(
              value: ClipTextPosition.center,
              label: Text(l10n.clipTextCenter),
            ),
            ButtonSegment(
              value: ClipTextPosition.bottom,
              label: Text(l10n.clipTextBottom),
            ),
          ],
          emptySelectionAllowed: true,
          selected: {
            if (ClipTextPosition.presets.contains(look.position)) look.position,
          },
          onSelectionChanged: enabled
              ? (v) {
                  if (v.isNotEmpty) set(look.copyWith(position: v.single));
                }
              : null,
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            l10n.clipDragToMove,
            style: textTheme.bodySmall?.copyWith(
              color: context.zemaColors.muted,
            ),
          ),
        ),
        _Swatches(
          colors: clipTextColors,
          selected: look.textColor,
          label: l10n.clipTextColorNumber,
          onSelected: (i) => set(look.copyWith(textColor: i)),
        ),
        if (controller.hasTransliteration)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.clipTransliteration),
            value: look.transliteration,
            onChanged: enabled
                ? (v) => set(look.copyWith(transliteration: v))
                : null,
          ),
        heading(l10n.clipDetails),
        detail(
          label: l10n.clipDetailTitle,
          value: look.title ?? track.title,
          on: look.showTitle,
          toggle: (v) => set(look.copyWith(showTitle: v)),
          apply: (v) => look.copyWith(title: v),
        ),
        detail(
          label: l10n.clipDetailArtist,
          value: look.artist ?? track.artist,
          on: look.showArtist,
          toggle: (v) => set(look.copyWith(showArtist: v)),
          apply: (v) => look.copyWith(artist: v),
        ),
        detail(
          label: l10n.clipDetailAlbum,
          value: look.album ?? track.album,
          on: look.showAlbum,
          toggle: (v) => set(look.copyWith(showAlbum: v)),
          apply: (v) => look.copyWith(album: v, showAlbum: true),
        ),
        heading(l10n.clipPictures),
        _PictureRow(
          label: l10n.clipAlbumPicture,
          value: look.albumPicture == null
              ? l10n.clipPictureCover
              : l10n.clipPicturePhoto,
          onChoose: enabled
              ? () async {
                  final path = await pick();
                  if (path != null) set(look.copyWith(albumPicture: path));
                }
              : null,
          onClear: enabled && look.albumPicture != null
              ? () => set(look.copyWith(albumPicture: null))
              : null,
        ),
        _PictureRow(
          label: l10n.clipArtistPicture,
          value: look.artistPicture == null
              ? l10n.clipPictureNone
              : l10n.clipPicturePhoto,
          onChoose: enabled
              ? () async {
                  final path = await pick();
                  if (path != null) set(look.copyWith(artistPicture: path));
                }
              : null,
          onClear: enabled && look.artistPicture != null
              ? () => set(look.copyWith(artistPicture: null))
              : null,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.clipMark),
          value: look.mark,
          onChanged: enabled ? (v) => set(look.copyWith(mark: v)) : null,
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _Swatches extends StatelessWidget {
  const _Swatches({
    required this.colors,
    required this.selected,
    required this.label,
    required this.onSelected,
    this.mixes,
  });

  final List<Color> colors;

  /// Drawn in place of [colors] when given.
  final List<List<Color>>? mixes;
  final int selected;
  final String Function(int) label;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final zema = context.zemaColors;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 4,
        children: [
          for (final (i, color) in colors.indexed)
            Semantics(
              button: true,
              selected: i == selected,
              label: label(i + 1),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => onSelected(i),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color,
                      gradient: switch (mixes) {
                        final mixes? => LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: mixes[i].reversed.toList(),
                        ),
                        null => null,
                      },
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: i == selected ? zema.primary : zema.line,
                        width: i == selected ? 3 : 1,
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

class _PictureRow extends StatelessWidget {
  const _PictureRow({
    required this.label,
    required this.value,
    required this.onChoose,
    required this.onClear,
  });

  final String label;
  final String value;
  final VoidCallback? onChoose;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(value),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.photo_library_outlined),
            tooltip: l10n.clipPictureChoose,
            onPressed: onChoose,
          ),
          if (onClear != null)
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: l10n.clipPictureClear,
              onPressed: onClear,
            ),
        ],
      ),
    );
  }
}

class _EditName extends StatefulWidget {
  const _EditName({required this.label, required this.initial});

  final String label;
  final String initial;

  @override
  State<_EditName> createState() => _EditNameState();
}

class _EditNameState extends State<_EditName> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.label),
      content: TextField(
        controller: _text,
        autofocus: true,
        maxLength: 120,
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _text.text),
          child: Text(l10n.actionSave),
        ),
      ],
    );
  }
}
