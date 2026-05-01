import 'package:flutter/material.dart';

import '../utils/constants.dart';

/// Neutral “product” chrome — flat surfaces, tight radius, restrained shadow.
abstract final class AppTheme {
  static ThemeData light() {
    const surface = Color(0xFFF8FAFC);
    final scheme = ColorScheme.light(
      primary: const Color(0xFF0F172A),
      onPrimary: Colors.white,
      secondary: const Color(0xFF64748B),
      onSecondary: Colors.white,
      surface: Colors.white,
      onSurface: const Color(0xFF0F172A),
      surfaceContainerHighest: const Color(0xFFE2E8F0),
      outline: const Color(0xFFCBD5E1),
      outlineVariant: const Color(0xFFE2E8F0),
      error: const Color(0xFFDC2626),
      onError: Colors.white,
    );

    return _build(
      scheme,
      scaffold: surface,
      isDark: false,
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.dark(
      primary: const Color(0xFFF1F5F9),
      onPrimary: const Color(0xFF0F172A),
      secondary: const Color(0xFF94A3B8),
      onSecondary: const Color(0xFF0F172A),
      surface: const Color(0xFF1E293B),
      onSurface: const Color(0xFFF8FAFC),
      surfaceContainerHighest: const Color(0xFF334155),
      outline: const Color(0xFF475569),
      outlineVariant: const Color(0xFF334155),
      error: const Color(0xFFF87171),
      onError: const Color(0xFF0F172A),
    );

    return _build(
      scheme,
      scaffold: const Color(0xFF0F172A),
      isDark: true,
    );
  }

  static ThemeData _build(
    ColorScheme scheme, {
    required Color scaffold,
    required bool isDark,
  }) {
    final baseText = ThemeData(brightness: scheme.brightness).textTheme;

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      scaffoldBackgroundColor: scaffold,
      colorScheme: scheme,
      splashFactory: InkRipple.splashFactory,
      dividerTheme: DividerThemeData(color: scheme.outline.withValues(alpha: isDark ? 0.45 : 0.65)),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        backgroundColor: scaffold,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        height: 64,
        indicatorColor: scheme.surfaceContainerHighest.withValues(alpha: isDark ? 0.55 : 0.65),
        backgroundColor: scheme.surface,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      tabBarTheme: TabBarThemeData(
        dividerColor: scheme.outline.withValues(alpha: 0.35),
        labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: scheme.surfaceContainerHighest.withValues(alpha: 0.98),
        contentTextStyle: TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          minimumSize: const Size(0, 40),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        hintStyle: TextStyle(color: scheme.secondary.withValues(alpha: 0.75)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: scheme.outline.withValues(alpha: 0.55)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: scheme.outline.withValues(alpha: 0.45)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: scheme.primary.withValues(alpha: 0.85), width: 1.5),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      textTheme: baseText.copyWith(
        headlineSmall: baseText.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.35,
          fontSize: 22,
          color: scheme.onSurface,
        ),
        titleMedium: baseText.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 16,
          letterSpacing: -0.1,
          color: scheme.onSurface,
        ),
        titleSmall: baseText.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: scheme.onSurface.withValues(alpha: 0.92),
        ),
        bodyLarge: baseText.bodyLarge?.copyWith(
          fontWeight: FontWeight.w400,
          fontSize: 15,
          height: 1.35,
          color: scheme.onSurface,
        ),
        bodyMedium: baseText.bodyMedium?.copyWith(
          fontWeight: FontWeight.w400,
          fontSize: 13,
          height: 1.35,
          color: scheme.secondary,
        ),
        labelLarge: baseText.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 12,
          letterSpacing: 0.15,
          color: scheme.onSurface.withValues(alpha: 0.85),
        ),
      ),
    );
  }

  static String greetingLabel(String? email) {
    final name = (email ?? '').split('@').first.trim();
    if (name.isEmpty) return kAppTitle;
    return 'Hi, $name';
  }
}
