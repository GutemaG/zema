import '../lyrics/lyrics_models.dart';
import '../lyrics/play_order.dart';

// Editing the starts of a song's sung lines, one per line occurrence; null
// for lines not tapped yet. Starts always rise from line to line.

/// The smallest gap kept between two lines' starts.
const minLineGap = Duration(milliseconds: 100);

/// How far before a line "Redo from here" starts playing.
const redoLeadIn = Duration(seconds: 3);

/// How long after a line starts people tap for it, on average; a tap is
/// timed this much earlier (see [tappedAt]).
const tapLead = Duration(milliseconds: 150);

/// When the line tapped at [position] started: [tapLead] before, not before
/// the song starts.
Duration tappedAt(Duration position) {
  final at = position - tapLead;
  return at < Duration.zero ? Duration.zero : at;
}

/// The line the next tap times: the first not timed yet; null when all are.
int? nextUntimed(List<Duration?> starts) {
  final i = starts.indexOf(null);
  return i < 0 ? null : i;
}

/// [starts] fitted to [count] lines: kept when the count is the same,
/// otherwise all untimed (the lyrics changed).
List<Duration?> startsFor(List<Duration?> starts, int count) =>
    starts.length == count ? starts : List<Duration?>.filled(count, null);

/// [starts] of [before]'s sung lines, for those of [after]: a line that
/// stays keeps its start, also when lines around it are added, removed or
/// reworded. A new line is untimed.
List<Duration?> carryStarts(Song before, List<Duration?> starts, Song after) {
  List<String> texts(Song song) => [
    for (final o in expandPlayOrder(song).occurrences) o.line.text,
  ];
  final from = texts(before);
  final to = texts(after);
  if (starts.isEmpty) return starts;
  if (starts.length != from.length) return startsFor(starts, to.length);
  // The same lines in another order: the times still rise line by line.
  if (from.length == to.length &&
      ([...from]..sort()).join('\n') == ([...to]..sort()).join('\n')) {
    return starts;
  }

  var head = 0;
  while (head < from.length && head < to.length && from[head] == to[head]) {
    head++;
  }
  var fromEnd = from.length;
  var toEnd = to.length;
  while (fromEnd > head && toEnd > head && from[fromEnd - 1] == to[toEnd - 1]) {
    fromEnd--;
    toEnd--;
  }

  final carried = List<Duration?>.filled(to.length, null);
  for (var i = 0; i < head; i++) {
    carried[i] = starts[i];
  }
  for (var i = toEnd; i < to.length; i++) {
    carried[i] = starts[fromEnd + i - toEnd];
  }

  // The longest run of unchanged lines in what is left between.
  final common = List.generate(
    fromEnd - head + 1,
    (_) => List.filled(toEnd - head + 1, 0),
  );
  for (var i = fromEnd - 1; i >= head; i--) {
    for (var j = toEnd - 1; j >= head; j--) {
      final below = common[i - head + 1][j - head];
      final right = common[i - head][j - head + 1];
      common[i - head][j - head] = from[i] == to[j]
          ? common[i - head + 1][j - head + 1] + 1
          : below > right
          ? below
          : right;
    }
  }

  // The changed lines between two unchanged ones: as many as before were
  // reworded; otherwise a line split or joined keeps the start of its
  // beginning.
  void changed(int i, int iEnd, int j, int jEnd) {
    final reworded = iEnd - i == jEnd - j;
    while (i < iEnd && j < jEnd) {
      if (reworded) {
        carried[j++] = starts[i++];
        continue;
      }
      final match = [
        for (var k = i; k < iEnd; k++)
          if (from[k].startsWith(to[j]) || to[j].startsWith(from[k])) k,
      ].firstOrNull;
      if (match != null) {
        carried[j] = starts[match];
        i = match + 1;
      }
      j++;
    }
  }

  var i = head;
  var j = head;
  var iChanged = i;
  var jChanged = j;
  while (i < fromEnd && j < toEnd) {
    if (from[i] == to[j]) {
      changed(iChanged, i, jChanged, j);
      carried[j++] = starts[i++];
      iChanged = i;
      jChanged = j;
    } else if (common[i - head + 1][j - head] >=
        common[i - head][j - head + 1]) {
      i++;
    } else {
      j++;
    }
  }
  changed(iChanged, fromEnd, jChanged, toEnd);
  return carried;
}

/// Whether [position] is too late for the next line to time: a line after
/// it is already timed (a line was added between timed ones) and starts
/// before then.
bool isPastNext(List<Duration?> starts, Duration position) {
  final i = nextUntimed(starts);
  final following = i == null ? null : _following(starts, i);
  return following != null && position > following - minLineGap;
}

/// Times the next line at [position]. Unchanged after the last line, when
/// [position] isn't [minLineGap] after the line before (the recording was
/// moved back), or when it [isPastNext].
List<Duration?> tapNext(List<Duration?> starts, Duration position) {
  final i = nextUntimed(starts);
  if (i == null) return starts;
  final previous = _previous(starts, i);
  if (previous != null && position < previous + minLineGap) return starts;
  if (isPastNext(starts, position)) return starts;
  return [...starts]..[i] = position;
}

/// The line whose time [undoLastTap] clears: the one before the next line to
/// time, or the last when all are timed; null when there is none.
int? lastTapped(List<Duration?> starts) {
  final i = (nextUntimed(starts) ?? starts.length) - 1;
  return i < 0 ? null : i;
}

/// Where Back plays from once [before]'s last timed line is taken back:
/// the start of the timed line above it, or zero when there is none; null
/// when there is no such line.
Duration? backPosition(List<Duration?> before) {
  final i = lastTapped(before);
  if (i == null) return null;
  return _previous(before, i) ?? Duration.zero;
}

/// Clears the last line timed (see [lastTapped]); unchanged when none is.
List<Duration?> undoLastTap(List<Duration?> starts) {
  final i = lastTapped(starts);
  if (i == null) return starts;
  return [...starts]..[i] = null;
}

/// Moves line [index]'s start by [by], keeping [minLineGap] from the timed
/// lines around it and not before zero.
List<Duration?> nudgeStart(List<Duration?> starts, int index, Duration by) {
  final start = starts[index];
  if (start == null) return starts;
  final previous = _previous(starts, index);
  final next = _following(starts, index);
  var moved = start + by;
  final low = previous == null ? Duration.zero : previous + minLineGap;
  if (moved < low) moved = low;
  if (next != null && moved > next - minLineGap) moved = next - minLineGap;
  if (moved < low) return starts;
  return [...starts]..[index] = moved;
}

/// Clears line [index] and every line after it.
List<Duration?> redoFrom(List<Duration?> starts, int index) => [
  for (var i = 0; i < starts.length; i++) i < index ? starts[i] : null,
];

/// Where playback restarts for "Redo from here" on line [index]:
/// [redoLeadIn] before its old start (or the start before it), not before
/// zero.
Duration redoPosition(List<Duration?> starts, int index) {
  final from = starts[index] ?? _previous(starts, index) ?? Duration.zero;
  final at = from - redoLeadIn;
  return at < Duration.zero ? Duration.zero : at;
}

Duration? _previous(List<Duration?> starts, int index) {
  for (var i = index - 1; i >= 0; i--) {
    if (starts[i] case final start?) return start;
  }
  return null;
}

Duration? _following(List<Duration?> starts, int index) {
  for (var i = index + 1; i < starts.length; i++) {
    if (starts[i] case final start?) return start;
  }
  return null;
}

/// The line sung at [position]: the last timed line starting at or before
/// it; null before the first.
int? lineAt(List<Duration?> starts, Duration position) {
  int? line;
  for (var i = 0; i < starts.length; i++) {
    final start = starts[i];
    if (start != null && start <= position) line = i;
  }
  return line;
}
