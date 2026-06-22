import 'package:flutter/material.dart';

/// AppTheme provides a centralized color palette and theme configuration
/// for the HariyaVidyalayaa application, featuring an eco-friendly green
/// color scheme with supporting tints and category-specific colors.
class AppTheme {
  AppTheme._(); // Private constructor to prevent instantiation

  // ─── PRIMARY GREEN FAMILY ──────────────────────────────────────────────────
  static const Color primary = Color(0xFF109070);
  static const Color primaryDark = Color(0xFF1B5E44);

  // ─── GREEN TINT BACKGROUNDS ────────────────────────────────────────────────
  static const Color bgTint1 = Color(0xFFF0FAF5);
  static const Color bgTint2 = Color(0xFFE0F5EA);
  static const Color bgTint3 = Color(0xFFD0F0E0);
  static const Color bgPage = Color(0xFFF7F7F7);
  static const Color bgCard = Color(0xFFFFFFFF);

  // ─── GOLD / REWARD ─────────────────────────────────────────────────────────
  static const Color gold = Color(0xFFF5C218);

  // ─── INFORMATIONAL BLUE ───────────────────────────────────────────────────────
  static const Color infoBlue = Color(0xFF3880C8);
  static const Color blueGrayMuted = Color(0xFF6880A0);

  // ─── CATEGORY COLORS (check-in domains) ───────────────────────────────────────
  static const Color categoryTravel = Color(0xFF109070);
  static const Color categoryFood = Color(0xFF109070);
  static const Color categoryWaste = Color(0xFFE85008);
  static const Color categoryEnergy = Color(0xFFD05878);
  static const Color categoryEco = Color(0xFF3880C8);

  // ─── TEXT ─────────────────────────────────────────────────────────────────────
  static const Color textDark = Color(0xFF202020);
  static const Color textMuted = Color(0xFF6880A0);
  static const Color textOnDark = Color(0xFFFFFFFF);
  static const Color textGreen = Color(0xFF109070);

  // ─── BORDER ───────────────────────────────────────────────────────────────────
  static const Color borderLight = Color(0xFFE4E7EB);
  static const Color borderMid = Color(0xFFD1D4DB);

  // ─── EXTENDED COLORS (Figma design tokens) ────────────────────────────────
  static const Color darkSlate  = Color(0xFF1E293B);
  static const Color darkTeal   = Color(0xFF134E4A);
  static const Color emerald    = Color(0xFF059669);
  static const Color bgMint     = Color(0xFFECFDF5);
  static const Color borderMint = Color(0xFFD1FAE5);
  static const Color bgBlue     = Color(0xFFEFF6FF);
  static const Color borderBlue = Color(0xFFDBEAFE);
  static const Color bgOrange   = Color(0xFFFFF7ED);
  static const Color borderOrange = Color(0xFFFFEDD5);
  static const Color bgPurple   = Color(0xFFFAF5FF);
  static const Color borderPurple = Color(0xFFF3E8FF);
  static const Color rankGold   = Color(0xFFFACC15);
  static const Color rankSilver = Color(0xFFCBD5E1);
  static const Color rankBronze = Color(0xFFFDBA74);
  static const Color slate400   = Color(0xFF94A3B8);
  static const Color gray400    = Color(0xFF9CA3AF);
  static const Color gray300    = Color(0xFFD1D5DB);
  static const Color gray200    = Color(0xFFE5E7EB);

  /// Main ThemeData for the application
  /// Uses the primary green color scheme with Material Design 3
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.light(
        primary: primary,
        onPrimary: textOnDark,
        primaryContainer: bgTint1,
        onPrimaryContainer: primary,
        secondary: gold,
        onSecondary: textDark,
        secondaryContainer: Color(0xFFFFF9E6),
        onSecondaryContainer: Color(0xFF5C4400),
        tertiary: infoBlue,
        onTertiary: textOnDark,
        tertiaryContainer: Color(0xFFE0EBFF),
        onTertiaryContainer: Color(0xFF001B3E),
        error: Color(0xFFB3261E),
        onError: Color(0xFFFFFFFF),
        errorContainer: Color(0xFFF9DEDC),
        onErrorContainer: Color(0xFF410E0B),
        surface: bgPage,
        onSurface: textDark,
        surfaceContainerHighest: bgCard,
        outline: borderLight,
        outlineVariant: borderMid,
      ),
      scaffoldBackgroundColor: bgPage,
      appBarTheme: AppBarTheme(
        backgroundColor: primary,
        foregroundColor: textOnDark,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: _headlineLarge.copyWith(color: textOnDark),
      ),
      textTheme: _buildTextTheme(),
      cardTheme: CardThemeData(
        color: bgCard,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: borderLight, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: textOnDark,
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: _labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: BorderSide(color: primary, width: 1),
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: _labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          textStyle: _labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgTint1,
        contentPadding: EdgeInsets.all(16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Color(0xFFB3261E)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Color(0xFFB3261E), width: 2),
        ),
        labelStyle: TextStyle(color: textMuted, fontSize: 14),
        hintStyle: TextStyle(color: textMuted, fontSize: 14),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: bgTint2,
        selectedColor: primary,
        disabledColor: Color(0xFFD0D0D0),
        labelStyle: TextStyle(color: textDark, fontSize: 14),
        secondaryLabelStyle: TextStyle(color: textOnDark, fontSize: 14),
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: borderLight,
        thickness: 1,
        space: 16,
      ),
    );
  }

  /// Build custom TextTheme with app-specific styles
  static TextTheme _buildTextTheme() {
    return TextTheme(
      displayLarge: _displayLarge,
      displayMedium: _displayMedium,
      displaySmall: _displaySmall,
      headlineLarge: _headlineLarge,
      headlineMedium: _headlineMedium,
      headlineSmall: _headlineSmall,
      titleLarge: _titleLarge,
      titleMedium: _titleMedium,
      titleSmall: _titleSmall,
      bodyLarge: _bodyLarge,
      bodyMedium: _bodyMedium,
      bodySmall: _bodySmall,
      labelLarge: _labelLarge,
      labelMedium: _labelMedium,
      labelSmall: _labelSmall,
    );
  }

  // ─── TEXT STYLES ──────────────────────────────────────────────────────────
  static const TextStyle _displayLarge = TextStyle(
    fontSize: 57,
    fontWeight: FontWeight.w400,
    height: 1.12,
    letterSpacing: -0.25,
    color: textDark,
  );

  static const TextStyle _displayMedium = TextStyle(
    fontSize: 45,
    fontWeight: FontWeight.w400,
    height: 1.16,
    letterSpacing: 0,
    color: textDark,
  );

  static const TextStyle _displaySmall = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.w400,
    height: 1.22,
    letterSpacing: 0,
    color: textDark,
  );

  static const TextStyle _headlineLarge = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w600,
    height: 1.25,
    letterSpacing: 0,
    color: textDark,
  );

  static const TextStyle _headlineMedium = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    height: 1.29,
    letterSpacing: 0,
    color: textDark,
  );

  static const TextStyle _headlineSmall = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.33,
    letterSpacing: 0,
    color: textDark,
  );

  static const TextStyle _titleLarge = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 1.27,
    letterSpacing: 0,
    color: textDark,
  );

  static const TextStyle _titleMedium = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.5,
    letterSpacing: 0.15,
    color: textDark,
  );

  static const TextStyle _titleSmall = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.43,
    letterSpacing: 0.1,
    color: textDark,
  );

  static const TextStyle _bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
    letterSpacing: 0.15,
    color: textDark,
  );

  static const TextStyle _bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.43,
    letterSpacing: 0.25,
    color: textDark,
  );

  static const TextStyle _bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.33,
    letterSpacing: 0.4,
    color: textMuted,
  );

  static const TextStyle _labelLarge = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.43,
    letterSpacing: 0.1,
    color: textOnDark,
  );

  static const TextStyle _labelMedium = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.33,
    letterSpacing: 0.5,
    color: textOnDark,
  );

  static const TextStyle _labelSmall = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1.45,
    letterSpacing: 0.5,
    color: textOnDark,
  );
}
