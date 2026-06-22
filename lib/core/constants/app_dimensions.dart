/// Geometric tokens for Peblo.
///
/// High border-radii throughout because sharp corners read as "adult/corporate"
/// to children — extreme rounding (24–32 dp) signals friendliness and safety.
abstract final class AppDimensions {
  // ── Spacing (8-point grid) ───────────────────────────────────────────
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;
  static const xxxl = 64.0;

  // ── Border radii ─────────────────────────────────────────────────────
  static const radiusXs = 8.0;
  static const radiusSm = 12.0;
  static const radiusMd = 20.0;
  static const radiusLg = 28.0;
  static const radiusXl = 36.0;
  static const radiusCircle = 9999.0;

  // ── Component sizes ──────────────────────────────────────────────────
  static const buddySize = 120.0;
  static const buddyRingThickness = 4.0;
  static const buttonHeight = 60.0;
  static const optionButtonHeight = 58.0;
  static const quizHeaderHeight = 48.0;

  // ── Layout ───────────────────────────────────────────────────────────
  static const contentMaxWidth = 500.0;
  static const cardPadding = 20.0;
  static const screenHorizontalPadding = 20.0;

  // ── Elevation ────────────────────────────────────────────────────────
  static const elevationCard = 0.0; // Use shadows via BoxDecoration
  static const shadowBlurCard = 24.0;
  static const shadowOffsetCard = 8.0;

  // ── Animation durations ──────────────────────────────────────────────
  static const durationFast = 200;
  static const durationMedium = 350;
  static const durationSlow = 500;
  static const durationBuddyFloat = 2200;
  static const durationShake = 450;
  static const durationConfetti = 3000;

  // ── Buddy float amplitude ────────────────────────────────────────────
  static const buddyFloatOffset = 12.0;
}