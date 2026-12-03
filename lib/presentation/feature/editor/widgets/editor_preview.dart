import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../domain/enums/page_filter.dart';
import '../../../core/page_filter_style.dart';
import '../../../core/page_thumbnail.dart';
import '../controller/editor_controller.dart';

/// Large page preview with the active filter, rotation and a delete button.
class EditorPreview extends ConsumerWidget {
  const EditorPreview({super.key, required this.onDelete});

  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(editorControllerProvider);
    final filter = (s.comparing ? PageFilter.original : s.filter).previewFilter;
    final odd = s.quarterTurns.isOdd;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: AspectRatio(
          aspectRatio: odd ? 1.35 : 0.74,
          child: Stack(
            fit: StackFit.expand,
            children: [
              RotatedBox(quarterTurns: s.quarterTurns, child: PageThumbnail(filter: filter, radius: 6, shadow: true, bordered: false)),
              Positioned(
                top: AppSpacing.s,
                left: AppSpacing.s,
                child: IconButton.filled(
                  tooltip: AppStrings.deletePage,
                  onPressed: onDelete,
                  style: IconButton.styleFrom(backgroundColor: const Color(0xBF1C1B1F), foregroundColor: const Color(0xFFFFFFFF)),
                  icon: const Icon(Icons.delete_outline, size: 20),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
