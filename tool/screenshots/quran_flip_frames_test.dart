// Captures mushaf page-turn frames for the landing page's scroll scrub from
// the real reader (iPhone portrait + iPad landscape), in Indonesian and
// English:
//
//   flutter test tool/screenshots/quran_flip_frames_test.dart --update-goldens
//   site/screens.sh
//
// Not part of the Checks.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';

import 'package:bedug/core/design/glass_accessibility.dart';
import 'package:bedug/core/providers/locale_provider.dart';
import 'package:bedug/core/theme/app_theme.dart';
import 'package:bedug/core/theme/app_theme_scope.dart';
import 'package:bedug/features/quran/quran_mushaf.dart';
import 'package:bedug/features/quran/quran_reader_screen.dart';
import 'package:bedug/generated/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Held mid-turn poses (dense enough for a smooth scroll scrub), then the
/// next page at rest as the last frame. Turn is 0…1 towards the next page.
final _turns = <double>[for (var i = 0; i < 80; i++) i / 79 * 0.96];

const _devices = <({String name, Size size, double ratio, EdgeInsets insets})>[
  (
    name: 'iphone',
    size: Size(402, 874),
    ratio: 3,
    insets: EdgeInsets.only(top: 62, bottom: 34),
  ),
  (
    name: 'ipad',
    size: Size(1376, 1032),
    ratio: 2,
    insets: EdgeInsets.only(top: 24, bottom: 20),
  ),
];

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 40; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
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

  for (final language in ['id', 'en']) {
    final suffix = language == 'id' ? '-id' : '';
    for (final d in _devices) {
      group('flip ${d.name} $language', () {
        for (var frame = 0; frame <= _turns.length; frame++) {
          testWidgets('quran-flip-$frame', (tester) async {
            debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
            tester.view.physicalSize = d.size * d.ratio;
            tester.view.devicePixelRatio = d.ratio;
            final insets = FakeViewPadding(
              left: d.insets.left * d.ratio,
              top: d.insets.top * d.ratio,
              right: d.insets.right * d.ratio,
              bottom: d.insets.bottom * d.ratio,
            );
            tester.view.padding = insets;
            tester.view.viewPadding = insets;
            addTearDown(tester.view.reset);

            try {
              rootBundle.clear();
              SharedPreferences.setMockInitialValues({
                'app_locale': language,
                'quran_page_mode': true,
              });
              final prefs = await SharedPreferences.getInstance();

              await tester.pumpWidget(
                ProviderScope(
                  overrides: [
                    sharedPreferencesProvider.overrideWithValue(prefs),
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
                    home: const QuranReaderScreen(surah: 1, initialAyah: 1),
                    builder: (context, child) => GlassAccessibilityScope(
                      settings: GlassAccessibility.standard,
                      child: AppThemeScope(child: child!),
                    ),
                  ),
                ),
              );
              await _settle(tester);

              final mushaf = find.byType(QuranMushafView);
              if (mushaf.evaluate().isEmpty) {
                // Asset load can lag after rootBundle.clear().
                await _settle(tester);
              }
              expect(mushaf, findsOneWidget);

              if (frame >= _turns.length) {
                await tester.fling(mushaf, const Offset(420, 0), 2200);
                await _settle(tester);
              } else if (_turns[frame] > 0) {
                QuranMushafView.debugHoldTurn(
                  tester.element(mushaf),
                  turn: _turns[frame],
                );
                await tester.pump();
              }

              await expectLater(
                find.byType(MaterialApp),
                matchesGoldenFile(
                  'out/devices/${d.name}/quran-flip-$frame$suffix.png',
                ),
              );
            } finally {
              debugDefaultTargetPlatformOverride = null;
            }
          });
        }
      });
    }
  }
}
