import 'package:adhan/adhan.dart';

/// The five obligatory prayers, in daily order.
const notificationPrayers = [
  Prayer.fajr,
  Prayer.dhuhr,
  Prayer.asr,
  Prayer.maghrib,
  Prayer.isha,
];

/// Every time on the prayer timeline that can send an alert, in timeline
/// order; names are stable storage keys.
enum PrayerAlert {
  lastThirdOfNight,
  imsak,
  fajr,
  sunrise,
  dhuha,
  dhuhr,
  asr,
  maghrib,
  isha,
}

/// Alerts that are on until the user changes them: the five prayers.
const defaultPrayerAlerts = {
  PrayerAlert.fajr,
  PrayerAlert.dhuhr,
  PrayerAlert.asr,
  PrayerAlert.maghrib,
  PrayerAlert.isha,
};

const reminderMinuteOptions = [0, 5, 10, 15, 30];

/// How long before imsak the sahur reminder wakes the user; 0 is off.
const sahurReminderMinuteOptions = [0, 30, 45, 60, 90];

/// Reminders to read the morning dzikir after Subuh and the evening dzikir
/// after Asar; names are stable storage keys.
enum DzikirReminder { morning, evening }

/// Leaves time to pray Subuh or Asar before the dzikir reminder.
const dzikirReminderDelay = Duration(minutes: 15);

/// What an alert plays. [bedug], [siren], [makkah] and [madinah] are
/// bundled recordings: the native copies live in
/// `android/app/src/main/res/raw` and `ios|macos/Runner/Sounds`, the
/// previews in `assets/sounds`. [makkah] and [madinah] are short (≤30 s)
/// azan openings for the OS notification, with a full-length asset for
/// in-app / Android auto playback; opt-in. [phone] is a tone installed
/// on an Android phone, kept in [NotificationPreferences.phoneSounds].
enum PrayerNotificationSound {
  system,
  bedug,
  siren,
  makkah,
  madinah,
  phone,
  silent;

  /// The bundled file's name without its extension, or null for none.
  String? get resource => switch (this) {
    bedug || siren || makkah || madinah => 'prayer_$name',
    system || phone || silent => null,
  };

  /// Whether this pick should start the full-length azan after the short
  /// notification tone.
  bool get playsFullAzan => this == makkah || this == madinah;

  /// Asset path under `assets/` for the full-length recording, or null.
  String? get fullAzanAsset => switch (this) {
    makkah => 'sounds/prayer_makkah_full.m4a',
    madinah => 'sounds/prayer_madinah_full.m4a',
    _ => null,
  };
}

/// A tone picked from the phone's own sounds (Android only).
class PhoneSound {
  /// The tone's content URI, as the system picker returned it.
  final String uri;

  /// The tone's name, as the system shows it.
  final String title;

  const PhoneSound({required this.uri, required this.title});
}

/// Device-local preferences.
class NotificationPreferences {
  final bool enabled;
  final Set<PrayerAlert> alerts;

  /// Each alert's early reminder in minutes; an alert missing here has none.
  final Map<PrayerAlert, int> reminders;

  /// Each alert's sound; an alert missing here plays the system sound.
  final Map<PrayerAlert, PrayerNotificationSound> sounds;

  /// The tone of each alert whose sound is [PrayerNotificationSound.phone].
  final Map<PrayerAlert, PhoneSound> phoneSounds;

  /// Dzikir reminders the user turned on; none until they do.
  final Set<DzikirReminder> dzikirReminders;

  /// A reminder at Maghrib the evening before each Hijri calendar event,
  /// when its Hijri day begins; off until the user turns it on.
  final bool eventReminders;

  /// A reminder at Maghrib the evening before each sunnah fast, so there is
  /// time to set the intention and plan sahur; off until the user turns it
  /// on.
  final bool fastingReminders;

  /// Whether [fastingReminders] include Monday and Thursday, which come
  /// every week.
  final bool weeklyFastingReminders;

  /// Minutes before imsak to wake for sahur on each day of Ramadan, one of
  /// [sahurReminderMinuteOptions]; 0, the default, is off.
  final int sahurReminder;

  const NotificationPreferences({
    this.enabled = true,
    this.alerts = defaultPrayerAlerts,
    this.reminders = const {},
    this.sounds = const {},
    this.phoneSounds = const {},
    this.dzikirReminders = const {},
    this.eventReminders = false,
    this.fastingReminders = false,
    this.weeklyFastingReminders = true,
    this.sahurReminder = 0,
  });

  bool includes(PrayerAlert alert) => enabled && alerts.contains(alert);

  bool includesDzikir(DzikirReminder reminder) =>
      enabled && dzikirReminders.contains(reminder);

  bool get includesEvents => enabled && eventReminders;

  bool get includesFasting => enabled && fastingReminders;

  bool get includesSahur => enabled && sahurReminder > 0;

  int reminderOf(PrayerAlert alert) => reminders[alert] ?? 0;

  /// A phone sound without a stored tone falls back to the system sound.
  PrayerNotificationSound soundOf(PrayerAlert alert) => switch (sounds[alert]) {
    PrayerNotificationSound.phone when phoneSounds[alert] == null =>
      PrayerNotificationSound.system,
    final sound? => sound,
    null => PrayerNotificationSound.system,
  };

  NotificationPreferences copyWith({
    bool? enabled,
    Set<PrayerAlert>? alerts,
    Map<PrayerAlert, int>? reminders,
    Map<PrayerAlert, PrayerNotificationSound>? sounds,
    Map<PrayerAlert, PhoneSound>? phoneSounds,
    Set<DzikirReminder>? dzikirReminders,
    bool? eventReminders,
    bool? fastingReminders,
    bool? weeklyFastingReminders,
    int? sahurReminder,
  }) => NotificationPreferences(
    enabled: enabled ?? this.enabled,
    alerts: Set.unmodifiable(alerts ?? this.alerts),
    reminders: Map.unmodifiable(reminders ?? this.reminders),
    sounds: Map.unmodifiable(sounds ?? this.sounds),
    phoneSounds: Map.unmodifiable(phoneSounds ?? this.phoneSounds),
    dzikirReminders: Set.unmodifiable(dzikirReminders ?? this.dzikirReminders),
    eventReminders: eventReminders ?? this.eventReminders,
    fastingReminders: fastingReminders ?? this.fastingReminders,
    weeklyFastingReminders:
        weeklyFastingReminders ?? this.weeklyFastingReminders,
    sahurReminder: sahurReminder ?? this.sahurReminder,
  );
}
