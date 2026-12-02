import 'package:bedug/core/providers/locale_provider.dart';
import 'package:bedug/core/theme/app_theme.dart';
import 'package:bedug/core/theme/app_theme_scope.dart';
import 'package:bedug/features/calendar/calendar_screen.dart';
import 'package:bedug/features/hijri_events/hijri_events.dart';
import 'package:bedug/generated/l10n/app_localizations.dart';
import 'package:bedug/home/home_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> _prefs() async {
  SharedPreferences.setMockInitialValues({});
  return SharedPreferences.getInstance();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Calendar tab shows Hijri title, events and fasting entries', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final prefs = await _prefs();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          hijriEventsProvider.overrideWith(
            (ref) async => const HijriEvents([]),
          ),
        ],
        child: MaterialApp(
          theme: buildAppTheme(Brightness.light),
          locale: const Locale('en'),
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => AppThemeScope(child: child!),
          home: const CalendarScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hijri Calendar'), findsOneWidget);
    expect(find.text('Islamic events'), findsOneWidget);
    expect(find.text('Fasting log'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('Home destinations include Calendar', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final prefs = await _prefs();
    // Mark the tour done so Home does not start the coachmark animations.
    await prefs.setBool('app_tour_completed', true);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: buildAppTheme(Brightness.light),
          locale: const Locale('en'),
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => AppThemeScope(child: child!),
          home: const HomeScreen(),
        ),
      ),
    );
    // Prayer times keeps a ticker; settle briefly then assert the tab label.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Calendar'), findsWidgets);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
