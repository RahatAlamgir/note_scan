import 'package:material_ui/material_ui.dart';

import '../../core/app_spacing.dart';
import '../../core/app_theme_ext.dart';
import 'page_thumbnail.dart';

/// Grid card: paper thumbnail with name and meta underneath.
class DocumentGridCard extends StatelessWidget {
  const DocumentGridCard({
    super.key,
    required this.name,
    required this.subtitle,
    this.tint,
    this.imagePath,
    this.onTap,
    this.onLongPress,
    this.selected = false,
    this.showCheck = false,
  });

  final String name;
  final String subtitle;
  final Color? tint;

  /// Thumbnail file of the first page.
  final String? imagePath;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool selected;

  /// Show the selection check badge (select mode).
  final bool showCheck;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                PageThumbnail(tint: tint, imagePath: imagePath, radius: AppRadius.chip, shadow: true, selectedBorder: selected),
                if (showCheck)
                  Positioned(
                    top: AppSpacing.s,
                    right: AppSpacing.s,
                    child: CircleAvatar(
                      radius: 12,
                      backgroundColor: selected ? context.colors.primary : context.colors.surface,
                      child: Icon(Icons.check, size: 16, color: selected ? context.colors.onPrimary : context.secondaryText),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s),
          Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.texts.titleMedium?.copyWith(fontSize: 14)),
          Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.texts.bodySmall?.copyWith(color: context.secondaryText)),
        ],
      ),
    );
  }
}
