import 'package:injectable/injectable.dart';

import '../alarm/ai_fill/alarm_form_tools.dart';
import '../chat/tool/event_form_tools.dart';
import '../chat/tool/todo_form_tools.dart';
import '../diary/ai_fill/diary_form_tools.dart';
import 'ai_fill_form.dart';

/// "AI로 채우기" 폼 등록 목록(도메인). 기능을 붙이면 생성자 인자와 [all] 에 한 줄씩 넣는다 — 화면 쪽은
/// `aiFillOpeners`.
///
/// 순서가 물어보기 요청의 도구 · 시스템 줄 순서다. 캐시 접두부를 흔들지 않게 **뒤에 붙인다.**
@lazySingleton
class AiFillForms {
  AiFillForms(
    EventFormTools event,
    TodoFormTools todo,
    AlarmFormTools alarm,
    DiaryFormTools diary,
  ) : all = [event, todo, alarm, diary];

  /// 테스트 · 직접 조립용.
  const AiFillForms.of(this.all);

  final List<AiFillForm> all;

  /// 이름이 [name] 인 폼. 없으면 null.
  AiFillForm? byName(String name) {
    for (final f in all) {
      if (f.name == name) return f;
    }
    return null;
  }
}
