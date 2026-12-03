import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_colors.dart';
import '../../../../core/app_routes.dart';
import '../../../../core/app_strings.dart';
import '../../../core/app_button.dart';

/// Undo, shutter and Complete controls under the viewfinder.
class CaptureControls extends StatelessWidget {
  const CaptureControls({super.key, required this.onShutter, required this.onUndo});

  final VoidCallback onShutter;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                tooltip: AppStrings.undoLastPage,
                color: AppColors.onCamera,
                iconSize: 28,
                onPressed: onUndo,
                icon: const Icon(Icons.undo),
              ),
            ),
          ),
          Semantics(
            button: true,
            label: AppStrings.capture,
            child: InkResponse(
              onTap: onShutter,
              radius: 48,
              child: Container(
                width: 80,
                height: 80,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: primary, width: 4)),
                child: const DecoratedBox(decoration: BoxDecoration(color: AppColors.onCamera, shape: BoxShape.circle)),
              ),
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: AppButton(label: AppStrings.complete, onPressed: () => context.push(AppRoutes.editor)),
            ),
          ),
        ],
      ),
    );
  }
}
