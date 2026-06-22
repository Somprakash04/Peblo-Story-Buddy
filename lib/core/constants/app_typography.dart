import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Peblo type system.
///
/// Nunito is the sole typeface — its extreme roundness maps perfectly to the
/// playful, non-threatening character that children's apps demand.  The size
/// scale skews large relative to adult apps (minimum body 16 sp) for
/// comfortable reading by 5–8-year-olds.
abstract final class AppTypography {
  // ── Display — hero moments (welcome title, success) ──────────────────
  static TextStyle get displayXL => GoogleFonts.nunito(
    fontSize: 40,
    fontWeight: FontWeight.w900,
    color: AppColors.textOnDark,
    letterSpacing: -0.5,
    height: 1.1,
  );

  static TextStyle get displayLarge => GoogleFonts.nunito(
    fontSize: 32,
    fontWeight: FontWeight.w900,
    color: AppColors.textHeading,
    letterSpacing: -0.5,
    height: 1.2,
  );

  static TextStyle get displayMedium => GoogleFonts.nunito(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    color: AppColors.textHeading,
    height: 1.3,
  );

  // ── Headline — card titles, section headers ──────────────────────────
  static TextStyle get headlineLarge => GoogleFonts.nunito(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    color: AppColors.textHeading,
    height: 1.3,
  );

  static TextStyle get headlineMedium => GoogleFonts.nunito(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.textHeading,
    height: 1.4,
  );

  // ── Body — story narration text (line-height 1.8 for readability) ────
  static TextStyle get bodyLarge => GoogleFonts.nunito(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: AppColors.textBody,
    height: 1.8,
    letterSpacing: 0.1,
  );

  static TextStyle get bodyMedium => GoogleFonts.nunito(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: AppColors.textBody,
    height: 1.6,
  );

  // ── Label — quiz options, buttons, badges ───────────────────────────
  static TextStyle get labelXL => GoogleFonts.nunito(
    fontSize: 20,
    fontWeight: FontWeight.w800,
    color: AppColors.textOnDark,
    letterSpacing: 0.2,
  );

  static TextStyle get labelLarge => GoogleFonts.nunito(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: AppColors.textHeading,
  );

  static TextStyle get labelMedium => GoogleFonts.nunito(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.textCaption,
    letterSpacing: 0.5,
  );

  // ── Caption — secondary info ─────────────────────────────────────────
  static TextStyle get caption => GoogleFonts.nunito(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.textCaption,
  );

  // ── Helpers for colour overrides ─────────────────────────────────────
  static TextStyle withColor(TextStyle base, Color color) =>
      base.copyWith(color: color);

  static TextStyle onDark(TextStyle base) =>
      base.copyWith(color: AppColors.textOnDark);
}