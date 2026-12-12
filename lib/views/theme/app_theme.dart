import 'package:flutter/material.dart';

import 'app_visual_tokens.dart';

/// Midnight Focus — Spatial Glass Edition theme for Beat the Scroll.
///
/// Plugged into `main.dart` via `theme: AppTheme.light, darkTheme: AppTheme.dark`.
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
            secondary: MidnightPalette.glacierCyan,
            onSecondary: MidnightPalette.obsidianBackground,
            secondaryContainer: MidnightPalette.graphiteGlass,
            onSecondaryContainer: MidnightPalette.primaryText,
            tertiary: MidnightPalette.mutedLavender,
            onTertiary: MidnightPalette.obsidianBackground,
            tertiaryContainer: Color(0xFF2B2740),
            onTertiaryContainer: MidnightPalette.primaryText,
            error: MidnightPalette.error,
            onError: MidnightPalette.obsidianBackground,
            errorContainer: Color(0xFF3E2023),
            onErrorContainer: Color(0xFFFFDADA),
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
            seedColor: const Color(0xFF174638),
            brightness: Brightness.light,
          ).copyWith(
            primary: tokens.mint,
            onPrimary: Colors.white,
            primaryContainer: const Color(0xFFD5F3E3),
            onPrimaryContainer: const Color(0xFF0D2E22),
            secondary: tokens.cyan,
            secondaryContainer: const Color(0xFFDDF3F5),
            onSecondaryContainer: const Color(0xFF0E373C),
            tertiary: tokens.lavender,
            surface: const Color(0xFFF4F8F6),
            onSurface: tokens.textPrimary,
            onSurfaceVariant: tokens.textSecondary,
            outline: tokens.textMuted,
            outlineVariant: tokens.border,
            surfaceContainerLowest: Colors.white,
            surfaceContainerLow: tokens.surface,
            surfaceContainer: const Color(0xFFEDF4F0),
            surfaceContainerHigh: tokens.elevatedSurface,
            surfaceContainerHighest: const Color(0xFFE0ECE7),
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
          side: BorderSide(color: tokens.border.withValues(alpha: 0.75)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: tokens.border.withValues(alpha: 0.6),
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? MidnightPalette.graphiteGlass.withValues(alpha: 0.55)
            : tokens.elevatedSurface.withValues(alpha: 0.85),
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
          borderSide: BorderSide(color: tokens.border.withValues(alpha: 0.7)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: tokens.border.withValues(alpha: 0.7)),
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
          side: BorderSide(color: tokens.border),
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
            ? MidnightPalette.graphiteGlass.withValues(alpha: 0.55)
            : tokens.elevatedSurface,
        selectedColor: isDark
            ? MidnightPalette.forestEmerald
            : tokens.mint.withValues(alpha: 0.16),
        side: BorderSide(color: tokens.border.withValues(alpha: 0.7)),
        labelStyle: textTheme.labelLarge?.copyWith(
          color: tokens.textPrimary,
          fontSize: 13,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.pill),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.glass),
          side: BorderSide(color: tokens.glassBorder),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.surface,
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
