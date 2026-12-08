import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/theme/zema_colors.dart';
import '../../../app/theme/zema_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../account/presentation/backup_screen.dart';
import '../application/contribution_starts.dart';
import '../application/trust.dart';

String levelName(AppLocalizations l10n, ContributorLevel level) =>
    switch (level) {
      ContributorLevel.newcomer => l10n.profileLevelNew,
      ContributorLevel.trusted => l10n.profileLevelTrusted,
      ContributorLevel.reviewer => l10n.profileLevelReviewer,
      ContributorLevel.admin => l10n.profileLevelAdmin,
    };

String pointsReasonName(AppLocalizations l10n, PointsReason reason) =>
    switch (reason) {
      PointsReason.newLyrics => l10n.pointsNewLyrics,
      PointsReason.sync => l10n.pointsSync,
      PointsReason.translation => l10n.pointsTranslation,
      PointsReason.correction => l10n.pointsCorrection,
      PointsReason.recording => l10n.pointsRecording,
      PointsReason.undone => l10n.pointsUndone,
      PointsReason.rejected => l10n.pointsRejected,
      PointsReason.report => l10n.pointsReport,
    };

/// The level and points, and for a New user what is left to become
/// Trusted; nothing until the standing is known.
class _Standing extends ConsumerWidget {
  const _Standing();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final standing = ref.watch(standingProvider).value;
    if (standing == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    final settings =
        ref.watch(contributionSettingsProvider).value ??
        ContributionSettings.defaults;
    final missing = [
      if (standing.pointsToTrusted(settings) case final n when n > 0)
        l10n.profileToTrustedPoints(n),
      if (standing.acceptedToTrusted(settings) case final n when n > 0)
        l10n.profileToTrustedAccepted(n),
      if (standing.tooManyUndone(settings)) l10n.profileToTrustedUndone,
    ];
    if (standing.level != ContributorLevel.newcomer) missing.clear();
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        ZemaSpacing.screenSide,
        8,
        ZemaSpacing.screenSide,
        8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  levelName(l10n, standing.level),
                  style: textTheme.titleMedium,
                ),
              ),
              Text(
                l10n.profilePoints(standing.points),
                style: textTheme.titleMedium,
              ),
            ],
          ),
          if (missing.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              l10n.profileToTrusted,
              style: textTheme.bodyMedium?.copyWith(color: colors.muted),
            ),
            for (final line in missing)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Icon(Icons.circle, size: 6, color: colors.muted),
                    const SizedBox(width: 8),
                    Expanded(child: Text(line, style: textTheme.bodyMedium)),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// The user's points, newest first, each with why and for which song.
class PointsScreen extends ConsumerWidget {
  const PointsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.pointsTitle)),
      body: switch (ref.watch(pointsProvider)) {
        AsyncData(value: final entries) => ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            const _Standing(),
            if (entries.isEmpty)
              Padding(
                padding: const EdgeInsets.all(ZemaSpacing.screenSide),
                child: Text(l10n.pointsEmpty, textAlign: TextAlign.center),
              ),
            for (final e in entries)
              ListTile(
                title: Text(pointsReasonName(l10n, e.reason)),
                subtitle: Text(
                  [
                    ?switch (e.songId) {
                      final id? => ref.watch(catalogEntryProvider(id))?.title,
                      null => null,
                    },
                    formatBackupTime(context, e.createdAt),
                  ].join(' · '),
                  style: textTheme.bodySmall?.copyWith(color: colors.muted),
                ),
                trailing: Text(
                  e.points > 0 ? '+${e.points}' : '${e.points}',
                  style: textTheme.titleMedium,
                ),
              ),
          ],
        ),
        AsyncError() => Center(
          child: Padding(
            padding: const EdgeInsets.all(ZemaSpacing.screenSide),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.myContributionsOffline, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => ref.invalidate(pointsProvider),
                  child: Text(l10n.actionTryAgain),
                ),
              ],
            ),
          ),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}
