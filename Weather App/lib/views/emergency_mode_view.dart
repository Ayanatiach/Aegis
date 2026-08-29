// ============================================================================
// views/emergency_mode_view.dart
//
// Displayed when AppMode == emergency.
//
// DESIGN INTENT: High-contrast, visually alarming. The pulsing animation
// makes the emergency state unmistakable during a hackathon demo.
//
// What this screen shows:
//   - Giant SOS text with a pulsing red animation
//   - Simulated emergency actions (call 112, share location)
//   - Current GPS coordinates re-read from the last known weather data
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/app_state_manager.dart';

class EmergencyModeView extends ConsumerStatefulWidget {
  const EmergencyModeView({super.key});

  @override
  ConsumerState<EmergencyModeView> createState() => _EmergencyModeViewState();
}

class _EmergencyModeViewState extends ConsumerState<EmergencyModeView>
    with SingleTickerProviderStateMixin {
  // ── Pulsing animation controller ──────────────────────────────────────────
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    // Create a repeating scale animation for the SOS pulsing effect.
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Read location from the last successful weather fetch.
    final weatherAsync = ref.watch(weatherProvider);
    final latLon = weatherAsync.when(
      data: (w) =>
          'Lat: ${w.latitude.toStringAsFixed(4)}°  '
          'Lon: ${w.longitude.toStringAsFixed(4)}°',
      loading: () => 'Acquiring location...',
      error: (_, __) => 'Location unavailable',
    );

    return Container(
      // Full-screen deep red background
      color: const Color(0xFF1A0000),
      child: SafeArea(
        child: Column(
          children: [
            // ── Top bar ────────────────────────────────────────────────────
            Container(
              width: double.infinity,
              color: Colors.red.shade900,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: const Text(
                '⚠  DISASTER ALERT ACTIVATED  ⚠',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  letterSpacing: 2,
                ),
              ),
            ),

            // ── SOS pulsing text ───────────────────────────────────────────
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ScaleTransition(
                      scale: _pulseAnimation,
                      child: const Text(
                        'SOS',
                        style: TextStyle(
                          fontSize: 120,
                          fontWeight: FontWeight.w900,
                          color: Colors.red,
                          letterSpacing: 12,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'EMERGENCY MODE ACTIVE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 3,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // GPS coordinates display
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.red.shade700),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '📍 $latLon',
                        style: const TextStyle(
                          color: Colors.white,
                          fontFamily: 'monospace',
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Action buttons ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Call 112
                  _EmergencyButton(
                    icon: Icons.phone,
                    label: 'CALL 112 — EMERGENCY SERVICES',
                    backgroundColor: Colors.red.shade700,
                    onPressed: () {
                      // TODO: Add url_launcher to open tel:112
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Calling 112... (add url_launcher)'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  // Share Location
                  _EmergencyButton(
                    icon: Icons.share_location,
                    label: 'BROADCAST MY LOCATION',
                    backgroundColor: Colors.orange.shade800,
                    onPressed: () {
                      // TODO: Implement location sharing (SMS / Supabase insert)
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Broadcasting: $latLon\n'
                            '(Wire to Supabase / SMS in production)',
                          ),
                          backgroundColor: Colors.orange,
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  // Report hazard
                  _EmergencyButton(
                    icon: Icons.report,
                    label: 'REPORT LOCAL HAZARD',
                    backgroundColor: Colors.deepOrange.shade800,
                    onPressed: () {
                      // TODO: SupabaseService.submitDisasterReport(...)
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Report submitted to Supabase (stub active)',
                          ),
                          backgroundColor: Colors.deepOrange,
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  // Dismiss note
                  Text(
                    'Press "Clear Emergency" button to return to Normal Mode',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 12,
                    ),
                  ),

                  // Space for FAB
                  const SizedBox(height: 70),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Reusable large emergency action button ─────────────────────────────────

class _EmergencyButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color backgroundColor;
  final VoidCallback onPressed;

  const _EmergencyButton({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        icon: Icon(icon),
        label: Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}
