import 'package:drift/drift.dart';

/// Table `app_settings`: simple key/value pairs for user preferences.
@DataClassName('SettingRow')
class AppSettingsTable extends Table {
  @override
  String get tableName => 'app_settings';

  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
