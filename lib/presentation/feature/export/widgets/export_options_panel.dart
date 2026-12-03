import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../../domain/enums/export_format.dart';
import '../../../../domain/enums/page_size.dart';
import '../../../core/app_button.dart';
import '../../../core/app_choice_chip.dart';
import '../../../core/app_segmented.dart';
import '../../../core/choice_sheet.dart';
import '../../../core/feedback.dart';
import '../../../core/page_size_label.dart';
import '../controller/export_controller.dart';
import 'range_dialog.dart';

/// Export form: format, quality, page size, page range and Save/Share.
/// Used inside the export bottom sheet.
class ExportOptionsPanel extends ConsumerWidget {
  const ExportOptionsPanel({super.key, required this.documentId, this.currentPage, this.documentName});

  final String documentId;

  /// Page (1-based) shown in a viewer; enables the "Current" range.
  final int? currentPage;
  final String? documentName;

  String _qualityLevel(int q) => q >= 80 ? AppStrings.qualityHigh : (q >= 50 ? AppStrings.qualityMedium : AppStrings.qualityLow);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(exportControllerProvider(documentId));
    final c = ref.read(exportControllerProvider(documentId).notifier);
    final isPdf = s.format == ExportFormat.pdf;

    Future<void> save() async {
      final r = await c.saveToDevice(currentPage: currentPage);
      if (!context.mounted) return;
      if (!Notice.check(context, r)) return;
      final count = r.valueOrNull ?? 0;
      if (count > 0) {
        context.pop();
        Notice.message(context, AppStrings.savedFiles(count));
      }
    }

    Future<void> share() async {
      final r = await c.share(currentPage: currentPage, subject: documentName);
      if (!context.mounted) return;
      if (Notice.check(context, r)) context.pop();
    }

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
              child: Text(AppStrings.exportSummary(s.pagesIn(currentPage), '${s.estimatedMb(currentPage).toStringAsFixed(1)} MB'),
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
            onChanged: s.format == ExportFormat.png ? null : (v) => c.setQuality(v.round()),
          ),
        ),
        const SizedBox(height: AppSpacing.s),
        Container(
          constraints: const BoxConstraints(minHeight: 56),
          decoration: BoxDecoration(border: Border(top: BorderSide(color: context.lineColor))),
          child: InkWell(
            onTap: isPdf
                ? () async {
                    final picked = await ChoiceSheet.show<PageSize>(
                      context,
                      title: AppStrings.pageSize,
                      options: [for (final p in PageSize.values) (p, p.fullLabel)],
                      current: s.pageSize,
                    );
                    if (picked != null) c.setPageSize(picked);
                  }
                : null,
            child: Row(
              children: [
                Expanded(child: Text(AppStrings.pageSize, style: context.texts.bodyLarge?.copyWith(color: isPdf ? null : context.secondaryText))),
                Text(s.pageSize.fullLabel, style: context.texts.bodyMedium?.copyWith(color: context.secondaryText)),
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
              if (r != ExportRange.current || currentPage != null)
                AppChoiceChip(
                  label: switch (r) {
                    ExportRange.all => AppStrings.allPages,
                    ExportRange.current => AppStrings.currentPage,
                    ExportRange.custom => s.range == ExportRange.custom && s.pageCount > 0
                        ? '${s.custom.from}–${s.custom.to}'
                        : AppStrings.customRange,
                  },
                  selected: s.range == r,
                  onTap: () async {
                    if (r != ExportRange.custom) return c.setRange(r);
                    final picked = await RangeDialog.show(context, pageCount: s.pageCount, initial: s.custom);
                    if (picked != null) c.setCustom(picked);
                  },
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
                onPressed: s.working ? null : save,
              ),
            ),
            const SizedBox(width: AppSpacing.m),
            Expanded(child: AppButton(label: AppStrings.share, icon: Icons.ios_share, onPressed: s.working ? null : share)),
          ],
        ),
        if (s.working)
          const Padding(
            padding: EdgeInsets.only(top: AppSpacing.m),
            child: LinearProgressIndicator(),
          ),
      ],
    );
  }
}
