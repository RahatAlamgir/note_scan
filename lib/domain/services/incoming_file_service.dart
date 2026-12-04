/// Files that other apps hand to NoteScan ("Open with", "Share to").
abstract interface class IncomingFileService {
  /// The file the app was started with, or null. Call once at start-up.
  Future<String?> takeInitial();

  /// Files that arrive while the app is already running.
  Stream<String> get opened;
}
