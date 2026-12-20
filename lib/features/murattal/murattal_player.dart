import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers/locale_provider.dart';
import '../quran/quran.dart';
import '../recitation/recitation_player.dart';
import 'murattal.dart';
import 'murattal_download.dart';
import 'murattal_handler.dart';
import 'murattal_repeat.dart';
import 'murattal_source.dart';

const _prefsRepeat = 'murattal_repeat';
const _prefsRangeStart = 'murattal_range_start';
const _prefsRangeEnd = 'murattal_range_end';

class MurattalPlayerState {
  const MurattalPlayerState({
    this.ayah,
    this.playing = false,
    this.repeat = MurattalRepeat.off,
    this.rangeStart = 1,
    this.rangeEnd = 1,
  });

  static const idle = MurattalPlayerState();

  final AyahRef? ayah;
  final bool playing;
  final MurattalRepeat repeat;
  final int rangeStart;
  final int rangeEnd;

  MurattalPlayerState copyWith({
    AyahRef? ayah,
    bool clearAyah = false,
    bool? playing,
    MurattalRepeat? repeat,
    int? rangeStart,
    int? rangeEnd,
  }) {
    return MurattalPlayerState(
      ayah: clearAyah ? null : (ayah ?? this.ayah),
      playing: playing ?? this.playing,
      repeat: repeat ?? this.repeat,
      rangeStart: rangeStart ?? this.rangeStart,
      rangeEnd: rangeEnd ?? this.rangeEnd,
    );
  }
}

final murattalPlayerProvider =
    NotifierProvider<MurattalPlayerNotifier, MurattalPlayerState>(
      MurattalPlayerNotifier.new,
    );

class MurattalPlayerNotifier extends Notifier<MurattalPlayerState> {
  StreamSubscription<AyahRef?>? _ayahSub;
  StreamSubscription<bool>? _playingSub;
  MurattalAudioHandler? _handler;

  @override
  MurattalPlayerState build() {
    ref.onDispose(() {
      unawaited(_ayahSub?.cancel());
      unawaited(_playingSub?.cancel());
    });
    final prefs = ref.watch(sharedPreferencesProvider);
    return MurattalPlayerState(
      repeat: _readRepeat(prefs),
      rangeStart: prefs.getInt(_prefsRangeStart) ?? 1,
      rangeEnd: prefs.getInt(_prefsRangeEnd) ?? 1,
    );
  }

  MurattalSource get _source => ref.read(murattalSourceProvider);
  MurattalDownloadStore get _downloads =>
      ref.read(murattalDownloadStoreProvider);

  Future<MurattalAudioHandler> _ensureHandler() async {
    final existing = _handler;
    if (existing != null) return existing;
    final handler = await ensureMurattalHandler(
      source: _source,
      downloads: _downloads,
    );
    _handler = handler;
    await _ayahSub?.cancel();
    await _playingSub?.cancel();
    _ayahSub = handler.ayahStream.listen((ayah) {
      state = state.copyWith(ayah: ayah, clearAyah: ayah == null);
    });
    _playingSub = handler.playingStream.listen((playing) {
      state = state.copyWith(playing: playing);
    });
    _pushRepeat(handler);
    return handler;
  }

  void _pushRepeat(MurattalAudioHandler handler) {
    handler.configureRepeat(
      repeat: state.repeat,
      rangeStart: state.rangeStart,
      rangeEnd: state.rangeEnd,
    );
  }

  Future<void> toggle(AyahRef ayah, {required int ayahCount}) async {
    final current = state;
    if (current.ayah == ayah && current.playing) {
      await pause();
      return;
    }
    if (current.ayah == ayah && !current.playing) {
      await resume();
      return;
    }
    await playAyah(ayah);
  }

  Future<void> playAyah(AyahRef ayah) async {
    if (!ref.read(murattalFeatureProvider)) return;
    final catalog = await ref.read(murattalCatalogProvider.future);
    final reciter = catalog.byId(ref.read(murattalReciterIdProvider));
    final index = await ref.read(quranIndexProvider.future);
    final surah = index.surah(ayah.surah);

    var rangeStart = state.rangeStart;
    var rangeEnd = state.rangeEnd;
    if (state.repeat == MurattalRepeat.range) {
      if (rangeStart < 1 ||
          rangeEnd < rangeStart ||
          rangeEnd > surah.ayahCount ||
          ayah.ayah < rangeStart ||
          ayah.ayah > rangeEnd) {
        rangeStart = ayah.ayah;
        rangeEnd = ayah.ayah;
        await _persistRange(rangeStart, rangeEnd);
        state = state.copyWith(rangeStart: rangeStart, rangeEnd: rangeEnd);
      }
    }

    final handler = await _ensureHandler();
    _pushRepeat(handler);
    await handler.playAyah(
      reciter: reciter,
      ayah: ayah,
      ayahCount: surah.ayahCount,
      title: '${surah.nameFor('en')}: ${ayah.ayah}',
    );
  }

  /// Plays [from] through [to] once, then stops. Does not change the
  /// reader's saved repeat setting.
  Future<void> playAyahRange(
    AyahRef from,
    AyahRef to, {
    bool slow = false,
    bool repeat = false,
  }) async {
    if (!ref.read(murattalFeatureProvider)) return;
    if (from.surah != to.surah || to.ayah < from.ayah) return;
    final catalog = await ref.read(murattalCatalogProvider.future);
    final reciter = catalog.byId(ref.read(murattalReciterIdProvider));
    final index = await ref.read(quranIndexProvider.future);
    final surah = index.surah(from.surah);
    final handler = await _ensureHandler();
    handler.configureRepeat(
      repeat: repeat ? MurattalRepeat.range : MurattalRepeat.off,
      rangeStart: from.ayah,
      rangeEnd: to.ayah,
    );
    await handler.playAyah(
      reciter: reciter,
      ayah: from,
      ayahCount: surah.ayahCount,
      title: '${surah.nameFor('en')}: ${from.ayah}',
      stopAfterAyah: to.ayah,
      speed: slow ? recitationSlowRate : 1,
    );
  }

  /// Changes speed for the current recitation without saving a preference.
  Future<void> setPlaybackSpeed(double speed) async {
    final handler = _handler;
    if (handler == null) return;
    await handler.setPlaybackSpeed(speed);
  }

  /// Repeats [start]–[end] for a dzikir or dua passage, without changing the
  /// reader's saved repeat setting.
  Future<void> setSessionRepeat({
    required bool repeat,
    required int start,
    required int end,
  }) async {
    final handler = _handler;
    if (handler == null) return;
    handler.configureRepeat(
      repeat: repeat ? MurattalRepeat.range : MurattalRepeat.off,
      rangeStart: start,
      rangeEnd: end,
    );
  }

  Future<void> pause() async {
    final handler = _handler;
    if (handler == null) return;
    await handler.pause();
  }

  Future<void> resume() async {
    final handler = _handler;
    if (handler == null) return;
    await handler.play();
  }

  Future<void> stop() async {
    final handler = _handler;
    if (handler == null) {
      state = state.copyWith(clearAyah: true, playing: false);
      return;
    }
    await handler.stop();
  }

  Future<void> skipNext() async {
    final handler = _handler;
    if (handler == null) return;
    await handler.skipToNext();
  }

  Future<void> skipPrevious() async {
    final handler = _handler;
    if (handler == null) return;
    await handler.skipToPrevious();
  }

  Future<void> setRepeat(MurattalRepeat repeat) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_prefsRepeat, repeat.name);
    state = state.copyWith(repeat: repeat);
    final handler = _handler;
    if (handler != null) _pushRepeat(handler);
  }

  Future<void> setRange({required int start, required int end}) async {
    final s = start < 1 ? 1 : start;
    final e = end < s ? s : end;
    await _persistRange(s, e);
    state = state.copyWith(rangeStart: s, rangeEnd: e);
    final handler = _handler;
    if (handler != null) _pushRepeat(handler);
  }

  Future<void> _persistRange(int start, int end) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(_prefsRangeStart, start);
    await prefs.setInt(_prefsRangeEnd, end);
  }

  MurattalRepeat _readRepeat(SharedPreferences prefs) {
    return murattalRepeatFromName(prefs.getString(_prefsRepeat));
  }
}
