// lib/core/services/location_service.dart

import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationService {
  /// Request location permission. Returns true if granted.
  static Future<bool> requestPermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  /// Get current GPS position. Returns null if unavailable.
  static Future<Position?> getCurrentPosition() async {
    final granted = await requestPermission();
    if (!granted) return null;
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );
    } catch (_) {
      return null;
    }
  }

  /// Returns address map with keys: city, state, address, latitude, longitude.
  /// Returns null if location is unavailable or permission denied.
  static Future<Map<String, String>?> getCurrentAddress() async {
    try {
      final position = await getCurrentPosition();
      if (position == null) return null;

      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isEmpty) return null;

      final place = placemarks.first;
      final city = place.locality?.isNotEmpty == true
          ? place.locality!
          : place.subAdministrativeArea ?? '';
      final state = place.administrativeArea ?? '';

      final addressParts = [
        place.street,
        place.subLocality,
        place.locality,
        place.administrativeArea,
      ].where((s) => s != null && s.isNotEmpty).toList();

      return {
        'city': city,
        'state': state,
        'address': addressParts.join(', '),
        'latitude': position.latitude.toString(),
        'longitude': position.longitude.toString(),
      };
    } catch (_) {
      return null;
    }
  }
}
