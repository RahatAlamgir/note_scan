import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../core/sort_options_sheet.dart';
import '../controller/files_controller.dart';

/// "All (n)" label with sort, grid/list and select buttons.
class FilesToolbar extends ConsumerWidget {
  const FilesToolbar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(filesControllerProvider);
    final c = ref.read(filesControllerProvider.notifier);
    final count = (ref.watch(visibleDocumentsProvider).value ?? const []).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xl, AppSpacing.s, AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: s.selectMode
                ? Text(AppStrings.selectedCount(s.selectedIds.length), style: context.texts.titleLarge)
                : Text.rich(
                    TextSpan(
                      text: AppStrings.allFiles,
                      style: context.texts.titleLarge,
                      children: [
                        TextSpan(text: ' ($count)', style: TextStyle(color: context.secondaryText, fontWeight: FontWeight.w500)),
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: Icon(Icons.keyboard_arrow_down, size: 20, color: context.colors.onSurface),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
          if (s.selectMode)
            IconButton(tooltip: AppStrings.cancelSelection, onPressed: c.cancelSelect, icon: const Icon(Icons.close))
          else ...[
            IconButton(
              tooltip: AppStrings.sort,
              icon: const Icon(Icons.sort),
              onPressed: () async {
                final picked = await SortOptionsSheet.show(context, current: s.sort);
                if (picked != null) c.setSort(picked);
              },
            ),
            IconButton(
              tooltip: s.gridView ? AppStrings.listView : AppStrings.gridView,
              icon: Icon(s.gridView ? Icons.view_list_outlined : Icons.grid_view_outlined),
              onPressed: c.toggleGrid,
            ),
            IconButton(tooltip: AppStrings.selectDocuments, icon: const Icon(Icons.check_box_outlined), onPressed: c.startSelect),
          ],
        ],
      ),
    );
  }
}
