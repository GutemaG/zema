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

/// Words that music sites and uploaders add around a title, and titles
/// given to singers. Any word with a digit counts too.
const _noiseWords = {
  'official',
  'video',
  'audio',
  'lyrics',
  'lyric',
  'music',
  'new',
  'old',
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
  'with',
  'and',
  'the',
  'of',
  'mp3',
  'clip',
  'song',
  'songs',
  'track',
  'volume',
  'vol',
  'concert',
  'topic',
  'channel',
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
  'mezemur',
  'protestantmezmur',
  'zemari',
  'zemarit',
  'zemaria',
  'singer',
  'pastor',
  'pr',
  'dr',
  'apostle',
  'prophet',
  'evangelist',
  'choir',
  'karaoke',
  'instrumental',
  'production',
  'መዝሙር',
  'ዝማሬ',
  'ዘማሪ',
  'ዘማሪት',
  'አዲስ',
  'ዝማሬዎች',
  'መዝሙሮች',
  'ፓስተር',
  'ሐዋርያ',
  'ነብይ',
  'መዘምራን',
  'አልበም',
  'ቁጥር',
};

/// Titles before a singer's name, left out when comparing artists.
const _honorifics = {
  'pastor',
  'pr',
  'dr',
  'apostle',
  'prophet',
  'evangelist',
  'singer',
  'zemari',
  'zemarit',
  'ዘማሪ',
  'ዘማሪት',
  'ፓስተር',
  'ሐዋርያ',
  'ነብይ',
  'official',
  'topic',
  'channel',
};

final _digit = RegExp(r'\d');

/// Index keys for how a word starts: its first letter or two, and its
/// first consonant or two. A [song] word keys by exactly its own start; a
/// title word by every start a song word it begins with could have.
List<String> _wordStarts(String word, String skeleton, {bool song = false}) {
  List<String> starts(String kind, String s) => [
    if (s.isNotEmpty)
      if (song)
        '$kind${s.length >= 2 ? s.substring(0, 2) : s}'
      else ...[
        '$kind${s[0]}',
        if (s.length >= 2) '$kind${s.substring(0, 2)}',
      ],
  ];
  return [...starts('w', word), ...starts('s', skeleton)];
}

/// Whether two words are the same word: equal, or the same consonants when
/// there are at least three of them ("kidist" and "ቅድስት"), or one
/// consonant apart when both have five or more ("keboghal" and "kebognal").
/// Shorter skeletons say too little: "like" and "ኣሎካ" are both "lk".
bool _sameWord(String a, String as, String b, String bs) {
  if (a == b) return true;
  if (as.length < 3 || bs.length < 3) return false;
  if (as == bs) return true;
  return as.length >= 5 &&
      bs.length >= 5 &&
      (as.length - bs.length).abs() <= 1 &&
      _oneEditApart(as, bs);
}

/// Whether [a] and [b] differ by at most one inserted, removed or changed
/// letter.
bool _oneEditApart(String a, String b) {
  var i = 0, j = 0, edits = 0;
  while (i < a.length && j < b.length) {
    if (a[i] == b[j]) {
      i++;
      j++;
      continue;
    }
    if (++edits > 1) return false;
    if (a.length > b.length) {
      i++;
    } else if (b.length > a.length) {
      j++;
    } else {
      i++;
      j++;
    }
  }
  return edits + (a.length - i) + (b.length - j) <= 1;
}

bool _inKey(String w, String s, SearchKey key) {
  for (var j = 0; j < key.words.length; j++) {
    if (_sameWord(w, s, key.words[j], key.skeletons[j])) return true;
  }
  return false;
}

/// How much of [text]'s words, other than noise and [artists]' words, the
/// song's [keys] (its title and transliteration together) account for: 1
/// when nothing else is left.
double _coverage(
  List<SearchKey> keys,
  SearchKey text,
  List<SearchKey> artists,
) {
  var left = 0, covered = 0;
  for (var i = 0; i < text.words.length; i++) {
    final (w, s) = (text.words[i], text.skeletons[i]);
    if (_noiseWords.contains(w) || _digit.hasMatch(w)) continue;
    if (artists.any((a) => _inKey(w, s, a))) continue;
    left++;
    if (keys.any((k) => _inKey(w, s, k))) covered++;
  }
  return left == 0 ? 1 : covered / left;
}

/// Whether [artist]'s name (without titles such as "Pastor") is in one of
/// [places]: 1 for the whole name, a quarter of the share found for part
/// of it (a shared surname says little), else 0. Names compare a little
/// more loosely than titles: "Hana" and "Hanna" are the same name.
double _artistFound(SearchKey artist, List<SearchKey> places) {
  bool same(int i, SearchKey place) {
    final (w, s) = (artist.words[i], artist.skeletons[i]);
    for (var j = 0; j < place.words.length; j++) {
      final (pw, ps) = (place.words[j], place.skeletons[j]);
      if (_sameWord(w, s, pw, ps) || (s.length == 2 && s == ps)) return true;
    }
    return false;
  }

  var best = 0.0;
  for (final place in places) {
    var words = 0, found = 0;
    for (var i = 0; i < artist.words.length; i++) {
      if (_honorifics.contains(artist.words[i])) continue;
      words++;
      if (same(i, place)) found++;
    }
    if (words == 0) continue;
    best = max(best, found == words ? 1.0 : 0.25 * found / words);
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

  /// Which songs (by index) a track word may let link, by how the word
  /// starts; built on first use. See [_linkable].
  late final _byStart = () {
    final index = <String, List<int>>{};
    for (var i = 0; i < _songs.length; i++) {
      final keys = {
        for (final key in _songs[i].$2)
          for (var w = 0; w < key.words.length; w++)
            ..._wordStarts(key.words[w], key.skeletons[w], song: true),
      };
      for (final k in keys) {
        (index[k] ??= []).add(i);
      }
    }
    return index;
  }();

  /// Songs with a word long enough to link by a near spelling alone.
  late final _longWords = [
    for (var i = 0; i < _songs.length; i++)
      if (_songs[i].$2.any((k) => k.skeletons.any((s) => s.length >= 9))) i,
  ];

  /// The songs that may reach [autoLinkThreshold] against [title], in
  /// catalog order. Reaching it needs a song word scoring at least 0.9
  /// ([matchScore]): equal to a title word or the start of one, by letters
  /// or by consonants, or a near spelling of ten consonants or more. So a
  /// song shares a word start with [title] or has such a long word.
  Iterable<int> _linkable(SearchKey title) {
    final found = <int>{..._longWords};
    for (var w = 0; w < title.words.length; w++) {
      for (final k in _wordStarts(title.words[w], title.skeletons[w])) {
        found.addAll(_byStart[k] ?? const []);
      }
    }
    return found.toList()..sort();
  }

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
    for (final i in _linkable(title)) {
      final (song, keys, songArtist) = _songs[i];
      final titleScore = keys.map((k) => matchScore(k, title)).reduce(max);
      if (titleScore < autoLinkThreshold) continue;
      final artists = [?songArtist, ?artist];
      if (_coverage(keys, title, artists) < coverageThreshold) continue;
      final artistMatch = songArtist == null
          ? 0.0
          : _artistFound(songArtist, [?artist, hints]);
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

  /// The songs [title] (with [artist], such as a YouTube channel) may be,
  /// best first: at least [minimum] of a song's title must be in [title].
  ///
  /// They are ordered by [SongCandidate.score]: how much of the song's title
  /// is in [title], how much of [title] the song's title explains, and
  /// whether the song's artist is named in [title] or [artist].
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
      final artistScore = songArtist == null
          ? 0.0
          : _artistFound(songArtist, [?by, target]);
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
    found.sort(
      (a, b) => switch (b.score.compareTo(a.score)) {
        0 => b.titleWords.compareTo(a.titleWords),
        final c => c,
      },
    );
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

  /// The most words in the song's title or transliteration.
  final int titleWords;

  /// How much of the detected title the song's title accounts for, without
  /// noise and artist names.
  final double coverage;

  /// How the candidate ranks: its title found in the detected one counts
  /// most, then how much of the detected title it explains (so "ኢየሱስ ሰላሜ
  /// ነው" beats "ሰላም ነው" for a video of the first), then its artist named.
  double get score => 0.6 * titleScore + 0.4 * coverage + 0.3 * artistScore;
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
  // Ahead by a word of a title or by its artist, not by a hair.
  final clear = second == null || top.score - second.score >= 0.1;
  final strong =
      top.titleScore >= autoLinkThreshold &&
      // Most of the title explained, or half of it by the song's own
      // artist (the rest is often the title again in other letters).
      (top.coverage >= coverageThreshold ||
          (top.coverage >= 0.5 && top.artistScore >= autoLinkThreshold)) &&
      (top.titleWords >= 2 || top.artistScore >= autoLinkThreshold);
  return DetectedSongChoice(
    sure: clear && strong ? top.song : null,
    candidates: [for (final c in ranked) c.song],
  );
}
