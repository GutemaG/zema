import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:logging/logging.dart';
import 'package:video_player/video_player.dart';

final _log = Logger('clips.video');

/// The picked video at [path] filling the clip preview, from [start] to its end
/// again and again, as the made clip shows it. It is heard at [volume] only
/// while [playing]. Shows [still]
/// until it plays, or if it can't. Starts over when [playing] turns on, to
/// go with the song.
class ClipVideoView extends StatefulWidget {
  const ClipVideoView({
    required this.path,
    required this.start,
    required this.playing,
    required this.volume,
    required this.still,
    required this.child,
    super.key,
  });

  final String path;
  final Duration start;
  final bool playing;
  final double volume;

  /// Shown instead of the video and [child].
  final Widget still;

  /// Shown over the video.
  final Widget child;

  @override
  State<ClipVideoView> createState() => _ClipVideoViewState();
}

class _ClipVideoViewState extends State<ClipVideoView> {
  VideoPlayerController? _player;
  var _ready = false;
  var _restarting = false;

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  double get _volume => widget.playing ? widget.volume : 0;

  @override
  void didUpdateWidget(ClipVideoView old) {
    super.didUpdateWidget(old);
    if (_ready &&
        (widget.playing, widget.volume) != (old.playing, old.volume)) {
      unawaited(_player?.setVolume(_volume));
    }
    if (widget.path != old.path) {
      _close();
      unawaited(_open());
    } else if (widget.start != old.start || (widget.playing && !old.playing)) {
      unawaited(_restart());
    }
  }

  Future<void> _open() async {
    // Mixing keeps the song playing with it.
    final player = _player = VideoPlayerController.file(
      File(widget.path),
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    try {
      await player.initialize();
      if (_player != player) return;
      await player.setVolume(_volume);
      await player.seekTo(widget.start);
      await player.play();
      if (_player != player || !mounted) return;
      player.addListener(_onChange);
      setState(() => _ready = true);
    } on Object catch (e, s) {
      _log.warning('Could not play the background video', e, s);
    }
  }

  void _onChange() {
    if (_player?.value.isCompleted ?? false) unawaited(_restart());
  }

  Future<void> _restart() async {
    final player = _player;
    if (player == null || !_ready || _restarting) return;
    _restarting = true;
    try {
      await player.seekTo(widget.start);
      await player.play();
    } on Object catch (e, s) {
      _log.warning('Could not start the video again', e, s);
    } finally {
      _restarting = false;
    }
  }

  void _close() {
    final player = _player;
    _player = null;
    _ready = false;
    player?.removeListener(_onChange);
    unawaited(player?.dispose());
  }

  @override
  void dispose() {
    _close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final player = _player;
    if (player == null || !_ready) return widget.still;
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(
          child: FittedBox(
            fit: BoxFit.cover,
            clipBehavior: Clip.hardEdge,
            child: SizedBox.fromSize(
              size: player.value.size,
              child: VideoPlayer(player),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}
