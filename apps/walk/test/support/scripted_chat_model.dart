import 'package:walk/domain/chat/chat_model.dart';
import 'package:walk/domain/chat/chat_vendor.dart';

/// 준비된 답을 차례로 흘리는 [ChatModel]. 답 하나는 이벤트 목록이고, 목록에 오류(ModelEvent 아님)가 있으면 던진다.
/// 받은 요청을 [requests] 에 모은다. 답이 모자라면 마지막 답을 되풀이한다.
class ScriptedChatModel implements ChatModel {
  ScriptedChatModel(this.answers);

  final List<List<Object>> answers;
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
    final i = requests.length;
    requests.add(request);
    final items = answers[i < answers.length ? i : answers.length - 1];
    for (final item in items) {
      if (item is ModelEvent) {
        yield item;
      } else {
        throw item;
      }
    }
  }
}

/// 글 [text] 로 끝나는 답.
List<Object> scriptedText(String text, {StopKind stop = StopKind.endTurn}) => [
  ModelEvent.textDelta(text),
  ModelEvent.completed(
    message: AssistantMessage(parts: [AssistantPart.text(text)]),
    stop: stop,
    usage: const TokenUsage(inputTokens: 500, outputTokens: 80),
  ),
];
