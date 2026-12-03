import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';
import '../controller/files_controller.dart';
import '../controller/folders_controller.dart';

/// Horizontal strip of folder cards. Tapping one filters the list.
class FolderRow extends ConsumerWidget {
  const FolderRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final folders = ref.watch(foldersProvider).value ?? const [];
    final openId = ref.watch(filesControllerProvider.select((s) => s.folderId));
    if (folders.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 64,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        itemCount: folders.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.m),
        itemBuilder: (_, i) {
          final f = folders[i];
          final open = f.id == openId;
          return SizedBox(
            width: 176,
            child: Card(
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.card),
                side: BorderSide(color: open ? context.colors.primary : context.lineColor, width: open ? 2 : 1),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.card),
                onTap: () => ref.read(filesControllerProvider.notifier).toggleFolder(f.id),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(color: context.colors.primaryContainer, borderRadius: BorderRadius.circular(10)),
                        child: Icon(Icons.folder_outlined, size: 20, color: context.primaryText),
                      ),
                      const SizedBox(width: AppSpacing.m),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.texts.labelMedium?.copyWith(fontWeight: FontWeight.w600)),
                            Text(AppStrings.filesCount(f.documentCount), style: context.texts.bodySmall?.copyWith(color: context.secondaryText)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
