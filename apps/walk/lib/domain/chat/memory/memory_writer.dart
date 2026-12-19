import '../chat_settings.dart';
import '../entity/wiki_note.dart';
import '../repository/wiki_repository.dart';
import 'chat_memory_settings.dart';
import 'memory_notices.dart';

/// 자동 기억(대화 · 일기)의 후보를 확인 없이 위키에 쓴다. 쓴 수를 돌려준다. 던지지 않는다 — 한 후보의
/// 실패(빈 제목 등)는 그 후보만 버린다.
///
/// - 지운 제목([forgotten], [memoryTitleKey] 로 맞춘 것)은 만들지 않는다.
/// - 같은 제목의 메모가 있으면 새로 만들지 않고 그 메모 본문에 더한다(이미 든 글이면 건너뛴다).
/// - 고정 메모('내 취향', [WikiNote.pinned])는 취향 프로필만 고친다 — 고치기 후보 · 같은 제목 모두
///   건너뛴다.
/// - 새 메모는 '자동' 표시와 [sourceConversationId](대화에서 왔을 때)를 단다. 일기에서 온 메모의
///   출처는 본문의 `[[일기:id]]` 링크다.
Future<MemorizeOutcome> writeMemoryCandidates(
  WikiRepository wiki,
  List<WikiCandidate> candidates, {
  required Iterable<String> forgotten,
  String? sourceConversationId,
}) async {
  final gone = forgotten.toSet();
  var created = 0;
  var updated = 0;
  for (final candidate in candidates) {
    try {
      switch (candidate) {
        case WikiUpdateCandidate(
          :final id,
          :final title,
          :final summary,
          :final body,
        ):
          final existing = await wiki.byIds([id]);
          if (existing.isEmpty || existing.single.pinned) continue;
          await wiki.update(
            id,
            WikiNoteDraft(title: title, summary: summary, body: body),
          );
          updated++;
        case WikiCreateCandidate(:final title, :final summary, :final body):
          final key = memoryTitleKey(title);
          if (gone.contains(key)) continue;
          final same = [
            for (final n in await wiki.all())
              if (memoryTitleKey(n.title) == key) n,
          ];
          if (same.isNotEmpty) {
            final note = same.first;
            if (note.pinned || note.body.contains(body.trim())) continue;
            await wiki.update(
              note.id,
              WikiNoteDraft(
                title: note.title,
                summary: summary,
                body: note.body.trim().isEmpty
                    ? body
                    : '${note.body.trim()}\n${body.trim()}',
              ),
            );
            updated++;
            continue;
          }
          await wiki.create(
            WikiNoteDraft(
              title: title,
              summary: summary,
              body: body,
              sourceConversationId: sourceConversationId,
              autoMemory: true,
            ),
          );
          created++;
      }
    } on Object catch (_) {
      // 그 후보만 버린다.
    }
  }
  return MemorizeOutcome(created: created, updated: updated);
}

/// 자동 기억이 요청을 보내도 되는지 — 연결 벤더가 있고, 물어보기 전송 동의를 그 벤더에 받았고, 키가
/// 있을 때. 대화 · 일기 · 취향 프로필이 같은 규칙을 쓴다. 던지지 않는다.
Future<bool> memoryConnectionReady(ChatSettings settings) async {
  try {
    final vendor = settings.connectedVendor;
    if (vendor == null || settings.consentedVendor != vendor) return false;
    return await settings.hasApiKey();
  } on Object {
    return false;
  }
}
