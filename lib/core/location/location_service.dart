import 'package:geolocator/geolocator.dart';
import 'package:nurani/core/location/city_model.dart';
import 'package:nurani/core/location/city_repository.dart';
import 'package:permission_handler/permission_handler.dart';

enum LocationFetchStatus {
  success,
  permissionDenied,
  permissionPermanentlyDenied,
  serviceDisabled,
  error,
}

class LocationFetchResult {
  const LocationFetchResult({
    required this.status,
    this.location,
  });

  final LocationFetchStatus status;
  final SavedLocation? location;
}

/// Layanan pengambilan lokasi manual saat aplikasi dipakai (coarse location,
/// tanpa pelacakan background dan tanpa mengirim koordinat ke server).
class LocationService {
  LocationService(this._cityRepository);

  final CityRepository _cityRepository;

  Future<LocationFetchResult> fetchCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationFetchResult(
          status: LocationFetchStatus.serviceDisabled,
        );
      }

      var status = await Permission.locationWhenInUse.status;
      if (status.isDenied) {
        status = await Permission.locationWhenInUse.request();
      }
      if (status.isPermanentlyDenied) {
        return const LocationFetchResult(
          status: LocationFetchStatus.permissionPermanentlyDenied,
        );
      }
      if (!status.isGranted) {
        return const LocationFetchResult(
          status: LocationFetchStatus.permissionDenied,
        );
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 12),
        ),
      );

      final nearest = await _cityRepository.findNearestCity(
        pos.latitude,
        pos.longitude,
      );

      final deviceOffsetHours = DateTime.now().timeZoneOffset.inHours;
      final utcOffset = (deviceOffsetHours >= 7 && deviceOffsetHours <= 9)
          ? deviceOffsetHours
          : nearest.utcOffsetHours;
      final tzLabel = switch (utcOffset) {
        7 => 'WIB',
        8 => 'WITA',
        9 => 'WIT',
        _ => nearest.tzLabel,
      };

      return LocationFetchResult(
        status: LocationFetchStatus.success,
        location: SavedLocation(
          name: nearest.name,
          province: nearest.province,
          latitude: pos.latitude,
          longitude: pos.longitude,
          utcOffsetHours: utcOffset,
          tzLabel: tzLabel,
          isFromGps: true,
          cityId: nearest.id,
        ),
      );
    } catch (_) {
      return const LocationFetchResult(status: LocationFetchStatus.error);
    }
  }
}
