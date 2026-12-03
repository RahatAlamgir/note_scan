import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../core/page_thumbnail.dart';

/// Row of small page previews; the current one has an amber border.
class PageThumbnailStrip extends StatelessWidget {
  const PageThumbnailStrip({super.key, required this.imagePaths, required this.current, required this.onSelected});

  final List<String> imagePaths;
  final int current;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 112,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.m),
        itemCount: imagePaths.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.m),
        itemBuilder: (_, i) {
          final on = i == current;
          return InkWell(
            onTap: () => onSelected(i),
            borderRadius: BorderRadius.circular(AppRadius.thumb),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(width: 48, height: 62, child: PageThumbnail(imagePath: imagePaths[i], selectedBorder: on)),
                const SizedBox(height: 4),
                Text('${i + 1}',
                    style: context.texts.labelSmall?.copyWith(
                      fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                      color: on ? context.primaryText : context.secondaryText,
                    )),
              ],
            ),
          );
        },
      ),
    );
  }
}
