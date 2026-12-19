import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/chat/entity/chat_usage_summary.dart';
import '../../../domain/chat/usage_cost/chat_cost_dashboard.dart';
import '../../../domain/chat/usage_cost/chat_usage_period.dart';

part 'chat_usage_state.freezed.dart';

/// 비용 화면 — 고른 단위의 막대들과 고른 막대.
@freezed
class ChatUsageState with _$ChatUsageState {
  @override
  final ChatUsagePeriod period;

  /// 오래된 것부터. 마지막이 이번 기간. 읽기 전 · 실패면 비어 있다.
  @override
  final List<ChatCostBucket> buckets;

  /// 고른 막대 번호. 단위를 바꾸거나 다시 읽으면 이번 기간(마지막).
  @override
  final int selected;

  /// 고른 막대 기간의 위키 숫자.
  @override
  final ChatUsageWikiStats wiki;
  @override
  final bool loading;

  /// 읽기 실패.
  @override
  final bool failed;

  const ChatUsageState({
    this.period = ChatUsagePeriod.month,
    this.buckets = const [],
    this.selected = 0,
    this.wiki = ChatUsageWikiStats.empty,
    this.loading = true,
    this.failed = false,
  });

  ChatCostBucket? get selectedBucket =>
      selected >= 0 && selected < buckets.length ? buckets[selected] : null;

  /// 이번 기간(마지막 막대).
  ChatCostBucket? get current => buckets.isEmpty ? null : buckets.last;

  /// 지난 기간(마지막 바로 앞).
  ChatCostBucket? get previous =>
      buckets.length < 2 ? null : buckets[buckets.length - 2];

  /// 그래프에 보이는 기간 중 하나라도 사용량이 있나.
  bool get hasUsage => buckets.any((b) => !b.isEmpty);
}
