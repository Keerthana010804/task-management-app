import 'package:flutter/material.dart';

// Modern color scheme for production-ready Task Management app
class AppTheme {
  // Primary colors - Soft and professional
  static const Color primaryColor = Color(0xFF4A90E2);      // Soft blue
  static const Color primaryDark = Color(0xFF357ABD);       // Darker blue
  static const Color primaryLight = Color(0xFFE3F2FD);      // Very light blue
  
  // Status colors - Soft and subtle
  static const Color todoColor = Color(0xFF9E9E9E);         // Soft grey
  static const Color inProgressColor = Color(0xFF64B5F6);   // Soft blue
  static const Color doneColor = Color(0xFF81C784);         // Soft green
  
  // Background colors
  static const Color backgroundColor = Color(0xFFF8F9FA);    // Light grey background
  static const Color surfaceColor = Color(0xFFFFFFFF);       // White surface
  static const Color cardColor = Color(0xFFFFFFFF);          // White cards
  
  // Text colors
  static const Color textPrimary = Color(0xFF212529);       // Dark text
  static const Color textSecondary = Color(0xFF6C757D);     // Secondary text
  static const Color textHint = Color(0xFFADB5BD);          // Hint text
  
  // Border and divider colors
  static const Color borderColor = Color(0xFFE9ECEF);       // Light borders
  
  // Error and warning colors
  static const Color errorColor = Color(0xFFDC3545);         // Soft red
  static const Color warningColor = Color(0xFFFFC107);      // Soft amber
  static const Color successColor = Color(0xFF28A745);      // Soft green

  // Shadow colors
  static const Color shadowColor = Color(0x1A000000);       // Subtle shadow
  
  // Typography - Consistent font sizes and weights
  static const TextStyle headline1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: textPrimary,
    height: 1.2,
  );
  
  static const TextStyle headline2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: textPrimary,
    height: 1.3,
  );
  
  static const TextStyle headline3 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    height: 1.3,
  );
  
  static const TextStyle headline4 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    height: 1.4,
  );
  
  static const TextStyle bodyText1 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: textPrimary,
    height: 1.5,
  );
  
  static const TextStyle bodyText2 = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: textSecondary,
    height: 1.5,
  );
  
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: textHint,
    height: 1.4,
  );
  
  static const TextStyle button = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: surfaceColor,
    height: 1.4,
  );
  
  // Spacing constants - Consistent spacing pattern
  static const double spacing2 = 2.0;
  static const double spacing4 = 4.0;
  static const double spacing8 = 8.0;
  static const double spacing12 = 12.0;
  static const double spacing16 = 16.0;
  static const double spacing20 = 20.0;
  static const double spacing24 = 24.0;
  static const double spacing32 = 32.0;
  static const double spacing40 = 40.0;
  static const double spacing48 = 48.0;
  static const double spacing100 = 100.0; // For FAB spacing
  
  // Border radius constants
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  
  // Elevation constants
  static const double elevationNone = 0.0;
  static const double elevationSmall = 2.0;
  static const double elevationMedium = 4.0;
  static const double elevationLarge = 8.0;
  
  // Get status color based on TaskStatus
  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'todo':
        return todoColor;
      case 'inprogress':
        return inProgressColor;
      case 'done':
        return doneColor;
      default:
        return todoColor;
    }
  }
  
  // Get theme data
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primarySwatch: Colors.blue,
      colorScheme: const ColorScheme.light(
        primary: primaryColor,
        secondary: primaryColor,
        surface: surfaceColor,
        background: backgroundColor,
        error: errorColor,
        onPrimary: surfaceColor,
        onSecondary: surfaceColor,
        onSurface: textPrimary,
        onBackground: textPrimary,
        onError: surfaceColor,
      ),
      textTheme: const TextTheme(
        headlineLarge: headline1,
        headlineMedium: headline2,
        headlineSmall: headline3,
        titleLarge: headline4,
        bodyLarge: bodyText1,
        bodyMedium: bodyText2,
        bodySmall: caption,
        labelLarge: button,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: surfaceColor,
          elevation: elevationSmall,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMedium),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: spacing24,
            vertical: spacing12,
          ),
          textStyle: button,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: elevationSmall,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
        ),
        shadowColor: shadowColor,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: errorColor),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: errorColor, width: 2),
        ),
        labelStyle: bodyText2.copyWith(color: textSecondary),
        hintStyle: bodyText2.copyWith(color: textHint),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: spacing16,
          vertical: spacing12,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: surfaceColor,
        elevation: elevationSmall,
        centerTitle: true,
        titleTextStyle: headline3,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: surfaceColor,
        elevation: elevationMedium,
        shape: CircleBorder(),
      ),
    );
  }
}
