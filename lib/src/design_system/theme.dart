import 'package:flutter/material.dart';

import 'tokens.dart';

abstract final class StudyTheme {
  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);
  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: StudyPalette.indigo,
          brightness: brightness,
        ).copyWith(
          primary: dark ? const Color(0xFFAEBBFF) : const Color(0xFF365F43),
          onPrimary: Color(dark ? 0xFF1D2B60 : 0xFFFFFFFF),
          primaryContainer: Color(dark ? 0xFF2D3656 : 0xFFE2ECDF),
          onPrimaryContainer: Color(dark ? 0xFFDBE1FF : 0xFF3D6247),
          surface: Color(dark ? 0xFF1B263B : 0xFFFFFFFF),
          surfaceContainerHighest: Color(dark ? 0xFF2A3650 : 0xFFEEF1F7),
          onSurface: Color(dark ? 0xFFE6EBF6 : 0xFF253C2E),
          onSurfaceVariant: Color(dark ? 0xFFB0BDD2 : 0xFF556B58),
          outline: Color(dark ? 0xFF8795AF : 0xFF7E8AA2),
          outlineVariant: Color(dark ? 0xFF3B4962 : 0xFFD7E2D2),
          error: Color(dark ? 0xFFFFADB5 : 0xFFB42332),
          errorContainer: Color(dark ? 0xFF48252D : 0xFFFFF0F1),
        );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: StudyTypography.latinFamily,
      fontFamilyFallback: StudyTypography.chineseFallback,
    );
    return base.copyWith(
      scaffoldBackgroundColor: Colors.transparent,
      extensions: [dark ? StudyColors.dark : StudyColors.light],
      textTheme: base.textTheme
          .copyWith(
            headlineSmall: const TextStyle(
              fontSize: 20,
              height: 1.6,
              fontWeight: FontWeight.w600,
            ),
            titleLarge: const TextStyle(
              fontSize: 16,
              height: 1.8,
              fontWeight: FontWeight.w600,
            ),
            titleMedium: const TextStyle(fontSize: 15, height: 1.95),
            bodyLarge: const TextStyle(fontSize: 14, height: 1.9),
            bodyMedium: const TextStyle(fontSize: 14, height: 1.9),
            labelLarge: const TextStyle(
              fontSize: 13,
              height: 1.6,
              fontWeight: FontWeight.w500,
            ),
          )
          .apply(
            bodyColor: scheme.onSurface,
            displayColor: scheme.onSurface,
            fontFamily: StudyTypography.latinFamily,
            fontFamilyFallback: StudyTypography.chineseFallback,
          ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        centerTitle: false,
        elevation: 0,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: StudyPalette.mint,
        linearTrackColor: dark
            ? const Color(0xFF2A3650)
            : const Color(0xFFEDF0F5),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(44, 44),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(44, 44),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? scheme.surface : const Color(0xABFFFFFA),
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
    );
  }
}
