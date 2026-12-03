import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Shortcuts to theme values so widgets never hard-code colours.
extension AppThemeContext on BuildContext {
  /// Current colour scheme.
  ColorScheme get colors => Theme.of(this).colorScheme;

  /// Current text theme.
  TextTheme get texts => Theme.of(this).textTheme;

  /// True when the dark theme is active.
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// Amber that is readable as text/icon colour on the surface.
  Color get primaryText => isDark ? AppColors.primaryTextDark : AppColors.primaryText;

  /// Muted text colour.
  Color get secondaryText => colors.onSurfaceVariant;

  /// Soft grey-beige fill (search bars, segmented controls).
  Color get softFill => colors.surfaceContainerHighest;

  /// Hairline border colour.
  Color get lineColor => colors.outlineVariant;

  /// Success colour for the current theme.
  Color get successColor => isDark ? AppColors.successDark : AppColors.success;
}
