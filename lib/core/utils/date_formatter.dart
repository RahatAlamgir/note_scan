import 'package:intl/intl.dart';

/// Date text used across the app.
abstract final class DateFormatter {
  /// "03 Dec 2026" (lists and document header).
  static String display(DateTime date) => DateFormat('dd MMM yyyy').format(date);

  /// "03-12-2026" (part of the default document name).
  static String forName(DateTime date) => DateFormat('dd-MM-yyyy').format(date);

  /// "20261203_142530" (file names that must be unique and sortable).
  static String forFile(DateTime date) => DateFormat('yyyyMMdd_HHmmss').format(date);
}
