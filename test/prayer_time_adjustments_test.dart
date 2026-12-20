import 'package:adhan/adhan.dart';
import 'package:bedug/core/providers/locale_provider.dart';
import 'package:bedug/core/services/extra_prayer_times.dart';
import 'package:bedug/core/services/kemenag_method.dart';
import 'package:bedug/core/services/prayer_service.dart';
import 'package:bedug/core/services/prayer_time_adjustments.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final jakarta = Coordinates(-6.2088, 106.8456);
  final date = DateComponents(2026, 10, 20);

  test('stored offsets outside the range fall back to zero', () {
    expect(PrayerTimeAdjustments.stored(null), 0);
    expect(PrayerTimeAdjustments.stored(1), 1);
    expect(PrayerTimeAdjustments.stored(-1), -1);
    expect(PrayerTimeAdjustments.stored(30), 30);
    expect(PrayerTimeAdjustments.stored(31), 0);
    expect(PrayerTimeAdjustments.stored(-31), 0);
  });

  test('a minute offset moves that prayer and leaves the others', () {
    const settings = AppSettings(
      prayerAdjustments: PrayerTimeAdjustments(fajr: 1, maghrib: -1),
    );
    final plain = PrayerTimes(
      jakarta,
      date,
      AppCalculationMethod.kemenag.getParameters(),
    );
    final adjusted = PrayerTimes(
      jakarta,
      date,
      calculationParametersFor(settings),
    );

    expect(adjusted.fajr.difference(plain.fajr), const Duration(minutes: 1));
    expect(
      adjusted.maghrib.difference(plain.maghrib),
      const Duration(minutes: -1),
    );
    expect(adjusted.dhuhr, plain.dhuhr);
    expect(adjusted.asr, plain.asr);
    expect(adjusted.isha, plain.isha);
    expect(adjusted.sunrise, plain.sunrise);
  });

  test('later days and extra times keep the same offsets', () {
    const settings = AppSettings(
      prayerAdjustments: PrayerTimeAdjustments(fajr: 1, sunrise: -1),
    );
    final today = PrayerTimes(
      jakarta,
      date,
      calculationParametersFor(settings),
    );
    final tomorrow = prayerTimesOn(today, DateTime(2026, 10, 21));
    final plainTomorrow = PrayerTimes(
      jakarta,
      DateComponents(2026, 10, 21),
      AppCalculationMethod.kemenag.getParameters(),
    );

    expect(
      tomorrow.fajr.difference(plainTomorrow.fajr),
      const Duration(minutes: 1),
    );
    expect(
      tomorrow.sunrise.difference(plainTomorrow.sunrise),
      const Duration(minutes: -1),
    );

    final extra = ExtraPrayerTimes(today);
    expect(today.fajr.difference(extra.imsak), ExtraPrayerTimes.imsakLead);
    expect(extra.dhuha.difference(today.sunrise), ExtraPrayerTimes.dhuhaDelay);
  });

  test('Hanafi Asr still applies with a minute offset', () {
    const settings = AppSettings(
      isHanafi: true,
      prayerAdjustments: PrayerTimeAdjustments(asr: 1),
    );
    final shafi = PrayerTimes(
      jakarta,
      date,
      calculationParametersFor(const AppSettings()),
    );
    final hanafi = PrayerTimes(
      jakarta,
      date,
      calculationParametersFor(settings),
    );
    expect(hanafi.asr.isAfter(shafi.asr), isTrue);
    expect(hanafi.calculationParameters.adjustments.asr, 1);
  });
}
