import 'package:zema_core/zema_core.dart';

import 'track_lyrics.dart';

/// Whether [recording] is a YouTube video Zema can show.
bool isWatchable(Recording recording) =>
    recording.source == RecordingSource.youtube &&
    isValidVideoId(recording.youtubeId ?? '');

/// The one of [recordings] Play video shows: the first YouTube video with
/// a timing, so the lyrics follow it, or else the first. Null without one.
Recording? videoToWatch(List<RecordingInfo> recordings) {
  final videos = recordings.where((r) => isWatchable(r.recording));
  return (videos.where((r) => r.synced).firstOrNull ?? videos.firstOrNull)
      ?.recording;
}
