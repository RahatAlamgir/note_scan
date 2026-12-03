import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Holds the selected [ThemeMode]. Persisted in Phase 5 (step 5.1).
class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  /// Changes the app theme mode.
  void setMode(ThemeMode mode) => state = mode;
}

/// Theme mode used by the root app widget.
final themeModeProvider =
    NotifierProvider<ThemeModeController, ThemeMode>(ThemeModeController.new);
