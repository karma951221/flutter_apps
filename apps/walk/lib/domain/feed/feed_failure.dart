import 'package:freezed_annotation/freezed_annotation.dart';

part 'feed_failure.freezed.dart';

/// 피드 읽기 · 쓰기 실패. 저장소가 던진다.
@freezed
sealed class FeedFailure with _$FeedFailure implements Exception {
  /// 접속 주소나 키가 빌드에 없다.
  const factory FeedFailure.notConfigured() = FeedNotConfigured;

  /// 서버에 닿지 못했다(꺼짐 · 네트워크 · 시간 초과).
  const factory FeedFailure.unreachable() = FeedUnreachable;

  /// 서버가 4xx · 5xx 로 답했다.
  const factory FeedFailure.server(int status) = FeedServerError;
}
