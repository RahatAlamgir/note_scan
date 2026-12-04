import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../../domain/enums/page_filter.dart';
import '../controller/editor_controller.dart';

/// Strength slider for the chosen filter, with a Reset button. The value is
/// remembered per filter (see `EditorController.commitFilterAmount`).
class FilterAmountRow extends ConsumerWidget {
  const FilterAmountRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(editorControllerProvider.select((s) => s.filter));
    if (filter == PageFilter.original) return const SizedBox.shrink();
    final amount = ref.watch(editorControllerProvider.select((s) => s.filterAmount));
    final c = ref.read(editorControllerProvider.notifier);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.s, AppSpacing.s),
      child: Row(
        children: [
          Text(AppStrings.filterStrength, style: context.texts.labelLarge),
          Expanded(
            child: Slider(
              value: amount.toDouble(),
              min: 0,
              max: 100,
              divisions: 100,
              label: '$amount%',
              onChanged: (v) => c.setFilterAmount(v.round()),
              onChangeEnd: (_) => c.commitFilterAmount(),
            ),
          ),
          SizedBox(width: 44, child: Text('$amount%', textAlign: TextAlign.end, style: context.texts.labelLarge)),
          IconButton(
            tooltip: AppStrings.filterStrengthReset,
            onPressed: amount == defaultFilterAmount ? null : c.resetFilterAmount,
            icon: const Icon(Icons.restart_alt),
          ),
        ],
      ),
    );
  }
}
