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

/// Consistent corner radii for Spatial Neon-Glass surfaces.
abstract final class AppRadii {
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 20;
  static const double glass = 28;
  static const double pill = 999;
}

/// Deep Dark Mode 3D Spatial & Floating Neon-Glass palette constants.
abstract final class MidnightPalette {
  // Obsidian canvas & smoked glass surfaces
  static const Color obsidianBackground = Color(0xFF06080F);
  static const Color midnightTeal = Color(0xFF090B14);
  static const Color deepBackground = Color(0xFF0C0F1A);
  static const Color forestEmerald = Color(0xFF161B2E);
  static const Color primarySurface = Color(0xFF131726);
  static const Color graphiteGlass = Color(0xFF171C2E);
  static const Color elevatedSurface = Color(0xFF1E253D);

  // Neon & luminous accents
  static const Color electricMint = Color(0xFF00F0FF);
  static const Color glacierCyan = Color(0xFF00E5FF);
  static const Color mutedLavender = Color(0xFF8B5CF6);
  static const Color neonViolet = Color(0xFF7C3AED);
  static const Color neonMagenta = Color(0xFFEC4899);
  static const Color champagneGold = Color(0xFFFBBF24);

  // Typography & borders
  static const Color primaryText = Color(0xFFF8FAFC);
  static const Color secondaryText = Color(0xFFA5B4CE);
  static const Color mutedText = Color(0xFF6E7E9B);
  static const Color border = Color(0xFF28324E);

  // Semantic
  static const Color success = Color(0xFF34D399);
  static const Color warning = Color(0xFFFBBF24);
  static const Color error = Color(0xFFFB7185);
}

/// Theme-aware visual tokens for both Dark (Obsidian Neon-Glass) and Light modes.
@immutable
class AppSpatialTokens extends ThemeExtension<AppSpatialTokens> {
  const AppSpatialTokens({
    required this.bgTop,
    required this.bgBottom,
    required this.ambientPrimary,
    required this.ambientSecondary,
    required this.ambientTertiary,
    required this.surface,
    required this.elevatedSurface,
    required this.glassSurface,
    required this.glassSurfaceBottom,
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
  final Color ambientTertiary;
  final Color surface;
  final Color elevatedSurface;
  final Color glassSurface;
  final Color glassSurfaceBottom;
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
    ambientPrimary: Color(0x4000F0FF),
    ambientSecondary: Color(0x3D8B5CF6),
    ambientTertiary: Color(0x30EC4899),
    surface: Color(0xCC131726),
    elevatedSurface: MidnightPalette.elevatedSurface,
    glassSurface: Color(0xA6131726),
    glassSurfaceBottom: Color(0x730C0F1A),
    glassBorder: Color(0x26FFFFFF),
    glassHighlight: Color(0x1A00F0FF),
    heroStart: Color(0xFF161E35),
    heroEnd: Color(0xFF0E1324),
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
    bgTop: Color(0xFFEEF3FF),
    bgBottom: Color(0xFFF7F9FC),
    ambientPrimary: Color(0x2800C4CC),
    ambientSecondary: Color(0x247C3AED),
    ambientTertiary: Color(0x1CEC4899),
    surface: Color(0xFFFFFFFF),
    elevatedSurface: Color(0xFFEEF2F8),
    glassSurface: Color(0xCCFFFFFF),
    glassSurfaceBottom: Color(0xA6F4F7FC),
    glassBorder: Color(0x261E293B),
    glassHighlight: Color(0x80FFFFFF),
    heroStart: Color(0xFF13192F),
    heroEnd: Color(0xFF1E1B3A),
    mint: Color(0xFF0891B2),
    cyan: Color(0xFF0284C7),
    lavender: Color(0xFF7C3AED),
    gold: Color(0xFFD97706),
    success: Color(0xFF059669),
    warning: Color(0xFFD97706),
    error: Color(0xFFE11D48),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF64748B),
    border: Color(0xFFD8E0EC),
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
    Color? ambientTertiary,
    Color? surface,
    Color? elevatedSurface,
    Color? glassSurface,
    Color? glassSurfaceBottom,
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
      ambientTertiary: ambientTertiary ?? this.ambientTertiary,
      surface: surface ?? this.surface,
      elevatedSurface: elevatedSurface ?? this.elevatedSurface,
      glassSurface: glassSurface ?? this.glassSurface,
      glassSurfaceBottom: glassSurfaceBottom ?? this.glassSurfaceBottom,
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
      ambientTertiary: Color.lerp(ambientTertiary, other.ambientTertiary, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      elevatedSurface: Color.lerp(elevatedSurface, other.elevatedSurface, t)!,
      glassSurface: Color.lerp(glassSurface, other.glassSurface, t)!,
      glassSurfaceBottom: Color.lerp(
        glassSurfaceBottom,
        other.glassSurfaceBottom,
        t,
      )!,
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
