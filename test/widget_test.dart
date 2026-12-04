import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:note_scan/app/note_scan_app.dart';
import 'package:note_scan/app/providers/data_providers.dart';
import 'package:note_scan/core/app_strings.dart';
import 'package:note_scan/data/database/app_database.dart';

import 'helpers/fake_storage.dart';

void main() {
  testWidgets('splash opens Home and tabs navigate', (tester) async {
    final db = AppDatabase.inMemory();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db), storageServiceProvider.overrideWithValue(FakeStorage())],
        child: const NoteScanApp(),
      ),
    );
    expect(find.text(AppStrings.appName), findsOneWidget);

    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text(AppStrings.tabHome), findsWidgets);

    await tester.tap(find.text(AppStrings.tabFiles));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.tabFiles), findsWidgets);

    await tester.tap(find.text(AppStrings.tabSettings));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.tabSettings), findsWidgets);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
    await db.close();
  });
}
