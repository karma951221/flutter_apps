import 'package:freezed_annotation/freezed_annotation.dart';

import '../chat_usage_log.dart';
import '../chat_vendor.dart';

part 'chat_usage_summary.freezed.dart';

/// 로컬 날짜 하루 × 벤더 × 모델 × 쓰임 × 빠른 출력 한 묶음의 합계. 비용 화면의 재료다.
/// 비용은 여기 담지 않는다 — 단가표(`ModelPriceTable`)가 도메인에서 계산한다.
@freezed
class ChatUsageDailyRow with _$ChatUsageDailyRow {
  /// 그날 로컬 자정.
  @override
  final DateTime date;
  @override
  final ChatVendor vendor;
  @override
  final String model;
  @override
  final ChatUsagePurpose purpose;
  @override
  final bool fastMode;

  /// 요청(도구 라운드 · 그림 한 장) 수 = 행 수.
  @override
  final int requests;

  /// 벤더가 보고한 그대로. Anthropic 은 캐시를 뺀 값, OpenAI 는 캐시 읽기를 포함한 값.
  @override
  final int inputTokens;

  /// 벤더가 보고한 그대로. 두 벤더 모두 생각(reasoning) 토큰을 포함한다.
  @override
  final int outputTokens;
  @override
  final int cacheReadTokens;
  @override
  final int cacheWriteTokens;

  const ChatUsageDailyRow({
    required this.date,
    required this.vendor,
    required this.model,
    required this.purpose,
    required this.fastMode,
    required this.requests,
    required this.inputTokens,
    required this.outputTokens,
    required this.cacheReadTokens,
    required this.cacheWriteTokens,
  });

  /// 화면에 보일 입력 토큰 — 캐시 읽기 · 쓰기를 포함한 모든 입력. 벤더마다 보고 방식이 달라 맞춘다.
  int get totalInputTokens => switch (vendor) {
    ChatVendor.anthropic => inputTokens + cacheReadTokens + cacheWriteTokens,
    ChatVendor.openai => inputTokens,
  };
}

/// 기간의 위키 숫자 — purpose == chat · temporary == false 질문 기준.
/// 색인 수 · 글자 수는 질문의 1라운드 값, read_wiki 는 그 질문 라운드 합이 1 이상이면 센다.
@freezed
class ChatUsageWikiStats with _$ChatUsageWikiStats {
  @override
  final int questions;

  /// 질문당 평균 색인 메모 수. 질문이 없으면 0.
  @override
  final double avgIndexNotes;

  /// 질문당 평균 색인 글자 수. 질문이 없으면 0.
  @override
  final double avgIndexChars;

  /// read_wiki 를 한 번이라도 부른 질문 수.
  @override
  final int questionsWithReadWiki;

  const ChatUsageWikiStats({
    required this.questions,
    required this.avgIndexNotes,
    required this.avgIndexChars,
    required this.questionsWithReadWiki,
  });

  static const empty = ChatUsageWikiStats(
    questions: 0,
    avgIndexNotes: 0,
    avgIndexChars: 0,
    questionsWithReadWiki: 0,
  );
}
