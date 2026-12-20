import 'dart:math';

import '../library/track.dart';
import '../search/transliteration.dart';
import 'lyrics_models.dart';
import 'track_tags.dart';

/// The score a track's title must reach to link to a song automatically.
const double autoLinkThreshold = 0.9;

/// How much of a track's own title (without its artist and words such as
/// "Official Video") the song's title must account for to link. Without it a
/// one-word title such as "ኢየሱስ" would link every track that mentions it.
const double coverageThreshold = 0.75;

/// Words that music sites and uploaders add around a title. Any word with a
/// digit counts too.
const _noiseWords = {
  'official',
  'video',
  'audio',
  'lyrics',
  'lyric',
  'music',
  'new',
  'live',
  'hd',
  'hq',
  'full',
  'album',
  'version',
  'cover',
  'remix',
  'ft',
  'feat',
  'featuring',
  'by',
  'and',
  'the',
  'of',
  'mp3',
  'clip',
  'song',
  'songs',
  'ethiopian',
  'eritrean',
  'gospel',
  'protestant',
  'orthodox',
  'amharic',
  'oromo',
  'afaan',
  'tigrigna',
  'worship',
  'nonstop',
  'best',
  'collection',
  'mezmur',
  'mezmure',
  'mezmurs',
  'zemari',
  'zemarit',
  'zemaria',
  'singer',
  'pastor',
  'pr',
  'dr',
  'choir',
  'karaoke',
  'instrumental',
  'መዝሙር',
  'ዝማሬ',
  'ዘማሪ',
  'ዘማሪት',
  'አዲስ',
  'ዝማሬዎች',
  'መዝሙሮች',
};

final _digit = RegExp(r'\d');

/// Whether two words are the same word: equal, or the same consonants when
/// there are at least three of them ("kidist" and "ቅድስት"). Shorter
/// skeletons say too little: "like" and "ኣሎካ" are both "lk".
bool _sameWord(String a, String as, String b, String bs) =>
    a == b || (as.length >= 3 && as == bs);

/// How much of [track]'s words, other than noise and [artists]' words, one
/// of the song's [keys] accounts for: 1 when nothing else is left.
double _coverage(
  List<SearchKey> keys,
  SearchKey track,
  List<SearchKey> artists,
) {
  bool isArtist(String w, String s) => artists.any(
    (a) => [
      for (var i = 0; i < a.words.length; i++)
        if (_sameWord(w, s, a.words[i], a.skeletons[i])) i,
    ].isNotEmpty,
  );
  final left = [
    for (var i = 0; i < track.words.length; i++)
      if (!_noiseWords.contains(track.words[i]) &&
          !_digit.hasMatch(track.words[i]) &&
          !isArtist(track.words[i], track.skeletons[i]))
        i,
  ];
  if (left.isEmpty) return 1;
  var best = 0.0;
  for (final key in keys) {
    var covered = 0;
    for (final i in left) {
      for (var j = 0; j < key.words.length; j++) {
        if (_sameWord(
          track.words[i],
          track.skeletons[i],
          key.words[j],
          key.skeletons[j],
        )) {
          covered++;
          break;
        }
      }
    }
    best = max(best, covered / left.length);
  }
  return best;
}

/// Songs prepared for matching against many tracks; build once per lyrics
/// change. Works on full songs or catalog index entries.
class SongMatcher<S extends SongIdentity> {
  SongMatcher(List<S> songs)
    : _songs = [
        for (final song in songs)
          (
            song,
            [
              SearchKey(song.title),
              if (song.transliteration case final t?) SearchKey(t),
            ],
            song.artist == null ? null : SearchKey(song.artist!),
          ),
      ];

  final List<(S, List<SearchKey>, SearchKey?)> _songs;

  /// The song [track] is, or null when none matches well enough or two
  /// match equally well.
  ///
  /// The song's title (or transliteration) must be found in the track's
  /// [matchTitle], so noise around it ("… - Official Video") doesn't matter.
  /// The track's title must also be mostly the song's title once noise and
  /// artist names are left out ([coverageThreshold]), and a one-word title
  /// doesn't link to a track tagged with a clearly different artist.
  /// Otherwise the artist only breaks ties between equal titles: the track's
  /// [matchArtist], or the song's artist found in its [artistHints].
  S? match(Track track) {
    final title = SearchKey(matchTitle(track));
    if (title.isEmpty) return null;
    final artist = switch (matchArtist(track)) {
      final a? => SearchKey(a),
      null => null,
    };
    final hints = SearchKey(artistHints(track));
    S? best;
    var bestScore = 0.0;
    var tie = false;
    for (final (song, keys, songArtist) in _songs) {
      final titleScore = keys.map((k) => matchScore(k, title)).reduce(max);
      if (titleScore < autoLinkThreshold) continue;
      final artists = [?songArtist, ?artist];
      if (_coverage(keys, title, artists) < coverageThreshold) continue;
      final artistMatch = songArtist == null
          ? 0.0
          : max(
              artist == null ? 0.0 : matchScore(songArtist, artist),
              matchScore(songArtist, hints),
            );
      final oneWord = keys.every((k) => k.words.length == 1);
      if (oneWord &&
          songArtist != null &&
          artist != null &&
          artistMatch < 0.5) {
        continue;
      }
      final artistBonus = 0.01 * artistMatch;
      final score = titleScore + artistBonus;
      if (score > bestScore) {
        (best, bestScore, tie) = (song, score, false);
      } else if (score == bestScore) {
        tie = true;
      }
    }
    return tie ? null : best;
  }

  List<SongCandidate<S>> rank(
    String title, {
    String? artist,
    double minimum = 0.6,
    int limit = 5,
  }) {
    final target = SearchKey(title);
    if (target.isEmpty) return const [];
    final by = artist == null ? null : SearchKey(artist);
    final found = <SongCandidate<S>>[];
    for (final (song, keys, songArtist) in _songs) {
      final titleScore = keys.map((k) => matchScore(k, target)).reduce(max);
      if (titleScore < minimum) continue;
      final artistScore = by != null && songArtist != null
          ? max(matchScore(songArtist, by), matchScore(songArtist, target))
          : songArtist != null
          ? matchScore(songArtist, target)
          : 0.0;
      found.add(
        SongCandidate(
          song: song,
          titleScore: titleScore,
          artistScore: artistScore,
          titleWords: keys.map((k) => k.words.length).reduce(max),
          coverage: _coverage(keys, target, [?songArtist, ?by]),
        ),
      );
    }
    found.sort((a, b) => b.score.compareTo(a.score));
    return found.take(limit).toList();
  }
}

class SongCandidate<S> {
  const SongCandidate({
    required this.song,
    required this.titleScore,
    required this.artistScore,
    required this.titleWords,
    this.coverage = 1,
  });

  final S song;
  final double titleScore;
  final double artistScore;
  final int titleWords;

  /// How much of the detected title the song's title accounts for, without
  /// noise and artist names.
  final double coverage;

  double get score => titleScore + 0.01 * artistScore;
}

class DetectedSongChoice<S> {
  const DetectedSongChoice({this.sure, this.candidates = const []});

  final S? sure;
  final List<S> candidates;
}

DetectedSongChoice<S> chooseDetectedSong<S>(List<SongCandidate<S>> ranked) {
  if (ranked.isEmpty) return DetectedSongChoice<S>();
  final top = ranked.first;
  final second = ranked.length > 1 ? ranked[1] : null;
  final clear =
      second == null ||
      top.titleScore - second.titleScore >= 0.05 ||
      (top.artistScore >= autoLinkThreshold &&
          top.artistScore - second.artistScore >= 0.3);
  final strong =
      top.titleScore >= autoLinkThreshold &&
      top.coverage >= coverageThreshold &&
      (top.titleWords >= 2 || top.artistScore >= autoLinkThreshold);
  return DetectedSongChoice(
    sure: clear && strong ? top.song : null,
    candidates: [for (final c in ranked) c.song],
  );
}
