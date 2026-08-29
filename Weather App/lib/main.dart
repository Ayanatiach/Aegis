// ============================================================================
// main.dart
//
// App entry point. Wraps the entire widget tree in ProviderScope so that
// Riverpod can manage state globally. Runs AegisApp.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'views/home_screen.dart';

void main() {
  // Ensure Flutter engine is initialized before we touch any plugins
  // (geolocator, permission_handler, etc.)
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    // ProviderScope is the root of all Riverpod providers.
    // Every ConsumerWidget below this node can watch/read providers.
    const ProviderScope(
      child: AegisApp(),
    ),
  );
}

class AegisApp extends StatelessWidget {
  const AegisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aegis',
      debugShowCheckedModeBanner: false,

      // ── Theme ──────────────────────────────────────────────────────────────
      // A clean, dark base theme. Emergency mode will override colors inline.
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blueAccent,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0D1117),
        cardTheme: CardThemeData(
          color: const Color(0xFF161B22),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      home: const HomeScreen(),
    );
  }
}
