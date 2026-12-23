import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

/// Keeps the last crash on the phone, for the listener to add to their
/// feedback. Nothing is sent by itself. Only error types and places in the
/// code are kept, never messages: those can hold file names or song titles.
class CrashLog {
  const CrashLog(this._folder);

  /// Written by CrashLog.kt when Android code crashes.
  static const nativeFile = 'last_native_crash.txt';
  static const dartFile = 'last_error.txt';

  static const _maxFrames = 12;

  final Directory _folder;

  File get _native => File('${_folder.path}/$nativeFile');
  File get _dart => File('${_folder.path}/$dartFile');

  /// Records errors nothing caught, on top of what Flutter does with them.
  void install() {
    final present = FlutterError.onError;
    FlutterError.onError = (details) {
      if (!details.silent) record(details.exception, details.stack);
      present?.call(details);
    };
    final before = PlatformDispatcher.instance.onError;
    PlatformDispatcher.instance.onError = (error, stack) {
      record(error, stack);
      return before?.call(error, stack) ?? false;
    };
  }

  void record(Object error, StackTrace? stack) {
    try {
      _dart.writeAsStringSync(
        '${DateTime.now()}\n${describeError(error, stack)}',
      );
    } on FileSystemException {
      // A full disk must not turn one error into two.
    }
  }

  /// The last crash, or null when there was none. An Android crash closes
  /// Zema, so it comes before a Dart error.
  String? read() {
    for (final file in [_native, _dart]) {
      try {
        if (file.existsSync()) return file.readAsStringSync();
      } on FileSystemException {
        continue;
      }
    }
    return null;
  }

  void clear() {
    for (final file in [_native, _dart]) {
      try {
        if (file.existsSync()) file.deleteSync();
      } on FileSystemException {
        continue;
      }
    }
  }

  @visibleForTesting
  static String describeError(Object error, StackTrace? stack) => [
    '${error.runtimeType}',
    ...'${stack ?? ''}'.trim().split('\n').take(_maxFrames),
  ].join('\n');
}

/// The phone's crash log, or null where there is no folder for it.
final crashLogProvider = FutureProvider<CrashLog?>((ref) async {
  try {
    return CrashLog(await getApplicationSupportDirectory());
  } on Exception {
    return null;
  }
}, retry: (_, _) => null);
