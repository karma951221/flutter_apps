import '../entity/todo_item.dart';

/// 할 일 저장소. id · 시각 · 순서는 호출자가 정한다.
abstract interface class TodoRepository {
  /// 쓰기마다 한 번 알린다.
  Stream<void> get changes;

  /// 모든 할 일, [TodoItem.sort] 오름차순. 읽을 수 없는 행은 뺀다.
  Future<List<TodoItem>> todos();

  /// 있으면 덮어쓴다.
  Future<void> save(TodoItem t);

  /// 한 트랜잭션으로 덮어쓴다. 알림은 한 번.
  Future<void> saveAll(List<TodoItem> items);

  /// 없으면 아무것도 하지 않는다.
  Future<void> delete(String id);

  /// 끝낸 할 일을 모두 지운다. 지운 수.
  Future<int> deleteDone();
}
