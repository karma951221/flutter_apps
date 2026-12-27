import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../domain/ai_action/speech_input.dart';

/// 말로 하기 — 알아들은 말을 입력 칸에 적는다. 보내지는 않는다(AI 모드 줄 · 물어보기 입력칸).
class SpeechTyping extends ChangeNotifier {
  SpeechTyping(this._speech, this._input, {this.maxLength});

  final SpeechInput _speech;
  final TextEditingController _input;

  /// 칸에 직접 넣는 값은 `TextField.maxLength` 를 거치지 않아 여기서 자른다.
  final int? maxLength;

  /// 듣는 중인가.
  bool get listening => _listening;
  bool _listening = false;

  /// 시작하지 못했다(권한 거절 · 인식기 없음). 다시 누르면 지운다.
  bool get failed => _failed;
  bool _failed = false;

  bool _disposed = false;

  Future<void> toggle() async {
    if (_listening) return stop();
    // 듣기 전 글 — 알아들은 말을 그 뒤에 붙인다.
    final before = _input.text.trim();
    _set(listening: true, failed: false);
    final started = await _speech.start(
      onWords: (words, _) {
        if (_disposed) return;
        final said = before.isEmpty ? words : '$before $words';
        final max = maxLength;
        final text = max == null ? said : said.characters.take(max).toString();
        _input.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      },
      onEnd: () => _set(listening: false),
    );
    if (!started) _set(listening: false, failed: true);
  }

  Future<void> stop() async {
    if (_listening) await _speech.stop();
  }

  void _set({required bool listening, bool? failed}) {
    if (_disposed) return;
    _listening = listening;
    _failed = failed ?? _failed;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    if (_listening) unawaited(_speech.stop());
    super.dispose();
  }
}
