import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/providers/data_providers.dart';
import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/errors/failures.dart';
import '../../../core/app_button.dart';
import '../../../core/confirm_dialog.dart';
import '../../../core/feedback.dart';
import '../controller/import_actions.dart';
import '../controller/scan_camera_controller.dart';
import '../widgets/capture_button.dart';
import '../widgets/page_counter_thumb.dart';
import '../widgets/quad_overlay.dart';

/// Camera screen (design: Camera). Live preview with the page outline,
/// manual shutter, undo, and Complete to go to the editor.
class ScanPage extends ConsumerStatefulWidget {
  const ScanPage({super.key, this.target = const ScanTarget()});

  final ScanTarget target;

  @override
  ConsumerState<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends ConsumerState<ScanPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(scanCameraControllerProvider.notifier).start();
    });
  }

  Future<void> _capture() async {
    HapticFeedback.selectionClick();
    final processor = ref.read(imageProcessorProvider);
    final error = await ref
        .read(scanCameraControllerProvider.notifier)
        .capture(
          (path) async => (await processor.detectDocument(path)).valueOrNull,
        );
    if (error != null && mounted) Notice.message(context, error);
  }

  void _done() {
    final pages = ref.read(scanCameraControllerProvider).pages;
    if (pages.isEmpty) return;
    ImportActions.deliver(
      context,
      ref,
      pages,
      widget.target,
      fromScanScreen: true,
    );
  }

  Future<void> _close() async {
    final pages = ref.read(scanCameraControllerProvider).pages;
    if (pages.isNotEmpty) {
      final ok = await ConfirmDialog.show(
        context,
        title: AppStrings.discardTitle,
        body: AppStrings.discardBody,
        confirmLabel: AppStrings.discard,
        destructive: true,
      );
      if (!ok || !mounted) return;
    }
    if (mounted) context.pop();
  }

  Future<void> _gallery() => ImportActions.importImages(
    context,
    ref,
    target: widget.target,
    fromScanScreen: true,
  );

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(scanCameraControllerProvider);
    final controller = ref.read(scanCameraControllerProvider.notifier);
    return PopScope(
      canPop: s.pages.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: const Color(0xFF000000),
          body: DefaultTextStyle.merge(
            style: const TextStyle(color: Color(0xFFFFFFFF)),
            child: IconTheme(
              data: const IconThemeData(color: Color(0xFFFFFFFF)),
              child: SafeArea(
                child: Column(
                  children: [
                    _TopBar(
                      state: s,
                      onClose: _close,
                      onFlash: controller.toggleFlash,
                      onQuality: controller.toggleQuality,
                      onGallery: _gallery,
                    ),
                    Expanded(
                      child: s.failure != null
                          ? _Failure(
                              failure: s.failure!,
                              onRetry: controller.start,
                              onGallery: _gallery,
                            )
                          : _Viewfinder(state: s, onDone: _done),
                    ),
                    const _ScanTab(),
                    _BottomBar(
                      state: s,
                      onUndo: controller.undo,
                      onCapture: _capture,
                      onDone: _done,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.state,
    required this.onClose,
    required this.onFlash,
    required this.onQuality,
    required this.onGallery,
  });

  final ScanCameraState state;
  final VoidCallback onClose;
  final VoidCallback onFlash;
  final VoidCallback onQuality;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
        child: Row(
          children: [
            IconButton(
              tooltip: AppStrings.closeCamera,
              onPressed: onClose,
              icon: const Icon(Icons.close),
            ),
            const Spacer(),
            IconButton(
              tooltip: state.flash ? AppStrings.flashOn : AppStrings.flashOff,
              onPressed: state.ready ? onFlash : null,
              icon: Icon(state.flash ? Icons.flash_on : Icons.flash_off),
            ),
            IconButton(
              tooltip: state.hd
                  ? AppStrings.imageQualityHd
                  : AppStrings.imageQualitySd,
              onPressed: state.ready ? onQuality : null,
              icon: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFFFFFFF), width: 2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  state.hd ? 'HD' : 'SD',
                  style: const TextStyle(
                    color: Color(0xFFFFFFFF),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .5,
                  ),
                ),
              ),
            ),
            PopupMenuButton<int>(
              tooltip: AppStrings.more,
              icon: const Icon(Icons.more_vert),
              onSelected: (_) => onGallery(),
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 0,
                  child: Text(AppStrings.importFromGallery),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Viewfinder extends ConsumerWidget {
  const _Viewfinder({required this.state, required this.onDone});

  final ScanCameraState state;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final camera = ref.read(scanCameraControllerProvider.notifier).camera;
    final detected = state.quad != null;
    return Stack(
      children: [
        Positioned.fill(
          child: state.ready
              ? Center(
                  child: AspectRatio(
                    aspectRatio: camera.aspectRatio,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        camera.buildPreview(),
                        QuadOverlay(quad: state.quad),
                      ],
                    ),
                  ),
                )
              : const Center(child: CircularProgressIndicator()),
        ),
        if (state.ready)
          Positioned(
            top: AppSpacing.l,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xA6000000),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (detected) ...const [
                      Icon(Icons.check, size: 20, color: QuadOverlay.amber),
                      SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        detected
                            ? AppStrings.documentDetected
                            : AppStrings.pointAtPage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFFFFFFF),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (state.pages.isNotEmpty)
          Positioned(
            right: 20,
            bottom: AppSpacing.l,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PageCounterThumb(
                  path: state.pages.last.sourcePath,
                  count: state.pages.length,
                ),
                const SizedBox(height: AppSpacing.s),
                FilledButton(
                  onPressed: onDone,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(AppStrings.modify),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Failure extends StatelessWidget {
  const _Failure({
    required this.failure,
    required this.onRetry,
    required this.onGallery,
  });

  final Failure failure;
  final VoidCallback onRetry;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              failure is PermissionFailure
                  ? Icons.no_photography_outlined
                  : Icons.error_outline,
              size: 56,
            ),
            const SizedBox(height: AppSpacing.l),
            Text(
              failure.message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFFFFFFF),
                fontSize: 16,
                height: 1.4,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: AppStrings.retry,
              expand: true,
              onPressed: onRetry,
            ),
            const SizedBox(height: AppSpacing.s),
            AppButton(
              label: AppStrings.importFromGalleryInstead,
              variant: AppButtonVariant.text,
              onPressed: onGallery,
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanTab extends StatelessWidget {
  const _ScanTab();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 36,
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: QuadOverlay.amber, width: 3),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.only(bottom: 2),
            child: Text(
              AppStrings.scan,
              style: TextStyle(
                color: QuadOverlay.amber,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.state,
    required this.onUndo,
    required this.onCapture,
    required this.onDone,
  });

  final ScanCameraState state;
  final VoidCallback onUndo;
  final VoidCallback onCapture;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 132,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 0, 28, 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              width: 56,
              child: IconButton(
                tooltip: AppStrings.undoLastPage,
                onPressed: state.pages.isEmpty ? null : onUndo,
                icon: const Icon(Icons.undo),
              ),
            ),
            CaptureButton(
              busy: state.capturing,
              onPressed: state.ready && !state.capturing ? onCapture : null,
            ),
            FilledButton(
              onPressed: state.pages.isEmpty ? null : onDone,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, AppSpacing.touch),
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              child: const Text(AppStrings.complete),
            ),
          ],
        ),
      ),
    );
  }
}
