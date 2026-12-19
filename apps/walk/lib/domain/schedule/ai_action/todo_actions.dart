import 'package:injectable/injectable.dart';

import '../../ai_action/ai_action.dart';
import '../../ai_fill/ai_fill_form.dart';
import '../../chat/chat_model.dart';
import '../../chat/tool/todo_form_tools.dart';
import '../../chat/tool/tool_input.dart';
import '../entity/todo_item.dart';
import '../usecase/todo_use_case.dart';

/// 할 일 AI 모드 도구 — 읽기 · 넣기 · 고치기(끝냄 포함) · 지우기(스펙 2026-12-18 §4).
///
/// 넣기는 "AI로 채우기"(`fill_todo_form`)와 같은 검증([TodoFormTools.fill])을 거쳐 바로 넣는다.
/// 지우기는 확인을 받는다.
@lazySingleton
class TodoActions extends AiActionGroup {
  TodoActions(this._todos, this._form);

  final TodoUseCase _todos;
  final TodoFormTools _form;

  @override
  String get rule =>
      '할 일: 할 일을 보거나 찾을 때는 todo_list. 해야 할 일을 말하면 todo_create 로 바로 넣는다(확인 '
      '화면을 열지 않는다). 시각이 정해진 약속은 event_create. 끝냈다 · 다시 할래 · 이름 · 마감 바꾸기는 '
      'todo_list 로 todo_id 를 찾고 todo_update, 지우기는 todo_delete(사용자가 화면에서 확인해야 '
      '지워진다).';

  @override
  late final List<AiAction> actions = [
    _TodoList(this),
    _TodoCreate(this),
    _TodoUpdate(this),
    _TodoDelete(this),
  ];

  static const listName = 'todo_list';
  static const createName = 'todo_create';
  static const updateName = 'todo_update';
  static const deleteName = 'todo_delete';

  /// 한 번에 읽는 최대 항목 수 · 확인 카드에 보이는 제목 수 · 한 번에 지우는 최대 수.
  static const maxListItems = 80;
  static const previewTitles = 5;
  static const maxDelete = 50;

  static Map<String, Object?> _echo(TodoItem t) => {
    'todo_id': t.id,
    'title': t.title,
    if (t.due != null) 'due_date': toolDay(t.due!),
    'done': t.done,
  };

  Future<TodoItem?> _byId(Object? id) async {
    if (id is! String || id.isEmpty) return null;
    for (final t in await _todos.todos()) {
      if (t.id == id) return t;
    }
    return null;
  }
}

class _TodoList extends AiAction {
  const _TodoList(this._g);

  final TodoActions _g;

  @override
  String get name => TodoActions.listName;

  @override
  bool get readOnly => true;

  @override
  ToolSpec get spec => const ToolSpec(
    name: TodoActions.listName,
    description:
        '할 일 목록을 읽는다. 기본은 끝내지 않은 것만, include_done 이 참이면 끝낸 것도. query 를 주면 '
        '제목 · 메모에서 찾는다. 결과의 todo_id 로 고치거나 지운다.',
    parameters: {
      'type': 'object',
      'properties': {
        'include_done': {'type': 'boolean', 'description': '끝낸 할 일도 읽기'},
        'query': {'type': 'string', 'description': '찾을 말. 없으면 빼기'},
      },
    },
  );

  @override
  Future<AiActionOutcome> perform(Map<String, Object?> input) async {
    final includeDone = input['include_done'] == true;
    final query = input['query'];
    final key = query is String ? query.trim().toLowerCase() : '';
    final found = [
      for (final t in await _g._todos.todos())
        if ((includeDone || !t.done) &&
            (key.isEmpty ||
                t.title.toLowerCase().contains(key) ||
                t.note.toLowerCase().contains(key)))
          t,
    ]..sort((a, b) => a.sort.compareTo(b.sort));
    return AiActionOutcome.done({
      'todos': [
        for (final t in found.take(TodoActions.maxListItems))
          TodoActions._echo(t),
      ],
      if (found.length > TodoActions.maxListItems) 'truncated': true,
    });
  }
}

class _TodoCreate extends AiAction {
  const _TodoCreate(this._g);

  final TodoActions _g;

  @override
  String get name => TodoActions.createName;

  @override
  ToolSpec get spec => ToolSpec(
    name: TodoActions.createName,
    description:
        '할 일을 바로 넣는다(사용자는 결과 카드에서 되돌릴 수 있다). 사람이 체크하기 좋은 단위로 나눈다. '
        '마감은 오늘 기준 YYYY-MM-DD, 말하지 않았으면 뺀다.',
    parameters: TodoFormTools.toolSpec.parameters,
  );

  @override
  Future<AiActionOutcome> perform(Map<String, Object?> input) async {
    final filled = await _g._form.fill(input);
    final List<TodoDraft> drafts;
    switch (filled) {
      case AiFillRejected(:final code):
        return AiActionOutcome.rejected(code);
      case AiFillFilled(:final draft):
        drafts = draft.items;
    }
    final before = {for (final t in await _g._todos.todos()) t.id};
    final added = await _g._todos.addDrafts(drafts);
    if (added == 0) return const AiActionOutcome.rejected('invalid_items');
    final created = [
      for (final t in await _g._todos.todos())
        if (!before.contains(t.id)) t,
    ]..sort((a, b) => a.sort.compareTo(b.sort));
    final first = created.firstOrNull;
    return AiActionOutcome.done(
      {
        'todos': [for (final t in created) TodoActions._echo(t)],
      },
      receipt: AiActionReceipt(
        area: AiActionArea.todo,
        verb: AiActionVerb.created,
        title: first?.title ?? drafts.first.title,
        count: added,
        when: first?.due,
        allDay: true,
        undo: () async {
          var all = true;
          for (final t in created) {
            if (await _g._todos.delete(t.id) == null) all = false;
          }
          return all;
        },
      ),
    );
  }
}

class _TodoUpdate extends AiAction {
  const _TodoUpdate(this._g);

  final TodoActions _g;

  @override
  String get name => TodoActions.updateName;

  @override
  ToolSpec get spec => const ToolSpec(
    name: TodoActions.updateName,
    description:
        '할 일 하나를 고친다 — 끝냄(done 참) · 다시 함(done 거짓) · 제목 · 마감 · 메모. 준 값만 바꾼다. '
        '바로 저장한다.',
    parameters: {
      'type': 'object',
      'properties': {
        'todo_id': {'type': 'string', 'description': 'todo_list 가 준 todo_id'},
        'done': {'type': 'boolean', 'description': '끝냈으면 참, 다시 할 일로 돌리면 거짓'},
        'title': {'type': 'string', 'description': '새 제목'},
        'due_date': {
          'type': 'string',
          'description': '새 마감 YYYY-MM-DD. 마감을 없애려면 빈 글',
        },
        'note': {'type': 'string', 'description': '새 메모(빈 글이면 지운다)'},
      },
      'required': ['todo_id'],
    },
  );

  @override
  Future<AiActionOutcome> perform(Map<String, Object?> input) async {
    final before = await _g._byId(input['todo_id']);
    if (before == null) return const AiActionOutcome.rejected('not_found');
    final doneInput = input['done'];
    if (doneInput != null && doneInput is! bool) {
      return const AiActionOutcome.rejected('invalid_done');
    }
    final dueInput = input['due_date'];
    DateTime? due = before.due;
    if (dueInput is String && dueInput.trim().isEmpty) {
      due = null;
    } else if (dueInput != null) {
      due = parseToolDate(dueInput);
      if (due == null) return const AiActionOutcome.rejected('invalid_date');
    }
    final titleInput = input['title'];
    final title = titleInput is String && titleInput.trim().isNotEmpty
        ? clipTodoText(titleInput.trim(), kTodoTitleMax)
        : before.title;
    final noteInput = input['note'];
    final note = noteInput is String
        ? clipTodoText(noteInput.trim(), kTodoNoteMax)
        : before.note;

    final contentChanged =
        title != before.title || note != before.note || due != before.due;
    final done = doneInput as bool?;
    final doneChanged = done != null && done != before.done;
    if (!contentChanged && !doneChanged) {
      return const AiActionOutcome.rejected('no_change');
    }
    if (contentChanged) {
      await _g._todos.update(
        before.copyWith(title: title, note: note, due: due),
      );
    }
    if (doneChanged) await _g._todos.setDone(before.id, done);
    final after = await _g._byId(before.id) ?? before;
    return AiActionOutcome.done(
      TodoActions._echo(after),
      receipt: AiActionReceipt(
        area: AiActionArea.todo,
        verb: doneChanged && !contentChanged
            ? (done ? AiActionVerb.completed : AiActionVerb.reopened)
            : AiActionVerb.updated,
        title: after.title,
        when: after.due,
        allDay: true,
        // 그대로 되돌린다(순서 · 끝낸 시각까지). 그사이 지워졌으면 되돌리지 않는다.
        undo: () async {
          if (await _g._byId(before.id) == null) return false;
          await _g._todos.restore(before);
          return true;
        },
      ),
    );
  }
}

class _TodoDelete extends AiAction {
  const _TodoDelete(this._g);

  final TodoActions _g;

  @override
  String get name => TodoActions.deleteName;

  @override
  ToolSpec get spec => const ToolSpec(
    name: TodoActions.deleteName,
    description:
        '할 일을 지운다(여러 개 가능). 사용자가 화면의 확인 카드에서 [지우기]를 눌러야 지워진다 — 결과가 '
        'declined_by_user 면 지우지 않은 것이다.',
    parameters: {
      'type': 'object',
      'properties': {
        'todo_ids': {
          'type': 'array',
          'items': {'type': 'string'},
          'description': 'todo_list 가 준 todo_id 들(1~${TodoActions.maxDelete}개)',
        },
      },
      'required': ['todo_ids'],
    },
  );

  @override
  Future<AiActionOutcome> perform(Map<String, Object?> input) async {
    final ids = input['todo_ids'];
    if (ids is! List || ids.isEmpty || ids.length > TodoActions.maxDelete) {
      return const AiActionOutcome.rejected('invalid_ids');
    }
    final wanted = {
      for (final id in ids)
        if (id is String) id,
    };
    final targets = [
      for (final t in await _g._todos.todos())
        if (wanted.contains(t.id)) t,
    ];
    if (targets.isEmpty) return const AiActionOutcome.rejected('not_found');
    return AiActionOutcome.confirm(
      AiActionPreview(
        area: AiActionArea.todo,
        verb: AiActionVerb.deleted,
        titles: [
          for (final t in targets.take(TodoActions.previewTitles)) t.title,
        ],
        count: targets.length,
      ),
      () async {
        final removed = <TodoItem>[];
        for (final t in targets) {
          if (await _g._todos.delete(t.id) case final gone?) removed.add(gone);
        }
        if (removed.isEmpty) return const AiActionOutcome.rejected('not_found');
        return AiActionOutcome.done(
          {
            'deleted': [for (final t in removed) t.title],
            if (removed.length < targets.length)
              'missing': targets.length - removed.length,
          },
          receipt: AiActionReceipt(
            area: AiActionArea.todo,
            verb: AiActionVerb.deleted,
            title: removed.first.title,
            count: removed.length,
            undo: () async {
              for (final t in removed) {
                await _g._todos.restore(t);
              }
              return true;
            },
          ),
        );
      },
    );
  }
}
