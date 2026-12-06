import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zema_core/zema_core.dart';

/// The tags inside a music file. Null means "not set" when read, and "leave
/// as it is" when written; an empty string removes the tag.
@immutable
class FileTags {
  const FileTags({
    this.title,
    this.artist,
    this.album,
    this.albumArtist,
    this.year,
    this.genre,
    this.track,
    this.disc,
  });

  factory FileTags.fromMap(Map<Object?, Object?> map) {
    String? at(String key) => switch (map[key]) {
      final String value when value.trim().isNotEmpty => value.trim(),
      _ => null,
    };
    return FileTags(
      title: at('title'),
      artist: at('artist'),
      album: at('album'),
      albumArtist: at('albumArtist'),
      year: at('year'),
      genre: at('genre'),
      track: at('track'),
      disc: at('disc'),
    );
  }

  final String? title;
  final String? artist;
  final String? album;
  final String? albumArtist;
  final String? year;
  final String? genre;
  final String? track;
  final String? disc;

  Map<String, String> toMap() => {
    'title': ?title,
    'artist': ?artist,
    'album': ?album,
    'albumArtist': ?albumArtist,
    'year': ?year,
    'genre': ?genre,
    'track': ?track,
    'disc': ?disc,
  };

  /// These tags, with [other]'s where it sets them.
  FileTags merge(FileTags other) => FileTags(
    title: other.title ?? title,
    artist: other.artist ?? artist,
    album: other.album ?? album,
    albumArtist: other.albumArtist ?? albumArtist,
    year: other.year ?? year,
    genre: other.genre ?? genre,
    track: other.track ?? track,
    disc: other.disc ?? disc,
  );

  @override
  bool operator ==(Object other) =>
      other is FileTags && mapEquals(other.toMap(), toMap());

  @override
  int get hashCode => Object.hashAll(toMap().entries.map((e) => e.toString()));
}

/// How writing a file's tags went.
enum FileTagsWrite { saved, denied, failed }

/// How deleting music files went.
enum FileDelete { deleted, denied, failed }

/// Reads and writes the tags inside the music files of the library, and
/// deletes the files.
abstract interface class MusicFileTags {
  /// Whether this phone can change music files.
  bool get supported;

  /// [track]'s file tags; null when the file can't be read.
  Future<FileTags?> read(Track track);

  /// Writes [tags] into [track]'s file, after the user allows it.
  Future<FileTagsWrite> write(Track track, FileTags tags);

  /// Deletes [tracks]' files from the phone, after the user allows it.
  Future<FileDelete> delete(List<Track> tracks);
}

/// [MusicFileTags] on Android (`TagChannel`).
class AndroidMusicFileTags implements MusicFileTags {
  const AndroidMusicFileTags([
    this._channel = const MethodChannel('zema/tags'),
  ]);

  final MethodChannel _channel;

  @override
  bool get supported => true;

  @override
  Future<FileTags?> read(Track track) async {
    try {
      final map = await _channel.invokeMapMethod<Object?, Object?>('read', {
        'uri': track.uri,
      });
      return map == null ? null : FileTags.fromMap(map);
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<FileTagsWrite> write(Track track, FileTags tags) async {
    try {
      final outcome = await _channel.invokeMethod<String>('write', {
        'uri': track.uri,
        'path': track.path,
        'tags': tags.toMap(),
      });
      return switch (outcome) {
        'saved' => FileTagsWrite.saved,
        'denied' => FileTagsWrite.denied,
        _ => FileTagsWrite.failed,
      };
    } on PlatformException {
      return FileTagsWrite.failed;
    }
  }

  @override
  Future<FileDelete> delete(List<Track> tracks) async {
    try {
      final outcome = await _channel.invokeMethod<String>('delete', {
        'uris': [for (final t in tracks) t.uri],
      });
      return switch (outcome) {
        'deleted' => FileDelete.deleted,
        'denied' => FileDelete.denied,
        _ => FileDelete.failed,
      };
    } on PlatformException {
      return FileDelete.failed;
    }
  }
}

/// Where music files can't be changed.
class UnsupportedMusicFileTags implements MusicFileTags {
  const UnsupportedMusicFileTags();

  @override
  bool get supported => false;

  @override
  Future<FileTags?> read(Track track) async => null;

  @override
  Future<FileTagsWrite> write(Track track, FileTags tags) async =>
      FileTagsWrite.failed;

  @override
  Future<FileDelete> delete(List<Track> tracks) async => FileDelete.failed;
}

/// The phone's [MusicFileTags]: Android only.
final musicFileTagsProvider = Provider<MusicFileTags>(
  (ref) => !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? const AndroidMusicFileTags()
      : const UnsupportedMusicFileTags(),
);
