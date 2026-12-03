import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../core/app_strings.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/crop_quad.dart';
import '../../domain/services/camera_service.dart';
import 'quad_worker.dart';

/// [CameraService] on top of the `camera` plugin. About every 150 ms one
/// preview frame is shrunk and searched for the page edges in an isolate
/// (see [DocumentDetector]).
class CameraServiceImpl implements CameraService {
  CameraController? _camera;
  QuadWorker? _worker;
  final _quads = StreamController<CropQuad?>.broadcast();
  bool _busy = false;
  bool _disposed = false;
  int _misses = 0;
  int _lastRun = 0;
  CropQuad? _last;

  /// Long side of the picture searched for the page (smaller = faster).
  static const int _side = 300;
  static const int _everyMs = 150;
  static const int _holdMisses = 2;

  @override
  Stream<CropQuad?> get quads => _quads.stream;

  @override
  double get aspectRatio {
    final c = _camera;
    if (c == null || !c.value.isInitialized) return 3 / 4;
    return 1 / c.value.aspectRatio;
  }

  @override
  Widget buildPreview() {
    final c = _camera;
    return c == null ? const SizedBox.shrink() : CameraPreview(c);
  }

  @override
  Future<Result<void>> start({bool hd = true}) async {
    await _release();
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return const Result.err(ScanFailure(AppStrings.cameraMissing));
      final back = cameras.firstWhere((c) => c.lensDirection == CameraLensDirection.back, orElse: () => cameras.first);
      final controller = CameraController(
        back,
        // 720p keeps the live frames light (1080p frames made the preview lag).
        hd ? ResolutionPreset.high : ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      await controller.initialize();
      if (_disposed) {
        await controller.dispose();
        return const Result.ok(null);
      }
      await controller.setFlashMode(FlashMode.off);
      await controller.lockCaptureOrientation(DeviceOrientation.portraitUp);
      _camera = controller;
      _worker ??= await QuadWorker.start();
      await controller.startImageStream((frame) => _onFrame(frame, back.sensorOrientation));
      return const Result.ok(null);
    } on CameraException catch (e) {
      if (e.code.startsWith('CameraAccessDenied')) {
        final forever = e.code == 'CameraAccessDeniedWithoutPrompt';
        return Result.err(PermissionFailure(forever ? AppStrings.cameraBlocked : AppStrings.cameraNeeded, permanent: forever, cause: e));
      }
      return Result.err(ScanFailure(AppStrings.cameraFailed, cause: e));
    } on Object catch (e) {
      return Result.err(ScanFailure(AppStrings.cameraFailed, cause: e));
    }
  }

  /// Keeps at most one frame in flight.
  void _onFrame(CameraImage frame, int sensorOrientation) {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_busy || _disposed || _worker == null || now - _lastRun < _everyMs) return;
    _busy = true;
    _lastRun = now;
    try {
      final plane = frame.planes.first;
      final w = frame.width, h = frame.height, stride = plane.bytesPerRow;
      final longest = w > h ? w : h;
      final step = longest ~/ _side < 1 ? 1 : longest ~/ _side;
      final sw = w ~/ step, sh = h ~/ step;
      final bytes = plane.bytes;
      final small = Uint8List(sw * sh);
      for (var y = 0; y < sh; y++) {
        for (var x = 0; x < sw; x++) {
          final i = y * step * stride + x * step;
          small[y * sw + x] = i < bytes.length ? bytes[i] : 0;
        }
      }
      _worker!
          .search(small, sw, sh, sensorOrientation)
          .then(
            (quad) {
              _busy = false;
              _publish(quad);
            },
            onError: (Object e) {
              _busy = false;
              debugPrint('Edge search failed: $e');
            },
          );
    } on Object catch (e) {
      _busy = false;
      debugPrint('Frame skipped: $e');
    }
  }

  /// A page that vanishes for one or two frames stays on screen (less flicker).
  void _publish(CropQuad? quad) {
    if (_disposed || _quads.isClosed) return;
    if (quad == null) {
      if (++_misses <= _holdMisses && _last != null) return;
      _last = null;
    } else {
      _misses = 0;
      _last = quad;
    }
    _quads.add(_last);
  }

  @override
  Future<void> setFlash(bool on) async {
    try {
      await _camera?.setFlashMode(on ? FlashMode.always : FlashMode.off);
    } on Object {
      // The preview keeps working without flash.
    }
  }

  @override
  Future<Result<String>> capture() async {
    final c = _camera;
    if (c == null || !c.value.isInitialized) return const Result.err(ScanFailure(AppStrings.cameraFailed));
    try {
      final file = await c.takePicture();
      return Result.ok(file.path);
    } on Object catch (e) {
      return Result.err(ScanFailure(AppStrings.photoFailed, cause: e));
    }
  }

  Future<void> _release() async {
    final c = _camera;
    _camera = null;
    _last = null;
    _misses = 0;
    if (c == null) return;
    try {
      if (c.value.isStreamingImages) await c.stopImageStream();
    } on Object {
      // Already stopped.
    }
    await c.dispose();
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    _worker?.dispose();
    _worker = null;
    await _release();
    await _quads.close();
  }
}
