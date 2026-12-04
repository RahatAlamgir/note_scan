import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_strings.dart';
import '../presentation/core/busy_overlay.dart';
import 'app_providers.dart';
import 'incoming_file_listener.dart';
import 'app_theme.dart';

/// Root widget: router, light/dark theme and theme mode.
class NoteScanApp extends ConsumerWidget {
  const NoteScanApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return IncomingFileListener(
      router: router,
      child: MaterialApp.router(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ref.watch(themeModeProvider),
        routerConfig: router,
        builder: (context, child) => BusyOverlay(backDispatcher: router.backButtonDispatcher, child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
