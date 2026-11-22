import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../entity/report_reason.dart';
import '../entity/report_target.dart';
import '../policy/report_policy.dart';
import '../repository/safety_repository.dart';

/// M5 safety facade(아키텍처 규칙 ③). 내보내기는 `GroupUseCase.kick`.
abstract interface class SafetyUseCase {
  Future<Result<void>> report(
    ReportTarget target,
    ReportReason reason, {
    String? detail,
  });

  Future<Result<void>> block(String userId);

  Future<Result<void>> unblock(String userId);

  Future<Result<Set<String>>> blockedUserIds();
}

@LazySingleton(as: SafetyUseCase)
class DefaultSafetyUseCase implements SafetyUseCase {
  DefaultSafetyUseCase(this._safety);

  final SafetyRepository _safety;

  /// 상세를 [ReportPolicy] 로 다듬은 뒤 보낸다. 규칙에 어긋나면 서버에 묻지 않는다.
  @override
  Future<Result<void>> report(
    ReportTarget target,
    ReportReason reason, {
    String? detail,
  }) async => switch (ReportPolicy.normalizeDetail(reason, detail)) {
    Ok(:final value) => await _safety.report(target, reason, detail: value),
    Err(:final failure) => Err(failure),
  };

  @override
  Future<Result<void>> block(String userId) => _safety.block(userId);

  @override
  Future<Result<void>> unblock(String userId) => _safety.unblock(userId);

  @override
  Future<Result<Set<String>>> blockedUserIds() => _safety.blockedUserIds();
}
