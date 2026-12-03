import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_routes.dart';
import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';

/// Retake / Rotate / Crop / Delete actions plus the confirm (save) button.
class EditorToolbar extends StatelessWidget {
  const EditorToolbar({super.key, required this.onRotate, required this.onDelete});

  final VoidCallback onRotate;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final actions = <(IconData, String, VoidCallback)>[
      (Icons.photo_camera_outlined, AppStrings.retake, () => context.pop()),
      (Icons.rotate_right, AppStrings.rotate, onRotate),
      (Icons.crop, AppStrings.crop, () => context.push(AppRoutes.crop)),
      (Icons.delete_outline, AppStrings.delete, onDelete),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(border: Border(top: BorderSide(color: context.lineColor))),
      child: SizedBox(
        height: 76,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
          child: Row(
            children: [
              for (final a in actions)
                Expanded(
                  child: InkWell(
                    onTap: a.$3,
                    borderRadius: BorderRadius.circular(AppRadius.chip),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [Icon(a.$1), const SizedBox(height: 2), Text(a.$2, style: context.texts.labelSmall)],
                    ),
                  ),
                ),
              const SizedBox(width: AppSpacing.s),
              IconButton.filled(
                tooltip: AppStrings.saveDocument,
                onPressed: () => context.go(AppRoutes.documentPath('doc-1')),
                style: IconButton.styleFrom(
                  fixedSize: const Size(64, 52),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                icon: const Icon(Icons.check, size: 28),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
