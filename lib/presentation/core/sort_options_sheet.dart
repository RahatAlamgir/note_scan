import 'package:material_ui/material_ui.dart';

import '../../core/app_spacing.dart';
import '../../core/app_strings.dart';
import '../../core/app_theme_ext.dart';
import '../../domain/enums/sort_option.dart';

/// UI labels for [SortOption].
extension SortOptionLabel on SortOption {
  String get label => switch (this) {
        SortOption.newestFirst => AppStrings.sortNewest,
        SortOption.oldestFirst => AppStrings.sortOldest,
        SortOption.nameAz => AppStrings.sortNameAz,
        SortOption.pageCount => AppStrings.sortPageCount,
      };
}

/// Bottom sheet listing sort choices. Returns the chosen [SortOption] or null.
class SortOptionsSheet extends StatelessWidget {
  const SortOptionsSheet({super.key, required this.current});

  final SortOption current;

  /// Opens the sheet.
  static Future<SortOption?> show(BuildContext context, {required SortOption current}) => showModalBottomSheet<SortOption>(
        context: context,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet))),
        builder: (_) => SortOptionsSheet(current: current),
      );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.sortBy, style: context.texts.titleLarge),
            const SizedBox(height: AppSpacing.s),
            for (final o in SortOption.values)
              ListTile(
                contentPadding: EdgeInsets.zero,
                minTileHeight: 56,
                title: Text(o.label, style: TextStyle(fontWeight: o == current ? FontWeight.w700 : FontWeight.w500)),
                trailing: o == current ? Icon(Icons.check, color: context.primaryText) : null,
                onTap: () => Navigator.of(context).pop(o),
              ),
          ],
        ),
      ),
    );
  }
}
