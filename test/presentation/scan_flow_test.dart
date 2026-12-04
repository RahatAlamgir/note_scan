import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:note_scan/app/note_scan_app.dart';
import 'package:note_scan/app/providers/data_providers.dart';
import 'package:note_scan/core/app_routes.dart';
import 'package:note_scan/core/app_strings.dart';
import 'package:note_scan/core/errors/failures.dart';
import 'package:note_scan/core/utils/result.dart';
import 'package:note_scan/data/database/app_database.dart';
import 'package:note_scan/domain/entities/crop_quad.dart';
import 'package:note_scan/domain/enums/export_format.dart';
import 'package:note_scan/domain/enums/page_filter.dart';
import 'package:note_scan/domain/services/image_processor.dart';
import 'package:note_scan/domain/services/camera_service.dart';

import '../helpers/fake_storage.dart';

class _Storage extends FakeStorage {
  _Storage(this.exports);
  final String exports;
  @override
  Future<Result<String>> exportsDir() async => Result.ok(exports);
}

/// A camera that needs no phone: takes the same photo every time.
class _Camera implements CameraService {
  _Camera({this.startResult = const Result.ok(null), this.photo = ''});
  final Result<void> startResult;
  final String photo;
  final quadsController = StreamController<CropQuad?>.broadcast();
  int taken = 0;
  bool disposed = false;

  @override
  Future<Result<void>> start({bool hd = true}) async => startResult;
  @override
  double get aspectRatio => 3 / 4;
  @override
  Widget buildPreview() => const ColoredBox(color: Color(0xFF223344));
  @override
  Stream<CropQuad?> get quads => quadsController.stream;
  @override
  Future<void> setFlash(bool on) async {}
  @override
  Future<Result<String>> capture() async {
    taken++;
    return Result.ok(photo);
  }

  @override
  Future<void> dispose() async => disposed = true;
}

/// Copies files instead of editing them (the real one runs isolates).
class _Processor implements ImageProcessor {
  @override
  Future<Result<void>> process({
    required String originalPath,
    required String outputPath,
    required PageFilter filter,
    int filterAmount = 60,
    required int rotation,
    required CropQuad crop,
    int quality = 90,
  }) async {
    File(originalPath).copySync(outputPath);
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> createThumbnail({required String sourcePath, required String outputPath, int maxSide = 360}) async {
    File(sourcePath).copySync(outputPath);
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> convert({required String sourcePath, required String outputPath, required ExportFormat format, int quality = 85}) async =>
      const Result.ok(null);

  @override
  Future<Result<CropQuad?>> detectDocument(String sourcePath) async => const Result.ok(null);
}

/// Lets animations and async work run for a while (a spinner may never "settle").
Future<void> _run(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  late Directory dir;
  late AppDatabase db;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('notescan_flow_');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Future<GoRouter> boot(WidgetTester tester, CameraService camera) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    db = AppDatabase.inMemory();
    final storageDir = Directory('${dir.path}/exports')..createSync();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        storageServiceProvider.overrideWithValue(_Storage(storageDir.path)),
        cameraServiceFactoryProvider.overrideWithValue(() => camera),
        imageProcessorProvider.overrideWithValue(_Processor()),
      ],
      child: const NoteScanApp(),
    ));
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(storageDir.existsSync(), isTrue);
    return GoRouter.of(tester.element(find.byType(Scaffold).first));
  }

  Future<void> shutdown(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
    await db.close();
  }

  String photo() {
    final path = '${dir.path}/photo.jpg';
    File(path).writeAsBytesSync(img.encodeJpg(img.Image(width: 60, height: 80)));
    return path;
  }

  const quad = CropQuad(
    topLeft: NormalizedPoint(.1, .1),
    topRight: NormalizedPoint(.9, .1),
    bottomRight: NormalizedPoint(.9, .9),
    bottomLeft: NormalizedPoint(.1, .9),
  );

  testWidgets('camera blocked: message with Retry and gallery', (tester) async {
    final router = await boot(tester, _Camera(startResult: const Result.err(PermissionFailure('blocked', permanent: true))));
    router.push(AppRoutes.scan);
    await _run(tester);
    expect(find.text('blocked'), findsOneWidget);
    expect(find.text(AppStrings.retry), findsOneWidget);
    expect(find.text(AppStrings.importFromGalleryInstead), findsOneWidget);
    await shutdown(tester);
  });

  testWidgets('live preview shows the outline state, shutter adds pages, undo removes one', (tester) async {
    final camera = _Camera(photo: photo());
    final router = await boot(tester, camera);
    router.push(AppRoutes.scan);
    await _run(tester);
    expect(find.text(AppStrings.pointAtPage), findsOneWidget);
    camera.quadsController.add(quad);
    await _run(tester);
    expect(find.text(AppStrings.documentDetected), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(AppStrings.capture));
    await _run(tester);
    expect(find.text('1'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(AppStrings.capture));
    await _run(tester);
    expect(find.text('2'), findsOneWidget);
    expect(camera.taken, 2);
    await tester.tap(find.byTooltip(AppStrings.undoLastPage));
    await _run(tester);
    expect(find.text('1'), findsOneWidget);
    await shutdown(tester);
    expect(camera.disposed, isTrue);
  });

  testWidgets('Complete opens the editor; back -> Discard returns Home without errors', (tester) async {
    final router = await boot(tester, _Camera(photo: photo()));
    router.push(AppRoutes.scan);
    await _run(tester);
    await tester.tap(find.bySemanticsLabel(AppStrings.capture));
    await _run(tester);
    await tester.tap(find.text(AppStrings.complete));
    await _run(tester);
    expect(find.text(AppStrings.add), findsOneWidget, reason: 'the editor is open');

    await tester.tap(find.byIcon(Icons.arrow_back));
    await _run(tester);
    expect(find.text(AppStrings.discardTitle), findsOneWidget);
    await tester.tap(find.text(AppStrings.discard));
    await _run(tester);
    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.add), findsNothing, reason: 'back on Home');
    await shutdown(tester);
  });

  testWidgets('closing the camera after taking a page asks before discarding', (tester) async {
    final router = await boot(tester, _Camera(photo: photo()));
    router.push(AppRoutes.scan);
    await _run(tester);
    await tester.tap(find.bySemanticsLabel(AppStrings.capture));
    await _run(tester);
    await tester.tap(find.byTooltip(AppStrings.closeCamera));
    await _run(tester);
    expect(find.text(AppStrings.discardTitle), findsOneWidget);
    await tester.tap(find.text(AppStrings.discard));
    await _run(tester);
    expect(find.text(AppStrings.complete), findsNothing, reason: 'camera closed');
    await shutdown(tester);
  });

  testWidgets('editor: Add page opens the camera again and appends', (tester) async {
    final router = await boot(tester, _Camera(photo: photo()));
    router.push(AppRoutes.scan);
    await _run(tester);
    await tester.tap(find.bySemanticsLabel(AppStrings.capture));
    await _run(tester);
    await tester.tap(find.text(AppStrings.complete));
    await _run(tester);
    await tester.tap(find.text(AppStrings.add));
    await _run(tester);
    await tester.tap(find.bySemanticsLabel(AppStrings.capture));
    await _run(tester);
    await tester.tap(find.text(AppStrings.complete));
    await _run(tester);
    expect(find.text('2/2'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await _run(tester);
    await tester.tap(find.text(AppStrings.discard));
    await _run(tester);
    expect(tester.takeException(), isNull);
    await shutdown(tester);
  });
}
