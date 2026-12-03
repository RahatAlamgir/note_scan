import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../core/tool_tile.dart';
import '../../tools/model/app_tool.dart';

/// Row of the four Home quick actions.
class QuickActionGrid extends ConsumerWidget {
  const QuickActionGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.m, AppSpacing.xl, AppSpacing.m, AppSpacing.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final t in AppTool.homeQuickActions)
            Expanded(
              child: ToolTile(
                label: t.label,
                icon: t.icon,
                comingSoon: t.comingSoon,
                onTap: t.comingSoon ? null : () => t.run(context, ref),
              ),
            ),
        ],
      ),
    );
  }
}
