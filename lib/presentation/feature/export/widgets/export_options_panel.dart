import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../../domain/enums/export_format.dart';
import '../../../core/app_button.dart';
import '../../../core/app_choice_chip.dart';
import '../../../core/app_segmented.dart';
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
        AppSegmented<ExportFormat>(
          semanticLabel: AppStrings.format,
          segments: const [
            AppSegment(value: ExportFormat.pdf, label: AppStrings.formatPdf),
            AppSegment(value: ExportFormat.png, label: AppStrings.formatPng),
            AppSegment(value: ExportFormat.jpg, label: AppStrings.formatJpg),
          ],
          selected: s.format,
          onChanged: c.setFormat,
        ),
        const SizedBox(height: AppSpacing.xl),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(AppStrings.quality, style: context.texts.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            Text(AppStrings.qualityLabel(_qualityLevel(s.quality), s.quality), style: context.texts.bodyMedium?.copyWith(color: context.secondaryText)),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(padding: const EdgeInsets.symmetric(horizontal: 10)),
          child: Slider(
            value: s.quality.toDouble(),
            min: 10,
            max: 100,
            semanticFormatterCallback: (v) => '${v.round()}%',
            onChanged: (v) => c.setQuality(v.round()),
          ),
        ),
        const SizedBox(height: AppSpacing.s),
        Container(
          constraints: const BoxConstraints(minHeight: 56),
          decoration: BoxDecoration(border: Border(top: BorderSide(color: context.lineColor))),
          child: InkWell(
            onTap: () {},
            child: Row(
              children: [
                Expanded(child: Text(AppStrings.pageSize, style: context.texts.bodyLarge)),
                Text('${AppStrings.pageSizeShort} · ${AppStrings.pageSizeA4}',
                    style: context.texts.bodyMedium?.copyWith(color: context.secondaryText)),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right, size: 20, color: context.secondaryText),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.m, bottom: AppSpacing.s),
          child: Text(AppStrings.pagesLabel, style: context.texts.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
        ),
        Wrap(
          spacing: AppSpacing.s,
          runSpacing: AppSpacing.s,
          children: [
            for (final r in ExportRange.values)
              AppChoiceChip(
                label: switch (r) {
                  ExportRange.all => AppStrings.allPages,
                  ExportRange.current => AppStrings.currentPage,
                  ExportRange.custom => AppStrings.customRange,
                },
                selected: s.range == r,
                onTap: () => c.setRange(r),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxl),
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
