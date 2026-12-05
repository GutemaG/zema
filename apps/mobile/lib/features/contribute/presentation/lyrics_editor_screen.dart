import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/routes.dart';
import '../../../app/theme/zema_colors.dart';
import '../../../app/theme/zema_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../app/database/database_provider.dart';
import '../../account/application/account_providers.dart';
import '../../account/presentation/widgets/sign_in_prompt.dart';
import '../../library/application/song_info.dart';
import '../../library/data/music_file_tags.dart';
import '../../library/presentation/widgets/music_file_section.dart';
import '../../lyrics/application/translation_languages.dart';
import '../../lyrics/application/translations.dart';
import '../../lyrics/presentation/translation_language_sheet.dart';
import '../../player/application/player_providers.dart';
import '../application/contribution_starts.dart';
import '../application/drafts.dart';
import '../application/my_contributions.dart';
import '../application/own_copies.dart';
import '../application/recording.dart';
import '../data/sync_player.dart';
import 'recording_step.dart';
import 'review_step.dart';
import 'sync_step.dart';

/// Whether [draft] opens in the [LyricsEditorScreen]. Drafts for a YouTube
/// video or a Telegram audio, and new recordings of a catalog song other
/// than a song on this phone, keep the step-by-step flow.
bool opensInEditor(ContributionDraft draft) => switch (draft) {
  ContributionDraft(
    kind: ContributionKind.recording,
    recording: Recording(source: RecordingSource.localFile),
    trackId: _?,
  ) =>
    true,
  ContributionDraft(kind: ContributionKind.recording) => false,
  ContributionDraft(
    recording: Recording(
      source: RecordingSource.youtube || RecordingSource.telegram,
    ),
  ) =>
    false,
  ContributionDraft(recording: null, step: DraftStep.recording) => false,
  _ => true,
};

/// [song]'s lyrics as one text: its parts in the order they are sung, an
/// empty line between them.
String lyricsTextOf(Song song) {
  final byId = {for (final s in song.sections) s.id: s};
  final order = song.playOrder.isEmpty
      ? [for (final s in song.sections) s.id]
      : song.playOrder;
  return [
    for (final id in order)
      if (byId[id] case final section?)
        [for (final line in section.lines) line.text].join('\n'),
  ].join('\n\n');
}

/// [song] with the lyrics in [text] (see [splitPastedLyrics]: a part sung
/// again becomes the chorus). Lines that stay keep their Latin letters.
Song songWithText(Song song, String text) {
  final latin = {
    for (final section in song.sections)
      for (final line in section.lines) line.text: ?line.transliteration,
  };
  final pasted = splitPastedLyrics(text);
  return Song(
    id: song.id,
    title: song.title,
    transliteration: song.transliteration,
    artist: song.artist,
    album: song.album,
    genre: song.genre,
    year: song.year,
    sections: [
      for (final s in pasted.sections)
        LyricSection(
          id: s.id,
          kind: s.kind,
          lines: [
            for (final line in s.lines)
              LyricLine(line.text, transliteration: latin[line.text]),
          ],
        ),
    ],
    playOrder: pasted.playOrder,
  );
}

/// Adding or fixing a song's lyrics in one place: the Lyrics tab is one
/// text box for the whole song, the Sync tab plays the song and times each
/// line, and Send sends it for review. A translation has one page instead:
/// each line with a box for its translation. Everything is saved on the phone as
/// it changes, and a new song's lyrics show in the player at once.
class LyricsEditorScreen extends ConsumerStatefulWidget {
  const LyricsEditorScreen({
    super.key,
    required this.id,
    required this.draft,
    this.sync = false,
  });

  final int id;
  final ContributionDraft draft;

  /// Opens on the Sync tab.
  final bool sync;

  @override
  ConsumerState<LyricsEditorScreen> createState() => _LyricsEditorState();
}

enum _Tab { lyrics, sync, info, translate }

class _LyricsEditorState extends ConsumerState<LyricsEditorScreen> {
  late final _text = TextEditingController(
    text: lyricsTextOf(widget.draft.song),
  );
  late final _title = TextEditingController(text: widget.draft.song.title);
  late final _latin = TextEditingController(
    text: widget.draft.song.transliteration,
  );
  late final _artist = TextEditingController(text: widget.draft.song.artist);
  late final _album = TextEditingController(text: widget.draft.song.album);
  late final _genre = TextEditingController(text: widget.draft.song.genre);
  late final _year = TextEditingController(
    text: widget.draft.song.year?.toString(),
  );
  late var _tab = _translates
      ? _Tab.translate
      : !_writes
      ? _Tab.sync
      : _syncs &&
            (widget.sync || widget.draft.step == DraftStep.sync) &&
            widget.draft.recording != null &&
            sungLineCount(widget.draft.song) > 0
      ? _Tab.sync
      : _Tab.lyrics;
  var _sending = false;
  var _savedLocally = false;

  /// Whether the user changed anything since the editor opened.
  var _changed = false;

  /// Whether the lyrics can be written: a new song or a correction. Timing
  /// a catalog song's recording only syncs.
  bool get _writes => switch (widget.draft.kind) {
    ContributionKind.newSong || ContributionKind.editLyrics => true,
    _ => false,
  };

  /// Whether the draft translates a catalog song.
  bool get _translates => widget.draft.kind == ContributionKind.translation;

  /// Whether there is a Sync tab: a new song's. A correction is sent
  /// without timings.
  bool get _syncs => widget.draft.kind == ContributionKind.newSong;

  @override
  void dispose() {
    for (final controller in [
      _text,
      _title,
      _latin,
      _artist,
      _album,
      _genre,
      _year,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Whether the draft holds any work: lyrics written for a new song, a
  /// correction that differs from the catalog's song, or a line timed.
  bool _hasWork(ContributionDraft draft) {
    if (draft.starts.any((s) => s != null)) return true;
    if (draft.kind == ContributionKind.translation) {
      return draft.translatedLanguages.any(
        (mine) => switch (ref.read(
          catalogTranslationProvider((draft.songId ?? '', mine.language)),
        )) {
          AsyncData(:final value) => mine != value?.forSong(draft.song),
          _ => true,
        },
      );
    }
    return switch (draft.kind) {
      ContributionKind.newSong => sungLineCount(draft.song) > 0,
      ContributionKind.editLyrics => switch (ref
          .read(correctionBaseProvider(draft.songId ?? ''))
          .value
          ?.song) {
        final base? =>
          lyricsTextOf(base) != lyricsTextOf(draft.song) ||
              base.title != draft.song.title ||
              base.transliteration != draft.song.transliteration ||
              base.artist != draft.song.artist ||
              base.album != draft.song.album ||
              base.genre != draft.song.genre ||
              base.year != draft.song.year,
        null => _changed,
      },
      _ => false,
    };
  }

  /// Leaves the editor. A draft without work is deleted; after changes,
  /// the user keeps the draft or deletes it.
  Future<void> _leave() async {
    final editor = ref.read(draftEditorProvider(widget.id).notifier);
    await editor.flush();
    if (!mounted) return;
    final database = ref.read(databaseProvider);
    final draft = ref.read(draftEditorProvider(widget.id)).value;
    if (draft == null || !_hasWork(draft)) {
      _close();
      await deleteDraftIn(database, widget.id);
      return;
    }
    if (_changed) {
      final l10n = AppLocalizations.of(context);
      final keep = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(l10n.editorLeaveTitle),
          content: Text(l10n.editorSavedDraft),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(l10n.contributeDraftDelete),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(l10n.editorLeaveKeep),
            ),
          ],
        ),
      );
      if (keep == null || !mounted) return;
      _close();
      if (!keep) await deleteDraftIn(database, widget.id);
      return;
    }
    _close();
  }

  void _edit(ContributionDraft Function(ContributionDraft draft) change) {
    final editor = ref.read(draftEditorProvider(widget.id).notifier);
    editor.edit(change);
    final draft = ref.read(draftEditorProvider(widget.id)).value;
    // A new song's lyrics show in the player as soon as they are valid;
    // the draft's saves keep them up to date from then on.
    if (!_savedLocally &&
        draft != null &&
        draft.kind == ContributionKind.newSong &&
        draft.trackId != null &&
        draft.lyricsErrors.isEmpty) {
      _savedLocally = true;
      unawaited(
        saveDraftLocally(ref, widget.id, draft).catchError((Object _) {
          _savedLocally = false;
        }),
      );
    }
  }

  void _translationChanged(String text, String translation) {
    _changed = true;
    _edit(
      (d) => d.copyWith(
        translation: (d.translation ?? const SongTranslation(language: 'en'))
            .withLine(text, translation),
      ),
    );
  }

  /// Shows another language of the translation: the lines already
  /// translated into it in this draft, else the catalog's translation into
  /// it. Every language's lines stay in the draft.
  Future<void> _chooseLanguage() async {
    final draft = widget.draft;
    final total = writtenLineTexts(draft.song).length;
    final choice = await showTranslationLanguageSheet(
      context,
      current: draft.translationLanguage,
      progress: {
        for (final t in draft.translatedLanguages)
          t.language: '${t.lines.length}/$total',
      },
    );
    final code = choice?.code;
    if (code == null || code == draft.translationLanguage || !mounted) return;
    final started = draft.translations
        .where((t) => t.language == code)
        .firstOrNull;
    final existing =
        started ??
        await ref.read(
          catalogTranslationProvider((draft.songId ?? '', code)).future,
        );
    if (!mounted) return;
    _edit(
      (d) =>
          d.copyWith(translation: existing ?? SongTranslation(language: code)),
    );
  }

  /// Asks which of [languages] to send; all are ticked at first. Null when
  /// the user cancels.
  Future<List<SongTranslation>?> _pickTranslations(
    List<SongTranslation> languages,
  ) {
    final l10n = AppLocalizations.of(context);
    final known = ref.read(translationLanguagesProvider);
    final chosen = {for (final t in languages) t.language};
    return showDialog<List<SongTranslation>>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (dialog, setState) => AlertDialog(
          title: Text(l10n.translateSendTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.translateSendBody),
              const SizedBox(height: 8),
              for (final t in languages)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: chosen.contains(t.language),
                  title: Text(languageLabel(t.language, known)),
                  subtitle: Text(
                    l10n.translateProgress(
                      t.lines.length,
                      writtenLineTexts(widget.draft.song).length,
                    ),
                  ),
                  onChanged: (on) => setState(
                    () => on ?? false
                        ? chosen.add(t.language)
                        : chosen.remove(t.language),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: Text(l10n.actionCancel),
            ),
            FilledButton(
              onPressed: chosen.isEmpty
                  ? null
                  : () => Navigator.pop(dialog, [
                      for (final t in languages)
                        if (chosen.contains(t.language)) t,
                    ]),
              child: Text(l10n.reviewSend),
            ),
          ],
        ),
      ),
    );
  }

  void _textChanged(String text) {
    _changed = true;
    _edit((d) => d.copyWith(song: songWithText(d.song, text)));
  }

  Future<void> _showTab(_Tab tab) async {
    if (tab == _tab) return;
    final l10n = AppLocalizations.of(context);
    final draft = widget.draft;
    if (tab == _Tab.sync && sungLineCount(draft.song) == 0) {
      _tell(l10n.contributeLyricsFirst);
      return;
    }
    if (tab == _Tab.sync && draft.recording == null) {
      // The song the lyrics are for, or when there is none, one to choose.
      final track =
          switch (draft.trackId) {
            final id? =>
              (await ref.read(databaseProvider).libraryDao.tracksByIds([id]))
                  .firstOrNull,
            null => null,
          } ??
          (mounted ? await pickTrack(context) : null);
      if (track == null || !mounted) return;
      _edit(
        (d) => d.copyWith(
          recording: () => localRecordingOf(track, songId: d.songId ?? ''),
          trackId: () => track.id,
        ),
      );
    }
    if (_syncs) {
      _edit(
        (d) => d.copyWith(
          step: tab == _Tab.sync ? DraftStep.sync : DraftStep.lyrics,
        ),
      );
    }
    setState(() => _tab = tab);
  }

  void _tell(String message, {SnackBarAction? action}) =>
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message), action: action));

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.contribute);
    }
  }

  /// Saves the Info tab's fields as they are typed.
  void _infoChanged() {
    _changed = true;
    _saveInfo();
  }

  /// The year typed in the Info tab, when it is one.
  int? get _typedYear => switch (int.tryParse(_year.text.trim())) {
    final year? when isValidYear(year) => year,
    _ => null,
  };

  void _saveInfo() {
    String? optional(TextEditingController field) =>
        field.text.trim().isEmpty ? null : field.text.trim();
    _edit(
      (d) => d.copyWith(
        song: Song(
          id: d.song.id,
          title: _title.text.trim(),
          transliteration: optional(_latin),
          artist: optional(_artist),
          album: optional(_album),
          genre: optional(_genre),
          year: _typedYear,
          sections: d.song.sections,
          playOrder: d.song.playOrder,
        ),
      ),
    );
  }

  /// Fills the Info tab's empty artist, album, genre and year from the music
  /// file's tags.
  void _fillFromFile(FileTags tags) {
    var filled = false;
    for (final (field, value) in [
      (_artist, tags.artist),
      (_album, tags.album),
      (_genre, tags.genre),
    ]) {
      if (field.text.trim().isEmpty && value != null) {
        field.text = value;
        filled = true;
      }
    }
    final year = int.tryParse(
      RegExp(r'^\d{4}').stringMatch(tags.year ?? '') ?? '',
    );
    if (_year.text.trim().isEmpty && year != null && isValidYear(year)) {
      _year.text = '$year';
      filled = true;
    }
    if (filled) _saveInfo();
  }

  Future<void> _send() async {
    if (_sending) return;
    final l10n = AppLocalizations.of(context);
    final router = GoRouter.of(context);
    final draft = widget.draft;
    if (draft.kind == ContributionKind.translation) {
      if (draft.translatedLanguages.isEmpty) {
        return _tell(l10n.translateNothingYet);
      }
      if (draft.resubmitId == null) return _sendTranslations();
    }
    if (draft.title.isEmpty) {
      _tell(l10n.contributeTitleRequired);
      return _showTab(_Tab.info);
    }
    if (sungLineCount(draft.song) == 0) {
      return _tell(l10n.contributeLyricsFirst);
    }
    if (draft.lyricsErrors.isNotEmpty) {
      return _tell(l10n.contributeSubmitFixLyrics);
    }
    if (draft.kind == ContributionKind.editLyrics && !_hasWork(draft)) {
      return _tell(l10n.contributeCorrectionNoChanges);
    }
    if (ref.read(authRepositoryProvider)?.currentUser == null) {
      final signedIn = await showSignInPrompt(
        context,
        reason: l10n.contributeSendSignInReason,
      );
      if (!signedIn || !mounted) return;
    }
    setState(() => _sending = true);
    try {
      await ref.read(draftEditorProvider(widget.id).notifier).flush();
      await submitDraft(ref, widget.id, widget.draft);
    } on Object catch (e) {
      if (mounted) {
        setState(() => _sending = false);
        _tell(submitProblem(l10n, e));
      }
      return;
    }
    unawaited(ref.read(myContributionsProvider.notifier).check());
    if (!mounted) return;
    _tell(
      l10n.contributeSubmitSent,
      action: SnackBarAction(
        label: l10n.actionView,
        onPressed: () => router.push(AppRoutes.myContributions),
      ),
    );
    _close();
  }

  /// Sends the translation's languages for review, each on its own; with
  /// more than one, the user picks which. Those sent leave the draft, which
  /// goes when none is left.
  Future<void> _sendTranslations() async {
    final l10n = AppLocalizations.of(context);
    final router = GoRouter.of(context);
    final ready = widget.draft.translatedLanguages;
    final chosen = ready.length == 1 ? ready : await _pickTranslations(ready);
    if (chosen == null || chosen.isEmpty || !mounted) return;
    if (ref.read(authRepositoryProvider)?.currentUser == null) {
      final signedIn = await showSignInPrompt(
        context,
        reason: l10n.contributeSendSignInReason,
      );
      if (!signedIn || !mounted) return;
    }
    setState(() => _sending = true);
    final editor = ref.read(draftEditorProvider(widget.id).notifier);
    await editor.flush();
    final draft = widget.draft;
    final sent = <String>{};
    Object? problem;
    for (final t in chosen) {
      try {
        await submitTranslation(ref, draft, t.language);
        sent.add(t.language);
      } on Object catch (e) {
        problem = e;
        break;
      }
    }
    final left = draft.withoutTranslations(sent);
    if (left.translatedLanguages.isEmpty) {
      await deleteDraftIn(ref.read(databaseProvider), widget.id);
    } else if (sent.isNotEmpty) {
      editor.edit((d) => d.withoutTranslations(sent));
      await editor.flush();
    }
    if (sent.isNotEmpty) {
      unawaited(ref.read(myContributionsProvider.notifier).check());
    }
    if (!mounted) return;
    if (problem != null) {
      setState(() => _sending = false);
      return _tell(submitProblem(l10n, problem));
    }
    _tell(
      l10n.contributeSubmitSent,
      action: SnackBarAction(
        label: l10n.actionView,
        onPressed: () => router.push(AppRoutes.myContributions),
      ),
    );
    _close();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    final draft = widget.draft;
    final song = draft.song;
    // Kept loaded: leaving compares a correction with it.
    if (draft.kind == ContributionKind.editLyrics) {
      ref.watch(correctionBaseProvider(draft.songId ?? ''));
    }
    if (draft.translation case final translation? when _translates) {
      ref.watch(
        catalogTranslationProvider((draft.songId ?? '', translation.language)),
      );
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_leave());
      },
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: () => unawaited(_leave())),
          titleSpacing: 0,
          title: Semantics(
            button: true,
            label: l10n.contributeReviewEditSong,
            child: InkWell(
              onTap: _writes ? () => unawaited(_showTab(_Tab.info)) : null,
              borderRadius: BorderRadius.circular(ZemaRadius.small),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      draft.title.isEmpty
                          ? l10n.contributeDraftUntitled
                          : draft.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        color: colors.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (song.artist case final artist? when artist.isNotEmpty)
                      Text(
                        artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.muted,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            if (ref.watch(accountsAvailableProvider))
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: FilledButton(
                  onPressed: _sending ? null : () => unawaited(_send()),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                    shape: const StadiumBorder(),
                  ),
                  child: _sending
                      ? SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colors.onPrimary,
                          ),
                        )
                      : Text(l10n.reviewSend),
                ),
              ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: switch (_tab) {
            _Tab.translate => _TranslatePane(
              key: ValueKey(draft.translation?.language),
              draft: draft,
              onChanged: _translationChanged,
              onLanguage: () => unawaited(_chooseLanguage()),
            ),
            _Tab.sync => _SyncPane(
              id: widget.id,
              draft: draft,
              onWork: () => _changed = true,
            ),
            _Tab.info => _InfoPane(
              title: _title,
              latin: _latin,
              artist: _artist,
              album: _album,
              genre: _genre,
              year: _year,
              onChanged: _infoChanged,
              track: switch (draft.trackId) {
                final id? => ref.watch(songInfoProvider(id)).value?.file,
                null => null,
              },
              onFileRead: _fillFromFile,
            ),
            _Tab.lyrics => TextField(
              controller: _text,
              onChanged: _textChanged,
              maxLines: null,
              expands: true,
              autofocus: song.sections.isEmpty,
              keyboardType: TextInputType.multiline,
              textAlignVertical: TextAlignVertical.top,
              style: textTheme.titleLarge?.copyWith(
                color: colors.text,
                fontWeight: FontWeight.w600,
                height: 1.6,
              ),
              decoration: InputDecoration(
                hintText: l10n.editorHint,
                hintStyle: textTheme.titleMedium?.copyWith(
                  color: colors.faint,
                  height: 1.6,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              ),
            ),
          },
        ),
        bottomNavigationBar: _writes
            ? _Tabs(
                tabs: [_Tab.lyrics, if (_syncs) _Tab.sync, _Tab.info],
                current: _tab,
                onTab: (tab) => unawaited(_showTab(tab)),
              )
            : null,
      ),
    );
  }
}

/// Lyrics, Sync (a new song's) and Info along the bottom.
class _Tabs extends StatelessWidget {
  const _Tabs({required this.tabs, required this.current, required this.onTab});

  final List<_Tab> tabs;
  final _Tab current;
  final ValueChanged<_Tab> onTab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    Widget tab(_Tab tab) {
      final selected = tab == current;
      final (icon, label) = switch (tab) {
        _Tab.lyrics => (Icons.notes, l10n.songDetailLyricsTab),
        _Tab.sync => (Icons.touch_app_outlined, l10n.contributionKindSync),
        _Tab.info => (Icons.info_outline, l10n.songDetailInfoTab),
        _Tab.translate => (Icons.translate, l10n.lyricsTranslation),
      };
      return Expanded(
        child: Semantics(
          selected: selected,
          button: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(ZemaRadius.medium),
            onTap: () => onTab(tab),
            child: Ink(
              decoration: BoxDecoration(
                color: selected ? colors.line : null,
                borderRadius: BorderRadius.circular(ZemaRadius.medium),
              ),
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: selected ? colors.text : colors.muted),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelLarge?.copyWith(
                      color: selected ? colors.text : colors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Material(
      color: colors.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            children: [
              for (final t in tabs) ...[
                if (t != tabs.first) const SizedBox(width: 12),
                tab(t),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The Info tab: the song's title, its title in Latin letters, artist,
/// album, genre and year, filled in from the draft and saved as they are
/// typed. For a song on this phone, its music file can be updated too.
class _InfoPane extends StatefulWidget {
  const _InfoPane({
    required this.title,
    required this.latin,
    required this.artist,
    required this.album,
    required this.genre,
    required this.year,
    required this.onChanged,
    required this.track,
    required this.onFileRead,
  });

  final TextEditingController title;
  final TextEditingController latin;
  final TextEditingController artist;
  final TextEditingController album;
  final TextEditingController genre;
  final TextEditingController year;
  final VoidCallback onChanged;

  /// The song on this phone, when there is one.
  final Track? track;
  final ValueChanged<FileTags> onFileRead;

  @override
  State<_InfoPane> createState() => _InfoPaneState();
}

class _InfoPaneState extends State<_InfoPane> {
  void _changed() {
    setState(() {});
    widget.onChanged();
  }

  /// The page's own fields as music file tags; empty ones leave the file's.
  FileTags _asTags() {
    String? text(TextEditingController field) =>
        field.text.trim().isEmpty ? null : field.text.trim();
    return FileTags(
      title: text(widget.title),
      artist: text(widget.artist),
      album: text(widget.album),
      genre: text(widget.genre),
      year: text(widget.year),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = widget.title.text.trim();
    final year = widget.year.text.trim();
    final badYear =
        year.isNotEmpty &&
        !switch (int.tryParse(year)) {
          final y? => isValidYear(y),
          null => false,
        };
    bool tooLong(TextEditingController field) =>
        field.text.trim().length > maxFieldLength;

    Widget field(
      TextEditingController controller,
      String label, {
      String? error,
      bool number = false,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        onChanged: (_) => _changed(),
        textInputAction: TextInputAction.next,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        inputFormatters: number
            ? [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ]
            : null,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(labelText: label, errorText: error),
      ),
    );

    final track = widget.track;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        ZemaSpacing.screenSide,
        20,
        ZemaSpacing.screenSide,
        24,
      ),
      children: [
        field(
          widget.title,
          l10n.contributeFieldTitle,
          error: title.isEmpty
              ? l10n.contributeTitleRequired
              : title.length > maxTitleLength
              ? l10n.contributeTitleTooLong
              : null,
        ),
        field(widget.latin, l10n.contributeFieldTransliteration),
        field(widget.artist, l10n.contributeFieldArtist),
        field(widget.album, l10n.contributeFieldAlbum),
        field(widget.genre, l10n.contributeFieldGenre),
        field(
          widget.year,
          l10n.contributeFieldYear,
          number: true,
          error: badYear ? l10n.contributeYearInvalid : null,
        ),
        if ([
          widget.latin,
          widget.artist,
          widget.album,
          widget.genre,
        ].any(tooLong))
          Text(
            l10n.contributeFieldTooLong,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        if (track != null)
          MusicFileSection(
            track: track,
            fields: const [
              FileTagField.albumArtist,
              FileTagField.track,
              FileTagField.disc,
            ],
            fromPage: _asTags,
            onRead: widget.onFileRead,
          ),
      ],
    );
  }
}

enum _Audio { loading, ready, missing }

/// The Sync tab: the song plays on its own player; the down arrow gives the
/// "Next line" (outlined) the time now, the up arrow takes the last time
/// off. The line playing now is blue; − and + move a line, and tapping its
/// time plays from there.
class _SyncPane extends ConsumerStatefulWidget {
  const _SyncPane({
    required this.id,
    required this.draft,
    required this.onWork,
  });

  final int id;
  final ContributionDraft draft;

  /// Called when a time is added, taken off or moved.
  final VoidCallback onWork;

  @override
  ConsumerState<_SyncPane> createState() => _SyncPaneState();
}

class _SyncPaneState extends ConsumerState<_SyncPane> {
  static const _playFromLeadIn = Duration(seconds: 1);

  late final SyncPlayer _player = ref.read(syncPlayerProvider)();
  late final AppLifecycleListener _lifecycle;
  final _subscriptions = <StreamSubscription<Object?>>[];
  final _focusKey = GlobalKey();

  var _audio = _Audio.loading;
  var _position = Duration.zero;
  Duration? _duration;
  var _playing = false;

  /// The starts before each change, latest last, for Undo.
  final _history = <List<Duration?>>[];

  /// The line last moved with − or +, and when: holding or tapping again
  /// soon is one change to undo.
  int? _nudgedLine;
  var _nudgedAt = DateTime(0);

  late final List<LineOccurrence> _lines = expandPlayOrder(widget.draft.song)
      .occurrences;

  List<Duration?> get _starts => startsFor(widget.draft.starts, _lines.length);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onPause: () => unawaited(_player.pause()),
    );
    _subscriptions
      ..add(_player.positions.listen((p) => setState(() => _position = p)))
      ..add(_player.playing.listen((p) => setState(() => _playing = p)));
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_load()));
  }

  Future<void> _load() async {
    // Only one thing plays at a time.
    unawaited(ref.read(audioHandlerProvider).pause());
    if (widget.draft.starts.length != _lines.length) {
      _changeStarts((starts) => starts);
    }
    final uri = await recordingAudio(ref, widget.draft);
    if (!mounted) return;
    if (uri == null) {
      setState(() => _audio = _Audio.missing);
      return;
    }
    try {
      final duration = await _player.load(uri);
      final starts = _starts;
      if (nextUntimed(starts) case final next? when next > 0) {
        await _player.seek(redoPosition(starts, next));
      }
      if (mounted) {
        setState(() {
          _duration = duration;
          _audio = _Audio.ready;
        });
        _reveal();
      }
    } on Object {
      if (mounted) setState(() => _audio = _Audio.missing);
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    for (final s in _subscriptions) {
      unawaited(s.cancel());
    }
    unawaited(_player.dispose());
    super.dispose();
  }

  void _changeStarts(List<Duration?> Function(List<Duration?> starts) change) =>
      ref
          .read(draftEditorProvider(widget.id).notifier)
          .edit(
            (draft) => draft.copyWith(
              starts: change(startsFor(draft.starts, _lines.length)),
            ),
          );

  void _remember() {
    _history.add(_starts);
    if (_history.length > 200) _history.removeAt(0);
    _nudgedLine = null;
  }

  void _down() {
    if (!_playing) {
      unawaited(_player.play());
      return;
    }
    final position = tappedAt(_player.position);
    widget.onWork();
    _remember();
    _changeStarts((starts) => tapNext(starts, position));
    _reveal();
  }

  Future<void> _up() async {
    final starts = undoLastTap(_starts);
    widget.onWork();
    _remember();
    _changeStarts((_) => starts);
    final index = nextUntimed(starts);
    if (index != null) await _player.seek(redoPosition(starts, index));
    _reveal();
  }

  void _nudge(int index, Duration by) {
    final now = DateTime.now();
    if (_nudgedLine != index ||
        now.difference(_nudgedAt) > const Duration(seconds: 1)) {
      _remember();
    }
    _nudgedLine = index;
    _nudgedAt = now;
    widget.onWork();
    _changeStarts((s) => nudgeStart(s, index, by));
  }

  void _undo() {
    if (_history.isEmpty) return;
    final starts = _history.removeLast();
    _nudgedLine = null;
    widget.onWork();
    _changeStarts((_) => starts);
    setState(() {});
  }

  /// Plays from a moment before line [index] starts.
  Future<void> _playFrom(int index) async {
    final start = _starts[index];
    if (start == null) return;
    final at = start - _playFromLeadIn;
    await _player.seek(at < Duration.zero ? Duration.zero : at);
    await _player.play();
  }

  Future<void> _skip(int seconds) async {
    var at = _player.position + Duration(seconds: seconds);
    if (at < Duration.zero) at = Duration.zero;
    if (_duration case final total? when at > total) at = total;
    await _player.seek(at);
  }

  void _reveal() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final context = _focusKey.currentContext;
    if (context != null && context.mounted) {
      unawaited(
        Scrollable.ensureVisible(
          context,
          alignment: 0.35,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        ),
      );
    }
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    if (_audio == _Audio.missing) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            l10n.contributeSyncNoAudio,
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(color: colors.muted),
          ),
        ),
      );
    }
    final starts = _starts;
    final current = nextUntimed(starts);
    final playingLine = _playing ? lineAt(starts, _position) : null;
    final ready = _audio == _Audio.ready;
    final anyTimed = starts.any((s) => s != null);

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 120),
            itemCount: _lines.length,
            itemBuilder: (context, i) {
              final start = starts[i];
              final highlighted = i == current;
              final playing = i == playingLine;
              return Container(
                key: highlighted ? _focusKey : ValueKey(i),
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                decoration: BoxDecoration(
                  color: playing ? colors.soft : null,
                  borderRadius: BorderRadius.circular(ZemaRadius.medium),
                  border: Border.all(
                    color: highlighted ? colors.primary : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (highlighted)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            Icon(
                              Icons.keyboard_arrow_down,
                              size: 18,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              l10n.editorSyncNext,
                              style: textTheme.labelMedium?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    Text(
                      _lines[i].line.text,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: playing
                            ? colors.primary
                            : start != null || highlighted
                            ? colors.text
                            : colors.muted,
                      ),
                    ),
                    if (start != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _TimePill(
                            time: start,
                            onTap: ready ? () => unawaited(_playFrom(i)) : null,
                          ),
                          const Spacer(),
                          _Nudge(
                            icon: Icons.remove,
                            label: l10n.contributeSyncEarlier,
                            onStep: () => _nudge(i, -nudgeStep),
                          ),
                          const SizedBox(width: 8),
                          _Nudge(
                            icon: Icons.add,
                            label: l10n.contributeSyncLater,
                            onStep: () => _nudge(i, nudgeStep),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      current == null && anyTimed
                          ? l10n.editorSyncDone
                          : l10n.editorSyncStart,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _history.isEmpty ? null : _undo,
                    icon: const Icon(Icons.undo),
                    label: Text(l10n.actionUndo),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _BigButton(
                      icon: Icons.keyboard_arrow_up,
                      label: l10n.editorSyncBack,
                      onPressed: anyTimed && ready
                          ? () => unawaited(_up())
                          : null,
                      filled: false,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _BigButton(
                      icon: Icons.keyboard_arrow_down,
                      label: l10n.editorSyncLine,
                      onPressed: current != null && ready ? _down : null,
                      filled: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        _PlayerStrip(
          position: _position,
          duration: _duration,
          playing: _playing,
          ready: ready,
          onPlayPause: () =>
              unawaited(_playing ? _player.pause() : _player.play()),
          onSkip: (seconds) => unawaited(_skip(seconds)),
          onSeek: (at) => unawaited(_player.seek(at)),
        ),
      ],
    );
  }
}

/// A line's time; tapping it plays the song from that line.
class _TimePill extends StatelessWidget {
  const _TimePill({required this.time, this.onTap});

  final Duration time;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    return Tooltip(
      message: l10n.editorPlayLine,
      child: Material(
        color: colors.line,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: ZemaSpacing.minTap),
            padding: const EdgeInsets.fromLTRB(10, 0, 14, 0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.play_arrow, size: 20, color: colors.text),
                const SizedBox(width: 4),
                Text(
                  formatSyncTime(time),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: colors.text,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A wide arrow button.
class _BigButton extends StatelessWidget {
  const _BigButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.filled,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final colors = context.zemaColors;
    return Tooltip(
      message: label,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: filled ? colors.primary : colors.line,
          foregroundColor: filled ? colors.onPrimary : colors.text,
          minimumSize: const Size.fromHeight(64),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ZemaRadius.medium),
          ),
        ),
        child: Icon(icon, size: 40, semanticLabel: label),
      ),
    );
  }
}

/// A square button that acts once when tapped and keeps acting while held.
class _Nudge extends StatefulWidget {
  const _Nudge({required this.icon, required this.label, required this.onStep});

  final IconData icon;
  final String label;
  final VoidCallback onStep;

  @override
  State<_Nudge> createState() => _NudgeState();
}

class _NudgeState extends State<_Nudge> {
  Timer? _timer;

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.zemaColors;
    return GestureDetector(
      onLongPressStart: (_) => _timer = Timer.periodic(
        const Duration(milliseconds: 150),
        (_) => widget.onStep(),
      ),
      onLongPressEnd: (_) => _stop(),
      onLongPressCancel: _stop,
      child: Semantics(
        label: widget.label,
        child: IconButton(
          onPressed: widget.onStep,
          style: IconButton.styleFrom(
            backgroundColor: colors.line,
            foregroundColor: colors.text,
            fixedSize: const Size.square(ZemaSpacing.minTap),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(ZemaRadius.medium),
            ),
          ),
          icon: Icon(widget.icon, size: 24),
        ),
      ),
    );
  }
}

/// Play/pause, back and forward 5 s, and where the song is.
class _PlayerStrip extends StatelessWidget {
  const _PlayerStrip({
    required this.position,
    required this.duration,
    required this.playing,
    required this.ready,
    required this.onPlayPause,
    required this.onSkip,
    required this.onSeek,
  });

  final Duration position;
  final Duration? duration;
  final bool playing;
  final bool ready;
  final VoidCallback onPlayPause;
  final ValueChanged<int> onSkip;
  final ValueChanged<Duration> onSeek;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    final total = duration;
    final max = total == null || total == Duration.zero
        ? 1.0
        : total.inMilliseconds.toDouble();
    return Container(
      color: colors.surface,
      padding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
      child: Row(
        children: [
          IconButton(
            tooltip: playing ? l10n.playerPause : l10n.playerPlay,
            onPressed: ready ? onPlayPause : null,
            icon: Icon(playing ? Icons.pause : Icons.play_arrow, size: 32),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                activeTrackColor: colors.primary,
                inactiveTrackColor: colors.line,
                thumbColor: colors.primary,
                overlayShape: SliderComponentShape.noOverlay,
              ),
              child: Slider(
                value: position.inMilliseconds.toDouble().clamp(0, max),
                max: max,
                onChanged: ready && total != null
                    ? (v) => onSeek(Duration(milliseconds: v.round()))
                    : null,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatDurationText(position),
            style: textTheme.labelLarge?.copyWith(
              color: colors.muted,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          IconButton(
            tooltip: l10n.contributeSyncBack5,
            onPressed: ready ? () => onSkip(-5) : null,
            icon: const Icon(Icons.replay_5),
          ),
          IconButton(
            tooltip: l10n.contributeSyncForward5,
            onPressed: ready ? () => onSkip(5) : null,
            icon: const Icon(Icons.forward_5),
          ),
        ],
      ),
    );
  }
}

/// The translation page: the language to translate into (tap to change)
/// and how far it is, then each written line once, the line small and its
/// translation large under it, saved as it is typed.
class _TranslatePane extends ConsumerStatefulWidget {
  const _TranslatePane({
    super.key,
    required this.draft,
    required this.onChanged,
    required this.onLanguage,
  });

  final ContributionDraft draft;

  /// A line's text and its new translation.
  final void Function(String text, String translation) onChanged;
  final VoidCallback onLanguage;

  @override
  ConsumerState<_TranslatePane> createState() => _TranslatePaneState();
}

class _TranslatePaneState extends ConsumerState<_TranslatePane> {
  late final _lines = writtenLineTexts(widget.draft.song);
  late final _boxes = [
    for (final text in _lines)
      TextEditingController(text: widget.draft.translation?.of(text)),
  ];

  @override
  void dispose() {
    for (final box in _boxes) {
      box.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    final language = languageLabel(
      widget.draft.translation?.language ?? 'en',
      ref.watch(translationLanguagesProvider),
    );
    final done = [
      for (final box in _boxes)
        if (box.text.trim().isNotEmpty) box,
    ].length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        Semantics(
          button: true,
          child: InkWell(
            onTap: widget.onLanguage,
            borderRadius: BorderRadius.circular(ZemaRadius.medium),
            child: Ink(
              padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
              decoration: BoxDecoration(
                border: Border.all(color: colors.line),
                borderRadius: BorderRadius.circular(ZemaRadius.medium),
              ),
              child: Row(
                children: [
                  Icon(Icons.translate, color: colors.muted),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.translateInto,
                          style: textTheme.labelMedium?.copyWith(
                            color: colors.muted,
                          ),
                        ),
                        Text(
                          language,
                          style: textTheme.titleMedium?.copyWith(
                            color: colors.text,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.expand_more, color: colors.text),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 10, 4, 4),
          child: Text(
            l10n.translateProgress(done, _lines.length),
            style: textTheme.bodySmall?.copyWith(color: colors.muted),
          ),
        ),
        for (final (i, text) in _lines.indexed) ...[
          if (i > 0) Divider(height: 1, color: colors.line),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 18, 4, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text,
                  style: textTheme.bodyLarge?.copyWith(color: colors.muted),
                ),
                TextField(
                  controller: _boxes[i],
                  onChanged: (value) {
                    widget.onChanged(text, value);
                    setState(() {});
                  },
                  minLines: 1,
                  maxLines: null,
                  maxLength: maxLineLength,
                  buildCounter: (
                    _, {
                    required currentLength,
                    required isFocused,
                    maxLength,
                  }) => null,
                  textInputAction: i == _lines.length - 1
                      ? TextInputAction.done
                      : TextInputAction.next,
                  style: textTheme.titleLarge?.copyWith(
                    color: colors.text,
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: InputDecoration(
                    hintText: l10n.translateLineHint,
                    hintStyle: textTheme.titleLarge?.copyWith(
                      color: colors.faint,
                      fontWeight: FontWeight.w400,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
