import 'package:material_ui/material_ui.dart';

import '../../core/utils/result.dart';

/// Small helpers to tell the user what happened.
abstract final class Notice {
  static void message(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  /// Shows the failure message if [result] failed. Returns true when it was ok.
  static bool check(BuildContext context, Result<Object?> result) {
    final failure = result.failureOrNull;
    if (failure != null && context.mounted) message(context, failure.message);
    return failure == null;
  }
}
