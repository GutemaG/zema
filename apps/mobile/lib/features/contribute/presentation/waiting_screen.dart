import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/theme/zema_colors.dart';
import '../../../app/theme/zema_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../account/application/account_providers.dart';
import '../../account/presentation/backup_screen.dart';
import 'my_contributions_screen.dart';

/// Others' contributions waiting to go live; Trusted users and up see them.
final waitingContributionsProvider =
    FutureProvider.autoDispose<List<QueuedContribution>>((ref) async {
      final repository = ref.watch(contributionRepositoryProvider);
      if (repository == null) return const [];
      return repository.waiting();
    });

/// What a waiting contribution adds, as plain lines.
List<String> previewLines(QueuedContribution item) {
  final c = item.contribution;
  if (c.translation case final t?) {
    return [
      for (final MapEntry(:key, :value) in t.lines.entries) '$key → $value',
    ];
  }
  if (c.song case final song?) {
    return [
      for (final section in song.sections)
        for (final line in section.lines) line.text,
    ];
  }
  if (c.timing case final timing?) {
    return [for (final start in timing.starts) formatClock(start)];
  }
  return const [];
}

/// "1:05".
String formatClock(Duration d) =>
    '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

/// Others' contributions that go live on their own unless someone objects;
/// Object sends one to a reviewer with a note.
class WaitingScreen extends ConsumerWidget {
  const WaitingScreen({super.key});

  Future<void> _object(
    BuildContext context,
    WidgetRef ref,
    QueuedContribution item,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final note = await showDialog<String>(
      context: context,
      builder: (_) => const _ObjectionDialog(),
    );
    final repository = ref.read(contributionRepositoryProvider);
    if (note == null || note.trim().isEmpty || repository == null) return;
    try {
      await repository.object(item.id, note.trim());
      messenger.showSnackBar(SnackBar(content: Text(l10n.reviewObjected)));
    } on ZemaFailure catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            e is NetworkFailure
                ? l10n.reviewOffline
                : l10n.reviewAlreadyReviewed,
          ),
        ),
      );
    }
    ref.invalidate(waitingContributionsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.reviewWaitingTitle)),
      body: switch (ref.watch(waitingContributionsProvider)) {
        AsyncData(value: final items) when items.isEmpty => Center(
          child: Text(l10n.reviewWaitingEmpty),
        ),
        AsyncData(value: final items) => RefreshIndicator(
          onRefresh: () => ref.refresh(waitingContributionsProvider.future),
          child: ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: ZemaSpacing.screenSide,
              vertical: 8,
            ),
            children: [
              for (final item in items)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ExpansionTile(
                    title: Text(
                      item.contribution.song?.title ??
                          item.currentSong?.song.title ??
                          item.contribution.songId ??
                          '',
                    ),
                    subtitle: Text(
                      [
                        contributionKindName(l10n, item.kind),
                        ?item.authorName,
                        if (item.goLiveAt case final at?)
                          l10n.myContributionsGoesLive(
                            formatBackupTime(context, at),
                          ),
                      ].join(' · '),
                      style: textTheme.bodySmall?.copyWith(color: colors.muted),
                    ),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    children: [
                      for (final line in previewLines(item)) Text(line),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton.icon(
                          onPressed: () =>
                              unawaited(_object(context, ref, item)),
                          icon: const Icon(Icons.flag_outlined),
                          label: Text(l10n.reviewObject),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        AsyncError() => Center(
          child: Padding(
            padding: const EdgeInsets.all(ZemaSpacing.screenSide),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.reviewQueueOffline, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => ref.invalidate(waitingContributionsProvider),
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

class _ObjectionDialog extends StatefulWidget {
  const _ObjectionDialog();

  @override
  State<_ObjectionDialog> createState() => _ObjectionDialogState();
}

class _ObjectionDialogState extends State<_ObjectionDialog> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.reviewObjectTitle),
      content: TextField(
        controller: _note,
        autofocus: true,
        maxLength: maxNoteLength,
        minLines: 1,
        maxLines: 4,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(hintText: l10n.reviewNoteHint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.actionCancel),
        ),
        ListenableBuilder(
          listenable: _note,
          builder: (context, _) => FilledButton(
            onPressed: _note.text.trim().isEmpty
                ? null
                : () => Navigator.pop(context, _note.text),
            child: Text(l10n.reviewObject),
          ),
        ),
      ],
    );
  }
}
