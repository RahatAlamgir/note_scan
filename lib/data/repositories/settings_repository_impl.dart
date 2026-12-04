import '../../core/errors/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/enums/app_theme_mode.dart';
import '../../domain/enums/page_filter.dart';
import '../../domain/enums/page_size.dart';
import '../../domain/enums/sort_option.dart';
import '../../domain/repositories/settings_repository.dart';
import '../database/app_database.dart';

/// Saves [AppSettings] as key/value rows in the database.
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._db);

  final AppDatabase _db;

  static const _theme = 'theme_mode';
  static const _quality = 'export_quality';
  static const _pageSize = 'default_page_size';
  static const _sort = 'sort';
  static const _grid = 'grid_view';
  static String _amountKey(PageFilter f) => 'filter_amount_${f.name}';

  @override
  Stream<AppSettings> watch() => _db.settingsDao.watchAll().map(_fromMap);

  @override
  Future<AppSettings> load() async => _fromMap(await _db.settingsDao.getAll());

  @override
  Future<Result<void>> save(AppSettings s) {
    return Result.guard(
      () => _db.settingsDao.putAll({
        _theme: s.themeMode.name,
        _quality: '${s.exportQuality}',
        _pageSize: s.defaultPageSize.name,
        _sort: s.sort.name,
        _grid: '${s.gridView}',
        for (final e in s.filterAmounts.entries) _amountKey(e.key): '${e.value}',
      }),
      onError: (e) => DatabaseFailure('Could not save your settings.', cause: e),
    );
  }

  /// Missing or unreadable values fall back to the defaults.
  static AppSettings _fromMap(Map<String, String> m) {
    const d = AppSettings();
    return AppSettings(
      themeMode: _enum(AppThemeMode.values, m[_theme], d.themeMode),
      exportQuality: (int.tryParse(m[_quality] ?? '') ?? d.exportQuality).clamp(1, 100),
      defaultPageSize: _enum(PageSize.values, m[_pageSize], d.defaultPageSize),
      sort: _enum(SortOption.values, m[_sort], d.sort),
      gridView: m[_grid] == null ? d.gridView : m[_grid] == 'true',
      filterAmounts: {
        for (final f in PageFilter.values)
          if (int.tryParse(m[_amountKey(f)] ?? '') != null) f: int.parse(m[_amountKey(f)]!).clamp(0, 100),
      },
    );
  }

  static T _enum<T extends Enum>(List<T> values, String? name, T fallback) {
    for (final v in values) {
      if (v.name == name) return v;
    }
    return fallback;
  }
}
