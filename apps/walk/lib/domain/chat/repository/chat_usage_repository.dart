import '../entity/chat_usage_summary.dart';

abstract interface class ChatUsageRepository {
  /// [from] 이상 [to] 미만 행을 로컬 날짜 × 벤더 × 모델 × 쓰임 × 빠른 출력으로 묶은 합계.
  /// 날짜는 기기 시간대의 달력 날짜다(자정 기준). 순서는 정하지 않는다.
  Future<List<ChatUsageDailyRow>> daily(DateTime from, DateTime to);

  /// [from] 이상 [to] 미만의 위키 숫자 — purpose == chat · temporary == false 질문 기준.
  Future<ChatUsageWikiStats> wikiStats(DateTime from, DateTime to);

  /// at < [cutoff] 행을 지운다. 지운 수.
  Future<int> deleteOlderThan(DateTime cutoff);

  Future<void> deleteAll();
}
