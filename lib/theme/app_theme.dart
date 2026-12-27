/// Visual design tokens and light/dark Material 3 themes for Hareg Bingo.
///
/// The signature look is a "Neo-Arcade Bingo Hall": a deep indigo/plum
/// backdrop, warm gold win moments, glossy letter orbs, and cream-paper
/// cartelas in light mode that switch to deep indigo cards in dark mode.
library;

import 'package:flutter/material.dart';

class AppTheme {
  const AppTheme._();

  /// Condensed display face for BINGO letters, card numbers, and win text.
  static const String displayFont = 'Display';

  /// Rounded body face for menus, labels, and supporting copy.
  static const String bodyFont = 'Rounded';

  static const Color brandPrimary = Color(0xFF15803D);
  static const Color winAccent = Color(0xFFE8A800);
  static const Color winGoldBorder = Color(0xFFF7C948);

  // ------------------------- Neo-arcade backdrop --------------------------
  static const Color arcadeTop = Color(0xFF271154);
  static const Color arcadeMid = Color(0xFF1A0D3A);
  static const Color arcadeBottom = Color(0xFF0F0722);

  static const Color arcadeTopLight = Color(0xFFF5F0FF);
  static const Color arcadeMidLight = Color(0xFFEDE4FF);
  static const Color arcadeBottomLight = Color(0xFFF9F6FF);

  // ---------------------------- Paper cartelas ----------------------------
  // Light mode cartelas use warm cream paper with dark ink.
  static const Color paperLight = Color(0xFFFFFDF6);
  static const Color paperInkLight = Color(0xFF282043);
  static const Color paperMutedLight = Color(0xFF6C6480);
  static const Color paperLineLight = Color(0xFFD8CCB2);
  static const Color paperCellLight = Color(0xFFF1E9D7);
  static const Color paperFreeLight = Color(0xFF0F5C36);

  // Dark mode cartelas use deep indigo paper with light ink.
  static const Color paperDark = Color(0xFF21173F);
  static const Color paperInkDark = Color(0xFFF7F2FF);
  static const Color paperMutedDark = Color(0xFFBCB0D9);
  static const Color paperLineDark = Color(0xFF4B3A82);
  static const Color paperCellDark = Color(0xFF2B2050);
  static const Color paperFreeDark = Color(0xFF6FE7A4);

  /// Full-screen background gradient behind the card grid.
  static LinearGradient backdropGradient(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[arcadeTop, arcadeMid, arcadeBottom],
        stops: <double>[0, 0.55, 1],
      );
    }
    return const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: <Color>[arcadeTopLight, arcadeMidLight, arcadeBottomLight],
      stops: <double>[0, 0.55, 1],
    );
  }

  /// Soft radial glow used at the top of the play surface.
  static RadialGradient glowGradient(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return RadialGradient(
        center: Alignment.topCenter,
        radius: 0.9,
        colors: <Color>[
          const Color(0xFF6B3FC6).withValues(alpha: 0.38),
          const Color(0xFF3A1E7A).withValues(alpha: 0.12),
          Colors.transparent,
        ],
        stops: const <double>[0, 0.45, 1],
      );
    }
    return RadialGradient(
      center: Alignment.topCenter,
      radius: 0.9,
      colors: <Color>[
        const Color(0xFF9F7CF0).withValues(alpha: 0.22),
        const Color(0xFFC9B6FF).withValues(alpha: 0.08),
        Colors.transparent,
      ],
      stops: const <double>[0, 0.5, 1],
    );
  }

  /// Translucent "glass shelf" under the letter dock.
  static LinearGradient shelfGradient(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[Color(0xFF2A1556), Color(0xFF150C2C)],
      );
    }
    return const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: <Color>[Color(0xFFFFFFFF), Color(0xFFEFE7FF)],
    );
  }

  static Color paper(Brightness brightness) =>
      brightness == Brightness.dark ? paperDark : paperLight;

  static Color paperCell(Brightness brightness) =>
      brightness == Brightness.dark ? paperCellDark : paperCellLight;

  static Color paperInk(Brightness brightness) =>
      brightness == Brightness.dark ? paperInkDark : paperInkLight;

  static Color paperMuted(Brightness brightness) =>
      brightness == Brightness.dark ? paperMutedDark : paperMutedLight;

  static Color paperLine(Brightness brightness) =>
      brightness == Brightness.dark ? paperLineDark : paperLineLight;

  static Color paperFree(Brightness brightness) =>
      brightness == Brightness.dark ? paperFreeDark : paperFreeLight;

  static ThemeData light() {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: brandPrimary,
      brightness: Brightness.light,
      primary: brandPrimary,
      secondary: const Color(0xFF166534),
      tertiary: winAccent,
      surface: const Color(0xFFFFFBFF),
    );
    return _baseTheme(scheme).copyWith(
      scaffoldBackgroundColor: arcadeBottomLight,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFFFFBFF),
        foregroundColor: paperInkLight,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }

  static ThemeData dark() {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: brandPrimary,
      brightness: Brightness.dark,
      primary: const Color(0xFF3DDC84),
      secondary: const Color(0xFF22C55E),
      tertiary: const Color(0xFFF7C948),
      surface: const Color(0xFF1A1038),
    );
    return _baseTheme(scheme).copyWith(
      scaffoldBackgroundColor: arcadeBottom,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1B0F38),
        foregroundColor: Color(0xFFF6F1FF),
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }

  static ThemeData _baseTheme(ColorScheme scheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: bodyFont,
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.65),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        showDragHandle: true,
        backgroundColor: scheme.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
    );
  }

  /// Ensures WCAG-compliant foreground contrast over user-picked mark colors.
  static Color contrastOnColor(Color background) {
    return ThemeData.estimateBrightnessForColor(background) == Brightness.dark
        ? Colors.white
        : const Color(0xFF111827);
  }
}
