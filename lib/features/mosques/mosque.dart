import 'package:flutter/foundation.dart';

/// One Muslim place of worship from the Worker / Overpass response.
@immutable
class Mosque {
  final String id;
  final String? name;
  final double lat;
  final double lon;
  final int distanceMeters;

  const Mosque({
    required this.id,
    required this.name,
    required this.lat,
    required this.lon,
    required this.distanceMeters,
  });

  factory Mosque.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final lat = json['lat'];
    final lon = json['lon'];
    final distance = json['distanceMeters'];
    if (id is! String || id.isEmpty) {
      throw const FormatException('mosque missing id');
    }
    if (lat is! num || lon is! num || distance is! num) {
      throw const FormatException('mosque bad coords');
    }
    final name = json['name'];
    return Mosque(
      id: id,
      name: name is String && name.trim().isNotEmpty ? name.trim() : null,
      lat: lat.toDouble(),
      lon: lon.toDouble(),
      distanceMeters: distance.round(),
    );
  }
}
