import 'package:material_ui/material_ui.dart';

import '../../core/app_spacing.dart';
import '../../core/app_theme_ext.dart';

/// Simple bottom sheet to pick one value from a short list.
abstract final class ChoiceSheet {
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required List<(T, String)> options,
    required T current,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet))),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.l),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.texts.titleLarge),
              const SizedBox(height: AppSpacing.s),
              for (final o in options)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  minTileHeight: 52,
                  title: Text(o.$2, style: TextStyle(fontWeight: o.$1 == current ? FontWeight.w700 : FontWeight.w500)),
                  trailing: Icon(o.$1 == current ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                      color: o.$1 == current ? context.colors.primary : context.secondaryText),
                  onTap: () => Navigator.of(context).pop(o.$1),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
