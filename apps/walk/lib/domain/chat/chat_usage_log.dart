import 'package:freezed_annotation/freezed_annotation.dart';

import 'chat_vendor.dart';

part 'chat_usage_log.freezed.dart';

/// 사용량이 생긴 쓰임. 기록 기획의 위키 정리는 wikiDistill(키 기획 §9 의 `wiki` 를 이 이름으로 맞춤).
enum ChatUsagePurpose {
  chat,
  wikiDistill,
  diaryDraft,
  chatSuggest,

  /// 일기 저장 시 스토리 고르기(2026-11-19).
  storyClassify,

  /// 물어보기의 그림 만들기 도구(generate_image, 2026-11-21). 그림 한 장이 한 행.
  imageGenerate,

  /// 대화 자동 기억 — 대화를 떠날 때 위키에 반영하는 정리 요청(2026-11-21).
  autoMemory,

  /// 할 일 AI 정리(2026-12-06). 더 쓰지 않는다 — 할 일은 [aiFill] 로 옮겼다. 저장값이 순번이라 남긴다.
  todoParse,

  /// 작성 화면 안 "AI로 채우기"(2026-12-06, 기능 무관 — `AiFiller`).
  aiFill,

  /// 일기 자동 기억 — 하루 한 번 새 일기를 위키에 반영하는 정리 요청(2026-12-16, `DiaryMemorizer`).
  diaryMemory,

  /// '내 취향' 프로필 — 일주일에 한 번 고쳐 쓰는 요청(2026-12-16, `TasteProfiler`).
  tasteProfile,

  /// 사진 번역(2026-12-18, `Translator`). 저장값이 순번이라 늘 맨 끝에 더한다.
  translate,

  /// 하루 되짚기 — 질문 만들기 · 초안(2026-12-19, `DayRecapper`). 저장값이 순번이라 늘 맨 끝에 더한다.
  dayRecap,

  /// 주간 · 월간 돌아보기 글(2026-12-19, `ReviewWriter`).
  periodReview,

  /// 성향 배우기 — 대화를 떠날 때 "AI가 아는 나"에 반영하는 요청(2026-12-19).
  personaLearn,

  /// "AI가 아는 나" 글에서 가져오기 — 링크 · 붙여 넣은 글에서 성향 후보를 뽑는 요청(2026-12-19).
  personaImport,

  /// 말로 한 글 바로잡기(2026-12-27, `SpeechRestorer`). 저장값이 순번이라 늘 맨 끝에 더한다.
  speechRestore,
}

/// 요청(도구 라운드) 하나의 토큰 사용량. 질문 · 답 글 · 대화 id 는 담지 않는다.
@freezed
class ChatUsageRecord with _$ChatUsageRecord {
  @override
  final DateTime at;

  /// 한 질문의 라운드를 묶는 무작위 값.
  @override
  final String questionKey;
  @override
  final ChatVendor vendor;
  @override
  final String model;
  @override
  final bool fastMode;
  @override
  final ChatUsagePurpose purpose;

  /// 질문 안에서 1부터.
  @override
  final int round;

  /// 임시 대화 여부.
  @override
  final bool temporary;
  @override
  final int inputTokens;
  @override
  final int outputTokens;
  @override
  final int cacheReadTokens;
  @override
  final int cacheWriteTokens;
  @override
  final int? reasoningTokens;
  @override
  final int wikiIndexNotes;
  @override
  final int wikiIndexChars;
  @override
  final int readWikiCalls;

  const ChatUsageRecord({
    required this.at,
    required this.questionKey,
    required this.vendor,
    required this.model,
    required this.fastMode,
    required this.purpose,
    required this.round,
    required this.temporary,
    required this.inputTokens,
    required this.outputTokens,
    required this.cacheReadTokens,
    required this.cacheWriteTokens,
    this.reasoningTokens,
    this.wikiIndexNotes = 0,
    this.wikiIndexChars = 0,
    this.readWikiCalls = 0,
  });
}

abstract interface class ChatUsageLog {
  Future<void> record(ChatUsageRecord record);
}
