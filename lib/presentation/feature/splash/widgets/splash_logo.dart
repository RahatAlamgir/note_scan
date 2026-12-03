import 'package:material_ui/material_ui.dart';

/// Rounded app logo: scan-corner icon on a dark tile.
class SplashLogo extends StatelessWidget {
  const SplashLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 112,
      height: 112,
      decoration: BoxDecoration(
        color: scheme.onPrimary,
        borderRadius: BorderRadius.circular(32),
        boxShadow: const [BoxShadow(color: Color(0x4D1F1300), blurRadius: 24, offset: Offset(0, 8))],
      ),
      child: Icon(Icons.document_scanner_outlined, size: 64, color: scheme.primary),
    );
  }
}
