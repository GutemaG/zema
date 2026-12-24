import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/database/database_provider.dart';
import '../../../app/database/drafts_dao.dart';
import '../../../app/database/own_copies_dao.dart';
import '../../../app/database/zema_database.dart';
import '../data/shared_audio.dart';
import 'own_copies.dart';

final _log = Logger('contribute.drafts');

/// How long the editor waits after a change before saving it.
const draftSaveDelay = Duration(milliseconds: 300);

/// The saved drafts, last changed first (S05).
final draftsProvider = StreamProvider<List<SavedDraft>>(
  (ref) => ref.watch(databaseProvider).draftsDao.watchAll(),
);

/// The latest draft for track [trackId] with lines timed and lyrics that
/// are fine, or null: the player shows its sync before it is sent.
final trackDraftProvider = Provider.family<AsyncValue<SavedDraft?>, int>(
  (ref, trackId) => ref
      .watch(draftsProvider)
      .whenData(
        (drafts) => drafts
            .where(
              (d) =>
                  d.draft.trackId == trackId &&
                  d.draft.lyricsErrors.isEmpty &&
                  localCopyOf(d.id, d.draft)?.timing != null,
            )
            .firstOrNull,
      ),
);

/// Starts a new draft (a new song, unless [draft] says otherwise) and
/// returns its id.
Future<int> startDraft(
  WidgetRef ref, {
  ContributionDraft draft = const ContributionDraft(),
}) => ref.read(databaseProvider).draftsDao.create(draft, now: clock.now());

/// The draft already doing what [draft] would for the same song on the
/// phone (same kind, track and catalog song), the last changed; null when
/// there is none or [draft] has no track.
Future<SavedDraft?> sameDraft(WidgetRef ref, ContributionDraft draft) async {
  final trackId = draft.trackId;
  if (trackId == null) return null;
  final same = [
    for (final saved in await ref.read(databaseProvider).draftsDao.all())
      if (saved.draft.kind == draft.kind &&
          saved.draft.trackId == trackId &&
          saved.draft.songId == draft.songId)
        saved,
  ]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  return same.firstOrNull;
}

/// Deletes draft [id] with the lyrics saved from it on this phone only, and
/// Zema's copy of a file shared for it unless a contribution sent with it
/// still keeps it.
Future<void> deleteDraft(WidgetRef ref, int id) =>
    deleteDraftIn(ref.read(databaseProvider), id);

/// [deleteDraft] in [database], for callers that may be gone before it
/// finishes.
Future<void> deleteDraftIn(ZemaDatabase database, int id) async {
  final path = (await database.draftsDao.get(id))?.draft.audioPath;
  await database.transaction(() async {
    await database.ownCopiesDao.remove(localCopyId(id));
    await database.draftsDao.remove(id);
  });
  if (!(await database.ownCopiesDao.audioPaths()).contains(path)) {
    await deleteSharedAudio(path);
  }
}

/// One draft being edited: loads it, applies each change at once, and saves
/// it [draftSaveDelay] after the last change, at once when the app goes to
/// the background, and when the editor closes. Null while loading, or when
/// the draft no longer exists.
final draftEditorProvider = AsyncNotifierProvider.autoDispose
    .family<DraftEditor, ContributionDraft?, int>(DraftEditor.new);

class DraftEditor extends AsyncNotifier<ContributionDraft?> {
  DraftEditor(this.id);

  final int id;
  Timer? _timer;
  ContributionDraft? _unsaved;
  Future<void> _saving = Future.value();

  /// The draft when its lines were last timed: lyrics typed back after
  /// being removed get their times back from it.
  ContributionDraft? _timed;

  @override
  Future<ContributionDraft?> build() async {
    final database = ref.read(databaseProvider);
    final lifecycle = AppLifecycleListener(onPause: () => unawaited(flush()));
    ref.onDispose(() {
      lifecycle.dispose();
      _timer?.cancel();
      final unsaved = _unsaved;
      // The provider is gone; save what's left without it.
      if (unsaved != null) {
        _unsaved = null;
        unawaited(_write(database, unsaved));
      }
    });
    return (await database.draftsDao.get(id))?.draft;
  }

  /// [next] with the lines that stay from [current] keeping their times.
  ContributionDraft _keepTimes(
    ContributionDraft current,
    ContributionDraft next,
  ) {
    if (!listEquals(next.starts, current.starts) ||
        next.recording != current.recording ||
        next.kind != current.kind ||
        next.songId != current.songId) {
      _timed = next;
      return next;
    }
    final timed = _timed ??= current;
    if (next.song == current.song) return next;
    int count(List<Duration?> starts) => starts.nonNulls.length;
    final kept = carryStarts(current.song, current.starts, next.song);
    final back = carryStarts(timed.song, timed.starts, next.song);
    return next.copyWith(starts: count(back) > count(kept) ? back : kept);
  }

  /// Applies [change] to the draft; it is saved shortly after. When it
  /// changes the lyrics, the lines that stay keep their times.
  void edit(ContributionDraft Function(ContributionDraft draft) change) {
    final current = state.value;
    if (current == null) return;
    final changed = change(current);
    if (changed == current) return;
    final next = _keepTimes(current, changed);
    state = AsyncData(next);
    _unsaved = next;
    _timer?.cancel();
    _timer = Timer(draftSaveDelay, () => unawaited(flush()));
  }

  /// Saves a pending change now.
  Future<void> flush() {
    _timer?.cancel();
    final unsaved = _unsaved;
    if (unsaved == null) return _saving;
    _unsaved = null;
    return _write(ref.read(databaseProvider), unsaved);
  }

  /// Saves [draft], and the lyrics saved on this phone from it.
  Future<void> _write(ZemaDatabase database, ContributionDraft draft) =>
      _saving = _saving.then(
        (_) => database.draftsDao
            .save(id, draft, now: clock.now())
            .then((_) => refreshLocalCopy(database, id, draft))
            .then<void>(
              (_) {},
              onError: (Object e) => _log.warning('Saving draft $id failed', e),
            ),
      );
}
