import 'package:material_ui/material_ui.dart';

import '../core/app_colors.dart';
import '../core/app_spacing.dart';
import '../core/app_typography.dart';

/// Builds the Material 3 light and dark themes from [AppColors].
abstract final class AppTheme {
  static ThemeData get light => _build(
        const ColorScheme(
          brightness: Brightness.light,
          primary: AppColors.primary,
          onPrimary: AppColors.onPrimary,
          primaryContainer: AppColors.primaryContainer,
          onPrimaryContainer: AppColors.text,
          secondary: AppColors.accent,
          onSecondary: AppColors.onPrimary,
          error: AppColors.error,
          onError: Color(0xFFFFFFFF),
          surface: AppColors.surface,
          onSurface: AppColors.text,
          onSurfaceVariant: AppColors.textSecondary,
          surfaceContainerHighest: AppColors.surfaceVariant,
          outline: AppColors.textSecondary,
          outlineVariant: AppColors.line,
        ),
        scaffold: AppColors.background,
      );

  static ThemeData get dark => _build(
        const ColorScheme(
          brightness: Brightness.dark,
          primary: AppColors.primaryDark,
          onPrimary: AppColors.onPrimary,
          primaryContainer: AppColors.primaryContainerDark,
          onPrimaryContainer: AppColors.textDark,
          secondary: AppColors.accentDark,
          onSecondary: AppColors.onPrimary,
          error: AppColors.errorDark,
          onError: Color(0xFF601410),
          surface: AppColors.surfaceDark,
          onSurface: AppColors.textDark,
          onSurfaceVariant: AppColors.textSecondaryDark,
          surfaceContainerHighest: AppColors.surfaceVariantDark,
          outline: AppColors.textSecondaryDark,
          outlineVariant: AppColors.lineDark,
        ),
        scaffold: AppColors.backgroundDark,
      );

  static ThemeData _build(ColorScheme scheme, {required Color scaffold}) {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffold,
      textTheme: AppTypography.textTheme.apply(
        bodyColor: scheme.onSurface,
        displayColor: scheme.onSurface,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffold,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 3,
        highlightElevation: 4,
        sizeConstraints: const BoxConstraints.tightFor(width: 60, height: 60),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(AppSpacing.touch, AppSpacing.touch),
          shape: const StadiumBorder(),
        ),
      ),
    );
  }
}
