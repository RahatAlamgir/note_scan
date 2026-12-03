import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_routes.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../core/app_button.dart';
import '../../../core/placeholder/placeholder_document.dart';

/// Back button, document name and "Add" action.
class EditorTopBar extends StatelessWidget {
  const EditorTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          IconButton(tooltip: AppStrings.back, onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back)),
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(PlaceholderDocument.samples.first.name,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: context.texts.titleLarge?.copyWith(fontSize: 18, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 6),
                Icon(Icons.edit_outlined, size: 18, color: context.secondaryText),
              ],
            ),
          ),
          AppButton(label: AppStrings.add, variant: AppButtonVariant.text, onPressed: () => context.push(AppRoutes.scan)),
        ],
      ),
    );
  }
}
