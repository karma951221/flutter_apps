import 'package:walk/domain/chat/entity/wiki_note.dart';
import 'package:walk/domain/chat/repository/wiki_repository.dart';

/// 위키 메모 하나. updatedAt 은 기본으로 id 가 클수록 최근.
WikiNote wikiNote(
  int id, {
  String? title,
  String? summary,
  String body = '',
  DateTime? updatedAt,
}) => WikiNote(
  id: id,
  title: title ?? '메모$id',
  summary: summary ?? '요약$id',
  body: body,
  createdAt: DateTime(2026, 10, 1),
  updatedAt: updatedAt ?? DateTime(2026, 10, 1).add(Duration(minutes: id)),
);

/// 메모리 위키(읽기 · 모두 지우기). [stored] 는 이미 최근 순이라고 본다.
/// [failDeleteAll] 이면 모두 지우기가 던진다.
class FakeWikiRepository implements WikiRepository {
  FakeWikiRepository([List<WikiNote> notes = const []]) : stored = [...notes];

  List<WikiNote> stored;
  int allCalls = 0;
  final List<List<int>> byIdsCalls = [];

  @override
  Future<List<WikiNote>> all() async {
    allCalls++;
    return [...stored];
  }

  @override
  Future<List<WikiNote>> byIds(List<int> ids) async {
    byIdsCalls.add([...ids]);
    final byId = {for (final n in stored) n.id: n};
    return [for (final id in ids) ?byId[id]];
  }

  @override
  Future<int> count() async => stored.length;

  bool failDeleteAll = false;
  int deleteAllCalls = 0;

  @override
  Future<int> deleteAll() async {
    deleteAllCalls++;
    if (failDeleteAll) throw StateError('delete failed');
    final n = stored.length;
    stored = [];
    return n;
  }

  int _next = 1000;

  /// 새 메모는 맨 앞(최근)에 넣는다. id 는 1000 부터.
  @override
  Future<int> create(WikiNoteDraft draft) async {
    final id = _next++;
    stored.insert(
      0,
      WikiNote(
        id: id,
        title: draft.title,
        summary: draft.summary,
        body: draft.body,
        sourceConversationId: draft.sourceConversationId,
        createdAt: DateTime(2026, 12, 1),
        updatedAt: DateTime(2026, 12, 1),
        autoMemory: draft.autoMemory,
        kind: draft.kind,
      ),
    );
    return id;
  }

  /// 제목 · 요약 · 본문만 바꾼다(자동 · 종류 · 출처는 그대로). 없는 id 면 StateError.
  @override
  Future<void> update(int id, WikiNoteDraft draft) async {
    final i = stored.indexWhere((n) => n.id == id);
    if (i < 0) throw StateError('no note $id');
    stored[i] = stored[i].copyWith(
      title: draft.title,
      summary: draft.summary,
      body: draft.body,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
