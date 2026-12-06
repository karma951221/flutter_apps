import 'package:flutter/widgets.dart';

import '../../domain/ai_fill/ai_fill_draft.dart';

/// 기능 하나의 "AI로 채우기" 화면 쪽 계약 — 초안으로 작성 화면을 연다. 도메인 폼(`AiFillForm`)과 짝이고
/// [formName] 이 같다. 만들면 `aiFillOpeners` 에 한 줄 등록한다.
///
/// 물어보기 칩 · 답이 끝나면 저절로 열기가 이것을 쓴다. 작성 화면 안 진입(`AiFillBar`)은 이미 화면 안이라
/// 쓰지 않는다.
abstract class AiFillOpener<D extends AiFillDraft> {
  const AiFillOpener();

  /// 짝인 도메인 폼의 도구 이름.
  String get formName;

  /// 칩 아이콘 — 열 수 있을 때.
  IconData get icon;

  /// 칩 아이콘 — 저장했을 때.
  IconData get savedIcon;

  /// 칩 아이콘 — 누를 수 없을 때(저장 전).
  IconData get idleIcon => icon;

  /// 칩 라벨. [saved] 면 "저장함 — …" 류. [now] 는 "오늘 · 내일" 을 가리는 기준.
  String chipLabel(
    BuildContext context,
    D draft,
    DateTime now, {
    required bool saved,
  });

  /// [draft] 로 작성 화면을 열고, 사람이 저장했으면 true. 성공 안내(스낵바)는 여기서 띄운다.
  Future<bool> open(BuildContext context, D draft);

  /// [draft] 가 이 opener 의 것인가 — 타입까지 맞을 때만.
  bool accepts(AiFillDraft draft) => draft is D && draft.formName == formName;
}
