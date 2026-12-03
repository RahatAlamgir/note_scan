import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/app_routes.dart';
import '../presentation/feature/document/view/document_page.dart';
import '../presentation/feature/editor/view/crop_page.dart';
import '../presentation/feature/editor/view/editor_page.dart';
import '../presentation/feature/export/view/export_page.dart';
import '../presentation/feature/files/view/files_page.dart';
import '../presentation/feature/home/view/home_page.dart';
import '../presentation/feature/main/view/main_page.dart';
import '../presentation/feature/me/view/me_page.dart';
import '../presentation/feature/scan/view/scan_page.dart';
import '../presentation/feature/splash/view/splash_page.dart';
import '../presentation/feature/tools/view/tools_page.dart';
import '../presentation/feature/viewer/view/pdf_viewer_page.dart';

/// go_router configuration: splash, 4-tab shell, and full-screen routes.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashPage()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => MainPage(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: AppRoutes.home, builder: (_, _) => const HomePage())]),
          StatefulShellBranch(routes: [GoRoute(path: AppRoutes.files, builder: (_, _) => const FilesPage())]),
          StatefulShellBranch(routes: [GoRoute(path: AppRoutes.tools, builder: (_, _) => const ToolsPage())]),
          StatefulShellBranch(routes: [GoRoute(path: AppRoutes.me, builder: (_, _) => const MePage())]),
        ],
      ),
      GoRoute(path: AppRoutes.scan, builder: (_, _) => const ScanPage()),
      GoRoute(path: AppRoutes.editor, builder: (_, _) => const EditorPage()),
      GoRoute(path: AppRoutes.crop, builder: (_, _) => const CropPage()),
      GoRoute(
        path: AppRoutes.document,
        builder: (_, state) => DocumentPage(documentId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(path: AppRoutes.export, builder: (_, _) => const ExportPage()),
      GoRoute(path: AppRoutes.viewer, builder: (_, _) => const PdfViewerPage()),
    ],
  );
});
