// ─── main.dart ───────────────────────────────────────────────────────────────
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Notifications are scheduled as absolute instants in `tz.local` (UTC), so the
// 10-year database is enough and far smaller than `latest.dart`.
import 'package:timezone/data/latest_10y.dart' as tz;

import 'core/design/platform_capabilities.dart';
import 'core/providers/locale_provider.dart';
import 'core/providers/permission_provider.dart';
import 'core/widgets/permission_acknowledgement.dart';
import 'features/tour/app_tour_provider.dart';
import 'core/services/notification_service.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The bundled font's OFL must ship with it; show it on the licenses page.
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString(
      'assets/fonts/plus_jakarta_sans/OFL.txt',
    );
    yield LicenseEntryWithLineBreaks(['Plus Jakarta Sans'], text);
  });
  tz.initializeTimeZones();
  // Full-azan AlarmManager callbacks on Android (safe to call before runApp).
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    // ignore: discarded_futures
    AndroidAlarmManager.initialize();
  }
  // Not awaited: scheduling waits for it, and the first frame shouldn't.
  NotificationService.init();
  // Compile the glass shaders early so the first bar on screen refracts.
  if (PlatformCapabilities.isApple) LiquidGlassShaders.ensureLoaded();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        permissionAcknowledgementProvider.overrideWith(
          (ref) => (permission) async {
            // The user explores first; no system prompt interrupts the tour.
            await ref.read(appTourControllerProvider.notifier).finished;
            return showPermissionAcknowledgement(permission);
          },
        ),
      ],
      child: const BedugApp(),
    ),
  );
}
