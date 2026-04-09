import 'package:flutter/material.dart';

class AppTheme {
  // Futuristic Water Vibe
  static const Color backgroundLight = Color(0xFFF0F8FF); // Soft alice blue
  static const Color backgroundDark = Color(0xFF0F172A); // Slate 900
  static const Color primaryAqua = Color(0xFF00E5FF);
  static const Color primaryTeal = Color(0xFF1DE9B6);
  static const Color primaryBlue = Color(0xFF3B82F6);
  static const Color glassWhite = Color(0xB5FFFFFF); // Slightly opaque white

  static const String _fontFamily = 'Helvetica Neue';
  static const List<String> _fontFallbacks = ['San Francisco', 'Roboto', 'Arial', 'sans-serif'];
  
  static const LinearGradient waterGradient = LinearGradient(
    colors: [primaryTeal, primaryAqua],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static TextTheme get _helveticaTextTheme {
    return ThemeData.light().textTheme.apply(
      fontFamily: _fontFamily,
      fontFamilyFallback: _fontFallbacks,
    ).copyWith(
      displayLarge: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
      displayMedium: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
      displaySmall: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
      headlineLarge: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
      headlineMedium: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
      headlineSmall: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
      titleLarge: const TextStyle(fontWeight: FontWeight.w600),
      titleMedium: const TextStyle(fontWeight: FontWeight.w600),
      titleSmall: const TextStyle(fontWeight: FontWeight.w500),
      bodyLarge: const TextStyle(fontWeight: FontWeight.normal),
      bodyMedium: const TextStyle(fontWeight: FontWeight.normal),
      bodySmall: const TextStyle(fontWeight: FontWeight.normal),
      labelLarge: const TextStyle(fontWeight: FontWeight.w600, letterSpacing: 1.0),
      labelMedium: const TextStyle(fontWeight: FontWeight.w500),
      labelSmall: const TextStyle(fontWeight: FontWeight.w500),
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: primaryAqua,
      scaffoldBackgroundColor: backgroundLight,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryAqua,
        primary: primaryAqua,
        secondary: primaryTeal,
        background: backgroundLight,
        surface: Colors.white,
      ),
      textTheme: _helveticaTextTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: backgroundDark),
        titleTextStyle: TextStyle(
          fontFamily: _fontFamily,
          fontFamilyFallback: _fontFallbacks,
          color: backgroundDark, 
          fontSize: 24, 
          fontWeight: FontWeight.bold, 
          letterSpacing: 0.5
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        selectedItemColor: primaryAqua,
        unselectedItemColor: Colors.blueGrey,
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedLabelStyle: TextStyle(fontFamily: _fontFamily, fontFamilyFallback: _fontFallbacks, fontWeight: FontWeight.w600),
        unselectedLabelStyle: TextStyle(fontFamily: _fontFamily, fontFamilyFallback: _fontFallbacks, fontWeight: FontWeight.normal),
      ),
      cardTheme: CardThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        elevation: 4,
        color: glassWhite,
        shadowColor: primaryBlue.withOpacity(0.15),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryAqua,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 32),
          elevation: 8,
          shadowColor: primaryAqua.withOpacity(0.5),
          textStyle: const TextStyle(
            fontFamily: _fontFamily,
            fontFamilyFallback: _fontFallbacks,
            fontSize: 18, 
            fontWeight: FontWeight.w600, 
            letterSpacing: 1.0
          ),
        ),
      ),
    );
  }
}
