import 'package:flutter/material.dart';

import 'constants.dart';

/// Темы «Campus Streetwear». Светлая — тёплый бежевый фон и белые карточки,
/// тёмная — отдельно подобранная, а не инверсия: почти чёрный фон,
/// чуть светлее карточки, бежевый текст и более яркий красный для контраста.
abstract final class AppTheme {
  static const double radius = 22;

  static ThemeData light() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: kBrandColor,
          brightness: Brightness.light,
        ).copyWith(
          primary: kBrandColor,
          onPrimary: Colors.white,
          primaryContainer: const Color(0xFFFFDAD8),
          onPrimaryContainer: const Color(0xFF410006),
          secondary: kInk,
          onSecondary: Colors.white,
          secondaryContainer: kBeige,
          onSecondaryContainer: kInk,
          surface: const Color(0xFFFAF7F2),
          onSurface: kInk,
          onSurfaceVariant: const Color(0xFF6B6460),
          surfaceContainerLowest: Colors.white,
          surfaceContainerLow: const Color(0xFFF7F2EB),
          surfaceContainer: kBeige,
          surfaceContainerHigh: const Color(0xFFECE4D9),
          surfaceContainerHighest: const Color(0xFFE5DCCF),
          outline: const Color(0xFFB9AFA5),
          outlineVariant: const Color(0xFFE2D9CD),
        );
    return _build(scheme);
  }

  static ThemeData dark() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: kBrandColor,
          brightness: Brightness.dark,
        ).copyWith(
          primary: const Color(0xFFFF4D5E),
          onPrimary: Colors.white,
          primaryContainer: const Color(0xFF7A0717),
          onPrimaryContainer: const Color(0xFFFFDAD8),
          secondary: kBeige,
          onSecondary: kInk,
          secondaryContainer: const Color(0xFF2E2A27),
          onSecondaryContainer: kBeige,
          surface: kInk,
          onSurface: kBeige,
          onSurfaceVariant: const Color(0xFFB5ADA4),
          surfaceContainerLowest: const Color(0xFF1C1B1A),
          surfaceContainerLow: const Color(0xFF1F1D1C),
          surfaceContainer: const Color(0xFF242221),
          surfaceContainerHigh: const Color(0xFF2C2A28),
          surfaceContainerHighest: const Color(0xFF353230),
          outline: const Color(0xFF6E6762),
          outlineVariant: const Color(0xFF3A3633),
        );
    return _build(scheme);
  }

  static ThemeData _build(ColorScheme scheme) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: kFontBody,
    );
    // Крупные заголовки и цены — Unbounded, остальной текст — Manrope.
    final text = base.textTheme.copyWith(
      displaySmall: base.textTheme.displaySmall?.copyWith(
        fontFamily: kFontDisplay,
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: base.textTheme.headlineMedium?.copyWith(
        fontFamily: kFontDisplay,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontFamily: kFontDisplay,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontFamily: kFontDisplay,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      titleSmall: base.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      labelLarge: base.textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
      ),
    );
    final rounded = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );
    return base.copyWith(
      textTheme: text,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: rounded,
        clipBehavior: Clip.antiAlias,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: text.labelLarge?.copyWith(fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        side: BorderSide(color: scheme.outlineVariant),
        backgroundColor: scheme.surfaceContainerLowest,
        selectedColor: scheme.onSurface,
        secondarySelectedColor: scheme.onSurface,
        labelStyle: text.labelLarge?.copyWith(color: scheme.onSurface),
        secondaryLabelStyle: text.labelLarge?.copyWith(color: scheme.surface),
        checkmarkColor: scheme.surface,
        showCheckmark: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primary.withValues(alpha: 0.14),
        elevation: 0,
        labelTextStyle: WidgetStatePropertyAll(
          text.labelMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.onSurface,
        contentTextStyle: text.bodyMedium?.copyWith(color: scheme.surface),
        actionTextColor: scheme.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
