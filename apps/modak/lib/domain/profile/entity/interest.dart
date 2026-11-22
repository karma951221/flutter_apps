import 'package:freezed_annotation/freezed_annotation.dart';

part 'interest.freezed.dart';

/// 관심사 — `modak_interests` 의 한 행(seed, 읽기 전용). [label] 은 서버가 준 한국어다.
@freezed
class Interest with _$Interest {
  @override
  final String slug;
  @override
  final String label;

  const Interest({required this.slug, required this.label});
}
