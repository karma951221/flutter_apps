import 'package:core/core.dart';

import '../entity/report_reason.dart';
import '../entity/report_target.dart';

/// 신고 · 차단(safety plan "도메인"). 차단은 트레이더와 같은 `blocks` — 계정 단위다.
abstract interface class SafetyRepository {
  /// 같은 대상을 이미 신고했으면 Ok(safety 결정 3). 자기 자신 · 내 메시지는
  /// [FailureCode.reportSelfNotAllowed].
  Future<Result<void>> report(
    ReportTarget target,
    ReportReason reason, {
    String? detail,
  });

  /// 이미 차단했으면 Ok.
  Future<Result<void>> block(String userId);

  /// 차단하지 않았어도 Ok.
  Future<Result<void>> unblock(String userId);

  /// 내가 차단한 사람 id.
  Future<Result<Set<String>>> blockedUserIds();
}
