import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../core/placeholder/placeholder_tool.dart';
import '../../../core/tool_tile.dart';

/// Row of the four Home quick actions.
class QuickActionGrid extends StatelessWidget {
  const QuickActionGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.m, AppSpacing.xl, AppSpacing.m, AppSpacing.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final t in PlaceholderTool.homeQuickActions)
            Expanded(
              child: ToolTile(
                label: t.label,
                icon: t.icon,
                comingSoon: t.comingSoon,
                onTap: t.route == null ? null : () => context.push(t.route!),
              ),
            ),
        ],
      ),
    );
  }
}
