import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../../core/errors/failures.dart';
import '../../../core/app_button.dart';
import '../controller/import_actions.dart';
import '../controller/scan_controller.dart';
import '../widgets/camera_permission_view.dart';

/// Scan screen: explains the camera permission first, then opens the document
/// scanner. The scanned pages go to the editor.
class ScanPage extends ConsumerStatefulWidget {
  const ScanPage({super.key, this.target = const ScanTarget()});

  final ScanTarget target;

  @override
  ConsumerState<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends ConsumerState<ScanPage> {
  bool _started = false;

  Future<void> _scan() async {
    setState(() => _started = true);
    final drafts = await ref.read(scanControllerProvider.notifier).scan();
    if (!mounted) return;
    if (drafts == null) return; // the failure is shown by the build method
    if (drafts.isEmpty) {
      context.pop(); // cancelled
      return;
    }
    ImportActions.deliver(context, ref, drafts, widget.target, fromScanScreen: true);
  }

  Future<void> _gallery() => ImportActions.importImages(context, ref, target: widget.target, fromScanScreen: true);

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(scanControllerProvider);
    if (!_started) return CameraPermissionView(onAllow: _scan, onGallery: _gallery);
    final failure = s.failure;
    return Scaffold(
      appBar: AppBar(leading: IconButton(tooltip: AppStrings.back, onPressed: () => context.pop(), icon: const Icon(Icons.close))),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: failure == null
              ? const CircularProgressIndicator()
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(failure is PermissionFailure ? Icons.no_photography_outlined : Icons.error_outline, size: 56, color: context.secondaryText),
                    const SizedBox(height: AppSpacing.l),
                    Text(failure.message, textAlign: TextAlign.center, style: context.texts.bodyLarge),
                    const SizedBox(height: AppSpacing.xl),
                    AppButton(label: AppStrings.retry, expand: true, onPressed: _scan),
                    const SizedBox(height: AppSpacing.s),
                    AppButton(label: AppStrings.importFromGalleryInstead, variant: AppButtonVariant.text, onPressed: _gallery),
                  ],
                ),
        ),
      ),
    );
  }
}
