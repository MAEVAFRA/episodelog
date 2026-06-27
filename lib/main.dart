import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/home/home_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'utils/cinema_theme.dart';

void main() {
  runApp(
    const ProviderScope(
      child: EpisodeLogApp(),
    ),
  );
}

class EpisodeLogApp extends StatelessWidget {
  const EpisodeLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EpisodeLog',
      debugShowCheckedModeBanner: false,
      theme: CinemaTheme.themeData,
      home: const _StartupGate(),
    );
  }
}

/// Décide au lancement si l'onboarding doit s'afficher (première visite)
/// ou si on va directement à la liste des séries.
class _StartupGate extends StatelessWidget {
  const _StartupGate();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _hasSeenOnboarding(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            backgroundColor: CinemaTheme.backdrop,
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return snapshot.data! ? const HomeScreen() : const OnboardingScreen();
      },
    );
  }

  Future<bool> _hasSeenOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(onboardingSeenPrefsKey) ?? false;
  }
}
