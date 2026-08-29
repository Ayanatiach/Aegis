// ============================================================================
// services/supabase_service.dart
//
// ARCHITECTURE STUB — Connect your real Supabase PostGIS backend here later.
//
// This class intentionally contains method STUBS so you can:
//   a) Drop in your Supabase client initialization without touching the rest
//      of the codebase.
//   b) Demonstrate the backend architecture to hackathon judges today.
//
// When you're ready to go live:
//   1. Add `supabase_flutter` to pubspec.yaml.
//   2. Call `Supabase.initialize(url: ..., anonKey: ...)` in main().
//   3. Replace the TODO bodies below with your actual RPC calls.
//
// Your Supabase PostGIS function should look like:
//   CREATE OR REPLACE FUNCTION check_disaster_polygon(
//     user_lat FLOAT, user_lon FLOAT
//   )
//   RETURNS TABLE(zone_id UUID, zone_name TEXT, severity TEXT)
//   LANGUAGE sql AS $$
//     SELECT id, name, severity
//     FROM disaster_zones
//     WHERE ST_Contains(geom, ST_SetSRID(ST_Point(user_lon, user_lat), 4326));
//   $$;
// ============================================================================

/// Represents a geo-fenced disaster zone returned by the PostGIS backend.
class DisasterZone {
  final String zoneId;
  final String zoneName;
  final String severity; // e.g., 'LOW', 'MEDIUM', 'HIGH', 'CRITICAL'

  const DisasterZone({
    required this.zoneId,
    required this.zoneName,
    required this.severity,
  });

  // Construct from Supabase RPC response row
  factory DisasterZone.fromMap(Map<String, dynamic> map) {
    return DisasterZone(
      zoneId: map['zone_id'] as String,
      zoneName: map['zone_name'] as String,
      severity: map['severity'] as String,
    );
  }
}

class SupabaseService {
  // ── Initialization ─────────────────────────────────────────────────────────
  //
  // TODO: Replace with your real Supabase credentials when ready.
  //
  // static const String _supabaseUrl = 'https://YOUR_PROJECT.supabase.co';
  // static const String _supabaseKey = 'YOUR_ANON_OR_SERVICE_KEY';
  //
  // Call this in main() before runApp():
  //   await SupabaseService.initialize();
  //
  static Future<void> initialize() async {
    // TODO: Uncomment and fill in when supabase_flutter is added.
    //
    // await Supabase.initialize(
    //   url: _supabaseUrl,
    //   anonKey: _supabaseKey,
    // );

    // For now, just log that the stub was called.
    // ignore: avoid_print
    print('[SupabaseService] initialize() stub called — no-op until connected.');
  }

  // ── Core Method Stub ───────────────────────────────────────────────────────

  /// Checks whether the user's coordinates fall inside any active disaster
  /// polygon stored in the Supabase PostGIS `disaster_zones` table.
  ///
  /// Returns a list of [DisasterZone]s the user is inside (may be empty).
  /// Returns `null` if the service is not yet connected / stubbed out.
  ///
  /// ── Integration steps (PostGIS): ──────────────────────────────────────────
  /// 1. Ensure `supabase_flutter` is initialized.
  /// 2. Replace the stub body with:
  ///
  ///    final client = Supabase.instance.client;
  ///    final response = await client.rpc(
  ///      'check_disaster_polygon',
  ///      params: {'user_lat': latitude, 'user_lon': longitude},
  ///    );
  ///    return (response as List)
  ///        .map((row) => DisasterZone.fromMap(row))
  ///        .toList();
  Future<List<DisasterZone>?> checkUserInsideDisasterPolygon(
    double latitude,
    double longitude,
  ) async {
    // ── STUB — returns null to signal "not connected yet" ──────────────────
    // ignore: avoid_print
    print(
      '[SupabaseService] checkUserInsideDisasterPolygon('
      'lat=$latitude, lon=$longitude) — stub, returning null.',
    );

    // TODO: Remove this return and replace with the RPC call above.
    return null;
  }

  // ── Additional Stubs (for future development) ──────────────────────────────

  /// Submits a disaster report from this user to the backend.
  ///
  /// Useful for crowd-sourcing real-time hazard reports.
  Future<void> submitDisasterReport({
    required double latitude,
    required double longitude,
    required String reportType, // e.g., 'FLOOD', 'FIRE', 'EARTHQUAKE'
    String? description,
  }) async {
    // TODO: await client.from('disaster_reports').insert({...});
    // ignore: avoid_print
    print('[SupabaseService] submitDisasterReport() — stub, no-op.');
  }

  /// Fetches the latest disaster alerts broadcast by authorities.
  ///
  /// Pair with a Supabase Realtime channel for push notifications.
  Future<List<Map<String, dynamic>>> getActiveAlerts() async {
    // TODO: return await client.from('disaster_alerts').select().execute();
    // ignore: avoid_print
    print('[SupabaseService] getActiveAlerts() — stub, returning [].');
    return [];
  }
}
