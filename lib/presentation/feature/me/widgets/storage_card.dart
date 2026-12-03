import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';

/// Storage usage bar (placeholder numbers until Phase 5).
class StorageCard extends StatelessWidget {
  const StorageCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(AppStrings.storageUsed, style: context.texts.titleMedium),
                Flexible(child: Text(AppStrings.storageAmount, style: context.texts.bodyMedium?.copyWith(color: context.secondaryText))),
              ],
            ),
            const SizedBox(height: AppSpacing.m),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: 0.08,
                minHeight: 8,
                backgroundColor: context.softFill,
                color: context.colors.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.s),
            Text(AppStrings.storageDetail, style: context.texts.bodySmall?.copyWith(color: context.secondaryText)),
          ],
        ),
      ),
    );
  }
}
