import 'dart:async';

import 'package:core/core.dart';

import 'package:walk/domain/ai_fill/ai_fill_draft.dart';
import 'package:walk/domain/ai_fill/ai_fill_form.dart';
import 'package:walk/domain/ai_fill/ai_filler.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/chat/tool/todo_form_tools.dart';
import 'package:walk/domain/schedule/entity/todo_item.dart';
import 'package:walk/domain/schedule/repository/todo_repository.dart';
import 'package:walk/domain/schedule/usecase/todo_use_case.dart';
import 'package:walk/presentation/schedule/cubit/todo_cubit.dart';

import 'schedule_fakes.dart' show SeqIds;

/// 메모리 할 일 저장소. 쓰기마다 한 번 알린다.
class FakeTodoRepository implements TodoRepository {
  final stored = <String, TodoItem>{};
  final _changes = StreamController<void>.broadcast();

  /// 두면 읽기가 던진다.
  Object? readFailure;

  void notify() => _changes.add(null);

  Future<void> close() => _changes.close();

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<List<TodoItem>> todos() async {
    if (readFailure case final f?) throw f;
    return stored.values.toList()..sort((a, b) {
      final d = a.sort.compareTo(b.sort);
      return d != 0 ? d : a.id.compareTo(b.id);
    });
  }

  @override
  Future<void> save(TodoItem t) async {
    stored[t.id] = t;
    notify();
  }

  @override
  Future<void> saveAll(List<TodoItem> items) async {
    if (items.isEmpty) return;
    for (final t in items) {
      stored[t.id] = t;
    }
    notify();
  }

  @override
  Future<void> delete(String id) async {
    if (stored.remove(id) != null) notify();
  }

  @override
  Future<int> deleteDone() async {
    final done = [
      for (final t in stored.values)
        if (t.done) t.id,
    ];
    done.forEach(stored.remove);
    if (done.isNotEmpty) notify();
    return done.length;
  }
}

TodoItem todoItem(
  String id, {
  String title = '할 일',
  String note = '',
  DateTime? due,
  DateTime? doneAt,
  int sort = 0,
  DateTime? updatedAt,
}) => TodoItem(
  id: id,
  title: title,
  note: note,
  due: due,
  doneAt: doneAt,
  sort: sort,
  createdAt: DateTime(2026, 12, 1),
  updatedAt: updatedAt ?? DateTime(2026, 12, 1),
);

/// 고정된 답을 주는 [AiFiller]. 기본은 AI 를 쓸 수 없음. [items] 가 null 이면 채우기 실패.
class FakeTodoFiller implements AiFiller {
  AiFillAvailability available = const AiFillAvailability.unavailable();
  List<TodoDraft>? items;
  final parsed = <String>[];
  ChatVendor? consented;
  bool declined = false;

  /// 두면 [fill] 이 이것이 끝날 때까지 기다린다.
  Completer<void>? gate;

  @override
  Duration timeout = AiFiller.defaultTimeout;

  @override
  Future<AiFillAvailability> availability() async => available;

  @override
  Future<void> consent(ChatVendor vendor) async {
    consented = vendor;
    available = AiFillAvailability.ready(vendor);
  }

  @override
  Future<void> decline() async {
    declined = true;
    available = const AiFillAvailability.unavailable();
  }

  @override
  Future<AiFillResult<D>> fill<D extends AiFillDraft>(
    AiFillForm<D> form,
    String text,
  ) async {
    parsed.add(text);
    await gate?.future;
    return switch (items) {
      final items? => AiFillResult<D>.filled(TodoFillDraft(items) as D),
      null => AiFillResult<D>.failed(),
    };
  }
}

/// getIt 에 [TodoCubit] 을 메모리 저장소 · 가짜 채우기로 등록한다(일정 화면 테스트가 할 일 보기를 열 때).
FakeTodoRepository registerFakeTodos(Clock clock, {FakeTodoFiller? filler}) {
  final repo = FakeTodoRepository();
  final useCase = TodoUseCase(repo, SeqIds(), clock);
  final f = filler ?? FakeTodoFiller();
  getIt
    ..registerSingleton<TodoUseCase>(useCase)
    ..registerFactory(
      () => TodoCubit(useCase, f, const TodoFormTools(), clock),
    );
  return repo;
}
