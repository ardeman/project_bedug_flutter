import 'dart:convert';

import 'package:http/http.dart' as http;

import 'mosque.dart';

/// Fetches nearby mosques through the Bedug Worker Overpass proxy.
class MosquesClient {
  /// Production landing Worker; override in tests or local `wrangler dev`.
  static const defaultBaseUrl = 'https://bedug.ardeman.com';

  MosquesClient({Uri? baseUri, http.Client? httpClient})
    : baseUri = baseUri ?? Uri.parse(defaultBaseUrl),
      _http = httpClient ?? http.Client();

  final Uri baseUri;
  final http.Client _http;

  /// Mosques around [lat], [lon] within the Worker's default radius (2 km).
  Future<List<Mosque>> fetchNearby({
    required double lat,
    required double lon,
  }) async {
    final uri = baseUri.replace(
      path: '/api/mosques',
      queryParameters: {'lat': lat.toString(), 'lon': lon.toString()},
    );
    final response = await _http.get(uri).timeout(const Duration(seconds: 30));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw http.ClientException('mosques ${response.statusCode}', uri);
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw http.ClientException('mosques bad body', uri);
    }
    final list = decoded['mosques'];
    if (list is! List<dynamic>) {
      throw http.ClientException('mosques missing list', uri);
    }
    return [
      for (final item in list)
        if (item is Map<String, dynamic>) Mosque.fromJson(item),
    ];
  }
}
