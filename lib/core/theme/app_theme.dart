import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Token tambahan yang tidak tertampung di [ColorScheme].
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceGlass,
    required this.borderSubtle,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.scrim,
    required this.success,
    required this.warning,
    required this.danger,
    required this.chartGrid,
  });

  final Color surface;
  final Color surfaceAlt;
  final Color surfaceGlass;
  final Color borderSubtle;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color scrim;
  final Color success;
  final Color warning;
  final Color danger;
  final Color chartGrid;

  static const AppColors light = AppColors(
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFF8FAFC),
    surfaceGlass: Color(0xFFFFFFFF),
    borderSubtle: Color(0xFFE2E8F0),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF64748B),
    textMuted: Color(0xFF94A3B8),
    scrim: Color(0xFF03182C),
    success: Color(0xFF22C55E),
    warning: Color(0xFFF59E0B),
    danger: Color(0xFFEF4444),
    chartGrid: Color(0xFFE2E8F0),
  );

  static const AppColors dark = AppColors(
    surface: Color(0xFF0A2540),
    surfaceAlt: Color(0xFF0E2E4A),
    surfaceGlass: Color(0xFF12324F),
    borderSubtle: Color(0xFF1F3A55),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFB0C4D8),
    textMuted: Color(0xFF8FA6BC),
    scrim: Color(0xFF03182C),
    success: Color(0xFF34D399),
    warning: Color(0xFFFBBF24),
    danger: Color(0xFFFF8A80),
    chartGrid: Color(0xFF1E3A55),
  );

  @override
  AppColors copyWith({
    Color? surface,
    Color? surfaceAlt,
    Color? surfaceGlass,
    Color? borderSubtle,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? scrim,
    Color? success,
    Color? warning,
    Color? danger,
    Color? chartGrid,
  }) {
    return AppColors(
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      surfaceGlass: surfaceGlass ?? this.surfaceGlass,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      scrim: scrim ?? this.scrim,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      chartGrid: chartGrid ?? this.chartGrid,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      surfaceGlass: Color.lerp(surfaceGlass, other.surfaceGlass, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      chartGrid: Color.lerp(chartGrid, other.chartGrid, t)!,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get colors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.light;
}

class AppTheme {
  // Colors defined from the design
  static const Color primaryColor = Color(0xFF02BDDB); // Teal
  static const Color secondaryColor = Color(0xFF03182C); // Navy Blue
  static const Color backgroundColor = Color(0xFFFFFFFF); // White
  static const Color darkGray = Color(0xFF333333); // Dark text
  static const Color lightGray = Color(0xFF888888); // Subtitle text
  static const Color unselectedIconColor = Color(0xFFBDBDBD); // Gray for icons

  static ThemeData get lightTheme => _build(
        brightness: Brightness.light,
        colors: AppColors.light,
        surface: AppColors.light.surface,
        onSurface: AppColors.light.textPrimary,
        outline: Color(0xFFCBD5E1),
      );

  static ThemeData get darkTheme => _build(
        brightness: Brightness.dark,
        colors: AppColors.dark,
        surface: AppColors.dark.surface,
        onSurface: AppColors.dark.textPrimary,
        outline: AppColors.dark.borderSubtle,
      );

  static ThemeData _build({
    required Brightness brightness,
    required AppColors colors,
    required Color surface,
    required Color onSurface,
    required Color outline,
  }) {
    final isDark = brightness == Brightness.dark;
    final secondaryText = colors.textSecondary;

    return ThemeData(
      brightness: brightness,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: isDark ? secondaryColor : backgroundColor,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: primaryColor,
        onPrimary: const Color(0xFF03182C),
        secondary: isDark ? const Color(0xFF01F5FE) : secondaryColor,
        onSecondary: isDark ? const Color(0xFF03182C) : Colors.white,
        error: colors.danger,
        onError: isDark ? const Color(0xFF03182C) : Colors.white,
        surface: surface,
        onSurface: onSurface,
        outline: outline,
        outlineVariant: colors.borderSubtle,
      ),
      textTheme: GoogleFonts.montserratTextTheme().copyWith(
        displayLarge: GoogleFonts.montserrat(
          color: colors.textPrimary,
          fontWeight: FontWeight.bold,
        ),
        displayMedium: GoogleFonts.montserrat(
          color: colors.textPrimary,
          fontWeight: FontWeight.bold,
        ),
        displaySmall: GoogleFonts.montserrat(
          color: colors.textPrimary,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: GoogleFonts.montserrat(
          color: colors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        headlineSmall: GoogleFonts.montserrat(
          color: colors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        titleLarge: GoogleFonts.montserrat(
          color: colors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: GoogleFonts.montserrat(color: colors.textPrimary),
        bodyMedium: GoogleFonts.montserrat(color: colors.textPrimary),
        bodySmall: GoogleFonts.montserrat(color: secondaryText),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? secondaryColor : backgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: colors.textPrimary),
        titleTextStyle: TextStyle(
          color: colors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: isDark ? const Color(0xFF0A2540) : backgroundColor,
        selectedItemColor: primaryColor,
        unselectedItemColor: isDark ? colors.textMuted : unselectedIconColor,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: isDark ? const Color(0xFF01F5FE) : secondaryColor,
          foregroundColor: isDark ? const Color(0xFF03182C) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
      ),
      dividerTheme: DividerThemeData(color: colors.borderSubtle),
      extensions: [colors],
      useMaterial3: true,
    );
  }
}
