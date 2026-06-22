import 'package:flutter/material.dart';

/// Design-system colour tokens for Peblo.
///
/// Palette rationale:
/// • Background: warm lavender (#F0EEFF) — calming, never clinical
/// • Primary: vibrant coral (#FF6B4A) — playful, high-contrast CTA
/// • Secondary: electric purple (#7C3AED) — Peblo brand, trust + wonder
/// • Success: emerald (#10B981) — classic positive signal, WCAG AA on white
/// • Error: rose (#F43F5E) — warm, never scary for children
/// • Buddy glow palette: shifts with emotional state for expressiveness
abstract final class AppColors {
  // ── Backgrounds ──────────────────────────────────────────────────────
  static const background = Color(0xFFF0EEFF);
  static const surfaceCard = Color(0xFFFFFFFF);
  static const surfaceOverlay = Color(0x99000000);

  // ── Gradient stops (welcome screen) ─────────────────────────────────
  static const gradientTop = Color(0xFF5B21B6);
  static const gradientBottom = Color(0xFF2E1065);

  // ── Primary — coral CTA ──────────────────────────────────────────────
  static const primary = Color(0xFFFF6B4A);
  static const primaryLight = Color(0xFFFF9070);
  static const primaryContainer = Color(0xFFFFDDD5);
  static const onPrimary = Color(0xFFFFFFFF);

  // ── Secondary — Peblo purple ─────────────────────────────────────────
  static const secondary = Color(0xFF7C3AED);
  static const secondaryLight = Color(0xFF9D6EF5);
  static const secondaryContainer = Color(0xFFEDE9FE);
  static const onSecondary = Color(0xFFFFFFFF);

  // ── Accent — golden highlight ────────────────────────────────────────
  static const accent = Color(0xFFFFBC42);
  static const accentLight = Color(0xFFFFD580);

  // ── Semantic: success ────────────────────────────────────────────────
  static const success = Color(0xFF10B981);
  static const successLight = Color(0xFFD1FAE5);
  static const onSuccess = Color(0xFFFFFFFF);

  // ── Semantic: error ──────────────────────────────────────────────────
  static const error = Color(0xFFF43F5E);
  static const errorLight = Color(0xFFFFE4E8);
  static const onError = Color(0xFFFFFFFF);

  // ── Text ─────────────────────────────────────────────────────────────
  static const textHeading = Color(0xFF2E1065);
  static const textBody = Color(0xFF4C1D95);
  static const textCaption = Color(0xFF8B5CF6);
  static const textOnDark = Color(0xFFFFFFFF);
  static const textOnDarkMuted = Color(0xCCFFFFFF);

  // ── Quiz option states ───────────────────────────────────────────────
  static const optionIdle = Color(0xFFEDE9FE);
  static const optionIdleBorder = Color(0xFFDDD6FE);
  static const optionHover = Color(0xFFDDD6FE);
  static const optionCorrect = Color(0xFF10B981);
  static const optionCorrectBg = Color(0xFFD1FAE5);
  static const optionIncorrect = Color(0xFFF43F5E);
  static const optionIncorrectBg = Color(0xFFFFE4E8);

  // ── Buddy glow (changes per emotional state) ─────────────────────────
  static const buddyRingIdle = Color(0xFF8B5CF6);
  static const buddyRingListening = Color(0xFF06B6D4);
  static const buddyRingThinking = Color(0xFFFFBC42);
  static const buddyRingCelebrating = Color(0xFFF43F5E);
  static const buddyBg = Color(0xFF2E1065);

  // ── Shadows ──────────────────────────────────────────────────────────
  static const shadow = Color(0x207C3AED);
  static const shadowStrong = Color(0x407C3AED);
  static const cardBorder = Color(0xFFEDE9FE);
}