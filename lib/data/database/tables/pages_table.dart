import 'package:drift/drift.dart';

import '../../../domain/enums/page_filter.dart';
import 'documents_table.dart';

/// Table `pages`. Deleting a document deletes its pages.
@DataClassName('PageRow')
class Pages extends Table {
  TextColumn get id => text()();
  TextColumn get documentId => text().references(Documents, #id, onDelete: KeyAction.cascade)();

  /// Position inside the document, starting at 0.
  IntColumn get pageIndex => integer()();
  TextColumn get originalPath => text()();
  TextColumn get processedPath => text()();
  TextColumn get thumbnailPath => text()();
  IntColumn get filter => intEnum<PageFilter>().withDefault(const Constant(0))();

  /// Filter strength in percent (0..100).
  IntColumn get filterAmount => integer().withDefault(const Constant(60))();

  /// 0, 90, 180 or 270.
  IntColumn get rotation => integer().withDefault(const Constant(0))();

  /// Crop corners as "x0,y0,x1,y1,x2,y2,x3,y3" (null = whole page).
  TextColumn get crop => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
