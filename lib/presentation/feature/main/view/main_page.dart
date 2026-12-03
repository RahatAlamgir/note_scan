import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_bottom_nav_bar.dart';

/// Bottom-navigation shell that hosts Home, Files, Tools and Me.
class MainPage extends StatelessWidget {
  const MainPage({super.key, required this.navigationShell});

  /// go_router shell that keeps each tab's state alive.
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: navigationShell.currentIndex,
        onSelected: (i) => navigationShell.goBranch(i, initialLocation: i == navigationShell.currentIndex),
      ),
    );
  }
}
