import 'package:flutter/material.dart';
import '../design_tokens/colors.dart';

class AppTheme {
  static ThemeData _baseTheme(ColorScheme cs, TextTheme textTheme) {
    final base = ThemeData.from(colorScheme: cs, textTheme: textTheme);

    return base.copyWith(
      scaffoldBackgroundColor: cs.surface,
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        elevation: 1,
        centerTitle: false,
        titleTextStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: cs.onSurface),
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        filled: true,
        fillColor: cs.surfaceContainerHighest,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        hintStyle: base.textTheme.bodyMedium?.copyWith(color: cs.onSurface.withAlpha((0.6 * 255).round())),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: cs.primary,
          foregroundColor: cs.onPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: base.textTheme.labelLarge?.copyWith(color: cs.onPrimary),
        ),
      ),
      cardTheme: base.cardTheme.copyWith(
        color: cs.surface,
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      listTileTheme: base.listTileTheme.copyWith(
        iconColor: cs.primary,
        textColor: cs.onSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
      textTheme: base.textTheme.copyWith(
        titleLarge: TextStyle(color: cs.onSurface, fontSize: 18, fontWeight: FontWeight.w700),
        bodyLarge: TextStyle(color: cs.onSurface, fontSize: 16),
        bodyMedium: TextStyle(color: cs.onSurface, fontSize: 14),
        labelLarge: TextStyle(color: cs.onSurface, fontSize: 14, fontWeight: FontWeight.w600),
      ),
      floatingActionButtonTheme: base.floatingActionButtonTheme.copyWith(
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
      ),
    );
  }

  static ThemeData lightTheme() {
    final cs = ColorScheme.fromSeed(seedColor: AppColors.primary, brightness: Brightness.light).copyWith(
      primary: AppColors.primary,
      secondary: AppColors.accent,
      surface: AppColors.surface,
      surfaceContainerHighest: AppColors.surfaceVariant,
      outline: AppColors.outline,
      onPrimary: Colors.white,
      onSurface: AppColors.text,
    );

    return _baseTheme(cs, Typography.blackMountainView);
  }

  static ThemeData darkTheme() {
    final cs = ColorScheme.fromSeed(seedColor: AppColors.primary, brightness: Brightness.dark).copyWith(
      primary: AppColors.primary,
      secondary: AppColors.accent,
      surface: const Color(0xFF131B2D),
      surfaceContainerHighest: const Color(0xFF1E273E),
      outline: const Color(0xFF415066),
      onPrimary: Colors.white,
      onSurface: Colors.white,
    );

    return _baseTheme(cs, Typography.whiteMountainView);
  }
}
