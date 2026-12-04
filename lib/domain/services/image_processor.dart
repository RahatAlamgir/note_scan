import '../../core/utils/result.dart';
import '../entities/crop_quad.dart';
import '../enums/export_format.dart';
import '../enums/page_filter.dart';

/// Edits images. Heavy work runs off the UI thread in the implementation.
abstract interface class ImageProcessor {
  /// Builds the edited page image: rotate, then crop (corners are on the
  /// rotated page), then filter at [filterAmount] percent. Writes a
  /// JPEG to [outputPath]. The original file is not changed.
  Future<Result<void>> process({
    required String originalPath,
    required String outputPath,
    required PageFilter filter,
    int filterAmount = defaultFilterAmount,
    required int rotation,
    required CropQuad crop,
    int quality = 90,
  });

  /// Writes a small preview of [sourcePath] to [outputPath].
  Future<Result<void>> createThumbnail({
    required String sourcePath,
    required String outputPath,
    int maxSide = 360,
  });

  /// Re-encodes [sourcePath] as [format] (png or jpg) at [outputPath].
  Future<Result<void>> convert({
    required String sourcePath,
    required String outputPath,
    required ExportFormat format,
    int quality = 85,
  });

  /// Looks for the paper in [sourcePath] and returns its four corners, or
  /// null when no clear page is found.
  Future<Result<CropQuad?>> detectDocument(String sourcePath);
}
