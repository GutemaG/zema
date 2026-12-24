import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/theme/zema_colors.dart';
import '../../../app/theme/zema_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../app/lyrics_prefs.dart';
import '../application/track_lyrics.dart';
import '../application/translation_languages.dart';
import '../application/translations.dart';

/// What the language picker returns: the chosen [code], null for Off, or
/// [add] when the user chose to translate into another language.
typedef LanguageChoice = ({String? code, bool add});

/// Opens the translation language picker on [context]: the suggested
/// languages, then every language, with a search box; [current] is marked.
/// [progress] shows beside a language how much of it is done ("3/6").
/// Returns null when dismissed.
Future<LanguageChoice?> showTranslationLanguageSheet(
  BuildContext context, {
  String? current,
  Map<String, String> progress = const {},
}) => showModalBottomSheet<LanguageChoice>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: 0.75,
    maxChildSize: 0.95,
    builder: (_, scroll) =>
        _LanguageList(scroll: scroll, current: current, progress: progress),
  ),
);

/// Opens the translation choice for [lyrics]: Off, the song's own languages,
/// and with [onTranslate] translating it into another.
Future<void> showLyricsTranslationSheet(
  BuildContext context,
  WidgetRef ref,
  TrackLyrics lyrics, {
  VoidCallback? onTranslate,
}) async {
  // Read up front: the player can close while the sheet is open.
  final display = ref.read(lyricsDisplayProvider.notifier);
  final choice = await showModalBottomSheet<LanguageChoice>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) =>
        _SongLanguages(songId: lyrics.song.id, canAdd: onTranslate != null),
  );
  if (choice == null || !context.mounted) return;
  if (choice.add) {
    onTranslate?.call();
    return;
  }
  await display.setTranslationLanguage(choice.code);
}

/// A song's own languages: Off, each translation, and Translate into
/// another language. Follows them as they load.
class _SongLanguages extends ConsumerWidget {
  const _SongLanguages({required this.songId, required this.canAdd});

  final String songId;
  final bool canAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    final known = ref.watch(translationLanguagesProvider);
    final languages = songId.isEmpty
        ? const <String>[]
        : ref.watch(songTranslationLanguagesProvider(songId));
    final chosen = ref.watch(lyricsDisplayProvider).translationLanguage;
    final current = languages.contains(chosen) ? chosen : null;
    Widget choice(String label, String? code, {String? subtitle}) {
      final selected = code == current;
      return ListTile(
        title: Text(label),
        subtitle: subtitle == null || subtitle == label ? null : Text(subtitle),
        trailing: selected ? Icon(Icons.check, color: colors.primary) : null,
        selected: selected,
        onTap: () => Navigator.of(context).pop((code: code, add: false)),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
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
              child: Text(
                l10n.lyricsTranslation,
                style: textTheme.titleLarge?.copyWith(color: colors.text),
              ),
            ),
            choice(l10n.lyricsTranslationOff, null),
            for (final code in languages)
              choice(
                languageLabel(code, known),
                code,
                subtitle: languageIn(known, code)?.english,
              ),
            if (languages.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ZemaSpacing.screenSide,
                  vertical: 8,
                ),
                child: Text(
                  l10n.lyricsTranslationNoneYet,
                  style: textTheme.bodyMedium?.copyWith(color: colors.muted),
                ),
              ),
            if (canAdd)
              ListTile(
                leading: Icon(Icons.add, color: colors.text),
                title: Text(l10n.lyricsTranslateAnother),
                onTap: () => Navigator.of(context).pop((code: null, add: true)),
              ),
          ],
        ),
      ),
    );
  }
}

class _LanguageList extends ConsumerStatefulWidget {
  const _LanguageList({
    required this.scroll,
    required this.current,
    required this.progress,
  });

  final ScrollController scroll;
  final String? current;
  final Map<String, String> progress;

  @override
  ConsumerState<_LanguageList> createState() => _LanguageListState();
}

class _LanguageListState extends ConsumerState<_LanguageList> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    final searching = _query.trim().isNotEmpty;
    final languages = ref.watch(translationLanguagesProvider);
    final found = searchLanguages(languages, _query);
    final started = [
      for (final code in widget.progress.keys) ?languageIn(languages, code),
    ];
    final suggested = [
      for (final code in suggestedLanguageCodes)
        if (!widget.progress.containsKey(code)) ?languageIn(languages, code),
    ];
    final rest = [
      for (final l in languages)
        if (!suggestedLanguageCodes.contains(l.code) &&
            !widget.progress.containsKey(l.code))
          l,
    ];

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(
        ZemaSpacing.screenSide,
        16,
        ZemaSpacing.screenSide,
        4,
      ),
      child: Text(
        text,
        style: textTheme.labelLarge?.copyWith(color: colors.muted),
      ),
    );

    Widget choice(String label, String? code, {String? subtitle}) {
      final selected = code == widget.current;
      final done = widget.progress[code];
      return ListTile(
        title: Text(label),
        subtitle: subtitle == null || subtitle == label ? null : Text(subtitle),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (done != null)
              Text(
                done,
                style: textTheme.bodySmall?.copyWith(color: colors.muted),
              ),
            if (selected) ...[
              const SizedBox(width: 8),
              Icon(Icons.check, color: colors.primary),
            ],
          ],
        ),
        selected: selected,
        onTap: () => Navigator.of(context).pop((code: code, add: false)),
      );
    }

    Widget language(TranslationLanguage l) =>
        choice(l.native, l.code, subtitle: l.english);

    return ListView(
      controller: widget.scroll,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            ZemaSpacing.screenSide,
            0,
            ZemaSpacing.screenSide,
            8,
          ),
          child: Text(
            l10n.translateLanguageTitle,
            style: textTheme.titleLarge?.copyWith(color: colors.text),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ZemaSpacing.screenSide,
          ),
          child: TextField(
            onChanged: (q) => setState(() => _query = q),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: l10n.translateLanguageSearch,
            ),
          ),
        ),
        if (searching) ...[
          if (found.isEmpty)
            Padding(
              padding: const EdgeInsets.all(ZemaSpacing.screenSide),
              child: Text(
                l10n.translateLanguageNoMatch,
                style: textTheme.bodyMedium?.copyWith(color: colors.muted),
              ),
            ),
          for (final l in found) language(l),
        ] else ...[
          if (started.isNotEmpty) ...[
            heading(l10n.translateLanguageStarted),
            for (final l in started) language(l),
          ],
          heading(l10n.translateLanguageSuggested),
          for (final l in suggested) language(l),
          heading(l10n.translateLanguageAll),
          for (final l in rest) language(l),
        ],
      ],
    );
  }
}
