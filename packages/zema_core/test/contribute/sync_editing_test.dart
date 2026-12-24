import 'package:test/test.dart';
import 'package:zema_core/zema_core.dart';

Duration s(num seconds) => Duration(milliseconds: (seconds * 1000).round());

void main() {
  test('a tap is timed a moment before it, not before the song', () {
    expect(
      tappedAt(const Duration(seconds: 2)),
      const Duration(milliseconds: 1850),
    );
    expect(tappedAt(const Duration(milliseconds: 100)), Duration.zero);
  });

  test('taps time the lines in order; after the last one nothing changes', () {
    var starts = List<Duration?>.filled(3, null);
    expect(nextUntimed(starts), 0);
    starts = tapNext(starts, s(1));
    starts = tapNext(starts, s(2.5));
    expect(starts, [s(1), s(2.5), null]);
    expect(nextUntimed(starts), 2);
    starts = tapNext(starts, s(4));
    expect(nextUntimed(starts), isNull);
    expect(tapNext(starts, s(9)), same(starts));
  });

  test('a tap not after the line before is ignored', () {
    final starts = [s(5), null];
    expect(tapNext(starts, s(4)), same(starts));
    expect(tapNext(starts, s(5.05)), same(starts));
    expect(tapNext(starts, s(5.1)), [s(5), s(5.1)]);
  });

  test('undo clears the last line timed', () {
    expect(undoLastTap([s(1), s(2), null]), [s(1), null, null]);
    final none = <Duration?>[null, null];
    expect(undoLastTap(none), same(none));
  });

  group('changed lyrics', () {
    Song song(List<String> lines) => Song(
      id: '',
      title: 'T',
      sections: [
        LyricSection(
          id: 'v1',
          kind: SectionKind.verse,
          lines: [for (final l in lines) LyricLine(l)],
        ),
      ],
    );
    final before = song(['one', 'two', 'three', 'four']);
    final starts = [s(1), s(2), s(3), s(4)];
    List<Duration?> carry(List<String> after) =>
        carryStarts(before, starts, song(after));

    test('lines that stay keep their times', () {
      expect(carry(['one', 'three', 'four']), [s(1), s(3), s(4)]);
      expect(carry(['two', 'four']), [s(2), s(4)]);
      expect(carry(['one', 'two', 'new', 'three', 'four']), [
        s(1),
        s(2),
        null,
        s(3),
        s(4),
      ]);
      expect(carry(['new', 'one', 'three', 'four']), [null, s(1), s(3), s(4)]);
      expect(carry([]), isEmpty);
    });

    test('a reworded, split, joined or moved line keeps a time', () {
      expect(carry(['one', 'TWO', 'three', 'four']), starts);
      expect(carry(['one', 'tw', 'o', 'three', 'four']), [
        s(1),
        s(2),
        null,
        s(3),
        s(4),
      ]);
      expect(carry(['one', 'two three', 'four']), [s(1), s(2), s(4)]);
      expect(carry(['two', 'one', 'three', 'four']), starts);
    });

    test('untimed stays untimed', () {
      expect(carryStarts(before, const [], song(['one'])), isEmpty);
      expect(
        carryStarts(before, [s(1), s(2), null, null], song(['two', 'four'])),
        [s(2), null],
      );
    });
  });

  test('a line added between timed ones is timed between them', () {
    final starts = [s(1), null, s(5), s(8)];
    expect(tapNext(starts, s(3)), [s(1), s(3), s(5), s(8)]);
    expect(tapNext(starts, s(6)), same(starts));
    expect(isPastNext(starts, s(6)), isTrue);
    expect(isPastNext(starts, s(3)), isFalse);
    expect(isPastNext([s(1), null], s(60)), isFalse);
    expect(undoLastTap(starts), [null, null, s(5), s(8)]);
    final first = [null, s(5)];
    expect(undoLastTap(first), same(first));
    expect(backPosition(first), isNull);
  });

  test('nudging keeps a gap from the neighbours and stays above zero', () {
    final starts = [s(1), s(2), s(3)];
    expect(nudgeStart(starts, 1, s(0.1)), [s(1), s(2.1), s(3)]);
    expect(nudgeStart(starts, 1, s(-0.1)), [s(1), s(1.9), s(3)]);
    expect(nudgeStart(starts, 1, s(5)), [s(1), s(2.9), s(3)]);
    expect(nudgeStart(starts, 1, s(-5)), [s(1), s(1.1), s(3)]);
    expect(nudgeStart([s(0.05), null], 0, s(-0.1)), [Duration.zero, null]);
    expect(nudgeStart(starts, 2, s(10)), [s(1), s(2), s(13)]);
    final untimed = <Duration?>[null];
    expect(nudgeStart(untimed, 0, s(1)), same(untimed));
  });

  test('redo clears from a line on and plays from 3 s before it', () {
    final starts = [s(1), s(5), s(9)];
    expect(redoFrom(starts, 1), [s(1), null, null]);
    expect(redoPosition(starts, 1), s(2));
    expect(redoPosition(starts, 0), Duration.zero);
    expect(
      redoPosition([s(10), null], 1),
      s(7),
      reason: 'from the line before',
    );
  });

  test('Back plays from the start of the line above the one taken back', () {
    expect(backPosition([s(1), s(10), null]), s(1));
    expect(backPosition([s(1), s(10), null, s(20)]), s(1));
    expect(backPosition([s(1), null]), Duration.zero);
    expect(backPosition([null, null]), isNull);
  });

  test('starts fit the lines: kept, or all untimed when the count changed', () {
    final starts = [s(1), null];
    expect(startsFor(starts, 2), same(starts));
    expect(startsFor(starts, 3), [null, null, null]);
  });

  test('the line at a position is the last timed one started', () {
    final starts = [s(1), s(4), null, s(9)];
    expect(lineAt(starts, s(0.5)), isNull);
    expect(lineAt(starts, s(1)), 0);
    expect(lineAt(starts, s(8)), 1);
    expect(lineAt(starts, s(20)), 3);
  });
}
