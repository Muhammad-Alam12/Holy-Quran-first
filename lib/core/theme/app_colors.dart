import 'package:flutter/material.dart';

/// v1.3.0 (v4 UI): ONE palette for the whole app, taken from FIRST's Home
/// screen (title, prayer card, Quick Access tiles, next-event card): warm
/// cream parchment, espresso / walnut browns, a burnished gold accent and
/// sand tiles. The dark theme is a deep espresso night with the same gold.
/// Names are kept from the earlier emerald palette so every screen that
/// reads AppColors / the theme picks the Home look up automatically.
class AppColors {
  AppColors._();

  /// Walnut brown (Home title, tile icons): primary actions, selection.
  static const Color primary = Color(0xFF4E342E);

  /// Espresso (prayer card): headers, gradients, emphasis.
  static const Color secondary = Color(0xFF3E2723);
  static const Color deepGreen = secondary; // legacy name

  /// Darkest stop of the hero gradients.
  static const Color midnight = Color(0xFF2A1A15);

  /// Mocha (prayer card highlight stop).
  static const Color mocha = Color(0xFF5D4037);

  /// Gold (Home accent): accents, highlights, ornaments.
  static const Color accent = Color(0xFFC8973A);
  static const Color gold = accent;

  /// Light gold for ornaments drawn on the brown hero panels.
  static const Color goldLight = Color(0xFFEBD3A0);

  /// Deep gold for gold text on light surfaces (readable contrast).
  static const Color goldDeep = Color(0xFF8A6420);

  /// Home background (cream parchment).
  static const Color background = Color(0xFFFDF6E3);
  static const Color card = Color(0xFFFFFCF5);
  static const Color text = Color(0xFF3E2723);
  static const Color mutedText = Color(0xFF7A5F55);
  static const Color divider = Color(0xFFEADFC8);

  /// Sand: Home Quick Access tiles.
  static const Color sand = Color(0xFFD4C4A8);

  /// Soft parchment (Home quick-access panel).
  static const Color parchment = Color(0xFFF5F0E1);

  /// Tonal containers (names kept from v1.2): soft walnut, soft gold.
  static const Color emeraldSoft = Color(0xFFF0E4D2);
  static const Color goldSoft = Color(0xFFF6EBD3);
  static const Color primaryDark = secondary;

  /// Tinted surface for chips, inputs and selected tiles (light theme).
  static const Color surfaceTint = parchment;

  // Dark theme: espresso night.
  static const Color darkBackground = Color(0xFF17100D);
  static const Color darkCard = Color(0xFF221814);
  static const Color darkSurfaceHigh = Color(0xFF30231D);
  static const Color darkPrimary = Color(0xFFE2C28A);
  static const Color lightText = Color(0xFFF6EEDD);
  static const Color darkMutedText = Color(0xFFBCAAA4);
  static const Color darkDivider = Color(0xFF3A2B24);

  // Semantic colours (status, calendar events, compass).
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFC98A2B);
  static const Color danger = Color(0xFFC62828);
  static const Color info = Color(0xFF1565C0);
  static const Color mourning = Color(0xFF7A2E2E);

  /// Hero gradient: FIRST's prayer card (mocha into espresso).
  static const LinearGradient headerGradient = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [mocha, secondary, midnight],
    stops: [0, 0.6, 1],
  );

  /// Dark-theme hero gradient.
  static const LinearGradient headerGradientDark = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [Color(0xFF4A3129), Color(0xFF33221C), Color(0xFF1F1410)],
    stops: [0, 0.6, 1],
  );

  /// Thin gold sheen used for hairlines on hero panels and ornaments.
  static const LinearGradient goldSheen = LinearGradient(
    colors: [Color(0x00C8973A), accent, Color(0x00C8973A)],
  );

  /// Cream page wash (Home background), top to bottom.
  static const LinearGradient pageWash = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFDF6E3), Color(0xFFF8EDD6)],
  );
}

/// Spacing scale (dp). Screens space their blocks with these steps.
class AppSpacing {
  AppSpacing._();
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
}

/// Elevation: soft, warm shadows instead of Material's grey drop shadows.
class AppShadows {
  AppShadows._();

  /// Resting cards.
  static List<BoxShadow> soft(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: (dark ? Colors.black : AppColors.secondary).withValues(
          alpha: dark ? 0.28 : 0.06,
        ),
        blurRadius: 14,
        offset: const Offset(0, 4),
      ),
    ];
  }

  /// Hero panels and raised elements.
  static List<BoxShadow> raised(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: (dark ? Colors.black : AppColors.secondary).withValues(
          alpha: dark ? 0.45 : 0.24,
        ),
        blurRadius: 24,
        spreadRadius: -4,
        offset: const Offset(0, 12),
      ),
    ];
  }
}
