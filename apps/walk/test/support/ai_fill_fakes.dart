import 'package:core/core.dart';
import 'package:walk/domain/ai_fill/ai_fill_draft.dart';
import 'package:walk/domain/ai_fill/ai_fill_form.dart';
import 'package:walk/domain/ai_fill/ai_fill_settings.dart';
import 'package:walk/domain/ai_fill/ai_filler.dart';
import 'package:walk/domain/chat/chat_model.dart';
import 'package:walk/domain/chat/chat_settings.dart';
import 'package:walk/domain/chat/chat_vendor.dart';

import 'fake_chat_model_catalog.dart';
import 'fake_chat_model_registry.dart';
import 'fake_chat_usage_log.dart';

class FakeAiFillSettings implements AiFillSettings {
  @override
  bool enabled = true;

  @override
  ChatVendor? consentedVendor;

  @override
  Future<void> setEnabled(bool on) async => enabled = on;

  @override
  Future<void> setConsentedVendor(ChatVendor vendor) async =>
      consentedVendor = vendor;
}

/// 시험용 초안 — 메모 한 줄.
class NoteDraft implements AiFillDraft {
  const NoteDraft(this.text);

  final String text;

  @override
  String get formName => NoteForm.toolName;

  @override
  bool operator ==(Object other) => other is NoteDraft && other.text == text;

  @override
  int get hashCode => text.hashCode;

  @override
  String toString() => 'NoteDraft';
}

/// 시험용 폼(`fill_note_form`) — text 가 비면 거절, 'boom' 이면 던진다.
class NoteForm extends AiFillForm<NoteDraft> {
  const NoteForm();

  static const toolName = 'fill_note_form';

  @override
  String get name => toolName;

  @override
  ToolSpec get spec => const ToolSpec(
    name: toolName,
    description: '메모 작성 화면을 채운다',
    parameters: {
      'type': 'object',
      'properties': {
        'text': {'type': 'string'},
      },
      'required': ['text'],
    },
  );

  @override
  String get chatRule => '메모를 적어 두려 하면 fill_note_form 으로 채운다.';

  @override
  Future<AiFillOutcome<NoteDraft>> fill(Map<String, Object?> input) async {
    final text = input['text'];
    if (text == 'boom') throw StateError('boom');
    if (text is! String || text.trim().isEmpty) {
      return const AiFillOutcome.rejected('invalid_text');
    }
    return AiFillOutcome.filled(NoteDraft(text.trim()), {'text': text.trim()});
  }
}

/// 한 번 부르면 [name] 도구를 [input] 으로 부르는 답을 낸다. [input] 이 null 이면 연결 오류를 던진다.
class ScriptedFillModel implements ChatModel {
  ScriptedFillModel(this.name, this.input);

  final String name;
  final Map<String, Object?>? input;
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
    final args = input;
    if (args == null) {
      throw const ChatModelException(ChatModelErrorKind.network);
    }
    yield ModelEvent.completed(
      message: AssistantMessage(
        parts: [AssistantPart.toolCall(id: 'c1', name: name, input: args)],
      ),
      stop: StopKind.toolUse,
      usage: null,
    );
  }
}

class _Ids implements IdGenerator {
  var _n = 0;

  @override
  String newId() => 'q${_n++}';
}

/// 위젯 테스트용 [AiFiller] — [model] 하나(Anthropic)로, 사용량은 버린다.
AiFiller fakeAiFiller({
  required ChatModel model,
  required ChatSettings settings,
  required AiFillSettings fill,
  required Clock clock,
}) => AiFiller(
  FakeChatModelRegistry({ChatVendor.anthropic: model}),
  settings,
  FakeChatModelCatalog(),
  fill,
  FakeChatUsageLog(),
  _Ids(),
  clock,
);
