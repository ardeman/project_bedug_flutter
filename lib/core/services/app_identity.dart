import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Store, debug and sideload identities. Store builds, including TestFlight,
/// keep `com.ardeman.bedug`, so an App Store install replaces TestFlight.
/// Debug/profile installs use the `.debug` suffix so they sit beside the store
/// app; GitHub and other sideload releases use `.github`.
abstract final class AppIdentity {
  static const storeId = 'com.ardeman.bedug';
  static const debugId = 'com.ardeman.bedug.debug';
  static const sideloadId = 'com.ardeman.bedug.github';

  static const storeAppGroup = 'group.com.ardeman.bedug';
  static const debugAppGroup = 'group.com.ardeman.bedug.debug';

  /// GitHub / sideload release (`--dart-define=BEDUG_DISTRIBUTION=github`).
  static const distribution = String.fromEnvironment('BEDUG_DISTRIBUTION');

  static bool get isSideloadRelease => distribution == 'github';

  /// Debug and profile builds, which install beside the store app.
  static bool get isDevInstall => kDebugMode || kProfileMode;

  /// Home-screen and in-app DEBUG marks for debug and profile installs.
  /// Hidden in widget tests so store screenshots and layout checks stay clean.
  /// Profile is included because iOS will not launch a debug Flutter build
  /// from the home screen.
  static bool get showDebugMarker =>
      debugMarkerOverride ?? (isDevInstall && !_inFlutterTest);

  static bool get _inFlutterTest {
    if (const bool.fromEnvironment('FLUTTER_TEST')) return true;
    try {
      return WidgetsBinding.instance.runtimeType.toString().contains(
        'TestWidgetsFlutterBinding',
      );
    } catch (_) {
      return false;
    }
  }

  /// Overrides [showDebugMarker] in tests.
  static bool? debugMarkerOverride;

  static String get applicationId {
    if (isDevInstall) return debugId;
    if (isSideloadRelease) return sideloadId;
    return storeId;
  }

  static String get appGroup => isDevInstall ? debugAppGroup : storeAppGroup;
}
