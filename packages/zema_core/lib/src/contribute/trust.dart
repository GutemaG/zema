import '../failures.dart';

/// How far the backend trusts a contributor. The backend works it out
/// (`standing`); [levelFor] gives the same answer.
enum ContributorLevel {
  /// Everyone at sign-up: edits wait before they go live.
  newcomer('new'),

  /// Earned from points and accepted edits: edits to open parts go live at
  /// once.
  trusted('trusted'),

  /// A moderator: decides what the rules can't.
  reviewer('reviewer'),
  admin('admin');

  const ContributorLevel(this.wire);

  final String wire;

  /// Whether edits to open parts go live at once.
  bool get publishesAtOnce => this != newcomer;

  /// Throws [LyricsFormatFailure] for a name this app doesn't know.
  static ContributorLevel fromWire(String wire) => values.firstWhere(
    (l) => l.wire == wire,
    orElse: () => throw LyricsFormatFailure('Unknown level "$wire"'),
  );
}

/// A part of a catalog song: its lyrics, one recording's sync, or one
/// language's translation.
enum PartState {
  open('open'),

  /// Complete and stable: edits are change requests for a Reviewer.
  locked('locked'),

  /// A sync whose lyrics changed their sung lines: out of the catalog until
  /// someone syncs it again.
  needsResync('needs_resync');

  const PartState(this.wire);

  final String wire;

  /// Unknown names read as [open].
  static PartState fromWire(String? wire) =>
      values.firstWhere((s) => s.wire == wire, orElse: () => open);
}

/// The backend's key for song parts.
abstract final class PartKey {
  static const lyrics = 'lyrics';
  static String sync(String recordingId) => 'sync:$recordingId';
  static String translation(String language) => 'translation:$language';

  /// The recording a sync key is for, or null.
  static String? recordingOf(String key) =>
      key.startsWith('sync:') ? key.substring(5) : null;

  /// The language a translation key is for, or null.
  static String? languageOf(String key) =>
      key.startsWith('translation:') ? key.substring(12) : null;
}

/// Why a pending contribution waits for a Reviewer.
enum ReviewReason {
  /// It changes a locked part: a change request.
  locked('locked'),

  /// The part changed since it was based on it.
  stale('stale'),

  /// A new song with the title and artist of one in the catalog.
  duplicate('duplicate'),

  /// Someone objected while it waited.
  objection('objection');

  const ReviewReason(this.wire);

  final String wire;

  /// Null for a name this app doesn't know.
  static ReviewReason? fromWire(String? wire) =>
      values.where((r) => r.wire == wire).firstOrNull;
}

/// The thresholds and points the backend uses (`contribution_settings`);
/// [ContributionSettings.defaults] until they are fetched.
class ContributionSettings {
  const ContributionSettings({
    this.waitDays = 3,
    this.lockDays = 14,
    this.unlockReports = 3,
    this.reportFixDays = 7,
    this.trustedPoints = 50,
    this.trustedAccepted = 5,
    this.trustedMaxBadShare = 0.2,
    this.trustedWindow = 20,
    this.selfUndoHours = 24,
  });

  /// Reads `contribution_rules()`; missing or unreadable values keep their
  /// defaults.
  factory ContributionSettings.fromJson(Object? json) {
    final map = json is Map ? json : const <String, Object?>{};
    int whole(String key, int fallback) => switch (map[key]) {
      final num n => n.round(),
      _ => fallback,
    };
    return ContributionSettings(
      waitDays: whole('wait_days', 3),
      lockDays: whole('lock_days', 14),
      unlockReports: whole('unlock_reports', 3),
      reportFixDays: whole('report_fix_days', 7),
      trustedPoints: whole('trusted_points', 50),
      trustedAccepted: whole('trusted_accepted', 5),
      trustedMaxBadShare: switch (map['trusted_max_bad_share']) {
        final num n => n.toDouble(),
        _ => 0.2,
      },
      trustedWindow: whole('trusted_window', 20),
      selfUndoHours: whole('self_undo_hours', 24),
    );
  }

  static const defaults = ContributionSettings();

  /// How long a New user's edit waits.
  final int waitDays;
  final int lockDays;
  final int unlockReports;
  final int reportFixDays;
  final int trustedPoints;
  final int trustedAccepted;

  /// Of the last [trustedWindow] decided edits, the share that may be
  /// rejected or undone by someone else.
  final double trustedMaxBadShare;
  final int trustedWindow;
  final int selfUndoHours;
}

/// [points], [accepted] and of the last decided edits ([decided]) the
/// rejected or undone-by-others ones ([bad]) as a level; [role] (reviewer or
/// admin) comes first. The backend's `standing` does the same.
ContributorLevel levelFor({
  required int points,
  required int accepted,
  required int decided,
  required int bad,
  ContributorLevel? role,
  ContributionSettings settings = ContributionSettings.defaults,
}) {
  if (role == ContributorLevel.admin || role == ContributorLevel.reviewer) {
    return role!;
  }
  final trusted =
      points >= settings.trustedPoints &&
      accepted >= settings.trustedAccepted &&
      bad <= decided * settings.trustedMaxBadShare;
  return trusted ? ContributorLevel.trusted : ContributorLevel.newcomer;
}

/// A contributor's standing, as `my_standing()` gives it.
class Standing {
  const Standing({
    required this.level,
    this.points = 0,
    this.accepted = 0,
    this.decided = 0,
    this.undoneOrRejected = 0,
  });

  /// Throws [LyricsFormatFailure] when [json] isn't a standing.
  factory Standing.fromJson(Object? json) {
    if (json is! Map || json['level'] is! String) {
      throw const LyricsFormatFailure('A standing needs a level');
    }
    int whole(String key) => (json[key] as num?)?.round() ?? 0;
    return Standing(
      level: ContributorLevel.fromWire(json['level'] as String),
      points: whole('points'),
      accepted: whole('accepted'),
      decided: whole('decided'),
      undoneOrRejected: whole('undoneOrRejected'),
    );
  }

  final ContributorLevel level;
  final int points;

  /// Live contributions.
  final int accepted;

  /// Of the last decided contributions: how many, and how many were rejected
  /// or undone by someone else.
  final int decided;
  final int undoneOrRejected;

  /// Points still needed for Trusted; 0 when there are enough.
  int pointsToTrusted(ContributionSettings settings) =>
      (settings.trustedPoints - points).clamp(0, settings.trustedPoints);

  /// Accepted contributions still needed for Trusted; 0 when there are
  /// enough.
  int acceptedToTrusted(ContributionSettings settings) =>
      (settings.trustedAccepted - accepted).clamp(0, settings.trustedAccepted);

  /// Whether too many recent contributions were rejected or undone for
  /// Trusted.
  bool tooManyUndone(ContributionSettings settings) =>
      undoneOrRejected > decided * settings.trustedMaxBadShare;

  @override
  bool operator ==(Object other) =>
      other is Standing &&
      other.level == level &&
      other.points == points &&
      other.accepted == accepted &&
      other.decided == decided &&
      other.undoneOrRejected == undoneOrRejected;

  @override
  int get hashCode =>
      Object.hash(level, points, accepted, decided, undoneOrRejected);
}

/// What sending does.
enum SendOutcome {
  /// Live in the catalog at once.
  live,

  /// Live after [ContributionSettings.waitDays], unless someone objects.
  waiting,

  /// A Reviewer decides.
  reviewer,
}

/// What sending an edit does for a [level] contributor, to a part in
/// [part] (null: a new part), when it is [duplicate] (a new song like one
/// in the catalog). The backend decides; this predicts it (an edit based on
/// an old revision goes to a Reviewer too).
SendOutcome sendOutcome({
  required ContributorLevel level,
  PartState? part,
  bool duplicate = false,
}) {
  if (duplicate || part == PartState.locked) return SendOutcome.reviewer;
  return level.publishesAtOnce ? SendOutcome.live : SendOutcome.waiting;
}

/// Why points changed.
enum PointsReason {
  newLyrics('new_lyrics'),
  sync('sync'),
  translation('translation'),
  correction('correction'),
  recording('recording'),
  undone('undone'),
  rejected('rejected'),
  report('report');

  const PointsReason(this.wire);

  final String wire;

  /// Null for a name this app doesn't know.
  static PointsReason? fromWire(String? wire) =>
      values.where((r) => r.wire == wire).firstOrNull;
}

/// One entry of the user's points.
class PointsEntry {
  const PointsEntry({
    required this.points,
    required this.reason,
    required this.createdAt,
    this.songId,
  });

  final int points;
  final PointsReason reason;
  final DateTime createdAt;
  final String? songId;
}

/// What a wanted song needs.
enum WantedNeed {
  /// Listeners reported a part; it is open to fix.
  reported('reported'),

  /// A sync to redo after its lyrics changed.
  resync('resync'),

  /// No recording of it is synced.
  sync('sync'),

  /// No translation into the asked language.
  translation('translation');

  const WantedNeed(this.wire);

  final String wire;

  /// Null for a name this app doesn't know.
  static WantedNeed? fromWire(String? wire) =>
      values.where((n) => n.wire == wire).firstOrNull;
}

/// A catalog song someone should work on, as `wanted_songs()` lists it.
class WantedSong {
  const WantedSong({
    required this.songId,
    required this.title,
    required this.need,
    this.artist,
    this.partKey,
    this.fetches = 0,
  });

  final String songId;
  final String title;
  final String? artist;
  final WantedNeed need;

  /// The part to open: a sync, a translation or the lyrics; null for a new
  /// sync.
  final String? partKey;

  /// How often the song was fetched in the last 30 days.
  final int fetches;

  /// The recording a re-sync or reported sync is for.
  String? get recordingId =>
      partKey == null ? null : PartKey.recordingOf(partKey!);

  /// The language a translation need or reported translation is for.
  String? get language => partKey == null ? null : PartKey.languageOf(partKey!);
}

/// Someone who worked on a song, as the credits show them.
class Contributor {
  const Contributor({required this.id, required this.name, this.avatarUrl});

  factory Contributor.fromJson(Map<String, Object?> json) => Contributor(
    id: json['id']! as String,
    name: json['name']! as String,
    avatarUrl: json['avatarUrl'] as String?,
  );

  /// Stable for the same person, but not their user id.
  final String id;
  final String name;
  final String? avatarUrl;
}

/// One part of a song and who made it, first contributor first.
class PartCredit {
  const PartCredit({
    required this.key,
    required this.contributors,
    this.state = PartState.open,
  });

  factory PartCredit.fromJson(Map<String, Object?> json) => PartCredit(
    key: json['key']! as String,
    state: PartState.fromWire(json['state'] as String?),
    contributors: [
      for (final c in json['contributors']! as List<Object?>)
        Contributor.fromJson(c! as Map<String, Object?>),
    ],
  );

  final String key;
  final PartState state;
  final List<Contributor> contributors;
}

/// The credits of a catalog song: who made its lyrics, syncs and
/// translations.
class SongCredits {
  const SongCredits(this.parts);

  static const empty = SongCredits([]);

  final List<PartCredit> parts;

  bool get isEmpty => parts.isEmpty;

  /// Whether the lyrics are locked: done and checked.
  bool get verified =>
      parts.any((p) => p.key == PartKey.lyrics && p.state == PartState.locked);

  /// Everyone, once each: lyrics first, then syncs, then translations.
  List<Contributor> get everyone {
    int rank(String key) => key == PartKey.lyrics
        ? 0
        : PartKey.recordingOf(key) != null
        ? 1
        : 2;
    final seen = <String>{};
    return [
      for (final part in [
        ...parts,
      ]..sort((a, b) => rank(a.key).compareTo(rank(b.key))))
        for (final c in part.contributors)
          if (seen.add(c.id)) c,
    ];
  }
}
