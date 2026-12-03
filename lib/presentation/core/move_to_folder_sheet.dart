import 'package:material_ui/material_ui.dart';

import '../../core/app_spacing.dart';
import '../../core/app_strings.dart';
import '../../core/app_theme_ext.dart';
import 'app_button.dart';
import 'placeholder/placeholder_folder.dart';

/// Bottom sheet to pick a destination folder. Returns the folder id or null.
class MoveToFolderSheet extends StatefulWidget {
  const MoveToFolderSheet({super.key, this.selectedId});

  final String? selectedId;

  /// Opens the sheet; returns the chosen folder id (null if cancelled).
  static Future<String?> show(BuildContext context, {String? selectedId}) => showModalBottomSheet<String>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet))),
        builder: (_) => MoveToFolderSheet(selectedId: selectedId),
      );

  @override
  State<MoveToFolderSheet> createState() => _MoveToFolderSheetState();
}

class _MoveToFolderSheetState extends State<MoveToFolderSheet> {
  late String? _selected = widget.selectedId;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.moveToFolder, style: context.texts.titleLarge),
            const SizedBox(height: AppSpacing.s),
            for (final f in PlaceholderFolder.samples)
              ListTile(
                contentPadding: EdgeInsets.zero,
                minTileHeight: 56,
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: context.colors.primaryContainer, borderRadius: BorderRadius.circular(AppRadius.chip)),
                  child: Icon(Icons.folder_outlined, color: context.primaryText, size: 20),
                ),
                title: Text(f.name, style: TextStyle(fontWeight: _selected == f.id ? FontWeight.w700 : FontWeight.w500)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${f.fileCount}', style: TextStyle(color: context.secondaryText)),
                    const SizedBox(width: AppSpacing.m),
                    Icon(_selected == f.id ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                        color: _selected == f.id ? context.colors.primary : context.secondaryText),
                  ],
                ),
                onTap: () => setState(() => _selected = f.id),
              ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              minTileHeight: 56,
              leading: Icon(Icons.add, color: context.primaryText),
              title: Text(AppStrings.newFolder, style: TextStyle(color: context.primaryText, fontWeight: FontWeight.w600)),
              onTap: () {},
            ),
            const SizedBox(height: AppSpacing.l),
            Row(
              children: [
                Expanded(child: AppButton(label: AppStrings.cancel, variant: AppButtonVariant.outlined, onPressed: () => Navigator.of(context).pop())),
                const SizedBox(width: AppSpacing.m),
                Expanded(child: AppButton(label: AppStrings.moveHere, onPressed: _selected == null ? null : () => Navigator.of(context).pop(_selected))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
