import 'dart:typed_data';

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:note_scan/data/services/document_detector.dart';
import 'package:note_scan/data/services/quad_worker.dart';
import 'package:note_scan/domain/entities/crop_quad.dart';

/// Real phone frames (brightness only, 270 px wide). Expected corners were
/// checked by eye against the pictures.
void main() {
  CropQuad? find(String name) {
    final image = img.decodePng(File('test/fixtures/frames/$name.png').readAsBytesSync())!;
    final gray = image; // already one brightness channel
    final bytes = [for (var y = 0; y < gray.height; y++) for (var x = 0; x < gray.width; x++) gray.getPixel(x, y).r.toInt()];
    return DocumentDetector.detectGray(Uint8List.fromList(bytes), gray.width, gray.height);
  }

  void expectQuad(CropQuad? q, List<double> e) {
    expect(q, isNotNull);
    final got = [q!.topLeft.x, q.topLeft.y, q.topRight.x, q.topRight.y, q.bottomRight.x, q.bottomRight.y, q.bottomLeft.x, q.bottomLeft.y];
    for (var i = 0; i < 8; i++) {
      expect(got[i], closeTo(e[i], 0.05), reason: 'value $i of $got');
    }
  }

  test('notebook with fold: only the right page', () => expectQuad(find('live6'), [.18, .28, .91, .28, 1.0, .85, .14, .85]));
  test('spiral notebook: only the right page, left edge along the spiral', () {
    expectQuad(find('live7'), [.30, .28, .85, .27, .92, .77, .24, .78]);
    expectQuad(find('live4'), [.21, .39, .79, .39, 1.0, .87, .09, .85]);
    expectQuad(find('live5'), [.28, .34, .82, .34, .95, .75, .26, .76]);
  });
  test('notebook photo and page on a desk', () {
    expectQuad(find('notebook2'), [.19, .15, .77, .14, .90, .85, .06, .87]);
    final d = find('desk')!;
    expect(d.topLeft.x, closeTo(.16, .06));
    expect(d.bottomRight.y, closeTo(.81, .06));
  });

  test('a smaller search picture (300 px) still finds the same page', () {
    for (final name in ['live4', 'live6', 'live7']) {
      final full = img.decodePng(File('test/fixtures/frames/$name.png').readAsBytesSync())!;
      final small = img.copyResize(full, height: 300, interpolation: img.Interpolation.average);
      final bytes = Uint8List.fromList([for (var y = 0; y < small.height; y++) for (var x = 0; x < small.width; x++) small.getPixel(x, y).r.toInt()]);
      final a = DocumentDetector.detectGray(bytes, small.width, small.height)!;
      final b = find(name)!;
      expect(a.topLeft.x, closeTo(b.topLeft.x, 0.06), reason: name);
      expect(a.topRight.x, closeTo(b.topRight.x, 0.06), reason: name);
      expect(a.bottomRight.y, closeTo(b.bottomRight.y, 0.06), reason: name);
    }
  });

  test('the long-lived worker isolate finds the page and can be reused', () async {
    final worker = await QuadWorker.start();
    final image = img.decodePng(File('test/fixtures/frames/live6.png').readAsBytesSync())!;
    final bytes = Uint8List.fromList([for (var y = 0; y < image.height; y++) for (var x = 0; x < image.width; x++) image.getPixel(x, y).r.toInt()]);
    for (var i = 0; i < 3; i++) {
      final q = await worker.search(bytes, image.width, image.height, 0);
      expect(q, isNotNull);
      expect(q!.topLeft.x, closeTo(.18, .05));
    }
    worker.dispose();
  });
}
