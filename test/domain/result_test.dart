import 'package:flutter_test/flutter_test.dart';
import 'package:note_scan/core/errors/failures.dart';
import 'package:note_scan/core/utils/result.dart';

void main() {
  group('Result', () {
    test('ok exposes the value', () {
      const r = Result.ok(3);
      expect(r.isOk, isTrue);
      expect(r.valueOrNull, 3);
      expect(r.failureOrNull, isNull);
    });

    test('err exposes the failure', () {
      const r = Result<int>.err(NotFoundFailure('gone'));
      expect(r.isErr, isTrue);
      expect(r.valueOrNull, isNull);
      expect(r.failureOrNull, isA<NotFoundFailure>());
    });

    test('map changes the value and keeps failures', () {
      expect(const Result.ok(2).map((v) => v * 2).valueOrNull, 4);
      expect(const Result<int>.err(StorageFailure('x')).map((v) => v * 2).failureOrNull, isA<StorageFailure>());
    });

    test('then chains and stops at the first failure', () async {
      final ok = await const Result.ok(1).then((v) async => Result.ok(v + 1));
      expect(ok.valueOrNull, 2);
      final err = await const Result<int>.err(StorageFailure('x')).then((v) async => Result.ok(v + 1));
      expect(err.isErr, isTrue);
    });

    test('guard turns exceptions into failures', () async {
      final r = await Result.guard<int>(() async => throw StateError('boom'), onError: (e) => const DatabaseFailure('db'));
      expect(r.failureOrNull, isA<DatabaseFailure>());
      final fallback = await Result.guard<int>(() async => throw StateError('boom'));
      expect(fallback.failureOrNull, isA<UnexpectedFailure>());
      final fine = await Result.guard(() async => 7);
      expect(fine.valueOrNull, 7);
    });
  });
}
