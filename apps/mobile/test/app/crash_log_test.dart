import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zema/app/crash_log.dart';

void main() {
  late Directory folder;
  late CrashLog log;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('crash_log');
    log = CrashLog(folder);
  });
  tearDown(() => folder.deleteSync(recursive: true));

  test('keeps the kind of error and the place, never the message', () {
    expect(log.read(), isNull);
    log.record(StateError('/music/My private song.mp3'), StackTrace.current);
    final text = log.read()!;
    expect(text, contains('StateError'));
    expect(text, contains('crash_log_test.dart'));
    expect(text, isNot(contains('private')));
  });

  test('a crash in Android code comes first, and clearing forgets both', () {
    log.record(StateError('x'), null);
    File('${folder.path}/${CrashLog.nativeFile}').writeAsStringSync('native');
    expect(log.read(), 'native');
    log.clear();
    expect(log.read(), isNull);
  });

  test('uncaught Flutter errors are kept and still reported', () {
    final before = FlutterError.onError;
    final platform = PlatformDispatcher.instance.onError;
    addTearDown(() {
      FlutterError.onError = before;
      PlatformDispatcher.instance.onError = platform;
    });
    final reported = <Object>[];
    FlutterError.onError = (d) => reported.add(d.exception);
    log.install();
    final error = ArgumentError('x');
    FlutterError.onError!(FlutterErrorDetails(exception: error));
    expect(reported, [error]);
    expect(log.read(), contains('ArgumentError'));
  });
}
