import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:note_scan/data/services/image_ops.dart';
import 'package:note_scan/data/services/image_processor_impl.dart';
import 'package:note_scan/data/services/pdf_service_impl.dart';
import 'package:note_scan/domain/entities/crop_quad.dart';
import 'package:note_scan/domain/enums/export_format.dart';
import 'package:note_scan/domain/enums/page_filter.dart';
import 'package:note_scan/domain/enums/page_size.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory dir;
  late String source;

  String out(String name) => p.join(dir.path, name);
  img.Image read(String path) => img.decodeImage(File(path).readAsBytesSync())!;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('notescan_img_');
    source = out('source.jpg');
    // 200x100, red left half, blue right half.
    final image = img.Image(width: 200, height: 100);
    for (final px in image) {
      px
        ..r = px.x < 100 ? 255 : 0
        ..g = 0
        ..b = px.x < 100 ? 0 : 255;
    }
    File(source).writeAsBytesSync(img.encodeJpg(image, quality: 95));
  });

  tearDown(() => dir.deleteSync(recursive: true));

  group('ImageOps', () {
    test('process keeps size with no edits', () {
      ImageOps.processToFile(
        originalPath: source,
        outputPath: out('p.jpg'),
        filter: PageFilter.original,
        rotation: 0,
        crop: CropQuad.full,
        quality: 90,
      );
      final r = read(out('p.jpg'));
      expect((r.width, r.height), (200, 100));
    });

    test('rotation by 90 swaps width and height', () {
      ImageOps.processToFile(
        originalPath: source,
        outputPath: out('p.jpg'),
        filter: PageFilter.original,
        rotation: 90,
        crop: CropQuad.full,
        quality: 90,
      );
      final r = read(out('p.jpg'));
      expect((r.width, r.height), (100, 200));
    });

    test('crop to the left half gives a roughly 100x100 red image', () {
      const crop = CropQuad(
        topLeft: NormalizedPoint(0, 0),
        topRight: NormalizedPoint(0.5, 0),
        bottomRight: NormalizedPoint(0.5, 1),
        bottomLeft: NormalizedPoint(0, 1),
      );
      ImageOps.processToFile(
        originalPath: source,
        outputPath: out('p.jpg'),
        filter: PageFilter.original,
        rotation: 0,
        crop: crop,
        quality: 90,
      );
      final r = read(out('p.jpg'));
      expect(r.width, inInclusiveRange(95, 105));
      expect(r.height, inInclusiveRange(95, 105));
      final mid = r.getPixel(r.width ~/ 2, r.height ~/ 2);
      expect(mid.r, greaterThan(200));
      expect(mid.b, lessThan(60));
    });

    test('black and white removes colour', () {
      ImageOps.processToFile(
        originalPath: source,
        outputPath: out('p.jpg'),
        filter: PageFilter.blackAndWhite,
        rotation: 0,
        crop: CropQuad.full,
        quality: 90,
      );
      final px = read(out('p.jpg')).getPixel(20, 50);
      expect((px.r - px.g).abs(), lessThan(12));
      expect((px.g - px.b).abs(), lessThan(12));
    });

    test('thumbnail limits the longest side', () {
      ImageOps.thumbnailToFile(sourcePath: source, outputPath: out('t.jpg'), maxSide: 50);
      final r = read(out('t.jpg'));
      expect(r.width, 50);
      expect(r.height, 25);
    });

    test('convert writes png and jpg; pdf is rejected', () {
      ImageOps.convertToFile(sourcePath: source, outputPath: out('c.png'), format: ExportFormat.png, quality: 80);
      expect(read(out('c.png')).width, 200);
      ImageOps.convertToFile(sourcePath: source, outputPath: out('c.jpg'), format: ExportFormat.jpg, quality: 80);
      expect(File(out('c.jpg')).existsSync(), isTrue);
      expect(
        () => ImageOps.convertToFile(sourcePath: source, outputPath: out('c.pdf'), format: ExportFormat.pdf, quality: 80),
        throwsArgumentError,
      );
    });

    test('an unreadable file throws', () {
      File(out('bad.jpg')).writeAsStringSync('not an image');
      expect(
        () => ImageOps.thumbnailToFile(sourcePath: out('bad.jpg'), outputPath: out('t.jpg'), maxSide: 50),
        throwsFormatException,
      );
    });
  });

  group('ImageProcessorImpl', () {
    test('wraps errors in an ImageFailure result', () async {
      final r = await const ImageProcessorImpl().createThumbnail(sourcePath: out('missing.jpg'), outputPath: out('t.jpg'));
      expect(r.isErr, isTrue);
    });

    test('process works in an isolate', () async {
      final r = await const ImageProcessorImpl().process(
        originalPath: source,
        outputPath: out('p.jpg'),
        filter: PageFilter.enhance,
        rotation: 0,
        crop: CropQuad.full,
      );
      expect(r.isOk, isTrue);
      expect(File(out('p.jpg')).existsSync(), isTrue);
    });
  });

  group('PdfServiceImpl', () {
    test('builds a PDF with one page per image', () async {
      final result = await const PdfServiceImpl().buildPdf(
        imagePaths: [source, source],
        outputPath: out('doc.pdf'),
        pageSize: PageSize.a4,
      );
      expect(result.isOk, isTrue, reason: result.failureOrNull?.message);
      final bytes = File(out('doc.pdf')).readAsBytesSync();
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
      final text = String.fromCharCodes(bytes);
      expect(RegExp(r'/Type\s*/Page\b').allMatches(text).length, 2);
    });

    test('a missing image gives a failure', () async {
      final result = await const PdfServiceImpl().buildPdf(imagePaths: [out('nope.jpg')], outputPath: out('doc.pdf'));
      expect(result.isErr, isTrue);
    });
  });
}
