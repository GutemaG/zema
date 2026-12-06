import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/routes.dart';
import '../../../app/theme/zema_colors.dart';
import '../../../app/theme/zema_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../account/application/account_providers.dart';
import '../../catalog/application/report_sender.dart';
import '../../contribute/application/contribution_starts.dart';
import '../../contribute/presentation/start_contribution.dart';
import '../application/lyrics_prefs.dart';
import '../application/track_lyrics.dart';
import '../application/translations.dart';
import 'lyrics_view.dart';
import 'report_lyrics_sheet.dart';

/// One thing the Contribute sheet offers.
typedef LyricsContributeAction = ({
  IconData icon,
  String label,
  VoidCallback run,
});

/// What the user can do with [lyrics] of [track] from Now Playing's
/// Contribute button: send or edit lyrics saved on this phone, or for catalog
/// lyrics suggest a correction, sync the recording, or report them. Each
/// runs on [context]. Call from a build method: it watches what it needs.
List<LyricsContributeAction> lyricsContributeActions(
  BuildContext context,
  WidgetRef ref,
  Track track,
  TrackLyrics lyrics,
) {
  final l10n = AppLocalizations.of(context);
  final song = lyrics.song;
  if (lyrics.localDraftId case final draftId?) {
    return [
      (
        icon: Icons.send_outlined,
        label: l10n.lyricsSendAction,
        run: () => unawaited(context.push<void>(AppRoutes.draft(draftId))),
      ),
      (
        icon: Icons.edit_note,
        label: l10n.lyricsEditLocal,
        run: () => unawaited(context.push<void>(AppRoutes.draft(draftId))),
      ),
    ];
  }
  if (lyrics.pending) return const [];
  final entry = ref.watch(accountsAvailableProvider)
      ? ref.watch(catalogEntryProvider(song.id))
      : null;
  final sync = lyricsSyncAction(context, ref, track, lyrics);
  final translate = lyricsTranslateAction(context, ref, track, lyrics);
  return [
    if (entry != null)
      (
        icon: Icons.edit_outlined,
        label: l10n.contributeCorrectionSuggest,
        run: () => unawaited(
          startContribution(
            context,
            ref,
            draft: correctionDraft(
              song,
              baseVersion: entry.version,
              trackId: track.id,
            ),
          ),
        ),
      ),
    if (sync != null)
      (icon: Icons.touch_app_outlined, label: l10n.playerSyncAction, run: sync),
    if (translate != null)
      (icon: Icons.translate, label: l10n.lyricsTranslate, run: translate),
    if (ref.watch(canReportProvider(song.id)))
      (
        icon: Icons.flag_outlined,
        label: l10n.reportLyrics,
        run: () => unawaited(
          showReportLyricsSheet(
            context,
            songId: song.id,
            recordingId: lyrics.recording?.id,
          ),
        ),
      ),
  ];
}

/// What Now Playing's Sync lyrics opens for [lyrics] of [track], which
/// have no timing yet: the Sync tab of the draft they were saved from, or
/// for catalog lyrics, timing the catalog's recording of this file, or
/// else [track] as a new recording of the song. Null when the lyrics are
/// synced or can't be synced from here. Call from a build method.
VoidCallback? lyricsSyncAction(
  BuildContext context,
  WidgetRef ref,
  Track track,
  TrackLyrics lyrics,
) {
  if (lyrics.synced != null || lyrics.lines.isEmpty || lyrics.pending) {
    return null;
  }
  if (lyrics.localDraftId case final draftId?) {
    return () =>
        unawaited(context.push<void>(AppRoutes.draft(draftId, sync: true)));
  }
  if (!ref.watch(accountsAvailableProvider)) return null;
  final song = lyrics.song;
  if (ref.watch(catalogEntryProvider(song.id)) == null) return null;
  final syncable = ref.watch(syncableRecordingProvider(song.id));
  return () => unawaited(
    startContribution(
      context,
      ref,
      draft: syncable == null
          ? recordingDraft(
              song,
              recording: localRecordingOf(track, songId: song.id),
              trackId: track.id,
            ).copyWith(step: DraftStep.sync)
          : syncDraft(song, syncable.recording, trackId: syncable.track.id),
    ),
  );
}

/// What Translate lyrics opens for catalog [lyrics] of [track]: a draft
/// translating them into the listener's translation language (English
/// when none is chosen), starting from the catalog's translation into it.
/// Null when the lyrics aren't the catalog's or accounts aren't available.
/// Call from a build method.
VoidCallback? lyricsTranslateAction(
  BuildContext context,
  WidgetRef ref,
  Track track,
  TrackLyrics lyrics,
) {
  if (lyrics.pending ||
      lyrics.localDraftId != null ||
      lyrics.lines.isEmpty ||
      !ref.watch(accountsAvailableProvider) ||
      ref.watch(catalogEntryProvider(lyrics.song.id)) == null) {
    return null;
  }
  return () => unawaited(startTranslation(context, ref, lyrics.song, track));
}

/// Starts translating catalog [song] (see [lyricsTranslateAction]).
Future<void> startTranslation(
  BuildContext context,
  WidgetRef ref,
  Song song,
  Track? track,
) async {
  final language = ref.read(lyricsDisplayProvider).translationLanguage ?? 'en';
  final existing = await ref.read(
    catalogTranslationProvider((song.id, language)).future,
  );
  if (!context.mounted) return;
  await startContribution(
    context,
    ref,
    draft: translationDraft(
      song,
      language: language,
      existing: existing,
      trackId: track?.id,
    ),
  );
}

/// The tracks whose Sync lyrics card was put away, until the app restarts.
final syncInviteDismissedProvider =
    NotifierProvider<SyncInviteDismissed, Set<int>>(SyncInviteDismissed.new);

class SyncInviteDismissed extends Notifier<Set<int>> {
  @override
  Set<int> build() => const {};

  void dismiss(int trackId) => state = {...state, trackId};
}

/// Opens the Contribute sheet for [lyrics]: their status, and [actions]
/// (see [lyricsContributeActions]). Each action closes the sheet first.
Future<void> showLyricsContributeSheet(
  BuildContext context,
  TrackLyrics lyrics,
  List<LyricsContributeAction> actions,
) {
  final l10n = AppLocalizations.of(context);
  final status = lyricsStatus(l10n, lyrics);
  return showModalBottomSheet<void>(
    context: context,
    builder: (sheet) {
      final colors = sheet.zemaColors;
      final textTheme = Theme.of(sheet).textTheme;
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                ZemaSpacing.screenSide,
                0,
                ZemaSpacing.screenSide,
                8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.navContribute,
                    style: textTheme.titleLarge?.copyWith(color: colors.text),
                  ),
                  if (status.isNotEmpty)
                    Text(
                      status,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.muted,
                      ),
                    ),
                ],
              ),
            ),
            for (final action in actions)
              ListTile(
                leading: Icon(action.icon, color: colors.text),
                title: Text(action.label),
                onTap: () {
                  Navigator.of(sheet).pop();
                  action.run();
                },
              ),
          ],
        ),
      );
    },
  );
}
