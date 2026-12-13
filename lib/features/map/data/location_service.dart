import 'package:geolocator/geolocator.dart';

enum LocationAccessStatus {
  granted,
  denied,
  deniedForever,
  serviceDisabled,
}

class LocationResult {
  const LocationResult({
    required this.status,
    this.latitude,
    this.longitude,
  });

  final LocationAccessStatus status;
  final double? latitude;
  final double? longitude;
}

/// Handles GPS permissions and coordinate retrieval with graceful fallback.
class LocationService {
  Future<LocationResult> getCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return const LocationResult(status: LocationAccessStatus.serviceDisabled);
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      return const LocationResult(status: LocationAccessStatus.denied);
    }

    if (permission == LocationPermission.deniedForever) {
      return const LocationResult(status: LocationAccessStatus.deniedForever);
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 10),
      ),
    );
    return LocationResult(
      status: LocationAccessStatus.granted,
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }
}
