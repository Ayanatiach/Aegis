// ============================================================================
// views/home_screen.dart
//
// Root screen. Reads [appModeProvider] and acts as the router between
// [NormalModeView] and [EmergencyModeView].
//
// Also renders the "Trigger Disaster" FAB that lets judges flip app state
// instantly during the hackathon demo.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/app_state_manager.dart';
import 'normal_mode_view.dart';
import 'emergency_mode_view.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the app mode — rebuild whenever it changes.
    final appMode = ref.watch(appModeProvider);
    final isEmergency = appMode == AppMode.emergency;

    return Scaffold(
      // ── App bar changes based on mode ──────────────────────────────────────
      appBar: AppBar(
        backgroundColor: isEmergency ? Colors.red.shade900 : null,
        title: Text(
          isEmergency ? '🚨 EMERGENCY MODE' : '🌤 Weather Dashboard',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isEmergency ? Colors.white : null,
            letterSpacing: isEmergency ? 2.0 : 0,
          ),
        ),
        actions: [
          // Mode indicator chip
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Chip(
              label: Text(
                isEmergency ? 'EMERGENCY' : 'NORMAL',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              backgroundColor: isEmergency
                  ? Colors.red.shade700
                  : Colors.green.shade700,
            ),
          ),
        ],
      ),

      // ── Body switches between views ────────────────────────────────────────
      // AnimatedSwitcher provides a smooth cross-fade transition when the mode
      // changes — making the state flip visually obvious to judges.
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: child,
        ),
        child: isEmergency
            ? const EmergencyModeView(key: ValueKey('emergency'))
            : const NormalModeView(key: ValueKey('normal')),
      ),

      // ── Floating Action Button ─────────────────────────────────────────────
      // DEMO TOOL: Lets hackathon judges instantly flip the app state.
      // In production this FAB would be removed; mode changes would come
      // from Supabase PostGIS alerts automatically.
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Toggle the mode
          ref.read(appModeProvider.notifier).toggle();

          // Show a quick snackbar confirmation
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isEmergency
                    ? '✅ Switched to Normal Mode'
                    : '🚨 Emergency Mode ACTIVATED',
              ),
              backgroundColor: isEmergency ? Colors.green : Colors.red,
              duration: const Duration(seconds: 2),
            ),
          );
        },
        backgroundColor: isEmergency ? Colors.green.shade700 : Colors.red.shade700,
        icon: Icon(isEmergency ? Icons.check_circle : Icons.warning_rounded),
        label: Text(
          isEmergency ? 'Clear Emergency' : 'Trigger Disaster',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
