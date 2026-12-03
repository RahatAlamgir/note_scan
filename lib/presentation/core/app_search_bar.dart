import 'package:material_ui/material_ui.dart';

import '../../core/app_spacing.dart';
import '../../core/app_strings.dart';
import '../../core/app_theme_ext.dart';

/// Pill-shaped search field used on Home and Files.
class AppSearchBar extends StatelessWidget {
  const AppSearchBar({super.key, this.controller, this.onChanged, this.hint = AppStrings.searchHint});

  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSpacing.touch,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: context.secondaryText),
          prefixIcon: Icon(Icons.search, color: context.secondaryText),
          filled: true,
          fillColor: context.softFill,
          contentPadding: EdgeInsets.zero,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
