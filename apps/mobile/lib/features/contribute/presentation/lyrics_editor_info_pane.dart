import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/theme/zema_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../library/data/music_file_tags.dart';
import '../../library/presentation/widgets/music_file_section.dart';

/// The Info tab: the song's title, its title in Latin letters, artist,
/// album, genre and year, filled in from the draft and saved as they are
/// typed. For a song on this phone, its music file can be updated too.
class EditorInfoPane extends StatefulWidget {
  const EditorInfoPane({
    super.key,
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
  State<EditorInfoPane> createState() => _InfoPaneState();
}

class _InfoPaneState extends State<EditorInfoPane> {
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
