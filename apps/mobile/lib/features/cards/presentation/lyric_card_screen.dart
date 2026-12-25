import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;

import '../../../app/not_found_screen.dart';
import '../../../app/theme/zema_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../catalog/application/song_link.dart';
import '../../clips/application/clip_controller.dart';
import '../../clips/application/clip_look.dart' show decodeClipCover;
import '../../lyrics/application/lyrics_links.dart';
import '../../lyrics/presentation/lyrics_view.dart';
import '../application/lyric_card.dart';
import 'lyric_card_options.dart';
import 'lyric_card_view.dart';

final _log = Logger('cards');

/// Share lyrics card: pick up to [maxCardLines] lines of the catalog song
/// [songId], or of the lyrics shown for track [trackId], a background and how
/// the text looks, then Share (with the song's link, if it has one) or Save.
class LyricCardScreen extends ConsumerWidget {
  const LyricCardScreen({super.key, this.songId, this.trackId});

  final String? songId;
  final int? trackId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<CardSong?> card;
    if (songId case final id?) {
      card = ref
          .watch(songProvider(id))
          .whenData(
            (song) => song == null
                ? null
                : (
                    song: song,
                    title: song.title,
                    artist: song.artist,
                    linkId: song.id,
                  ),
          );
    } else if (trackId case final id?) {
      card = ref.watch(trackCardProvider(id));
    } else {
      return const NotFoundScreen();
    }
    return switch (card) {
      AsyncValue(value: final card?) => _Editor(card: card),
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
  const _Editor({required this.card});

  final CardSong card;

  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  final _picture = GlobalKey();
  late var _chosen = {
    for (var i = 0; i < 2 && i < cardLines(widget.card.song).length; i++) i,
  };
  var _look = const CardLook();

  /// The last photo picked, kept while a colour is tried instead.
  PhotoBackground? _photo;
  var _busy = false;

  @override
  void dispose() {
    _photo?.photo.dispose();
    super.dispose();
  }

  void _setLook(CardLook look) => setState(() {
    _look = look;
    if (look.background case final PhotoBackground photo) _photo = photo;
  });

  Future<void> _pickPhoto() async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).cardPhotoFailed;
    ui.Image? image;
    try {
      final path = await ref.read(clipPicturePickerProvider)();
      if (path == null) return;
      image = await decodeClipCover(
        await File(path).readAsBytes(),
        width: 1440,
      );
    } on Exception catch (e, s) {
      _log.warning('Could not use a photo', e, s);
    }
    if (image == null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failed)));
      return;
    }
    if (!mounted) {
      image.dispose();
      return;
    }
    final old = _photo?.photo;
    _setLook(_look.copyWith(background: PhotoBackground(image)));
    // The old one is still drawn until the next frame.
    if (old != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
  }

  void _drag(DragUpdateDetails details, Size shown) {
    final background = _look.background;
    if (background is! PhotoBackground || _busy) return;
    final scale = _look.shape.width / shown.width;
    _setLook(
      _look.copyWith(
        background: background.moved(
          details.delta * scale,
          Size(_look.shape.width, _look.shape.height),
        ),
      ),
    );
  }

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
    final (:song, :title, :artist, :linkId) = widget.card;
    final link = linkId == null
        ? null
        : ref.watch(songLinkTextProvider(linkId));
    final encoder = ref.watch(clipEncoderProvider);
    final lines = cardLines(song);
    final chosen = _chosen.toList()..sort();
    final name = artist == null ? title : '$title – $artist';
    final ready = chosen.isNotEmpty && !_busy;

    final card = LyricCardView(
      lines: [for (final i in chosen) lines[i]],
      title: title,
      artist: artist,
      songId: link == null ? null : linkId,
      look: _look,
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.songShareCard)),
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
                        aspectRatio: _look.shape.width / _look.shape.height,
                        child: LayoutBuilder(
                          builder: (context, box) => GestureDetector(
                            onPanUpdate: _look.background is PhotoBackground
                                ? (d) => _drag(d, box.biggest)
                                : null,
                            child: FittedBox(
                              child: RepaintBoundary(
                                key: _picture,
                                child: card,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 6,
              child: LyricCardOptions(
                look: _look,
                photo: _photo,
                lines: lines,
                chosen: _chosen,
                address: LyricCardView.addressOf(card.songId),
                onLook: _setLook,
                onPickPhoto: () => unawaited(_pickPhoto()),
                onLine: (i) =>
                    setState(() => _chosen = toggleCardLine(_chosen, i)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
