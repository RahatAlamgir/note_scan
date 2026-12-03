import '../../core/utils/result.dart';
import '../entities/app_settings.dart';

/// Stores user preferences on the device.
abstract interface class SettingsRepository {
  /// Emits the current settings, then every change.
  Stream<AppSettings> watch();

  Future<AppSettings> load();

  Future<Result<void>> save(AppSettings settings);
}
