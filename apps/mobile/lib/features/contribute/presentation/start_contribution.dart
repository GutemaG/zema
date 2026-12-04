import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/routes.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/drafts.dart';

/// Starts [draft] (a new song unless it says otherwise) and opens it. Every
/// way into contributing goes through here. When a draft for the same song
/// already exists, the user continues it or starts over, which deletes it.
/// No account is needed: drafts and lyrics saved on this phone are local,
/// and only sending one for review asks a guest to sign in (S22).
Future<void> startContribution(
  BuildContext context,
  WidgetRef ref, {
  ContributionDraft draft = const ContributionDraft(),
}) async {
  if (await sameDraft(ref, draft) case final saved?) {
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context);
    final resume = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.draftResumeTitle),
        content: Text(l10n.draftResumeBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l10n.draftResumeStartOver),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(l10n.draftResumeContinue),
          ),
        ],
      ),
    );
    if (resume == null || !context.mounted) return;
    if (resume) {
      await context.push<void>(AppRoutes.draft(saved.id));
      return;
    }
    await deleteDraft(ref, saved.id);
  }
  final id = await startDraft(ref, draft: draft);
  if (context.mounted) await context.push<void>(AppRoutes.draft(id));
}
