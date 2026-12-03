import 'package:material_ui/material_ui.dart';

import '../../core/app_spacing.dart';
import '../../core/app_strings.dart';
import '../../core/app_theme_ext.dart';

/// Rounded icon tile with a label (Home quick actions and Tools grid).
/// With [comingSoon] it is disabled and shows a "SOON" badge.
class ToolTile extends StatelessWidget {
  const ToolTile({super.key, required this.label, required this.icon, this.onTap, this.comingSoon = false});

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool comingSoon;

  @override
  Widget build(BuildContext context) {
    final fg = comingSoon ? context.secondaryText : context.colors.onSurface;
    return Semantics(
      button: true,
      enabled: !comingSoon,
      label: label,
      child: InkWell(
        onTap: comingSoon ? null : onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: comingSoon ? context.softFill : context.colors.primaryContainer,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(icon, color: comingSoon ? context.secondaryText : context.primaryText),
                  ),
                  if (comingSoon)
                    Positioned(
                      top: -6,
                      right: -12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: context.colors.onSurface, borderRadius: BorderRadius.circular(8)),
                        child: Text(AppStrings.soon,
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: context.colors.surface)),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.s),
              Text(label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.labelSmall?.copyWith(color: fg, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}
