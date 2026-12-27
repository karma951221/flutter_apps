import '../chat_usage_log.dart';

/// 비용 화면의 기능 묶음. 쓰임(purpose)을 사람이 알아볼 단위로 모은다.
enum ChatUsageFeature {
  /// 물어보기 — 대화 · 추천 질문.
  chat,

  /// 일기 자동 생성 — 초안 · 스토리 고르기 · 작성 화면 AI로 채우기 · 하루 되짚기 · 돌아보기.
  diary,

  /// 자동 기억 · 위키 — 위키 정리 · 대화 자동 기억 · AI가 아는 나(성향 배우기 · 글에서 가져오기).
  memory,

  /// 그림 만들기.
  image,

  /// 사진 번역.
  translate,

  /// 그 밖(더 쓰지 않는 할 일 정리).
  other;

  static ChatUsageFeature of(ChatUsagePurpose purpose) => switch (purpose) {
    ChatUsagePurpose.chat ||
    ChatUsagePurpose.chatSuggest ||
    ChatUsagePurpose.speechRestore => chat,
    ChatUsagePurpose.diaryDraft ||
    ChatUsagePurpose.storyClassify ||
    ChatUsagePurpose.aiFill ||
    ChatUsagePurpose.dayRecap ||
    ChatUsagePurpose.periodReview => diary,
    ChatUsagePurpose.wikiDistill ||
    ChatUsagePurpose.autoMemory ||
    ChatUsagePurpose.diaryMemory ||
    ChatUsagePurpose.tasteProfile ||
    ChatUsagePurpose.personaLearn ||
    ChatUsagePurpose.personaImport => memory,
    ChatUsagePurpose.imageGenerate => image,
    ChatUsagePurpose.translate => translate,
    ChatUsagePurpose.todoParse => other,
  };
}
