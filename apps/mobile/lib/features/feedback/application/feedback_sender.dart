import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/app_version_provider.dart';
import '../../../app/backend/backend_providers.dart';
import '../../../app/l10n/language_providers.dart';
import '../../../app/preferences_provider.dart';
import '../../catalog/application/report_sender.dart';
import '../../library/data/media_store_library_scanner.dart';

final _log = Logger('feedback');

/// The longest feedback message the backend takes.
const maxFeedbackLength = 2000;

/// The longest contact (email or phone) the backend takes.
const maxContactLength = 200;

const _maxAppInfoLength = 200;

/// What became of feedback.
enum FeedbackOutcome {
  /// The backend has it.
  sent,

  /// The backend couldn't be reached; the screen keeps the message.
  offline,

  /// This install has sent the most feedback for today.
  limited,

  /// The backend refused it.
  failed,
}

/// Sends a listener's feedback about the app. Nothing is queued: offline,
/// the screen keeps the message for the listener to try again.
class FeedbackSender {
  FeedbackSender({
    required this._catalog,
    required this._preferences,
    required this._appInfo,
  });

  final CatalogRepository? _catalog;
  final SharedPreferences _preferences;
  final Future<String> Function() _appInfo;

  /// Sends [message] as [feedbackId], a UUID the screen keeps between tries,
  /// so a try whose answer was lost isn't stored twice. [crash], the details
  /// of a crash, goes under the message, cut to the room left.
  Future<FeedbackOutcome> send({
    required FeedbackKind kind,
    required String message,
    required String feedbackId,
    String? contact,
    String? crash,
  }) async {
    final catalog = _catalog;
    if (catalog == null) return FeedbackOutcome.failed;
    try {
      await catalog.sendFeedback(
        kind: kind,
        message: withCrash(message, crash),
        installId: installId(_preferences),
        contact: contact,
        appInfo: await _appInfo(),
        feedbackId: feedbackId,
      );
      return FeedbackOutcome.sent;
    } on NetworkFailure catch (e) {
      _log.info('Feedback not sent: offline', e);
      return FeedbackOutcome.offline;
    } on RateLimitFailure catch (e) {
      _log.info('Feedback refused: daily limit', e);
      return FeedbackOutcome.limited;
    } on ZemaFailure catch (e) {
      _log.warning('Feedback refused', e);
      return FeedbackOutcome.failed;
    }
  }
}

/// [message] with [crash] under it, together at most [maxFeedbackLength].
String withCrash(String message, String? crash) {
  if (crash == null) return message;
  final all = '$message\n\n— Crash —\n$crash';
  return all.length <= maxFeedbackLength
      ? all
      : all.substring(0, maxFeedbackLength);
}

/// What is sent with feedback, e.g. `Zema 1.0.0 (3) · Android 15 (API 35)
/// · am`: app version, phone system and app language. Nothing that
/// identifies the phone or the listener.
final feedbackAppInfoProvider = Provider<Future<String> Function()>((ref) {
  return () async {
    final version = await ref
        .read(appVersionProvider.future)
        .catchError((Object _) => '?');
    final system = await _system();
    final language = ref.read(appLanguageProvider).code;
    final info = 'Zema $version · $system · $language';
    return info.length <= _maxAppInfoLength
        ? info
        : info.substring(0, _maxAppInfoLength);
  };
});

Future<String> _system() async {
  if (Platform.isAndroid) {
    try {
      final sdk = await const MethodChannel(
        MediaStoreLibraryScanner.channelName,
      ).invokeMethod<int>('sdkInt');
      if (sdk != null) return 'Android API $sdk';
    } on Exception catch (e) {
      _log.fine('Android version not read', e);
    }
    return 'Android';
  }
  return '${Platform.operatingSystem} ${Platform.operatingSystemVersion}';
}

final feedbackSenderProvider = Provider<FeedbackSender>(
  (ref) => FeedbackSender(
    catalog: ref.watch(catalogRepositoryProvider),
    preferences: ref.watch(sharedPreferencesProvider),
    appInfo: ref.watch(feedbackAppInfoProvider),
  ),
);

/// Whether this build can send feedback: it has a backend.
final canSendFeedbackProvider = Provider<bool>(
  (ref) => ref.watch(catalogRepositoryProvider) != null,
);
