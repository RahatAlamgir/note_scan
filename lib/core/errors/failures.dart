/// Base type of every expected error. The UI shows [message]; it never sees
/// raw exceptions from plugins or the database.
sealed class Failure {
  const Failure(this.message, {this.cause});

  /// Short, user-friendly text.
  final String message;

  /// Original exception, kept for logging only.
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message';
}

/// Reading or writing a file failed (disk full, file missing, ...).
final class StorageFailure extends Failure {
  const StorageFailure(super.message, {super.cause});
}

/// The local database failed.
final class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message, {super.cause});
}

/// A permission was refused. [permanent] means "denied forever": the user
/// must open the system settings to allow it.
final class PermissionFailure extends Failure {
  const PermissionFailure(super.message, {this.permanent = false, super.cause});

  final bool permanent;
}

/// The document scanner or picker failed.
final class ScanFailure extends Failure {
  const ScanFailure(super.message, {super.cause});
}

/// Decoding, editing or encoding an image failed.
final class ImageFailure extends Failure {
  const ImageFailure(super.message, {super.cause});
}

/// Creating or reading a PDF failed.
final class PdfFailure extends Failure {
  const PdfFailure(super.message, {super.cause});
}

/// Reading or drawing a Word file failed.
final class DocxFailure extends Failure {
  const DocxFailure(super.message, {super.cause});
}

/// A PowerPoint file could not be read or drawn.
final class PptxFailure extends Failure {
  const PptxFailure(super.message, {super.cause});
}

/// The user stopped the job.
final class CancelledFailure extends Failure {
  const CancelledFailure() : super('Cancelled.');
}

/// The thing the user asked for does not exist (any more).
final class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message, {super.cause});
}

/// The input was not valid (for example an empty name).
final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// Anything we did not expect.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message, {super.cause});
}
