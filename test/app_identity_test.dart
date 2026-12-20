import 'dart:io';

import 'package:bedug/app.dart';
import 'package:bedug/core/providers/locale_provider.dart';
import 'package:bedug/core/services/app_identity.dart';
import 'package:bedug/core/widgets/debug_build_marker.dart';
import 'package:bedug/features/infaq/infaq_provider.dart';
import 'package:bedug/generated/l10n/app_localizations.dart';
import 'package:bedug/home/home_screen.dart';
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
      greaterThan(tester.getBottomLeft(find.text(l10n.debugBuildBanner)).dy),
    );
  });
}
