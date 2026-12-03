import 'package:bedug/core/services/azan_scheduler.dart';
import 'package:bedug/core/services/notification_preferences.dart';
import 'package:bedug/core/services/notification_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final time = DateTime(2030, 1, 1, 5);

  test('full azan only for on-time makkah or madinah alerts', () {
    final alert = PrayerNotification(1, PrayerAlert.fajr, time);
    final reminder = PrayerNotification(
      2,
      PrayerAlert.fajr,
      time.subtract(const Duration(minutes: 10)),
      isReminder: true,
    );

    expect(
      shouldAutoPlayFullAzan(alert, PrayerNotificationSound.makkah),
      isTrue,
    );
    expect(
      shouldAutoPlayFullAzan(alert, PrayerNotificationSound.madinah),
      isTrue,
    );
    expect(
      shouldAutoPlayFullAzan(alert, PrayerNotificationSound.bedug),
      isFalse,
    );
    expect(
      shouldAutoPlayFullAzan(reminder, PrayerNotificationSound.makkah),
      isFalse,
    );
  });

  test('payload round-trips the full-azan sound', () {
    expect(
      soundFromAzanPayload(azanPayloadFor(PrayerNotificationSound.makkah)),
      PrayerNotificationSound.makkah,
    );
    expect(
      soundFromAzanPayload(azanPayloadFor(PrayerNotificationSound.madinah)),
      PrayerNotificationSound.madinah,
    );
    expect(soundFromAzanPayload('other'), isNull);
    expect(
      soundFromAzanPayload(azanPayloadFor(PrayerNotificationSound.bedug)),
      isNull,
    );
  });

  test('full azan asset paths are bundled under sounds/', () {
    expect(
      PrayerNotificationSound.makkah.fullAzanAsset,
      'sounds/prayer_makkah_full.m4a',
    );
    expect(
      PrayerNotificationSound.madinah.fullAzanAsset,
      'sounds/prayer_madinah_full.m4a',
    );
    expect(PrayerNotificationSound.bedug.fullAzanAsset, isNull);
  });
}
