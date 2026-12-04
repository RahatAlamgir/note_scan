import 'dart:isolate';

import '../../core/errors/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/crop_quad.dart';
import '../../domain/enums/export_format.dart';
import '../../domain/enums/page_filter.dart';
import '../../domain/services/image_processor.dart';
import 'document_detector.dart';
import 'image_ops.dart';

/// [ImageProcessor] built on the `image` package. Every call runs in its own
/// isolate so the UI never freezes.
class ImageProcessorImpl implements ImageProcessor {
  const ImageProcessorImpl();

  Future<Result<void>> _run(void Function() work, String message) {
    return Result.guard(
      () => Isolate.run(work),
      onError: (e) => ImageFailure(message, cause: e),
    );
  }

  @override
  Future<Result<void>> process({
    required String originalPath,
    required String outputPath,
    required PageFilter filter,
    int filterAmount = defaultFilterAmount,
    required int rotation,
    required CropQuad crop,
    int quality = 90,
  }) {
    return _run(
      () => ImageOps.processToFile(
        originalPath: originalPath,
        outputPath: outputPath,
        filter: filter,
        filterAmount: filterAmount,
        rotation: rotation,
        crop: crop,
        quality: quality,
      ),
      'Could not process this page.',
    );
  }

  @override
  Future<Result<void>> createThumbnail({
    required String sourcePath,
    required String outputPath,
    int maxSide = 360,
  }) {
    return _run(
      () => ImageOps.thumbnailToFile(
        sourcePath: sourcePath,
        outputPath: outputPath,
        maxSide: maxSide,
      ),
      'Could not create the preview.',
    );
  }

  @override
  Future<Result<void>> convert({
    required String sourcePath,
    required String outputPath,
    required ExportFormat format,
    int quality = 85,
  }) {
    return _run(
      () => ImageOps.convertToFile(
        sourcePath: sourcePath,
        outputPath: outputPath,
        format: format,
        quality: quality,
      ),
      'Could not convert the image.',
    );
  }

  @override
  Future<Result<CropQuad?>> detectDocument(String sourcePath) {
    return Result.guard(
      () => Isolate.run(() => DocumentDetector.detectFile(sourcePath)),
      onError: (e) =>
          ImageFailure('Could not look for the page edges.', cause: e),
    );
  }
}
