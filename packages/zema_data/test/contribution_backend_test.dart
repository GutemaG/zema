@Tags(['backend'])
library;

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:supabase/supabase.dart';
import 'package:test/test.dart';
import 'package:zema_core/zema_core.dart';
import 'package:zema_data/zema_data.dart';

import 'support/local_backend.dart';

/// Contributions against the local backend: submitting, the moderator's
/// queue and review, publishing, and how refusals reach the app.
void main() {
  final key = localAnonKey();
  final serviceKey = localServiceKey();
  final skip = key == null || serviceKey == null ? backendNotRunning : null;
  final random = Random();
  final open = <SupabaseAuthRepository>[];
  late SupabaseClient service;

  // What the tests leave on the server, removed afterwards.
  final contributionIds = <String>[];
  final songIds = <String>[];

  setUpAll(() {
    if (skip == null) service = SupabaseClient(localUrl, serviceKey!);
  });

  tearDownAll(() async {
    if (skip != null) return;
    if (contributionIds.isNotEmpty) {
      await service
          .from('contributions')
          .delete()
          .inFilter('id', contributionIds);
    }
    if (songIds.isNotEmpty) {
      await service.from('songs').delete().inFilter('id', songIds);
    }
    await service.dispose();
  });

  tearDown(() async {
    for (final auth in open) {
      await auth.run('delete_account', (c, _) => c.rpc<void>('delete_account'));
      await auth.close();
    }
    open.clear();
  });

  /// A new signed-in user, a moderator when [moderator].
  Future<SupabaseContributionRepository> user({
    String name = 'Test User',
    bool moderator = false,
  }) async {
    final email = 'zema-data-${random.nextInt(1 << 32)}@example.com';
    final client = SupabaseClient(
      localUrl,
      key!,
      authOptions: const AuthClientOptions(
        autoRefreshToken: false,
        authFlowType: AuthFlowType.implicit,
      ),
    );
    final String session;
    try {
      final response = await client.auth.signUp(
        email: email,
        password: 'Test-pass-12345',
        data: {'full_name': name},
      );
      session = jsonEncode(response.session!.toJson());
    } finally {
      await client.dispose();
    }
    if (moderator) {
      await service.rpc<Object?>(
        'set_moderator',
        params: {'email': email, 'enabled': true},
      );
    }
    final auth = SupabaseAuthRepository(
      url: localUrl,
      key: key,
      store: MemorySessionStore(session),
    );
    open.add(auth);
    await auth.restore();
    return SupabaseContributionRepository(auth);
  }

  /// A new song only these tests use.
  Song song() {
    final id = 'zema-data-test-${random.nextInt(1 << 32)}';
    return Song(
      id: id,
      title: 'Test Song',
      sections: const [
        LyricSection(
          id: 'v1',
          kind: SectionKind.verse,
          lines: [LyricLine('one'), LyricLine('two')],
        ),
      ],
      playOrder: const ['v1', 'v1'],
    );
  }

  Future<String> submit(
    SupabaseContributionRepository repository,
    Contribution contribution,
  ) async {
    final id = await repository.submit(contribution);
    contributionIds.add(id);
    return id;
  }

  Matcher refused(ContributionError error) =>
      isA<ContributionFailure>().having((f) => f.error, 'error', error);

  group('contributions on the local backend', skip: skip, () {
    test('submit, review, resubmit, reject: each seen by its author', () async {
      final author = await user(name: 'Almaz');
      final moderator = await user(moderator: true);
      final first = Contribution.newSong(song());

      final id = await submit(author, first);
      final [sent] = await author.mine();
      expect(sent.id, id);
      expect(sent.status, ContributionStatus.pending);
      expect(
        sent.contribution,
        first,
        reason: 'the payload comes back exactly',
      );
      expect(sent.revision, 1);
      expect(sent.waiting, isTrue, reason: 'a New user\'s edit waits');
      expect(
        (await moderator.queue()).where((q) => q.id == id),
        isEmpty,
        reason: 'nothing for a Reviewer to decide',
      );

      final queued = (await moderator.waiting()).singleWhere((q) => q.id == id);
      expect(queued.goLiveAt, isNotNull);
      expect(queued.authorName, 'Almaz');
      expect(queued.contribution, first);
      expect(queued.currentSong, isNull, reason: 'a new song');

      expect(
        await moderator.review(
          id,
          ReviewDecision.requestChanges,
          note: 'Add the second verse',
        ),
        isNull,
      );
      final [back] = await author.mine();
      expect(back.status, ContributionStatus.changesRequested);
      expect(back.reviewNote, 'Add the second verse');
      expect(back.reviewedAt, isNotNull);

      final fixed = Contribution.newSong(
        Song(
          id: first.song!.id,
          title: 'Test Song (fixed)',
          sections: first.song!.sections,
          playOrder: first.song!.playOrder,
        ),
      );
      expect(await author.resubmit(id, fixed), 2);
      final [again] = await author.mine();
      expect(again.status, ContributionStatus.pending);
      expect(again.revision, 2);
      expect(again.contribution, fixed);

      await moderator.review(id, ReviewDecision.reject, note: 'Duplicate');
      final [rejected] = await author.mine();
      expect(rejected.status, ContributionStatus.rejected);
      expect(rejected.reviewNote, 'Duplicate');
    });

    test('a Reviewer\'s edit is live at once, earns points, and can be '
        'undone', () async {
      final moderator = await user(moderator: true);
      final s = song();
      final id = await submit(moderator, Contribution.newSong(s));
      songIds.add(s.id);
      final [live] = await moderator.mine();
      expect(live.status, ContributionStatus.approved);
      expect(live.songId, s.id);

      expect(
        await moderator.standing(),
        const Standing(
          level: ContributorLevel.reviewer,
          points: 10,
          accepted: 1,
          decided: 1,
        ),
      );
      final [earned] = await moderator.points();
      expect(earned.reason, PointsReason.newLyrics);
      expect(earned.points, 10);
      expect(earned.songId, s.id);

      await moderator.undo(id);
      final [undone] = await moderator.mine();
      expect(undone.status, ContributionStatus.undone);
      expect((await moderator.standing()).points, 0);
      await expectLater(
        moderator.undo(id),
        throwsA(refused(ContributionError.notLive)),
      );
    });

    test('an objection sends a waiting edit to a Reviewer', () async {
      final author = await user();
      final moderator = await user(moderator: true);
      final id = await submit(author, Contribution.newSong(song()));

      await expectLater(
        author.object(id, 'Mine'),
        throwsA(refused(ContributionError.notTrusted)),
      );
      await moderator.object(id, 'The chorus is missing');
      final queued = (await moderator.queue()).singleWhere((q) => q.id == id);
      expect(queued.reviewReason, ReviewReason.objection);
      expect(queued.objectionNote, 'The chorus is missing');
      expect(queued.goLiveAt, isNull);
      final [mine] = await author.mine();
      expect(mine.waiting, isFalse);
      expect(mine.reviewReason, ReviewReason.objection);
      expect(
        await author.standing(),
        const Standing(level: ContributorLevel.newcomer),
      );
    });

    test('an approved new song is published with its recording', () async {
      final author = await user();
      final moderator = await user(moderator: true);
      final s = song();
      final recording = Recording(
        id: newRecordingId(),
        songId: s.id,
        source: RecordingSource.localFile,
        duration: const Duration(minutes: 3),
        fileName: 'Test Song.mp3',
      );
      final id = await submit(
        author,
        Contribution.newSong(
          s,
          recording: recording,
          timing: SyncTiming(
            recordingId: recording.id,
            starts: const [
              Duration(seconds: 1),
              Duration(seconds: 2),
              Duration(seconds: 3),
              Duration(seconds: 4),
            ],
          ),
        ),
      );

      final published = await moderator.review(id, ReviewDecision.approve);
      expect(published, s.id);
      songIds.add(published!);

      final catalog = SupabaseCatalogRepository(url: localUrl, key: key!);
      try {
        final document = await catalog.song(published);
        expect(document!.song.title, 'Test Song');
        expect(document.recordings.single.fileName, 'Test Song.mp3');
        expect(document.timings.single.starts, hasLength(4));
      } finally {
        await catalog.close();
      }
      final [approved] = await author.mine();
      expect(approved.status, ContributionStatus.approved);
      expect(approved.songId, published);
    });

    test('fingerprints: attached to a contribution, and shared from a '
        'library', () async {
      final author = await user();
      final moderator = await user(moderator: true);
      final s = song();
      final recording = Recording(
        id: newRecordingId(),
        songId: s.id,
        source: RecordingSource.localFile,
        duration: const Duration(minutes: 3),
        fileName: 'Test Song.mp3',
      );
      final fingerprint = AudioFingerprint(
        hashes: Uint32List.fromList([for (var i = 1; i <= 300; i++) i]),
        frames: Uint32List.fromList([for (var i = 1; i <= 300; i++) 10 * i]),
        frameCount: 7752,
      );
      final id = await submit(
        author,
        Contribution.newSong(s, recording: recording),
      );
      await author.attachFingerprint(id, fingerprint);
      songIds.add((await moderator.review(id, ReviewDecision.approve))!);

      final catalog = SupabaseCatalogRepository(url: localUrl, key: key!);
      try {
        expect(await catalog.missingFingerprints([recording.id]), isEmpty);
        expect(
          await catalog.shareFingerprint(
            recording.id,
            fingerprint,
            installId: 'install-${random.nextInt(1 << 32)}',
          ),
          FingerprintShare.notNeeded,
        );

        await service
            .from('recording_fingerprints')
            .delete()
            .eq('recording_id', recording.id);
        expect(await catalog.missingFingerprints([recording.id]), {
          recording.id,
        });
        expect(
          await catalog.shareFingerprint(
            recording.id,
            fingerprint,
            installId: 'install-${random.nextInt(1 << 32)}',
          ),
          FingerprintShare.pending,
        );
        final waiting = (await moderator.pendingFingerprints())
            .where((p) => p.recordingId == recording.id)
            .single;
        expect(waiting.songTitle, 'Test Song');
        expect(waiting.hashCount, 300);
        expect(waiting.installs, 1);
        expect(waiting.recordingDuration, const Duration(minutes: 3));
        await moderator.reviewFingerprint(waiting.id, approve: true);
        expect(await catalog.missingFingerprints([recording.id]), isEmpty);
      } finally {
        await catalog.close();
      }
    });

    test('track prints: two installs publish one, and a copy finds the '
        'song', () async {
      final author = await user();
      final moderator = await user(moderator: true);
      final s = song();
      final recording = Recording(
        id: newRecordingId(),
        songId: s.id,
        source: RecordingSource.localFile,
        duration: const Duration(minutes: 3),
        fileName: 'Test Song.mp3',
      );
      final id = await submit(
        author,
        Contribution.newSong(s, recording: recording),
      );
      songIds.add((await moderator.review(id, ReviewDecision.approve))!);

      final values = Uint32List.fromList([
        for (var i = 0; i < 2000; i++) random.nextInt(1 << 32),
      ]);
      TrackPrint print({int flip = 0}) => TrackPrint(
        values: Uint32List.fromList([
          for (final v in values) flip == 0 ? v : v ^ (1 << random.nextInt(32)),
        ]),
        duration: const Duration(minutes: 3, seconds: 1),
      );
      String install() => 'install-${random.nextInt(1 << 32)}';

      // Two installs confirm each other only from different networks.
      final network = _FromNetwork();
      final catalog = SupabaseCatalogRepository(
        url: localUrl,
        key: key!,
        httpClient: network,
      );
      try {
        expect(
          await catalog.matchTrack(print(), installId: install()),
          isEmpty,
        );
        expect(
          await catalog.shareTrackPrint(s.id, print(), installId: install()),
          FingerprintShare.pending,
        );
        network.address = '203.0.113.${random.nextInt(255)}';
        expect(
          await catalog.shareTrackPrint(
            s.id,
            print(flip: 1),
            installId: install(),
          ),
          FingerprintShare.published,
        );
        final [found] = await catalog.matchTrack(
          print(flip: 1),
          installId: install(),
        );
        expect(found.songId, s.id);
        expect(found.bits, lessThan(trackPrintMatch));

        // Another recording of the song waits for a moderator.
        final other = TrackPrint(
          values: Uint32List.fromList([
            for (var i = 0; i < 2000; i++) random.nextInt(1 << 32),
          ]),
          duration: const Duration(minutes: 3),
        );
        expect(
          await catalog.shareTrackPrint(s.id, other, installId: install()),
          FingerprintShare.pending,
        );
        final waiting = (await moderator.pendingTrackPrints())
            .where((p) => p.songId == s.id)
            .single;
        expect(waiting.songTitle, 'Test Song');
        expect(waiting.installs, 1);
        expect(waiting.duration, const Duration(minutes: 3));
        expect(waiting.conflictSongId, isNull);
        await moderator.reviewTrackPrint(waiting.id, approve: true);
        expect(
          (await moderator.pendingTrackPrints()).where((p) => p.songId == s.id),
          isEmpty,
        );
        expect(
          (await catalog.matchTrack(other, installId: install())).single.songId,
          s.id,
        );
      } finally {
        await catalog.close();
      }
    });

    test('refusals reach the app with their code', () async {
      final author = await user();
      final moderator = await user(moderator: true);

      // A broken rule (the backend checks again).
      final s = song();
      await expectLater(
        author.submit(
          Contribution.newSong(
            s,
            recording: Recording(
              id: newRecordingId(),
              songId: s.id,
              source: RecordingSource.localFile,
              fileName: 'a.mp3',
            ),
            timing: const SyncTiming(
              recordingId: 'other',
              starts: [Duration(seconds: 1)],
            ),
          ),
        ),
        throwsA(refused(ContributionError.unknownRecording)),
      );

      // Not a moderator (HTTP 403).
      await expectLater(
        author.queue(),
        throwsA(refused(ContributionError.notModerator)),
      );

      // A second review (HTTP 409).
      final id = await submit(author, Contribution.newSong(song()));
      await moderator.review(id, ReviewDecision.reject, note: 'No');
      await expectLater(
        moderator.review(id, ReviewDecision.approve),
        throwsA(refused(ContributionError.alreadyReviewed)),
      );

      // A note is required.
      final other = await submit(author, Contribution.newSong(song()));
      await expectLater(
        moderator.review(other, ReviewDecision.requestChanges),
        throwsA(refused(ContributionError.noteRequired)),
      );

      // The open limit (HTTP 429): one is pending, 19 more make 20.
      for (var i = 0; i < 19; i++) {
        await submit(author, Contribution.newSong(song()));
      }
      await expectLater(
        author.submit(Contribution.newSong(song())),
        throwsA(refused(ContributionError.tooManyOpen)),
      );
    });

    test('signed out: an auth failure, nothing sent', () async {
      final auth = SupabaseAuthRepository(
        url: localUrl,
        key: key!,
        store: MemorySessionStore(),
      );
      try {
        await auth.restore();
        await expectLater(
          SupabaseContributionRepository(auth)
              .submit(Contribution.newSong(song())),
          throwsA(isA<AuthFailure>()),
        );
      } finally {
        await auth.close();
      }
    });
  });
}

/// Sends requests as if from [address].
class _FromNetwork extends http.BaseClient {
  final _inner = http.Client();
  var address = '198.51.100.1';

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers['x-forwarded-for'] = address;
    return _inner.send(request);
  }

  @override
  void close() => _inner.close();
}
