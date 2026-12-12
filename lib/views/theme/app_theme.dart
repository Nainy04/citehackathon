import 'package:flutter/material.dart';

import 'app_visual_tokens.dart';

/// Deep Dark Mode 3D Spatial & Floating Neon-Glass theme for Beat the Scroll.
abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final tokens = isDark ? AppSpatialTokens.dark : AppSpatialTokens.light;

    final scheme = isDark
        ? const ColorScheme.dark(
            primary: MidnightPalette.electricMint,
            onPrimary: MidnightPalette.obsidianBackground,
            primaryContainer: MidnightPalette.forestEmerald,
            onPrimaryContainer: MidnightPalette.primaryText,
            secondary: MidnightPalette.mutedLavender,
            onSecondary: MidnightPalette.primaryText,
            secondaryContainer: MidnightPalette.graphiteGlass,
            onSecondaryContainer: MidnightPalette.primaryText,
            tertiary: MidnightPalette.neonMagenta,
            onTertiary: MidnightPalette.primaryText,
            tertiaryContainer: Color(0xFF281938),
            onTertiaryContainer: MidnightPalette.primaryText,
            error: MidnightPalette.error,
            onError: MidnightPalette.obsidianBackground,
            errorContainer: Color(0xFF3C1926),
            onErrorContainer: Color(0xFFFFD6DF),
            surface: MidnightPalette.obsidianBackground,
            onSurface: MidnightPalette.primaryText,
            onSurfaceVariant: MidnightPalette.secondaryText,
            outline: MidnightPalette.mutedText,
            outlineVariant: MidnightPalette.border,
            surfaceContainerLowest: MidnightPalette.obsidianBackground,
            surfaceContainerLow: MidnightPalette.primarySurface,
            surfaceContainer: MidnightPalette.deepBackground,
            surfaceContainerHigh: MidnightPalette.graphiteGlass,
            surfaceContainerHighest: MidnightPalette.elevatedSurface,
          )
        : ColorScheme.fromSeed(
            seedColor: const Color(0xFF0891B2),
            brightness: Brightness.light,
          ).copyWith(
            primary: tokens.mint,
            onPrimary: Colors.white,
            primaryContainer: const Color(0xFFE0F2FE),
            onPrimaryContainer: const Color(0xFF0C4A6E),
            secondary: tokens.lavender,
            secondaryContainer: const Color(0xFFEDE9FE),
            onSecondaryContainer: const Color(0xFF4C1D95),
            surface: const Color(0xFFF7F9FC),
            onSurface: tokens.textPrimary,
            onSurfaceVariant: tokens.textSecondary,
            outline: tokens.textMuted,
            outlineVariant: tokens.border,
            surfaceContainerLowest: Colors.white,
            surfaceContainerLow: tokens.surface,
            surfaceContainer: const Color(0xFFEEF2F8),
            surfaceContainerHigh: tokens.elevatedSurface,
            surfaceContainerHighest: const Color(0xFFE2E8F0),
          );

    final baseTextTheme = ThemeData(
      brightness: brightness,
      useMaterial3: true,
    ).textTheme;

    final textTheme = baseTextTheme
        .copyWith(
          displayMedium: baseTextTheme.displayMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -1.0,
          ),
          displaySmall: baseTextTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
          ),
          headlineMedium: baseTextTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
          headlineSmall: baseTextTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
          titleLarge: baseTextTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
          titleMedium: baseTextTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          titleSmall: baseTextTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          bodyMedium: baseTextTheme.bodyMedium?.copyWith(height: 1.4),
          bodySmall: baseTextTheme.bodySmall?.copyWith(height: 1.35),
          labelLarge: baseTextTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        )
        .apply(bodyColor: tokens.textPrimary, displayColor: tokens.textPrimary);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      textTheme: textTheme,
      extensions: [tokens],
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: tokens.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: tokens.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: tokens.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          side: BorderSide(color: tokens.glassBorder, width: 1.2),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: tokens.border.withValues(alpha: 0.65),
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? Colors.black.withValues(alpha: 0.35)
            : tokens.elevatedSurface.withValues(alpha: 0.9),
        hintStyle: TextStyle(color: tokens.textMuted),
        labelStyle: TextStyle(color: tokens.textSecondary),
        prefixIconColor: tokens.textSecondary,
        suffixIconColor: tokens.textSecondary,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: tokens.glassBorder, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: tokens.glassBorder, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: tokens.mint, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: tokens.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: tokens.error, width: 1.8),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 50),
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 50),
          foregroundColor: tokens.textPrimary,
          side: BorderSide(color: tokens.glassBorder, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 15),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: tokens.mint,
          textStyle: textTheme.labelLarge,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: isDark
            ? MidnightPalette.primarySurface.withValues(alpha: 0.72)
            : tokens.elevatedSurface,
        selectedColor: isDark
            ? MidnightPalette.mutedLavender.withValues(alpha: 0.28)
            : tokens.mint.withValues(alpha: 0.16),
        side: BorderSide(color: tokens.glassBorder, width: 1.1),
        labelStyle: textTheme.labelLarge?.copyWith(
          color: tokens.textPrimary,
          fontSize: 13,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.pill),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark
            ? MidnightPalette.primarySurface
            : tokens.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.glass),
          side: BorderSide(color: tokens.glassBorder, width: 1.2),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isDark
            ? MidnightPalette.primarySurface
            : tokens.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.glass),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark
            ? MidnightPalette.elevatedSurface
            : tokens.textPrimary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: isDark ? MidnightPalette.primaryText : Colors.white,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
      ),
    );
  }
}
