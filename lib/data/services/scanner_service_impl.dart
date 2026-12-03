import 'package:cunning_document_scanner/cunning_document_scanner.dart';

import '../../core/errors/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/services/scanner_service.dart';

/// [ScannerService] using the ML Kit / VisionKit scanner screen.
class ScannerServiceImpl implements ScannerService {
  const ScannerServiceImpl();

  @override
  Future<Result<List<String>>> scan() async {
    try {
      final result = await CunningDocumentScanner.scanDocuments();
      return Result.ok(result?.images ?? const []);
    } on CunningDocumentScannerException catch (e) {
      final denied = e.code == 'permission_denied';
      return Result.err(
        denied
            ? PermissionFailure('Camera access is needed to scan.', permanent: false, cause: e)
            : ScanFailure('The scanner could not start.', cause: e),
      );
    } on Object catch (e) {
      return Result.err(ScanFailure('The scanner could not start.', cause: e));
    }
  }
}
