import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_constants.dart';
import '../../../../core/app_routes.dart';
import '../../../../core/app_strings.dart';
import '../../../core/stub_page.dart';

/// First screen: shows the app name, then opens Home.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(AppConstants.splashDuration, () {
      if (mounted) context.go(AppRoutes.home);
    });
  }

  @override
  Widget build(BuildContext context) =>
      const StubPage(title: AppStrings.appName, showAppBar: false);
}
