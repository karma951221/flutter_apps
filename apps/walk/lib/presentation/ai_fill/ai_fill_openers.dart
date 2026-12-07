import '../../domain/ai_fill/ai_fill_draft.dart';
import '../alarm/ai_fill/alarm_fill_opener.dart';
import '../diary/ai_fill/diary_fill_opener.dart';
import '../schedule/ai_fill/event_fill_opener.dart';
import '../schedule/ai_fill/todo_fill_opener.dart';
import 'ai_fill_opener.dart';

/// "AI로 채우기" opener 등록 목록(화면). 기능을 붙이면 한 줄 넣는다 — 도메인 쪽은 `AiFillForms`.
const List<AiFillOpener> aiFillOpeners = [
  EventFillOpener(),
  TodoFillOpener(),
  AlarmFillOpener(),
  DiaryFillOpener(),
];

/// [draft] 의 opener. 등록되지 않았으면 null — 칩은 누를 수 없게 그린다.
AiFillOpener? aiFillOpenerOf(
  AiFillDraft draft, {
  List<AiFillOpener> openers = aiFillOpeners,
}) {
  for (final o in openers) {
    if (o.accepts(draft)) return o;
  }
  return null;
}
