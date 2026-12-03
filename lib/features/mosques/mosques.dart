import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../core/services/prayer_service.dart';
import 'mosque.dart';
import 'mosques_client.dart';

export 'mosque.dart';
export 'mosques_client.dart';
export 'mosques_maps.dart';

final mosquesHttpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final mosquesClientProvider = Provider<MosquesClient>((ref) {
  return MosquesClient(httpClient: ref.watch(mosquesHttpClientProvider));
});

/// Nearby mosques for the current prayer coordinates, or null when location
/// is not ready yet.
final nearbyMosquesProvider = FutureProvider.autoDispose<List<Mosque>?>((
  ref,
) async {
  final times = ref.watch(prayerProvider).times;
  if (times == null) return null;
  final coords = times.coordinates;
  final client = ref.watch(mosquesClientProvider);
  return client.fetchNearby(lat: coords.latitude, lon: coords.longitude);
});
