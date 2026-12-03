import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';
import '../controller/editor_controller.dart';

/// Page pager ("1/3") and a hold-to-compare button.
class PagePagerRow extends ConsumerWidget {
  const PagePagerRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(editorControllerProvider);
    final c = ref.read(editorControllerProvider.notifier);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.s, AppSpacing.xl, AppSpacing.m),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            decoration: BoxDecoration(color: context.softFill, borderRadius: BorderRadius.circular(AppRadius.card)),
            child: Row(
              children: [
                IconButton(tooltip: AppStrings.previousPage, onPressed: s.pageIndex == 0 ? null : c.previousPage, icon: const Icon(Icons.chevron_left)),
                Text(AppStrings.pageOf(s.pageIndex + 1, s.pageCount), style: context.texts.titleMedium),
                IconButton(tooltip: AppStrings.nextPage, onPressed: s.pageIndex >= s.pageCount - 1 ? null : c.nextPage, icon: const Icon(Icons.chevron_right)),
              ],
            ),
          ),
          GestureDetector(
            onTapDown: (_) => c.setComparing(true),
            onTapUp: (_) => c.setComparing(false),
            onTapCancel: () => c.setComparing(false),
            child: Container(
              height: AppSpacing.touch,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
              decoration: BoxDecoration(color: context.softFill, borderRadius: BorderRadius.circular(AppRadius.card)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.compare, size: 20),
                  const SizedBox(width: AppSpacing.s),
                  Text(AppStrings.compare, style: context.texts.labelMedium),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
