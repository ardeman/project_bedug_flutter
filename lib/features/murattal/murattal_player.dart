import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../quran/quran.dart';
import 'murattal.dart';

/// What the Quran UI watches for follow-along highlight and play/pause.
class MurattalPlayerState {
  final AyahRef? ayah;
  final bool playing;

  const MurattalPlayerState({this.ayah, this.playing = false});

  static const idle = MurattalPlayerState();
}

/// Injectable so tests can swap [AudioPlayer].
final murattalAudioPlayerProvider = Provider<AudioPlayer>((ref) {
  final player = AudioPlayer();
  ref.onDispose(player.dispose);
  return player;
});

class MurattalPlayerNotifier extends Notifier<MurattalPlayerState> {
  StreamSubscription<PlayerState>? _playerStates;
  int _ayahCount = 0;
  int _generation = 0;

  @override
  MurattalPlayerState build() {
    if (!murattalEnabled) return MurattalPlayerState.idle;
    final player = ref.watch(murattalAudioPlayerProvider);
    _playerStates?.cancel();
    _playerStates = player.playerStateStream.listen(_onPlayerState);
    ref.onDispose(() {
      _playerStates?.cancel();
      _playerStates = null;
    });
    return MurattalPlayerState.idle;
  }

  AudioPlayer get _player => ref.read(murattalAudioPlayerProvider);

  void _onPlayerState(PlayerState playerState) {
    if (!ref.mounted) return;
    final completed = playerState.processingState == ProcessingState.completed;
    if (completed) {
      unawaited(_advance());
      return;
    }
    final ayah = state.ayah;
    if (ayah == null) return;
    state = MurattalPlayerState(ayah: ayah, playing: playerState.playing);
  }

  /// Plays [ayah], or pauses/resumes when it is already the current one.
  /// Stops after the last ayah of the surah ([ayahCount]).
  Future<void> toggle(AyahRef ayah, {required int ayahCount}) async {
    if (!murattalEnabled) return;
    if (state.ayah == ayah) {
      if (state.playing) {
        await _player.pause();
      } else {
        await _player.play();
      }
      return;
    }
    await _play(ayah, ayahCount: ayahCount);
  }

  Future<void> play(AyahRef ayah, {required int ayahCount}) =>
      _play(ayah, ayahCount: ayahCount);

  Future<void> pause() async {
    if (!murattalEnabled) return;
    await _player.pause();
  }

  Future<void> stop() async {
    if (!murattalEnabled) return;
    _generation++;
    await _player.stop();
    state = MurattalPlayerState.idle;
    _ayahCount = 0;
  }

  Future<void> _play(AyahRef ayah, {required int ayahCount}) async {
    final reciter = await ref.read(selectedReciterProvider.future);
    if (reciter == null || !ref.mounted) return;
    final generation = ++_generation;
    _ayahCount = ayahCount;
    state = MurattalPlayerState(ayah: ayah, playing: true);
    final url = ref.read(murattalSourceProvider).urlFor(reciter, ayah);
    try {
      await _player.setUrl(url.toString());
      if (!ref.mounted || generation != _generation) return;
      await _player.play();
    } catch (_) {
      if (!ref.mounted || generation != _generation) return;
      state = MurattalPlayerState.idle;
    }
  }

  Future<void> _advance() async {
    final current = state.ayah;
    if (current == null) return;
    if (current.ayah >= _ayahCount) {
      await stop();
      return;
    }
    await _play(
      AyahRef(current.surah, current.ayah + 1),
      ayahCount: _ayahCount,
    );
  }
}

final murattalPlayerProvider =
    NotifierProvider<MurattalPlayerNotifier, MurattalPlayerState>(
      MurattalPlayerNotifier.new,
    );
