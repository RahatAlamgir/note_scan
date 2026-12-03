import 'package:material_ui/material_ui.dart';

import '../../core/app_theme_ext.dart';

/// Chip from the design: 36 high, 12 radius, 1px line border; when selected it
/// is filled with the primary container, has no border and shows a check.
class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip({super.key, required this.label, required this.selected, required this.onTap, this.icon});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? scheme.primaryContainer : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: selected ? BorderSide.none : BorderSide(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selected || icon != null) ...[
                  Icon(selected ? Icons.check : icon, size: 18, color: scheme.onSurface),
                  const SizedBox(width: 6),
                ],
                Text(label, style: context.texts.bodyMedium?.copyWith(fontWeight: FontWeight.w500, fontSize: 14)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
