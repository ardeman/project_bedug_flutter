import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../quran/quran.dart';
import 'murattal.dart';
import 'murattal_download.dart';
import 'murattal_repeat.dart';
import 'murattal_source.dart';

/// Whether [AudioService.init] is worth trying (notification / lock screen).
bool get murattalUsesAudioService {
  if (kIsWeb) return false;
  return defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;
}

/// Owns [AudioPlayer] and ayah stepping; optionally registered with
/// [AudioService] for lock-screen controls.
class MurattalAudioHandler extends BaseAudioHandler with SeekHandler {
  MurattalAudioHandler({
    AudioPlayer? player,
    required this.source,
    required this.downloads,
  }) : _player = player ?? AudioPlayer() {
    _playerSub = _player.playerStateStream.listen(_onPlayerState);
    _posSub = _player.positionStream.listen((pos) {
      playbackState.add(playbackState.value.copyWith(updatePosition: pos));
    });
  }

  final AudioPlayer _player;
  final MurattalSource source;
  final MurattalDownloadStore downloads;

  StreamSubscription<PlayerState>? _playerSub;
  StreamSubscription<Duration>? _posSub;

  Reciter? _reciter;
  AyahRef? _ayah;
  int _ayahCount = 0;
  MurattalRepeat _repeat = MurattalRepeat.off;
  int _rangeStart = 1;
  int _rangeEnd = 1;
  int _generation = 0;

  /// When set, playback stops after this ayah instead of continuing through
  /// the surah. Used when a dzikir or dua is a Quran passage.
  int? _stopAfterAyah;

  final _ayahController = StreamController<AyahRef?>.broadcast();

  /// Current ayah for the Quran highlight UI.
  Stream<AyahRef?> get ayahStream => _ayahController.stream;
  AyahRef? get currentAyah => _ayah;

  Stream<bool> get playingStream => _player.playingStream;
  bool get playing => _player.playing;

  void configureRepeat({
    required MurattalRepeat repeat,
    required int rangeStart,
    required int rangeEnd,
  }) {
    _repeat = repeat;
    _rangeStart = rangeStart;
    _rangeEnd = rangeEnd;
  }

  Future<void> playAyah({
    required Reciter reciter,
    required AyahRef ayah,
    required int ayahCount,
    String? title,
    int? stopAfterAyah,
    double speed = 1,
  }) async {
    _reciter = reciter;
    _ayahCount = ayahCount;
    _stopAfterAyah = stopAfterAyah;
    final generation = ++_generation;
    _setAyah(ayah);
    final label = title ?? '${ayah.surah}:${ayah.ayah}';
    mediaItem.add(
      MediaItem(
        id: ayah.toString(),
        title: label,
        album: reciter.nameFor('en'),
        artist: reciter.nameFor('en'),
      ),
    );
    try {
      final local = await downloads.localFile(reciter.id, ayah);
      if (generation != _generation) return;
      if (local != null) {
        await _player.setFilePath(local.path);
      } else {
        final uri = await source.urlFor(reciter, ayah);
        if (generation != _generation) return;
        await _player.setUrl(uri.toString());
      }
      if (generation != _generation) return;
      await _player.setSpeed(speed);
      await _player.play();
      _emitPlaying(true);
    } catch (_) {
      if (generation != _generation) return;
      await stop();
    }
  }

  Future<void> setPlaybackSpeed(double speed) async {
    await _player.setSpeed(speed);
  }

  @override
  Future<void> play() async {
    await _player.play();
    _emitPlaying(true);
  }

  @override
  Future<void> pause() async {
    await _player.pause();
    _emitPlaying(false);
  }

  @override
  Future<void> stop() async {
    _generation++;
    _stopAfterAyah = null;
    await _player.stop();
    _setAyah(null);
    _emitPlaying(false);
    await super.stop();
  }

  @override
  Future<void> skipToNext() async {
    final current = _ayah;
    final reciter = _reciter;
    if (current == null || reciter == null) return;

    final AyahRef? target;
    switch (_repeat) {
      case MurattalRepeat.range:
        target = nextMurattalAyah(
          current: current,
          ayahCount: _ayahCount,
          repeat: MurattalRepeat.range,
          rangeStart: _rangeStart,
          rangeEnd: _rangeEnd,
        );
      case MurattalRepeat.ayah:
      case MurattalRepeat.off:
        if (current.ayah >= _ayahCount) {
          await stop();
          return;
        }
        target = AyahRef(current.surah, current.ayah + 1);
    }
    if (target == null) {
      await stop();
      return;
    }
    await playAyah(reciter: reciter, ayah: target, ayahCount: _ayahCount);
  }

  @override
  Future<void> skipToPrevious() async {
    final current = _ayah;
    final reciter = _reciter;
    if (current == null || reciter == null || current.ayah <= 1) return;
    await playAyah(
      reciter: reciter,
      ayah: AyahRef(current.surah, current.ayah - 1),
      ayahCount: _ayahCount,
    );
  }

  void _onPlayerState(PlayerState state) {
    _emitPlaying(state.playing);
    if (state.processingState == ProcessingState.completed) {
      unawaited(_advance());
    }
  }

  Future<void> _advance() async {
    final current = _ayah;
    final reciter = _reciter;
    if (current == null || reciter == null) return;
    final stopAfter = _stopAfterAyah;
    if (stopAfter != null && current.ayah >= stopAfter) {
      await stop();
      return;
    }
    final next = nextMurattalAyah(
      current: current,
      ayahCount: _ayahCount,
      repeat: _repeat,
      rangeStart: _rangeStart,
      rangeEnd: _rangeEnd,
    );
    if (next == null) {
      await stop();
      return;
    }
    await playAyah(
      reciter: reciter,
      ayah: next,
      ayahCount: _ayahCount,
      stopAfterAyah: stopAfter,
      speed: _player.speed,
    );
  }

  void _setAyah(AyahRef? ayah) {
    _ayah = ayah;
    _ayahController.add(ayah);
  }

  void _emitPlaying(bool playing) {
    playbackState.add(
      playbackState.value.copyWith(
        controls: [
          MediaControl.skipToPrevious,
          if (playing) MediaControl.pause else MediaControl.play,
          MediaControl.skipToNext,
          MediaControl.stop,
        ],
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
        },
        playing: playing,
        processingState: AudioProcessingState.ready,
        updatePosition: _player.position,
      ),
    );
  }

  Future<void> disposePlayer() async {
    await _playerSub?.cancel();
    await _posSub?.cancel();
    await _ayahController.close();
    await _player.dispose();
  }
}

MurattalAudioHandler? _murattalHandler;
Completer<MurattalAudioHandler>? _murattalInit;

/// Starts [AudioService] on supported platforms, or a standalone handler.
Future<MurattalAudioHandler> ensureMurattalHandler({
  required MurattalSource source,
  required MurattalDownloadStore downloads,
}) {
  final existing = _murattalHandler;
  if (existing != null) return Future.value(existing);
  final inFlight = _murattalInit;
  if (inFlight != null) return inFlight.future;
  final completer = Completer<MurattalAudioHandler>();
  _murattalInit = completer;
  () async {
    try {
      late MurattalAudioHandler handler;
      if (murattalUsesAudioService) {
        try {
          handler = await AudioService.init(
            builder: () =>
                MurattalAudioHandler(source: source, downloads: downloads),
            config: const AudioServiceConfig(
              androidNotificationChannelId: 'com.ardeman.bedug.murattal',
              androidNotificationChannelName: 'Murattal',
              androidNotificationOngoing: true,
              androidStopForegroundOnPause: true,
            ),
          );
        } catch (_) {
          handler = MurattalAudioHandler(source: source, downloads: downloads);
        }
      } else {
        handler = MurattalAudioHandler(source: source, downloads: downloads);
      }
      _murattalHandler = handler;
      completer.complete(handler);
    } catch (e, st) {
      _murattalInit = null;
      completer.completeError(e, st);
    }
  }();
  return completer.future;
}

/// Stops murattal so a full azan can take the audio focus / media session.
Future<void> pauseMurattalForAzan() async {
  final handler = _murattalHandler;
  if (handler == null || !handler.playing) return;
  try {
    await handler.stop();
  } catch (_) {}
}

/// Test helper to clear the process-wide handler.
@visibleForTesting
Future<void> resetMurattalHandlerForTest() async {
  final handler = _murattalHandler;
  _murattalHandler = null;
  _murattalInit = null;
  if (handler != null) await handler.disposePlayer();
}
