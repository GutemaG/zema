import '../contribute/trust.dart';
import '../failures.dart';
import '../lyrics/lyrics_models.dart';
import '../lyrics/translation.dart';

/// One approved song in the catalog's index: enough to link tracks and find
/// songs by title, without the lyrics.
class CatalogEntry implements SongIdentity {
  const CatalogEntry({
    required this.id,
    required this.title,
    required this.synced,
    required this.version,
    required this.approvedAt,
    this.transliteration,
    this.artist,
    this.album,
  });

  @override
  final String id;
  @override
  final String title;
  @override
  final String? transliteration;
  @override
  final String? artist;
  final String? album;

  /// Whether a recording of the song has a timing.
  final bool synced;

  /// Grows whenever the song's lyrics, recordings or timings change.
  final int version;
  final DateTime approvedAt;

  @override
  bool operator ==(Object other) =>
      other is CatalogEntry &&
      other.id == id &&
      other.title == title &&
      other.transliteration == transliteration &&
      other.artist == artist &&
      other.album == album &&
      other.synced == synced &&
      other.version == version &&
      other.approvedAt == approvedAt;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    transliteration,
    artist,
    album,
    synced,
    version,
    approvedAt,
  );

  @override
  String toString() => 'CatalogEntry($id v$version)';
}

/// A song with its recordings and their timings, as the catalog serves it.
class SongDocument {
  const SongDocument({
    required this.song,
    this.recordings = const [],
    this.timings = const [],
    this.translations = const [],
  });

  /// Parses `{"song", "recordings"?, "timings"?, "translations"?}` (see `CatalogSong.toDocument`).
  ///
  /// Throws [LyricsFormatFailure] when it is malformed.
  factory SongDocument.fromJson(Object? json) {
    if (json is! Map) {
      throw const LyricsFormatFailure('A song document must be a JSON object');
    }
    List<Object?> list(String key) => switch (json[key]) {
      null => const [],
      final List<Object?> value => value,
      _ => throw LyricsFormatFailure('"$key" must be a list'),
    };
    return SongDocument(
      song: Song.fromJson(json['song']),
      recordings: [for (final r in list('recordings')) Recording.fromJson(r)],
      timings: [for (final t in list('timings')) SyncTiming.fromJson(t)],
      translations: [
        for (final t in list('translations')) SongTranslation.fromJson(t),
      ],
    );
  }

  final Song song;
  final List<Recording> recordings;
  final List<SyncTiming> timings;

  /// The song's approved translations, one per language.
  final List<SongTranslation> translations;

  /// The translation into [language], or null.
  SongTranslation? translation(String language) =>
      translations.where((t) => t.language == language).firstOrNull;

  Map<String, Object?> toJson() => {
    'song': song.toJson(),
    'recordings': [for (final r in recordings) r.toJson()],
    'timings': [for (final t in timings) t.toJson()],
    if (translations.isNotEmpty)
      'translations': [for (final t in translations) t.toJson()],
  };

  @override
  String toString() => 'SongDocument(${song.id})';
}

/// A song the catalog found for a search, by its title or one of its lines.
class CatalogSearchHit {
  const CatalogSearchHit({
    required this.songId,
    required this.title,
    required this.score,
    this.transliteration,
    this.artist,
    this.line,
    this.lineTransliteration,
  });

  final String songId;
  final String title;
  final String? transliteration;
  final String? artist;
  final double score;

  /// The best-matching line, or null when the title matched.
  final String? line;
  final String? lineTransliteration;

  @override
  String toString() =>
      'CatalogSearchHit($songId${line == null ? '' : ': $line'})';
}

/// Why a listener reports a song's lyrics.
enum ReportReason {
  wrongWords,
  wrongTiming,
  wrongSong,
  wrongTranslation,
  other,
}

/// What a listener's feedback about the app is about. [wire] is the
/// backend's name.
enum FeedbackKind {
  problem('problem'),
  idea('idea'),
  other('other');

  const FeedbackKind(this.wire);

  final String wire;

  static FeedbackKind? fromWire(String? wire) =>
      values.where((k) => k.wire == wire).firstOrNull;
}

/// The shared lyrics catalog. Implementations throw [ZemaFailure]s only.
abstract interface class CatalogRepository {
  /// Every approved song.
  Future<List<CatalogEntry>> index();

  /// A stamp that changes whenever [index] would answer something else, or
  /// null when the backend can't tell.
  Future<String?> indexStamp();

  /// The approved song [id] with its recordings and timings, or null.
  Future<SongDocument?> song(String id);

  /// Approved songs matching [query] by title or a lyric line, best first.
  Future<List<CatalogSearchHit>> search(String query);

  /// The languages songs can be translated into, in the picker's order.
  Future<List<TranslationLanguage>> languages();

  /// Reports a problem with song [songId]: its words, the timing of
  /// [recordingId], the translation into [language], or the wrong song.
  /// [installId] identifies
  /// this install for the daily limit ([RateLimitFailure] past it).
  /// [reportId], a UUID made once per report, makes sending it again safe:
  /// a copy this install already sent is accepted and not stored twice.
  Future<void> report({
    required String songId,
    required ReportReason reason,
    required String installId,
    String? recordingId,
    String? note,
    String? reportId,
    String? language,
  });

  /// Sends feedback about the app: [message], with an optional [contact]
  /// (email or phone) for a reply and [appInfo] (version, phone system,
  /// language). [installId] and [feedbackId] work as for [report]: at most
  /// 5 a day ([RateLimitFailure] past it), and a copy sent again is stored
  /// once.
  Future<void> sendFeedback({
    required FeedbackKind kind,
    required String message,
    required String installId,
    String? contact,
    String? appInfo,
    String? feedbackId,
  });

  /// The contribution thresholds the backend uses.
  Future<ContributionSettings> contributionSettings();

  /// Songs someone should work on, most fetched first; with [language],
  /// also songs without a translation into it.
  Future<List<WantedSong>> wanted({String? language});

  /// The state of each part of approved song [songId], by part key (see
  /// [PartKey]); parts not listed are open.
  Future<Map<String, PartState>> partStates(String songId);

  /// Who made each part of approved song [songId]; empty for an unknown
  /// song or one nobody is credited for.
  Future<SongCredits> credits(String songId);
}
