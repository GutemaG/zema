import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:logging/logging.dart';

import '../../../app/theme/zema_colors.dart';

final _log = Logger('detection.overlay');

@immutable
class OverlayLine {
  const OverlayLine(this.text, {this.at});

  final String text;
  final Duration? at;

  Map<String, Object?> toMap() => {'text': text, 'atMs': ?at?.inMilliseconds};

  @override
  bool operator ==(Object other) =>
      other is OverlayLine && other.text == text && other.at == at;

  @override
  int get hashCode => Object.hash(text, at);

  @override
  String toString() => 'OverlayLine($at $text)';
}

sealed class OverlayContent {
  const OverlayContent({required this.key, required this.source});

  final String key;
  final String source;

  Map<String, Object?> toMap();
}

@immutable
class OverlaySheet extends OverlayContent {
  const OverlaySheet({
    required super.key,
    required super.source,
    required this.songId,
    required this.title,
    required this.lines,
    this.artist,
    this.offset = Duration.zero,
    this.failed = false,
  });

  final String songId;
  final String title;
  final String? artist;
  final List<OverlayLine> lines;
  final Duration offset;
  final bool failed;

  @override
  Map<String, Object?> toMap() => {
    'kind': 'lyrics',
    'key': key,
    'source': source,
    // Empty for the user's own lyrics, which have no page in the catalog.
    if (songId.isNotEmpty) 'songId': songId,
    'title': title,
    'artist': ?artist,
    'offsetMs': offset.inMilliseconds,
    'failed': failed,
    'lines': [for (final line in lines) line.toMap()],
  };

  @override
  bool operator ==(Object other) =>
      other is OverlaySheet &&
      other.key == key &&
      other.source == source &&
      other.songId == songId &&
      other.title == title &&
      other.artist == artist &&
      other.offset == offset &&
      other.failed == failed &&
      listEquals(other.lines, lines);

  @override
  int get hashCode => Object.hash(
    key,
    source,
    songId,
    title,
    artist,
    offset,
    failed,
    Object.hashAll(lines),
  );

  @override
  String toString() => 'OverlaySheet($songId for $key, ${lines.length} lines)';
}

@immutable
class OverlayQuestion extends OverlayContent {
  const OverlayQuestion({
    required super.key,
    required super.source,
    required this.songId,
    required this.title,
    this.artist,
  });

  final String songId;
  final String title;
  final String? artist;

  @override
  Map<String, Object?> toMap() => {
    'kind': 'question',
    'key': key,
    'source': source,
    'songId': songId,
    'title': title,
    'artist': ?artist,
  };

  @override
  bool operator ==(Object other) =>
      other is OverlayQuestion &&
      other.key == key &&
      other.source == source &&
      other.songId == songId &&
      other.title == title &&
      other.artist == artist;

  @override
  int get hashCode => Object.hash(key, source, songId, title, artist);

  @override
  String toString() => 'OverlayQuestion($songId for $key)';
}

sealed class OverlayAction {
  const OverlayAction(this.key);

  final String key;

  static OverlayAction? fromMap(Object? value) {
    if (value is! Map) return null;
    final key = value['key'];
    if (key is! String) return null;
    return switch (value['type']) {
      'closed' => OverlayClosed(key),
      'offset' => OverlayOffset(
        key,
        Duration(milliseconds: (value['offsetMs'] as num?)?.toInt() ?? 0),
      ),
      'open' => OverlayOpened(key, songId: value['songId'] as String?),
      'confirm' => switch (value['songId']) {
        final String id => OverlayConfirmed(key, id),
        _ => null,
      },
      'notMezmur' => OverlayNotMezmur(key),
      _ => null,
    };
  }
}

class OverlayClosed extends OverlayAction {
  const OverlayClosed(super.key);
}

class OverlayOffset extends OverlayAction {
  const OverlayOffset(super.key, this.offset);

  final Duration offset;
}

class OverlayOpened extends OverlayAction {
  const OverlayOpened(super.key, {this.songId});

  final String? songId;
}

class OverlayConfirmed extends OverlayAction {
  const OverlayConfirmed(super.key, this.songId);

  final String songId;
}

class OverlayNotMezmur extends OverlayAction {
  const OverlayNotMezmur(super.key);
}

enum OverlayStart { bubble, bar, tap }

/// How the expanded lyrics show: the current line large, or the whole song.
enum OverlayView { focus, list }

/// A background the floating lyrics can have, with the text colors on it.
/// Android's overlay defines them.
typedef OverlayBackground = ({
  String id,
  Color from,
  Color to,
  Color text,
  Color muted,
});

@immutable
class OverlayAppearance {
  const OverlayAppearance({
    this.textSize = 18,
    this.start = OverlayStart.bubble,
    this.view = OverlayView.focus,
    this.background = 'zema',
    this.backgrounds = const [],
  });

  static const minText = 12.0;
  static const maxText = 30.0;

  final double textSize;
  final OverlayStart start;
  final OverlayView view;

  /// The id of the picked one of [backgrounds].
  final String background;
  final List<OverlayBackground> backgrounds;

  OverlayBackground? get picked =>
      backgrounds.where((b) => b.id == background).firstOrNull;

  OverlayAppearance copyWith({
    double? textSize,
    OverlayStart? start,
    OverlayView? view,
    String? background,
  }) => OverlayAppearance(
    textSize: textSize ?? this.textSize,
    start: start ?? this.start,
    view: view ?? this.view,
    background: background ?? this.background,
    backgrounds: backgrounds,
  );

  Map<String, Object?> toMap() => {
    'textSp': textSize,
    'start': start.name,
    'view': view.name,
    'background': background,
  };

  static OverlayAppearance fromMap(Object? value) {
    if (value is! Map) return const OverlayAppearance();
    return OverlayAppearance(
      textSize: (value['textSp'] as num?)?.toDouble() ?? 18,
      start:
          OverlayStart.values.asNameMap()[value['start']] ??
          OverlayStart.bubble,
      view: OverlayView.values.asNameMap()[value['view']] ?? OverlayView.focus,
      background: value['background'] as String? ?? 'zema',
      backgrounds: [
        for (final b in value['backgrounds'] as List? ?? const [])
          if (b case {
            'id': final String id,
            'from': final int from,
            'to': final int to,
            'text': final int text,
            'muted': final int muted,
          })
            (
              id: id,
              from: Color(from),
              to: Color(to),
              text: Color(text),
              muted: Color(muted),
            ),
      ],
    );
  }

  @override
  bool operator ==(Object other) =>
      other is OverlayAppearance &&
      other.textSize == textSize &&
      other.start == start &&
      other.view == view &&
      other.background == background &&
      listEquals(other.backgrounds, backgrounds);

  @override
  int get hashCode => Object.hash(
    textSize,
    start,
    view,
    background,
    Object.hashAll(backgrounds),
  );
}

abstract interface class LyricsOverlay {
  Future<bool> canShow();

  Future<void> openSettings();

  Future<bool> show(OverlayContent content);

  /// [show]s [content] with its lyrics open, not as the small button: the
  /// user asked for them.
  Future<bool> showOpen(OverlayContent content);

  Future<void> hide();

  /// Brings app [package] to the front, where the lyrics float: they step
  /// aside while Zema is open. False when it can't be opened.
  Future<bool> openApp(String package);

  /// Gives the sheets of [source] its clock: at [at], [position] and
  /// [playing]. For sources Android doesn't report, such as Zema itself.
  Future<void> setClock(
    String source, {
    required bool playing,
    required Duration position,
    required DateTime at,
    Duration? duration,
  });

  Future<OverlayAppearance> appearance();

  Future<void> setAppearance(OverlayAppearance appearance);

  /// Draws the lyrics in [colors] from now on, also while Zema is closed.
  Future<void> setColors(ZemaColors colors);

  Stream<OverlayAction> get actions;
}

class NoLyricsOverlay implements LyricsOverlay {
  const NoLyricsOverlay();

  @override
  Future<bool> canShow() async => false;

  @override
  Future<void> openSettings() async {}

  @override
  Future<bool> show(OverlayContent content) async => false;

  @override
  Future<bool> showOpen(OverlayContent content) async => false;

  @override
  Future<void> hide() async {}

  @override
  Future<bool> openApp(String package) async => false;

  @override
  Future<void> setClock(
    String source, {
    required bool playing,
    required Duration position,
    required DateTime at,
    Duration? duration,
  }) async {}

  @override
  Future<OverlayAppearance> appearance() async => const OverlayAppearance();

  @override
  Future<void> setAppearance(OverlayAppearance appearance) async {}

  @override
  Future<void> setColors(ZemaColors colors) async {}

  @override
  Stream<OverlayAction> get actions => const Stream.empty();
}

class AndroidLyricsOverlay implements LyricsOverlay {
  const AndroidLyricsOverlay([
    this._methods = const MethodChannel('zema/overlay'),
    this._events = const EventChannel('zema/overlay/events'),
  ]);

  final MethodChannel _methods;
  final EventChannel _events;

  @override
  Future<bool> canShow() async =>
      await _call<bool>('canShow', 'Checking the overlay permission') ?? false;

  @override
  Future<void> openSettings() =>
      _call<void>('openSettings', 'Opening the overlay settings');

  @override
  Future<bool> show(OverlayContent content) async =>
      await _call<bool>('show', 'Showing lyrics', content.toMap()) ?? false;

  @override
  Future<bool> showOpen(OverlayContent content) async =>
      await _call<bool>('show', 'Showing lyrics', {
        ...content.toMap(),
        'mode': 'panel',
      }) ??
      false;

  @override
  Future<void> hide() => _call<void>('hide', 'Hiding lyrics');

  @override
  Future<bool> openApp(String package) async =>
      await _call<bool>('openApp', 'Opening $package', package) ?? false;

  @override
  Future<void> setClock(
    String source, {
    required bool playing,
    required Duration position,
    required DateTime at,
    Duration? duration,
  }) => _call<void>('clock', 'Timing lyrics', {
    'sourcePackage': source,
    'playbackState': playing ? 'playing' : 'paused',
    'positionMs': position.inMilliseconds,
    'positionUpdatedAt': at.millisecondsSinceEpoch,
    'durationMs': ?duration?.inMilliseconds,
  });

  @override
  Future<OverlayAppearance> appearance() async => OverlayAppearance.fromMap(
    await _call<Map<Object?, Object?>>('appearance', 'Reading the appearance'),
  );

  @override
  Future<void> setAppearance(OverlayAppearance appearance) =>
      _call<void>('setAppearance', 'Saving the appearance', appearance.toMap());

  @override
  Future<void> setColors(ZemaColors colors) =>
      _call<void>('setColors', 'Saving the colors', {
        'surface': colors.surface.toARGB32(),
        'line': colors.line.toARGB32(),
        'text': colors.text.toARGB32(),
        'muted': colors.muted.toARGB32(),
        'faint': colors.faint.toARGB32(),
        'primary': colors.primary.toARGB32(),
        'onPrimary': colors.onPrimary.toARGB32(),
        'primaryText': colors.primaryText.toARGB32(),
        'soft': colors.soft.toARGB32(),
      });

  @override
  Stream<OverlayAction> get actions => _events
      .receiveBroadcastStream()
      .map(OverlayAction.fromMap)
      .where((action) => action != null)
      .cast<OverlayAction>()
      .handleError((Object e) => _log.warning('Overlay actions failed', e));

  Future<T?> _call<T>(String method, String what, [Object? arguments]) async {
    try {
      return await _methods.invokeMethod<T>(method, arguments);
    } on PlatformException catch (e) {
      _log.warning('$what failed', e);
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
