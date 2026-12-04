/// Lets the user stop a long job. The job checks [isCancelled] between steps.
class CancelToken {
  bool _cancelled = false;

  bool get isCancelled => _cancelled;

  void cancel() => _cancelled = true;
}
