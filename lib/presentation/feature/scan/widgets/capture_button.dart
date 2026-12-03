import 'package:material_ui/material_ui.dart';

import '../../../../core/app_strings.dart';
import 'quad_overlay.dart';

/// Round shutter: amber ring with a white disc (design: Camera).
class CaptureButton extends StatelessWidget {
  const CaptureButton({super.key, required this.onPressed, this.busy = false});

  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppStrings.capture,
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: QuadOverlay.amber, width: 4),
          ),
          alignment: Alignment.center,
          child: Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: onPressed == null
                  ? const Color(0x80FFFFFF)
                  : const Color(0xFFFFFFFF),
            ),
            child: busy
                ? const Padding(
                    padding: EdgeInsets.all(18),
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: QuadOverlay.amber,
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
