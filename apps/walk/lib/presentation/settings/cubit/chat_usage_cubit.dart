import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/chat/entity/chat_usage_summary.dart';
import '../../../domain/chat/repository/chat_usage_repository.dart';
import '../../../domain/chat/usage_cost/chat_cost_dashboard.dart';
import '../../../domain/chat/usage_cost/chat_usage_period.dart';
import '../../../domain/chat/usage_cost/model_price_table.dart';
import 'chat_usage_state.dart';

/// 추정 비용 화면. 세 단위(일 30 · 주 12 · 월 13)를 모두 덮는 하루 묶음을 한 번 읽어 두고,
/// 단위를 바꾸면 다시 읽지 않고 막대만 새로 묶는다. 위키 숫자만 고른 막대마다 읽는다.
class ChatUsageCubit extends Cubit<ChatUsageState> {
  ChatUsageCubit(this._usage, this._clock, {ModelPriceTable? prices})
    : prices = prices ?? ModelPriceTable.standard,
      super(const ChatUsageState());

  final ChatUsageRepository _usage;
  final Clock _clock;
  final ModelPriceTable prices;

  List<ChatUsageDailyRow> _rows = const [];

  /// 위키 읽기 순번 — 늦게 끝난 옛 읽기가 새 선택을 덮지 않게.
  int _wikiRead = 0;

  /// 하루 묶음을 다시 읽는다. 실패하면 막대를 비우고 failed.
  Future<void> load() async {
    emit(state.copyWith(loading: true));
    final now = _clock.now();
    try {
      final rows = await _usage.daily(
        ChatUsagePeriod.earliestStart(now),
        ChatUsagePeriod.day.shift(ChatUsagePeriod.day.startOf(now), 1),
      );
      if (isClosed) return;
      _rows = rows;
      _show(state.period, now: now);
    } on Object {
      if (isClosed) return;
      _rows = const [];
      emit(
        state.copyWith(
          buckets: const [],
          wiki: ChatUsageWikiStats.empty,
          loading: false,
          failed: true,
        ),
      );
    }
  }

  void setPeriod(ChatUsagePeriod period) {
    if (period == state.period || state.loading) return;
    _show(period, now: _clock.now());
  }

  /// [index] 번 막대를 고른다.
  void select(int index) {
    if (index == state.selected || index < 0) return;
    if (index >= state.buckets.length) return;
    emit(state.copyWith(selected: index, wiki: ChatUsageWikiStats.empty));
    _readWiki();
  }

  void _show(ChatUsagePeriod period, {required DateTime now}) {
    final buckets = buildCostBuckets(
      period: period,
      now: now,
      rows: _rows,
      table: prices,
    );
    emit(
      ChatUsageState(
        period: period,
        buckets: buckets,
        selected: buckets.length - 1,
        loading: false,
      ),
    );
    _readWiki();
  }

  Future<void> _readWiki() async {
    final bucket = state.selectedBucket;
    if (bucket == null) return;
    final read = ++_wikiRead;
    try {
      final wiki = await _usage.wikiStats(bucket.start, bucket.end);
      if (isClosed || read != _wikiRead) return;
      emit(state.copyWith(wiki: wiki));
    } on Object {
      // 위키 숫자는 덤이다 — 못 읽으면 절을 숨긴 채 둔다.
    }
  }

  /// 사용량 기록을 모두 지우고 다시 읽는다. 지우기 실패는 호출한 쪽으로 던진다.
  Future<void> clear() async {
    await _usage.deleteAll();
    await load();
  }
}
