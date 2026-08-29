// ============================================================================
// services/weather_service.dart
//
// Makes HTTP GET requests to the FREE Open-Meteo forecast API.
//
// Endpoint: https://api.open-meteo.com/v1/forecast
//
// NO API KEY REQUIRED — Open-Meteo is free and open-source.
//
// Sample request:
//   GET https://api.open-meteo.com/v1/forecast
//       ?latitude=12.97
//       &longitude=77.59
//       &current_weather=true
//       &temperature_unit=celsius
//       &windspeed_unit=kmh
//
// Sample successful response:
//   {
//     "latitude": 12.97,
//     "longitude": 77.59,
//     "current_weather": {
//       "temperature": 28.3,
//       "windspeed": 14.2,
//       "weathercode": 2,
//       "time": "2024-01-15T12:00"
//     }
//   }
// ============================================================================

import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/weather_model.dart';

class WeatherService {
  // ── Constants ──────────────────────────────────────────────────────────────

  /// Open-Meteo base URL — no API key needed.
  static const String _baseUrl = 'https://api.open-meteo.com/v1/forecast';

  // Inject the http.Client so we can swap in a MockClient during tests.
  final http.Client _client;

  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  // ── Public API ─────────────────────────────────────────────────────────────

  /// Fetches the current weather for [latitude] / [longitude].
  ///
  /// Returns a [WeatherData] object on success.
  /// Throws a [WeatherServiceException] on network / API errors.
  Future<WeatherData> fetchWeather({
    required double latitude,
    required double longitude,
  }) async {
    // 1. Build the URI with query parameters.
    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {
        'latitude': latitude.toStringAsFixed(4),
        'longitude': longitude.toStringAsFixed(4),
        'current_weather': 'true',
        'temperature_unit': 'celsius',
        'windspeed_unit': 'kmh',
        // Ask for UTC timezone so timestamps are unambiguous.
        'timezone': 'UTC',
      },
    );

    try {
      // 2. Make the GET request with a timeout guard.
      final response = await _client.get(uri).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw const WeatherServiceException(
          'Request timed out. Check your internet connection.',
        ),
      );

      // 3. Check the HTTP status code.
      if (response.statusCode != 200) {
        throw WeatherServiceException(
          'API returned HTTP ${response.statusCode}: ${response.body}',
        );
      }

      // 4. Decode the JSON body.
      final json = jsonDecode(response.body) as Map<String, dynamic>;

      // 5. Validate that 'current_weather' key is present.
      //    If the API response is malformed, this will throw clearly.
      if (!json.containsKey('current_weather')) {
        throw const WeatherServiceException(
          'API response missing "current_weather" field.',
        );
      }

      // 6. Parse and return the model.
      return WeatherData.fromJson(json);

    } on WeatherServiceException {
      // Re-throw our own typed exceptions unchanged.
      rethrow;
    } catch (e) {
      // Wrap unexpected errors (SocketException, FormatException, etc.)
      throw WeatherServiceException('Unexpected error: $e');
    }
  }
}

// ── Custom exception ───────────────────────────────────────────────────────

/// Thrown by [WeatherService] for any API / network failure.
class WeatherServiceException implements Exception {
  final String message;
  const WeatherServiceException(this.message);

  @override
  String toString() => 'WeatherServiceException: $message';
}
