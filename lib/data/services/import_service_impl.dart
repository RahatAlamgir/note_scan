import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/errors/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/services/import_service.dart';

/// [ImportService] using the gallery picker (images) and the system file
/// picker (PDF and Word files).
class ImportServiceImpl implements ImportService {
  ImportServiceImpl({ImagePicker? imagePicker})
    : _images = imagePicker ?? ImagePicker();

  final ImagePicker _images;

  @override
  Future<Result<List<String>>> pickImages() {
    return Result.guard(() async {
      final files = await _images.pickMultiImage();
      return [for (final f in files) f.path];
    }, onError: (e) => ScanFailure('Could not open your gallery.', cause: e));
  }

  @override
  Future<Result<String?>> pickDocument() {
    return Result.guard(
      () async {
        final file = await FilePicker.pickFile(
          type: FileType.custom,
          allowedExtensions: const ['pdf', 'docx', 'pptx'],
        );
        return file?.path;
      },
      onError: (e) => ScanFailure('Could not open the file picker.', cause: e),
    );
  }
}
