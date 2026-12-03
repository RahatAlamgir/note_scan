import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:note_scan/data/services/document_detector.dart';

void main() {
  liveFrameTests();
  img.Image canvas({required int bg, required void Function(img.Image) draw}) {
    final image = img.Image(width: 600, height: 800);
    img.fill(image, color: img.ColorRgb8(bg, bg, bg));
    draw(image);
    return image;
  }

  test('finds a white page on a dark desk', () {
    final image = canvas(
      bg: 40,
      draw: (im) {
        // Page with a slight tilt and some "text".
        img.fillPolygon(im,
            vertices: [img.Point(120, 150), img.Point(500, 130), img.Point(520, 650), img.Point(100, 680)],
            color: img.ColorRgb8(235, 235, 235));
        for (var y = 250; y < 600; y += 50) {
          img.drawLine(im, x1: 180, y1: y, x2: 440, y2: y, color: img.ColorRgb8(30, 30, 30), thickness: 5);
        }
      },
    );
    final q = DocumentDetector.detect(image)!;
    expect(q.topLeft.x, closeTo(120 / 600, 0.05));
    expect(q.topLeft.y, closeTo(150 / 800, 0.05));
    expect(q.topRight.x, closeTo(500 / 600, 0.05));
    expect(q.bottomRight.y, closeTo(650 / 800, 0.05));
    expect(q.bottomLeft.x, closeTo(100 / 600, 0.05));
  });

  test('finds a dark page on a light desk', () {
    final image = canvas(
      bg: 230,
      draw: (im) => img.fillRect(im, x1: 100, y1: 100, x2: 500, y2: 700, color: img.ColorRgb8(40, 40, 60)),
    );
    final q = DocumentDetector.detect(image)!;
    expect(q.topLeft.x, closeTo(100 / 600, 0.05));
    expect(q.bottomRight.y, closeTo(700 / 800, 0.05));
  });

  test('two pages side by side give a clean four-sided outline', () {
    final image = canvas(
      bg: 40,
      draw: (im) {
        img.fillRect(im, x1: 60, y1: 100, x2: 330, y2: 700, color: img.ColorRgb8(235, 235, 235));
        img.fillRect(im, x1: 345, y1: 100, x2: 600, y2: 700, color: img.ColorRgb8(235, 235, 235));
        img.fillRect(im, x1: 330, y1: 300, x2: 345, y2: 312, color: img.ColorRgb8(235, 235, 235)); // thin link
      },
    );
    final q = DocumentDetector.detect(image)!;
    // A page alone, or the whole open spread, is fine; it must hug the visible paper.
    expect(q.topLeft.x, closeTo(0.1, 0.06), reason: 'left edge');
    expect(q.topRight.x, anyOf(closeTo(0.55, 0.06), closeTo(1.0, 0.06)), reason: 'right edge');
  });

  test('returns null when there is no page (plain picture)', () {
    expect(DocumentDetector.detect(canvas(bg: 128, draw: (_) {})), isNull);
  });
}

void liveFrameTests() {
  test('detectGray finds a bright page in a rotated sensor frame and works inside an isolate', () async {
    // Sensor frame is landscape (320x240); the upright picture is 240x320 (rotation 90).
    const w = 320, h = 240;
    final gray = Uint8List(w * h)..fillRange(0, w * h, 40);
    for (var y = 40; y < 200; y++) {
      for (var x = 60; x < 260; x++) {
        gray[y * w + x] = 220;
      }
    }
    final quad = await Isolate.run(() => DocumentDetector.detectGray(gray, w, h, rotation: 90));
    expect(quad, isNotNull);
    // Upright image: the page spans x 40..200 of 240 and y 60..260 of 320.
    expect(quad!.topLeft.x, closeTo(40 / 240, 0.06));
    expect(quad.topLeft.y, closeTo(60 / 320, 0.06));
    expect(quad.bottomRight.x, closeTo(200 / 240, 0.06));
    expect(quad.bottomRight.y, closeTo(260 / 320, 0.06));
  });
}
