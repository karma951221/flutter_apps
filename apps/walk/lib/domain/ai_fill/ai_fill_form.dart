import 'dart:convert';

import 'package:freezed_annotation/freezed_annotation.dart';

import '../chat/chat_model.dart';
import '../chat/tool/tool_input.dart';
import '../chat/tool/tool_result.dart';
import '../chat/tool/tool_summary.dart';
import 'ai_fill_draft.dart';

part 'ai_fill_form.freezed.dart';

/// [AiFillForm.fill] 의 결과.
@Freezed(toStringOverride: false)
sealed class AiFillOutcome<D extends AiFillDraft> with _$AiFillOutcome<D> {
  const AiFillOutcome._();

  /// 채웠다. [echo] 는 모델에 돌려줄 요약(제목 · 날짜처럼 모델이 다음 말에 쓸 것만) — `status` · `hint` 는
  /// 기반이 붙인다.
  const factory AiFillOutcome.filled(D draft, Map<String, Object?> echo) =
      AiFillFilled<D>;

  /// 값이 틀렸다 — 모델에 `{"error": code}` 로 돌려준다(모델이 고쳐 다시 부른다).
  const factory AiFillOutcome.rejected(String code) = AiFillRejected<D>;

  /// 내용은 찍지 않는다.
  @override
  String toString() => switch (this) {
    AiFillFilled() => 'AiFillOutcome.filled',
    AiFillRejected(:final code) => 'AiFillOutcome.rejected($code)',
  };
}

/// 기능 하나의 "AI로 채우기" 계약(도메인). 모델은 정해진 값만 주고, 검증 · 계산은 [fill] 이 한다.
///
/// 물어보기(도구 호출)와 작성 화면 안 진입(`AiFiller`)이 **같은 [spec] · 같은 [fill]** 을 쓴다. 저장하지
/// 않는다 — 초안만 만든다. 사용자 기록을 보내지 않으므로 [내 기록 참고]와 상관없이, 임시 대화에도 싣는다.
///
/// 만들면 `AiFillForms` 와 화면 쪽 `aiFillOpeners` 에 한 줄씩 등록한다.
abstract class AiFillForm<D extends AiFillDraft> {
  const AiFillForm();

  /// 도구 이름. `fill_<기능>_form` 꼴이어야 진행 줄이 '작성 화면 채우는 중' 으로 맞춘다.
  String get name;

  /// 도구 스펙. [ToolSpec.name] 은 [name] 과 같다.
  ToolSpec get spec;

  /// 물어보기 시스템 프롬프트에 넣는 한 줄 — 언제 이 도구를 부르나. 도구가 실린 질문에만 들어간다.
  String get chatRule;

  /// 채운 뒤 모델에 돌려주는 안내.
  String get hint =>
      '작성 화면을 이 값으로 채웠다. 아직 저장되지 않았다 — 사용자가 화면에서 확인하고 저장한다. '
      '저장했다고 말하지 말고, 채운 내용을 짧게 알린다.';

  /// 모델이 준 [input] 을 검증 · 계산해 초안으로. 틀리면 [AiFillOutcome.rejected]. 던져도 된다 —
  /// [run] 이 `tool_failed` 로 바꾼다.
  Future<AiFillOutcome<D>> fill(Map<String, Object?> input);

  /// 물어보기 도구 실행. 성공이면 `{"status":"form_ready", ...echo, "hint"}` 와 [ToolResult.fill].
  Future<ToolResult> run(Map<String, Object?> input) async {
    final AiFillOutcome<D> outcome;
    try {
      outcome = await fill(input);
    } catch (_) {
      return toolError('tool_failed', ChatToolKind.fillForm);
    }
    return switch (outcome) {
      AiFillRejected(:final code) => toolError(code, ChatToolKind.fillForm),
      AiFillFilled(:final draft, :final echo) => ToolResult(
        json: jsonEncode({'status': 'form_ready', ...echo, 'hint': hint}),
        summary: const ToolSummary(kind: ChatToolKind.fillForm, count: 1),
        fill: draft,
      ),
    };
  }
}
