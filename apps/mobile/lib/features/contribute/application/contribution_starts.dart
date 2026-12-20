import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:zema_core/zema_core.dart';

import '../../catalog/application/catalog_index.dart';
import '../../lyrics/application/lyrics_links.dart';
import '../../lyrics/application/track_lyrics.dart';
import '../../player/application/player_providers.dart';

/// The catalog index's entry for song [songId] (with the version a
/// correction is based on), or null when the index doesn't list it.
final catalogEntryProvider = Provider.family<CatalogEntry?, String>(
  (ref, songId) => ref.watch(
    catalogEntriesProvider.select(
      (index) => index.value?.where((e) => e.id == songId).firstOrNull,
    ),
  ),
);

/// A new-song draft for library [track], which has no lyrics: its title
/// and artist filled in, and the track already chosen as the recording.
ContributionDraft newSongDraftFor(Track track) => ContributionDraft(
  song: Song(
    id: '',
    title: track.title,
    artist: track.artist,
    sections: const [],
  ),
  recording: localRecordingOf(track),
  trackId: track.id,
);

/// A new-song draft for a YouTube video; its link is asked for at the
/// recording step. [title] is the song's title so far.
ContributionDraft youtubeDraftFor([String title = '']) => ContributionDraft(
  song: Song(id: '', title: title, sections: const []),
  recording: Recording(
    id: newRecordingId(),
    songId: '',
    source: RecordingSource.youtube,
  ),
);

/// A new recording of song [songId] (empty for a new song): library
/// [track], which the phone plays.
Recording localRecordingOf(Track track, {String songId = ''}) => Recording(
  id: newRecordingId(),
  songId: songId,
  source: RecordingSource.localFile,
  artist: track.artist,
  duration: track.duration,
  fileName: p.basename(track.path),
);

/// A catalog recording the phone can time, and the track that plays it.
typedef SyncableRecording = ({Recording recording, Track track});

/// The first of [recordings] without a timing that is a local file one of
/// [tracks] plays (same file name, as S20 saves it), trying the tracks in
/// order. Null when there is none: YouTube and Telegram recordings can't be
/// played from the phone's library.
SyncableRecording? recordingToSync(
  List<RecordingInfo> recordings,
  List<Track> tracks,
) {
  for (final track in tracks) {
    final name = p.basename(track.path);
    for (final (:recording, :synced) in recordings) {
      if (!synced &&
          recording.source == RecordingSource.localFile &&
          recording.fileName == name) {
        return (recording: recording, track: track);
      }
    }
  }
  return null;
}

/// What Song detail's Sync this recording times for song [songId]: its
/// recording without a timing that the playing track, or another track
/// linked to the song, plays. Null while loading or when there is none.
final syncableRecordingProvider = Provider.family<SyncableRecording?, String>((
  ref,
  songId,
) {
  final recordings = ref.watch(songRecordingsInfoProvider(songId)).value;
  if (recordings == null) return null;
  final linked = ref.watch(songTracksProvider(songId));
  final playing = ref.watch(currentTrackProvider);
  return recordingToSync(recordings, [
    if (playing != null && linked.any((t) => t.id == playing.id)) playing,
    for (final track in linked)
      if (track.id != playing?.id) track,
  ]);
});

/// The first of [recordings] without a timing that is a YouTube video the
/// sync step can play: its link is known, so none is asked for.
Recording? youtubeToSync(List<RecordingInfo> recordings) {
  for (final (:recording, :synced) in recordings) {
    if (!synced &&
        recording.source == RecordingSource.youtube &&
        recording.youtubeId != null) {
      return recording;
    }
  }
  return null;
}

/// [youtubeToSync] for song [songId]. Null while loading or when none.
final youtubeToSyncProvider = Provider.family<Recording?, String>((
  ref,
  songId,
) {
  final recordings = ref.watch(songRecordingsInfoProvider(songId)).value;
  return recordings == null ? null : youtubeToSync(recordings);
});

/// What timing catalog [song] from YouTube starts: its YouTube recording
/// [known] straight at the Sync step, or else a new YouTube recording,
/// whose link is asked for once. [videoTitle] is the video's title, when
/// it is known, so timing along with the YouTube app finds the video.
ContributionDraft youtubeSyncDraft(
  Song song, {
  Recording? known,
  String? videoTitle,
}) => known != null
    ? syncDraft(song, known).copyWith(videoTitle: () => videoTitle)
    : recordingDraft(
        song,
        recording: Recording(
          id: newRecordingId(),
          songId: song.id,
          source: RecordingSource.youtube,
        ),
        videoTitle: videoTitle,
      );
