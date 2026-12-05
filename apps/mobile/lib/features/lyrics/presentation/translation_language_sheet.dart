import 'package:flutter/material.dart';

import '../../../app/theme/zema_colors.dart';
import '../../../app/theme/zema_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/translation_languages.dart';

/// What the language picker returns: the chosen [code], or null for Off.
typedef LanguageChoice = ({String? code});

/// Opens the translation language picker on [context]: the suggested
/// languages, then every language, with a search box; with [allowOff],
/// Off first. [current] is marked. Returns null when dismissed.
Future<LanguageChoice?> showTranslationLanguageSheet(
  BuildContext context, {
  String? current,
  bool allowOff = false,
}) => showModalBottomSheet<LanguageChoice>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (sheet) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: 0.75,
    maxChildSize: 0.95,
    builder: (_, scroll) =>
        _LanguageList(scroll: scroll, current: current, allowOff: allowOff),
  ),
);

class _LanguageList extends StatefulWidget {
  const _LanguageList({
    required this.scroll,
    required this.current,
    required this.allowOff,
  });

  final ScrollController scroll;
  final String? current;
  final bool allowOff;

  @override
  State<_LanguageList> createState() => _LanguageListState();
}

class _LanguageListState extends State<_LanguageList> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    final searching = _query.trim().isNotEmpty;
    final found = searchLanguages(_query);
    final suggested = [
      for (final code in suggestedLanguageCodes) translationLanguage(code)!,
    ];
    final rest = [
      for (final l in translationLanguages)
        if (!suggestedLanguageCodes.contains(l.code)) l,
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
      return ListTile(
        title: Text(label),
        subtitle: subtitle == null || subtitle == label ? null : Text(subtitle),
        trailing: selected ? Icon(Icons.check, color: colors.primary) : null,
        selected: selected,
        onTap: () => Navigator.of(context).pop((code: code)),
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
          if (widget.allowOff) choice(l10n.lyricsTranslationOff, null),
          heading(l10n.translateLanguageSuggested),
          for (final l in suggested) language(l),
          heading(l10n.translateLanguageAll),
          for (final l in rest) language(l),
        ],
      ],
    );
  }
}
