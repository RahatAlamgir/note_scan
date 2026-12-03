import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';
import '../controller/tools_controller.dart';
import '../widgets/tool_section.dart';

/// Tools tab: grid of scan, import and convert tools.
class ToolsPage extends ConsumerWidget {
  const ToolsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sections = ref.watch(toolSectionsProvider);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.s, AppSpacing.m, 0),
              child: SizedBox(
                height: 56,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppStrings.toolsTitle, style: context.texts.headlineMedium),
                    IconButton(
                      tooltip: AppStrings.searchTools,
                      onPressed: () {},
                      style: IconButton.styleFrom(backgroundColor: context.softFill, foregroundColor: context.colors.onSurface),
                      icon: const Icon(Icons.search),
                    ),
                  ],
                ),
              ),
            ),
            for (final s in sections) ToolSectionView(section: s),
          ],
        ),
      ),
    );
  }
}
