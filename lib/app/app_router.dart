import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/app_routes.dart';
import '../presentation/feature/document/view/document_page.dart';
import '../presentation/feature/editor/view/crop_page.dart';
import '../presentation/feature/editor/view/editor_page.dart';
import '../presentation/feature/files/view/files_page.dart';
import '../presentation/feature/home/view/home_page.dart';
import '../presentation/feature/main/view/main_page.dart';
import '../presentation/feature/settings/view/settings_page.dart';
import '../presentation/feature/scan/controller/import_actions.dart';
import '../presentation/feature/scan/view/scan_page.dart';
import '../presentation/feature/splash/view/splash_page.dart';
import '../presentation/feature/tools/view/tools_page.dart';
import '../presentation/feature/viewer/view/pdf_viewer_page.dart';

/// go_router configuration: splash, 4-tab shell, and full-screen routes.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    // A shared file's address (content:// or file://) is not a screen: stay where we are.
    redirect: (_, state) => (state.uri.scheme == 'content' || state.uri.scheme == 'file') ? AppRoutes.splash : null,
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashPage()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => MainPage(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: AppRoutes.home, builder: (_, _) => const HomePage())]),
          StatefulShellBranch(routes: [GoRoute(path: AppRoutes.files, builder: (_, _) => const FilesPage())]),
          StatefulShellBranch(routes: [GoRoute(path: AppRoutes.tools, builder: (_, _) => const ToolsPage())]),
          StatefulShellBranch(routes: [GoRoute(path: AppRoutes.settings, builder: (_, _) => const SettingsPage())]),
        ],
      ),
      GoRoute(
        path: AppRoutes.scan,
        builder: (_, state) => ScanPage(
          target: ScanTarget(
            documentId: state.uri.queryParameters['doc'],
            append: state.uri.queryParameters['append'] == '1',
            retake: state.uri.queryParameters['retake'] == '1',
          ),
        ),
      ),
      GoRoute(path: AppRoutes.editor, builder: (_, _) => const EditorPage()),
      GoRoute(path: AppRoutes.crop, builder: (_, _) => const CropPage()),
      GoRoute(
        path: AppRoutes.document,
        builder: (_, state) => DocumentPage(documentId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.viewer,
        builder: (_, state) => PdfViewerPage(
          filePath: state.uri.queryParameters['file'],
          documentId: state.uri.queryParameters['doc'],
        ),
      ),
    ],
  );
});
