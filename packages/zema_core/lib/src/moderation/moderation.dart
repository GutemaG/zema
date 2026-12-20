import '../catalog/catalog.dart';
import '../catalog/song_import.dart';
import '../contribute/contribution.dart';
import '../contribute/trust.dart';

/// Where a listener's report is. [wire] is the backend's name.
enum ReportStatus {
  open('open'),
  resolved('resolved'),
  dismissed('dismissed');

  const ReportStatus(this.wire);

  final String wire;

  static ReportStatus? fromWire(String wire) =>
      values.where((s) => s.wire == wire).firstOrNull;
}

/// The backend's name of each [ReportReason].
const reportReasonWire = {
  ReportReason.wrongWords: 'wrong_words',
  ReportReason.wrongTiming: 'wrong_timing',
  ReportReason.wrongSong: 'wrong_song',
  ReportReason.wrongTranslation: 'wrong_translation',
  ReportReason.other: 'other',
};

/// A listener's report, as moderators see it (never who sent it).
class ModeratorReport {
  const ModeratorReport({
    required this.id,
    required this.reason,
    required this.status,
    required this.createdAt,
    this.songId,
    this.songTitle,
    this.recordingId,
    this.note,
  });

  final String id;

  /// Null when the song has been deleted since.
  final String? songId;
  final String? songTitle;
  final String? recordingId;
  final ReportReason reason;
  final String? note;
  final ReportStatus status;
  final DateTime createdAt;
}

/// A listener's feedback about the app, as moderators see it (never which
/// install sent it).
class ModeratorFeedback {
  const ModeratorFeedback({
    required this.id,
    required this.kind,
    required this.message,
    required this.status,
    required this.createdAt,
    this.contact,
    this.appInfo,
  });

  final String id;
  final FeedbackKind kind;
  final String message;

  /// An email or phone number for a reply, when the listener gave one.
  final String? contact;

  /// App version, phone system and app language.
  final String? appInfo;
  final ReportStatus status;
  final DateTime createdAt;
}

/// A catalog song as moderators list it: approved, or hidden from listeners.
class ModeratedSong {
  const ModeratedSong({
    required this.id,
    required this.title,
    required this.hidden,
    required this.version,
    required this.lineCount,
    required this.updatedAt,
    this.artist,
  });

  final String id;
  final String title;
  final String? artist;
  final bool hidden;
  final int version;
  final int lineCount;
  final DateTime updatedAt;
}

/// A live edit of one part of a song, as Recent changes lists it.
class RecentChange {
  const RecentChange({
    required this.songId,
    required this.songTitle,
    required this.partKey,
    required this.number,
    required this.createdAt,
    this.authorName,
    this.contributionId,
    this.contributionStatus,
    this.undoneAt,
    this.content,
    this.previous,
  });

  final String songId;
  final String songTitle;

  /// See [PartKey].
  final String partKey;

  /// The revision's number in its part.
  final int number;
  final DateTime createdAt;
  final String? authorName;

  /// The contribution that made it, to undo; null for one made before.
  final String? contributionId;
  final ContributionStatus? contributionStatus;
  final DateTime? undoneAt;

  /// The part after and before: a song's `song` JSON for lyrics,
  /// `{recordingId, startsMs}` for a sync, `{language, lines}` for a
  /// translation; null when there was none.
  final Object? content;
  final Object? previous;
}

/// One part of a song, as a moderator sees it.
class SongPart {
  const SongPart({
    required this.key,
    required this.state,
    required this.revision,
    required this.changedAt,
    this.lockedAt,
    this.openReports = 0,
  });

  /// See [PartKey].
  final String key;
  final PartState state;

  /// Its current revision's number.
  final int revision;
  final DateTime changedAt;
  final DateTime? lockedAt;
  final int openReports;
}

/// The moderator's work beyond contributions. Moderators only; the backend
/// refuses anyone else. Throws [ZemaFailure]s only.
abstract interface class ModerationRepository {
  /// Reports with [status] (every status when null), newest first.
  Future<List<ModeratorReport>> reports(
    ReportStatus? status, {
    int limit = 100,
    int offset = 0,
  });

  /// Marks report [id] resolved or dismissed.
  Future<void> resolveReport(String id, ReportStatus status);

  /// Feedback about the app with [status] (every status when null), newest
  /// first.
  Future<List<ModeratorFeedback>> feedback(
    ReportStatus? status, {
    int limit = 100,
    int offset = 0,
  });

  /// Marks feedback [id] resolved or dismissed.
  Future<void> resolveFeedback(String id, ReportStatus status);

  /// Approved and hidden songs whose title, artist or id contain [query],
  /// by title.
  Future<List<ModeratedSong>> songs({
    String query = '',
    int limit = 50,
    int offset = 0,
  });

  /// Approved or hidden song [id] with its recordings and timings, or null.
  Future<SongDocument?> song(String id);

  /// Hides song [id] from listeners, or shows it again.
  Future<void> setHidden(String id, {required bool hidden});

  /// The latest live edits across songs, newest first.
  Future<List<RecentChange>> recentChanges({int limit = 50, int offset = 0});

  /// Song [songId]'s parts: lyrics first, then syncs and translations.
  Future<List<SongPart>> songParts(String songId);

  /// Locks or unlocks song [songId]'s part [key].
  Future<void> setPartLocked(String songId, String key, {required bool locked});

  /// Adds [songs] (each [SongImportRow.ready]) to the catalog, approved;
  /// one result each, in order. A song already there is left as it is, or
  /// with [replace] gets the imported lyrics as a new revision (unless they
  /// are the same or locked).
  Future<List<SongImportResult>> importSongs(
    List<SongImportRow> songs, {
    bool replace = false,
  });
}
