import 'package:injectable/injectable.dart';

import '../alarm/ai_action/alarm_actions.dart';
import '../diary/ai_action/diary_actions.dart';
import '../feed/ai_action/feed_actions.dart';
import '../schedule/ai_action/event_actions.dart';
import '../schedule/ai_action/todo_actions.dart';
import '../walk/ai_action/walk_actions.dart';
import 'ai_action.dart';
import 'app_actions.dart';

/// AI 모드 도구 등록 목록. 기능을 붙이면 생성자 인자와 [groups] **끝에** 한 줄 — 순서가 요청의 도구 ·
/// 시스템 줄 순서라 캐시 접두부를 흔들지 않게 뒤에 붙인다.
@lazySingleton
class AiActions {
  AiActions(
    EventActions events,
    TodoActions todos,
    AlarmActions alarms,
    DiaryActions diary,
    WalkActions walk,
    FeedActions feed,
    AppActions app,
  ) : groups = [events, todos, alarms, diary, walk, feed, app];

  /// 테스트 · 직접 조립용.
  const AiActions.of(this.groups);

  final List<AiActionGroup> groups;

  List<AiAction> get all => [for (final g in groups) ...g.actions];

  /// 시스템 프롬프트에 넣는 묶음별 규칙.
  String get rules => groups.map((g) => g.rule).join('\n');

  /// 이름이 [name] 인 도구. 없으면 null.
  AiAction? byName(String name) {
    for (final g in groups) {
      for (final a in g.actions) {
        if (a.name == name) return a;
      }
    }
    return null;
  }
}
