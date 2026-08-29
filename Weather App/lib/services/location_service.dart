// ============================================================================
// services/location_service.dart
//
// Wraps the `geolocator` package to:
//   1. Request the appropriate runtime location permission.
//   2. Return the device's current GPS coordinates as a (lat, lon) record.
//
// Throws descriptive exceptions so the calling Riverpod provider can surface
// meaningful error messages to the UI (rather than a raw PlatformException).
// ============================================================================

import 'package:geolocator/geolocator.dart';

class LocationService {
  // Private constructor — use the static method directly.
  const LocationService._();

  // ── Public API ─────────────────────────────────────────────────────────────

  /// Requests permission (if needed) and returns the device's current position.
  ///
  /// Throws a [LocationException] with a human-readable message on failure.
  static Future<({double latitude, double longitude})>
      getCurrentPosition() async {
    // 1. Check if location services are enabled at the OS level.
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationException(
        'Location services are disabled. '
        'Please enable GPS in your device settings.',
      );
    }

    // 2. Check / request the location permission.
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      // This triggers the OS permission dialog on Android / iOS.
      permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.denied) {
        throw const LocationException(
          'Location permission denied. '
          'Please grant permission to use this feature.',
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // User has permanently blocked permission — must go to Settings.
      throw const LocationException(
        'Location permission permanently denied. '
        'Please open Settings and grant location access.',
      );
    }

    // 3. Fetch the actual GPS position.
    //    - accuracy: medium for a good balance of speed vs. battery.
    //    - timeLimit: 15 s to prevent the app from hanging on cold starts.
    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.medium,
      timeLimit: const Duration(seconds: 15),
    );

    return (latitude: position.latitude, longitude: position.longitude);
  }
}

// ── Custom exception ───────────────────────────────────────────────────────

/// Thrown by [LocationService] when GPS access is unavailable.
class LocationException implements Exception {
  final String message;
  const LocationException(this.message);

  @override
  String toString() => 'LocationException: $message';
}
