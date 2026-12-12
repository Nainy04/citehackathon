import 'package:flutter/material.dart';

/// Centralized 8-point spacing scale with 4-point subdivisions.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double page = 20;
  static const double section = 24;
  static const double xl = 32;
  static const double xxl = 40;
}

/// Consistent corner radii for Midnight Focus Spatial Glass surfaces.
abstract final class AppRadii {
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 20;
  static const double glass = 24;
  static const double pill = 999;
}

/// Midnight Focus — Spatial Glass Edition palette constants.
abstract final class MidnightPalette {
  // Primary dark surfaces
  static const Color obsidianBackground = Color(0xFF101615);
  static const Color midnightTeal = Color(0xFF122C2C);
  static const Color deepBackground = Color(0xFF151E1B);
  static const Color forestEmerald = Color(0xFF174638);
  static const Color primarySurface = Color(0xFF1C2925);
  static const Color graphiteGlass = Color(0xFF293936);
  static const Color elevatedSurface = Color(0xFF30433C);

  // Accents
  static const Color electricMint = Color(0xFFB8F5A5);
  static const Color glacierCyan = Color(0xFF86DDE1);
  static const Color mutedLavender = Color(0xFFB8ABE8);
  static const Color champagneGold = Color(0xFFE7C58B);

  // Typography & borders
  static const Color primaryText = Color(0xFFF1F6F4);
  static const Color secondaryText = Color(0xFFA7B8AF);
  static const Color mutedText = Color(0xFF8B9E95);
  static const Color border = Color(0xFF3A5047);

  // Semantic
  static const Color success = Color(0xFF7BD6A5);
  static const Color warning = Color(0xFFE7C58B);
  static const Color error = Color(0xFFF08080);
}

/// Theme-aware visual tokens for both Dark (Midnight Focus) and Light modes.
@immutable
class AppSpatialTokens extends ThemeExtension<AppSpatialTokens> {
  const AppSpatialTokens({
    required this.bgTop,
    required this.bgBottom,
    required this.ambientPrimary,
    required this.ambientSecondary,
    required this.surface,
    required this.elevatedSurface,
    required this.glassSurface,
    required this.glassBorder,
    required this.glassHighlight,
    required this.heroStart,
    required this.heroEnd,
    required this.mint,
    required this.cyan,
    required this.lavender,
    required this.gold,
    required this.success,
    required this.warning,
    required this.error,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.border,
  });

  final Color bgTop;
  final Color bgBottom;
  final Color ambientPrimary;
  final Color ambientSecondary;
  final Color surface;
  final Color elevatedSurface;
  final Color glassSurface;
  final Color glassBorder;
  final Color glassHighlight;
  final Color heroStart;
  final Color heroEnd;
  final Color mint;
  final Color cyan;
  final Color lavender;
  final Color gold;
  final Color success;
  final Color warning;
  final Color error;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color border;

  static const AppSpatialTokens dark = AppSpatialTokens(
    bgTop: MidnightPalette.midnightTeal,
    bgBottom: MidnightPalette.obsidianBackground,
    ambientPrimary: Color(0x38174638),
    ambientSecondary: Color(0x2286DDE1),
    surface: MidnightPalette.primarySurface,
    elevatedSurface: MidnightPalette.elevatedSurface,
    glassSurface: Color(0xBF293936),
    glassBorder: Color(0x33F1F6F4),
    glassHighlight: Color(0x1CF1F6F4),
    heroStart: MidnightPalette.forestEmerald,
    heroEnd: MidnightPalette.midnightTeal,
    mint: MidnightPalette.electricMint,
    cyan: MidnightPalette.glacierCyan,
    lavender: MidnightPalette.mutedLavender,
    gold: MidnightPalette.champagneGold,
    success: MidnightPalette.success,
    warning: MidnightPalette.warning,
    error: MidnightPalette.error,
    textPrimary: MidnightPalette.primaryText,
    textSecondary: MidnightPalette.secondaryText,
    textMuted: MidnightPalette.mutedText,
    border: MidnightPalette.border,
  );

  static const AppSpatialTokens light = AppSpatialTokens(
    bgTop: Color(0xFFE7F2EE),
    bgBottom: Color(0xFFF4F8F6),
    ambientPrimary: Color(0x30B8F5A5),
    ambientSecondary: Color(0x2886DDE1),
    surface: Color(0xFFFFFFFF),
    elevatedSurface: Color(0xFFECF4F1),
    glassSurface: Color(0xCCFFFFFF),
    glassBorder: Color(0x33174638),
    glassHighlight: Color(0x80FFFFFF),
    heroStart: Color(0xFF174638),
    heroEnd: Color(0xFF122C2C),
    mint: Color(0xFF157A56),
    cyan: Color(0xFF0E7C86),
    lavender: Color(0xFF6B59C8),
    gold: Color(0xFFB37B22),
    success: Color(0xFF188653),
    warning: Color(0xFFB37B22),
    error: Color(0xFFC94444),
    textPrimary: Color(0xFF101B18),
    textSecondary: Color(0xFF425951),
    textMuted: Color(0xFF6B8179),
    border: Color(0xFFD2E0DA),
  );

  static AppSpatialTokens of(BuildContext context) {
    return Theme.of(context).extension<AppSpatialTokens>() ??
        (Theme.of(context).brightness == Brightness.dark ? dark : light);
  }

  @override
  AppSpatialTokens copyWith({
    Color? bgTop,
    Color? bgBottom,
    Color? ambientPrimary,
    Color? ambientSecondary,
    Color? surface,
    Color? elevatedSurface,
    Color? glassSurface,
    Color? glassBorder,
    Color? glassHighlight,
    Color? heroStart,
    Color? heroEnd,
    Color? mint,
    Color? cyan,
    Color? lavender,
    Color? gold,
    Color? success,
    Color? warning,
    Color? error,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? border,
  }) {
    return AppSpatialTokens(
      bgTop: bgTop ?? this.bgTop,
      bgBottom: bgBottom ?? this.bgBottom,
      ambientPrimary: ambientPrimary ?? this.ambientPrimary,
      ambientSecondary: ambientSecondary ?? this.ambientSecondary,
      surface: surface ?? this.surface,
      elevatedSurface: elevatedSurface ?? this.elevatedSurface,
      glassSurface: glassSurface ?? this.glassSurface,
      glassBorder: glassBorder ?? this.glassBorder,
      glassHighlight: glassHighlight ?? this.glassHighlight,
      heroStart: heroStart ?? this.heroStart,
      heroEnd: heroEnd ?? this.heroEnd,
      mint: mint ?? this.mint,
      cyan: cyan ?? this.cyan,
      lavender: lavender ?? this.lavender,
      gold: gold ?? this.gold,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      border: border ?? this.border,
    );
  }

  @override
  AppSpatialTokens lerp(ThemeExtension<AppSpatialTokens>? other, double t) {
    if (other is! AppSpatialTokens) return this;
    return AppSpatialTokens(
      bgTop: Color.lerp(bgTop, other.bgTop, t)!,
      bgBottom: Color.lerp(bgBottom, other.bgBottom, t)!,
      ambientPrimary: Color.lerp(ambientPrimary, other.ambientPrimary, t)!,
      ambientSecondary: Color.lerp(
        ambientSecondary,
        other.ambientSecondary,
        t,
      )!,
      surface: Color.lerp(surface, other.surface, t)!,
      elevatedSurface: Color.lerp(elevatedSurface, other.elevatedSurface, t)!,
      glassSurface: Color.lerp(glassSurface, other.glassSurface, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      glassHighlight: Color.lerp(glassHighlight, other.glassHighlight, t)!,
      heroStart: Color.lerp(heroStart, other.heroStart, t)!,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
      mint: Color.lerp(mint, other.mint, t)!,
      cyan: Color.lerp(cyan, other.cyan, t)!,
      lavender: Color.lerp(lavender, other.lavender, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
    );
  }
}
