import 'package:flutter/cupertino.dart' show CupertinoPicker;
import 'package:flutter/material.dart';

import '../../../app/theme/zema_colors.dart';
import '../../../app/theme/zema_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/format_duration.dart';

/// A lyric line to choose in the sheet, and the time choosing it gives.
typedef ClipTimeLine = ({String text, Duration time});

/// Picks the clip's start (or, without [start], its end) in a song
/// [length] long: minutes and seconds on wheels, or one of [lines], whose
/// times are in order. Null when closed without choosing.
Future<Duration?> showClipTimeSheet(
  BuildContext context, {
  required bool start,
  required Duration time,
  required Duration length,
  required List<ClipTimeLine> lines,
}) => showModalBottomSheet<Duration>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) =>
      _ClipTimeSheet(start: start, time: time, length: length, lines: lines),
);

class _ClipTimeSheet extends StatefulWidget {
  const _ClipTimeSheet({
    required this.start,
    required this.time,
    required this.length,
    required this.lines,
  });

  final bool start;
  final Duration time;
  final Duration length;
  final List<ClipTimeLine> lines;

  @override
  State<_ClipTimeSheet> createState() => _ClipTimeSheetState();
}

class _ClipTimeSheetState extends State<_ClipTimeSheet> {
  static const _rowHeight = 56.0;

  late var _minute = widget.time.inMinutes;
  late var _second = widget.time.inSeconds % 60;
  late final _minutes = FixedExtentScrollController(initialItem: _minute);
  late final _seconds = FixedExtentScrollController(initialItem: _second);

  /// The line the time is at now.
  late final _current = widget.lines.lastIndexWhere(
    (l) => l.time <= widget.time,
  );
  late final _list = ScrollController(
    initialScrollOffset: _current <= 1 ? 0 : (_current - 1) * _rowHeight,
  );

  /// The time on the wheels; the exact one it opened with when unchanged.
  Duration get _picked {
    final picked = Duration(minutes: _minute, seconds: _second);
    if (picked.inSeconds == widget.time.inSeconds) return widget.time;
    final length = widget.length;
    return length > Duration.zero && picked > length ? length : picked;
  }

  @override
  void dispose() {
    _minutes.dispose();
    _seconds.dispose();
    _list.dispose();
    super.dispose();
  }

  Widget _wheel({
    required FixedExtentScrollController controller,
    required int count,
    required String unit,
    required ValueChanged<int> onChanged,
    bool looping = false,
    int digits = 1,
  }) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 88,
          height: 148,
          child: CupertinoPicker(
            scrollController: controller,
            itemExtent: 44,
            looping: looping,
            onSelectedItemChanged: onChanged,
            children: [
              for (var i = 0; i < count; i++)
                Center(
                  child: Text(
                    '$i'.padLeft(digits, '0'),
                    textScaler: MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: 1.3),
                    style: textTheme.headlineSmall,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Text(unit, style: textTheme.bodyLarge),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    final minutes = widget.length > Duration.zero
        ? widget.length.inMinutes + 1
        : 60;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.start ? l10n.clipStartAt : l10n.clipEndAt,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                children: [
                  _wheel(
                    controller: _minutes,
                    count: minutes,
                    unit: l10n.clipMinutes,
                    onChanged: (v) => setState(() => _minute = v),
                  ),
                  const SizedBox(width: 24),
                  _wheel(
                    controller: _seconds,
                    count: 60,
                    unit: l10n.clipSeconds,
                    digits: 2,
                    looping: true,
                    onChanged: (v) => setState(() => _second = v),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ZemaSpacing.screenSide,
                vertical: 8,
              ),
              child: FilledButton(
                onPressed: () => Navigator.pop(context, _picked),
                child: Text(l10n.clipUseTime(formatDuration(_picked))),
              ),
            ),
            if (widget.lines.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  ZemaSpacing.screenSide,
                  8,
                  ZemaSpacing.screenSide,
                  4,
                ),
                child: Text(
                  widget.start ? l10n.clipStartAtLine : l10n.clipEndAfterLine,
                  style: textTheme.titleSmall?.copyWith(color: colors.muted),
                ),
              ),
              Flexible(
                child: ListView.builder(
                  controller: _list,
                  itemExtent: _rowHeight,
                  itemCount: widget.lines.length,
                  itemBuilder: (context, i) {
                    final line = widget.lines[i];
                    return ListTile(
                      selected: i == _current,
                      title: Text(
                        line.text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Text(
                        formatDuration(line.time),
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.muted,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      onTap: () => Navigator.pop(context, line.time),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
