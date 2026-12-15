import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:nurani/core/location/city_model.dart';

const String kCitiesAssetPath = 'assets/data/cities.json';

/// Memuat dan mencari daftar kota/kabupaten Indonesia secara offline.
class CityRepository {
  CityRepository({AssetBundle? assetBundle})
      : _assetBundle = assetBundle ?? rootBundle;

  final AssetBundle _assetBundle;
  List<IndonesianCity>? _cache;

  Future<List<IndonesianCity>> getAllCities() async {
    if (_cache != null) return _cache!;
    final raw = await _assetBundle.loadString(kCitiesAssetPath);
    final decoded = jsonDecode(raw) as List<dynamic>;
    _cache = decoded
        .map((e) => IndonesianCity.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    return _cache!;
  }

  Future<List<IndonesianCity>> searchCities(String query) async {
    final cities = await getAllCities();
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return cities;
    return cities
        .where(
          (c) =>
              c.name.toLowerCase().contains(trimmed) ||
              c.province.toLowerCase().contains(trimmed),
        )
        .toList(growable: false);
  }

  /// Menemukan kota terdekat dari koordinat GPS secara 100% offline
  /// tanpa reverse-geocoding internet.
  Future<IndonesianCity> findNearestCity(double lat, double lng) async {
    final cities = await getAllCities();
    var nearest = cities.first;
    var bestDistance = nearest.distanceKmTo(lat, lng);
    for (var i = 1; i < cities.length; i++) {
      final candidate = cities[i];
      final dist = candidate.distanceKmTo(lat, lng);
      if (dist < bestDistance) {
        bestDistance = dist;
        nearest = candidate;
      }
    }
    return nearest;
  }
}
