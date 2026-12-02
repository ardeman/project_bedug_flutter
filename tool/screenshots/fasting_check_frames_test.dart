// Captures Ramadan fasting-log steps for the landing page's scroll scrub from
// the real Worship → Fasting log screen (iPhone portrait), in Indonesian and
// English. Frame 0 is empty; frames 1…10 fill days 1…10 (day 4 missed, day 7
// excused) to match the store still:
//
//   flutter test tool/screenshots/fasting_check_frames_test.dart --update-goldens
//   site/screens.sh
//
// Not part of the Checks.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';

import 'package:adhan/adhan.dart';
import 'package:bedug/core/design/glass_accessibility.dart';
import 'package:bedug/core/design/platform_capabilities.dart';
import 'package:bedug/core/providers/locale_provider.dart';
import 'package:bedug/core/services/kemenag_method.dart';
import 'package:bedug/core/services/prayer_service.dart';
import 'package:bedug/core/services/selection_feedback.dart';
import 'package:bedug/core/theme/app_theme.dart';
import 'package:bedug/core/theme/app_theme_scope.dart';
import 'package:bedug/features/fasting/fasting_log.dart';
import 'package:bedug/features/fasting/fasting_log_screen.dart';
import 'package:bedug/features/worship/worship_screen.dart';
import 'package:bedug/generated/l10n/app_localizations.dart';
import 'package:bedug/home/home_screen.dart';
import 'package:clock/clock.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Empty log, then one more Ramadan day per frame through day 10.
const _checkFrames = 11;

const _device = (
  name: 'iphone',
  size: Size(402, 874),
  ratio: 3.0,
  insets: EdgeInsets.only(top: 62, bottom: 34),
);

/// Mid-Ramadan sample clock (same as the store fasting slides).
DateTime _hijriNoon(int year, int month, int day) {
  final date = HijriCalendar().hijriToGregorian(year, month, day);
  return DateTime(date.year, date.month, date.day, 12);
}

final _now = _hijriNoon(1448, 9, 11);
final _jakarta = Coordinates(-6.2088, 106.8456);

/// Cumulative log for [frame]: days 1…frame with the marketing statuses.
String _logForFrame(int frame) {
  var log = const FastingLog();
  for (var day = 1; day <= frame; day++) {
    log = log.withStatus(_hijriNoon(1448, 9, day), switch (day) {
      4 => FastStatus.missed,
      7 => FastStatus.excused,
      _ => FastStatus.fasted,
    });
  }
  return log.toJson();
}

class _FakePrayerNotifier extends PrayerNotifier {
  _FakePrayerNotifier(this._state);

  final PrayerState _state;

  @override
  PrayerState build() => _state;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 40; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tab(WidgetTester tester, String label) async {
  final byText = find.text(label).hitTestable();
  final rail = find.byWidgetPredicate(
    (w) => w is Semantics && w.properties.label == label,
  );
  await tester.tap(byText.evaluate().isNotEmpty ? byText.first : rail.first);
  await _settle(tester);
}

Future<void> _tap(WidgetTester tester, String text) async {
  final target = find.text(text).hitTestable();
  if (target.evaluate().isEmpty) {
    if (find.text(text).evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        find.text(text),
        200,
        scrollable: find
            .descendant(
              of: find.byType(WorshipScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
    }
    await Scrollable.ensureVisible(
      tester.element(find.text(text).first),
      alignment: 0.4,
    );
    await tester.pump();
  }
  await tester.tap(find.text(text).hitTestable().first);
  await _settle(tester);
}

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final path in paths) {
      loader.addFont(
        Future.value(ByteData.sublistView(File(path).readAsBytesSync())),
      );
    }
    await loader.load();
  }

  const jakarta = 'assets/fonts/plus_jakarta_sans/PlusJakartaSans';
  await load('PlusJakartaSans', [
    '$jakarta-Regular.ttf',
    '$jakarta-Medium.ttf',
    '$jakarta-SemiBold.ttf',
    '$jakarta-Bold.ttf',
    '$jakarta-ExtraBold.ttf',
  ]);
  await load('AmiriQuran', ['assets/fonts/amiri_quran/AmiriQuran-Regular.ttf']);
  final tester = Platform.resolvedExecutable;
  final root = tester.substring(0, tester.indexOf('/bin/cache/'));
  await load('MaterialIcons', [
    '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ]);
}

ThemeData _withArabic(ThemeData theme) => theme.copyWith(
  textTheme: theme.textTheme.apply(fontFamilyFallback: const ['AmiriQuran']),
);

void main() {
  setUpAll(_loadFonts);
  SelectionFeedback.debugOverride = () {};

  for (final language in ['id', 'en']) {
    final suffix = language == 'id' ? '-id' : '';
    group('check iphone $language', () {
      for (var frame = 0; frame < _checkFrames; frame++) {
        testWidgets('fasting-check-$frame', (tester) async {
          debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
          tester.view.physicalSize = _device.size * _device.ratio;
          tester.view.devicePixelRatio = _device.ratio;
          final insets = FakeViewPadding(
            left: _device.insets.left * _device.ratio,
            top: _device.insets.top * _device.ratio,
            right: _device.insets.right * _device.ratio,
            bottom: _device.insets.bottom * _device.ratio,
          );
          tester.view.padding = insets;
          tester.view.viewPadding = insets;
          addTearDown(tester.view.reset);

          try {
            rootBundle.clear();
            final l10n = lookupAppLocalizations(Locale(language));
            SharedPreferences.setMockInitialValues({
              'app_locale': language,
              'use_auto_location': false,
              'selected_city_id': 'jakarta',
              'app_tour_completed': true,
              'fasting_log': _logForFrame(frame),
            });
            final prefs = await SharedPreferences.getInstance();
            final times = PrayerTimes(
              _jakarta,
              DateComponents(_now.year, _now.month, _now.day),
              AppCalculationMethod.kemenag.getParameters(),
            );

            await withClock(Clock.fixed(_now), () async {
              await tester.pumpWidget(
                ProviderScope(
                  overrides: [
                    sharedPreferencesProvider.overrideWithValue(prefs),
                    prayerProvider.overrideWith(
                      () => _FakePrayerNotifier(
                        PrayerState(
                          times: times,
                          locationLabel: 'Jakarta',
                          loading: false,
                        ),
                      ),
                    ),
                  ],
                  child: MaterialApp(
                    debugShowCheckedModeBanner: false,
                    locale: Locale(language),
                    supportedLocales: AppLocalizations.supportedLocales,
                    localizationsDelegates: const [
                      AppLocalizations.delegate,
                      GlobalMaterialLocalizations.delegate,
                      GlobalWidgetsLocalizations.delegate,
                      GlobalCupertinoLocalizations.delegate,
                    ],
                    theme: _withArabic(buildAppTheme(Brightness.light)),
                    scrollBehavior: PlatformCapabilities.isApple
                        ? const CupertinoScrollBehavior()
                        : null,
                    home: const HomeScreen(),
                    builder: (context, child) => GlassAccessibilityScope(
                      settings: GlassAccessibility.standard,
                      child: AppThemeScope(child: child!),
                    ),
                  ),
                ),
              );
              await _settle(tester);
              await _tab(tester, l10n.worship);
              await _tap(tester, l10n.fastingLog);

              expect(find.byType(FastingLogScreen), findsOneWidget);
              // Stay at the natural top inset — don't scroll the grid under
              // the glass title.
              await tester.pump(const Duration(milliseconds: 100));

              await expectLater(
                find.byType(MaterialApp),
                matchesGoldenFile(
                  'out/devices/${_device.name}/fasting-check-$frame$suffix.png',
                ),
              );
            });
          } finally {
            debugDefaultTargetPlatformOverride = null;
          }
        });
      }
    });
  }
}
