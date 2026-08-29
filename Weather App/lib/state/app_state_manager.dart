// ============================================================================
// state/app_state_manager.dart
//
// All Riverpod providers live here. This is the single source of truth for:
//
//   1. [appModeProvider]   — Enum tracking NORMAL vs EMERGENCY mode.
//   2. [weatherProvider]   — AsyncNotifier that orchestrates the full
//                            GPS → API data pipeline.
//
// Separating state here means views are "dumb" — they only read providers and
// call notifier methods. No business logic lives in widgets.
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/weather_model.dart';
import '../services/location_service.dart';
import '../services/weather_service.dart';
import '../services/supabase_service.dart';

// ── 1. App Mode Enum ──────────────────────────────────────────────────────────

/// The two states the application can be in.
enum AppMode {
  /// Normal operation — shows live weather data.
  normal,

  /// Emergency / disaster mode — shows SOS UI with high contrast.
  emergency,
}

// ── 2. App Mode Provider ──────────────────────────────────────────────────────

/// A [StateNotifier] that holds the current [AppMode] and exposes a
/// `toggle()` method to flip between modes.
class AppModeNotifier extends StateNotifier<AppMode> {
  AppModeNotifier() : super(AppMode.normal);

  /// Flip between [AppMode.normal] and [AppMode.emergency].
  /// Called by the "Trigger Disaster" FAB in the UI.
  void toggle() {
    state = state == AppMode.normal ? AppMode.emergency : AppMode.normal;
  }

  /// Directly set [AppMode.emergency] — call this when the Supabase
  /// PostGIS check confirms the user is inside a disaster polygon.
  void setEmergency() => state = AppMode.emergency;

  /// Return to normal mode once the user is clear of disaster zones.
  void setNormal() => state = AppMode.normal;
}

/// The global provider for app mode. Consumed by [HomeScreen] to decide
/// which view to render.
final appModeProvider = StateNotifierProvider<AppModeNotifier, AppMode>(
  (ref) => AppModeNotifier(),
);

// ── 3. Weather AsyncNotifier ──────────────────────────────────────────────────

/// Manages the full async pipeline:
///   GPS location → Open-Meteo API → WeatherData
///
/// Uses [AsyncNotifier] so the UI automatically gets loading/error/data states
/// via AsyncValue<WeatherData> — no manual setState() needed.
class WeatherNotifier extends AsyncNotifier<WeatherData> {
  // Service instances (could be injected via provider for testing)
  final _weatherService = WeatherService();
  final _supabaseService = SupabaseService();

  /// Called once by Riverpod when this notifier is first read.
  /// Immediately kicks off the fetch pipeline.
  @override
  Future<WeatherData> build() async {
    return _fetchWeatherData();
  }

  // ── Core Pipeline ──────────────────────────────────────────────────────────

  /// Orchestrates the full data pipeline:
  ///   1. Get GPS coordinates via [LocationService].
  ///   2. Call Open-Meteo via [WeatherService].
  ///   3. (Stub) Check Supabase PostGIS for disaster zones.
  ///   4. If inside a zone → auto-trigger emergency mode.
  ///
  /// Sets [state] to AsyncLoading → AsyncData or AsyncError.
  Future<WeatherData> _fetchWeatherData() async {
    // Step 1 — GPS
    final position = await LocationService.getCurrentPosition();
    final lat = position.latitude;
    final lon = position.longitude;

    // Step 2 — Weather API
    final weatherData = await _weatherService.fetchWeather(
      latitude: lat,
      longitude: lon,
    );

    // Step 3 — PostGIS check (STUB — returns null until Supabase is wired)
    // When connected, this will return a list of disaster zones.
    // If non-empty, we auto-flip to emergency mode.
    final zones = await _supabaseService.checkUserInsideDisasterPolygon(
      lat,
      lon,
    );

    if (zones != null && zones.isNotEmpty) {
      // ── Auto emergency trigger from backend ──────────────────────────────
      // We can't call ref.read() inside the notifier directly during build,
      // so we schedule it as a micro-task after the state is set.
      Future.microtask(() {
        ref.read(appModeProvider.notifier).setEmergency();
      });
    }

    return weatherData;
  }

  // ── Public refresh method ──────────────────────────────────────────────────

  /// Call this to re-fetch weather data (e.g., on a pull-to-refresh).
  Future<void> refresh() async {
    // Set loading state so the UI shows a spinner.
    state = const AsyncLoading();
    // Re-run the pipeline and update state.
    state = await AsyncValue.guard(_fetchWeatherData);
  }
}

/// The global provider for weather data.
/// Consumed by [NormalModeView] to display temperature, wind speed, etc.
final weatherProvider = AsyncNotifierProvider<WeatherNotifier, WeatherData>(
  WeatherNotifier.new,
);
