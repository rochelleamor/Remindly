import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  static const Color electricIndigo = Color(0xFF6366F1);
  static const Color softTeal = Color(0xFF14B8A6);
  static const Color warmAmber = Color(0xFFF59E0B);

  static const Color primary = Color(0xFF4F46E5);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF1E1B4B);
  static const Color onPrimaryContainer = Color(0xFFC7D2FE);

  static const Color secondary = Color(0xFF14B8A6);
  static const Color onSecondary = Color(0xFF042F2E);
  static const Color secondaryContainer = Color(0xFF0F2E2B);
  static const Color onSecondaryContainer = Color(0xFF5EEAD4);

  static const Color tertiary = Color(0xFFF59E0B);
  static const Color onTertiary = Color(0xFF2A1700);
  static const Color tertiaryContainer = Color(0xFF2E2008);
  static const Color onTertiaryContainer = Color(0xFFFCD34D);

  static const Color surface = Color(0xFF0F172A);
  static const Color onSurface = Color(0xFFF8FAFC);
  static const Color onSurfaceVariant = Color(0xFF94A3B8);

  static const Color surfaceContainer = Color(0xFF1E293B);
  static const Color onSurfaceContainer = Color(0xFFF8FAFC);
  static const Color surfaceContainerHigh = Color(0xFF263348);
  static const Color onSurfaceContainerHigh = Color(0xFFF8FAFC);

  static const Color outline = Color(0xFF334155);
  static const Color outlineVariant = Color(0xFF475569);

  static const Color error = Color(0xFFF87171);
  static const Color onError = Color(0xFF450A0A);
  static const Color errorContainer = Color(0xFF3B1219);
  static const Color onErrorContainer = Color(0xFFFCA5A5);
}

class AppRadii {
  AppRadii._();

  static const double sm = 6.0;
  static const double def = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double full = 9999.0;
}

class AppSpacing {
  AppSpacing._();

  static const double gutterXs = 4.0;
  static const double gutterSm = 8.0;
  static const double gutter12 = 12.0;
  static const double gutterMd = 16.0;
  static const double gutterLg = 24.0;
  static const double gutterXl = 32.0;
  static const double pageMargin = 20.0;
  static const double dockClearance = 96.0;
}

class AppTextStyles {
  AppTextStyles._();

  static TextStyle get displayLg => GoogleFonts.inter(
        fontSize: 36,
        height: 42 / 36,
        letterSpacing: -0.75,
        fontWeight: FontWeight.w700,
        color: AppColors.onSurface,
      );

  static TextStyle get displayLgMobile => GoogleFonts.inter(
        fontSize: 28,
        height: 34 / 28,
        letterSpacing: -0.5,
        fontWeight: FontWeight.w700,
        color: AppColors.onSurface,
      );

  static TextStyle get headlineLgMobile => GoogleFonts.inter(
        fontSize: 24,
        height: 30 / 24,
        letterSpacing: -0.4,
        fontWeight: FontWeight.w700,
        color: AppColors.onSurface,
      );

  static TextStyle get headlineMd => GoogleFonts.inter(
        fontSize: 20,
        height: 26 / 20,
        letterSpacing: -0.25,
        fontWeight: FontWeight.w600,
        color: AppColors.onSurface,
      );

  static TextStyle get titleLg => GoogleFonts.inter(
        fontSize: 18,
        height: 24 / 18,
        letterSpacing: -0.2,
        fontWeight: FontWeight.w600,
        color: AppColors.onSurface,
      );

  static TextStyle get titleMd => GoogleFonts.inter(
        fontSize: 16,
        height: 22 / 16,
        letterSpacing: -0.1,
        fontWeight: FontWeight.w600,
        color: AppColors.onSurface,
      );

  static TextStyle get bodyLg => GoogleFonts.plusJakartaSans(
        fontSize: 16,
        height: 24 / 16,
        letterSpacing: 0,
        fontWeight: FontWeight.w400,
        color: AppColors.onSurface,
      );

  static TextStyle get bodyMd => GoogleFonts.plusJakartaSans(
        fontSize: 14,
        height: 20 / 14,
        letterSpacing: 0,
        fontWeight: FontWeight.w400,
        color: AppColors.onSurface,
      );

  static TextStyle get bodySm => GoogleFonts.plusJakartaSans(
        fontSize: 13,
        height: 18 / 13,
        letterSpacing: 0,
        fontWeight: FontWeight.w400,
        color: AppColors.onSurfaceVariant,
      );

  static TextStyle get labelLg => GoogleFonts.plusJakartaSans(
        fontSize: 14,
        height: 20 / 14,
        letterSpacing: 0.1,
        fontWeight: FontWeight.w600,
        color: AppColors.onSurface,
      );

  static TextStyle get labelMd => GoogleFonts.plusJakartaSans(
        fontSize: 12,
        height: 16 / 12,
        letterSpacing: 0.2,
        fontWeight: FontWeight.w600,
        color: AppColors.onSurface,
      );

  static TextStyle get labelSm => GoogleFonts.plusJakartaSans(
        fontSize: 11,
        height: 14 / 11,
        letterSpacing: 0.3,
        fontWeight: FontWeight.w600,
        color: AppColors.onSurface,
      );

  static TextStyle get monoMd => GoogleFonts.jetBrainsMono(
        fontSize: 12,
        height: 16 / 12,
        letterSpacing: 0.2,
        fontWeight: FontWeight.w500,
        color: AppColors.onPrimaryContainer,
      );

  static TextStyle get monoSm => GoogleFonts.jetBrainsMono(
        fontSize: 11,
        height: 14 / 11,
        letterSpacing: 0.3,
        fontWeight: FontWeight.w500,
        color: AppColors.onPrimaryContainer,
      );
}

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.surface,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        primaryContainer: AppColors.primaryContainer,
        onPrimaryContainer: AppColors.onPrimaryContainer,
        secondary: AppColors.secondary,
        onSecondary: AppColors.onSecondary,
        secondaryContainer: AppColors.secondaryContainer,
        onSecondaryContainer: AppColors.onSecondaryContainer,
        tertiary: AppColors.tertiary,
        onTertiary: AppColors.onTertiary,
        tertiaryContainer: AppColors.tertiaryContainer,
        onTertiaryContainer: AppColors.onTertiaryContainer,
        surface: AppColors.surface,
        onSurface: AppColors.onSurface,
        onSurfaceVariant: AppColors.onSurfaceVariant,
        outline: AppColors.outline,
        outlineVariant: AppColors.outlineVariant,
        error: AppColors.error,
        onError: AppColors.onError,
        errorContainer: AppColors.errorContainer,
        onErrorContainer: AppColors.onErrorContainer,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(ThemeData.dark().textTheme),
    );
  }
}
