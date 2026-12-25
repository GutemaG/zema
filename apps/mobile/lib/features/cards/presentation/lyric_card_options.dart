import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme/clip_colors.dart';
import '../../../app/theme/zema_colors.dart';
import '../../../app/theme/zema_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/lyric_card.dart';

/// The card editor's choices: which lines, on what background, and how the
/// text looks.
class LyricCardOptions extends StatelessWidget {
  const LyricCardOptions({
    super.key,
    required this.look,
    required this.photo,
    required this.lines,
    required this.chosen,
    required this.address,
    required this.onLook,
    required this.onPickPhoto,
    required this.onLine,
  });

  final CardLook look;

  /// The last photo picked, also while a colour is used.
  final PhotoBackground? photo;
  final List<String> lines;
  final Set<int> chosen;

  /// The song's address on the card, which can be hidden; null for none.
  final String? address;
  final ValueChanged<CardLook> onLook;
  final VoidCallback onPickPhoto;
  final ValueChanged<int> onLine;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(text: l10n.clipLines),
              Tab(text: l10n.clipBackground),
              Tab(text: l10n.clipText),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [_lines(context), _background(context), _text(context)],
            ),
          ),
        ],
      ),
    );
  }

  static const _padding = EdgeInsets.fromLTRB(
    ZemaSpacing.screenSide,
    12,
    ZemaSpacing.screenSide,
    12,
  );

  Widget _heading(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 4),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleSmall),
    ),
  );

  Widget _lines(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      key: const PageStorageKey('card-lines'),
      padding: const EdgeInsets.symmetric(vertical: 12),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ZemaSpacing.screenSide,
          ),
          child: Text(
            l10n.cardLinesHeading(maxCardLines),
            style: textTheme.bodyMedium?.copyWith(color: colors.muted),
          ),
        ),
        for (final (i, line) in lines.indexed)
          CheckboxListTile(
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
            value: chosen.contains(i),
            onChanged: chosen.length >= maxCardLines && !chosen.contains(i)
                ? null
                : (_) => onLine(i),
            title: Text(
              line,
              style: textTheme.bodyLarge?.copyWith(color: colors.text),
            ),
          ),
      ],
    );
  }

  Widget _background(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    final background = look.background;
    final style = background is MixedBackground
        ? background.style
        : ClipGradientStyle.blend;
    void use(CardBackground next) => onLook(look.copyWith(background: next));

    return ListView(
      key: const PageStorageKey('card-background'),
      padding: _padding,
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final (shape, label) in [
              (CardShape.square, l10n.cardShapeSquare),
              (CardShape.tall, l10n.cardShapeTall),
            ])
              ChoiceChip(
                label: Text(label),
                selected: look.shape == shape,
                onSelected: (_) => onLook(look.copyWith(shape: shape)),
              ),
          ],
        ),
        _heading(context, l10n.clipBackgroundPhoto),
        Row(
          children: [
            if (photo case final photo?) ...[
              _Swatch(
                background: photo,
                label: l10n.clipPicturePhoto,
                selected: background is PhotoBackground,
                onTap: () => use(photo),
              ),
              const SizedBox(width: 12),
            ],
            Flexible(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: Text(l10n.clipPictureChoose),
                onPressed: onPickPhoto,
              ),
            ),
          ],
        ),
        if (background is PhotoBackground) ...[
          const SizedBox(height: 8),
          Text(
            l10n.cardMovePhoto,
            style: textTheme.bodySmall?.copyWith(color: colors.muted),
          ),
          _heading(context, l10n.clipDim),
          Slider(
            max: PhotoBackground.maxDim,
            value: background.dim,
            semanticFormatterCallback: (v) =>
                l10n.clipDimPercent((v * 100).round()),
            onChanged: (v) => use(background.copyWith(dim: v)),
          ),
        ],
        _heading(context, l10n.clipBackgroundMixed),
        Wrap(
          spacing: 8,
          children: [
            for (final (value, label) in [
              (ClipGradientStyle.blend, l10n.clipMixBlend),
              (ClipGradientStyle.glow, l10n.clipMixGlow),
              (ClipGradientStyle.waves, l10n.clipMixWaves),
            ])
              ChoiceChip(
                label: Text(label),
                selected: background is MixedBackground && style == value,
                onSelected: (_) => use(
                  MixedBackground(
                    background is MixedBackground ? background.mix : 0,
                    value,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (var i = 0; i < clipMixedColors.length; i++)
              _Swatch(
                background: MixedBackground(i, style),
                label: l10n.clipColorNumber(i + 1),
                selected: background == MixedBackground(i, style),
                onTap: () => use(MixedBackground(i, style)),
              ),
          ],
        ),
        _heading(context, l10n.clipBackgroundColor),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (var i = 0; i < clipPlainColors.length; i++)
              _Swatch(
                background: PlainBackground(i),
                label: l10n.clipColorNumber(clipMixedColors.length + i + 1),
                selected: background == PlainBackground(i),
                onTap: () => use(PlainBackground(i)),
              ),
          ],
        ),
      ],
    );
  }

  Widget _text(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final own = look.ownText.trim();

    Future<void> edit() async {
      final value = await showDialog<String>(
        context: context,
        builder: (_) => _OwnText(initial: look.ownText),
      );
      if (value != null) onLook(look.copyWith(ownText: value.trim()));
    }

    return ListView(
      key: const PageStorageKey('card-text'),
      padding: _padding,
      children: [
        Text(l10n.cardTextSize, style: Theme.of(context).textTheme.titleSmall),
        Row(
          children: [
            const ExcludeSemantics(child: Icon(Icons.text_fields, size: 16)),
            Expanded(
              child: Slider(
                min: CardLook.minTextSize,
                max: CardLook.maxTextSize,
                value: look.textSizeFor(chosen.length),
                semanticFormatterCallback: (v) =>
                    '${l10n.cardTextSize} ${v.round()}',
                onChanged: (v) => onLook(look.copyWith(textSize: v)),
              ),
            ),
            const ExcludeSemantics(child: Icon(Icons.text_fields, size: 28)),
          ],
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final (centered, icon, label) in [
              (false, Icons.format_align_left, l10n.cardAlignLeft),
              (true, Icons.format_align_center, l10n.clipTextCenter),
            ])
              ChoiceChip(
                avatar: Icon(icon),
                showCheckmark: false,
                label: Text(label),
                selected: look.centered == centered,
                onSelected: (_) => onLook(look.copyWith(centered: centered)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 4,
          children: [
            for (final (i, color) in clipTextColors.indexed)
              Semantics(
                button: true,
                selected: i == look.textColor,
                label: l10n.clipTextColorNumber(i + 1),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => onLook(look.copyWith(textColor: i)),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: i == look.textColor
                              ? colors.primary
                              : colors.line,
                          width: i == look.textColor ? 3 : 1,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.cardOwnText),
          subtitle: Text(own.isEmpty ? l10n.cardOwnTextHint : own),
          trailing: const Icon(Icons.edit_outlined),
          onTap: () => unawaited(edit()),
        ),
        if (address case final address?)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.cardShowLink),
            subtitle: Text(address),
            value: look.showLink,
            onChanged: (v) => onLook(look.copyWith(showLink: v)),
          ),
      ],
    );
  }
}

/// A small drawing of [background] to choose it by.
class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.background,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final CardBackground background;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.zemaColors;
    final radius = BorderRadius.circular(ZemaRadius.small);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 64,
          height: 64,
          foregroundDecoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: selected ? colors.primary : colors.line,
              width: selected ? 3 : 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: CustomPaint(painter: CardBackgroundPainter(background)),
          ),
        ),
      ),
    );
  }
}

/// Asks for the user's own words; empty takes them off the card.
class _OwnText extends StatefulWidget {
  const _OwnText({required this.initial});

  final String initial;

  @override
  State<_OwnText> createState() => _OwnTextState();
}

class _OwnTextState extends State<_OwnText> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.cardOwnText),
      content: TextField(
        controller: _text,
        autofocus: true,
        minLines: 1,
        maxLines: 3,
        maxLength: 80,
        decoration: InputDecoration(
          hintText: l10n.cardOwnTextHint,
          hintMaxLines: 2,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _text.text),
          child: Text(l10n.actionSave),
        ),
      ],
    );
  }
}
