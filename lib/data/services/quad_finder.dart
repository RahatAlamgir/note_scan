import 'dart:math' as math;
import 'dart:typed_data';

import '../../domain/entities/crop_quad.dart';

/// Finds the page as four straight edges (the way scanner apps do it).
///
/// 1. Blur, then find edge pixels (strong brightness change) with Sobel.
/// 2. Hough transform: every edge pixel votes for the straight lines it could
///    lie on; long straight edges collect many votes.
/// 2b. A spiral binding is a column of small edges, not one clean line, so
///    dense near-vertical bands are added as extra left/right candidates.
/// 3. Take the strongest near-horizontal and near-vertical lines (the picture
///    border counts as a weak line, for a page that runs out of the picture).
/// 4. Try every top/bottom/left/right combination. A candidate must be convex,
///    big enough and have edge pixels along all four sides. Score = how well
///    the sides are supported, size, how much lighter the inside is than the
///    outside, and how even the inside is (a page is, a keyboard is not).
abstract final class QuadFinder {
  static const int _bins = 90; // 2 degree steps
  static const double _minScore = 0.25;

  /// [gray] is a brightness image of [w] x [h] pixels. Every pixel distance
  /// below is tuned for a 360 px long side and scaled with the picture, so a
  /// smaller (faster) picture finds the same page.
  static CropQuad? find(Uint8List gray, int w, int h) {
    if (w < 40 || h < 40) return null;
    final k = math.max(w, h) / 360.0;
    int sc(double v, int least) => math.max(least, (v * k).round());
    final blurred = _blur(gray, w, h);

    // ---- edges (Sobel) ----
    final mag = Int16List(w * h);
    final gxs = Int16List(w * h);
    final gys = Int16List(w * h);
    final hist = Int32List(2048);
    for (var y = 1; y < h - 1; y++) {
      for (var x = 1; x < w - 1; x++) {
        final i = y * w + x;
        final a = blurred[i - w - 1], b = blurred[i - w], c = blurred[i - w + 1];
        final d = blurred[i - 1], f = blurred[i + 1];
        final g = blurred[i + w - 1], hh = blurred[i + w], k = blurred[i + w + 1];
        final gx = (c + 2 * f + k) - (a + 2 * d + g);
        final gy = (g + 2 * hh + k) - (a + 2 * b + c);
        gxs[i] = gx;
        gys[i] = gy;
        final m = gx.abs() + gy.abs();
        mag[i] = m;
        hist[m > 2047 ? 2047 : m]++;
      }
    }
    final total = (w - 2) * (h - 2);
    var acc90 = 0, p90 = 0;
    for (var v = 0; v < 2048; v++) {
      acc90 += hist[v];
      if (acc90 >= total * 0.9) {
        p90 = v;
        break;
      }
    }
    final thr = p90 < 40 ? 40 : p90;

    final edgeDir = Int8List(w * h)..fillRange(0, w * h, -1);
    final ex = <int>[], ey = <int>[], eb = <int>[], ew = <double>[];
    for (var y = 1; y < h - 1; y++) {
      for (var x = 1; x < w - 1; x++) {
        final i = y * w + x;
        if (mag[i] < thr) continue;
        var phi = math.atan2(gys[i], gxs[i]);
        if (phi < 0) phi += math.pi;
        final bin = (phi / math.pi * _bins).round() % _bins;
        edgeDir[i] = bin;
        ex.add(x);
        ey.add(y);
        eb.add(bin);
        ew.add((mag[i] > 200 ? 200 : mag[i]) / 100.0);
      }
    }
    if (ex.length < sc(100, 30)) return null;

    // ---- Hough ----
    final diag = math.sqrt(w * w + h * h).ceil() + 1;
    final rows = 2 * diag + 1;
    final acc = Float32List(_bins * rows);
    final ct = List<double>.generate(_bins, (t) => math.cos(t * math.pi / _bins));
    final st = List<double>.generate(_bins, (t) => math.sin(t * math.pi / _bins));
    for (var n = 0; n < ex.length; n++) {
      for (var d = -4; d <= 4; d++) {
        final t = (eb[n] + d + _bins) % _bins;
        final rho = (ex[n] * ct[t] + ey[n] * st[t]).round() + diag;
        acc[t * rows + rho] += ew[n];
      }
    }
    double vote(int t, int r) {
      if (t < 0) {
        t += _bins;
        r = -r;
      } else if (t >= _bins) {
        t -= _bins;
        r = -r;
      }
      r += diag;
      return (r < 0 || r >= rows) ? 0 : acc[t * rows + r];
    }

    final minVotes = 0.35 * (w < h ? w : h);
    final nmsR = sc(8, 3);
    final peaks = <_Line>[];
    for (var t = 0; t < _bins; t++) {
      for (var r = 0; r < rows; r++) {
        final val = acc[t * rows + r];
        if (val < minVotes) continue;
        final r0 = r - diag;
        var best = true;
        for (var dt = -4; dt <= 4 && best; dt++) {
          for (var dr = -nmsR; dr <= nmsR; dr++) {
            if (dt == 0 && dr == 0) continue;
            final o = vote(t + dt, r0 + dr);
            if (o > val || (o == val && (dt < 0 || (dt == 0 && dr < 0)))) {
              best = false;
              break;
            }
          }
        }
        if (best) peaks.add(_Line(val, t * math.pi / _bins, r0.toDouble(), t, false));
      }
    }
    peaks.sort((a, b) => b.votes.compareTo(a.votes));
    final hs = <_Line>[], vs = <_Line>[];
    for (final l in peaks.take(40)) {
      if (math.sin(l.theta).abs() > math.cos(l.theta).abs()) {
        if (hs.length < 6) hs.add(l);
      } else {
        if (vs.length < 6) vs.add(l);
      }
    }
    hs
      ..add(_Line(0, math.pi / 2, 0, _bins ~/ 2, true))
      ..add(_Line(0, math.pi / 2, (h - 1).toDouble(), _bins ~/ 2, true));
    vs
      ..add(_Line(0, 0, 0, 0, true))
      ..add(_Line(0, 0, (w - 1).toDouble(), 0, true));

    // ---- dense bands: a spiral binding is a column of small edges, not a clean line ----
    // Every edge pixel votes (any direction) for near-vertical lines; the votes are
    // smoothed across 7 px so a row of rings adds up to one strong band.
    const nearVertical = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89];
    final smoothR = sc(3, 1);
    final bandR = sc(10, 3);
    final band = Float32List(_bins * rows);
    for (final t in nearVertical) {
      for (var n = 0; n < ex.length; n++) {
        band[t * rows + (ex[n] * ct[t] + ey[n] * st[t]).round() + diag]++;
      }
    }
    final smooth = Float32List(_bins * rows);
    for (final t in nearVertical) {
      for (var r = smoothR; r < rows - smoothR; r++) {
        var sum = 0.0;
        for (var d = -smoothR; d <= smoothR; d++) {
          sum += band[t * rows + r + d];
        }
        smooth[t * rows + r] = sum;
      }
    }
    final denseLines = <_Line>[];
    final minBand = 0.5 * h * (2 * smoothR + 1) / 7;
    for (final t in nearVertical) {
      for (var r = smoothR; r < rows - smoothR; r++) {
        final val = smooth[t * rows + r];
        if (val < minBand) continue;
        var best = true;
        for (var dt = -3; dt <= 3 && best; dt++) {
          final tt = t + dt;
          if (tt < 0 || tt >= _bins || !(tt <= 10 || tt >= 80)) continue;
          for (var dr = -bandR; dr <= bandR; dr++) {
            final rr = r + dr;
            if ((dt == 0 && dr == 0) || rr < 0 || rr >= rows) continue;
            final o = smooth[tt * rows + rr];
            if (o > val || (o == val && (dt < 0 || (dt == 0 && dr < 0)))) {
              best = false;
              break;
            }
          }
        }
        if (best) denseLines.add(_Line(val, t * math.pi / _bins, (r - diag).toDouble(), t, false, dense: true));
      }
    }
    denseLines.sort((a, b) => b.votes.compareTo(a.votes));
    vs.addAll(denseLines.take(4));

    // ---- candidates ----
    final area = w * h;
    _Cand? best;
    final cands = <_Cand>[];
    for (var a = 0; a < hs.length; a++) {
      for (var b = a + 1; b < hs.length; b++) {
        if (hs[a].virtual && hs[b].virtual) continue;
        final top = _yAtCenter(hs[a], w) < _yAtCenter(hs[b], w) ? hs[a] : hs[b];
        final bot = identical(top, hs[a]) ? hs[b] : hs[a];
        for (var c = 0; c < vs.length; c++) {
          for (var d = c + 1; d < vs.length; d++) {
            if (vs[c].virtual && vs[d].virtual) continue;
            final lef = _xAtCenter(vs[c], h) < _xAtCenter(vs[d], h) ? vs[c] : vs[d];
            final rig = identical(lef, vs[c]) ? vs[d] : vs[c];
            final tl = _cross(top, lef), tr = _cross(top, rig), br = _cross(bot, rig), bl = _cross(bot, lef);
            if (tl == null || tr == null || br == null || bl == null) continue;
            final p = [tl, tr, br, bl];
            if (p.any((q) => q.$1 < -0.1 * w || q.$1 > 1.1 * w || q.$2 < -0.1 * h || q.$2 > 1.1 * h)) continue;
            final frac = _polyArea(p) / area;
            if (frac < 0.12) continue;
            if (!_convex(p)) continue;
            final s0 = _support(tl, tr, top, edgeDir, w, h, k);
            if (s0 < 0.3) continue;
            final s1 = _support(tr, br, rig, edgeDir, w, h, k);
            if (s1 < 0.3) continue;
            final s2 = _support(br, bl, bot, edgeDir, w, h, k);
            if (s2 < 0.3) continue;
            final s3 = _support(bl, tl, lef, edgeDir, w, h, k);
            if (s3 < 0.3) continue;
            final support = (s0 + s1 + s2 + s3) / 4;
            cands.add(_Cand(support * (0.7 + 0.6 * (frac > 1 ? 1 : frac)), p, support, frac));
          }
        }
      }
    }
    // Cheap score first; the expensive inside check only for the best few.
    cands.sort((a, b) => b.score.compareTo(a.score));
    var allSum = 0;
    for (var i = 0; i < gray.length; i++) {
      allSum += gray[i];
    }
    for (final c in cands.take(14)) {
      final stats = _inside(gray, w, h, c.p, allSum);
      if (stats == null) continue;
      final contrast = stats.$1 - stats.$2;
      final f = contrast > 0 ? (contrast / 40).clamp(0.25, 1.3) : 0.25 + 0.2 * (-contrast / 40).clamp(0.0, 1.0);
      final uni = stats.$3;
      final score = c.score * f * uni * uni;
      if (best == null || score > best.score) best = _Cand(score, c.p, c.support, c.frac);
    }
    if (best == null || best.score < _minScore) return null;
    NormalizedPoint np((double, double) q) => NormalizedPoint((q.$1 / w).clamp(0.0, 1.0), (q.$2 / h).clamp(0.0, 1.0));
    final p = best.p;
    return CropQuad(topLeft: np(p[0]), topRight: np(p[1]), bottomRight: np(p[2]), bottomLeft: np(p[3]));
  }

  static double _yAtCenter(_Line l, int w) => (l.rho - math.cos(l.theta) * w / 2) / math.sin(l.theta);
  static double _xAtCenter(_Line l, int h) => (l.rho - math.sin(l.theta) * h / 2) / math.cos(l.theta);

  static (double, double)? _cross(_Line a, _Line b) {
    final det = math.cos(a.theta) * math.sin(b.theta) - math.sin(a.theta) * math.cos(b.theta);
    if (det.abs() < 1e-3) return null;
    final x = (a.rho * math.sin(b.theta) - math.sin(a.theta) * b.rho) / det;
    final y = (math.cos(a.theta) * b.rho - a.rho * math.cos(b.theta)) / det;
    return (x, y);
  }

  static double _polyArea(List<(double, double)> p) {
    var s = 0.0;
    for (var i = 0; i < p.length; i++) {
      final j = (i + 1) % p.length;
      s += p[i].$1 * p[j].$2 - p[j].$1 * p[i].$2;
    }
    return s.abs() / 2;
  }

  static bool _convex(List<(double, double)> p) {
    var pos = 0, neg = 0;
    for (var i = 0; i < 4; i++) {
      final a = p[i], b = p[(i + 1) % 4], c = p[(i + 2) % 4];
      final cr = (b.$1 - a.$1) * (c.$2 - b.$2) - (b.$2 - a.$2) * (c.$1 - b.$1);
      cr > 0 ? pos++ : neg++;
    }
    return pos == 4 || neg == 4;
  }

  /// Share of points along p..q that have a matching edge pixel within 2 px.
  /// A side on the picture border is trusted a little (0.3); a spiral band
  /// counts any edge near it (0.9 at most).
  static double _support((double, double) p, (double, double) q, _Line line, Int8List edgeDir, int w, int h, double k) {
    final r2 = math.max(1, (2 * k).round()), r3 = math.max(1, (3 * k).round()), mn = math.max(4, (8 * k).round()), mv = math.max(5, (10 * k).round());
    if (line.virtual) return 0.3;
    if (line.dense) {
      final ddx = q.$1 - p.$1, ddy = q.$2 - p.$2;
      final m = (math.max(ddx.abs(), ddy.abs()) / 2).floor();
      if (m < mn) return 0;
      var any = 0, ok = 0;
      for (var i = 0; i <= m; i++) {
        final xi = (p.$1 + ddx * i / m).round(), yi = (p.$2 + ddy * i / m).round();
        if (xi < r3 + 1 || yi < 2 || xi >= w - r3 - 1 || yi >= h - 2) continue;
        ok++;
        var found = false;
        for (var yy = yi - 1; yy <= yi + 1 && !found; yy++) {
          for (var xx = xi - r3; xx <= xi + r3; xx++) {
            if (edgeDir[yy * w + xx] >= 0) {
              found = true;
              break;
            }
          }
        }
        if (found) any++;
      }
      return ok < mv ? 0 : any / ok * 0.9;
    }
    final dx = q.$1 - p.$1, dy = q.$2 - p.$2;
    final n = (math.max(dx.abs(), dy.abs()) / 2).floor();
    if (n < mn) return 0;
    var hit = 0, valid = 0;
    for (var i = 0; i <= n; i++) {
      final xi = (p.$1 + dx * i / n).round(), yi = (p.$2 + dy * i / n).round();
      if (xi < r2 || yi < r2 || xi >= w - r2 || yi >= h - r2) continue;
      valid++;
      var found = false;
      for (var yy = yi - r2; yy <= yi + r2 && !found; yy++) {
        for (var xx = xi - r2; xx <= xi + r2; xx++) {
          final e = edgeDir[yy * w + xx];
          if (e < 0) continue;
          var d = (e - line.bin).abs();
          if (d > _bins - d) d = _bins - d;
          if (d <= 6) {
            found = true;
            break;
          }
        }
      }
      if (found) hit++;
    }
    return valid < mv ? 0 : hit / valid;
  }

  /// (mean inside, mean outside, share of inside pixels close to the inside median).
  static (double, double, double)? _inside(Uint8List g, int w, int h, List<(double, double)> p, int all) {
    final hist = Int32List(256);
    var n = 0, sum = 0;
    for (var y = 0; y < h; y += 2) {
      var lo = 1e9, hi = -1e9;
      for (var i = 0; i < 4; i++) {
        final a = p[i], b = p[(i + 1) % 4];
        if ((a.$2 <= y && b.$2 > y) || (b.$2 <= y && a.$2 > y)) {
          final x = a.$1 + (y - a.$2) / (b.$2 - a.$2) * (b.$1 - a.$1);
          if (x < lo) lo = x;
          if (x > hi) hi = x;
        }
      }
      if (hi < lo) continue;
      final x0 = lo.ceil().clamp(0, w - 1), x1 = hi.floor().clamp(0, w - 1);
      for (var x = x0; x <= x1; x += 2) {
        final v = g[y * w + x];
        hist[v]++;
        sum += v;
        n++;
      }
    }
    if (n < 20) return null;
    final inMean = sum / n;
    final outN = (g.length / 4).round() - n;
    final outMean = outN > 0 ? (all / 4 - sum) / outN : inMean;
    var half = 0, med = 0;
    for (var v = 0; v < 256; v++) {
      half += hist[v];
      if (half >= n / 2) {
        med = v;
        break;
      }
    }
    var near = 0;
    for (var v = med - 34; v <= med + 34; v++) {
      if (v >= 0 && v < 256) near += hist[v];
    }
    return (inMean, outMean, near / n);
  }

  /// 5-tap binomial blur (about sigma 1).
  static Uint8List _blur(Uint8List s, int w, int h) {
    final tmp = Uint8List(w * h), out = Uint8List(w * h);
    int at(int x, int y, int dx, int dy, Uint8List a) {
      final xx = (x + dx).clamp(0, w - 1), yy = (y + dy).clamp(0, h - 1);
      return a[yy * w + xx];
    }

    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        tmp[y * w + x] = (at(x, y, -2, 0, s) + 4 * at(x, y, -1, 0, s) + 6 * s[y * w + x] + 4 * at(x, y, 1, 0, s) + at(x, y, 2, 0, s)) >> 4;
      }
    }
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        out[y * w + x] = (at(x, y, 0, -2, tmp) + 4 * at(x, y, 0, -1, tmp) + 6 * tmp[y * w + x] + 4 * at(x, y, 0, 1, tmp) + at(x, y, 0, 2, tmp)) >> 4;
      }
    }
    return out;
  }
}

class _Line {
  const _Line(this.votes, this.theta, this.rho, this.bin, this.virtual, {this.dense = false});
  final double votes;
  final double theta;
  final double rho;
  final int bin;
  final bool virtual;
  final bool dense;
}

class _Cand {
  const _Cand(this.score, this.p, this.support, this.frac);
  final double score;
  final List<(double, double)> p;
  final double support;
  final double frac;
}
