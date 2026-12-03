import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../core/app_button.dart';
import '../../../core/app_choice_chip.dart';
import '../controller/editor_controller.dart';
import '../widgets/crop_overlay.dart';

/// Crop screen with four draggable corner handles.
class CropPage extends ConsumerWidget {
  const CropPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.read(editorControllerProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(tooltip: AppStrings.cancel, onPressed: () => context.pop(), icon: const Icon(Icons.close)),
        title: const Text(AppStrings.crop),
        centerTitle: true,
        actions: [AppButton(label: AppStrings.reset, variant: AppButtonVariant.text, onPressed: c.autoDetect)],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ColoredBox(
                color: context.softFill,
                child: const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.xxl),
                    child: AspectRatio(aspectRatio: 0.74, child: CropOverlay()),
                  ),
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
                        AppChoiceChip(label: AppStrings.autoDetect, selected: true, onTap: c.autoDetect),
                        AppChoiceChip(label: AppStrings.fullPage, selected: false, onTap: c.fullPage),
                        AppChoiceChip(label: AppStrings.rotate, selected: false, icon: Icons.rotate_right, onTap: c.rotate),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.l),
                  Row(
                    children: [
                      Expanded(child: AppButton(label: AppStrings.cancel, variant: AppButtonVariant.outlined, onPressed: () => context.pop())),
                      const SizedBox(width: AppSpacing.m),
                      Expanded(child: AppButton(label: AppStrings.applyCrop, onPressed: () => context.pop())),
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
