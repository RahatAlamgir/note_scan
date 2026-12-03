import 'package:share_plus/share_plus.dart';

import '../../core/errors/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/services/share_service.dart';

/// [ShareService] using the system share sheet (share_plus).
class ShareServiceImpl implements ShareService {
  const ShareServiceImpl();

  @override
  Future<Result<void>> shareFiles(List<String> paths, {String? subject}) {
    return Result.guard(
      () async {
        await SharePlus.instance.share(
          ShareParams(
            files: [for (final p in paths) XFile(p)],
            subject: subject,
          ),
        );
      },
      onError: (e) =>
          UnexpectedFailure('Could not open the share sheet.', cause: e),
    );
  }
}
