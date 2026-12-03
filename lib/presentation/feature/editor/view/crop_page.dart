import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../core/app_button.dart';
import '../../../core/app_choice_chip.dart';
import '../../../core/feedback.dart';
import '../controller/editor_controller.dart';
import '../widgets/crop_overlay.dart';
import '../widgets/nothing_to_edit.dart';

bool _same(List<Offset> a, List<Offset> b) {
  for (var i = 0; i < a.length; i++) {
    if ((a[i] - b[i]).distanceSquared > 0.0001) return false;
  }
  return true;
}

/// Crop screen with four draggable corner handles.
class CropPage extends ConsumerWidget {
  const CropPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.read(editorControllerProvider.notifier);
    if (ref.watch(editorControllerProvider.select((s) => s.pages.isEmpty))) return const NothingToEdit();
    final corners = ref.watch(editorControllerProvider.select((s) => s.cropCorners));
    final detected = ref.watch(editorControllerProvider.select((s) => s.detected));
    final detecting = ref.watch(editorControllerProvider.select((s) => s.detecting));
    ref.listen(editorControllerProvider.select((s) => s.message), (_, m) {
      if (m == null) return;
      Notice.message(context, m);
      c.clearMessage();
    });
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(tooltip: AppStrings.cancel, onPressed: () => context.pop(), icon: const Icon(Icons.close)),
        title: const Text(AppStrings.crop),
        centerTitle: true,
        actions: [AppButton(label: AppStrings.reset, variant: AppButtonVariant.text, onPressed: c.fullPage)],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ColoredBox(
                color: context.softFill,
                child: Stack(
                  children: [
                    const Padding(padding: EdgeInsets.all(AppSpacing.xxl), child: CropOverlay()),
                    if (detecting) const Center(child: CircularProgressIndicator()),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: AppSpacing.s,
                      runSpacing: AppSpacing.s,
                      children: [
                        AppChoiceChip(label: AppStrings.autoDetect, selected: detected != null && _same(corners, detected), onTap: c.autoDetect),
                        AppChoiceChip(label: AppStrings.fullPage, selected: _same(corners, EditorController.fullCorners), onTap: c.fullPage),
                        AppChoiceChip(label: AppStrings.rotate, selected: false, icon: Icons.rotate_right, onTap: c.rotate),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.l),
                  Row(
                    children: [
                      Expanded(child: AppButton(label: AppStrings.cancel, variant: AppButtonVariant.outlined, onPressed: () => context.pop())),
                      const SizedBox(width: AppSpacing.m),
                      Expanded(
                    child: AppButton(
                      label: AppStrings.applyCrop,
                      onPressed: () {
                        c.applyCrop();
                        context.pop();
                      },
                    ),
                  ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
