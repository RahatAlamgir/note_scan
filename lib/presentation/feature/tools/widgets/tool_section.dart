import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../core/tool_tile.dart';
import '../controller/tools_controller.dart';

/// Section title followed by a 4-column grid of tool tiles.
class ToolSectionView extends ConsumerWidget {
  const ToolSectionView({super.key, required this.section});

  final ToolSection section;

  static const int _columns = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = <List<int>>[];
    for (var i = 0; i < section.tools.length; i += _columns) {
      rows.add([for (var j = i; j < i + _columns; j++) j]);
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.m, AppSpacing.xl, AppSpacing.m, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.s, 0, 0, AppSpacing.m),
            child: Text(section.title, style: context.texts.titleLarge),
          ),
          for (final row in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.m),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final i in row)
                    Expanded(
                      child: i < section.tools.length
                          ? ToolTile(
                              label: section.tools[i].label,
                              icon: section.tools[i].icon,
                              comingSoon: section.tools[i].comingSoon,
                              onTap: section.tools[i].comingSoon ? null : () => section.tools[i].run(context, ref),
                            )
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
