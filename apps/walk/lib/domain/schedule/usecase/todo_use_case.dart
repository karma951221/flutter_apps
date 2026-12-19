import 'package:characters/characters.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../entity/todo_item.dart';
import '../entity/wall_clock.dart';
import '../repository/todo_repository.dart';

/// 할 일 화면의 묶음. 이 순서로 그린다.
enum TodoGroup { overdue, today, upcoming, someday, done }

/// [today](자정) 기준으로 묶는다. 빈 묶음도 키는 있다.
///
/// 지난 마감 · 앞으로는 (마감, 순서), 오늘 · 날짜 없음은 순서, 완료는 끝낸 시각 최근 순.
Map<TodoGroup, List<TodoItem>> groupTodos(List<TodoItem> all, DateTime today) {
  final day = dayNumber(today);
  final groups = {for (final g in TodoGroup.values) g: <TodoItem>[]};
  for (final t in all) {
    final group = switch (t) {
      TodoItem(done: true) => TodoGroup.done,
      TodoItem(:final due?) when dayNumber(due) < day => TodoGroup.overdue,
      TodoItem(:final due?) when dayNumber(due) == day => TodoGroup.today,
      TodoItem(due: _?) => TodoGroup.upcoming,
      _ => TodoGroup.someday,
    };
    groups[group]!.add(t);
  }
  int bySort(TodoItem a, TodoItem b) => a.sort.compareTo(b.sort);
  int byDue(TodoItem a, TodoItem b) {
    final d = dayNumber(a.due!).compareTo(dayNumber(b.due!));
    return d != 0 ? d : bySort(a, b);
  }

  groups[TodoGroup.overdue]!.sort(byDue);
  groups[TodoGroup.upcoming]!.sort(byDue);
  groups[TodoGroup.today]!.sort(bySort);
  groups[TodoGroup.someday]!.sort(bySort);
  groups[TodoGroup.done]!.sort((a, b) {
    final d = b.doneAt!.compareTo(a.doneAt!);
    return d != 0 ? d : b.updatedAt.compareTo(a.updatedAt);
  });
  return groups;
}

/// 할 일을 넣고 고친다(스펙 2026-12-06 §7).
@lazySingleton
class TodoUseCase {
  TodoUseCase(this._repo, this._ids, this._clock);

  final TodoRepository _repo;
  final IdGenerator _ids;
  final Clock _clock;

  Stream<void> get changes => _repo.changes;

  Future<List<TodoItem>> todos() => _repo.todos();

  /// 제목을 다듬어(앞뒤 공백 · 글자 제한) 빈 것은 버리고 목록 끝에 붙인다. 넣은 수.
  Future<int> addDrafts(List<TodoDraft> drafts) async {
    final now = _clock.now();
    var sort = await _nextSort();
    final items = <TodoItem>[];
    for (final d in drafts) {
      final title = clipTodoText(d.title.trim(), kTodoTitleMax);
      if (title.isEmpty) continue;
      items.add(
        TodoItem(
          id: _ids.newId(),
          title: title,
          note: clipTodoText(d.note.trim(), kTodoNoteMax),
          due: d.due == null ? null : dayOf(d.due!),
          doneAt: null,
          sort: sort++,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    await _repo.saveAll(items);
    return items.length;
  }

  /// 적은 한 줄을 그대로 한 항목으로 — [kTodoTitleMax] 를 넘으면 나머지는 메모로. [due] 는 마감(달력에서 고른 날).
  Future<int> addText(String text, {DateTime? due}) {
    final chars = text.trim().characters;
    return addDrafts([
      TodoDraft(
        title: chars.take(kTodoTitleMax).toString(),
        note: chars.skip(kTodoTitleMax).toString(),
        due: due,
      ),
    ]);
  }

  /// 제목 · 메모 · 마감을 고친다. 제목이 비면 저장하지 않는다.
  Future<void> update(TodoItem t) async {
    final title = clipTodoText(t.title.trim(), kTodoTitleMax);
    if (title.isEmpty) return;
    await _repo.save(
      t.copyWith(
        title: title,
        note: clipTodoText(t.note.trim(), kTodoNoteMax),
        due: t.due == null ? null : dayOf(t.due!),
        updatedAt: _clock.now(),
      ),
    );
  }

  /// 끝냈다/되살렸다. 되살리면 목록 끝으로.
  Future<void> setDone(String id, bool done) async {
    final all = await _repo.todos();
    final t = all.where((t) => t.id == id).firstOrNull;
    if (t == null || t.done == done) return;
    final now = _clock.now();
    await _repo.save(
      t.copyWith(
        doneAt: done ? now : null,
        sort: done ? t.sort : _maxSort(all) + 1,
        updatedAt: now,
      ),
    );
  }

  /// 지운 것을 돌려준다(되돌리기용). 없으면 null.
  Future<TodoItem?> delete(String id) async {
    final t = (await _repo.todos()).where((t) => t.id == id).firstOrNull;
    if (t == null) return null;
    await _repo.delete(id);
    return t;
  }

  /// [delete] 로 지운 것을 그대로 다시 넣는다.
  Future<void> restore(TodoItem t) => _repo.save(t);

  /// [ids] 순서로 그 항목들의 순서값을 다시 매긴다 — 그 항목들이 가졌던 값들을 작은 것부터 나눠 준다.
  /// 다른 항목(다른 묶음)은 그대로라 묶음 사이 순서가 흔들리지 않는다.
  Future<void> reorder(List<String> ids) async {
    final byId = {for (final t in await _repo.todos()) t.id: t};
    final items = [for (final id in ids) ?byId[id]];
    final sorts = [for (final t in items) t.sort]..sort();
    final changed = <TodoItem>[];
    for (var i = 0; i < items.length; i++) {
      if (items[i].sort != sorts[i]) {
        changed.add(items[i].copyWith(sort: sorts[i]));
      }
    }
    await _repo.saveAll(changed);
  }

  /// 끝낸 할 일을 모두 지운다. 지운 수.
  Future<int> clearDone() => _repo.deleteDone();

  Future<int> _nextSort() async => _maxSort(await _repo.todos()) + 1;

  static int _maxSort(List<TodoItem> all) =>
      all.isEmpty ? -1 : all.map((t) => t.sort).reduce((a, b) => a > b ? a : b);
}

/// [s] 를 [max] 글자(문자 단위 — 이모지를 쪼개지 않는다)로 자른다.
String clipTodoText(String s, int max) {
  final chars = s.characters;
  return chars.length <= max ? s : chars.take(max).toString();
}
