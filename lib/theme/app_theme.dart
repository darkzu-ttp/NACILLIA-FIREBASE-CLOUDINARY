// ============================================================
// theme/app_theme.dart
// Material 3 light & dark themes with Google Fonts.
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/constants.dart';

class AppTheme {
  AppTheme._();

  // ── Color scheme seeds ──────────────────────────────────
  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFDDE1FF),
    onPrimaryContainer: Color(0xFF00105C),
    secondary: AppColors.secondary,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFB2DFDB),
    onSecondaryContainer: Color(0xFF003731),
    tertiary: Color(0xFF7E57C2),
    onTertiary: Colors.white,
    tertiaryContainer: Color(0xFFEDE7F6),
    onTertiaryContainer: Color(0xFF21005E),
    error: AppColors.error,
    onError: Colors.white,
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),
    surface: AppColors.surface,
    onSurface: AppColors.textPrimary,
    surfaceContainerHighest: Color(0xFFE8EAF6),
    onSurfaceVariant: AppColors.textSecondary,
    outline: Color(0xFFBDBDBD),
    outlineVariant: AppColors.divider,
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: Color(0xFF1A1A2E),
    onInverseSurface: Colors.white,
    inversePrimary: AppColors.primaryLight,
  );

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.primaryLight,
    onPrimary: Color(0xFF00105C),
    primaryContainer: AppColors.primaryDark,
    onPrimaryContainer: Color(0xFFDDE1FF),
    secondary: AppColors.secondaryLight,
    onSecondary: Color(0xFF003731),
    secondaryContainer: AppColors.secondaryDark,
    onSecondaryContainer: Color(0xFFB2DFDB),
    tertiary: Color(0xFFB39DDB),
    onTertiary: Color(0xFF21005E),
    tertiaryContainer: Color(0xFF4527A0),
    onTertiaryContainer: Color(0xFFEDE7F6),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: AppColors.darkSurface,
    onSurface: Color(0xFFE6E1E5),
    surfaceContainerHighest: AppColors.darkCard,
    onSurfaceVariant: Color(0xFFCAC4D0),
    outline: Color(0xFF938F99),
    outlineVariant: Color(0xFF49454F),
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: Color(0xFFE6E1E5),
    onInverseSurface: AppColors.darkSurface,
    inversePrimary: AppColors.primary,
  );

  // ── Text theme (Google Fonts) ───────────────────────────
  static TextTheme _buildTextTheme(ColorScheme scheme) {
    final base = GoogleFonts.poppinsTextTheme();
    return base.copyWith(
      displayLarge: base.displayLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      displayMedium: base.displayMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
      headlineLarge: base.headlineLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontWeight: FontWeight.w500,
        color: scheme.onSurface,
      ),
      titleSmall: base.titleSmall?.copyWith(
        fontWeight: FontWeight.w500,
        color: scheme.onSurfaceVariant,
      ),
      bodyLarge: base.bodyLarge?.copyWith(color: scheme.onSurface),
      bodyMedium: base.bodyMedium?.copyWith(color: scheme.onSurface),
      bodySmall: base.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
      labelLarge: base.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
      labelMedium: base.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
      labelSmall: base.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
    );
  }

  // ── AppBar theme ────────────────────────────────────────
  static AppBarTheme _buildAppBarTheme(ColorScheme scheme) => AppBarTheme(
    backgroundColor: scheme.surface,
    foregroundColor: scheme.onSurface,
    elevation: 0,
    scrolledUnderElevation: 2,
    shadowColor: scheme.shadow.withValues(alpha: 0.08),
    centerTitle: false,
    systemOverlayStyle: scheme.brightness == Brightness.light
        ? SystemUiOverlayStyle.dark
        : SystemUiOverlayStyle.light,
    titleTextStyle: GoogleFonts.poppins(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      color: scheme.onSurface,
    ),
  );

  // ── Card theme ──────────────────────────────────────────
  static CardThemeData _buildCardTheme(ColorScheme scheme) => CardThemeData(
    color: scheme.surface,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.card),
    ),
    margin: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
    clipBehavior: Clip.antiAlias,
  );

  // ── Input decoration theme ──────────────────────────────
  static InputDecorationTheme _buildInputTheme(ColorScheme scheme) =>
      InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(
            color: scheme.outlineVariant,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
        labelStyle: GoogleFonts.poppins(
          fontSize: 14,
          color: scheme.onSurfaceVariant,
        ),
        hintStyle: GoogleFonts.poppins(
          fontSize: 14,
          color: scheme.onSurfaceVariant.withValues(alpha: 0.6),
        ),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
      );

  // ── Elevated button theme ───────────────────────────────
  static ElevatedButtonThemeData _buildElevatedButtonTheme(
    ColorScheme scheme,
  ) =>
      ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          elevation: 2,
          shadowColor: scheme.primary.withValues(alpha: 0.4),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
          textStyle: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      );

  // ── Text button theme ───────────────────────────────────
  static TextButtonThemeData _buildTextButtonTheme(ColorScheme scheme) =>
      TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
          textStyle: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      );

  // ── Outlined button theme ───────────────────────────────
  static OutlinedButtonThemeData _buildOutlinedButtonTheme(
    ColorScheme scheme,
  ) =>
      OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.primary, width: 1.5),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
          textStyle: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      );

  // ── FAB theme ───────────────────────────────────────────
  static FloatingActionButtonThemeData _buildFabTheme(ColorScheme scheme) =>
      FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: AppElevation.fab,
        highlightElevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.fab),
        ),
      );

  // ── Chip theme ──────────────────────────────────────────
  static ChipThemeData _buildChipTheme(ColorScheme scheme) => ChipThemeData(
    backgroundColor: scheme.surfaceContainerHighest,
    selectedColor: scheme.primaryContainer,
    labelStyle: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500),
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.full),
    ),
    side: BorderSide.none,
  );

  // ── Bottom sheet theme ──────────────────────────────────
  static BottomSheetThemeData _buildBottomSheetTheme(ColorScheme scheme) =>
      BottomSheetThemeData(
        backgroundColor: scheme.surface,
        modalBackgroundColor: scheme.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(28),
          ),
        ),
        showDragHandle: true,
        dragHandleColor: scheme.outlineVariant,
        dragHandleSize: const Size(40, 4),
      );

  // ── Dialog theme ────────────────────────────────────────
  static DialogThemeData _buildDialogTheme(ColorScheme scheme) => DialogThemeData(
    backgroundColor: scheme.surface,
    elevation: 8,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(24),
    ),
    titleTextStyle: GoogleFonts.poppins(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      color: scheme.onSurface,
    ),
    contentTextStyle: GoogleFonts.poppins(
      fontSize: 14,
      color: scheme.onSurfaceVariant,
    ),
  );

  // ── Divider theme ───────────────────────────────────────
  static DividerThemeData _buildDividerTheme(ColorScheme scheme) =>
      DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      );

  // ── Snackbar theme ──────────────────────────────────────
  static SnackBarThemeData _buildSnackBarTheme(ColorScheme scheme) =>
      SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: GoogleFonts.poppins(
          fontSize: 13,
          color: scheme.onInverseSurface,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 4,
      );

  // ── Switch theme ────────────────────────────────────────
  static SwitchThemeData _buildSwitchTheme(ColorScheme scheme) =>
      SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.primary;
          return scheme.outline;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.primary.withValues(alpha: 0.3);
          }
          return scheme.surfaceContainerHighest;
        }),
      );

  // ── Public theme builders ───────────────────────────────
  static ThemeData light() {
    const scheme = _lightScheme;
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: _buildTextTheme(scheme),
      appBarTheme: _buildAppBarTheme(scheme),
      cardTheme: _buildCardTheme(scheme),
      inputDecorationTheme: _buildInputTheme(scheme),
      elevatedButtonTheme: _buildElevatedButtonTheme(scheme),
      textButtonTheme: _buildTextButtonTheme(scheme),
      outlinedButtonTheme: _buildOutlinedButtonTheme(scheme),
      floatingActionButtonTheme: _buildFabTheme(scheme),
      chipTheme: _buildChipTheme(scheme),
      bottomSheetTheme: _buildBottomSheetTheme(scheme),
      dialogTheme: _buildDialogTheme(scheme),
      dividerTheme: _buildDividerTheme(scheme),
      snackBarTheme: _buildSnackBarTheme(scheme),
      switchTheme: _buildSwitchTheme(scheme),
      visualDensity: VisualDensity.adaptivePlatformDensity,
      splashFactory: InkSparkle.splashFactory,
    );
  }

  static ThemeData dark() {
    const scheme = _darkScheme;
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.darkBackground,
      textTheme: _buildTextTheme(scheme),
      appBarTheme: _buildAppBarTheme(scheme),
      cardTheme: _buildCardTheme(scheme),
      inputDecorationTheme: _buildInputTheme(scheme),
      elevatedButtonTheme: _buildElevatedButtonTheme(scheme),
      textButtonTheme: _buildTextButtonTheme(scheme),
      outlinedButtonTheme: _buildOutlinedButtonTheme(scheme),
      floatingActionButtonTheme: _buildFabTheme(scheme),
      chipTheme: _buildChipTheme(scheme),
      bottomSheetTheme: _buildBottomSheetTheme(scheme),
      dialogTheme: _buildDialogTheme(scheme),
      dividerTheme: _buildDividerTheme(scheme),
      snackBarTheme: _buildSnackBarTheme(scheme),
      switchTheme: _buildSwitchTheme(scheme),
      visualDensity: VisualDensity.adaptivePlatformDensity,
      splashFactory: InkSparkle.splashFactory,
    );
  }
}
