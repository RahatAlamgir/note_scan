import 'package:flutter_test/flutter_test.dart';
import 'package:note_scan/domain/entities/crop_quad.dart';

void main() {
  group('CropQuad.rotatedClockwise', () {
    test('full page stays full page', () {
      expect(CropQuad.full.rotatedClockwise(), CropQuad.full);
    });

    test('a point at (x, y) moves to (1 - y, x); old bottom-left becomes top-left', () {
      const quad = CropQuad(
        topLeft: NormalizedPoint(0.1, 0.2),
        topRight: NormalizedPoint(0.9, 0.2),
        bottomRight: NormalizedPoint(0.9, 0.7),
        bottomLeft: NormalizedPoint(0.1, 0.7),
      );
      final r = quad.rotatedClockwise();
      expect(r.topLeft.x, closeTo(0.3, 1e-9));
      expect(r.topLeft.y, closeTo(0.1, 1e-9));
      expect(r.bottomRight.x, closeTo(0.8, 1e-9));
      expect(r.bottomRight.y, closeTo(0.9, 1e-9));
    });

    test('four turns give the original quad', () {
      const quad = CropQuad(
        topLeft: NormalizedPoint(0.1, 0.2),
        topRight: NormalizedPoint(0.9, 0.15),
        bottomRight: NormalizedPoint(0.85, 0.7),
        bottomLeft: NormalizedPoint(0.12, 0.75),
      );
      var r = quad;
      for (var i = 0; i < 4; i++) {
        r = r.rotatedClockwise();
      }
      for (var i = 0; i < 4; i++) {
        expect(r.points[i].x, closeTo(quad.points[i].x, 1e-9));
        expect(r.points[i].y, closeTo(quad.points[i].y, 1e-9));
      }
    });
  });
}
