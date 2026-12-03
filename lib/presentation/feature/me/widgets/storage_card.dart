import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../../core/utils/file_utils.dart';
import '../controller/storage_controller.dart';

/// Storage used by the saved documents.
class StorageCard extends ConsumerWidget {
  const StorageCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usage = ref.watch(storageUsageProvider).value;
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
                Flexible(
                  child: Text(FileUtils.formatBytes(usage?.bytes ?? 0), style: context.texts.bodyMedium?.copyWith(color: context.secondaryText)),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s),
            Text(AppStrings.storageDetail(usage?.documents ?? 0, usage?.pages ?? 0),
                style: context.texts.bodySmall?.copyWith(color: context.secondaryText)),
          ],
        ),
      ),
    );
  }
}
