import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A job that blocks the screen while it runs.
class BusyState {
  const BusyState(this.message, this.onCancel);

  final String message;

  /// Called when the user taps Cancel (null = cannot be cancelled).
  final void Function()? onCancel;
}

/// Shows / hides the full-screen "please wait" box (see `BusyOverlay`).
class BusyController extends Notifier<BusyState?> {
  @override
  BusyState? build() => null;

  void show(String message, {void Function()? onCancel}) => state = BusyState(message, onCancel);

  void hide() => state = null;

  /// Stops the job and hides the box.
  void cancel() {
    state?.onCancel?.call();
    state = null;
  }
}

final busyProvider = NotifierProvider<BusyController, BusyState?>(BusyController.new);
