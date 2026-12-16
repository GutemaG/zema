import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:logging/logging.dart';

final _log = Logger('detection.tapsync');

/// What the small window for timing lines over the YouTube app shows. All
/// its words come from here, in the app's language.
@immutable
class TapSyncView {
  const TapSyncView({
    required this.source,
    required this.header,
    required this.line,
    required this.next,
    required this.button,
    required this.action,
    required this.undo,
    required this.close,
  });

  /// The app whose position taps are read from.
  final String source;
  final String header;
  final String line;
  final String next;
  final String button;

  /// What [button] does; null greys it out.
  final TapSyncAction? action;
  final String undo;
  final String close;

  Map<String, Object?> toMap() => {
    'source': source,
    'header': header,
    'line': line,
    'next': next,
    'button': button,
    'action': ?action?.name,
    'undo': undo,
    'close': close,
  };
}

/// [tap] times the line, [use] says the playing video is the right one,
/// [done] goes back to Zema.
enum TapSyncAction { tap, use, done }

sealed class TapSyncEvent {
  const TapSyncEvent();

  static TapSyncEvent? fromMap(Object? value) => switch (value) {
    {'type': 'tap', 'positionMs': final num ms} => TapSyncTapped(
      Duration(milliseconds: ms.toInt()),
    ),
    {'type': 'use'} => const TapSyncUse(),
    {'type': 'undo'} => const TapSyncUndo(),
    {'type': 'closed'} => const TapSyncClosed(),
    _ => null,
  };
}

class TapSyncTapped extends TapSyncEvent {
  const TapSyncTapped(this.position);

  /// Where the other app was when the finger touched the button.
  final Duration position;
}

class TapSyncUse extends TapSyncEvent {
  const TapSyncUse();
}

class TapSyncUndo extends TapSyncEvent {
  const TapSyncUndo();
}

class TapSyncClosed extends TapSyncEvent {
  const TapSyncClosed();
}

/// The window for timing lines while another app plays. It only reads that
/// app's position and never controls it. Android only.
abstract interface class TapSync {
  bool get supported;

  /// Shows the window, or changes what it shows.
  Future<bool> show(TapSyncView view);
  Future<void> hide();
  Stream<TapSyncEvent> get events;
}

class NoTapSync implements TapSync {
  const NoTapSync();

  @override
  bool get supported => false;

  @override
  Future<bool> show(TapSyncView view) async => false;

  @override
  Future<void> hide() async {}

  @override
  Stream<TapSyncEvent> get events => const Stream.empty();
}

class AndroidTapSync implements TapSync {
  const AndroidTapSync([
    this._methods = const MethodChannel('zema/tap_sync'),
    this._events = const EventChannel('zema/tap_sync/events'),
  ]);

  final MethodChannel _methods;
  final EventChannel _events;

  @override
  bool get supported => true;

  @override
  Future<bool> show(TapSyncView view) async {
    try {
      return await _methods.invokeMethod<bool>('show', view.toMap()) ?? false;
    } on PlatformException catch (e) {
      _log.warning('Showing the timing window failed', e);
      return false;
    }
  }

  @override
  Future<void> hide() async {
    try {
      await _methods.invokeMethod<void>('hide');
    } on PlatformException catch (e) {
      _log.warning('Hiding the timing window failed', e);
    }
  }

  @override
  Stream<TapSyncEvent> get events => _events
      .receiveBroadcastStream()
      .map(TapSyncEvent.fromMap)
      .where((event) => event != null)
      .cast<TapSyncEvent>();
}
