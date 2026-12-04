import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../../domain/enums/page_filter.dart';
import '../../../core/page_filter_style.dart';
import '../../../core/page_thumbnail.dart';
import '../../settings/controller/settings_controller.dart';
import '../controller/editor_controller.dart';

/// Horizontal strip of filter previews; tap to choose one.
class FilterStrip extends ConsumerWidget {
  const FilterStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(editorControllerProvider.select((s) => s.filter));
    final c = ref.read(editorControllerProvider.notifier);
    final imagePath = ref.watch(editorControllerProvider.select((s) => s.current?.croppedPath));
    final amount = ref.watch(editorControllerProvider.select((s) => s.filterAmount));
    final settings = ref.watch(currentSettingsProvider);
    return SizedBox(
      height: 132,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        itemCount: PageFilter.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.m),
        itemBuilder: (_, i) {
          final f = PageFilter.values[i];
          final on = f == selected;
          return Semantics(
            button: true,
            selected: on,
            label: f.label,
            child: InkWell(
              onTap: () => c.setFilter(f),
              borderRadius: BorderRadius.circular(AppRadius.chip),
              child: SizedBox(
                width: 76,
                child: Column(
                  children: [
                    SizedBox(width: 72, height: 92, child: PageThumbnail(imagePath: imagePath, filter: f.previewFilter(on ? amount : settings.amountFor(f)), selectedBorder: on, radius: 10)),
                    const SizedBox(height: 6),
                    Text(
                      f.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.texts.labelSmall?.copyWith(
                        fontSize: 13,
                        fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                        color: on ? context.primaryText : context.colors.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
