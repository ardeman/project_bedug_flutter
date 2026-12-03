import 'package:flutter/foundation.dart';

import '../../core/design/platform_capabilities.dart';

/// External maps deep link for a mosque coordinate.
///
/// Apple → Apple Maps; Android → `geo:`; desktop/web → OpenStreetMap.org.
Uri mosqueMapsUri({
  required double lat,
  required double lon,
  required String label,
}) {
  final safeLabel = label.trim().isEmpty ? 'Mosque' : label.trim();
  if (PlatformCapabilities.isApple) {
    return Uri.https('maps.apple.com', '/', {
      'll': '$lat,$lon',
      'q': safeLabel,
    });
  }
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return Uri(
      scheme: 'geo',
      path: '$lat,$lon',
      queryParameters: {'q': '$lat,$lon($safeLabel)'},
    );
  }
  return Uri.parse(
    'https://www.openstreetmap.org/?mlat=$lat&mlon=$lon#map=17/$lat/$lon',
  );
}
