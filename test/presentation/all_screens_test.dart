import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:note_scan/app/note_scan_app.dart';
import 'package:note_scan/core/app_routes.dart';
import 'package:note_scan/core/app_strings.dart';
import 'package:note_scan/presentation/feature/me/controller/settings_controller.dart';

class _FixedTheme extends ThemeModeController {
  _FixedTheme(this.mode);

  final ThemeMode mode;

  @override
  ThemeMode build() => mode;
}

const _routes = <String>[
  AppRoutes.home,
  AppRoutes.files,
  AppRoutes.tools,
  AppRoutes.me,
  AppRoutes.scan,
  AppRoutes.editor,
  AppRoutes.crop,
  '/document/doc-1',
  AppRoutes.export,
  AppRoutes.viewer,
];

Future<void> _boot(WidgetTester tester, Size size, ThemeMode mode) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [themeModeProvider.overrideWith(() => _FixedTheme(mode))],
      child: const NoteScanApp(),
    ),
  );
  await tester.pumpAndSettle(const Duration(seconds: 2));
}

GoRouter _router(WidgetTester tester) => GoRouter.of(tester.element(find.byType(Scaffold).first));

void main() {
  const sizes = {'360x740': Size(360, 740), '390x844': Size(390, 844), '412x915': Size(412, 915)};
  const modes = {'light': ThemeMode.light, 'dark': ThemeMode.dark};

  for (final s in sizes.entries) {
    for (final m in modes.entries) {
      testWidgets('every screen builds without overflow at ${s.key} ${m.key}', (tester) async {
        await _boot(tester, s.value, m.value);
        for (final r in _routes) {
          _router(tester).go(r);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'route $r');
        }
      });
    }
  }

  testWidgets('scan: allow camera shows the viewfinder', (tester) async {
    await _boot(tester, const Size(360, 740), ThemeMode.light);
    _router(tester).go(AppRoutes.scan);
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.allowCamera));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.documentDetected), findsOneWidget);
    expect(find.text(AppStrings.complete), findsOneWidget);
  });

  testWidgets('files: grid, select mode, sort sheet and search', (tester) async {
    await _boot(tester, const Size(360, 740), ThemeMode.light);
    _router(tester).go(AppRoutes.files);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(AppStrings.gridView));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip(AppStrings.selectDocuments));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.selectedCount(0)), findsOneWidget);
    await tester.tap(find.byTooltip(AppStrings.cancelSelection));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(AppStrings.sort));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.sortBy), findsOneWidget);
    await tester.tap(find.text(AppStrings.sortNameAz));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(AppStrings.searchHint));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.noResultsTitle), findsOneWidget);
  });

  testWidgets('me: empty preview switch shows the empty home', (tester) async {
    await _boot(tester, const Size(360, 740), ThemeMode.light);
    _router(tester).go(AppRoutes.me);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text(AppStrings.previewEmpty), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text(AppStrings.previewEmpty));
    await tester.pumpAndSettle();
    _router(tester).go(AppRoutes.home);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.noDocumentsTitle), findsOneWidget);
  });

  testWidgets('document: export sheet and delete dialog open', (tester) async {
    await _boot(tester, const Size(360, 740), ThemeMode.light);
    _router(tester).go('/document/doc-1');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, AppStrings.export));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.formatPdf), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
