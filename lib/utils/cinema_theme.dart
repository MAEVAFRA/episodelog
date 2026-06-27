import 'package:flutter/material.dart';

/// Direction visuelle "carnet de cinéphile" : fond presque noir évoquant
/// une salle de projection, accents or/laiton façon ticket de cinéma
/// vintage, rouge bordeaux pour les actions importantes. Volontairement
/// différente de l'identité "carnet de jardinier" du projet précédent.
class CinemaTheme {
  static const Color backdrop = Color(0xFF15131A); // presque noir, fond salle obscure
  static const Color backdropLight = Color(0xFF211E29);
  static const Color card = Color(0xFF2A2632);
  static const Color cream = Color(0xFFF4EDE0);
  static const Color gold = Color(0xFFC9A24B);
  static const Color goldDark = Color(0xFF8E6F2E);
  static const Color burgundy = Color(0xFF8B2635);
  static const Color burgundyLight = Color(0xFFB23A4E);
  static const Color sage = Color(0xFF6E8B74);

  static const String displayFontFamily = 'Georgia';
  static const String bodyFontFamily = 'Helvetica';

  static ThemeData get themeData {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: backdrop,
      colorScheme: ColorScheme.fromSeed(
        seedColor: burgundy,
        brightness: Brightness.dark,
        background: backdrop,
        surface: card,
        primary: gold,
        secondary: burgundyLight,
        error: burgundyLight,
      ),
      fontFamily: bodyFontFamily,
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontFamily: displayFontFamily,
          fontWeight: FontWeight.w700,
          color: cream,
        ),
        titleLarge: TextStyle(
          fontFamily: displayFontFamily,
          fontWeight: FontWeight.w600,
          color: cream,
        ),
        bodyMedium: TextStyle(
          fontFamily: bodyFontFamily,
          color: cream,
          height: 1.4,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: backdrop,
        foregroundColor: cream,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: displayFontFamily,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: cream,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: gold,
        foregroundColor: backdrop,
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: card,
        contentTextStyle: TextStyle(color: cream),
        behavior: SnackBarBehavior.floating,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: backdrop,
        ),
      ),
    );
  }

  static Color colorForWatchStatus(String statusName) {
    switch (statusName) {
      case 'watching':
        return gold;
      case 'completed':
        return sage;
      case 'dropped':
        return burgundyLight;
      case 'planning':
      default:
        return goldDark;
    }
  }
}
