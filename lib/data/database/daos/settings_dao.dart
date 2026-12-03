import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/settings_table.dart';

part 'settings_dao.g.dart';

/// Reads and writes key/value preferences.
@DriftAccessor(tables: [AppSettingsTable])
class SettingsDao extends DatabaseAccessor<AppDatabase> with _$SettingsDaoMixin {
  SettingsDao(super.db);

  /// Live map of every saved key.
  Stream<Map<String, String>> watchAll() {
    return select(appSettingsTable).watch().map((rows) => {for (final r in rows) r.key: r.value});
  }

  Future<Map<String, String>> getAll() async {
    final rows = await select(appSettingsTable).get();
    return {for (final r in rows) r.key: r.value};
  }

  /// Saves several keys in one transaction.
  Future<void> putAll(Map<String, String> values) {
    return batch((b) {
      for (final e in values.entries) {
        b.insert(appSettingsTable, AppSettingsTableCompanion.insert(key: e.key, value: e.value), mode: InsertMode.insertOrReplace);
      }
    });
  }
}
