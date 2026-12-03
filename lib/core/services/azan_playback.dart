import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../../features/murattal/murattal_handler.dart';
import '../../generated/l10n/app_localizations.dart';
import 'notification_preferences.dart';

/// Plays a full-length Makkah or Madinah azan with lock-screen / media
/// controls when [AudioService] is available.
class AzanAudioHandler extends BaseAudioHandler {
  AzanAudioHandler() {
    _playerSub = _player.playerStateStream.listen(_onPlayerState);
    _posSub = _player.positionStream.listen((pos) {
      playbackState.add(playbackState.value.copyWith(updatePosition: pos));
    });
  }

  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<PlayerState>? _playerSub;
  StreamSubscription<Duration>? _posSub;
  int _generation = 0;

  Future<void> playSound(PrayerNotificationSound sound, String title) async {
    final asset = sound.fullAzanAsset;
    if (asset == null) return;
    final generation = ++_generation;
    mediaItem.add(
      MediaItem(id: sound.name, title: title, album: 'Bedug', artist: 'Bedug'),
    );
    try {
      await _player.setAsset('assets/$asset');
      if (generation != _generation) return;
      await _player.play();
      _emitPlaying(true);
    } catch (_) {
      if (generation != _generation) return;
      await stop();
    }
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
    await _player.stop();
    _emitPlaying(false);
    await super.stop();
  }

  void _onPlayerState(PlayerState state) {
    _emitPlaying(state.playing);
    if (state.processingState == ProcessingState.completed) {
      unawaited(stop());
    }
  }

  void _emitPlaying(bool playing) {
    playbackState.add(
      playbackState.value.copyWith(
        controls: [
          if (playing) MediaControl.pause else MediaControl.play,
          MediaControl.stop,
        ],
        systemActions: const {MediaAction.seek},
        playing: playing,
        processingState: AudioProcessingState.ready,
        updatePosition: _player.position,
      ),
    );
  }

  Future<void> disposePlayer() async {
    await _playerSub?.cancel();
    await _posSub?.cancel();
    await _player.dispose();
  }
}

AzanAudioHandler? _azanHandler;
Completer<AzanAudioHandler>? _azanInit;
AudioPlayer? _fallbackPlayer;

bool get _azanUsesAudioService {
  if (kIsWeb) return false;
  return defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;
}

Future<AzanAudioHandler> _ensureAzanHandler() {
  final existing = _azanHandler;
  if (existing != null) return Future.value(existing);
  final inFlight = _azanInit;
  if (inFlight != null) return inFlight.future;
  final completer = Completer<AzanAudioHandler>();
  _azanInit = completer;
  () async {
    try {
      late AzanAudioHandler handler;
      if (_azanUsesAudioService) {
        try {
          handler = await AudioService.init(
            builder: AzanAudioHandler.new,
            config: const AudioServiceConfig(
              androidNotificationChannelId: 'com.ardeman.bedug.azan',
              androidNotificationChannelName: 'Azan',
              androidNotificationOngoing: true,
              androidStopForegroundOnPause: true,
            ),
          );
        } catch (_) {
          // Murattal (or a prior init) already owns AudioService.
          handler = AzanAudioHandler();
        }
      } else {
        handler = AzanAudioHandler();
      }
      _azanHandler = handler;
      completer.complete(handler);
    } catch (e, st) {
      _azanInit = null;
      completer.completeError(e, st);
    }
  }();
  return completer.future;
}

/// Starts or replaces full-azan playback for [sound].
abstract final class AzanPlayback {
  /// Optional override for tests.
  @visibleForTesting
  static Future<void> Function(PrayerNotificationSound sound)? debugOverride;

  static Future<void> play(
    PrayerNotificationSound sound, {
    AppLocalizations? l10n,
  }) async {
    if (debugOverride != null) return debugOverride!(sound);
    if (!sound.playsFullAzan) return;
    final title = switch (sound) {
      PrayerNotificationSound.makkah =>
        l10n?.makkahNotificationSound ?? 'Makkah adhan',
      PrayerNotificationSound.madinah =>
        l10n?.madinahNotificationSound ?? 'Madinah adhan',
      _ => 'Azan',
    };
    await pauseMurattalForAzan();
    try {
      final handler = await _ensureAzanHandler();
      await handler.playSound(sound, title);
      return;
    } catch (_) {}
    // Last resort when AudioService and the handler path fail.
    final asset = sound.fullAzanAsset;
    if (asset == null) return;
    try {
      final player = _fallbackPlayer ??= AudioPlayer();
      await player.stop();
      await player.setAsset('assets/$asset');
      await player.play();
    } catch (_) {}
  }

  static Future<void> stop() async {
    if (debugOverride != null) return;
    try {
      await _azanHandler?.stop();
    } catch (_) {}
    try {
      await _fallbackPlayer?.stop();
    } catch (_) {}
  }

  @visibleForTesting
  static Future<void> resetForTest() async {
    debugOverride = null;
    final handler = _azanHandler;
    _azanHandler = null;
    _azanInit = null;
    if (handler != null) await handler.disposePlayer();
    final player = _fallbackPlayer;
    _fallbackPlayer = null;
    await player?.dispose();
  }
}
