import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:note_scan/app/note_scan_app.dart';
import 'package:note_scan/app/providers/data_providers.dart';
import 'package:note_scan/core/app_routes.dart';
import 'package:note_scan/core/app_strings.dart';
import 'package:note_scan/data/database/app_database.dart';
import 'package:note_scan/data/repositories/document_repository_impl.dart';
import 'package:note_scan/presentation/feature/me/controller/settings_controller.dart';

import '../helpers/fake_storage.dart';
import '../helpers/sample_data.dart';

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
  AppRoutes.viewer,
];

late AppDatabase _db;

/// Starts the app on an in-memory database (with one sample document unless
/// [empty]).
Future<void> _boot(WidgetTester tester, Size size, ThemeMode mode, {bool empty = false}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _db = AppDatabase.inMemory();
  final storage = FakeStorage();
  if (!empty) await DocumentRepositoryImpl(_db, storage).createDocument(Sample.document(id: 'doc-1', name: 'Math Notes', pageCount: 3));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(_db),
        storageServiceProvider.overrideWithValue(storage),
        themeModeProvider.overrideWith(() => _FixedTheme(mode)),
      ],
      child: const NoteScanApp(),
    ),
  );
  await tester.pumpAndSettle(const Duration(seconds: 2));
}

/// Removes the app (so streams stop) and closes the database.
Future<void> _shutdown(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 100));
  await _db.close();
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
        await _shutdown(tester);
      });
    }
  }

  testWidgets('scan: explains the camera permission first', (tester) async {
    await _boot(tester, const Size(360, 740), ThemeMode.light);
    _router(tester).go(AppRoutes.scan);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.allowCamera), findsOneWidget);
    expect(find.text(AppStrings.importFromGalleryInstead), findsOneWidget);
    await _shutdown(tester);
  });

  testWidgets('files: shows saved documents, grid, select mode, sort sheet and search', (tester) async {
    await _boot(tester, const Size(360, 740), ThemeMode.light);
    _router(tester).go(AppRoutes.files);
    await tester.pumpAndSettle();
    expect(find.text('Math Notes'), findsOneWidget);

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
    await _shutdown(tester);
  });

  testWidgets('home: empty state without documents', (tester) async {
    await _boot(tester, const Size(360, 740), ThemeMode.light, empty: true);
    _router(tester).go(AppRoutes.home);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.noDocumentsTitle), findsOneWidget);
    await _shutdown(tester);
  });

  testWidgets('home: recent documents come from the database', (tester) async {
    await _boot(tester, const Size(360, 740), ThemeMode.light);
    _router(tester).go(AppRoutes.home);
    await tester.pumpAndSettle();
    expect(find.text('Math Notes'), findsOneWidget);
    expect(find.text(AppStrings.noDocumentsTitle), findsNothing);
    await _shutdown(tester);
  });

  testWidgets('document: export sheet opens', (tester) async {
    await _boot(tester, const Size(360, 740), ThemeMode.light);
    _router(tester).go('/document/doc-1');
    await tester.pumpAndSettle();
    expect(find.text('Math Notes'), findsWidgets);
    await tester.tap(find.widgetWithText(FilledButton, AppStrings.export));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.formatPdf), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _shutdown(tester);
  });

  testWidgets('me: theme choice is saved in the settings', (tester) async {
    await _boot(tester, const Size(360, 740), ThemeMode.light);
    _router(tester).go(AppRoutes.me);
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.themeDark));
    await tester.pumpAndSettle();
    expect((await _db.settingsDao.getAll())['theme_mode'], isNotNull);
    await _shutdown(tester);
  });
}
