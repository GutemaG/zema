import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/database/database_provider.dart';
import '../../player/application/player_providers.dart';
import '../application/drafts.dart';
import '../data/sync_player.dart';
import '../application/recording.dart';

/// How far a nudge moves a start.
const nudgeStep = Duration(milliseconds: 100);

/// The recording's audio on this phone: Zema's copy of a shared file, or
/// the library track the draft points at; for a YouTube video `youtube:<id>`,
/// which only a [VideoSyncPlayer] plays. Null when it's gone.
Future<Uri?> recordingAudio(WidgetRef ref, ContributionDraft draft) async {
  final recording = draft.recording;
  if (recording == null) return null;
  if (recording.source == RecordingSource.telegram) {
    final path = draft.audioPath;
    return path == null ? null : Uri.file(path);
  }
  if (recording.source == RecordingSource.youtube) {
    final id = recording.youtubeId;
    return id == null ? null : Uri(scheme: 'youtube', path: id);
  }
  if (recording.source != RecordingSource.localFile) return null;
  final trackId = draft.trackId;
  if (trackId == null) return null;
  final tracks = await ref.read(databaseProvider).libraryDao.tracksByIds([
    trackId,
  ]);
  final track = tracks.firstOrNull;
  return track == null ? null : Uri.parse(track.uri);
}

/// Whether the recording can be played.
enum SyncAudio { loading, ready, missing }

/// What both places that time lines share, the editor's Sync tab and the
/// step-by-step flow's: the recording on its own player, where it is, and the
/// draft's starts.
mixin SyncPlayback<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  int get draftId;
  ContributionDraft get draft;

  SyncPlayer openPlayer() => ref.read(syncPlayerProvider)();

  late final SyncPlayer player = openPlayer();
  late final AppLifecycleListener _lifecycle;
  final subscriptions = <StreamSubscription<Object?>>[];

  /// On the line to time next, to scroll to it.
  final currentKey = GlobalKey();

  var audio = SyncAudio.loading;
  var position = Duration.zero;
  Duration? duration;
  var playing = false;

  late final List<LineOccurrence> lines = expandPlayOrder(draft.song)
      .occurrences;

  List<Duration?> get lineStarts => startsFor(draft.starts, lines.length);

  /// Zema is in front again.
  void onResumed() {}

  /// The recording didn't load because of [error].
  void onLoadFailed(Object error) {}

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onPause: () => unawaited(player.pause()),
      onResume: onResumed,
    );
    subscriptions
      ..add(player.positions.listen((p) => setState(() => position = p)))
      ..add(player.playing.listen((p) => setState(() => playing = p)));
    // After the first frame: loading changes providers (the draft's starts,
    // the main player), which isn't allowed while building.
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_load()));
  }

  Future<void> _load() async {
    // Only one thing plays at a time.
    unawaited(ref.read(audioHandlerProvider).pause());
    if (draft.starts.length != lines.length) changeStarts((starts) => starts);
    final uri = await recordingAudio(ref, draft);
    if (!mounted) return;
    if (uri == null) {
      setState(() => audio = SyncAudio.missing);
      return;
    }
    try {
      final length = await player.load(uri);
      // Coming back to a draft part-way synced: ready a little before the
      // next line to time.
      final starts = lineStarts;
      if (nextUntimed(starts) case final next? when next > 0) {
        await player.seek(redoPosition(starts, next));
      }
      if (mounted) {
        setState(() {
          duration = length ?? duration;
          audio = SyncAudio.ready;
        });
        revealCurrent();
      }
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        audio = SyncAudio.missing;
        onLoadFailed(e);
      });
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    for (final s in subscriptions) {
      unawaited(s.cancel());
    }
    unawaited(player.dispose());
    super.dispose();
  }

  void editDraft(ContributionDraft Function(ContributionDraft draft) change) =>
      ref.read(draftEditorProvider(draftId).notifier).edit(change);

  /// Changes the starts of the latest draft (holding a nudge repeats faster
  /// than the screen rebuilds).
  void changeStarts(List<Duration?> Function(List<Duration?> starts) change) =>
      editDraft(
        (draft) => draft.copyWith(
          starts: change(startsFor(draft.starts, lines.length)),
        ),
      );

  /// Times the next line at [at]. When a line after it already starts
  /// before then, playback goes back to just before the line instead.
  void tapLine(Duration at) {
    final starts = lineStarts;
    if (nextUntimed(starts) case final next? when isPastNext(starts, at)) {
      unawaited(player.seek(redoPosition(starts, next)));
      return;
    }
    changeStarts((starts) => tapNext(starts, at));
  }

  /// Moves playback by [seconds] (back when negative), within the recording.
  Future<void> skip(int seconds) async {
    var at = player.position + Duration(seconds: seconds);
    if (at < Duration.zero) at = Duration.zero;
    if (duration case final total? when at > total) at = total;
    await player.seek(at);
  }

  Future<void> playPause() => playing ? player.pause() : player.play();

  void revealCurrent() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final context = currentKey.currentContext;
    if (context != null && context.mounted) {
      unawaited(
        Scrollable.ensureVisible(
          context,
          alignment: 0.3,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        ),
      );
    }
  });
}
