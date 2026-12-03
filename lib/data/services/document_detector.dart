import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../domain/entities/crop_quad.dart';
import 'quad_finder.dart';

/// Finds the paper in a photo (no plugins, runs in an isolate).
///
/// Idea: shrink the photo, blur it, split it into "light" and "dark" with an
/// automatic threshold (Otsu), and take the biggest connected blob that does
/// not swallow the whole picture. The blob's four extreme points are the
/// corners. Both polarities are tried (white paper on a dark desk, dark paper
/// on a light desk); the blob that looks most like a four-sided shape wins.
abstract final class DocumentDetector {
  /// Longest side used for the search; small keeps it fast.
  static const int _side = 360;

  /// Returns the corners as fractions of the image, or null when no clear
  /// page was found (the caller then keeps the full page).
  static CropQuad? detectFile(String path) {
    final decoded = img.decodeImage(File(path).readAsBytesSync());
    if (decoded == null) return null;
    return detect(img.bakeOrientation(decoded));
  }

  /// Finds the page in a live camera frame. [gray] is a small brightness
  /// image ([w] x [h]); [rotation] (0, 90, 180, 270) turns it upright first.
  /// The corners are fractions of the upright image.
  static CropQuad? detectGray(Uint8List gray, int w, int h, {int rotation = 0}) {
    final turned = _rotate(gray, w, h, rotation);
    return QuadFinder.find(turned.$1, turned.$2, turned.$3);
  }

  /// Clockwise rotation of a brightness image. Returns (pixels, width, height).
  static (Uint8List, int, int) _rotate(Uint8List s, int w, int h, int degrees) {
    switch (degrees % 360) {
      case 90:
        final o = Uint8List(w * h);
        for (var y = 0; y < h; y++) {
          for (var x = 0; x < w; x++) {
            o[x * h + (h - 1 - y)] = s[y * w + x];
          }
        }
        return (o, h, w);
      case 180:
        final o = Uint8List(w * h);
        for (var i = 0; i < o.length; i++) {
          o[o.length - 1 - i] = s[i];
        }
        return (o, w, h);
      case 270:
        final o = Uint8List(w * h);
        for (var y = 0; y < h; y++) {
          for (var x = 0; x < w; x++) {
            o[(w - 1 - x) * h + y] = s[y * w + x];
          }
        }
        return (o, h, w);
      default:
        return (s, w, h);
    }
  }

  static CropQuad? detect(img.Image source) {
    final longest = source.width > source.height ? source.width : source.height;
    var small = longest > _side
        ? (source.width >= source.height
              ? img.copyResize(source, width: _side, interpolation: img.Interpolation.average)
              : img.copyResize(source, height: _side, interpolation: img.Interpolation.average))
        : source.clone();
    small = img.grayscale(small);
    final w = small.width, h = small.height;
    final plain = Uint8List(w * h);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        plain[y * w + x] = small.getPixel(x, y).r.toInt();
      }
    }
    // Straight page edges first; the brightness-blob search below is the fallback.
    final byLines = QuadFinder.find(plain, w, h);
    if (byLines != null) return byLines;
    small = img.gaussianBlur(small, radius: 2);
    final gray = Uint8List(w * h);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        gray[y * w + x] = small.getPixel(x, y).r.toInt();
      }
    }
    final (t, darkMean, lightMean) = _otsu(gray);
    // Move the cut towards the page's own tone so faint links (shadow, binding) do not join pages.
    final lightCut = (t + 0.3 * (lightMean - t)).round();
    final darkCut = (t - 0.3 * (t - darkMean)).round();

    // Opening (erode, then grow back) cuts thin bridges such as notebook
    // spirals, so the neighbouring page is not counted as part of this one.
    // Falls back to a gentler opening when the page is small.
    _Blob? best;
    for (final radius in const [11, 5, 0]) {
      for (final light in const [true, false]) {
        var mask = Uint8List(w * h);
        for (var i = 0; i < mask.length; i++) {
          mask[i] = (light ? gray[i] > lightCut : gray[i] <= darkCut) ? 1 : 0;
        }
        if (radius > 0) mask = _dilate(_erode(mask, w, h, radius), w, h, radius);
        final blob = _largestBlob(mask, w, h);
        if (blob == null) continue;
        if (best == null || blob.score > best.score) best = blob;
      }
      if (best != null && best.score >= 0.4) break;
    }
    if (best == null || best.score < 0.4) return null;

    // The opening trims the corners a little, so push them outwards by 1.5%.
    final pts = [best.tl, best.tr, best.br, best.bl].map((c) => ((c.$1 + 0.5) / w, (c.$2 + 0.5) / h)).toList();
    final cx = pts.fold(0.0, (a, c) => a + c.$1) / 4, cy = pts.fold(0.0, (a, c) => a + c.$2) / 4;
    NormalizedPoint grow((double, double) c) =>
        NormalizedPoint((c.$1 + (c.$1 - cx) * 0.015).clamp(0.0, 1.0), (c.$2 + (c.$2 - cy) * 0.015).clamp(0.0, 1.0));
    return CropQuad(topLeft: grow(pts[0]), topRight: grow(pts[1]), bottomRight: grow(pts[2]), bottomLeft: grow(pts[3]));
  }

  /// Square erosion: a pixel stays 1 only if every pixel within [r] is 1
  /// (outside the picture counts as 1, so a page at the border is not eaten).
  static Uint8List _erode(Uint8List m, int w, int h, int r) => _box(m, w, h, r, keep: false);

  /// Square dilation: a pixel becomes 1 if any pixel within [r] is 1.
  static Uint8List _dilate(Uint8List m, int w, int h, int r) => _box(m, w, h, r, keep: true);

  static Uint8List _box(Uint8List m, int w, int h, int r, {required bool keep}) {
    // Count "interesting" pixels (1s for dilation, 0s for erosion) in a window.
    final target = keep ? 1 : 0;
    final tmp = Uint8List(w * h);
    final out = Uint8List(w * h);
    final line = Int32List(w > h ? w + 1 : h + 1);
    // rows
    for (var y = 0; y < h; y++) {
      line[0] = 0;
      for (var x = 0; x < w; x++) {
        line[x + 1] = line[x] + (m[y * w + x] == target ? 1 : 0);
      }
      for (var x = 0; x < w; x++) {
        final lo = x - r < 0 ? 0 : x - r, hi = x + r >= w ? w - 1 : x + r;
        final hit = line[hi + 1] - line[lo] > 0;
        tmp[y * w + x] = keep ? (hit ? 1 : 0) : (hit ? 0 : 1);
      }
    }
    // columns
    for (var x = 0; x < w; x++) {
      line[0] = 0;
      for (var y = 0; y < h; y++) {
        line[y + 1] = line[y] + (tmp[y * w + x] == target ? 1 : 0);
      }
      for (var y = 0; y < h; y++) {
        final lo = y - r < 0 ? 0 : y - r, hi = y + r >= h ? h - 1 : y + r;
        final hit = line[hi + 1] - line[lo] > 0;
        out[y * w + x] = keep ? (hit ? 1 : 0) : (hit ? 0 : 1);
      }
    }
    return out;
  }

  /// Otsu's method: the grey level that best separates two groups.
  static (int, double, double) _otsu(Uint8List gray) {
    final hist = List<int>.filled(256, 0);
    for (final v in gray) {
      hist[v]++;
    }
    final total = gray.length;
    var sum = 0.0;
    for (var i = 0; i < 256; i++) {
      sum += i * hist[i];
    }
    var sumB = 0.0, wB = 0, best = 0.0, threshold = 127;
    for (var i = 0; i < 256; i++) {
      wB += hist[i];
      if (wB == 0) continue;
      final wF = total - wB;
      if (wF == 0) break;
      sumB += i * hist[i];
      final mB = sumB / wB, mF = (sum - sumB) / wF;
      final between = wB.toDouble() * wF * (mB - mF) * (mB - mF);
      if (between > best) {
        best = between;
        threshold = i;
      }
    }
    // Average grey of the dark and light group at the chosen cut.
    var dSum = 0.0, dN = 0, lSum = 0.0, lN = 0;
    for (var i = 0; i < 256; i++) {
      if (i <= threshold) {
        dSum += i * hist[i];
        dN += hist[i];
      } else {
        lSum += i * hist[i];
        lN += hist[i];
      }
    }
    return (threshold, dN == 0 ? 0.0 : dSum / dN, lN == 0 ? 255.0 : lSum / lN);
  }

  /// Biggest 4-connected blob of 1s that is a sensible page, or null.
  static _Blob? _largestBlob(Uint8List mask, int w, int h) {
    final seen = Uint8List(w * h);
    final stack = Int32List(w * h);
    _Blob? best;
    for (var start = 0; start < mask.length; start++) {
      if (mask[start] == 0 || seen[start] == 1) continue;
      var sp = 0;
      stack[sp++] = start;
      seen[start] = 1;
      var area = 0;
      var minSum = 1 << 30, maxSum = -(1 << 30), minDiff = 1 << 30, maxDiff = -(1 << 30);
      var tl = (0, 0), br = (0, 0), tr = (0, 0), bl = (0, 0);
      var border = 0;
      while (sp > 0) {
        final i = stack[--sp];
        final x = i % w, y = i ~/ w;
        area++;
        if (x == 0 || y == 0 || x == w - 1 || y == h - 1) border++;
        final s = x + y, d = x - y;
        if (s < minSum) {
          minSum = s;
          tl = (x, y);
        }
        if (s > maxSum) {
          maxSum = s;
          br = (x, y);
        }
        if (d > maxDiff) {
          maxDiff = d;
          tr = (x, y);
        }
        if (d < minDiff) {
          minDiff = d;
          bl = (x, y);
        }
        if (x > 0 && mask[i - 1] == 1 && seen[i - 1] == 0) {
          seen[i - 1] = 1;
          stack[sp++] = i - 1;
        }
        if (x < w - 1 && mask[i + 1] == 1 && seen[i + 1] == 0) {
          seen[i + 1] = 1;
          stack[sp++] = i + 1;
        }
        if (y > 0 && mask[i - w] == 1 && seen[i - w] == 0) {
          seen[i - w] = 1;
          stack[sp++] = i - w;
        }
        if (y < h - 1 && mask[i + w] == 1 && seen[i + w] == 0) {
          seen[i + w] = 1;
          stack[sp++] = i + w;
        }
      }
      final frac = area / (w * h);
      if (frac < 0.12 || frac > 0.97) continue; // too small, or it is the whole picture
      // A page that is the background touches (nearly) the whole border.
      if (border > 0.6 * 2 * (w + h)) continue;
      final quadArea = _polygonArea([tl, tr, br, bl]);
      if (quadArea <= 0) continue;
      final fill = area / quadArea; // 1.0 = the blob fills its four-sided shape
      if (fill > 1.15 || fill < 0.7) continue; // not four-sided
      final score = fill.clamp(0.0, 1.0) * (0.5 + frac); // prefer big and rectangular
      if (best == null || score > best.score) {
        best = _Blob(tl, tr, br, bl, score);
      }
    }
    return best;
  }

  static double _polygonArea(List<(int, int)> p) {
    var a = 0.0;
    for (var i = 0; i < p.length; i++) {
      final j = (i + 1) % p.length;
      a += p[i].$1 * p[j].$2 - p[j].$1 * p[i].$2;
    }
    return a.abs() / 2;
  }
}

class _Blob {
  const _Blob(this.tl, this.tr, this.br, this.bl, this.score);
  final (int, int) tl, tr, br, bl;
  final double score;
}
