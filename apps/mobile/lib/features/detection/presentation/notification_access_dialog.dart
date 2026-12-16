import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../application/detection_providers.dart';

/// Says what notification access is used for, and opens its settings only
/// when the user agrees. Google Play asks for this before access that works
/// in the background.
Future<void> openNotificationAccess(BuildContext context, WidgetRef ref) async {
  final detector = ref.read(playbackDetectorProvider);
  final agreed = await showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      return AlertDialog(
        title: Text(l10n.detectionPermissionNotifications),
        content: SingleChildScrollView(
          child: Text(l10n.notificationAccessMessage),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.actionNotNow),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.actionContinue),
          ),
        ],
      );
    },
  );
  if (agreed ?? false) await detector.openAccessSettings();
}
