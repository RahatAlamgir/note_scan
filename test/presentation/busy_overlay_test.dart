import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:note_scan/core/app_strings.dart';
import 'package:note_scan/presentation/core/busy_controller.dart';
import 'package:note_scan/presentation/core/busy_overlay.dart';
import 'package:note_scan/presentation/core/scan_loader.dart';

void main() {
  testWidgets('busy box blocks the screen underneath and Cancel stops the job', (tester) async {
    var taps = 0;
    var cancelled = false;
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          builder: (context, child) => BusyOverlay(child: child!),
          home: Scaffold(body: Center(child: TextButton(onPressed: () => taps++, child: const Text('Under')))),
        ),
      ),
    );
    await tester.tap(find.text('Under'));
    expect(taps, 1);

    container.read(busyProvider.notifier).show('Opening file...', onCancel: () => cancelled = true);
    await tester.pump();
    expect(find.text('Opening file...'), findsOneWidget);
    expect(find.byType(ScanLoader), findsOneWidget);
    await tester.tap(find.text('Under'), warnIfMissed: false);
    expect(taps, 1, reason: 'the screen below must not react');

    await tester.tap(find.text(AppStrings.cancel));
    await tester.pump();
    expect(cancelled, isTrue);
    expect(find.text('Opening file...'), findsNothing);
  });
}
