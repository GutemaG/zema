import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zema_core/zema_core.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../data/playback_detector.dart';
import '../data/tap_sync.dart';
import 'detection_providers.dart';

/// Tests override it.
final tapSyncProvider = Provider<TapSync>(
  (ref) => Platform.isAndroid ? const AndroidTapSync() : const NoTapSync(),
);

const youtubePackage = 'com.google.android.youtube';

/// What the YouTube app is doing, for timing one video.
enum TapSyncStatus { waiting, otherVideo, ready }

/// Whether [playback] is the video being timed. Titles can be translated by
/// YouTube, so the length decides too. An ad shows another length, so taps
/// wait until it is over.
class TapSyncVideo {
  TapSyncVideo({this.title, this.duration});

  static const _tolerance = Duration(seconds: 2);

  String? title;
  Duration? duration;
  var _locked = false;

  bool _sameTitle(DetectedPlayback p) =>
      normalizeSearchText(p.title ?? '') == normalizeSearchText(title ?? '');

  bool? _sameLength(DetectedPlayback p) => switch ((duration, p.duration)) {
    (final a?, final b?) => (a - b).abs() <= _tolerance,
    _ => null,
  };

  TapSyncStatus statusOf(DetectedPlayback? p) {
    if (p == null || !p.isPlaying || p.title == null) {
      return TapSyncStatus.waiting;
    }
    final length = _sameLength(p);
    if (title != null && _sameTitle(p)) {
      return length == false ? TapSyncStatus.waiting : TapSyncStatus.ready;
    }
    return !_locked && length == true
        ? TapSyncStatus.ready
        : TapSyncStatus.otherVideo;
  }

  /// The user says [p] is the right video, or timed a line of it: only it
  /// counts from now on.
  void use(DetectedPlayback p) {
    title = p.title;
    duration = p.duration ?? duration;
    _locked = true;
  }
}

/// Times lines while the YouTube app plays: shows the window, and turns its
/// taps into changes of the draft's starts. Lives from [start] to [stop].
class TapSyncSession {
  TapSyncSession({
    required this._container,
    required this._video,
    required this._lines,
    required this._l10n,
    required this._starts,
    required this._change,
  });

  final ProviderContainer _container;
  final TapSyncVideo _video;
  final List<LineOccurrence> _lines;
  final AppLocalizations _l10n;
  final List<Duration?> Function() _starts;
  final void Function(List<Duration?> Function(List<Duration?> starts) change)
  _change;

  StreamSubscription<TapSyncEvent>? _events;
  ProviderSubscription<DetectedPlayback?>? _playback;

  TapSync get _window => _container.read(tapSyncProvider);

  Future<bool> start() async {
    _events = _window.events.listen(_take);
    _playback = _container.listen(
      detectedPlaybacksProvider.select((all) => all[youtubePackage]),
      (_, _) => unawaited(_show()),
    );
    final shown = await _show();
    if (!shown) await stop();
    return shown;
  }

  Future<void> stop() async {
    _playback?.close();
    _playback = null;
    final events = _events;
    _events = null;
    await _window.hide();
    await events?.cancel();
  }

  void _take(TapSyncEvent event) {
    final playback = _playback?.read();
    switch (event) {
      case TapSyncTapped(:final position):
        if (playback == null ||
            _video.statusOf(playback) != TapSyncStatus.ready) {
          return;
        }
        _video.use(playback);
        _change((starts) => tapNext(starts, position));
      case TapSyncUse():
        if (playback != null) _video.use(playback);
      case TapSyncUndo():
        _change(undoLastTap);
      case TapSyncClosed():
        unawaited(stop());
        return;
    }
    unawaited(_show());
  }

  Future<bool> _show() {
    final starts = _starts();
    final next = nextUntimed(starts);
    final done = starts.where((s) => s != null).length;
    final status = _video.statusOf(_playback?.read());
    final (button, action) = switch (status) {
      _ when next == null => (_l10n.tapSyncDone, TapSyncAction.done),
      TapSyncStatus.waiting => (_l10n.tapSyncWaiting, null),
      TapSyncStatus.otherVideo => (_l10n.tapSyncUseVideo, TapSyncAction.use),
      TapSyncStatus.ready => (_l10n.contributeSyncHearIt, TapSyncAction.tap),
    };
    return _window.show(
      TapSyncView(
        source: youtubePackage,
        header: '$done / ${_lines.length}',
        line: next == null
            ? _l10n.contributeSyncAllTimed
            : _lines[next].line.text,
        next: next == null || next + 1 >= _lines.length
            ? ''
            : _lines[next + 1].line.text,
        button: button,
        action: action,
        undo: _l10n.contributeSyncUndo,
        close: _l10n.tapSyncClose,
      ),
    );
  }
}
