import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../domain/entities/export_options.dart';
import '../../../core/app_button.dart';

/// Asks for a first and last page number.
class RangeDialog extends StatefulWidget {
  const RangeDialog({super.key, required this.pageCount, required this.initial});

  final int pageCount;
  final PageRange initial;

  static Future<PageRange?> show(BuildContext context, {required int pageCount, required PageRange initial}) =>
      showDialog<PageRange>(context: context, builder: (_) => RangeDialog(pageCount: pageCount, initial: initial));

  @override
  State<RangeDialog> createState() => _RangeDialogState();
}

class _RangeDialogState extends State<RangeDialog> {
  late final _from = TextEditingController(text: '${widget.initial.from.clamp(1, widget.pageCount)}');
  late final _to = TextEditingController(text: '${widget.initial.to.clamp(1, widget.pageCount)}');

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  Widget _field(TextEditingController c, String label) => Expanded(
        child: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: label, border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.chip))),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sheet)),
      title: const Text(AppStrings.customRange),
      content: Row(children: [_field(_from, AppStrings.fromPage), const SizedBox(width: AppSpacing.m), _field(_to, AppStrings.toPage)]),
      actions: [
        AppButton(label: AppStrings.cancel, variant: AppButtonVariant.text, onPressed: () => Navigator.of(context).pop()),
        AppButton(
          label: AppStrings.ok,
          onPressed: () {
            final max = widget.pageCount;
            final a = (int.tryParse(_from.text) ?? 1).clamp(1, max);
            final b = (int.tryParse(_to.text) ?? max).clamp(1, max);
            Navigator.of(context).pop(a <= b ? PageRange(a, b) : PageRange(b, a));
          },
        ),
      ],
    );
  }
}
