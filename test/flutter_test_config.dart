import 'dart:async';

import 'package:bedug/core/services/app_identity.dart';

/// Hide the debug strip in widget tests so taps and layouts match release.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  AppIdentity.debugMarkerOverride = false;
  await testMain();
}
