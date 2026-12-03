import 'dart:convert';

import 'package:bedug/features/mosques/mosques.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('Mosque.fromJson reads name and distance', () {
    final mosque = Mosque.fromJson({
      'id': 'node/1',
      'name': 'Masjid Istiqlal',
      'lat': -6.17,
      'lon': 106.83,
      'distanceMeters': 420,
    });
    expect(mosque.name, 'Masjid Istiqlal');
    expect(mosque.distanceMeters, 420);
  });

  test('Mosque.fromJson treats blank name as unnamed', () {
    final mosque = Mosque.fromJson({
      'id': 'way/2',
      'name': '  ',
      'lat': -6.2,
      'lon': 106.8,
      'distanceMeters': 10,
    });
    expect(mosque.name, isNull);
  });

  test('MosquesClient parses Worker JSON', () async {
    final client = MosquesClient(
      httpClient: MockClient((request) async {
        expect(request.url.path, '/api/mosques');
        expect(request.url.queryParameters['lat'], '-6.2088');
        return http.Response(
          jsonEncode({
            'mosques': [
              {
                'id': 'node/1',
                'name': 'Near',
                'lat': -6.209,
                'lon': 106.846,
                'distanceMeters': 120,
              },
            ],
            'radiusMeters': 2000,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    final list = await client.fetchNearby(lat: -6.2088, lon: 106.8456);
    expect(list, hasLength(1));
    expect(list.single.name, 'Near');
  });

  test('mosqueMapsUri uses Apple Maps on Apple platforms', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final uri = mosqueMapsUri(lat: -6.2, lon: 106.8, label: 'Masjid');
    expect(uri.host, 'maps.apple.com');
    expect(uri.queryParameters['ll'], '-6.2,106.8');
    expect(uri.queryParameters['q'], 'Masjid');
  });

  test('mosqueMapsUri uses geo on Android', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final uri = mosqueMapsUri(lat: -6.2, lon: 106.8, label: 'Masjid');
    expect(uri.scheme, 'geo');
    expect(uri.path, '-6.2,106.8');
  });

  test('mosqueMapsUri uses OpenStreetMap on Linux', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final uri = mosqueMapsUri(lat: -6.2, lon: 106.8, label: 'Masjid');
    expect(uri.host, 'www.openstreetmap.org');
    expect(uri.queryParameters['mlat'], '-6.2');
  });
}
