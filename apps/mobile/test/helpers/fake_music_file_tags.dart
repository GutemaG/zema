import 'package:zema/features/library/data/music_file_tags.dart';
import 'package:zema_core/zema_core.dart';

/// Music files' tags in memory, by file path; [answer] is how writes go.
class FakeMusicFileTags implements MusicFileTags {
  FakeMusicFileTags({Map<String, FileTags>? files, this.supported = true})
    : files = files ?? {};

  final Map<String, FileTags> files;
  final writes = <(String, FileTags)>[];
  FileTagsWrite answer = FileTagsWrite.saved;

  /// How deletes go, and the paths deleted.
  FileDelete deleteAnswer = FileDelete.deleted;
  final deleted = <String>[];

  @override
  final bool supported;

  @override
  Future<FileTags?> read(Track track) async => files[track.path];

  @override
  Future<FileTagsWrite> write(Track track, FileTags tags) async {
    writes.add((track.path, tags));
    if (answer == FileTagsWrite.saved) {
      files[track.path] = (files[track.path] ?? const FileTags()).merge(tags);
    }
    return answer;
  }

  @override
  Future<FileDelete> delete(List<Track> tracks) async {
    if (deleteAnswer == FileDelete.deleted) {
      deleted.addAll([for (final t in tracks) t.path]);
    }
    return deleteAnswer;
  }
}
