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
    int filterAmount = defaultFilterAmount,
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
    image = applyFilter(image, filter, filterAmount);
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

  /// Applies [filter] at [amount] percent (0 = no change, 100 = strongest).
  /// The editor preview uses the same numbers (see `PageFilterStyle`), except
  /// "No shadow", which needs the whole picture and is only approximated there.
  static img.Image applyFilter(img.Image image, PageFilter filter, int amount) {
    if (filter == PageFilter.original) return image;
    final s = amount.clamp(0, 100) / 100.0;
    var im = image;
    if (im.format != img.Format.uint8 || im.numChannels < 3) {
      im = im.convert(format: img.Format.uint8, numChannels: 3);
    }
    final px = im.toUint8List();
    final nc = im.numChannels;
    switch (filter) {
      case PageFilter.original:
        break;
      case PageFilter.lighten:
        _lut(px, nc, _lutOf(1 + 0.6 * s, 110 * s));
      case PageFilter.enhance:
        final g = 1 + 2.2 * s;
        _lut(px, nc, _lutOf(g, 135 * (1 - g) + 30 * s));
      case PageFilter.blackAndWhite:
        // Grey, then a steep curve around the paper tone: paper turns white, ink black.
        final g = 1 + 6 * s;
        final lut = _lutOf(g, 145 * (1 - g));
        for (var i = 0; i + 2 < px.length; i += nc) {
          final grey = (px[i] * 77 + px[i + 1] * 150 + px[i + 2] * 29) >> 8;
          final v = lut[grey];
          px[i] = v;
          px[i + 1] = v;
          px[i + 2] = v;
        }
      case PageFilter.noShadow:
        _removeShadows(im, px, nc, s);
    }
    return im;
  }

  /// 256-entry table for out = in * gain + offset.
  static Uint8List _lutOf(double gain, double offset) {
    final t = Uint8List(256);
    for (var v = 0; v < 256; v++) {
      t[v] = (v * gain + offset).round().clamp(0, 255);
    }
    return t;
  }

  /// Maps every colour channel (not alpha) through [lut].
  static void _lut(Uint8List px, int nc, Uint8List lut) {
    for (var i = 0; i < px.length; i += nc) {
      px[i] = lut[px[i]];
      px[i + 1] = lut[px[i + 1]];
      px[i + 2] = lut[px[i + 2]];
    }
  }

  /// Evens out the lighting: estimates how bright the paper is at every spot
  /// (dark ink is removed from that estimate) and lifts darker areas, such as
  /// shadows, to white. [s] (0..1) is how much of that is applied.
  static void _removeShadows(img.Image im, Uint8List px, int nc, double s) {
    final w = im.width, h = im.height;
    if (w < 16 || h < 16) return;
    final sw = math.max(16, w ~/ 8), sh = math.max(16, h ~/ 8);
    // 1. Small brightness map (average of a few samples per cell).
    var small = Uint8List(sw * sh);
    for (var y = 0; y < sh; y++) {
      for (var x = 0; x < sw; x++) {
        var sum = 0, n = 0;
        for (var dy = 0; dy < 4; dy++) {
          for (var dx = 0; dx < 4; dx++) {
            final xx = math.min(w - 1, (x * w + dx * w ~/ 4) ~/ sw), yy = math.min(h - 1, (y * h + dy * h ~/ 4) ~/ sh);
            final i = (yy * w + xx) * nc;
            sum += (px[i] * 77 + px[i + 1] * 150 + px[i + 2] * 29) >> 8;
            n++;
          }
        }
        small[y * sw + x] = sum ~/ n;
      }
    }
    // 2. Brightest value nearby (removes ink and thin lines), then smooth.
    small = _maxFilter(small, sw, sh, 3);
    small = _boxBlur(small, sw, sh, 4);
    // 3. Lift every pixel by 255 / paper brightness there (bilinear lookup).
    final t = math.min(1.0, s * 2.2);
    final contrast = _lutOf(1 + 0.8 * s, 190 * (1 - (1 + 0.8 * s)));
    final x0 = Int32List(w), x1 = Int32List(w);
    final fx = Float32List(w);
    for (var x = 0; x < w; x++) {
      final gx = ((x + 0.5) * sw / w - 0.5).clamp(0.0, sw - 1.0);
      x0[x] = gx.floor();
      x1[x] = math.min(sw - 1, x0[x] + 1);
      fx[x] = gx - x0[x];
    }
    for (var y = 0; y < h; y++) {
      final gy = ((y + 0.5) * sh / h - 0.5).clamp(0.0, sh - 1.0);
      final y0 = gy.floor(), y1 = math.min(sh - 1, y0 + 1);
      final fy = gy - y0;
      for (var x = 0; x < w; x++) {
        final top = small[y0 * sw + x0[x]] * (1 - fx[x]) + small[y0 * sw + x1[x]] * fx[x];
        final bot = small[y1 * sw + x0[x]] * (1 - fx[x]) + small[y1 * sw + x1[x]] * fx[x];
        final paper = top * (1 - fy) + bot * fy;
        final factor = 1 + (math.min(3.5, 255 / math.max(paper, 60)) - 1) * t;
        final i = (y * w + x) * nc;
        px[i] = contrast[math.min(255, (px[i] * factor).round())];
        px[i + 1] = contrast[math.min(255, (px[i + 1] * factor).round())];
        px[i + 2] = contrast[math.min(255, (px[i + 2] * factor).round())];
      }
    }
  }

  /// Largest value inside a square of radius [r] around every pixel.
  static Uint8List _maxFilter(Uint8List a, int w, int h, int r) {
    final tmp = Uint8List(w * h), out = Uint8List(w * h);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        var m = 0;
        for (var d = math.max(0, x - r); d <= math.min(w - 1, x + r); d++) {
          if (a[y * w + d] > m) m = a[y * w + d];
        }
        tmp[y * w + x] = m;
      }
    }
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        var m = 0;
        for (var d = math.max(0, y - r); d <= math.min(h - 1, y + r); d++) {
          if (tmp[d * w + x] > m) m = tmp[d * w + x];
        }
        out[y * w + x] = m;
      }
    }
    return out;
  }

  /// Average inside a square of radius [r] around every pixel.
  static Uint8List _boxBlur(Uint8List a, int w, int h, int r) {
    final tmp = Float32List(w * h);
    final out = Uint8List(w * h);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final lo = math.max(0, x - r), hi = math.min(w - 1, x + r);
        var sum = 0;
        for (var d = lo; d <= hi; d++) {
          sum += a[y * w + d];
        }
        tmp[y * w + x] = sum / (hi - lo + 1);
      }
    }
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final lo = math.max(0, y - r), hi = math.min(h - 1, y + r);
        var sum = 0.0;
        for (var d = lo; d <= hi; d++) {
          sum += tmp[d * w + x];
        }
        out[y * w + x] = (sum / (hi - lo + 1)).round();
      }
    }
    return out;
  }
}
