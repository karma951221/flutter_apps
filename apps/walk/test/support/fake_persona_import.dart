import 'package:core/core.dart';
import 'package:uuid/uuid.dart';
import 'package:walk/domain/chat/chat_model.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/chat/persona/import/persona_source.dart';

/// 늘 같은 id.
class FixedIds extends IdGenerator {
  FixedIds() : super(const Uuid());

  @override
  String newId() => 'q1';
}

/// 차례로 [replies] 를 내는 어댑터. 항목이 [ModelEvent] 가 아니면 던진다.
class ScriptedChatModel implements ChatModel {
  final replies = <List<Object>>[];
  final requests = <ModelRequest>[];

  @override
  bool get progressNotes => false;

  @override
  ChatVendor get vendor => ChatVendor.anthropic;

  @override
  Future<ModelListResult> listModels(String apiKey) async =>
      const ModelListResult.ok([]);

  @override
  Stream<ModelEvent> stream(ModelRequest request) async* {
    requests.add(request);
    final items = replies.isEmpty
        ? scriptedReply('{"traits":[]}')
        : replies.removeAt(0);
    for (final item in items) {
      if (item is ModelEvent) {
        yield item;
      } else {
        throw item;
      }
    }
  }
}

List<Object> scriptedReply(String text, {StopKind stop = StopKind.endTurn}) => [
  ModelEvent.completed(
    message: AssistantMessage(parts: [AssistantPart.text(text)]),
    stop: stop,
    usage: const TokenUsage(inputTokens: 100, outputTokens: 20),
  ),
];

/// 정해 둔 글을 내거나 던지는 [PersonaSourceFetcher].
class FakePersonaSourceFetcher implements PersonaSourceFetcher {
  List<SourceDoc> docs = const [
    SourceDoc(title: '글', text: '나는 조용한 카페에서 책 읽는 걸 좋아한다.'),
  ];
  PersonaFetchFailure? failure;
  final urls = <Uri>[];

  @override
  Future<List<SourceDoc>> fetch(Uri url) async {
    urls.add(url);
    if (failure case final f?) throw PersonaFetchException(f);
    return docs;
  }
}
