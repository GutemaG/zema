import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zema_core/zema_core.dart';

import 'choice.dart';
import 'format.dart';
import 'reports_page.dart';
import 'session.dart';
import 'strings.dart';

/// Which feedback is listed; null for all.
final feedbackStatusProvider =
    NotifierProvider<Choice<ReportStatus?>, ReportStatus?>(
      () => Choice(ReportStatus.open),
    );

final feedbackProvider = FutureProvider.autoDispose<List<ModeratorFeedback>>(
  (ref) => ref
      .watch(moderationRepositoryProvider)
      .feedback(ref.watch(feedbackStatusProvider)),
);

String feedbackKindLabel(FeedbackKind kind) => switch (kind) {
  FeedbackKind.problem => Strings.feedbackProblem,
  FeedbackKind.idea => Strings.feedbackIdea,
  FeedbackKind.other => Strings.feedbackOther,
};

/// Listeners' feedback about the app, newest first: what it's about, the
/// message, the contact they gave (if any) and their app's version, phone
/// system and language. Resolve or dismiss each, like reports.
class FeedbackPage extends ConsumerWidget {
  const FeedbackPage({super.key});

  Future<void> _close(
    BuildContext context,
    WidgetRef ref,
    ModeratorFeedback feedback,
    ReportStatus status,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(moderationRepositoryProvider)
          .resolveFeedback(feedback.id, status);
    } on ZemaFailure catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(e is NetworkFailure ? Strings.offline : e.message),
        ),
      );
    }
    ref.invalidate(feedbackProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(feedbackStatusProvider);
    final textTheme = Theme.of(context).textTheme;
    final muted = TextStyle(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final s in [...ReportStatus.values, null])
                ChoiceChip(
                  label: Text(statusLabel(s)),
                  selected: status == s,
                  onSelected: (_) =>
                      ref.read(feedbackStatusProvider.notifier).pick(s),
                ),
              IconButton(
                tooltip: Strings.reload,
                onPressed: () => ref.invalidate(feedbackProvider),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
        ),
        Expanded(
          child: switch (ref.watch(feedbackProvider)) {
            AsyncData(value: final list) when list.isEmpty => const Center(
              child: Text(Strings.feedbackEmpty),
            ),
            AsyncData(value: final list) => ListView(
              padding: const EdgeInsets.all(12),
              children: [
                for (final feedback in list)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            [
                              feedbackKindLabel(feedback.kind),
                              formatAge(feedback.createdAt),
                              if (feedback.status != ReportStatus.open)
                                statusLabel(feedback.status),
                            ].join(' · '),
                            style: textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          SelectableText(feedback.message),
                          const SizedBox(height: 8),
                          SelectableText(switch (feedback.contact) {
                            final contact? => '${Strings.replyTo}: $contact',
                            null => Strings.noContact,
                          }, style: feedback.contact == null ? muted : null),
                          if (feedback.appInfo case final info?)
                            SelectableText(info, style: muted),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: [
                              if (feedback.status != ReportStatus.dismissed)
                                OutlinedButton(
                                  onPressed: () => _close(
                                    context,
                                    ref,
                                    feedback,
                                    ReportStatus.dismissed,
                                  ),
                                  child: const Text(Strings.dismiss),
                                ),
                              if (feedback.status != ReportStatus.resolved)
                                FilledButton(
                                  onPressed: () => _close(
                                    context,
                                    ref,
                                    feedback,
                                    ReportStatus.resolved,
                                  ),
                                  child: const Text(Strings.resolve),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            AsyncError(:final error) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(error is NetworkFailure ? Strings.offline : '$error'),
                  TextButton(
                    onPressed: () => ref.invalidate(feedbackProvider),
                    child: const Text(Strings.retry),
                  ),
                ],
              ),
            ),
            _ => const Center(child: CircularProgressIndicator()),
          },
        ),
      ],
    );
  }
}
