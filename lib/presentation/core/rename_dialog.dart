import 'package:material_ui/material_ui.dart';

import '../../core/app_spacing.dart';
import '../../core/app_strings.dart';
import 'app_button.dart';

/// Dialog with one text field. Use [RenameDialog.show]; returns the new name
/// or null when cancelled.
class RenameDialog extends StatefulWidget {
  const RenameDialog({
    super.key,
    required this.initialName,
    this.title = AppStrings.renameTitle,
    this.label = AppStrings.documentName,
  });

  final String initialName;
  final String title;
  final String label;

  /// Shows the dialog and returns the entered name (null if cancelled).
  static Future<String?> show(
    BuildContext context, {
    required String initialName,
    String title = AppStrings.renameTitle,
    String label = AppStrings.documentName,
  }) =>
      showDialog<String>(context: context, builder: (_) => RenameDialog(initialName: initialName, title: title, label: label));

  @override
  State<RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<RenameDialog> {
  late final TextEditingController _controller = TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sheet)),
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 60,
        decoration: InputDecoration(
          labelText: widget.label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.chip)),
        ),
      ),
      actions: [
        AppButton(label: AppStrings.cancel, variant: AppButtonVariant.text, onPressed: () => Navigator.of(context).pop()),
        AppButton(
          label: AppStrings.save,
          onPressed: () {
            final name = _controller.text.trim();
            Navigator.of(context).pop(name.isEmpty ? null : name);
          },
        ),
      ],
    );
  }
}
