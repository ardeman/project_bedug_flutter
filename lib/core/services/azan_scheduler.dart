import 'dart:async';
import 'dart:ui';

import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../generated/l10n/app_localizations.dart';
import 'azan_playback.dart';
import 'notification_preferences.dart';
import 'notification_schedule.dart';

/// Payload / alarm param key for the chosen full-azan sound name.
const azanPayloadPrefix = 'azan:';

/// Android notification action and Darwin category action id.
const playFullAzanActionId = 'play_full_azan';

/// Darwin notification category that shows the play-full-azan action.
const azanDarwinCategoryId = 'bedug_azan_full';

const _prefsAlarmIdsKey = 'azan_alarm_ids';

/// Offset so azan AlarmManager ids do not collide with other plugins.
const _azanAlarmIdBase = 900000;

final _inAppTimers = <Timer>[];

/// Whether [alert] should start full-azan playback (on-time azan sound).
bool shouldAutoPlayFullAzan(
  PrayerNotification alert,
  PrayerNotificationSound sound,
) =>
    !alert.isReminder &&
    alert.dzikir == null &&
    alert.events == null &&
    alert.fasts == null &&
    alert.sahurDay == null &&
    sound.playsFullAzan;

String azanPayloadFor(PrayerNotificationSound sound) =>
    '$azanPayloadPrefix${sound.name}';

PrayerNotificationSound? soundFromAzanPayload(String? payload) {
  if (payload == null || !payload.startsWith(azanPayloadPrefix)) return null;
  final name = payload.substring(azanPayloadPrefix.length);
  return PrayerNotificationSound.values
      .where((s) => s.name == name && s.playsFullAzan)
      .firstOrNull;
}

/// Entry point for [AndroidAlarmManager]; must stay a top-level function.
@pragma('vm:entry-point')
Future<void> azanAlarmCallback(int id, Map<String, dynamic> params) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  final name = params['sound'] as String?;
  final sound = PrayerNotificationSound.values
      .where((s) => s.name == name && s.playsFullAzan)
      .firstOrNull;
  if (sound == null) return;
  await AzanPlayback.play(sound);
}

/// Schedules Android AlarmManager one-shots and in-process timers for
/// full azan. Call after the notification schedule is built.
abstract final class AzanScheduler {
  static Future<bool>? _androidReady;

  static Future<bool> _ensureAndroid() => _androidReady ??= () async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    try {
      return await AndroidAlarmManager.initialize();
    } catch (_) {
      return false;
    }
  }();

  /// Cancels previous azan alarms/timers and schedules for [schedule].
  static Future<void> replace(
    List<PrayerNotification> schedule,
    NotificationPreferences preferences, {
    required bool exact,
    AppLocalizations? l10n,
  }) async {
    await cancelAll();
    final upcoming =
        <({int id, DateTime time, PrayerNotificationSound sound})>[];
    for (final alert in schedule) {
      final sound = preferences.soundOf(alert.alert);
      if (!shouldAutoPlayFullAzan(alert, sound)) continue;
      upcoming.add((id: alert.id, time: alert.time, sound: sound));
    }
    if (upcoming.isEmpty) return;

    for (final item in upcoming) {
      final delay = item.time.difference(DateTime.now());
      if (delay <= Duration.zero) continue;
      _inAppTimers.add(
        Timer(delay, () {
          unawaited(AzanPlayback.play(item.sound, l10n: l10n));
        }),
      );
    }

    if (!await _ensureAndroid()) return;
    final prefs = await SharedPreferences.getInstance();
    final alarmIds = <int>[];
    for (final item in upcoming) {
      final alarmId = _azanAlarmIdBase + item.id;
      try {
        final ok = await AndroidAlarmManager.oneShotAt(
          item.time,
          alarmId,
          azanAlarmCallback,
          exact: exact,
          wakeup: true,
          allowWhileIdle: true,
          alarmClock: true,
          rescheduleOnReboot: true,
          params: {'sound': item.sound.name},
        );
        if (ok) alarmIds.add(alarmId);
      } catch (_) {}
    }
    await prefs.setStringList(_prefsAlarmIdsKey, [
      for (final id in alarmIds) id.toString(),
    ]);
  }

  static Future<void> cancelAll() async {
    for (final timer in _inAppTimers) {
      timer.cancel();
    }
    _inAppTimers.clear();

    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getStringList(_prefsAlarmIdsKey) ?? const [];
      if (await _ensureAndroid()) {
        for (final raw in stored) {
          final id = int.tryParse(raw);
          if (id == null) continue;
          try {
            await AndroidAlarmManager.cancel(id);
          } catch (_) {}
        }
      }
      await prefs.remove(_prefsAlarmIdsKey);
    } catch (_) {}
  }
}
