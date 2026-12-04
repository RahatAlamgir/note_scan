import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/providers/usecase_providers.dart';
import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../core/feedback.dart';
import '../../../core/rename_dialog.dart';
import '../../scan/controller/import_actions.dart';

/// Three action cards: Import Files, Import Images, New Folder.
class FilesActionTiles extends ConsumerWidget {
  const FilesActionTiles({super.key});

  Future<void> _newFolder(BuildContext context, WidgetRef ref) async {
    final name = await RenameDialog.show(context, initialName: '', title: AppStrings.newFolder, label: AppStrings.folderName);
    if (name == null || !context.mounted) return;
    final r = await ref.read(createFolderProvider)(name);
    if (context.mounted) Notice.check(context, r);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = [
      (AppStrings.importFiles, Icons.drive_folder_upload_outlined, () => ImportActions.importFile(context, ref)),
      (AppStrings.importImages, Icons.image_outlined, () => ImportActions.importImages(context, ref)),
      (AppStrings.newFolder, Icons.create_new_folder_outlined, () => _newFolder(context, ref)),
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
                  onTap: items[i].$3,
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
