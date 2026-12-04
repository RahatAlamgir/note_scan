import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_strings.dart';
import 'busy_controller.dart';
import 'scan_loader.dart';

/// Covers the whole app with a dimmed barrier and a centred box (spinner,
/// message, Cancel) while a long job runs. Touches underneath are blocked and
/// the Back button cancels the job instead of leaving the screen.
class BusyOverlay extends ConsumerStatefulWidget {
  const BusyOverlay({super.key, required this.child, this.backDispatcher});

  final Widget child;

  /// The router's back-button dispatcher (null in tests).
  final BackButtonDispatcher? backDispatcher;

  @override
  ConsumerState<BusyOverlay> createState() => _BusyOverlayState();
}

class _BusyOverlayState extends ConsumerState<BusyOverlay> {
  bool _listening = false;

  Future<bool> _onBack() async {
    ref.read(busyProvider.notifier).cancel();
    return true;
  }

  void _syncBack(bool busy) {
    final d = widget.backDispatcher;
    if (d == null || busy == _listening) return;
    busy ? d.addCallback(_onBack) : d.removeCallback(_onBack);
    _listening = busy;
  }

  @override
  void dispose() {
    _syncBack(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(busyProvider, (_, now) => _syncBack(now != null));
    final busy = ref.watch(busyProvider);
    return Stack(
      children: [
        widget.child,
        if (busy != null) ...[
          const Positioned.fill(child: ModalBarrier(dismissible: false, color: Color(0x99000000))),
          Positioned.fill(
            child: Center(
              child: Material(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
                elevation: 6,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(32, 28, 32, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const ScanLoader(size: 104),
                      const SizedBox(height: 18),
                      Text(busy.message, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      if (busy.onCancel != null)
                        TextButton(onPressed: ref.read(busyProvider.notifier).cancel, child: const Text(AppStrings.cancel)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
