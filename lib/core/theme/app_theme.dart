import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';

/// Builds the app-wide Material 3 [ThemeData].
///
/// Every decision here references a design token — nothing is an inline magic
/// value. Override individual widget themes here rather than in widget code.
final class AppTheme {
  AppTheme._();

  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    colorScheme: _colorScheme,
    textTheme: _textTheme,
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: _appBarTheme,
    cardTheme: _cardTheme,
    elevatedButtonTheme: _elevatedButtonTheme,
    filledButtonTheme: _filledButtonTheme,
    snackBarTheme: _snackBarTheme,
  );

  // ── ColorScheme ──────────────────────────────────────────────────────
  static const _colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    primaryContainer: AppColors.primaryContainer,
    onPrimaryContainer: AppColors.textHeading,
    secondary: AppColors.secondary,
    onSecondary: AppColors.onSecondary,
    secondaryContainer: AppColors.secondaryContainer,
    onSecondaryContainer: AppColors.textHeading,
    error: AppColors.error,
    onError: AppColors.onError,
    surface: AppColors.surfaceCard,
    onSurface: AppColors.textBody,
    surfaceContainerHighest: AppColors.background,
    onSurfaceVariant: AppColors.textCaption,
    outline: AppColors.cardBorder,
    shadow: AppColors.shadow,
  );

  // ── TextTheme (Nunito everywhere) ────────────────────────────────────
  static final _textTheme = GoogleFonts.nunitoTextTheme(
    const TextTheme(
      displayLarge: TextStyle(fontSize: 40, fontWeight: FontWeight.w900),
      displayMedium: TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
      headlineLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
      headlineMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
      bodyLarge: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, height: 1.8),
      bodyMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, height: 1.6),
      labelLarge: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      labelMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      labelSmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    ),
  );

  // ── AppBar ───────────────────────────────────────────────────────────
  static const _appBarTheme = AppBarTheme(
    backgroundColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    systemOverlayStyle: SystemUiOverlayStyle(
      statusBarBrightness: Brightness.dark,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  // ── Card ─────────────────────────────────────────────────────────────
  static final _cardTheme = CardThemeData(
    color: AppColors.surfaceCard,
    elevation: AppDimensions.elevationCard,
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
      side: const BorderSide(color: AppColors.cardBorder, width: 1.5),
    ),
  );

  // ── Elevated button (primary CTA) ────────────────────────────────────
  static final _elevatedButtonTheme = ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.onPrimary,
      minimumSize: const Size.fromHeight(AppDimensions.buttonHeight),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusCircle),
      ),
      elevation: 0,
      shadowColor: Colors.transparent,
      textStyle: GoogleFonts.nunito(
        fontSize: 19,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.3,
      ),
    ),
  );

  // ── Filled button (secondary) ────────────────────────────────────────
  static final _filledButtonTheme = FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.secondaryContainer,
      foregroundColor: AppColors.secondary,
      minimumSize: const Size.fromHeight(AppDimensions.buttonHeight),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusCircle),
      ),
      elevation: 0,
    ),
  );

  // ── SnackBar ─────────────────────────────────────────────────────────
  static final _snackBarTheme = SnackBarThemeData(
    backgroundColor: AppColors.textHeading,
    contentTextStyle: GoogleFonts.nunito(
      color: AppColors.textOnDark,
      fontSize: 15,
      fontWeight: FontWeight.w600,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
    ),
    behavior: SnackBarBehavior.floating,
    elevation: 4,
  );
}