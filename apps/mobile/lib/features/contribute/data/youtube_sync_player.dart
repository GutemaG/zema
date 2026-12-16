import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:logging/logging.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import 'sync_player.dart';

final _log = Logger('contribute.youtube');

/// Who embeds the player. YouTube asks apps to name themselves in the
/// Referer header as `https://<application ID>` (it refuses with error 153
/// otherwise); it is also the page's origin.
const youtubeEmbedOrigin = 'https://com.zemaapp.zema';

/// The smallest side YouTube allows for an embedded player.
const youtubeMinSide = 200.0;

/// [SyncPlayer] on YouTube's own embedded player (the IFrame API).
///
/// YouTube's rules, which the sync step keeps:
/// - the player stays visible while it plays, at least [youtubeMinSide] a
///   side, with nothing drawn over it and its controls and links working;
/// - it never plays by itself or in the background;
/// - sound and picture are never taken apart or saved.
class YoutubeSyncPlayer implements VideoSyncPlayer {
  YoutubeSyncPlayer({required this._openUrl});

  static const _loadTimeout = Duration(seconds: 20);

  /// Opens the links inside the player ("Watch on YouTube").
  final Future<bool> Function(Uri url) _openUrl;

  final _positions = StreamController<Duration>.broadcast();
  final _playing = StreamController<bool>.broadcast();
  final _durations = StreamController<Duration>.broadcast();
  final _problems = StreamController<VideoProblem>.broadcast();
  final _ready = Completer<void>();
  late final WebViewController _web = _makeWeb();

  var _clock = const VideoClock();
  Duration? _duration;
  var _disposed = false;

  WebViewController _makeWeb() {
    final params = WebViewPlatform.instance is WebKitWebViewPlatform
        ? WebKitWebViewControllerCreationParams(
            allowsInlineMediaPlayback: true,
            mediaTypesRequiringUserAction: const {},
          )
        : const PlatformWebViewControllerCreationParams();
    final web = WebViewController.fromPlatformCreationParams(params);
    // Play in Zema's own buttons is the user's tap, outside the page.
    if (web.platform case final AndroidWebViewController android) {
      unawaited(android.setMediaPlaybackRequiresUserGesture(false));
    }
    unawaited(web.setJavaScriptMode(JavaScriptMode.unrestricted));
    unawaited(web.setBackgroundColor(Colors.black));
    unawaited(
      web.setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            final url = Uri.tryParse(request.url);
            if (!request.isMainFrame ||
                url == null ||
                url.scheme == 'about' ||
                url.origin == youtubeEmbedOrigin) {
              return NavigationDecision.navigate;
            }
            if (url.scheme == 'https') unawaited(_openUrl(url));
            return NavigationDecision.prevent;
          },
        ),
      ),
    );
    unawaited(
      web.addJavaScriptChannel(
        'ZemaSync',
        onMessageReceived: (m) => _take(m.message),
      ),
    );
    return web;
  }

  void _take(String message) {
    if (_disposed) return;
    final event = YoutubeEvent.parse(message);
    switch (event) {
      case null:
        return;
      case YoutubeReady():
        if (!_ready.isCompleted) _ready.complete();
      case YoutubeProblem(:final problem):
        _log.info('YouTube player: ${problem.name}');
        if (!_ready.isCompleted) {
          _ready.completeError(VideoFailure(problem));
        } else {
          _problems.add(problem);
        }
      case YoutubeProgress():
        final wasPlaying = _clock.playing;
        _clock = VideoClock(
          playing: event.playing,
          position: event.position,
          speed: event.speed,
          at: clock.now(),
        );
        if (event.duration case final d? when d != _duration) {
          _duration = d;
          _durations.add(d);
        }
        if (wasPlaying != event.playing) _playing.add(event.playing);
        _positions.add(event.position);
    }
  }

  @override
  Future<Duration?> load(Uri uri) async {
    final videoId = uri.path;
    await _web.loadHtmlString(
      youtubePlayerPage(videoId),
      baseUrl: '$youtubeEmbedOrigin/',
    );
    await _ready.future.timeout(
      _loadTimeout,
      onTimeout: () => throw const VideoFailure(VideoProblem.offline),
    );
    return _duration;
  }

  Future<void> _run(String script) async {
    if (_disposed || !_ready.isCompleted) return;
    await _web.runJavaScript(script);
  }

  @override
  Future<void> play() => _run('player.playVideo()');

  @override
  Future<void> pause() => _run('player.pauseVideo()');

  @override
  Future<void> seek(Duration position) async {
    _clock = VideoClock(
      playing: _clock.playing,
      position: position,
      speed: _clock.speed,
      at: clock.now(),
    );
    if (!_disposed) _positions.add(position);
    await _run('seek(${position.inMilliseconds / 1000})');
  }

  @override
  Future<void> setSpeed(double speed) => _run('player.setPlaybackRate($speed)');

  @override
  Duration get position => _clock.positionAt(clock.now(), duration: _duration);

  @override
  Stream<Duration> get positions => _positions.stream;

  @override
  Stream<bool> get playing => _playing.stream;

  @override
  Stream<Duration> get durations => _durations.stream;

  @override
  Stream<VideoProblem> get problems => _problems.stream;

  @override
  Widget view() => WebViewWidget(controller: _web);

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    // Stops the sound at once; the page goes with the view.
    unawaited(
      _web.loadRequest(Uri.parse('about:blank')).catchError((Object _) {}),
    );
    await Future.wait([
      _positions.close(),
      _playing.close(),
      _durations.close(),
      _problems.close(),
    ]);
  }
}

/// Where a video is between two reports from the player.
@immutable
class VideoClock {
  const VideoClock({
    this.playing = false,
    this.position = Duration.zero,
    this.speed = 1,
    this.at,
  });

  final bool playing;
  final Duration position;
  final double speed;
  final DateTime? at;

  Duration positionAt(DateTime now, {Duration? duration}) {
    final at = this.at;
    if (!playing || at == null) return position;
    final moved = position + now.difference(at) * speed;
    return duration != null && moved > duration ? duration : moved;
  }
}

/// A message from the page in [youtubePlayerPage].
sealed class YoutubeEvent {
  const YoutubeEvent();

  /// Reads [message]; null for anything else a page could send.
  static YoutubeEvent? parse(String message) {
    final Object? map;
    try {
      map = jsonDecode(message);
    } on FormatException {
      return null;
    }
    if (map is! Map) return null;
    return switch (map['e']) {
      'ready' => const YoutubeReady(),
      'error' => YoutubeProblem(switch (map['code']) {
        // The owner doesn't let it play outside YouTube.
        101 || 150 => VideoProblem.notEmbeddable,
        2 || 100 => VideoProblem.notFound,
        'offline' => VideoProblem.offline,
        _ => VideoProblem.other,
      }),
      'at' => switch (map['t']) {
        final num t when t.isFinite && t >= 0 => YoutubeProgress(
          position: _seconds(t),
          playing: map['s'] == 1,
          speed: switch (map['r']) {
            final num r when r > 0 => r.toDouble(),
            _ => 1,
          },
          duration: switch (map['d']) {
            final num d when d.isFinite && d > 0 => _seconds(d),
            _ => null,
          },
        ),
        _ => null,
      },
      _ => null,
    };
  }

  static Duration _seconds(num s) => Duration(milliseconds: (s * 1000).round());
}

class YoutubeReady extends YoutubeEvent {
  const YoutubeReady();
}

class YoutubeProblem extends YoutubeEvent {
  const YoutubeProblem(this.problem);

  final VideoProblem problem;
}

class YoutubeProgress extends YoutubeEvent {
  const YoutubeProgress({
    required this.position,
    required this.playing,
    required this.speed,
    this.duration,
  });

  final Duration position;
  final bool playing;
  final double speed;
  final Duration? duration;
}

/// The page holding YouTube's player for [videoId]. It uses YouTube's
/// privacy-enhanced host (no tracking cookies, for every video, so also
/// those made for kids), shows YouTube's own controls, and doesn't play
/// until asked.
String youtubePlayerPage(String videoId) =>
    '''
<!DOCTYPE html>
<html>
<head>
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
<meta name="referrer" content="strict-origin-when-cross-origin">
<style>html,body{margin:0;height:100%;background:#000;overflow:hidden}#player{width:100%;height:100%}</style>
</head>
<body>
<div id="player"></div>
<script>
var player, timer;
function send(m) { ZemaSync.postMessage(JSON.stringify(m)); }
function report() {
  send({e: 'at', t: player.getCurrentTime(), d: player.getDuration(),
        s: player.getPlayerState(), r: player.getPlaybackRate()});
}
function seek(t) { player.seekTo(t, true); }
function onYouTubeIframeAPIReady() {
  player = new YT.Player('player', {
    host: 'https://www.youtube-nocookie.com',
    videoId: ${jsonEncode(videoId)},
    playerVars: {playsinline: 1, rel: 0, origin: '$youtubeEmbedOrigin'},
    events: {
      onReady: function() { send({e: 'ready'}); report(); },
      onStateChange: function(s) {
        report();
        clearInterval(timer);
        if (s.data === 1) timer = setInterval(report, 200);
      },
      onPlaybackRateChange: report,
      onError: function(x) { send({e: 'error', code: x.data}); }
    }
  });
}
</script>
<script src="https://www.youtube.com/iframe_api" onerror="send({e: 'error', code: 'offline'})"></script>
</body>
</html>
''';
