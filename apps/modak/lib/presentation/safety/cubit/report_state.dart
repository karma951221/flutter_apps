import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/safety/entity/report_reason.dart';

part 'report_state.freezed.dart';

enum ReportStatus { editing, submitting, sent }

/// 신고 시트 — 고른 사유 · 보내기 상태 · 실패(상세 칸 오류 또는 서버 실패).
@freezed
class ReportState with _$ReportState {
  @override
  final ReportReason? reason;
  @override
  final ReportStatus status;
  @override
  final Failure? failure;

  const ReportState({
    this.reason,
    this.status = ReportStatus.editing,
    this.failure,
  });

  bool get canSubmit => reason != null && status == ReportStatus.editing;
}
