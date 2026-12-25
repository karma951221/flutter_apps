import 'dart:async';

import 'package:core/core.dart';

/// 저장소의 예외를 [Result] 로 바꾼다. [onError] 가 null 을 주면 알 수 없는 오류다.
Future<Result<T>> guardDb<T>(
  Future<T> Function() body, {
  Failure? Function(Object error)? onError,
}) async {
  try {
    return Ok(await body());
  } catch (error) {
    return Err(
      onError?.call(error) ?? Failure.unknown(message: error.toString()),
    );
  }
}

/// 오류를 예외로 흘리면 구독이 끊기므로 값(`Err`)으로 바꿔 흘린다.
extension DbResultStream<T> on Stream<T> {
  Stream<Result<R>> toResults<R>(R Function(T value) convert) => transform(
    StreamTransformer.fromHandlers(
      handleData: (value, sink) {
        try {
          sink.add(Ok(convert(value)));
        } catch (error) {
          sink.add(Err(Failure.unknown(message: error.toString())));
        }
      },
      handleError: (error, _, sink) =>
          sink.add(Err(Failure.unknown(message: error.toString()))),
    ),
  );
}

/// 실제 앱의 DB 는 다른 isolate 에 있어 예외가 감싸여 온다. 형 대신 SQLite 문구로 가린다.
bool isUniqueViolation(Object error, String column) =>
    error.toString().contains('UNIQUE constraint failed: $column');

bool isForeignKeyViolation(Object error) =>
    error.toString().contains('FOREIGN KEY constraint failed');
