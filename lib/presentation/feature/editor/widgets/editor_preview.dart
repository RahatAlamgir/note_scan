import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../domain/enums/page_filter.dart';
import '../../../core/page_filter_style.dart';
import '../controller/editor_controller.dart';

/// Large page preview with the active filter, rotation, crop and a delete button.
class EditorPreview extends ConsumerWidget {
  const EditorPreview({super.key, required this.onDelete});

  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(editorControllerProvider);
    final page = s.current;
    final path = page?.croppedPath;
    final filter = (s.comparing ? PageFilter.original : s.filter).previewFilter(s.filterAmount);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: path == null
                ? const CircularProgressIndicator()
                : DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: const [BoxShadow(color: Color(0x24000000), blurRadius: 8, offset: Offset(0, 2))],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: filter == null
                          ? Image.file(File(path), key: ValueKey(path), fit: BoxFit.contain, gaplessPlayback: true, cacheWidth: 1440)
                          : ColorFiltered(
                              colorFilter: filter,
                              child: Image.file(File(path), key: ValueKey(path), fit: BoxFit.contain, gaplessPlayback: true, cacheWidth: 1440),
                            ),
                    ),
                  ),
          ),
          Positioned(
            top: 0,
            left: 0,
            child: IconButton.filled(
              tooltip: AppStrings.deletePage,
              onPressed: onDelete,
              style: IconButton.styleFrom(backgroundColor: const Color(0xBF1C1B1F), foregroundColor: const Color(0xFFFFFFFF)),
              icon: const Icon(Icons.delete_outline, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
