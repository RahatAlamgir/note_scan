import '../errors/failures.dart';

/// Outcome of an operation: either a value ([Ok]) or a [Failure] ([Err]).
/// Use cases and repositories return this instead of throwing.
sealed class Result<T> {
  const Result();

  /// Success with [value].
  const factory Result.ok(T value) = Ok<T>;

  /// Failure with [failure].
  const factory Result.err(Failure failure) = Err<T>;

  bool get isOk => this is Ok<T>;
  bool get isErr => this is Err<T>;

  /// The value, or null when this is a failure.
  T? get valueOrNull => switch (this) {
        Ok<T>(:final value) => value,
        Err<T>() => null,
      };

  /// The failure, or null when this is a success.
  Failure? get failureOrNull => switch (this) {
        Ok<T>() => null,
        Err<T>(:final failure) => failure,
      };

  /// Handles both cases and returns one value.
  R when<R>({required R Function(T value) ok, required R Function(Failure failure) err}) => switch (this) {
        Ok<T>(:final value) => ok(value),
        Err<T>(:final failure) => err(failure),
      };

  /// Transforms the value of a success; a failure passes through.
  Result<R> map<R>(R Function(T value) transform) => switch (this) {
        Ok<T>(:final value) => Result.ok(transform(value)),
        Err<T>(:final failure) => Result.err(failure),
      };

  /// Chains another operation that can fail.
  Future<Result<R>> then<R>(Future<Result<R>> Function(T value) next) async => switch (this) {
        Ok<T>(:final value) => await next(value),
        Err<T>(:final failure) => Result.err(failure),
      };

  /// Runs [action]; any exception becomes a failure built by [onError].
  static Future<Result<T>> guard<T>(
    Future<T> Function() action, {
    Failure Function(Object error)? onError,
  }) async {
    try {
      return Result.ok(await action());
    } on Object catch (e) {
      return Result.err(onError?.call(e) ?? UnexpectedFailure('Something went wrong.', cause: e));
    }
  }
}

/// Successful [Result].
final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;
}

/// Failed [Result].
final class Err<T> extends Result<T> {
  const Err(this.failure);

  final Failure failure;
}
