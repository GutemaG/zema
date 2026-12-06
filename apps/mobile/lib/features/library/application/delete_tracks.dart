import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zema_core/zema_core.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../player/application/player_providers.dart';
import '../data/music_file_tags.dart';
import 'library_providers.dart';

/// Deletes [tracks]' files from the phone, from [host] (which must be
/// mounted): the user confirms here, then Android asks too. Deleted songs
/// leave the library and the queue. Only a failure shows a message.
/// Returns whether they were deleted.
Future<bool> deleteTracks(BuildContext host, List<Track> tracks) async {
  if (tracks.isEmpty) return false;
  final l10n = AppLocalizations.of(host);
  final messenger = ScaffoldMessenger.of(host);
  final container = ProviderScope.containerOf(host, listen: false);
  final confirmed = await showDialog<bool>(
    context: host,
    builder: (dialog) => AlertDialog(
      title: Text(l10n.songDeleteTitle),
      content: Text(
        tracks.length == 1
            ? l10n.songDeleteMessage(tracks.single.title)
            : l10n.songDeleteManyMessage(tracks.length),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(false),
          child: Text(l10n.actionCancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(true),
          child: Text(l10n.songDelete),
        ),
      ],
    ),
  );
  if (confirmed != true) return false;
  final outcome = await container.read(musicFileTagsProvider).delete(tracks);
  switch (outcome) {
    case FileDelete.deleted:
      final ids = [for (final t in tracks) t.id];
      await container.read(libraryRepositoryProvider).removeDeleted(ids);
      await container.read(playerControllerProvider).dropTracks(ids.toSet());
      return true;
    case FileDelete.denied:
      return false;
    case FileDelete.failed:
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.songDeleteFailed)));
      return false;
  }
}
