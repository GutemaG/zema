import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:just_audio/just_audio.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/database/database_provider.dart';
import '../../../app/preferences_provider.dart';
import '../../catalog/application/song_link.dart';
import '../../library/application/artwork_provider.dart';
import '../../library/application/song_info.dart';
import '../../lyrics/application/lyrics_links.dart';
import '../../lyrics/application/track_lyrics.dart';
import '../../player/application/player_providers.dart';
import '../data/clip_encoder.dart';
import 'clip_look.dart';
import 'clip_timeline.dart';

final _log = Logger('clips');

final clipEncoderProvider = Provider<ClipEncoder>(
  (ref) => Platform.isAndroid
      ? AndroidClipEncoder()
      : const UnsupportedClipEncoder(),
);

/// Where clip frames and videos are made; emptied when the clip screen goes.
final clipFolderProvider = FutureProvider<Directory>(
  (ref) async =>
      Directory(p.join((await getTemporaryDirectory()).path, 'clips')),
);

/// Lets the user pick a photo for a clip; its path, or null.
final clipPicturePickerProvider = Provider<Future<String?> Function()>(
  (ref) =>
      () async => (await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1440,
        maxHeight: 1440,
      ))?.path,
);

/// Lets the user pick one of the phone's videos for a clip; the path of the
/// app's own copy, or null.
final clipVideoPickerProvider = Provider<Future<String?> Function()>(
  (ref) =>
      () async =>
          (await ImagePicker().pickVideo(source: ImageSource.gallery))?.path,
);

/// A track's lyric lines for a clip, with their transliterations and start
/// times in the audio (none for plain lyrics).
typedef ClipLyrics = ({
  List<String> texts,
  List<String?> translits,
  List<Duration> starts,
});

final clipLyricsProvider = FutureProvider.autoDispose.family<ClipLyrics, int>((
  ref,
  trackId,
) async {
  final lyrics = await ref.watch(trackLyricsProvider(trackId).future);
  if (lyrics == null) {
    return (
      texts: const <String>[],
      translits: const <String?>[],
      starts: const <Duration>[],
    );
  }
  final engine = lyrics.synced?.engine;
  final timed = engine != null && engine.lineCount == lyrics.lines.length;
  final shift = timed ? ref.watch(lyricsShiftProvider(lyrics)) : Duration.zero;
  return (
    texts: [for (final sung in lyrics.lines) sung.line.text],
    translits: [for (final sung in lyrics.lines) sung.line.transliteration],
    starts: timed
        ? [for (var i = 0; i < engine.lineCount; i++) engine.startOf(i) + shift]
        : const <Duration>[],
  );
});

enum ClipPhase { ready, making, done, failed }

/// The editor's preview: the background and the lyric layer, as half-size
/// PNGs, and the layer [from] which the lyrics move by [motion] (none: they
/// just show). [serial] changes with every new preview.
class ClipPreview {
  const ClipPreview({
    required this.background,
    required this.lyrics,
    required this.serial,
    this.from,
    this.scroll = 0,
    this.motion = ClipMotion.scroll,
    this.x = 0.5,
    this.focus = 0.5,
    this.overlay,
    this.video,
    this.videoStart = Duration.zero,
  });

  final Uint8List background;

  /// For a [video] background, at that path: what goes over it. The
  /// [background] shows when it can't play.
  final Uint8List? overlay;
  final String? video;
  final Duration videoStart;
  final Uint8List lyrics;
  final int serial;
  final Uint8List? from;

  /// How far [lyrics]' content sits below [from]'s, as a part of the height.
  final double scroll;
  final ClipMotion motion;

  /// Where the sung line sits, as a part of the width and of the height.
  final double x;
  final double focus;
}

class ClipState {
  const ClipState({
    this.track,
    this.start = Duration.zero,
    this.end = Duration.zero,
    this.look = const ClipLook(),
    this.preview,
    this.playing = false,
    this.picked = const [],
    this.withoutSong = false,
    this.loadingVideo = false,
    this.phase = ClipPhase.ready,
    this.progress = 0,
    this.clip,
  });

  final Track? track;
  final Duration start;
  final Duration end;
  final ClipLook look;

  /// The frame at [start], at the playing line while [playing], or at the
  /// last line after [end] was moved.
  final ClipPreview? preview;

  /// Whether the selection is playing in the editor.
  final bool playing;

  /// For lyrics without timing: the lines shown, as indexes in order.
  final List<int> picked;

  /// Whether the video has silent audio instead of the recording.
  final bool withoutSong;

  /// Whether a picked video is being copied and read.
  final bool loadingVideo;
  final ClipPhase phase;

  /// 0 to 1 while [ClipPhase.making]: painting, then encoding.
  final double progress;
  final EncodedClip? clip;

  Duration get length => end - start;

  /// How loud the song and the background video are. With both, the video is
  /// under the song.
  double get songVolume => withoutSong
      ? 0
      : look.hearsVideo
      ? 0.8
      : 1;
  double get videoVolume => !look.hearsVideo
      ? 0
      : withoutSong
      ? 1
      : 0.3;

  ClipState copyWith({
    Track? track,
    Duration? start,
    Duration? end,
    ClipLook? look,
    ClipPreview? preview,
    bool? playing,
    List<int>? picked,
    bool? withoutSong,
    bool? loadingVideo,
    ClipPhase? phase,
    double? progress,
    EncodedClip? clip,
    bool clearClip = false,
  }) => ClipState(
    track: track ?? this.track,
    start: start ?? this.start,
    end: end ?? this.end,
    look: look ?? this.look,
    preview: preview ?? this.preview,
    playing: playing ?? this.playing,
    picked: picked ?? this.picked,
    withoutSong: withoutSong ?? this.withoutSong,
    loadingVideo: loadingVideo ?? this.loadingVideo,
    phase: phase ?? this.phase,
    progress: progress ?? this.progress,
    clip: clearClip ? null : clip ?? this.clip,
  );
}

/// The part of painting frames in the progress bar; encoding takes the rest.
const _paintShare = 0.25;

/// One clip of track `trackId`: its range, preview, making, sharing and
/// saving. Its files are deleted when the clip screen closes.
final clipControllerProvider = NotifierProvider.autoDispose
    .family<ClipController, ClipState, int>(ClipController.new);

class ClipController extends Notifier<ClipState> {
  ClipController(this.trackId);

  final int trackId;
  Directory? _folder;
  ClipScene? _scene;
  ClipLyrics? _lyrics;
  ui.Image? _coverImage;
  final _pictures = <String, ui.Image?>{};
  var _look = 0;
  ClipLyricsLayout? _layout;
  ClipJob? _job;
  var _cancelled = false;
  AudioPlayer? _player;
  StreamSubscription<Duration>? _playing;
  (int, int)? _shown;
  (int, int)? _wanted;
  final _retired = <ClipScene>[];
  var _painting = false;
  final _videos = <String>{};
  Directory? _temp;
  Uint8List? _back;
  Uint8List? _over;
  var _backFor = -1;
  Uint8List? _shownLyrics;
  int? _demoFrom;
  var _playingAt = Duration.zero;

  @override
  ClipState build() {
    ref.listen(clipLyricsProvider(trackId), (_, _) {});
    ref.onDispose(() {
      _cancelled = true;
      unawaited(_job?.cancel());
      unawaited(_playing?.cancel());
      unawaited(_player?.dispose());
      _scene?.dispose();
      for (final scene in _retired) {
        scene.dispose();
      }
      _coverImage?.dispose();
      for (final image in _pictures.values) {
        image?.dispose();
      }
      final folder = _folder;
      if (folder != null && folder.existsSync()) {
        folder.deleteSync(recursive: true);
      }
      _dropVideos();
    });
    unawaited(_load());
    return const ClipState();
  }

  /// The lyric line starts, for snapping the range.
  List<Duration> get lineStarts => _lyrics?.starts ?? const [];

  /// Whether the lyrics have timing; without it the clip is a still page
  /// of [ClipState.picked] lines.
  bool get timed => lineStarts.isNotEmpty;

  /// The lyric lines, for picking when they have no timing.
  List<String> get lines => _lyrics?.texts ?? const [];

  /// The most lines a still page can show.
  static const maxPicked = 8;

  /// Shows or hides line [index] on the still page.
  Future<void> toggleLine(int index) async {
    if (timed || state.phase == ClipPhase.making) return;
    final picked = {...state.picked};
    if (!picked.remove(index)) {
      if (picked.length >= maxPicked) return;
      picked.add(index);
    }
    state = state.copyWith(
      picked: picked.toList()..sort(),
      phase: ClipPhase.ready,
      clearClip: true,
    );
    await _applyLook();
  }

  void setWithoutSong({required bool value}) {
    if (state.phase == ClipPhase.making) return;
    state = state.copyWith(
      withoutSong: value,
      phase: ClipPhase.ready,
      clearClip: true,
    );
    unawaited(_player?.setVolume(state.songVolume));
  }

  /// Whether any timed line has a transliteration to show.
  bool get hasTransliteration =>
      lineStarts.isNotEmpty &&
      (_lyrics?.translits.any((t) => t?.trim().isNotEmpty ?? false) ?? false);

  Future<void> _load() async {
    final found = await ref.read(databaseProvider).libraryDao.tracksByIds([
      trackId,
    ]);
    if (found.isEmpty || !ref.mounted) return;
    final track = found.single;
    final lyrics = await ref.read(clipLyricsProvider(trackId).future);
    _lyrics = lyrics;
    final playing = ref.read(currentTrackProvider)?.id == trackId;
    final range = defaultClipRange(
      lyrics.starts,
      track.duration,
      position: playing ? ref.read(positionProvider).value : null,
    );
    _coverImage = await _cover(track);
    if (!ref.mounted) return;
    state = state.copyWith(
      track: track,
      start: range.start,
      end: range.end,
      picked: [
        for (final (i, t) in lyrics.texts.indexed)
          if (t.trim().isNotEmpty) i,
      ].take(4).toList(),
      look: ClipLook.fromPrefs(ref.read(sharedPreferencesProvider)),
    );
    await _applyLook();
  }

  /// Changes the look; the preview follows.
  Future<void> setLook(ClipLook look) async {
    if (state.track == null || state.phase == ClipPhase.making) return;
    final moved =
        look.motion != state.look.motion ||
        look.position != state.look.position;
    state = state.copyWith(look: look, phase: ClipPhase.ready, clearClip: true);
    unawaited(_player?.setVolume(state.songVolume));
    await _applyLook(demo: moved && !state.playing);
  }

  /// A gallery photo for the look, or null if none was picked.
  Future<String?> pickPicture() => ref.read(clipPicturePickerProvider)();

  /// Lets the user pick a video and puts it behind the lyrics. Null if none
  /// was picked, false if the phone can't read it.
  Future<bool?> pickVideo() async {
    if (state.loadingVideo) return null;
    state = state.copyWith(loadingVideo: true);
    try {
      _temp = (await ref.read(clipFolderProvider.future)).parent;
      final path = await ref.read(clipVideoPickerProvider)();
      if (path == null) return null;
      _videos.add(path);
      if (!ref.mounted) {
        _dropVideos();
        return null;
      }
      final video = await ref.read(clipEncoderProvider).openVideo(path);
      if (!ref.mounted) return null;
      if (video == null) {
        _dropVideos(but: state.look.video?.path);
        return false;
      }
      await setLook(
        state.look.copyWith(
          background: ClipBackground.video,
          video: video,
          videoStart: Duration.zero,
        ),
      );
      _dropVideos(but: path);
      return true;
    } on Exception catch (e, s) {
      _log.warning('Could not pick a video', e, s);
      return false;
    } finally {
      if (ref.mounted) state = state.copyWith(loadingVideo: false);
    }
  }

  /// Deletes the app's copies of picked videos, which can be large. The
  /// user's own files are never touched: the picker hands out copies.
  void _dropVideos({String? but}) {
    for (final path in _videos.where((v) => v != but).toList()) {
      _videos.remove(path);
      final temp = _temp;
      if (temp == null || !p.isWithin(temp.path, path)) continue;
      final file = File(path);
      try {
        if (file.existsSync()) file.deleteSync();
      } on FileSystemException catch (e, s) {
        _log.warning('Could not delete a copied video', e, s);
      }
    }
  }

  /// Rebuilds the scene and layout for the current look and repaints.
  Future<void> _applyLook({bool demo = false}) async {
    final track = state.track;
    final lyrics = _lyrics;
    if (track == null || lyrics == null) return;
    final generation = ++_look;
    final look = state.look;
    final video = look.background == ClipBackground.video ? look.video : null;
    final photo = video == null
        ? await _picture(look.photo, width: 1080)
        : await _poster(video);
    final album = await _picture(look.albumPicture);
    final artist = await _picture(look.artistPicture);
    if (!ref.mounted || generation != _look) return;
    _layout = timed
        ? ClipLyricsLayout(
            ['', ...lyrics.texts],
            translits: [null, ...lyrics.translits],
            look: look,
          )
        : ClipLyricsLayout(
            state.picked.isEmpty
                ? ['']
                : [for (final i in state.picked) lyrics.texts[i]],
            translits: [for (final i in state.picked) lyrics.translits[i]],
            look: look,
          );
    final old = _scene;
    _back = null;
    _scene = ClipScene(
      title: look.title ?? track.title,
      artist: look.artist ?? track.artist,
      album: look.album ?? track.album,
      cover: _coverImage,
      photo: photo,
      albumPicture: album,
      artistPicture: artist,
      look: look,
    );
    if (old != null) {
      _painting ? _retired.add(old) : old.dispose();
    }
    _showRowAt(state.playing ? _playingAt : state.start, demo: demo);
  }

  /// Shows the look's line change once in the preview.
  void replayMotion() {
    if (state.phase == ClipPhase.making || state.playing) return;
    _showRowAt(state.start, demo: true);
  }

  /// A picked photo, decoded once per path.
  Future<ui.Image?> _picture(String? path, {int width = 480}) async {
    if (path == null) return null;
    if (_pictures.containsKey(path)) return _pictures[path];
    final file = File(path);
    final image = file.existsSync()
        ? await decodeClipCover(await file.readAsBytes(), width: width)
        : null;
    _pictures[path] = image;
    return image;
  }

  Future<ui.Image?> _poster(ClipVideo video) async {
    if (!_pictures.containsKey(video.path)) {
      _pictures[video.path] = await decodeClipCover(video.poster, width: 1080);
    }
    return _pictures[video.path];
  }

  Future<ui.Image?> _cover(Track track) async {
    final picked = ref.read(coversProvider).value?[track.id];
    Uint8List? bytes;
    if (picked != null && File(picked).existsSync()) {
      bytes = await File(picked).readAsBytes();
    } else {
      bytes = await ref.read(artworkProvider(track.mediaStoreId).future);
    }
    return bytes == null ? null : decodeClipCover(bytes);
  }

  /// The layout row of the line sung at [t] in the audio: 0 before the first.
  int _rowAt(Duration t) {
    if (!timed) return ClipLyricsLayout.page;
    var row = 0;
    for (final (i, s) in lineStarts.indexed) {
      if (s > t) break;
      row = i + 1;
    }
    return row;
  }

  /// Repaints the preview for the line at [t], skipping rows passed while
  /// painting. With [demo], it moves there from the line before (the first
  /// line from the start's dots) to show the look's motion.
  void _showRowAt(Duration t, {bool demo = false}) {
    var row = _rowAt(t);
    if (demo && timed) {
      if (row == 0) row = 1;
      _demoFrom = row - 1;
      _shown = null;
    }
    final wanted = (row, _look);
    if (wanted == _shown && state.preview != null) return;
    _wanted = wanted;
    if (!_painting) unawaited(_paintPreview());
  }

  Future<void> _paintPreview() async {
    _painting = true;
    try {
      while (_wanted != null && _wanted != _shown) {
        final scene = _scene;
        final layout = _layout;
        if (scene == null || layout == null) return;
        final wanted = _wanted!;
        final shown = _shown;
        final demo = _demoFrom;
        _demoFrom = null;
        if (_back == null || _backFor != wanted.$2) {
          _back = await paintClipBackground(scene, scale: 0.5);
          _over = scene.look.background == ClipBackground.video
              ? await paintClipBackground(scene, scale: 0.5, overlay: true)
              : null;
          _backFor = wanted.$2;
        }
        final background = _back!;
        final lyrics = await paintClipLyrics(layout, wanted.$1, scale: 0.5);
        Uint8List? from;
        var scroll = 0.0;
        if (demo != null) {
          from = await paintClipLyrics(layout, demo, scale: 0.5);
          scroll = layout.scroll(demo, wanted.$1);
        } else if (state.playing &&
            shown != null &&
            shown.$2 == wanted.$2 &&
            shown.$1 >= 0 &&
            wanted.$1 >= 0) {
          from = _shownLyrics;
          scroll = layout.scroll(shown.$1, wanted.$1);
        }
        if (!ref.mounted) return;
        _shown = wanted;
        _shownLyrics = lyrics;
        state = state.copyWith(
          preview: ClipPreview(
            background: background,
            lyrics: lyrics,
            serial: (state.preview?.serial ?? 0) + 1,
            from: from,
            scroll: scroll,
            motion: layout.look.motion,
            x: layout.look.position.x,
            focus: layout.look.position.focus,
            overlay: _over,
            video: _over == null ? null : scene.look.video?.path,
            videoStart: scene.look.videoStart,
          ),
        );
      }
    } finally {
      _painting = false;
      for (final scene in _retired) {
        scene.dispose();
      }
      _retired.clear();
    }
  }

  /// Moves the selection, snapping the moved handle to a line start; the
  /// other gives way to keep it 5 s to 2 min, inside the track.
  void setRange(Duration start, Duration end) {
    final track = state.track;
    if (track == null || state.phase == ClipPhase.making) return;
    final movedStart = start != state.start;
    final range = clampClipRange(
      movedStart ? snapToLine(lineStarts, start) : start,
      movedStart ? end : snapToLine(lineStarts, end),
      track.duration,
      movedStart: movedStart,
    );
    _useRange(range);
  }

  void _useRange(({Duration start, Duration end}) range) {
    if (state.phase == ClipPhase.making) return;
    final sameStart = range.start == state.start;
    if (sameStart && range.end == state.end) return;
    unawaited(stop());
    state = state.copyWith(
      start: range.start,
      end: range.end,
      phase: ClipPhase.ready,
      clearClip: true,
    );
    // The line the moved end is at: the first, or the last one shown.
    _showRowAt(
      sameStart ? range.end - const Duration(milliseconds: 1) : range.start,
    );
  }

  /// Moves the start or the end to exactly the time given.
  void setEdge({Duration? start, Duration? end}) {
    final track = state.track;
    if (track == null) return;
    _useRange(
      moveClipEdge(
        state.start,
        state.end,
        track.duration,
        newStart: start,
        newEnd: end,
      ),
    );
  }

  /// Moves the start (or the end) by a second.
  void step({required bool start, required bool forward}) => start
      ? setEdge(start: stepSecond(state.start, forward: forward))
      : setEdge(end: stepSecond(state.end, forward: forward));

  /// Makes the clip [length] long, from its start.
  void setLength(Duration length) {
    final track = state.track;
    if (track == null) return;
    _useRange(clipRangeOf(state.start, length, track.duration));
  }

  /// The lines to choose the clip's start (or its end) by: when each starts
  /// (or when it is over). Empty without timing.
  List<({String text, Duration time})> edgeLines({required bool start}) {
    final starts = lineStarts;
    return [
      for (final (i, text) in lines.indexed)
        if (i < starts.length && text.trim().isNotEmpty)
          (
            text: text,
            time: start
                ? starts[i]
                : i + 1 < starts.length
                ? starts[i + 1]
                : state.track?.duration ?? starts[i],
          ),
    ];
  }

  /// Plays the selection, pausing the main player, with the preview
  /// following the lines; again to stop.
  Future<void> togglePlay() async {
    if (state.playing) return stop();
    final track = state.track;
    if (track == null) return;
    await ref.read(audioHandlerProvider).pause();
    final player = _player ??= AudioPlayer();
    final start = state.start;
    try {
      await player.setVolume(state.songVolume);
      await player.setAudioSource(
        ClippingAudioSource(
          child: AudioSource.uri(Uri.parse(track.uri)),
          start: start,
          end: state.end,
        ),
      );
    } on Exception catch (e, s) {
      _log.warning('Could not play the clip', e, s);
      return;
    }
    if (!ref.mounted) return;
    state = state.copyWith(playing: true);
    await _playing?.cancel();
    _playing = player.positionStream.listen((p) {
      _playingAt = start + p;
      _showRowAt(_playingAt);
    });
    unawaited(
      player.processingStateStream
          .firstWhere((s) => s == ProcessingState.completed)
          .then((_) => stop()),
    );
    unawaited(player.play());
  }

  Future<void> stop() async {
    await _playing?.cancel();
    _playing = null;
    await _player?.stop();
    if (!ref.mounted || !state.playing) return;
    state = state.copyWith(playing: false);
    _showRowAt(state.start);
  }

  /// The frames from [start] to [end]: when each starts and its layout row.
  List<({Duration at, int row})> _frames(Duration start, Duration end) => [
    if (!timed)
      (at: Duration.zero, row: ClipLyricsLayout.page)
    else
      for (final t in clipFrameTimes(lineStarts, start, end))
        (at: t.at, row: t.line == null ? 0 : t.line! + 1),
  ];

  /// Paints the frames and encodes the video.
  Future<void> make() async {
    final track = state.track;
    final scene = _scene;
    final layout = _layout;
    if (track == null ||
        scene == null ||
        layout == null ||
        state.phase == ClipPhase.making) {
      return;
    }
    await stop();
    _cancelled = false;
    state = state.copyWith(phase: ClipPhase.making, progress: 0);
    try {
      final root = await ref.read(clipFolderProvider.future);
      final old = _folder;
      if (old != null && old.existsSync()) old.deleteSync(recursive: true);
      final folder = _folder = Directory(
        p.join(root.path, '${DateTime.now().microsecondsSinceEpoch}'),
      )..createSync(recursive: true);
      final background = File(p.join(folder.path, 'background.png'));
      await background.writeAsBytes(await scene.background());
      final video = scene.look.background == ClipBackground.video
          ? scene.look.video
          : null;
      final overlay = File(p.join(folder.path, 'overlay.png'));
      if (video != null) await overlay.writeAsBytes(await scene.overlay());
      final planned = _frames(state.start, state.end);
      final frames = <ClipFrame>[];
      for (final (i, f) in planned.indexed) {
        if (_cancelled) throw const ClipCancelled();
        final file = File(p.join(folder.path, 'frame-$i.png'));
        await file.writeAsBytes(await paintClipLyrics(layout, f.row));
        frames.add(
          ClipFrame(
            file.path,
            f.at,
            scroll: i == 0 ? 0 : layout.scroll(planned[i - 1].row, f.row),
          ),
        );
        if (ref.mounted) {
          state = state.copyWith(
            progress: _paintShare * (i + 1) / planned.length,
          );
        }
      }
      if (_cancelled) throw const ClipCancelled();
      final job = _job = ref
          .read(clipEncoderProvider)
          .encode(
            ClipRequest(
              audioUri: state.withoutSong ? null : track.uri,
              start: state.start,
              end: state.end,
              background: background.path,
              frames: frames,
              window: clipWindow,
              motion: layout.look.motion,
              centerX: layout.look.position.x,
              center: layout.look.position.focus,
              video: video?.path,
              videoStart: scene.look.videoStart,
              overlay: video == null ? null : overlay.path,
              videoVolume: state.videoVolume,
              songVolume: state.songVolume,
              transition: clipTransition(layout.look.motion),
              outPath: p.join(folder.path, 'zema-clip.mp4'),
            ),
          );
      final listening = job.progress.listen((f) {
        if (ref.mounted) {
          state = state.copyWith(progress: _paintShare + (1 - _paintShare) * f);
        }
      });
      try {
        final clip = await job.result;
        for (final f in frames) {
          File(f.path).deleteSync();
        }
        background.deleteSync();
        if (video != null) overlay.deleteSync();
        unawaited(state.look.save(ref.read(sharedPreferencesProvider)));
        if (ref.mounted) {
          state = state.copyWith(
            phase: ClipPhase.done,
            progress: 1,
            clip: clip,
          );
        }
      } finally {
        _job = null;
        await listening.cancel();
      }
    } on ClipCancelled {
      if (ref.mounted) {
        state = state.copyWith(phase: ClipPhase.ready, progress: 0);
      }
    } on Exception catch (e, s) {
      _log.warning('Could not make a clip', e, s);
      if (ref.mounted) state = state.copyWith(phase: ClipPhase.failed);
    }
  }

  Future<void> cancel() async {
    _cancelled = true;
    await _job?.cancel();
  }

  /// The share text: the song's title and artist.
  String get shareText {
    final track = state.track;
    if (track == null) return '';
    final artist = track.artist;
    return artist == null || artist.isEmpty
        ? track.title
        : '${track.title} – $artist';
  }

  Future<bool> share() async {
    final clip = state.clip;
    if (clip == null) return false;
    final song = ref.read(trackSongProvider(trackId)).value;
    // The link brings whoever sees the clip to the song's lyrics.
    final text = song == null
        ? shareText
        : ref.read(songLinkTextProvider(song.id)) ?? shareText;
    return ref.read(clipEncoderProvider).share(clip.path, text: text);
  }

  Future<bool> save() async {
    final clip = state.clip;
    if (clip == null) return false;
    final name = shareText.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    return ref
        .read(clipEncoderProvider)
        .saveToGallery(clip.path, name: '${name.isEmpty ? 'Zema' : name}.mp4');
  }
}
