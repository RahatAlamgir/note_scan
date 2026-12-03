import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_colors.dart';
import '../../../../core/app_strings.dart';
import '../controller/scan_controller.dart';
import 'camera_top_bar.dart';
import 'capture_controls.dart';
import 'page_counter_badge.dart';
import 'viewfinder_painter.dart';

/// Camera screen layout: top bar, viewfinder, mode label, shutter row.
class CameraView extends ConsumerWidget {
  const CameraView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(scanControllerProvider);
    final c = ref.read(scanControllerProvider.notifier);
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      backgroundColor: AppColors.camera,
      body: SafeArea(
        child: Column(
          children: [
            const CameraTopBar(),
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const CustomPaint(painter: ViewfinderPainter()),
                  Positioned(
                    top: 16,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(color: AppColors.cameraScrim, borderRadius: BorderRadius.circular(16)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check, size: 18, color: primary),
                            const SizedBox(width: 8),
                            const Text(AppStrings.documentDetected,
                                style: TextStyle(color: AppColors.onCamera, fontSize: 14, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (s.pageCount > 0) Positioned(right: 20, bottom: 16, child: PageCounterBadge(count: s.pageCount)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Container(
                padding: const EdgeInsets.only(bottom: 2),
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: primary, width: 3))),
                child: Text(AppStrings.scan, style: TextStyle(color: primary, fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ),
            SizedBox(height: 120, child: CaptureControls(onShutter: c.capture, onUndo: c.undo)),
          ],
        ),
      ),
    );
  }
}
