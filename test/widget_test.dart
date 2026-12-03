import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:note_scan/app/note_scan_app.dart';
import 'package:note_scan/core/app_strings.dart';

void main() {
  testWidgets('splash opens Home and tabs navigate', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: NoteScanApp()));
    expect(find.text(AppStrings.appName), findsOneWidget);

    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text(AppStrings.tabHome), findsWidgets);

    await tester.tap(find.text(AppStrings.tabFiles));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.tabFiles), findsWidgets);

    await tester.tap(find.text(AppStrings.tabMe));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.tabMe), findsWidgets);
  });
}
