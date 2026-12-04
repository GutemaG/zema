import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zema_core/zema_core.dart';

import '../../../../app/theme/zema_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/music_file_tags.dart';

/// A tag this section edits itself; the page around it edits the rest.
enum FileTagField { albumArtist, year, genre, track, disc }

/// Optionally writing a song's details into its music file: the [fields] the
/// page doesn't have, filled in from the file, and Save to the music file,
/// which writes them with the page's own ([fromPage]). Hidden where music
/// files can't be changed.
class MusicFileSection extends ConsumerStatefulWidget {
  const MusicFileSection({
    super.key,
    required this.track,
    required this.fields,
    required this.fromPage,
    this.onRead,
  });

  final Track track;
  final List<FileTagField> fields;

  /// The tags the page edits, as they are now.
  final FileTags Function() fromPage;

  /// The file's tags, once read: the page can fill in its empty fields.
  final ValueChanged<FileTags>? onRead;

  @override
  ConsumerState<MusicFileSection> createState() => _MusicFileSectionState();
}

class _MusicFileSectionState extends ConsumerState<MusicFileSection> {
  final _fields = {
    for (final field in FileTagField.values) field: TextEditingController(),
  };
  FileTags? _file;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    unawaited(_read());
  }

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _read() async {
    final tags = await ref.read(musicFileTagsProvider).read(widget.track);
    if (!mounted || tags == null) return;
    _file = tags;
    for (final MapEntry(key: field, value: controller) in _fields.entries) {
      if (controller.text.isEmpty) {
        controller.text = _valueOf(tags, field) ?? '';
      }
    }
    widget.onRead?.call(tags);
  }

  static String? _valueOf(FileTags tags, FileTagField field) => switch (field) {
    FileTagField.albumArtist => tags.albumArtist,
    FileTagField.year => tags.year,
    FileTagField.genre => tags.genre,
    FileTagField.track => tags.track,
    FileTagField.disc => tags.disc,
  };

  /// What this section's field [field] writes: its text, an empty string to
  /// remove a tag the file has, or null to leave it.
  String? _written(FileTagField field) {
    if (!widget.fields.contains(field)) return null;
    final text = _fields[field]!.text.trim();
    if (text.isNotEmpty) return text;
    return _file == null || _valueOf(_file!, field) == null ? null : '';
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final tags = widget.fromPage().merge(
      FileTags(
        albumArtist: _written(FileTagField.albumArtist),
        year: _written(FileTagField.year),
        genre: _written(FileTagField.genre),
        track: _written(FileTagField.track),
        disc: _written(FileTagField.disc),
      ),
    );
    setState(() => _saving = true);
    final outcome = await ref
        .read(musicFileTagsProvider)
        .write(widget.track, tags);
    if (!mounted) return;
    setState(() => _saving = false);
    if (outcome == FileTagsWrite.saved) {
      _file = (_file ?? const FileTags()).merge(tags);
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(switch (outcome) {
            FileTagsWrite.saved => l10n.fileTagsSaved,
            FileTagsWrite.denied => l10n.fileTagsDenied,
            FileTagsWrite.failed => l10n.fileTagsFailed,
          }),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(musicFileTagsProvider).supported) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;

    Widget field(FileTagField field) {
      final numeric = switch (field) {
        FileTagField.year || FileTagField.track || FileTagField.disc => true,
        _ => false,
      };
      return TextField(
        controller: _fields[field],
        keyboardType: numeric ? TextInputType.number : TextInputType.text,
        inputFormatters: numeric
            ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9/]'))]
            : null,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: switch (field) {
            FileTagField.albumArtist => l10n.fileTagsAlbumArtist,
            FileTagField.year => l10n.fileTagsYear,
            FileTagField.genre => l10n.fileTagsGenre,
            FileTagField.track => l10n.fileTagsTrack,
            FileTagField.disc => l10n.fileTagsDisc,
          },
        ),
      );
    }

    final numbers = [
      for (final f in [FileTagField.track, FileTagField.disc])
        if (widget.fields.contains(f)) f,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Text(
          l10n.fileTagsTitle,
          style: textTheme.titleMedium?.copyWith(
            color: colors.text,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.fileTagsNote,
          style: textTheme.bodyMedium?.copyWith(color: colors.muted),
        ),
        for (final f in widget.fields)
          if (!numbers.contains(f))
            Padding(padding: const EdgeInsets.only(top: 12), child: field(f)),
        if (numbers.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              children: [
                for (final f in numbers) ...[
                  if (f != numbers.first) const SizedBox(width: 16),
                  Expanded(child: field(f)),
                ],
              ],
            ),
          ),
        const SizedBox(height: 16),
        FilledButton.tonalIcon(
          onPressed: _saving ? null : () => unawaited(_save()),
          icon: _saving
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.save_alt),
          label: Text(l10n.fileTagsSave),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: const StadiumBorder(),
          ),
        ),
      ],
    );
  }
}
