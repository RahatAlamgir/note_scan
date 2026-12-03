import 'package:flutter/widgets.dart';

import '../../core/utils/result.dart';
import '../entities/crop_quad.dart';

/// The live camera: preview, page-edge outline and shutter.
/// One instance per scan screen; call [dispose] when leaving.
abstract interface class CameraService {
  /// Opens the back camera (asks for the camera permission the first time).
  Future<Result<void>> start({bool hd = true});

  /// Width / height of the upright preview.
  double get aspectRatio;

  /// The live preview (no overlay).
  Widget buildPreview();

  /// Page corners found in the live picture (null = no page in view).
  Stream<CropQuad?> get quads;

  /// Turns the flash on (it fires when the photo is taken) or off.
  Future<void> setFlash(bool on);

  /// Takes a photo and returns its path.
  Future<Result<String>> capture();

  Future<void> dispose();
}
