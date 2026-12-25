import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;
import 'package:zema_core/zema_core.dart';

import '../../../app/not_found_screen.dart';
import '../../../app/theme/zema_colors.dart';
import '../../../app/theme/zema_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../catalog/application/song_link.dart';
import '../../clips/application/clip_controller.dart';
import '../../lyrics/application/lyrics_links.dart';
import '../../lyrics/presentation/lyrics_view.dart';
import '../application/card_background.dart';
import '../application/lyric_card.dart';
import 'lyric_card_view.dart';

final _log = Logger('cards');

/// Share as picture: pick up to [maxCardLines] lines of the song, a shape and
/// a background, then Share (with the song's link) or Save.
class LyricCardScreen extends ConsumerWidget {
  const LyricCardScreen({super.key, required this.songId});

  final String? songId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = songId;
    if (id == null) return const NotFoundScreen();
    return switch (ref.watch(songProvider(id))) {
      AsyncValue(value: final song?) => _Editor(song: song),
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

class _Editor extends ConsumerStatefulWidget {
  const _Editor({required this.song});

  final Song song;

  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  final _picture = GlobalKey();
  late final _season = isGennaSeason(ref.read(cardTodayProvider));
  late var _greeting = _season;
  late var _chosen = {
    for (var i = 0; i < 2 && i < cardLines(widget.song).length; i++) i,
  };
  var _shape = CardShape.square;
  var _background = CardBackground.values.first;
  var _busy = false;

  /// The card as a PNG file, in the folder shared files are read from.
  Future<File> _render() async {
    final boundary =
        _picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 3);
    final ByteData? bytes;
    try {
      bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    } finally {
      image.dispose();
    }
    final root = await ref.read(clipFolderProvider.future);
    final folder = Directory(p.join(root.path, 'card'));
    if (folder.existsSync()) folder.deleteSync(recursive: true);
    folder.createSync(recursive: true);
    // A new name each time: some apps keep showing an earlier picture.
    final name = 'zema-${DateTime.now().millisecondsSinceEpoch}.png';
    return File(p.join(folder.path, name))
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  }

  Future<void> _run(
    Future<bool> Function(File picture) action, {
    required String failed,
    String? done,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    var ok = false;
    try {
      ok = await action(await _render());
    } on Exception catch (e, s) {
      _log.warning('Could not make a card', e, s);
    }
    if (mounted) setState(() => _busy = false);
    final message = ok ? done : failed;
    if (message == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final song = widget.song;
    final link = ref.watch(songLinkTextProvider(song.id));
    final encoder = ref.watch(clipEncoderProvider);
    final lines = cardLines(song);
    final chosen = _chosen.toList()..sort();
    final artist = song.artist;
    final name = artist == null ? song.title : '${song.title} – $artist';
    final ready = chosen.isNotEmpty && !_busy;

    final card = LyricCardView(
      lines: [for (final i in chosen) lines[i]],
      title: song.title,
      artist: artist,
      songId: link == null ? null : song.id,
      greeting: _season && _greeting ? l10n.cardGennaGreeting : null,
      background: _background,
      shape: _shape,
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.songSharePicture)),
      // A bottom bar, so messages show above the buttons, not on them.
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            ZemaSpacing.screenSide,
            8,
            ZemaSpacing.screenSide,
            12,
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.download_outlined),
                  label: Text(l10n.clipSave),
                  onPressed: !ready
                      ? null
                      : () => unawaited(
                          _run(
                            (picture) => encoder.saveToGallery(
                              picture.path,
                              name: name.replaceAll(
                                RegExp(r'[\\/:*?"<>|]'),
                                '_',
                              ),
                            ),
                            done: l10n.cardSaved,
                            failed: l10n.cardSaveFailed,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  icon: const Icon(Icons.share_outlined),
                  label: Text(l10n.clipShare),
                  onPressed: !ready
                      ? null
                      : () => unawaited(
                          _run(
                            (picture) =>
                                encoder.share(picture.path, text: link ?? name),
                            failed: l10n.clipShareFailed,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ZemaSpacing.screenSide,
                  vertical: 8,
                ),
                child: Center(
                  child: Semantics(
                    image: true,
                    label: l10n.cardPreview,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AspectRatio(
                        aspectRatio: _shape.width / _shape.height,
                        child: FittedBox(
                          child: RepaintBoundary(key: _picture, child: card),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(flex: 6, child: _options(l10n, lines, chosen)),
          ],
        ),
      ),
    );
  }

  Widget _options(AppLocalizations l10n, List<String> lines, List<int> chosen) {
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    const side = EdgeInsets.symmetric(horizontal: ZemaSpacing.screenSide);
    return ListView(
      padding: const EdgeInsets.only(bottom: 8),
      children: [
        SizedBox(
          height: 64,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: side,
            itemCount: CardBackground.values.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              final background = CardBackground.values[i];
              final selected = background == _background;
              return Semantics(
                button: true,
                selected: selected,
                label: l10n.cardBackgroundNumber(i + 1),
                child: GestureDetector(
                  onTap: () => setState(() => _background = background),
                  child: Container(
                    width: 64,
                    foregroundDecoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected ? colors.primaryText : colors.line,
                        width: selected ? 3 : 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CustomPaint(
                        painter: CardBackgroundPainter(background),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: side.copyWith(top: 12),
          child: Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: Text(l10n.cardShapeSquare),
                selected: _shape == CardShape.square,
                onSelected: (_) => setState(() => _shape = CardShape.square),
              ),
              ChoiceChip(
                label: Text(l10n.cardShapeTall),
                selected: _shape == CardShape.tall,
                onSelected: (_) => setState(() => _shape = CardShape.tall),
              ),
              if (_season)
                FilterChip(
                  label: Text(l10n.cardGennaGreeting),
                  selected: _greeting,
                  onSelected: (on) => setState(() => _greeting = on),
                ),
            ],
          ),
        ),
        Padding(
          padding: side.copyWith(top: 12, bottom: 4),
          child: Semantics(
            header: true,
            child: Text(
              l10n.cardLinesHeading(maxCardLines),
              style: textTheme.titleSmall?.copyWith(color: colors.muted),
            ),
          ),
        ),
        for (final (i, line) in lines.indexed)
          CheckboxListTile(
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
            value: chosen.contains(i),
            onChanged: chosen.length >= maxCardLines && !chosen.contains(i)
                ? null
                : (_) => setState(() => _chosen = toggleCardLine(_chosen, i)),
            title: Text(
              line,
              style: textTheme.bodyLarge?.copyWith(color: colors.text),
            ),
          ),
      ],
    );
  }
}
