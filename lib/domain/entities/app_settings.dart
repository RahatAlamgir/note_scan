import '../enums/app_theme_mode.dart';
import '../enums/page_filter.dart';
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
    this.filterAmounts = const {},
  });

  final AppThemeMode themeMode;
  final int exportQuality;
  final PageSize defaultPageSize;
  final SortOption sort;

  /// True when the Files tab shows a grid instead of a list.
  final bool gridView;

  /// Last strength (percent) the user chose for each filter.
  final Map<PageFilter, int> filterAmounts;

  /// Strength to start from when [filter] is chosen.
  int amountFor(PageFilter filter) => filterAmounts[filter] ?? defaultFilterAmount;

  AppSettings copyWith({
    AppThemeMode? themeMode,
    int? exportQuality,
    PageSize? defaultPageSize,
    SortOption? sort,
    bool? gridView,
    Map<PageFilter, int>? filterAmounts,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      exportQuality: exportQuality ?? this.exportQuality,
      defaultPageSize: defaultPageSize ?? this.defaultPageSize,
      sort: sort ?? this.sort,
      gridView: gridView ?? this.gridView,
      filterAmounts: filterAmounts ?? this.filterAmounts,
    );
  }
}
