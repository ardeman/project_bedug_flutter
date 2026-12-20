import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'recitation.dart';

/// Slow enough for a learner to follow, still a natural recitation.
const recitationSlowRate = 0.75;

class RecitationPlayerState {
  const RecitationPlayerState({
    this.key,
    this.playing = false,
    this.slow = false,
    this.repeat = false,
  });

  static const idle = RecitationPlayerState();

  final String? key;
  final bool playing;
  final bool slow;
  final bool repeat;

  RecitationPlayerState copyWith({
    String? key,
    bool clearKey = false,
    bool? playing,
    bool? slow,
    bool? repeat,
  }) {
    return RecitationPlayerState(
      key: clearKey ? null : (key ?? this.key),
      playing: playing ?? this.playing,
      slow: slow ?? this.slow,
      repeat: repeat ?? this.repeat,
    );
  }
}

final recitationPlayerProvider =
    NotifierProvider<RecitationPlayerNotifier, RecitationPlayerState>(
      RecitationPlayerNotifier.new,
    );

/// Plays bundled dua, dzikir and Asmaul Husna clips. Quran passages are
/// played by the murattal player instead.
class RecitationPlayerNotifier extends Notifier<RecitationPlayerState> {
  /// Replaces real playback in tests.
  @visibleForTesting
  static Future<void> Function(String asset)? debugPlay;

  AudioPlayer? _player;
  StreamSubscription<void>? _completeSub;
  List<String> _queue = const [];
  var _queueIndex = 0;
  var _generation = 0;

  @override
  RecitationPlayerState build() {
    ref.onDispose(() {
      unawaited(_completeSub?.cancel());
      unawaited(_player?.dispose());
    });
    return RecitationPlayerState.idle;
  }

  Future<void> toggle(String key) async {
    if (state.key == key && state.playing) {
      await pause();
      return;
    }
    if (state.key == key && !state.playing && _queue.isNotEmpty) {
      await resume();
      return;
    }
    await play(key);
  }

  Future<void> play(String key) async {
    final catalog = await ref.read(recitationCatalogProvider.future);
    final clip = catalog[key];
    if (clip == null || clip.isQuran) return;

    final generation = ++_generation;
    _queue = [for (final file in clip.files) 'content/recitation/$file'];
    _queueIndex = 0;
    state = state.copyWith(key: key, playing: true);
    await _playCurrent(generation);
  }

  Future<void> pause() async {
    try {
      await _player?.pause();
    } catch (_) {}
    state = state.copyWith(playing: false);
  }

  Future<void> resume() async {
    final key = state.key;
    if (key == null) return;
    try {
      await _player?.resume();
      state = state.copyWith(playing: true);
    } catch (_) {
      await play(key);
    }
  }

  Future<void> stop() async {
    _generation++;
    _queue = const [];
    try {
      await _player?.stop();
    } catch (_) {}
    state = state.copyWith(clearKey: true, playing: false);
  }

  Future<void> setSlow(bool slow) async {
    state = state.copyWith(slow: slow);
    try {
      await _player?.setPlaybackRate(slow ? recitationSlowRate : 1);
    } catch (_) {}
  }

  void setRepeat(bool repeat) {
    state = state.copyWith(repeat: repeat);
  }

  Future<void> _playCurrent(int generation) async {
    if (_queueIndex >= _queue.length) {
      if (state.repeat && _queue.isNotEmpty) {
        _queueIndex = 0;
      } else {
        state = state.copyWith(clearKey: true, playing: false);
        return;
      }
    }
    final asset = _queue[_queueIndex];
    if (debugPlay != null) {
      await debugPlay!(asset);
      return;
    }
    final player = _player ??= AudioPlayer();
    await _completeSub?.cancel();
    _completeSub = player.onPlayerComplete.listen((_) {
      if (generation != _generation) return;
      _queueIndex++;
      unawaited(_playCurrent(generation));
    });
    try {
      await player.stop();
      await player.setPlaybackRate(state.slow ? recitationSlowRate : 1);
      await player.play(AssetSource(asset));
    } catch (_) {
      if (generation != _generation) return;
      state = state.copyWith(clearKey: true, playing: false);
    }
  }
}
