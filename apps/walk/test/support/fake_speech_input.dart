import 'package:walk/domain/ai_action/speech_input.dart';

/// 정해 둔 말을 돌려주는 말로 하기.
class FakeSpeechInput implements SpeechInput {
  bool available = true;
  int starts = 0;
  int stops = 0;
  void Function(String, bool)? onWords;
  void Function()? onEnd;

  @override
  Future<bool> start({
    required void Function(String words, bool done) onWords,
    required void Function() onEnd,
  }) async {
    starts++;
    if (!available) return false;
    this.onWords = onWords;
    this.onEnd = onEnd;
    return true;
  }

  @override
  Future<void> stop() async {
    stops++;
    onEnd?.call();
  }
}
