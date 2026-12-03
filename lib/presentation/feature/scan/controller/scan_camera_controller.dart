import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/data_providers.dart';
import '../../../../core/errors/failures.dart';
import '../../../../domain/entities/crop_quad.dart';
import '../../../../domain/entities/page_draft.dart';
import '../../../../domain/services/camera_service.dart';

/// UI state of the camera screen.
class ScanCameraState {
  const ScanCameraState({
    this.ready = false,
    this.failure,
    this.quad,
    this.flash = false,
    this.hd = true,
    this.capturing = false,
    this.pages = const [],
  });

  /// The preview is running.
  final bool ready;

  /// Why the camera could not start (permission, no camera...).
  final Failure? failure;

  /// Page corners found in the live picture.
  final CropQuad? quad;
  final bool flash;
  final bool hd;

  /// A photo is being taken and checked for edges.
  final bool capturing;

  /// Pages taken so far in this visit.
  final List<PageDraft> pages;

  ScanCameraState copyWith({
    bool? ready,
    Object? failure = _keep,
    Object? quad = _keep,
    bool? flash,
    bool? hd,
    bool? capturing,
    List<PageDraft>? pages,
  }) => ScanCameraState(
    ready: ready ?? this.ready,
    failure: identical(failure, _keep) ? this.failure : failure as Failure?,
    quad: identical(quad, _keep) ? this.quad : quad as CropQuad?,
    flash: flash ?? this.flash,
    hd: hd ?? this.hd,
    capturing: capturing ?? this.capturing,
    pages: pages ?? this.pages,
  );

  static const Object _keep = Object();
}

/// Runs the live camera: start, edge outline, flash, shutter, undo.
class ScanCameraController extends Notifier<ScanCameraState> {
  late final CameraService camera;
  StreamSubscription<CropQuad?>? _sub;

  @override
  ScanCameraState build() {
    camera = ref.read(cameraServiceFactoryProvider)();
    _sub = camera.quads.listen((q) {
      if (ref.mounted) state = state.copyWith(quad: q);
    });
    ref.onDispose(() {
      _sub?.cancel();
      camera.dispose();
    });
    return const ScanCameraState();
  }

  /// Opens the camera (asks for the permission the first time).
  Future<void> start() async {
    state = state.copyWith(ready: false, failure: null, quad: null);
    final result = await camera.start(hd: state.hd);
    if (!ref.mounted) return;
    state = state.copyWith(
      ready: result.failureOrNull == null,
      failure: result.failureOrNull,
    );
  }

  Future<void> toggleFlash() async {
    final on = !state.flash;
    state = state.copyWith(flash: on);
    await camera.setFlash(on);
  }

  Future<void> toggleQuality() async {
    state = state.copyWith(hd: !state.hd);
    await start();
    if (state.ready && state.flash) await camera.setFlash(true);
  }

  /// Takes a photo. [findEdges] looks for the page in the full photo; if it
  /// finds nothing the live outline is used, then the whole photo.
  /// Returns an error message, or null when the page was added.
  Future<String?> capture(
    Future<CropQuad?> Function(String path) findEdges,
  ) async {
    if (state.capturing || !state.ready) return null;
    final live = state.quad;
    state = state.copyWith(capturing: true);
    final shot = await camera.capture();
    if (!ref.mounted) return null;
    final path = shot.valueOrNull;
    if (path == null) {
      state = state.copyWith(capturing: false);
      return shot.failureOrNull?.message;
    }
    final found = await findEdges(path);
    if (!ref.mounted) return null;
    final draft = PageDraft(
      sourcePath: path,
      crop: found ?? live ?? CropQuad.full,
    );
    state = state.copyWith(capturing: false, pages: [...state.pages, draft]);
    return null;
  }

  void undo() {
    if (state.pages.isEmpty) return;
    state = state.copyWith(
      pages: state.pages.sublist(0, state.pages.length - 1),
    );
  }
}

final scanCameraControllerProvider =
    NotifierProvider.autoDispose<ScanCameraController, ScanCameraState>(
      ScanCameraController.new,
    );
