import '../utils/hijri_utils.dart';

import 'dart:async';

import 'package:adhan/adhan.dart';
import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../../features/dzikir/dzikir.dart';
import '../../generated/l10n/app_localizations.dart';
import '../constants/city_catalog.dart';
import '../providers/locale_provider.dart';
import '../providers/permission_provider.dart';
import 'kemenag_method.dart';
import 'notification_service.dart';
import 'notification_preferences.dart';

final notificationSchedulerProvider =
    Provider<
      Future<void> Function(
        PrayerTimes?,
        AppLocalizations,
        NotificationPreferences,
        HijriReckoning,
      )
    >((ref) => NotificationService.schedulePrayerNotifications);

/// Injectable because address lookup must never block the prayer schedule.
final reverseGeocoderProvider =
    Provider<Future<List<Placemark>> Function(Position, Locale)>(
      (ref) =>
          (position, locale) => Geocoding().placemarkFromCoordinates(
            position.latitude,
            position.longitude,
            locale: locale,
          ),
    );

class PrayerLoadException implements Exception {
  final String message;
  final bool showLocationGuide;

  const PrayerLoadException(this.message, {this.showLocationGuide = false});

  @override
  String toString() => message;
}

// ── State ─────────────────────────────────────────────────────────────────────
class PrayerState {
  final PrayerTimes? times;

  final String? locationLabel;
  final bool loading;
  final String? error;
  final bool showLocationGuide;
  final bool notificationError;

  const PrayerState({
    this.times,
    this.locationLabel,
    this.loading = true,
    this.error,
    this.showLocationGuide = false,
    this.notificationError = false,
  });

  PrayerState copyWith({
    PrayerTimes? times,
    String? locationLabel,
    bool? loading,
    String? error,
    bool? showLocationGuide,
    bool? notificationError,
  }) => PrayerState(
    notificationError: notificationError ?? this.notificationError,
    times: times ?? this.times,
    locationLabel: locationLabel ?? this.locationLabel,
    loading: loading ?? this.loading,
    error: error, // Always replaced, so omitting it clears the error.
    showLocationGuide: showLocationGuide ?? this.showLocationGuide,
  );
}

class _PrayerLifecycleObserver extends WidgetsBindingObserver {
  final VoidCallback onResume;

  _PrayerLifecycleObserver(this.onResume);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) onResume();
  }
}

// ── Notifier ──────────────────────────────────────────────────────────────────
class PrayerNotifier extends Notifier<PrayerState> {
  /// Incremented by every [load], so a slow earlier load can't overwrite the
  /// result of a newer one.
  int _loadId = 0;

  /// The latest GPS fix, so a language change can ask for the address again
  /// in the new language without waiting for a new fix.
  Position? _position;
  Future<LocationPermission>? _locationPermissionRequest;

  /// Set when we sent the user to Settings to allow location, so the next
  /// resume can tell whether they did.
  bool _openedLocationSettings = false;

  @override
  PrayerState build() {
    final observer = _PrayerLifecycleObserver(() => load());
    WidgetsBinding.instance.addObserver(observer);
    Timer? midnight;
    void refreshAtMidnight() {
      final now = clock.now();
      midnight = Timer(
        DateTime(now.year, now.month, now.day + 1).difference(now),
        () {
          load();
          refreshAtMidnight();
        },
      );
    }

    refreshAtMidnight();
    ref.onDispose(() {
      WidgetsBinding.instance.removeObserver(observer);
      midnight?.cancel();
    });
    // Reload when a setting that affects the times changes.
    ref.listen(settingsProvider, (prev, next) {
      if (prev?.method != next.method ||
          prev?.isHanafi != next.isHanafi ||
          prev?.useAutoLocation != next.useAutoLocation ||
          prev?.prayerAdjustments != next.prayerAdjustments) {
        load(
          requestPermission:
              prev?.useAutoLocation == false && next.useAutoLocation,
        );
      } else if (prev?.notifications != next.notifications ||
          prev?.hijriReckoning != next.hijriReckoning) {
        _scheduleNotifications();
      }
    });
    // A new city, picked or following a language change, only matters
    // while auto detect is off.
    ref.listen(manualCityProvider, (prev, next) {
      if (prev?.id != next.id && !ref.read(settingsProvider).useAutoLocation) {
        load();
      }
    });
    ref.listen(localeProvider, (_, _) {
      _scheduleNotifications();
      final position = _position;
      // Drop the previous language's address right away (same as load()'s
      // city fallback), then ask the geocoder again. Leaving the old string
      // until the lookup finishes is what kept Arabic region/country after
      // switching languages.
      if (position != null && ref.read(settingsProvider).useAutoLocation) {
        state = state.copyWith(
          locationLabel: _fallbackLocationLabel(position),
          error: state.error,
        );
        unawaited(_refineLocationLabel(position, _loadId));
      }
    });
    // Dzikir reminders depend on whether the collection has sessions. The
    // first load needs no reschedule: scheduling already waits for it.
    ref.listen(
      selectedDzikirCollectionProvider.select((c) => c.value?.hasSessions),
      (prev, _) {
        if (prev != null &&
            ref
                .read(settingsProvider)
                .notifications
                .dzikirReminders
                .isNotEmpty) {
          _scheduleNotifications();
        }
      },
    );
    // Load after build returns, since state can't be set during build.
    Future.microtask(load);
    return const PrayerState(loading: true);
  }

  Future<void> load({bool requestPermission = false}) async {
    final loadId = ++_loadId;
    state = state.copyWith(
      loading: true,
      error: null,
      showLocationGuide: false,
    );
    try {
      final settings = ref.read(settingsProvider);
      final Coordinates coords;
      final String locationLabel;
      Position? position;
      _position = null;

      if (settings.useAutoLocation) {
        final pos = await _getPosition(requestPermission: requestPermission);
        coords = Coordinates(pos.latitude, pos.longitude);
        position = pos;
        locationLabel = _fallbackLocationLabel(pos);
      } else {
        final city = ref.read(manualCityProvider);
        coords = Coordinates(city.latitude, city.longitude);
        locationLabel = city.name;
      }

      final times = PrayerTimes.today(
        coords,
        calculationParametersFor(settings),
      );

      if (!ref.mounted || loadId != _loadId) return;
      state = state.copyWith(
        times: times,
        locationLabel: locationLabel,
        loading: false,
      );
      _position = position;
      _scheduleNotifications();
      if (position != null) {
        unawaited(_refineLocationLabel(position, loadId));
      }
    } catch (e) {
      if (!ref.mounted || loadId != _loadId) return;
      // Keep the user's location preference: a failed fix should surface an
      // actionable error, not silently switch prayer times to a manual city.
      final error = e is PrayerLoadException
          ? e
          : PrayerLoadException(_l10n.locationError, showLocationGuide: true);
      state = state.copyWith(
        loading: false,
        error: error.message,
        showLocationGuide: error.showLocationGuide,
      );
    }
  }

  /// Refreshes alerts after returning from system notification settings.
  Future<void> refreshNotifications() => _scheduleNotifications();

  int _notificationRequest = 0;

  Future<void> _scheduleNotifications() async {
    final times = state.times;
    final request = ++_notificationRequest;
    try {
      if (ref.read(settingsProvider).notifications.enabled && times != null) {
        await ref.read(notificationConsentProvider.future);
      }
      if (!ref.mounted || request != _notificationRequest) return;
      await ref.read(notificationSchedulerProvider)(
        times,
        _l10n,
        await _withoutUnusedDzikirReminders(
          ref.read(settingsProvider).notifications,
        ),
        ref.read(settingsProvider).hijriReckoning,
      );
      if (ref.mounted && request == _notificationRequest) {
        state = state.copyWith(notificationError: false, error: state.error);
      }
    } catch (_) {
      if (ref.mounted && request == _notificationRequest) {
        state = state.copyWith(notificationError: true, error: state.error);
      }
    }
  }

  /// A collection without morning and evening sessions, such as a ratib,
  /// gets no dzikir reminders; the switches stay saved for the others.
  Future<NotificationPreferences> _withoutUnusedDzikirReminders(
    NotificationPreferences preferences,
  ) async {
    if (preferences.dzikirReminders.isEmpty) return preferences;
    try {
      final collection = await ref.read(
        selectedDzikirCollectionProvider.future,
      );
      if (collection.hasSessions) return preferences;
    } catch (_) {
      // The reader can't show an unreadable collection either.
    }
    return preferences.copyWith(dzikirReminders: const {});
  }

  CityOption? _nearestCity(double latitude, double longitude) {
    CityOption? nearest;
    var minDistance = double.infinity;
    for (final city in supportedCities) {
      final distance = Geolocator.distanceBetween(
        latitude,
        longitude,
        city.latitude,
        city.longitude,
      );
      if (distance < minDistance) {
        minDistance = distance;
        nearest = city;
      }
    }
    return nearest;
  }

  AppLocalizations get _l10n =>
      lookupAppLocalizations(ref.read(localeProvider));

  bool get _isApplePlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  String get _locationServiceDisabledMessage => _isApplePlatform
      ? _l10n.locationServiceDisabledApple
      : _l10n.locationServiceDisabledAndroid;

  String get _locationPermissionDeniedForeverMessage => _isApplePlatform
      ? _l10n.locationPermissionDeniedForeverApple
      : _l10n.locationPermissionDeniedForeverAndroid;

  Future<LocationPermission> _requestLocationPermission() async {
    final acknowledged = await ref.read(locationConsentProvider)();
    if (!acknowledged) return LocationPermission.denied;
    return Geolocator.requestPermission();
  }

  /// A declined request puts the toggle back off; the settings change
  /// starts a new load that supersedes the failing one.
  Future<void> _turnOffAutoLocation() =>
      ref.read(settingsProvider.notifier).setUseAutoLocation(false);

  Future<Position> _getPosition({required bool requestPermission}) async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      throw PrayerLoadException(
        _locationServiceDisabledMessage,
        showLocationGuide: true,
      );
    }

    var perm =
        await (_locationPermissionRequest ?? Geolocator.checkPermission());
    if (perm == LocationPermission.denied) {
      final prefs = ref.read(sharedPreferencesProvider);
      if (requestPermission || !prefs.containsKey(locationAcknowledgementKey)) {
        final pending = _locationPermissionRequest ??=
            _requestLocationPermission();
        try {
          perm = await pending;
        } finally {
          if (identical(_locationPermissionRequest, pending)) {
            _locationPermissionRequest = null;
          }
        }
      }
      if (perm == LocationPermission.denied) {
        if (requestPermission) await _turnOffAutoLocation();
        throw PrayerLoadException(_l10n.locationPermissionDenied);
      }
    }
    if (perm != LocationPermission.deniedForever) {
      _openedLocationSettings = false;
    } else if (!requestPermission && _openedLocationSettings) {
      // Back from Settings without allowing location: undo the toggle.
      _openedLocationSettings = false;
      await _turnOffAutoLocation();
      throw PrayerLoadException(_locationPermissionDeniedForeverMessage);
    }
    if (perm == LocationPermission.deniedForever) {
      if (requestPermission) {
        final openSettings = await ref.read(permissionAcknowledgementProvider)(
          AppPermission.locationSettings,
        );
        if (openSettings) {
          _openedLocationSettings = true;
          await Geolocator.openAppSettings();
        } else {
          await _turnOffAutoLocation();
        }
      }
      // One actionable message; the separate location guide would repeat it.
      throw PrayerLoadException(_locationPermissionDeniedForeverMessage);
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: _locationSettings,
      );
    } catch (_) {
      // Covers the timeout too: fall back to a recent last-known fix.
      final lastKnown = await _getRecentLastKnownPosition();
      if (lastKnown != null) return lastKnown;
      throw PrayerLoadException(_l10n.locationError, showLocationGuide: true);
    }
  }

  LocationSettings get _locationSettings {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return AndroidSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 0,
        forceLocationManager: true,
        timeLimit: Duration(seconds: 15),
      );
    }
    return const LocationSettings(
      accuracy: LocationAccuracy.high,
      timeLimit: Duration(seconds: 15),
    );
  }

  Future<Position?> _getRecentLastKnownPosition() async {
    final lastKnown = await Geolocator.getLastKnownPosition();
    if (lastKnown == null) return null;
    final age = DateTime.now().difference(lastKnown.timestamp);
    if (age > const Duration(minutes: 5)) return null;
    return lastKnown;
  }

  String _fallbackLocationLabel(Position pos) =>
      (_nearestCity(pos.latitude, pos.longitude) ??
              defaultCityFor(ref.read(localeProvider).languageCode))
          .name;

  Future<void> _refineLocationLabel(Position pos, int loadId) async {
    final locale = ref.read(localeProvider);
    final label = await _resolveLocationLabel(pos, locale);
    // A lookup in a language the user has since left must not win.
    if (!ref.mounted || loadId != _loadId) return;
    if (locale != ref.read(localeProvider)) return;
    state = state.copyWith(locationLabel: label, error: state.error);
  }

  Future<String> _resolveLocationLabel(Position pos, Locale locale) async {
    final fallback = _fallbackLocationLabel(pos);
    try {
      // A stalled/offline geocoder must not leave a pending lookup forever.
      final placemarks = await ref
          .read(reverseGeocoderProvider)(pos, locale)
          .timeout(const Duration(seconds: 3));
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        final parts = <String>[
          if ((p.locality ?? '').trim().isNotEmpty) p.locality!.trim(),
          if ((p.subAdministrativeArea ?? '').trim().isNotEmpty)
            p.subAdministrativeArea!.trim(),
          if ((p.administrativeArea ?? '').trim().isNotEmpty)
            p.administrativeArea!.trim(),
          if ((p.country ?? '').trim().isNotEmpty) p.country!.trim(),
        ];
        // A set literal keeps insertion order and drops repeated names.
        final unique = {...parts};
        if (unique.isNotEmpty) return unique.take(3).join(', ');
      }
    } catch (_) {}

    return fallback;
  }
}

/// Parameters for [settings]: the method, the Asr madhab and the user's
/// minute offsets. Other days, widgets and notifications reuse these.
CalculationParameters calculationParametersFor(AppSettings settings) {
  final params = settings.method.getParameters();
  if (settings.isHanafi) params.madhab = Madhab.hanafi;
  settings.prayerAdjustments.applyTo(params);
  return params;
}

/// Prayer times on [date]'s calendar day, for the same place, method and
/// adjustments as [reference]. Calculated on demand, so the schedule can
/// reach any date.
PrayerTimes prayerTimesOn(PrayerTimes reference, DateTime date) => PrayerTimes(
  reference.coordinates,
  // Date only, so the time of day and DST never shift the result.
  DateComponents(date.year, date.month, date.day),
  reference.calculationParameters,
);

/// Friday's Dhuhr is Jumu'ah, at the same time. Those who don't attend it
/// still pray Dhuhr, so screens that list it say so.
String dhuhrName(AppLocalizations l10n, DateTime day) =>
    day.weekday == DateTime.friday ? l10n.jumuah : l10n.dhuhr;

// ── Providers ─────────────────────────────────────────────────────────────────
final prayerProvider = NotifierProvider<PrayerNotifier, PrayerState>(
  PrayerNotifier.new,
);

final nextPrayerProvider = Provider<({String key, DateTime? time})>((ref) {
  final times = ref.watch(prayerProvider).times;
  if (times == null) return (key: '--', time: null);

  final now = clock.now();
  // The device's date can differ from the location's (a city picked in
  // another time zone), so look at the days either side and take the
  // earliest time still ahead. This also counts down to the next day's Fajr
  // after Isha, and never returns `now`, which would re-fire the timer below
  // forever.
  final next = [
    for (final offset in const [-1, 0, 1])
      for (final day in [
        prayerTimesOn(times, DateTime(now.year, now.month, now.day + offset)),
      ])
        for (final e in {
          'fajr': day.fajr,
          'dhuhr': day.dhuhr,
          'asr': day.asr,
          'maghrib': day.maghrib,
          'isha': day.isha,
        }.entries)
          if (e.value.isAfter(now)) (key: e.key, time: e.value),
  ].reduce((a, b) => b.time.isBefore(a.time) ? b : a);

  // Move on to the following prayer once this one's time arrives.
  final timer = Timer(next.time.difference(now), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return next;
});
