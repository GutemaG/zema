import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/not_found_screen.dart';
import '../../../app/routes.dart';
import '../../../app/theme/zema_colors.dart';
import '../../../app/theme/zema_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/format_duration.dart';
import '../../account/application/account_providers.dart';
import '../../catalog/application/report_sender.dart';
import '../../catalog/application/song_link.dart';
import '../../contribute/application/contribution_starts.dart';
import '../../contribute/presentation/start_contribution.dart';
import '../../library/application/favorites.dart';
import '../../library/application/library_providers.dart';
import '../../library/presentation/add_to_playlist_sheet.dart';
import '../../player/application/player_providers.dart';
import '../../../app/lyrics_prefs.dart';
import '../application/lyrics_links.dart';
import '../application/song_video.dart';
import '../application/track_lyrics.dart';
import 'lyrics_view.dart';
import 'report_lyrics_sheet.dart';

/// S07: one song's title, transliteration, artist and album, Play (or, for
/// a song not on the phone, Play video or Add a YouTube link),
/// favorite and add to playlist (for its first linked track), tabs with
/// the full lyrics, the song's recordings and its info, and for catalog
/// songs Report wrong lyrics in the menu, with Suggest a correction, Link a
/// recording and (for a recording the phone plays that has no timing) Sync
/// this recording when the build has accounts. Opening it downloads the
/// lyrics if needed. An unknown [songId] shows C07 not found; lyrics that
/// can't be downloaded show C07 with Try again.
class SongDetailScreen extends ConsumerWidget {
  const SongDetailScreen({super.key, required this.songId});

  final String? songId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = songId;
    if (id == null) return const NotFoundScreen();
    return switch (ref.watch(songProvider(id))) {
      // Kept on screen while a newer version downloads.
      AsyncValue(value: final song?) => _SongDetail(song: song),
      AsyncData() => const NotFoundScreen(),
      AsyncError(:final error) => Scaffold(
        appBar: AppBar(),
        body: SafeArea(child: LyricsUnavailable(error: error)),
      ),
      _ => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
    };
  }
}

class _SongDetail extends ConsumerWidget {
  const _SongDetail({required this.song});

  final Song song;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final display = ref.watch(lyricsDisplayProvider);
    final displayController = ref.read(lyricsDisplayProvider.notifier);
    final canReport = ref.watch(canReportProvider(song.id));
    final sharing = ref.watch(audioShareServiceProvider);
    // A catalog song in a build with accounts can be contributed to.
    final entry = ref.watch(accountsAvailableProvider)
        ? ref.watch(catalogEntryProvider(song.id))
        : null;
    final syncable = entry == null
        ? null
        : ref.watch(syncableRecordingProvider(song.id));
    // A video linked when the song was added is timed without its link
    // being asked for again.
    final youtube = entry == null
        ? null
        : ref.watch(youtubeToSyncProvider(song.id));
    final track = ref.watch(songTracksProvider(song.id)).firstOrNull;
    PopupMenuItem<void> item(String label, ContributionDraft draft) =>
        PopupMenuItem(
          onTap: () => unawaited(startContribution(context, ref, draft: draft)),
          child: Text(label),
        );
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          actions: [
            if (ref.watch(songLinkTextProvider(song.id)) case final link?
                when sharing.isSupported)
              IconButton(
                tooltip: l10n.songShareLink,
                icon: const Icon(Icons.share_outlined),
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  if (await sharing.shareText(link)) return;
                  messenger
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(content: Text(l10n.songShareLinkFailed)),
                    );
                },
              ),
            IconButton(
              tooltip: l10n.lyricsTextSmaller,
              icon: const Icon(Icons.text_decrease),
              onPressed: display.canShrink
                  ? () => unawaited(displayController.stepScale(-1))
                  : null,
            ),
            IconButton(
              tooltip: l10n.lyricsTextLarger,
              icon: const Icon(Icons.text_increase),
              onPressed: display.canGrow
                  ? () => unawaited(displayController.stepScale(1))
                  : null,
            ),
            if (sharing.isSupported)
              IconButton(
                tooltip: l10n.songSharePicture,
                icon: const Icon(Icons.image_outlined),
                onPressed: () =>
                    unawaited(context.push<void>(AppRoutes.card(song.id))),
              ),
            if (canReport || entry != null || track != null)
              PopupMenuButton<void>(
                tooltip: l10n.songDetailMoreOptions,
                itemBuilder: (_) => [
                  if (entry != null) ...[
                    item(
                      l10n.contributeCorrectionSuggest,
                      correctionDraft(song, baseVersion: entry.version),
                    ),
                    item(
                      l10n.contributeEntryLinkRecording,
                      recordingDraft(song),
                    ),
                    if (syncable != null)
                      item(
                        l10n.contributeEntrySyncRecording,
                        syncDraft(
                          song,
                          syncable.recording,
                          trackId: syncable.track.id,
                        ),
                      )
                    else if (youtube != null)
                      item(
                        l10n.contributeEntrySyncRecording,
                        youtubeSyncDraft(song, known: youtube),
                      ),
                  ],
                  if (canReport)
                    PopupMenuItem(
                      onTap: () => unawaited(
                        showReportLyricsSheet(context, songId: song.id),
                      ),
                      child: Text(l10n.reportLyrics),
                    ),
                  if (track != null)
                    PopupMenuItem(
                      onTap: () => unawaited(
                        context.push<void>(AppRoutes.songInfo(track.id)),
                      ),
                      child: Text(l10n.songInfoTitle),
                    ),
                ],
              ),
          ],
        ),
        body: NestedScrollView(
          headerSliverBuilder: (context, _) => [
            SliverToBoxAdapter(child: _Header(song: song)),
            SliverToBoxAdapter(
              child: TabBar(
                tabs: [
                  Tab(text: l10n.songDetailLyricsTab),
                  Tab(text: l10n.songDetailRecordingsTab),
                  Tab(text: l10n.songDetailInfoTab),
                ],
              ),
            ),
          ],
          body: TabBarView(
            children: [
              _LyricsTab(song: song, display: display),
              _RecordingsTab(song: song),
              _InfoTab(song: song),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.song});

  final Song song;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    final track = ref.watch(songTracksProvider(song.id)).firstOrNull;
    final favorite = track != null && ref.watch(isFavoriteProvider(track.id));
    final byline = [song.artist ?? l10n.unknownArtist, ?song.album].join(' · ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        ZemaSpacing.screenSide,
        0,
        ZemaSpacing.screenSide,
        12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              song.title,
              style: textTheme.headlineSmall?.copyWith(color: colors.text),
            ),
          ),
          if (song.transliteration case final transliteration?)
            Text(
              transliteration,
              style: textTheme.titleMedium?.copyWith(color: colors.muted),
            ),
          const SizedBox(height: 4),
          Text(
            byline,
            style: textTheme.bodyMedium?.copyWith(color: colors.muted),
          ),
          const SizedBox(height: 12),
          if (track == null) ...[
            Text(
              l10n.songDetailNotOnPhone,
              style: textTheme.bodyMedium?.copyWith(color: colors.faint),
            ),
            _VideoButton(song: song),
          ] else
            Row(
              children: [
                FilledButton.icon(
                  icon: const Icon(Icons.play_arrow),
                  label: Text(l10n.playerPlay),
                  onPressed: () => unawaited(
                    ref.read(playerControllerProvider).playList([track]),
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: favorite ? l10n.songUnfavorite : l10n.songFavorite,
                  isSelected: favorite,
                  icon: Icon(
                    favorite ? Icons.favorite : Icons.favorite_border,
                    color: favorite ? colors.primaryText : colors.muted,
                  ),
                  onPressed: () => unawaited(
                    ref
                        .read(favoritesControllerProvider)
                        .set(track.id, favorite: !favorite),
                  ),
                ),
                IconButton(
                  tooltip: l10n.songAddToPlaylist,
                  icon: Icon(Icons.playlist_add, color: colors.muted),
                  onPressed: () =>
                      unawaited(showAddToPlaylistSheet(context, track)),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// For a song not on the phone: Play video when a YouTube video of it is
/// known, else Add a YouTube link where songs can be contributed to.
class _VideoButton extends ConsumerWidget {
  const _VideoButton({required this.song});

  final Song song;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final recordings = ref.watch(songRecordingsInfoProvider(song.id)).value;
    if (recordings == null) return const SizedBox.shrink();
    final video = videoToWatch(recordings);
    final canAdd =
        ref.watch(accountsAvailableProvider) &&
        ref.watch(catalogEntryProvider(song.id)) != null;
    if (video == null && !canAdd) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: video != null
          ? FilledButton.icon(
              icon: const Icon(Icons.play_arrow),
              label: Text(l10n.songPlayVideo),
              onPressed: () => _watch(context, video),
            )
          : OutlinedButton.icon(
              icon: const Icon(Icons.add_link),
              label: Text(l10n.songAddVideoLink),
              onPressed: () => unawaited(
                startContribution(context, ref, draft: youtubeSyncDraft(song)),
              ),
            ),
    );
  }
}

void _watch(BuildContext context, Recording video) =>
    unawaited(context.push<void>(AppRoutes.songVideo(video.songId, video.id)));

/// The sections as sung, repeats written out: a song can have several
/// choruses, so a marker wouldn't say which. One sung again right away shows
/// once, with how many times.
class _LyricsTab extends StatelessWidget {
  const _LyricsTab({required this.song, required this.display});

  final Song song;
  final LyricsDisplay display;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    final byId = {for (final s in song.sections) s.id: s};
    final order = song.playOrder.isEmpty
        ? [for (final s in song.sections) s.id]
        : song.playOrder;
    final sung = <({LyricSection section, int times})>[];
    for (final id in order) {
      final section = byId[id];
      if (section == null) continue;
      final again = sung.lastOrNull?.section.id == id;
      final times = again ? sung.removeLast().times + 1 : 1;
      sung.add((section: section, times: times));
    }
    final lineStyle = textTheme.titleMedium!;
    final trStyle = textTheme.bodyMedium!;
    String name(LyricSection s) =>
        s.kind == SectionKind.chorus ? l10n.lyricsChorus : l10n.lyricsVerse;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        ZemaSpacing.screenSide,
        12,
        ZemaSpacing.screenSide,
        32,
      ),
      children: [
        for (final (:section, :times) in sung)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Container(
              padding: section.kind == SectionKind.chorus
                  ? const EdgeInsetsDirectional.only(start: 12)
                  : EdgeInsets.zero,
              decoration: section.kind == SectionKind.chorus
                  ? BoxDecoration(
                      border: BorderDirectional(
                        start: BorderSide(color: colors.line, width: 3),
                      ),
                    )
                  : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (section.kind == SectionKind.chorus || times > 1)
                    Text(
                      times > 1
                          ? l10n.lyricsRepeat(name(section), times)
                          : l10n.lyricsChorus,
                      style: textTheme.labelMedium?.copyWith(
                        color: colors.muted,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  for (final line in section.lines) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        line.text,
                        style: lineStyle.copyWith(
                          color: colors.text,
                          fontSize: lineStyle.fontSize! * display.textScale,
                        ),
                      ),
                    ),
                    if (display.showTransliteration &&
                        line.transliteration != null)
                      Text(
                        line.transliteration!,
                        style: trStyle.copyWith(
                          color: colors.muted,
                          fontSize: trStyle.fontSize! * display.textScale,
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// The song's recordings: artist, source, duration and whether its lyrics
/// are synced. The one the lyrics view uses ([usedRecording]) is marked. A
/// YouTube video plays when tapped.
class _RecordingsTab extends ConsumerWidget {
  const _RecordingsTab({required this.song});

  final Song song;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    final info = ref.watch(songRecordingsInfoProvider(song.id));
    final used = usedRecording([
      for (final r in info.value ?? const <RecordingInfo>[]) r.recording,
    ]);
    return switch (info) {
      AsyncData(value: []) => Padding(
        padding: const EdgeInsets.all(ZemaSpacing.screenSide),
        child: Text(
          l10n.songRecordingsEmpty,
          style: textTheme.bodyMedium?.copyWith(color: colors.muted),
        ),
      ),
      AsyncData(value: final recordings) => ListView(
        children: [
          for (final (:recording, :synced) in recordings)
            ListTile(
              leading: isWatchable(recording)
                  ? Icon(
                      Icons.play_circle_outline,
                      color: colors.primaryText,
                      semanticLabel: l10n.songPlayVideo,
                    )
                  : null,
              onTap: isWatchable(recording)
                  ? () => _watch(context, recording)
                  : null,
              title: Text(recording.artist ?? l10n.unknownArtist),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    [
                      _sourceName(l10n, recording.source),
                      if (recording.duration case final duration?)
                        formatDuration(duration),
                    ].join(' · '),
                  ),
                  if (recording.id == used?.id)
                    Text(
                      l10n.songRecordingUsed,
                      style: TextStyle(color: colors.accentText),
                    ),
                ],
              ),
              trailing: synced
                  ? DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.soft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Text(
                          l10n.songRecordingSynced,
                          style: textTheme.labelMedium?.copyWith(
                            color: colors.accentText,
                          ),
                        ),
                      ),
                    )
                  : Text(
                      l10n.songRecordingTextOnly,
                      style: textTheme.labelMedium?.copyWith(
                        color: colors.muted,
                      ),
                    ),
            ),
        ],
      ),
      AsyncError(:final error) => LyricsUnavailable(error: error),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

class _InfoTab extends ConsumerWidget {
  const _InfoTab({required this.song});

  final Song song;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final recordings = ref.watch(songRecordingsProvider(song.id)).value;
    final sources = {
      for (final r in recordings ?? const <Recording>[]) r.source,
    };
    return ListView(
      children: [
        ListTile(
          title: Text(l10n.songDetailAlbum),
          subtitle: Text(song.album ?? l10n.unknownAlbum),
        ),
        ListTile(
          title: Text(l10n.songDetailArtist),
          subtitle: Text(song.artist ?? l10n.unknownArtist),
        ),
        if (sources.isNotEmpty)
          ListTile(
            title: Text(l10n.songDetailSource),
            subtitle: Text(sources.map((s) => _sourceName(l10n, s)).join(', ')),
          ),
      ],
    );
  }
}

String _sourceName(AppLocalizations l10n, RecordingSource source) =>
    switch (source) {
      RecordingSource.bundled => l10n.songSourceBundled,
      RecordingSource.localFile => l10n.songSourceLocal,
      RecordingSource.youtube => 'YouTube',
      RecordingSource.telegram => 'Telegram',
    };
