// ============================================================================
// models/weather_model.dart
//
// A plain Dart data class (model) representing the weather payload returned
// by the Open-Meteo `/v1/forecast` endpoint when `current_weather=true`.
//
// Open-Meteo JSON snippet (relevant fields):
// {
//   "current_weather": {
//     "temperature": 28.3,
//     "windspeed": 14.2,
//     "weathercode": 2,
//     "time": "2024-01-15T12:00"
//   },
//   "latitude": 12.97,
//   "longitude": 77.59
// }
// ============================================================================

class WeatherData {
  /// Latitude from which the forecast was fetched.
  final double latitude;

  /// Longitude from which the forecast was fetched.
  final double longitude;

  /// Current air temperature in degrees Celsius.
  final double temperature;

  /// Current wind speed in km/h.
  final double windSpeed;

  /// WMO Weather interpretation code (0 = clear sky, 95 = thunderstorm, etc.)
  /// Reference: https://open-meteo.com/en/docs#weathervariables
  final int weatherCode;

  /// ISO 8601 timestamp of the current weather observation.
  final String time;

  const WeatherData({
    required this.latitude,
    required this.longitude,
    required this.temperature,
    required this.windSpeed,
    required this.weatherCode,
    required this.time,
  });

  // ── Factory: parse directly from Open-Meteo JSON map ──────────────────────
  factory WeatherData.fromJson(Map<String, dynamic> json) {
    // Open-Meteo nests current weather under the 'current_weather' key.
    final current = json['current_weather'] as Map<String, dynamic>;

    return WeatherData(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      temperature: (current['temperature'] as num).toDouble(),
      windSpeed: (current['windspeed'] as num).toDouble(),
      weatherCode: (current['weathercode'] as num).toInt(),
      time: current['time'] as String,
    );
  }

  // ── Utility: human-readable description from WMO weather code ─────────────
  /// Maps the integer weatherCode to a short descriptive string.
  /// This is a simplified subset — extend as needed.
  String get weatherDescription {
    if (weatherCode == 0) return 'Clear Sky';
    if (weatherCode <= 2) return 'Partly Cloudy';
    if (weatherCode == 3) return 'Overcast';
    if (weatherCode <= 49) return 'Fog';
    if (weatherCode <= 59) return 'Drizzle';
    if (weatherCode <= 69) return 'Rain';
    if (weatherCode <= 79) return 'Snow / Sleet';
    if (weatherCode <= 84) return 'Rain Showers';
    if (weatherCode <= 94) return 'Snow Showers';
    if (weatherCode <= 99) return '⛈ Thunderstorm';
    return 'Unknown';
  }

  // ── Utility: emoji icon from WMO code ─────────────────────────────────────
  String get weatherEmoji {
    if (weatherCode == 0) return '☀️';
    if (weatherCode <= 2) return '⛅';
    if (weatherCode == 3) return '☁️';
    if (weatherCode <= 49) return '🌫️';
    if (weatherCode <= 59) return '🌦️';
    if (weatherCode <= 69) return '🌧️';
    if (weatherCode <= 79) return '❄️';
    if (weatherCode <= 84) return '🌦️';
    if (weatherCode <= 99) return '⛈️';
    return '🌡️';
  }

  @override
  String toString() => 'WeatherData(lat=$latitude, lon=$longitude, '
      'temp=$temperature°C, wind=${windSpeed}km/h, code=$weatherCode)';
}
