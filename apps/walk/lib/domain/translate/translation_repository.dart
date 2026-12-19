import 'translation.dart';
import 'translation_parser.dart';

/// 번역 기록 저장소(설계 §7). 받는 동안 줄마다 쓴다 — 앱이 죽어도 받은 만큼 남는다.
abstract interface class TranslationRepository {
  /// 최근 것부터. 줄까지 담는다.
  Stream<List<Translation>> watchAll();

  Stream<Translation?> watch(String id);

  Future<Translation?> get(String id);

  /// 새 건을 [TranslationStatus.streaming] 으로 만든다.
  Future<void> create(Translation translation);

  Future<void> setMeta(String id, TranslationMeta meta);

  /// [seq] 는 0부터. 같은 [seq] 면 바꿔 쓴다.
  Future<void> addLine(String id, int seq, TranslationLine line);

  Future<void> finish(String id, TranslationStatus status, {String note});

  /// [다시] — 줄 · 메타를 지우고 [model] 로 [TranslationStatus.streaming] 으로 되돌린다.
  Future<void> restart(String id, {required String model});

  Future<void> setConversation(String id, String conversationId);

  Future<void> delete(String id);

  /// 지우기 되돌리기 — 지운 그대로 다시 넣는다.
  Future<void> restore(Translation translation);

  /// 앱 시작 때 — 받던 중에 남은 건을 정리한다. 받은 줄이 있으면 partial, 없으면 failed.
  Future<void> settleInterrupted();
}
