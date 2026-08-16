import 'package:flutter/material.dart';

/// Lumen Atelier — ivory paper, ink, champagne gold.
class AppColors {
  static const Color primary = Color(0xFFC6A46A);
  static const Color primaryLight = Color(0xFFE4D2A4);
  static const Color primarySoft = Color(0xFFF3E8D2);
  static const Color primaryMuted = Color(0xFF8F7544);

  static const Color accent = Color(0xFFC6A46A);
  static const Color accentLight = Color(0xFFE4D2A4);
  static const Color accentDeep = Color(0xFF8F7544);
  static const Color success = Color(0xFF5C8A6E);
  static const Color successDeep = Color(0xFF3E6250);
  static const Color warning = Color(0xFFC6A46A);
  static const Color error = Color(0xFFB85C5C);
  static const Color coin = Color(0xFFE4D2A4);
  static const Color onGold = Color(0xFF16130F);

  static const Color background = Color(0xFFF4EFE6);
  static const Color surface = Color(0xFFFAF6EF);
  static const Color surfaceElevated = Color(0xFFFFFBF4);
  static const Color surfaceVariant = Color(0xFFECE4D6);
  static const Color border = Color(0xFFD8CFC0);
  static const Color borderBright = Color(0xFFC6A46A);

  static const Color textPrimary = Color(0xFF16130F);
  static const Color textSecondary = Color(0xFF6E675C);
  static const Color textMuted = Color(0xFF9A9286);
  static const Color onPrimary = Color(0xFF16130F);
  static const Color onSurface = textPrimary;
  static const Color onSurfaceVariant = textSecondary;

  static const Color navBar = Color(0xFFFAF6EF);
  static const Color navActive = primary;
  static const Color navInactive = Color(0xFF9A9286);

  static const Color darkBackground = Color(0xFF12100C);
  static const Color darkSurface = Color(0xFF1C1914);
  static const Color darkCard = Color(0xFF242018);
  static const Color trueBlack = Color(0xFF0A0908);
  static const Color darkInk = Color(0xFFF4EFE6);

  static const Color lightBackground = background;
  static const Color lightSurface = surface;
  static const Color lightPrimaryTint = Color(0xFFF3E8D2);
  static const Color lightWarmTint = Color(0xFFECE4D6);
  static const Color lightTextPrimary = textPrimary;

  static const Color salon = Color(0xFF12100C);
  static const Color salonCard = Color(0xFF1C1914);
  static const Color salonLine = Color(0xFF3A3428);

  static const List<Color> papers = [
    Color(0xFFF3E6C4),
    Color(0xFFD5E4D8),
    Color(0xFFE8D6D2),
    Color(0xFFD6DFE8),
    Color(0xFFDDD6E6),
    Color(0xFFE8D8C4),
    Color(0xFFFAF6EF),
  ];

  static const List<Color> extraPapers = [
    Color(0xFFE4C9C4),
    Color(0xFFC9DFD6),
    Color(0xFFF0E4B8),
  ];

  static Color paperAt(int index, {bool extras = false}) {
    final all = extras ? [...papers, ...extraPapers] : papers;
    if (all.isEmpty) return surface;
    return all[index % all.length];
  }

  static Color ink(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkInk : textPrimary;

  static Color muted(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? const Color(0xFFB8AFA4) : textSecondary;

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFECE4D6), Color(0xFFF4EFE6)],
  );

  static const LinearGradient gameGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFECE4D6), Color(0xFFF4EFE6), Color(0xFFF4EFE6)],
    stops: [0.0, 0.45, 1.0],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE4D2A4), Color(0xFFC6A46A)],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE4D2A4), Color(0xFFC6A46A)],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFECE4D6), Color(0xFFF4EFE6)],
  );

  static const LinearGradient goldShimmer = LinearGradient(
    colors: [Color(0xFFF0E2B8), Color(0xFFC6A46A)],
  );

  static const LinearGradient shopPromoGradient = LinearGradient(
    colors: [Color(0xFF1C1914), Color(0xFF12100C)],
  );

  static const LinearGradient vipGoldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF0E2B8), Color(0xFFC6A46A), Color(0xFF8F7544)],
  );

  static const LinearGradient shopVipHeroGradient = LinearGradient(
    colors: [Color(0xFF242018), Color(0xFF12100C)],
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF7AA48A), Color(0xFF5C8A6E)],
  );

  static const LinearGradient cardGlow = LinearGradient(
    colors: [Color(0xFFFAF6EF), Color(0xFFECE4D6)],
  );

  static List<BoxShadow> softShadow({double opacity = 0.08}) => [
        BoxShadow(
          color: const Color(0xFF16130F).withValues(alpha: opacity),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ];
}
