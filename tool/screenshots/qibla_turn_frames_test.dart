// Captures Qibla compass turn steps for the landing page's scroll scrub from
// the real Worship card (iPhone portrait), in Indonesian and English:
//
//   flutter test tool/screenshots/qibla_turn_frames_test.dart --update-goldens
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
import 'package:bedug/core/utils/qibla_utils.dart';
import 'package:bedug/features/qibla/widgets/qibla_card.dart';
import 'package:bedug/generated/l10n/app_localizations.dart';
import 'package:bedug/home/home_screen.dart';
import 'package:clock/clock.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Turn from facing north into the Jakarta Qibla (~0.4° steps).
const _turnFrames = 162;

const _device = (
  name: 'iphone',
  size: Size(402, 874),
  ratio: 3.0,
  insets: EdgeInsets.only(top: 62, bottom: 34),
);

/// Afternoon sample clock (same as the store Qibla slides).
final _now = DateTime(2026, 11, 5, 14, 40);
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

/// Heading for [frame]: north-up at frame 0, then the shortest turn onto [qibla].
double _headingForFrame(int frame, double qibla) {
  final t = frame / (_turnFrames - 1);
  // Jakarta's Qibla is ~65° west of north; take that short arc, not the long way.
  final delta = relativeAngle(0, qibla);
  final heading = delta * t;
  return heading < 0 ? heading + 360 : heading;
}

void main() {
  setUpAll(_loadFonts);
  SelectionFeedback.debugOverride = () {};

  final qibla = qiblaBearing(_jakarta);

  for (final language in ['id', 'en']) {
    final suffix = language == 'id' ? '-id' : '';
    group('turn iphone $language', () {
      for (var frame = 0; frame < _turnFrames; frame++) {
        testWidgets('qibla-turn-$frame', (tester) async {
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
            });
            final prefs = await SharedPreferences.getInstance();
            final times = PrayerTimes(
              _jakarta,
              DateComponents(_now.year, _now.month, _now.day),
              AppCalculationMethod.kemenag.getParameters(),
            );
            final heading = _headingForFrame(frame, qibla);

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
                    compassEventsProvider.overrideWithValue(
                      Stream.value(
                        CompassEvent.fromList([heading, heading, 10.0]),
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

              expect(find.byType(QiblaCard), findsOneWidget);
              // Stay at the natural top inset — ensureVisible centers the
              // dial under the glass "Worship" title.
              await tester.pump(const Duration(milliseconds: 100));

              final error = relativeAngle(heading, qibla).abs();
              if (error <= 3) {
                expect(find.text(l10n.qiblaFacing), findsOneWidget);
              } else {
                expect(find.text(l10n.qiblaRotateHint), findsOneWidget);
              }

              await expectLater(
                find.byType(MaterialApp),
                matchesGoldenFile(
                  'out/devices/${_device.name}/qibla-turn-$frame$suffix.png',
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
