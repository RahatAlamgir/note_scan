import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../../domain/enums/export_format.dart';
import '../../../core/app_button.dart';
import '../controller/export_controller.dart';

/// Export form: format, quality, page size, page range and Save/Share.
/// Used inside the export bottom sheet and the export page.
class ExportOptionsPanel extends ConsumerWidget {
  const ExportOptionsPanel({super.key});

  String _qualityLevel(int q) => q >= 80 ? AppStrings.qualityHigh : (q >= 50 ? AppStrings.qualityMedium : AppStrings.qualityLow);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(exportControllerProvider);
    final c = ref.read(exportControllerProvider.notifier);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(AppStrings.export, style: context.texts.titleLarge),
            const SizedBox(width: AppSpacing.m),
            Flexible(
              child: Text(AppStrings.exportSummary(s.pageCount, '${s.estimatedMb.toStringAsFixed(1)} MB'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: context.texts.bodyMedium?.copyWith(color: context.secondaryText)),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.l),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<ExportFormat>(
            showSelectedIcon: false,
            style: SegmentedButton.styleFrom(
              minimumSize: const Size(0, AppSpacing.touch),
              selectedBackgroundColor: context.colors.primary,
              selectedForegroundColor: context.colors.onPrimary,
            ),
            segments: const [
              ButtonSegment(value: ExportFormat.pdf, label: Text(AppStrings.formatPdf)),
              ButtonSegment(value: ExportFormat.png, label: Text(AppStrings.formatPng)),
              ButtonSegment(value: ExportFormat.jpg, label: Text(AppStrings.formatJpg)),
            ],
            selected: {s.format},
            onSelectionChanged: (v) => c.setFormat(v.first),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppStrings.quality, style: context.texts.titleMedium),
            Text(AppStrings.qualityLabel(_qualityLevel(s.quality), s.quality), style: context.texts.bodyMedium?.copyWith(color: context.secondaryText)),
          ],
        ),
        Slider(
          value: s.quality.toDouble(),
          min: 10,
          max: 100,
          divisions: 18,
          label: '${s.quality}%',
          semanticFormatterCallback: (v) => '${v.round()}%',
          onChanged: (v) => c.setQuality(v.round()),
        ),
        const Divider(height: 1),
        ListTile(
          contentPadding: EdgeInsets.zero,
          minTileHeight: 56,
          title: const Text(AppStrings.pageSize),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(AppStrings.pageSizeShort, style: context.texts.bodyMedium?.copyWith(color: context.secondaryText)),
              Icon(Icons.chevron_right, color: context.secondaryText),
            ],
          ),
          subtitle: const Text(AppStrings.pageSizeA4),
          onTap: () {},
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.m, bottom: AppSpacing.s),
          child: Text(AppStrings.pagesLabel, style: context.texts.titleMedium),
        ),
        Wrap(
          spacing: AppSpacing.s,
          children: [
            for (final r in ExportRange.values)
              ChoiceChip(
                label: Text(switch (r) {
                  ExportRange.all => AppStrings.allPages,
                  ExportRange.current => AppStrings.currentPage,
                  ExportRange.custom => AppStrings.customRange,
                }),
                selected: s.range == r,
                selectedColor: context.colors.primaryContainer,
                onSelected: (_) => c.setRange(r),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: AppStrings.saveToDevice,
                icon: Icons.download_outlined,
                variant: AppButtonVariant.outlined,
                onPressed: () => context.pop(),
              ),
            ),
            const SizedBox(width: AppSpacing.m),
            Expanded(child: AppButton(label: AppStrings.share, icon: Icons.ios_share, onPressed: () => context.pop())),
          ],
        ),
      ],
    );
  }
}
