import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../account/application/account_providers.dart';
import '../../contribute/application/contribution_starts.dart';
import '../../contribute/presentation/start_contribution.dart';
import '../../lyrics/application/track_lyrics.dart';
import '../application/detected_song.dart';
import '../application/lyrics_overlay_sync.dart';
import '../application/tap_sync_session.dart';

/// What Sync lyrics does for [match], a YouTube video whose catalog lyrics
/// have no timing: times the song's YouTube video, or a new one when it has
/// none. Null when there is nothing to time from here. Call from build.
VoidCallback? detectedSyncAction(
  BuildContext context,
  WidgetRef ref,
  DetectedMatch match,
) {
  if (match.playback.source != youtubePackage ||
      !ref.watch(accountsAvailableProvider) ||
      ref.watch(catalogEntryProvider(match.song.id)) == null) {
    return null;
  }
  final lyrics = ref.watch(detectedLyricsProvider(match.song.id)).value;
  if (lyrics == null ||
      lyrics.lines.isEmpty ||
      lyrics.lines.any((line) => line.at != null)) {
    return null;
  }
  final recordings = ref.watch(songRecordingsInfoProvider(match.song.id));
  if (!recordings.hasValue) return null;
  final known = youtubeToSync(recordings.requireValue);
  return () => unawaited(
    startContribution(
      context,
      ref,
      draft: youtubeSyncDraft(
        lyrics.song,
        known: known,
        videoTitle: match.playback.title,
      ),
    ),
  );
}
