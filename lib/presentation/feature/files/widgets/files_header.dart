import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../core/app_search_bar.dart';
import '../controller/files_controller.dart';

/// Files title row; switches to a search field when searching.
class FilesHeader extends ConsumerWidget {
  const FilesHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(filesControllerProvider);
    final c = ref.read(filesControllerProvider.notifier);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.s, AppSpacing.m, 0),
      child: SizedBox(
        height: 56,
        child: s.searching
            ? Row(
                children: [
                  Expanded(child: AppSearchBar(onChanged: c.setQuery)),
                  IconButton(tooltip: AppStrings.cancel, onPressed: c.stopSearch, icon: const Icon(Icons.close)),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppStrings.filesTitle, style: context.texts.headlineMedium),
                  IconButton.filledTonal(
                    tooltip: AppStrings.searchHint,
                    onPressed: c.startSearch,
                    style: IconButton.styleFrom(backgroundColor: context.softFill, foregroundColor: context.colors.onSurface),
                    icon: const Icon(Icons.search),
                  ),
                ],
              ),
      ),
    );
  }
}
