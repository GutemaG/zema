import 'dart:io';

import 'package:test/test.dart';
import 'package:zema_core/zema_core.dart';

void main() {
  group('levelFor', () {
    ContributorLevel level({
      int points = 50,
      int accepted = 5,
      int decided = 10,
      int bad = 2,
      ContributorLevel? role,
    }) => levelFor(
      points: points,
      accepted: accepted,
      decided: decided,
      bad: bad,
      role: role,
    );

    test('Trusted needs the points, the accepted edits and few undone', () {
      expect(level(), ContributorLevel.trusted);
      expect(level(points: 49), ContributorLevel.newcomer);
      expect(level(accepted: 4), ContributorLevel.newcomer);
      expect(level(bad: 3), ContributorLevel.newcomer);
    });

    test('a role comes first', () {
      expect(
        level(points: 0, role: ContributorLevel.reviewer),
        ContributorLevel.reviewer,
      );
      expect(
        level(points: 0, role: ContributorLevel.admin),
        ContributorLevel.admin,
      );
    });
  });

  test('a Standing reads my_standing and says what is left', () {
    final standing = Standing.fromJson({
      'level': 'new',
      'points': 32,
      'accepted': 6,
      'decided': 10,
      'undoneOrRejected': 3,
    });
    const settings = ContributionSettings.defaults;
    expect(standing.level, ContributorLevel.newcomer);
    expect(standing.pointsToTrusted(settings), 18);
    expect(standing.acceptedToTrusted(settings), 0);
    expect(standing.tooManyUndone(settings), isTrue);
    expect(
      () => Standing.fromJson({'points': 1}),
      throwsA(isA<LyricsFormatFailure>()),
    );
  });

  test('settings read contribution_rules, keeping defaults', () {
    final settings = ContributionSettings.fromJson({
      'wait_days': 2,
      'trusted_max_bad_share': 0.25,
    });
    expect(settings.waitDays, 2);
    expect(settings.trustedMaxBadShare, 0.25);
    expect(settings.lockDays, 14);
    expect(ContributionSettings.fromJson(null).waitDays, 3);
  });

  test('the defaults are the backend\'s', () {
    final sql = File(
      '../../backend/supabase/migrations/'
      '20261208000100_contribution_rebuild.sql',
    ).readAsStringSync();
    num backend(String key) =>
        num.parse(RegExp("\\('$key', ([0-9.]+)\\)").firstMatch(sql)!.group(1)!);
    const d = ContributionSettings.defaults;
    expect(backend('wait_days'), d.waitDays);
    expect(backend('lock_days'), d.lockDays);
    expect(backend('unlock_reports'), d.unlockReports);
    expect(backend('report_fix_days'), d.reportFixDays);
    expect(backend('trusted_points'), d.trustedPoints);
    expect(backend('trusted_accepted'), d.trustedAccepted);
    expect(backend('trusted_max_bad_share'), d.trustedMaxBadShare);
    expect(backend('trusted_window'), d.trustedWindow);
    expect(backend('self_undo_hours'), d.selfUndoHours);
  });

  test('sendOutcome', () {
    expect(sendOutcome(level: ContributorLevel.trusted), SendOutcome.live);
    expect(sendOutcome(level: ContributorLevel.newcomer), SendOutcome.waiting);
    expect(
      sendOutcome(level: ContributorLevel.admin, part: PartState.locked),
      SendOutcome.reviewer,
    );
    expect(
      sendOutcome(level: ContributorLevel.trusted, duplicate: true),
      SendOutcome.reviewer,
    );
    expect(
      sendOutcome(level: ContributorLevel.trusted, part: PartState.needsResync),
      SendOutcome.live,
    );
  });

  test('part keys', () {
    expect(PartKey.sync('rec-1'), 'sync:rec-1');
    expect(PartKey.recordingOf('sync:rec-1'), 'rec-1');
    expect(PartKey.languageOf('translation:en'), 'en');
    expect(PartKey.recordingOf(PartKey.lyrics), isNull);
    expect(PartState.fromWire('needs_resync'), PartState.needsResync);
    expect(PartState.fromWire('new-state'), PartState.open);
  });

  test('a wanted song says what to open', () {
    const resync = WantedSong(
      songId: 'selam',
      title: 'Selam',
      need: WantedNeed.resync,
      partKey: 'sync:selam-rec',
    );
    expect(resync.recordingId, 'selam-rec');
    expect(resync.language, isNull);
    expect(WantedNeed.fromWire('sync'), WantedNeed.sync);
    expect(ReviewReason.fromWire('stale'), ReviewReason.stale);
    expect(ReviewReason.fromWire(null), isNull);
  });

  test('credits: verified when the lyrics are locked; everyone once, '
      'lyrics first', () {
    final credits = SongCredits([
      PartCredit.fromJson(const {
        'key': 'translation:en',
        'state': 'open',
        'contributors': [
          {'id': 'c', 'name': 'Chala'},
          {'id': 'a', 'name': 'Abebe'},
        ],
      }),
      PartCredit.fromJson(const {
        'key': 'lyrics',
        'state': 'locked',
        'contributors': [
          {'id': 'a', 'name': 'Abebe', 'avatarUrl': 'https://x/a.png'},
        ],
      }),
      PartCredit.fromJson(const {
        'key': 'sync:r1',
        'contributors': [
          {'id': 'b', 'name': 'Bethel'},
        ],
      }),
    ]);
    expect(credits.verified, isTrue);
    expect(
      [for (final c in credits.everyone) c.name],
      ['Abebe', 'Bethel', 'Chala'],
    );
    expect(credits.everyone.first.avatarUrl, 'https://x/a.png');
    expect(SongCredits.empty.verified, isFalse);
  });
}
