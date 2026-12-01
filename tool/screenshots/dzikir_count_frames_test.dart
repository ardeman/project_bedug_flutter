// Captures dzikir counter steps for the landing page's scroll scrub from the
// real reader (iPhone portrait), in Indonesian and English:
//
//   flutter test tool/screenshots/dzikir_count_frames_test.dart --update-goldens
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
import 'package:bedug/features/dzikir/dzikir_screen.dart';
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
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Morning Al-Ikhlas card (Hisnul Muslim): badge steps 3× → 1/3 → 2/3 → 3×.
const _countItemIndex = 1;
const _countFrames = 4; // counts 0..3

const _device = (
  name: 'iphone',
  size: Size(402, 874),
  ratio: 3.0,
  insets: EdgeInsets.only(top: 62, bottom: 34),
);

/// Dawn so the reader opens on the morning session.
final _now = DateTime(2026, 11, 5, 6, 20);
final _jakarta = Coordinates(-6.2088, 106.8456);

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
    group('count iphone $language', () {
      for (var frame = 0; frame < _countFrames; frame++) {
        testWidgets('dzikir-count-$frame', (tester) async {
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
              // Without this the first-run tour absorbs every tap.
              'app_tour_completed': true,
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
              await _tap(tester, l10n.dzikir);

              final screen = find.byType(DzikirScreen);
              expect(screen, findsOneWidget);
              // ListView only mounts cards near the viewport; Ayat al-Kursi
              // fills the first screen, so scroll to Al-Ikhlas (item 1).
              const alIkhlas = 'Al-Ikhlas; Abu Dawud 5082, at-Tirmidzi 3575';
              final dzikirScroll = find.descendant(
                of: screen,
                matching: find.byType(Scrollable),
              );
              await tester.scrollUntilVisible(
                find.text(alIkhlas),
                240,
                scrollable: dzikirScroll.first,
              );
              // Keep the card's badge in frame — scrollUntilVisible alone can
              // leave only the translation visible under the next card.
              await Scrollable.ensureVisible(
                tester.element(find.text(alIkhlas)),
                alignment: 0.2,
              );
              await tester.pump(const Duration(milliseconds: 100));

              DzikirScreen.debugHoldCount(
                tester.element(screen),
                itemIndex: _countItemIndex,
                count: frame,
              );
              await tester.pump();
              await tester.pump(const Duration(milliseconds: 250));
              // Re-align after the badge text changes size (3× → 1/3 → 2/3).
              final badgeFinder = frame == 0 || frame == 3
                  ? find.text('3×')
                  : find.text('$frame/3');
              expect(badgeFinder, findsWidgets);
              await Scrollable.ensureVisible(
                tester.element(find.text(alIkhlas)),
                alignment: 0.2,
              );
              await tester.pump(const Duration(milliseconds: 100));
              expect(badgeFinder.hitTestable(), findsWidgets);

              await expectLater(
                find.byType(MaterialApp),
                matchesGoldenFile(
                  'out/devices/${_device.name}/dzikir-count-$frame$suffix.png',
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
