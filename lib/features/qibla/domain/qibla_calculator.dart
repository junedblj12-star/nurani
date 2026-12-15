import 'dart:math' as math;

import 'package:adhan/adhan.dart';

enum CompassAccuracyLevel {
  high,
  medium,
  low,
  unknown,
}

enum CardinalDirection {
  north,
  northEast,
  east,
  southEast,
  south,
  southWest,
  west,
  northWest,
}

class QiblaReading {
  const QiblaReading({
    required this.bearingDegrees,
    required this.distanceToKaabaKm,
    required this.cardinalDirection,
  });

  /// Sudut arah kiblat dalam derajat searah jarum jam dari Utara sejati (0..360).
  final double bearingDegrees;

  /// Jarak perkiraan dari lokasi aktif ke Ka'bah (km) secara offline.
  final double distanceToKaabaKm;

  final CardinalDirection cardinalDirection;
}

/// Perhitungan sudut kiblat offline menggunakan kelas [Qibla] dari `adhan`.
abstract final class QiblaCalculator {
  static const double kaabaLatitude = 21.422487;
  static const double kaabaLongitude = 39.826206;
  static const double alignmentToleranceDegrees = 3.0;

  static QiblaReading calculate({
    required double latitude,
    required double longitude,
  }) {
    final rawDirection = Qibla(Coordinates(latitude, longitude)).direction;
    final normalized = normalizeDegrees(rawDirection);
    final distanceKm = _haversineKm(
      latitude,
      longitude,
      kaabaLatitude,
      kaabaLongitude,
    );
    return QiblaReading(
      bearingDegrees: normalized,
      distanceToKaabaKm: distanceKm,
      cardinalDirection: cardinalFromDegrees(normalized),
    );
  }

  /// Menormalkan sudut ke rentang `[0, 360)`.
  static double normalizeDegrees(double degrees) {
    final mod = degrees % 360.0;
    return mod < 0 ? mod + 360.0 : mod;
  }

  /// Selisih sudut terpendek bertanda `-180..+180` dari heading perangkat ke kiblat.
  /// Nilai positif = putar searah jarum jam (kanan); negatif = berlawanan (kiri).
  static double relativeDeltaDegrees({
    required double qiblaBearing,
    required double deviceHeading,
  }) {
    var delta = normalizeDegrees(qiblaBearing - deviceHeading);
    if (delta > 180.0) {
      delta -= 360.0;
    }
    return delta;
  }

  static bool isAligned({
    required double qiblaBearing,
    required double deviceHeading,
  }) {
    return relativeDeltaDegrees(
          qiblaBearing: qiblaBearing,
          deviceHeading: deviceHeading,
        ).abs() <=
        alignmentToleranceDegrees;
  }

  static CompassAccuracyLevel classifyAccuracy(double? accuracyDegrees) {
    if (accuracyDegrees == null || accuracyDegrees < 0) {
      return CompassAccuracyLevel.unknown;
    }
    if (accuracyDegrees <= 15.0) return CompassAccuracyLevel.high;
    if (accuracyDegrees <= 35.0) return CompassAccuracyLevel.medium;
    return CompassAccuracyLevel.low;
  }

  static CardinalDirection cardinalFromDegrees(double degrees) {
    final norm = normalizeDegrees(degrees);
    final sector = ((norm + 22.5) ~/ 45) % 8;
    return CardinalDirection.values[sector];
  }

  static double _haversineKm(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const r = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLng = _toRad(lng2 - lng1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRad(lat1)) *
            math.cos(_toRad(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  static double _toRad(double deg) => deg * math.pi / 180.0;
}
