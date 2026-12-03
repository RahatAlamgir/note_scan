import 'package:material_ui/material_ui.dart';

/// TEMPORARY empty screen used until the real UI is built in Phase 3.
/// Delete this file when no page uses it any more.
class StubPage extends StatelessWidget {
  const StubPage({super.key, required this.title, this.showAppBar = true});

  /// Screen name shown in the app bar and the centre.
  final String title;

  /// Tab pages draw their own bar, so they can hide this one.
  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: showAppBar ? AppBar(title: Text(title)) : null,
      body: Center(child: Text(title, style: Theme.of(context).textTheme.headlineMedium)),
    );
  }
}
