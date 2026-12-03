import 'package:material_ui/material_ui.dart';

import '../../core/app_spacing.dart';
import '../../core/app_theme_ext.dart';
import 'page_thumbnail.dart';

/// List row: thumbnail, name, date · pages, optional checkbox.
class DocumentTile extends StatelessWidget {
  const DocumentTile({
    super.key,
    required this.name,
    required this.subtitle,
    this.tint,
    this.imagePath,
    this.onTap,
    this.onLongPress,
    this.selected = false,
    this.onSelectedChanged,
  });

  final String name;
  final String subtitle;
  final Color? tint;

  /// Thumbnail file of the first page.
  final String? imagePath;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool selected;

  /// When set, a checkbox is shown on the right.
  final ValueChanged<bool>? onSelectedChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 80),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.s),
          child: Row(
            children: [
              SizedBox(width: 52, height: 68, child: PageThumbnail(tint: tint, imagePath: imagePath)),
              const SizedBox(width: AppSpacing.l),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.texts.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.texts.bodyMedium?.copyWith(color: context.secondaryText)),
                  ],
                ),
              ),
              if (onSelectedChanged != null)
                Checkbox(
                  value: selected,
                  onChanged: (v) => onSelectedChanged!(v ?? false),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
                  side: BorderSide(color: context.secondaryText, width: 2),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
