import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../controller/scan_controller.dart';
import '../widgets/camera_permission_view.dart';
import '../widgets/camera_view.dart';

/// Camera scan screen: permission explainer first, then the camera view.
class ScanPage extends ConsumerWidget {
  const ScanPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final granted = ref.watch(scanControllerProvider.select((s) => s.permissionGranted));
    return granted
        ? const CameraView()
        : CameraPermissionView(onAllow: ref.read(scanControllerProvider.notifier).grantPermission);
  }
}
