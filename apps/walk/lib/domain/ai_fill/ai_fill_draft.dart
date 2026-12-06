/// "AI로 채우기"가 채운 초안 하나 — 작성 화면을 여는 값. 저장은 사람이 화면에서 누른다.
///
/// 기능이 이것을 구현한 값 객체(Freezed)를 만든다. [formName] 으로 어느 폼([AiFillForm.name])의 것인지 알고,
/// 화면은 그 이름으로 opener 를 찾는다. 대화 기록에 남기지 않는다. **toString 에 내용(제목 · 메모)을 찍지
/// 않는다.** 붙이는 방법은 `apps/walk/docs/features/ai-fill/README.md`.
abstract interface class AiFillDraft {
  /// 이 초안을 만든 폼의 도구 이름(`fill_<기능>_form`).
  String get formName;
}
