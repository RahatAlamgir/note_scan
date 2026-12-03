import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../core/placeholder/placeholder_folder.dart';

/// Horizontal strip of folder cards.
class FolderRow extends StatelessWidget {
  const FolderRow({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        itemCount: PlaceholderFolder.samples.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.m),
        itemBuilder: (_, i) {
          final f = PlaceholderFolder.samples[i];
          return SizedBox(
            width: 176,
            child: Card(
              margin: EdgeInsets.zero,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.card),
                onTap: () {},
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
                            Text(AppStrings.filesCount(f.fileCount), style: context.texts.bodySmall?.copyWith(color: context.secondaryText)),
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
