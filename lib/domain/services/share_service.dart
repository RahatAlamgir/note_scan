import '../../core/utils/result.dart';

/// Opens the system share sheet.
abstract interface class ShareService {
  Future<Result<void>> shareFiles(List<String> paths, {String? subject});
}
