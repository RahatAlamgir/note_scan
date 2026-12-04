import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_routes.dart';
import '../presentation/feature/scan/controller/import_actions.dart';
import 'app_providers.dart';

/// Opens PDF / Word files that other apps hand to NoteScan ("Open with").
/// Waits until the splash screen is gone before showing the file.
class IncomingFileListener extends ConsumerStatefulWidget {
  const IncomingFileListener({super.key, required this.router, required this.child});

  final GoRouter router;
  final Widget child;

  @override
  ConsumerState<IncomingFileListener> createState() => _IncomingFileListenerState();
}

class _IncomingFileListenerState extends ConsumerState<IncomingFileListener> {
  StreamSubscription<String>? _sub;

  @override
  void initState() {
    super.initState();
    final service = ref.read(incomingFileServiceProvider);
    _sub = service.opened.listen(_open);
    service.takeInitial().then((path) {
      if (path != null) _open(path);
    });
  }

  Future<void> _open(String path) async {
    // Splash first, so "back" from the file lands on Home.
    for (var i = 0; i < 100 && mounted; i++) {
      final location = widget.router.routeInformationProvider.value.uri.path;
      final context = widget.router.routerDelegate.navigatorKey.currentContext;
      if (location != AppRoutes.splash && context != null) break;
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    final context = widget.router.routerDelegate.navigatorKey.currentContext;
    if (!mounted || context == null || !context.mounted) return;
    await ImportActions.openIncoming(context, ref, path);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
