import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/theme/zema_colors.dart';
import '../../../app/theme/zema_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../lyrics/application/translation_languages.dart';

/// The translation page: the language to translate into (tap to change)
/// and how far it is, then each written line once, the line small and its
/// translation large under it, saved as it is typed.
class EditorTranslatePane extends ConsumerStatefulWidget {
  const EditorTranslatePane({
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
  ConsumerState<EditorTranslatePane> createState() => _TranslatePaneState();
}

class _TranslatePaneState extends ConsumerState<EditorTranslatePane> {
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
