import 'dart:math' as math;

/// Data kota/kabupaten Indonesia dari `assets/data/cities.json` (offline).
class IndonesianCity {
  const IndonesianCity({
    required this.id,
    required this.name,
    required this.province,
    required this.latitude,
    required this.longitude,
    required this.utcOffsetHours,
    required this.tzLabel,
  });

  factory IndonesianCity.fromJson(Map<String, dynamic> json) {
    return IndonesianCity(
      id: json['id'] as String,
      name: json['name'] as String,
      province: json['province'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      utcOffsetHours: (json['utcOffsetHours'] as num).toInt(),
      tzLabel: json['tzLabel'] as String,
    );
  }

  final String id;
  final String name;
  final String province;
  final double latitude;
  final double longitude;
  final int utcOffsetHours;
  final String tzLabel;

  /// Jarak perkiraan (km) ke koordinat lain dengan rumus Haversine (offline).
  double distanceKmTo(double otherLat, double otherLng) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRad(otherLat - latitude);
    final dLng = _toRad(otherLng - longitude);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRad(latitude)) *
            math.cos(_toRad(otherLat)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _toRad(double deg) => deg * math.pi / 180.0;
}

/// Lokasi aktif yang disimpan lokal di perangkat (tidak dikirim ke server mana pun).
class SavedLocation {
  const SavedLocation({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.utcOffsetHours,
    required this.tzLabel,
    required this.isFromGps,
    this.province = '',
    this.cityId,
  });

  static const SavedLocation defaultJakarta = SavedLocation(
    name: 'Kota Jakarta',
    province: 'DKI Jakarta',
    latitude: -6.2088,
    longitude: 106.8456,
    utcOffsetHours: 7,
    tzLabel: 'WIB',
    isFromGps: false,
    cityId: 'jakarta',
  );

  factory SavedLocation.fromCity(IndonesianCity city) {
    return SavedLocation(
      name: city.name,
      province: city.province,
      latitude: city.latitude,
      longitude: city.longitude,
      utcOffsetHours: city.utcOffsetHours,
      tzLabel: city.tzLabel,
      isFromGps: false,
      cityId: city.id,
    );
  }

  final String name;
  final String province;
  final double latitude;
  final double longitude;
  final int utcOffsetHours;
  final String tzLabel;
  final bool isFromGps;
  final String? cityId;

  Map<String, dynamic> toJson() => {
        'name': name,
        'province': province,
        'latitude': latitude,
        'longitude': longitude,
        'utcOffsetHours': utcOffsetHours,
        'tzLabel': tzLabel,
        'isFromGps': isFromGps,
        'cityId': cityId,
      };

  factory SavedLocation.fromJson(Map<String, dynamic> json) {
    return SavedLocation(
      name: json['name'] as String,
      province: (json['province'] as String?) ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      utcOffsetHours: (json['utcOffsetHours'] as num).toInt(),
      tzLabel: (json['tzLabel'] as String?) ?? 'WIB',
      isFromGps: (json['isFromGps'] as bool?) ?? false,
      cityId: json['cityId'] as String?,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SavedLocation &&
        other.name == name &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.utcOffsetHours == utcOffsetHours &&
        other.isFromGps == isFromGps &&
        other.cityId == cityId;
  }

  @override
  int get hashCode =>
      Object.hash(name, latitude, longitude, utcOffsetHours, isFromGps, cityId);
}
