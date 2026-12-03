import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';

/// Three action cards: Import Files, Import Images, New Folder.
class FilesActionTiles extends StatelessWidget {
  const FilesActionTiles({super.key});

  @override
  Widget build(BuildContext context) {
    const items = [
      (AppStrings.importFiles, Icons.drive_folder_upload_outlined),
      (AppStrings.importImages, Icons.image_outlined),
      (AppStrings.newFolder, Icons.create_new_folder_outlined),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.l, AppSpacing.xl, 0),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.m),
            Expanded(
              child: Material(
                color: context.softFill,
                borderRadius: BorderRadius.circular(AppRadius.card),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  onTap: () {},
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
                    child: Column(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(color: context.colors.primaryContainer, borderRadius: BorderRadius.circular(14)),
                          child: Icon(items[i].$2, color: context.primaryText),
                        ),
                        const SizedBox(height: 10),
                        Text(items[i].$1, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.texts.labelMedium),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
