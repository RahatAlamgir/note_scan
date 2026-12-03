import 'package:material_ui/material_ui.dart';

/// Amber/orange palette from the design canvas (Tokens board). Light + dark.
abstract final class AppColors {
  // ---- Light ----
  static const Color primary = Color(0xFFFFA000);
  static const Color onPrimary = Color(0xFF1F1300);
  static const Color primaryContainer = Color(0xFFFFE0A3);
  static const Color accent = Color(0xFFFB8C00);
  static const Color background = Color(0xFFFFFBF5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF5EEE3);
  static const Color text = Color(0xFF1C1B1F);
  static const Color textSecondary = Color(0xFF6B6459);
  static const Color error = Color(0xFFB3261E);
  static const Color success = Color(0xFF2E7D32);
  static const Color line = Color(0xFFE8DFD0);

  /// Amber used for text/icons on light surfaces (passes 4.5:1 contrast).
  static const Color primaryText = Color(0xFF8A5600);

  // ---- Dark ----
  static const Color primaryDark = Color(0xFFFFB300);
  static const Color primaryContainerDark = Color(0xFF5C3D00);
  static const Color accentDark = Color(0xFFFFA726);
  static const Color backgroundDark = Color(0xFF121212);
  static const Color surfaceDark = Color(0xFF1E1E1E);
  static const Color surfaceVariantDark = Color(0xFF2A2A2A);
  static const Color textDark = Color(0xFFECE6DD);
  static const Color textSecondaryDark = Color(0xFFA89F91);
  static const Color errorDark = Color(0xFFF2B8B5);
  static const Color successDark = Color(0xFF81C784);
  static const Color lineDark = Color(0xFF3A3631);
  static const Color primaryTextDark = Color(0xFFFFB300);

  /// Paper colour used for scanned-page placeholders (same in both themes).
  static const Color paper = Color(0xFFF1EBDD);

  /// Camera screen is always dark, in both themes.
  static const Color camera = Color(0xFF000000);
  static const Color onCamera = Color(0xFFFFFFFF);
  static const Color cameraScrim = Color(0xA6000000);
}
