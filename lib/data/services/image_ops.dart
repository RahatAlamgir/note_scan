import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../domain/entities/crop_quad.dart';
import '../../domain/enums/export_format.dart';
import '../../domain/enums/page_filter.dart';

/// Plain synchronous image functions (no Flutter, no plugins). They are
/// slow on big photos, so `ImageProcessorImpl` runs them in an isolate.
abstract final class ImageOps {
  /// Longest side of a processed page, in pixels.
  static const int maxProcessedSide = 2400;

  static img.Image _decode(String path) {
    final decoded = img.decodeImage(File(path).readAsBytesSync());
    if (decoded == null) throw FormatException('Not a readable image: $path');
    return img.bakeOrientation(decoded);
  }

  /// Rotate, crop (corners on the rotated page), filter, then write a JPEG.
  static void processToFile({
    required String originalPath,
    required String outputPath,
    required PageFilter filter,
    required int rotation,
    required CropQuad crop,
    required int quality,
  }) {
    var image = _decode(originalPath);
    image = _limitSize(image, maxProcessedSide);
    final turns = ((rotation % 360) + 360) % 360;
    if (turns != 0) image = img.copyRotate(image, angle: turns);
    // The crop corners are given on the rotated page (what the user sees).
    if (!crop.isFull) image = _applyCrop(image, crop);
    image = _applyFilter(image, filter);
    _write(outputPath, img.encodeJpg(image, quality: quality.clamp(1, 100)));
  }

  /// Writes a small JPEG whose longest side is [maxSide].
  static void thumbnailToFile({
    required String sourcePath,
    required String outputPath,
    required int maxSide,
  }) {
    final image = _limitSize(_decode(sourcePath), maxSide);
    _write(outputPath, img.encodeJpg(image, quality: 80));
  }

  /// Re-encodes an image as PNG or JPEG.
  static void convertToFile({
    required String sourcePath,
    required String outputPath,
    required ExportFormat format,
    required int quality,
  }) {
    final image = _decode(sourcePath);
    final Uint8List bytes = switch (format) {
      ExportFormat.png => img.encodePng(image),
      ExportFormat.jpg => img.encodeJpg(image, quality: quality.clamp(1, 100)),
      ExportFormat.pdf => throw ArgumentError('PDF is not an image format'),
    };
    _write(outputPath, bytes);
  }

  static void _write(String path, Uint8List bytes) {
    final file = File(path);
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(bytes, flush: true);
  }

  static img.Image _limitSize(img.Image image, int maxSide) {
    final longest = math.max(image.width, image.height);
    if (longest <= maxSide) return image;
    return image.width >= image.height
        ? img.copyResize(
            image,
            width: maxSide,
            interpolation: img.Interpolation.average,
          )
        : img.copyResize(
            image,
            height: maxSide,
            interpolation: img.Interpolation.average,
          );
  }

  /// Maps the crop quad to a straight rectangle (also fixes perspective).
  static img.Image _applyCrop(img.Image src, CropQuad crop) {
    img.Point at(NormalizedPoint p) => img.Point(
      p.x.clamp(0, 1) * (src.width - 1),
      p.y.clamp(0, 1) * (src.height - 1),
    );
    final tl = at(crop.topLeft),
        tr = at(crop.topRight),
        br = at(crop.bottomRight),
        bl = at(crop.bottomLeft);
    double dist(img.Point a, img.Point b) =>
        math.sqrt(math.pow(a.x - b.x, 2) + math.pow(a.y - b.y, 2));
    final width = math.max(2, ((dist(tl, tr) + dist(bl, br)) / 2).round());
    final height = math.max(2, ((dist(tl, bl) + dist(tr, br)) / 2).round());
    return img.copyRectify(
      src,
      topLeft: tl,
      topRight: tr,
      bottomLeft: bl,
      bottomRight: br,
      interpolation: img.Interpolation.linear,
      toImage: img.Image(
        width: width,
        height: height,
        numChannels: src.numChannels,
      ),
    );
  }

  /// Same look as the live preview in the editor (see `PageFilterStyle`).
  static img.Image _applyFilter(img.Image image, PageFilter filter) {
    switch (filter) {
      case PageFilter.original:
        return image;
      case PageFilter.lighten:
        return img.adjustColor(image, brightness: 1.12, contrast: 0.95);
      case PageFilter.enhance:
        return img.adjustColor(
          image,
          contrast: 1.3,
          saturation: 1.1,
          brightness: 1.04,
        );
      case PageFilter.blackAndWhite:
        return img.adjustColor(img.grayscale(image), contrast: 1.4);
      case PageFilter.noShadow:
        return img.adjustColor(image, brightness: 1.22, contrast: 1.12);
    }
  }
}
