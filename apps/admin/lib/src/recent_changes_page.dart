import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zema_core/zema_core.dart';

import 'format.dart';
import 'session.dart';
import 'song_views.dart';
import 'strings.dart';

/// The latest live edits, newest first.
final recentChangesProvider = FutureProvider.autoDispose<List<RecentChange>>(
  (ref) => ref.watch(moderationRepositoryProvider).recentChanges(),
);

/// A part key as a moderator reads it: "Lyrics", "Sync · rec-1",
/// "Translation · en".
String partLabel(String key) {
  if (PartKey.recordingOf(key) case final recording?) {
    return '${Strings.sync} · $recording';
  }
  if (PartKey.languageOf(key) case final language?) {
    return '${Strings.translation} · $language';
  }
  return Strings.lyrics;
}

/// Live edits across songs, each with what changed and Undo.
class RecentChangesPage extends ConsumerWidget {
  const RecentChangesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(recentChangesProvider)) {
        AsyncData(value: final changes) when changes.isEmpty => const Center(
          child: Text(Strings.noChangesYet),
        ),
        AsyncData(value: final changes) => RefreshIndicator(
          onRefresh: () => ref.refresh(recentChangesProvider.future),
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [for (final c in changes) _ChangeCard(c)],
          ),
        ),
        AsyncError(:final error) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(error is NetworkFailure ? Strings.offline : '$error'),
              TextButton(
                onPressed: () => ref.invalidate(recentChangesProvider),
                child: const Text(Strings.retry),
              ),
            ],
          ),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      };
}

class _ChangeCard extends ConsumerStatefulWidget {
  const _ChangeCard(this.change);

  final RecentChange change;

  @override
  ConsumerState<_ChangeCard> createState() => _ChangeCardState();
}

class _ChangeCardState extends ConsumerState<_ChangeCard> {
  var _busy = false;

  bool get _undoable =>
      widget.change.contributionId != null &&
      widget.change.contributionStatus == ContributionStatus.approved &&
      widget.change.undoneAt == null;

  Future<void> _undo() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(Strings.undoTitle),
        content: const Text(Strings.undoBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(Strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(Strings.undo),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    String message;
    try {
      await ref
          .read(contributionRepositoryProvider)
          .undo(widget.change.contributionId!);
      message = Strings.changeUndone;
    } on ContributionFailure catch (e) {
      message = e.error == ContributionError.changedSince
          ? Strings.changedSince
          : e.code;
    } on NetworkFailure {
      message = Strings.offline;
    } on ZemaFailure catch (e) {
      message = e.message;
    }
    if (mounted) setState(() => _busy = false);
    messenger.showSnackBar(SnackBar(content: Text(message)));
    ref.invalidate(recentChangesProvider);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.change;
    final muted = TextStyle(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return Card(
      child: ExpansionTile(
        title: Text(c.songTitle),
        subtitle: Text(
          [
            partLabel(c.partKey),
            '${Strings.byAuthor} ${c.authorName ?? Strings.anonymous}',
            formatAge(c.createdAt),
            if (c.undoneAt != null ||
                c.contributionStatus == ContributionStatus.undone)
              Strings.undone,
          ].join(' · '),
          style: muted,
        ),
        trailing: _undoable
            ? OutlinedButton(
                onPressed: _busy ? null : _undo,
                child: const Text(Strings.undo),
              )
            : null,
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [ChangeView(change: c)],
      ),
    );
  }
}

/// What one revision changed in its part.
class ChangeView extends StatelessWidget {
  const ChangeView({super.key, required this.change});

  final RecentChange change;

  @override
  Widget build(BuildContext context) {
    final key = change.partKey;
    final content = change.content;
    final previous = change.previous;
    try {
      if (key == PartKey.lyrics && content != null) {
        final edited = Song.fromJson(content);
        return previous == null
            ? SongLines(edited)
            : LineChanges(base: Song.fromJson(previous), edited: edited);
      }
      if (PartKey.languageOf(key) != null && content != null) {
        return TranslationLines(SongTranslation.fromJson(content));
      }
      if (content case {'startsMs': final List<Object?> starts}) {
        return Text('${starts.length} ${Strings.starts}');
      }
    } on LyricsFormatFailure catch (e) {
      return Text(e.message);
    }
    return const Text(Strings.undone);
  }
}
