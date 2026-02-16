import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens for the IDMO Brand identity.
/// Focuses on "Fun for Kids" with bouncy, rounded, and colorful elements.
class BrandTheme {
  BrandTheme._();

  // Primary brand colors
  static const Color primaryPurple = Color(0xFF6C5CE7);
  static const Color secondaryBlue = Color(0xFF00CEC9);
  static const Color accentYellow = Color(0xFFFDCB6E);
  static const Color playfulPink = Color(0xFFE84393);
  static const Color mintGreen = Color(0xFF55E6C1);
  
  // Background gradients
  static const LinearGradient parentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF8F9FE), Color(0xFFEDF2FF)],
  );

  static const LinearGradient adventureGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryPurple, Color(0xFF8E44AD)],
  );

  // Card styles
  static double get cornerRadiusLarge => 24.0;
  static double get cornerRadiusMedium => 16.0;
  
  static List<BoxShadow> get softShadow => [
    BoxShadow(
      color: Colors.black.withOpacity(0.05),
      blurRadius: 10,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get bouncyShadow => [
    BoxShadow(
      color: primaryPurple.withOpacity(0.2),
      blurRadius: 15,
      offset: const Offset(0, 8),
    ),
  ];

  /// Main theme data for the app
  static ThemeData get lightTheme {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryPurple,
        primary: primaryPurple,
        secondary: secondaryBlue,
        tertiary: accentYellow,
        surface: Colors.white,
        background: const Color(0xFFF8F9FE),
      ),
      textTheme: GoogleFonts.fredokaTextTheme(base.textTheme),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cornerRadiusMedium),
        ),
        color: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.fredoka(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF2D3436),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: primaryPurple.withOpacity(0.1),
        labelTextStyle: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return GoogleFonts.fredoka(
              fontWeight: FontWeight.bold,
              color: primaryPurple,
            );
          }
          return GoogleFonts.fredoka(
            color: const Color(0xFF636E72),
          );
        }),
      ),
    );
  }
}
