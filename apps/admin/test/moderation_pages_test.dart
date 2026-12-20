import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zema_admin/src/app.dart';
import 'package:zema_admin/src/catalog_page.dart';
import 'package:zema_admin/src/feedback_page.dart';
import 'package:zema_admin/src/format.dart';
import 'package:zema_admin/src/import_page.dart';
import 'package:zema_admin/src/recent_changes_page.dart';
import 'package:zema_admin/src/reports_page.dart';
import 'package:zema_admin/src/session.dart';
import 'package:zema_admin/src/strings.dart';
import 'package:zema_core/zema_core.dart';

final _now = DateTime.now();

ModeratorReport _report(
  String id, {
  ReportStatus status = ReportStatus.open,
  String? songId = 'selam',
}) => ModeratorReport(
  id: id,
  songId: songId,
  songTitle: songId == null ? null : 'Selam',
  reason: ReportReason.wrongWords,
  note: 'Line 2 is wrong',
  status: status,
  createdAt: _now.subtract(const Duration(hours: 2)),
);

ModeratedSong _song(String id, {bool hidden = false}) => ModeratedSong(
  id: id,
  title: 'Song $id',
  artist: 'Artist',
  hidden: hidden,
  version: 2,
  lineCount: 1,
  updatedAt: _now,
);

ModeratorFeedback _feedback(
  String id, {
  ReportStatus status = ReportStatus.open,
  String? contact,
}) => ModeratorFeedback(
  id: id,
  kind: FeedbackKind.idea,
  message: 'Message $id',
  contact: contact,
  appInfo: 'Zema 1.0.0 (3) · Android API 35 · am',
  status: status,
  createdAt: _now.subtract(const Duration(hours: 1)),
);

class _Repository implements ModerationRepository {
  List<ModeratorFeedback> feedbackList = [
    _feedback('f1', contact: 'me@example.com'),
    _feedback('f2', status: ReportStatus.resolved),
  ];
  final feedbackStatuses = <ReportStatus?>[];
  final closedFeedback = <(String, ReportStatus)>[];

  @override
  Future<List<ModeratorFeedback>> feedback(
    ReportStatus? status, {
    int limit = 100,
    int offset = 0,
  }) async {
    feedbackStatuses.add(status);
    return [
      for (final f in feedbackList)
        if (status == null || f.status == status) f,
    ];
  }

  @override
  Future<void> resolveFeedback(String id, ReportStatus status) async {
    closedFeedback.add((id, status));
    feedbackList = [
      for (final f in feedbackList)
        f.id == id ? _feedback(id, status: status, contact: f.contact) : f,
    ];
  }

  List<ModeratorReport> reportList = [
    _report('r1'),
    _report('r2', status: ReportStatus.resolved, songId: null),
  ];
  final statuses = <ReportStatus?>[];
  final closed = <(String, ReportStatus)>[];
  List<ModeratedSong> songList = [_song('selam'), _song('fikir', hidden: true)];
  final queries = <(String, int)>[];
  final hiddenChanges = <(String, bool)>[];
  final imported = <List<SongImportRow>>[];
  final replaceModes = <bool>[];

  @override
  Future<List<SongImportResult>> importSongs(
    List<SongImportRow> songs, {
    bool replace = false,
  }) async {
    imported.add(songs);
    replaceModes.add(replace);
    return [
      for (final (i, song) in songs.indexed)
        SongImportResult(
          id: song.song!.song.id,
          outcome: i == 0
              ? ImportOutcome.created
              : replace
              ? ImportOutcome.replaced
              : ImportOutcome.exists,
        ),
    ];
  }

  @override
  Future<List<ModeratorReport>> reports(
    ReportStatus? status, {
    int limit = 100,
    int offset = 0,
  }) async {
    statuses.add(status);
    return [
      for (final r in reportList)
        if (status == null || r.status == status) r,
    ];
  }

  @override
  Future<void> resolveReport(String id, ReportStatus status) async {
    closed.add((id, status));
    reportList = [
      for (final r in reportList)
        r.id == id ? _report(id, status: status, songId: r.songId) : r,
    ];
  }

  @override
  Future<List<ModeratedSong>> songs({
    String query = '',
    int limit = 50,
    int offset = 0,
  }) async {
    queries.add((query, limit));
    return [
      for (final s in songList)
        if (s.id.contains(query)) s,
    ];
  }

  @override
  Future<SongDocument?> song(String id) async => SongDocument(
    song: Song(
      id: id,
      title: 'Song $id',
      sections: const [
        LyricSection(
          id: 'v',
          kind: SectionKind.verse,
          lines: [LyricLine('the only line')],
        ),
      ],
    ),
    recordings: [
      Recording(id: 'rec-$id', songId: id, source: RecordingSource.localFile),
    ],
  );

  @override
  Future<void> setHidden(String id, {required bool hidden}) async {
    hiddenChanges.add((id, hidden));
    songList = [
      for (final s in songList) s.id == id ? _song(id, hidden: hidden) : s,
    ];
  }

  List<RecentChange> changes = [
    RecentChange(
      songId: 'selam',
      songTitle: 'Selam',
      partKey: PartKey.lyrics,
      number: 2,
      createdAt: _now,
      authorName: 'Hana',
      contributionId: 'c1',
      contributionStatus: ContributionStatus.approved,
      content: {
        'id': 'selam',
        'title': 'Selam',
        'sections': [
          {
            'id': 'v',
            'kind': 'verse',
            'lines': [
              {'text': 'the new line'},
            ],
          },
        ],
      },
      previous: {
        'id': 'selam',
        'title': 'Selam',
        'sections': [
          {
            'id': 'v',
            'kind': 'verse',
            'lines': [
              {'text': 'the old line'},
            ],
          },
        ],
      },
    ),
  ];
  final locks = <(String, String, bool)>[];
  var lyricsState = PartState.locked;

  @override
  Future<List<RecentChange>> recentChanges({
    int limit = 50,
    int offset = 0,
  }) async => changes;

  @override
  Future<List<SongPart>> songParts(String songId) async => [
    SongPart(
      key: PartKey.lyrics,
      state: lyricsState,
      revision: 3,
      changedAt: _now,
      openReports: 2,
    ),
    SongPart(
      key: PartKey.sync('rec-$songId'),
      state: PartState.needsResync,
      revision: 1,
      changedAt: _now,
    ),
  ];

  @override
  Future<void> setPartLocked(
    String songId,
    String key, {
    required bool locked,
  }) async {
    locks.add((songId, key, locked));
    lyricsState = locked ? PartState.locked : PartState.open;
  }
}

class _Contributions implements ContributionRepository {
  final undone = <String>[];

  @override
  Future<void> undo(String id, {String? note}) async => undone.add(id);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Repository repository;
  late _Contributions contributions;
  late ProviderContainer container;

  setUp(() {
    repository = _Repository();
    contributions = _Contributions();
  });

  Future<void> pump(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    container = ProviderContainer(
      overrides: [
        moderationRepositoryProvider.overrideWithValue(repository),
        contributionRepositoryProvider.overrideWithValue(contributions),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(home: Scaffold(body: page)),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('reports', () {
    testWidgets('open ones first; the others by filter', (tester) async {
      await pump(tester, const ReportsPage());
      expect(repository.statuses.single, ReportStatus.open);
      expect(find.text('Selam'), findsOneWidget);
      expect(find.textContaining(Strings.wrongWords), findsOneWidget);
      expect(find.text('Line 2 is wrong'), findsOneWidget);

      await tester.tap(find.text(Strings.all));
      await tester.pumpAndSettle();
      expect(repository.statuses.last, isNull);
      expect(find.text(Strings.songRemoved), findsOneWidget);
    });

    testWidgets('resolve one: it leaves the open list', (tester) async {
      await pump(tester, const ReportsPage());
      await tester.tap(find.text(Strings.resolve));
      await tester.pumpAndSettle();
      expect(repository.closed, [('r1', ReportStatus.resolved)]);
      expect(find.text(Strings.reportsEmpty), findsOneWidget);
    });

    testWidgets('dismiss one', (tester) async {
      await pump(tester, const ReportsPage());
      await tester.tap(find.text(Strings.dismiss));
      await tester.pumpAndSettle();
      expect(repository.closed, [('r1', ReportStatus.dismissed)]);
    });

    testWidgets('Open song goes to the song in the catalog', (tester) async {
      await pump(tester, const ReportsPage());
      await tester.tap(find.text(Strings.openSong));
      await tester.pumpAndSettle();
      expect(container.read(adminPageProvider), AdminPage.catalog);
      expect(container.read(catalogQueryProvider), 'selam');
      expect(container.read(selectedSongProvider), 'selam');
    });
  });

  group('feedback', () {
    testWidgets('open feedback with its contact and app info', (tester) async {
      await pump(tester, const FeedbackPage());
      expect(repository.feedbackStatuses.single, ReportStatus.open);
      expect(find.text('Message f1'), findsOneWidget);
      expect(find.textContaining(Strings.feedbackIdea), findsOneWidget);
      expect(find.text('${Strings.replyTo}: me@example.com'), findsOneWidget);
      expect(find.text('Zema 1.0.0 (3) · Android API 35 · am'), findsOneWidget);
      expect(find.text('Message f2'), findsNothing);

      await tester.tap(find.text(Strings.all));
      await tester.pumpAndSettle();
      expect(find.text('Message f2'), findsOneWidget);
      expect(find.text(Strings.noContact), findsOneWidget);
    });

    testWidgets('resolve one: it leaves the open list', (tester) async {
      await pump(tester, const FeedbackPage());
      await tester.tap(find.text(Strings.resolve));
      await tester.pumpAndSettle();
      expect(repository.closedFeedback, [('f1', ReportStatus.resolved)]);
      expect(find.text(Strings.feedbackEmpty), findsOneWidget);
    });
  });

  group('recent changes', () {
    testWidgets('a change shows what changed, and Undo asks first', (
      tester,
    ) async {
      await pump(tester, const RecentChangesPage());
      expect(find.text('Selam'), findsOneWidget);
      expect(find.textContaining('${Strings.lyrics} · '), findsOneWidget);
      expect(find.textContaining('Hana'), findsOneWidget);

      await tester.tap(find.text('Selam'));
      await tester.pumpAndSettle();
      expect(find.textContaining('the new line'), findsOneWidget);
      expect(find.textContaining('the old line'), findsOneWidget);

      await tester.tap(find.text(Strings.undo));
      await tester.pumpAndSettle();
      expect(find.text(Strings.undoTitle), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, Strings.undo));
      await tester.pumpAndSettle();
      expect(contributions.undone, ['c1']);
      expect(find.text(Strings.changeUndone), findsOneWidget);
    });

    testWidgets('an undone change has no Undo', (tester) async {
      repository.changes = [
        RecentChange(
          songId: 'selam',
          songTitle: 'Selam',
          partKey: PartKey.sync('rec-1'),
          number: 1,
          createdAt: _now,
          contributionId: 'c2',
          contributionStatus: ContributionStatus.undone,
          content: {
            'recordingId': 'rec-1',
            'startsMs': [1, 2, 3],
          },
        ),
      ];
      await pump(tester, const RecentChangesPage());
      expect(find.textContaining(Strings.undone), findsOneWidget);
      expect(find.text(Strings.undo), findsNothing);
      await tester.tap(find.text('Selam'));
      await tester.pumpAndSettle();
      expect(find.text('3 ${Strings.starts}'), findsOneWidget);
    });
  });

  group('catalog', () {
    testWidgets('a song\'s parts: Unlock and Lock; no lock for a re-sync', (
      tester,
    ) async {
      await pump(tester, const CatalogPage());
      await tester.tap(find.text('Song selam'));
      await tester.pumpAndSettle();
      expect(find.textContaining('${Strings.locked} · '), findsOneWidget);
      expect(find.textContaining('2 ${Strings.openReports}'), findsOneWidget);
      expect(find.textContaining(Strings.needsResync), findsOneWidget);
      expect(find.text(Strings.lock), findsNothing);

      await tester.tap(find.text(Strings.unlock));
      await tester.pumpAndSettle();
      expect(repository.locks, [('selam', PartKey.lyrics, false)]);
      expect(find.text(Strings.lock), findsOneWidget);
    });

    testWidgets('search, then a song with its lyrics', (tester) async {
      await pump(tester, const CatalogPage());
      expect(find.text('Song selam'), findsOneWidget);
      expect(find.text(Strings.hidden), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'fik');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(repository.queries.last, ('fik', 50));
      expect(find.text('Song selam'), findsNothing);

      await tester.tap(find.text('Song fikir'));
      await tester.pumpAndSettle();
      expect(find.text('the only line'), findsOneWidget);
      expect(find.text(Strings.notSynced), findsOneWidget);
      expect(find.text(Strings.restore), findsOneWidget);
    });

    testWidgets('hide asks first, then hides', (tester) async {
      await pump(tester, const CatalogPage());
      await tester.tap(find.text('Song selam'));
      await tester.pumpAndSettle();

      await tester.tap(find.text(Strings.hide));
      await tester.pumpAndSettle();
      expect(find.text(Strings.hideTitle), findsOneWidget);
      await tester.tap(find.text(Strings.cancel));
      await tester.pumpAndSettle();
      expect(repository.hiddenChanges, isEmpty);

      await tester.tap(find.text(Strings.hide));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, Strings.hide));
      await tester.pumpAndSettle();
      expect(repository.hiddenChanges, [('selam', true)]);
      expect(find.text(Strings.songHidden), findsOneWidget);
      expect(find.text(Strings.restore), findsOneWidget);
    });

    testWidgets('restore needs no confirmation', (tester) async {
      await pump(tester, const CatalogPage());
      await tester.tap(find.text('Song fikir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(Strings.restore));
      await tester.pumpAndSettle();
      expect(repository.hiddenChanges, [('fikir', false)]);
      expect(find.text(Strings.songRestored), findsOneWidget);
    });

    testWidgets('a full page offers more', (tester) async {
      repository.songList = [for (var i = 0; i < 50; i++) _song('s$i')];
      await pump(tester, const CatalogPage());
      await tester.scrollUntilVisible(
        find.text(Strings.loadMore),
        300,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(find.text(Strings.loadMore));
      await tester.pumpAndSettle();
      await tester.tap(find.text(Strings.loadMore));
      await tester.pumpAndSettle();
      expect(repository.queries.last, ('', 100));
    });
  });

  group('import', () {
    late List<PickedFile> picked;
    late List<(String, String)> downloads;

    Future<void> pumpImport(WidgetTester tester) async {
      downloads = [];
      await pump(tester, const ImportPage());
      container.dispose();
      container = ProviderContainer(
        overrides: [
          moderationRepositoryProvider.overrideWithValue(repository),
          contributionRepositoryProvider.overrideWithValue(contributions),
          filePickerProvider.overrideWithValue(() async => picked),
          downloadProvider.overrideWithValue(
            (name, text) => downloads.add((name, text)),
          ),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: Scaffold(body: ImportPage())),
        ),
      );
    }

    PickedFile file(String name, String text) =>
        (name: name, bytes: Uint8List.fromList(utf8.encode(text)));

    testWidgets('shows each row, imports the ready ones, then the result', (
      tester,
    ) async {
      picked = [
        file(
          'songs.csv',
          'title,artist,lyrics\n'
              'Selam,Zema,"one\ntwo\n\nthree"\n'
              ',Zema,one\n'
              'Fikir,,[00:01]a\n',
        ),
        file('bad.json', '{'),
      ];
      await pumpImport(tester);
      await tester.tap(find.text(Strings.chooseFiles));
      await tester.pumpAndSettle();

      expect(find.text('Selam'), findsOneWidget);
      expect(find.textContaining('3 ${Strings.lyricsLines}'), findsOneWidget);
      expect(find.textContaining(Strings.synced), findsWidgets);
      expect(find.text(Strings.problemNoTitle), findsOneWidget);
      expect(find.textContaining('bad.json'), findsOneWidget);
      expect(find.text(Strings.readyCount(2, 1)), findsOneWidget);

      await tester.tap(find.text(Strings.importButton(2)));
      await tester.pumpAndSettle();
      expect(
        [for (final row in repository.imported.single) row.label],
        ['Selam', 'Fikir'],
      );
      expect(find.text(Strings.added), findsOneWidget);
      expect(find.text(Strings.alreadyThere), findsOneWidget);
      expect(find.text(Strings.imported(1, 0, 1, 0)), findsOneWidget);
      expect(find.text(Strings.importButton(0)), findsOneWidget);
      expect(repository.replaceModes, [false]);
    });

    testWidgets('can replace the lyrics of songs already there', (
      tester,
    ) async {
      picked = [file('songs.csv', 'title,lyrics\nSelam,one\nFikir,two\n')];
      await pumpImport(tester);
      await tester.tap(find.text(Strings.chooseFiles));
      await tester.pumpAndSettle();

      await tester.tap(find.text(Strings.replaceLyrics));
      await tester.pumpAndSettle();
      await tester.tap(find.text(Strings.importButton(2)));
      await tester.pumpAndSettle();
      expect(repository.replaceModes, [true]);
      expect(find.text(Strings.replaced), findsOneWidget);
      expect(find.text(Strings.imported(1, 1, 0, 0)), findsOneWidget);
    });

    testWidgets('a row opens to its lyrics, and its timing when synced', (
      tester,
    ) async {
      picked = [
        file('a.lrc', '[ti:Selam]\n[00:01.00]first\n[00:03.00]second\n'),
      ];
      await pumpImport(tester);
      await tester.tap(find.text(Strings.chooseFiles));
      await tester.pumpAndSettle();
      expect(find.text('first'), findsNothing);

      await tester.tap(find.text('Selam'));
      await tester.pumpAndSettle();
      expect(find.text(Strings.lyrics.toUpperCase()), findsOneWidget);
      expect(find.text('first'), findsNWidgets(2));
      expect(find.text(Strings.timing.toUpperCase()), findsOneWidget);
      expect(find.text(formatTime(const Duration(seconds: 3))), findsOneWidget);
    });

    testWidgets('offers a template that reads back as a song', (tester) async {
      picked = [];
      await pumpImport(tester);
      await tester.tap(find.text(Strings.downloadTemplate));
      expect(downloads.single.$1, 'zema-songs.csv');
      final row = readImportFile('t.csv', downloads.single.$2).single;
      expect(row.ready, isTrue);
      expect(row.song!.song.playOrder, ['v1', 'c1', 'v2', 'c1']);
    });
  });
}
