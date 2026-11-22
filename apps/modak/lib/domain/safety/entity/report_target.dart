import 'package:freezed_annotation/freezed_annotation.dart';

part 'report_target.freezed.dart';

/// 신고 대상(safety 결정 1) — 모닥 · 메시지 · 사람 · 불 지피기.
@freezed
sealed class ReportTarget with _$ReportTarget {
  const factory ReportTarget.group(String id) = ReportGroup;
  const factory ReportTarget.message(String id) = ReportMessage;
  const factory ReportTarget.user(String id) = ReportUser;
  const factory ReportTarget.event(String id) = ReportEvent;
}
