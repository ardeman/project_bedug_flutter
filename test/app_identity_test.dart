import 'dart:io';

import 'package:bedug/app.dart';
import 'package:bedug/core/providers/locale_provider.dart';
import 'package:bedug/core/services/app_identity.dart';
import 'package:bedug/core/theme/app_tokens.dart';
import 'package:bedug/core/widgets/debug_build_marker.dart';
import 'package:bedug/features/infaq/infaq_provider.dart';
import 'package:bedug/generated/l10n/app_localizations.dart';
import 'package:bedug/home/home_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _read(String path) => File(path).readAsStringSync();

void main() {
  tearDown(() => AppIdentity.debugMarkerOverride = null);

  test('store, debug and sideload IDs stay distinct', () {
    expect(AppIdentity.storeId, 'com.ardeman.bedug');
    expect(AppIdentity.debugId, 'com.ardeman.bedug.debug');
    expect(AppIdentity.sideloadId, 'com.ardeman.bedug.github');
    expect(AppIdentity.debugAppGroup, 'group.com.ardeman.bedug.debug');
  });

  test('TestFlight and the App Store share the store identity', () {
    final store = _read('ios/Flutter/Identity-Store.xcconfig');
    expect(store, contains('BEDUG_BUNDLE_ID = com.ardeman.bedug\n'));
    expect(store, isNot(contains('com.ardeman.bedug.debug')));
    expect(store, isNot(contains('com.ardeman.bedug.github')));

    final iosRelease = _read('ios/Flutter/Release.xcconfig');
    expect(iosRelease, contains('#include "Identity-Store.xcconfig"'));
    expect(iosRelease, isNot(contains('Identity-Debug.xcconfig')));

    expect(
      _read('ios/Flutter/Debug.xcconfig'),
      contains('#include "Identity-Debug.xcconfig"'),
    );
    expect(
      _read('ios/Flutter/Profile.xcconfig'),
      contains('#include "Identity-Debug.xcconfig"'),
    );
    expect(
      'ASSETCATALOG_COMPILER_APPICON_NAME = AppIconDebug;'
          .allMatches(_read('ios/Runner.xcodeproj/project.pbxproj'))
          .length,
      2,
    );
    expect(
      'ASSETCATALOG_COMPILER_APPICON_NAME = AppIconDebug;'
          .allMatches(_read('macos/Runner.xcodeproj/project.pbxproj'))
          .length,
      2,
    );
    expect(
      _read('android/app/src/profile/res/values/strings.xml'),
      contains('Bedug Debug'),
    );

    expect(
      _read('macos/Runner/Configs/AppInfo.xcconfig'),
      contains('PRODUCT_BUNDLE_IDENTIFIER = com.ardeman.bedug\n'),
    );
    expect(
      _read('macos/Runner/Configs/Debug.xcconfig'),
      contains('#include "Identity-Debug.xcconfig"'),
    );
    expect(
      _read('macos/Runner/Configs/Profile.xcconfig'),
      contains('#include "Identity-Debug.xcconfig"'),
    );
    expect(
      _read('macos/Runner/Configs/Release.xcconfig'),
      isNot(contains('Identity-Debug.xcconfig')),
    );

    final gradle = _read('android/app/build.gradle.kts');
    expect(gradle, contains('applicationId = "com.ardeman.bedug"'));
    expect(gradle, contains('if (!buildingBundle || githubDist)'));
  });

  testWidgets('widget tests hide the debug marker by default', (tester) async {
    expect(AppIdentity.showDebugMarker, isFalse);
  });

  testWidgets('debug builds show a strip above the app', (tester) async {
    AppIdentity.debugMarkerOverride = true;
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          infaqStoreProvider.overrideWithValue(null),
        ],
        child: const BedugApp(),
      ),
    );
    await tester.pump();
    final l10n = await AppLocalizations.delegate.load(const Locale('id'));
    expect(find.byType(DebugBuildMarker), findsOneWidget);
    expect(find.text(l10n.debugBuildBanner), findsOneWidget);
    expect(find.byType(Banner), findsNothing);
    expect(
      tester.getTopLeft(find.byType(HomeScreen)).dy,
      greaterThanOrEqualTo(
        tester.getBottomLeft(find.text(l10n.debugBuildBanner)).dy +
            AppSpacing.sm,
      ),
    );
    expect(
      find.ancestor(
        of: find.text(l10n.debugBuildBanner),
        matching: find.byType(IgnorePointer),
      ),
      findsWidgets,
    );
  });

  testWidgets('debug mark stays above the iPhone prayer header', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    AppIdentity.debugMarkerOverride = true;
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    // iPhone 17 portrait safe area: 62 pt top, 34 pt bottom.
    tester.view.padding = const FakeViewPadding(top: 186, bottom: 102);
    tester.view.viewPadding = const FakeViewPadding(top: 186, bottom: 102);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          infaqStoreProvider.overrideWithValue(null),
        ],
        child: const BedugApp(),
      ),
    );
    await tester.pump();
    final l10n = await AppLocalizations.delegate.load(const Locale('id'));
    final pill = tester.getRect(find.text(l10n.debugBuildBanner));
    expect(
      tester.getTopLeft(find.byType(HomeScreen)).dy,
      greaterThanOrEqualTo(pill.bottom + AppSpacing.sm),
    );
    // Liquid-glass lenses use this as the FlutterView shader resolution.
    expect(
      MediaQuery.sizeOf(tester.element(find.byType(HomeScreen))),
      const Size(402, 874),
    );
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('debug marker keeps tour buttons reachable', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    AppIdentity.debugMarkerOverride = true;
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    // iPhone 17 portrait safe area: 62 pt top, 34 pt bottom.
    tester.view.padding = const FakeViewPadding(top: 186, bottom: 102);
    tester.view.viewPadding = const FakeViewPadding(top: 186, bottom: 102);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          infaqStoreProvider.overrideWithValue(null),
        ],
        child: const BedugApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final l10n = await AppLocalizations.delegate.load(const Locale('id'));
    final next = tester.getRect(find.text(l10n.tourNext));
    final skip = tester.getRect(find.text(l10n.tourSkip));
    const screenHeight = 874.0;
    const bottomInset = 34.0;
    expect(next.bottom, lessThanOrEqualTo(screenHeight - bottomInset));
    expect(skip.bottom, lessThanOrEqualTo(screenHeight - bottomInset));
    expect(next.top, greaterThanOrEqualTo(0));
    expect(skip.top, greaterThanOrEqualTo(0));
    await tester.tap(find.text(l10n.tourNext));
    await tester.pump();
    debugDefaultTargetPlatformOverride = null;
  });
}
