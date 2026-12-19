import 'package:injectable/injectable.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../domain/ai_action/speech_input.dart';

/// `speech_to_text` 로 듣는 [SpeechInput]. 처음 [start] 때 한 번 준비한다(이때 마이크 권한을 묻는다).
@LazySingleton(as: SpeechInput)
class SpeechToTextInput implements SpeechInput {
  SpeechToTextInput() : this.of(SpeechToText());

  SpeechToTextInput.of(this._speech);

  final SpeechToText _speech;
  Future<bool>? _ready;
  void Function()? _onEnd;

  void _end() {
    final end = _onEnd;
    _onEnd = null;
    end?.call();
  }

  @override
  Future<bool> start({
    required void Function(String words, bool done) onWords,
    required void Function() onEnd,
  }) async {
    final bool ready;
    try {
      ready = await (_ready ??= _speech.initialize(
        onStatus: (status) {
          if (status == SpeechToText.doneStatus ||
              status == SpeechToText.notListeningStatus) {
            _end();
          }
        },
        onError: (_) => _end(),
      ));
    } on Object {
      _ready = null;
      return false;
    }
    if (!ready) {
      // 권한을 거절했으면 다음에 다시 물을 수 있게 준비를 버린다.
      _ready = null;
      return false;
    }
    _end();
    _onEnd = onEnd;
    try {
      await _speech.listen(
        onResult: (r) => onWords(r.recognizedWords, r.finalResult),
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.dictation,
        ),
      );
    } on Object {
      _onEnd = null;
      return false;
    }
    return true;
  }

  @override
  Future<void> stop() async {
    if (!_speech.isListening) return;
    await _speech.stop();
  }
}
