import 'package:adhan/adhan.dart';

/// The six times a user can move, in minutes, to match a local timetable.
enum PrayerTimeSlot { fajr, sunrise, dhuhr, asr, maghrib, isha }

/// Minute offsets added to the calculated prayer times.
///
/// Each value is in `[-limit, limit]`. Zero leaves that time as calculated.
/// Imsak, dhuha and the last third of the night follow Fajr, sunrise and
/// Maghrib, so they move with those offsets.
class PrayerTimeAdjustments {
  /// Furthest a time can move, in minutes, either way.
  static const limit = 30;

  final int fajr;
  final int sunrise;
  final int dhuhr;
  final int asr;
  final int maghrib;
  final int isha;

  const PrayerTimeAdjustments({
    this.fajr = 0,
    this.sunrise = 0,
    this.dhuhr = 0,
    this.asr = 0,
    this.maghrib = 0,
    this.isha = 0,
  });

  bool get isZero =>
      fajr == 0 &&
      sunrise == 0 &&
      dhuhr == 0 &&
      asr == 0 &&
      maghrib == 0 &&
      isha == 0;

  int of(PrayerTimeSlot slot) => switch (slot) {
    PrayerTimeSlot.fajr => fajr,
    PrayerTimeSlot.sunrise => sunrise,
    PrayerTimeSlot.dhuhr => dhuhr,
    PrayerTimeSlot.asr => asr,
    PrayerTimeSlot.maghrib => maghrib,
    PrayerTimeSlot.isha => isha,
  };

  PrayerTimeAdjustments withSlot(PrayerTimeSlot slot, int minutes) {
    final value = clamp(minutes);
    return switch (slot) {
      PrayerTimeSlot.fajr => copyWith(fajr: value),
      PrayerTimeSlot.sunrise => copyWith(sunrise: value),
      PrayerTimeSlot.dhuhr => copyWith(dhuhr: value),
      PrayerTimeSlot.asr => copyWith(asr: value),
      PrayerTimeSlot.maghrib => copyWith(maghrib: value),
      PrayerTimeSlot.isha => copyWith(isha: value),
    };
  }

  PrayerTimeAdjustments copyWith({
    int? fajr,
    int? sunrise,
    int? dhuhr,
    int? asr,
    int? maghrib,
    int? isha,
  }) => PrayerTimeAdjustments(
    fajr: fajr ?? this.fajr,
    sunrise: sunrise ?? this.sunrise,
    dhuhr: dhuhr ?? this.dhuhr,
    asr: asr ?? this.asr,
    maghrib: maghrib ?? this.maghrib,
    isha: isha ?? this.isha,
  );

  /// Writes these offsets onto [params]. Method adjustments stay as they are;
  /// `adhan` adds both.
  void applyTo(CalculationParameters params) {
    params.adjustments
      ..fajr = fajr
      ..sunrise = sunrise
      ..dhuhr = dhuhr
      ..asr = asr
      ..maghrib = maghrib
      ..isha = isha;
  }

  /// A stored minute offset, or 0 when missing or outside the allowed range.
  static int stored(int? minutes) =>
      minutes != null && minutes.abs() <= limit ? minutes : 0;

  static int clamp(int minutes) => minutes.clamp(-limit, limit);

  @override
  bool operator ==(Object other) =>
      other is PrayerTimeAdjustments &&
      other.fajr == fajr &&
      other.sunrise == sunrise &&
      other.dhuhr == dhuhr &&
      other.asr == asr &&
      other.maghrib == maghrib &&
      other.isha == isha;

  @override
  int get hashCode => Object.hash(fajr, sunrise, dhuhr, asr, maghrib, isha);
}
