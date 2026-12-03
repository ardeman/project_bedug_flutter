import '../quran/quran.dart';

/// How murattal advances after an ayah finishes.
enum MurattalRepeat {
  /// Play through the surah once, then stop.
  off,

  /// Loop the current ayah.
  ayah,

  /// Loop an inclusive range within one surah.
  range,
}

/// Prefs and UI use [Enum.name]; unknown values fall back to [MurattalRepeat.off].
MurattalRepeat murattalRepeatFromName(String? name) {
  for (final value in MurattalRepeat.values) {
    if (value.name == name) return value;
  }
  return MurattalRepeat.off;
}

/// The next ayah to play, or null when playback should stop.
AyahRef? nextMurattalAyah({
  required AyahRef current,
  required int ayahCount,
  required MurattalRepeat repeat,
  required int rangeStart,
  required int rangeEnd,
}) {
  final start = rangeStart.clamp(1, ayahCount);
  final end = rangeEnd.clamp(start, ayahCount);
  switch (repeat) {
    case MurattalRepeat.ayah:
      return current;
    case MurattalRepeat.range:
      if (current.ayah < end) {
        return AyahRef(current.surah, current.ayah + 1);
      }
      return AyahRef(current.surah, start);
    case MurattalRepeat.off:
      if (current.ayah >= ayahCount) return null;
      return AyahRef(current.surah, current.ayah + 1);
  }
}
