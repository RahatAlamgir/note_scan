import '../enums/app_theme_mode.dart';
import '../enums/page_size.dart';
import '../enums/sort_option.dart';

/// Preferences saved on the device.
class AppSettings {
  const AppSettings({
    this.themeMode = AppThemeMode.system,
    this.exportQuality = 85,
    this.defaultPageSize = PageSize.a4,
    this.sort = SortOption.newestFirst,
    this.gridView = false,
  });

  final AppThemeMode themeMode;
  final int exportQuality;
  final PageSize defaultPageSize;
  final SortOption sort;

  /// True when the Files tab shows a grid instead of a list.
  final bool gridView;

  AppSettings copyWith({
    AppThemeMode? themeMode,
    int? exportQuality,
    PageSize? defaultPageSize,
    SortOption? sort,
    bool? gridView,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      exportQuality: exportQuality ?? this.exportQuality,
      defaultPageSize: defaultPageSize ?? this.defaultPageSize,
      sort: sort ?? this.sort,
      gridView: gridView ?? this.gridView,
    );
  }
}
