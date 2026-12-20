import 'package:bedug/core/constants/city_catalog.dart';
import 'package:bedug/core/providers/locale_provider.dart';
import 'package:bedug/core/services/kemenag_method.dart';
import 'package:bedug/core/services/notification_preferences.dart';
import 'package:bedug/core/services/prayer_time_adjustments.dart';
import 'package:bedug/core/utils/hijri_utils.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _container(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('reads stored settings and locale on the first build', () async {
    final container = await _container({
      'calc_method': AppCalculationMethod.values.last.index,
      'madhab': true,
      'theme_mode': 2,
      'use_auto_location': false,
      'selected_city_id': 'jakarta',
      'app_locale': 'en',
    });

    final settings = container.read(settingsProvider);
    expect(settings.method, AppCalculationMethod.values.last);
    expect(settings.isHanafi, isTrue);
    expect(settings.themeMode, 2);
    expect(settings.useAutoLocation, isFalse);
    expect(settings.selectedCityId, 'jakarta');
    expect(container.read(localeProvider), const Locale('en'));
  });

  test('falls back to Kemenag for an unknown stored method index', () async {
    final container = await _container({'calc_method': 999});
    expect(
      container.read(settingsProvider).method,
      AppCalculationMethod.kemenag,
    );
  });

  test('saves the method by name and migrates a legacy index', () async {
    final method = AppCalculationMethod.values.last;
    var container = await _container({'calc_method': method.index});
    expect(container.read(settingsProvider).method, method);

    await container.read(settingsProvider.notifier).setMethod(method);
    final prefs = container.read(sharedPreferencesProvider);
    expect(prefs.getString('calc_method_name'), method.name);
    expect(prefs.getInt('calc_method'), isNull);

    container = await _container({'calc_method_name': method.name});
    expect(container.read(settingsProvider).method, method);
    container = await _container({'calc_method_name': 'gone'});
    expect(
      container.read(settingsProvider).method,
      AppCalculationMethod.kemenag,
    );
  });

  test('keeps the stored Hijri source across launches', () async {
    var container = await _container({});
    await container
        .read(settingsProvider.notifier)
        .setHijriSource(HijriSource.ummAlQura);
    final saved = container
        .read(sharedPreferencesProvider)
        .getString('hijri_source');
    container = await _container({'hijri_source': saved!});
    expect(container.read(settingsProvider).hijriSource, HijriSource.ummAlQura);
    container = await _container({'hijri_source': 'gone'});
    expect(container.read(settingsProvider).hijriSource, HijriSource.mabims);
  });

  test('keeps a stored Hijri adjustment and drops an unknown one', () async {
    var container = await _container({'hijri_adjustment': -1});
    expect(container.read(settingsProvider).hijriAdjustment, -1);
    await container.read(settingsProvider.notifier).setHijriAdjustment(2);
    expect(container.read(settingsProvider).hijriAdjustment, 2);
    expect(
      container.read(sharedPreferencesProvider).getInt('hijri_adjustment'),
      2,
    );
    container = await _container({'hijri_adjustment': 5});
    expect(container.read(settingsProvider).hijriAdjustment, 0);
  });

  test('keeps stored prayer adjustments and drops an unknown one', () async {
    var container = await _container({
      'prayer_adjust_fajr': 1,
      'prayer_adjust_maghrib': -1,
    });
    expect(
      container.read(settingsProvider).prayerAdjustments,
      const PrayerTimeAdjustments(fajr: 1, maghrib: -1),
    );
    await container
        .read(settingsProvider.notifier)
        .setPrayerAdjustment(PrayerTimeSlot.isha, 2);
    expect(container.read(settingsProvider).prayerAdjustments.isha, 2);
    expect(
      container.read(sharedPreferencesProvider).getInt('prayer_adjust_isha'),
      2,
    );
    await container.read(settingsProvider.notifier).resetPrayerAdjustments();
    expect(
      container.read(settingsProvider).prayerAdjustments,
      const PrayerTimeAdjustments(),
    );
    expect(
      container.read(sharedPreferencesProvider).getInt('prayer_adjust_fajr'),
      isNull,
    );
    container = await _container({'prayer_adjust_dhuhr': 31});
    expect(container.read(settingsProvider).prayerAdjustments.dhuhr, 0);
  });

  test('keeps a stored Hijri source and drops an unknown one', () async {
    var container = await _container({});
    expect(container.read(settingsProvider).hijriSource, HijriSource.mabims);
    await container
        .read(settingsProvider.notifier)
        .setHijriSource(HijriSource.ummAlQura);
    expect(
      container.read(settingsProvider).hijriReckoning,
      const HijriReckoning(),
    );
    expect(
      container.read(sharedPreferencesProvider).getString('hijri_source'),
      'ummAlQura',
    );
    container = await _container({'hijri_source': 'ummAlQura'});
    expect(container.read(settingsProvider).hijriSource, HijriSource.ummAlQura);
    container = await _container({'hijri_source': 'unknown'});
    expect(container.read(settingsProvider).hijriSource, HijriSource.mabims);
  });

  test('clearing the selected city clears state and storage', () async {
    final container = await _container({'selected_city_id': 'jakarta'});
    final notifier = container.read(settingsProvider.notifier);

    await notifier.setSelectedCityId(null);

    expect(container.read(settingsProvider).selectedCityId, isNull);
    final prefs = container.read(sharedPreferencesProvider);
    expect(prefs.getString('selected_city_id'), isNull);
  });

  test('without a picked city, the manual city follows the language', () async {
    const expected = {
      'id': 'jakarta',
      'ms': 'kuala_lumpur',
      'ar': 'makkah',
      'en': 'silicon_valley',
    };
    for (final MapEntry(key: lang, value: cityId) in expected.entries) {
      final container = await _container({'app_locale': lang});
      expect(container.read(manualCityProvider).id, cityId, reason: lang);
    }
  });

  test('a picked city wins over the language default', () async {
    final container = await _container({
      'app_locale': 'en',
      'selected_city_id': 'medan',
    });
    expect(container.read(manualCityProvider).id, 'medan');

    await container.read(settingsProvider.notifier).setSelectedCityId(null);
    expect(container.read(manualCityProvider).id, 'silicon_valley');
  });

  test('notification preferences persist across provider recreation', () async {
    final container = await _container({});
    final notifier = container.read(settingsProvider.notifier);
    expect(
      container.read(settingsProvider).notifications.soundOf(PrayerAlert.fajr),
      PrayerNotificationSound.system,
    );
    await notifier.setNotifications(
      const NotificationPreferences(
        enabled: false,
        alerts: {PrayerAlert.imsak, PrayerAlert.dhuhr},
        reminders: {PrayerAlert.imsak: 5, PrayerAlert.dhuhr: 15},
        sounds: {
          PrayerAlert.fajr: PrayerNotificationSound.bedug,
          PrayerAlert.isha: PrayerNotificationSound.silent,
          PrayerAlert.maghrib: PrayerNotificationSound.phone,
          // A phone sound without a tone falls back to the system sound.
          PrayerAlert.asr: PrayerNotificationSound.phone,
          PrayerAlert.dhuhr: PrayerNotificationSound.makkah,
          PrayerAlert.imsak: PrayerNotificationSound.madinah,
        },
        phoneSounds: {
          PrayerAlert.maghrib: PhoneSound(
            uri: 'content://tone/1',
            title: 'Chime',
          ),
        },
        fastingReminders: true,
        weeklyFastingReminders: false,
        sahurReminder: 45,
      ),
    );
    container.invalidate(settingsProvider);
    final preferences = container.read(settingsProvider).notifications;
    expect(preferences.enabled, isFalse);
    expect(preferences.fastingReminders, isTrue);
    expect(preferences.weeklyFastingReminders, isFalse);
    expect(preferences.sahurReminder, 45);
    expect(preferences.alerts, {PrayerAlert.imsak, PrayerAlert.dhuhr});
    expect(preferences.reminderOf(PrayerAlert.imsak), 5);
    expect(preferences.reminderOf(PrayerAlert.dhuhr), 15);
    expect(preferences.reminderOf(PrayerAlert.fajr), 0);
    expect(
      preferences.soundOf(PrayerAlert.fajr),
      PrayerNotificationSound.bedug,
    );
    expect(
      preferences.soundOf(PrayerAlert.isha),
      PrayerNotificationSound.silent,
    );
    expect(
      preferences.soundOf(PrayerAlert.asr),
      PrayerNotificationSound.system,
    );
    expect(
      preferences.soundOf(PrayerAlert.maghrib),
      PrayerNotificationSound.phone,
    );
    expect(
      preferences.soundOf(PrayerAlert.dhuhr),
      PrayerNotificationSound.makkah,
    );
    expect(
      preferences.soundOf(PrayerAlert.imsak),
      PrayerNotificationSound.madinah,
    );
    expect(
      preferences.phoneSounds[PrayerAlert.maghrib]?.uri,
      'content://tone/1',
    );
    expect(preferences.phoneSounds[PrayerAlert.maghrib]?.title, 'Chime');
    await notifier.setThemeMode(2);
    expect(
      container
          .read(settingsProvider)
          .notifications
          .reminderOf(PrayerAlert.dhuhr),
      15,
    );
  });

  test('a legacy shared reminder applies to every alert', () async {
    final container = await _container({
      'notification_reminder_minutes': 10,
      'notification_reminder_fajr': 0,
    });
    final preferences = container.read(settingsProvider).notifications;
    expect(preferences.reminderOf(PrayerAlert.fajr), 0);
    for (final alert in PrayerAlert.values.skip(PrayerAlert.fajr.index + 1)) {
      expect(preferences.reminderOf(alert), 10);
    }
  });

  test('a legacy silent setting silences every alert', () async {
    final container = await _container({
      'notification_sound': 'silent',
      'notification_sound_fajr': 'siren',
    });
    final preferences = container.read(settingsProvider).notifications;
    expect(
      preferences.soundOf(PrayerAlert.fajr),
      PrayerNotificationSound.siren,
    );
    for (final alert in PrayerAlert.values.skip(PrayerAlert.fajr.index + 1)) {
      expect(preferences.soundOf(alert), PrayerNotificationSound.silent);
    }
  });

  test(
    'unknown and legacy stored notification options fall back safely',
    () async {
      final container = await _container({
        'notification_reminder_minutes': -1,
        'notification_sound': 'removed_sound',
        'notifications_disabled': ['fajr', 'unknown'],
      });
      final preferences = container.read(settingsProvider).notifications;
      expect(preferences.reminders, isEmpty);
      expect(
        preferences.soundOf(PrayerAlert.fajr),
        PrayerNotificationSound.system,
      );
      expect(preferences.alerts, {
        PrayerAlert.dhuhr,
        PrayerAlert.asr,
        PrayerAlert.maghrib,
        PrayerAlert.isha,
      });
    },
  );

  test('city ids are unique', () {
    final ids = supportedCities.map((c) => c.id).toList();
    expect(ids.toSet().length, ids.length);
  });
}
