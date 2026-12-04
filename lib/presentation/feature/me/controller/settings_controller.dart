import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/providers/data_providers.dart';
import '../../../../domain/entities/app_settings.dart';
import '../../../../domain/enums/app_theme_mode.dart';
import '../../../../domain/enums/page_filter.dart';
import '../../../../domain/enums/page_size.dart';
import '../../../../domain/enums/sort_option.dart';

/// Saved preferences (live). Defaults until the first value arrives.
final settingsProvider = StreamProvider<AppSettings>((ref) => ref.watch(settingsRepositoryProvider).watch());

/// Current settings, or defaults while loading.
final currentSettingsProvider = Provider<AppSettings>((ref) => ref.watch(settingsProvider).value ?? const AppSettings());

/// Changes one preference and saves it.
class SettingsActions {
  SettingsActions(this._ref);

  final Ref _ref;

  Future<void> _update(AppSettings Function(AppSettings) change) async {
    final repo = _ref.read(settingsRepositoryProvider);
    await repo.save(change(await repo.load()));
  }

  Future<void> setThemeMode(AppThemeMode mode) => _update((s) => s.copyWith(themeMode: mode));
  Future<void> setQuality(int quality) => _update((s) => s.copyWith(exportQuality: quality));
  Future<void> setPageSize(PageSize size) => _update((s) => s.copyWith(defaultPageSize: size));
  Future<void> setSort(SortOption sort) => _update((s) => s.copyWith(sort: sort));
  Future<void> setGridView(bool grid) => _update((s) => s.copyWith(gridView: grid));

  /// Remembers the strength last used for [filter].
  Future<void> setFilterAmount(PageFilter filter, int amount) =>
      _update((s) => s.copyWith(filterAmounts: {...s.filterAmounts, filter: amount.clamp(0, 100)}));
}

final settingsActionsProvider = Provider<SettingsActions>(SettingsActions.new);

ThemeMode _toMaterial(AppThemeMode m) => switch (m) {
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.dark => ThemeMode.dark,
      AppThemeMode.system => ThemeMode.system,
    };

AppThemeMode _fromMaterial(ThemeMode m) => switch (m) {
      ThemeMode.light => AppThemeMode.light,
      ThemeMode.dark => AppThemeMode.dark,
      ThemeMode.system => AppThemeMode.system,
    };

/// Selected [ThemeMode]: read from the saved settings, saved when changed.
class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => _toMaterial(ref.watch(currentSettingsProvider).themeMode);

  /// Changes the app theme mode (shown at once, then saved).
  void setMode(ThemeMode mode) {
    state = mode;
    ref.read(settingsActionsProvider).setThemeMode(_fromMaterial(mode));
  }
}

/// Theme mode used by the root app widget.
final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(ThemeModeController.new);
