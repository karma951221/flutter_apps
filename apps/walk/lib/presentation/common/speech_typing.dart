import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../domain/ai_action/speech_input.dart';

/// 말로 하기의 지금 모습. 입력 칸 아래 한 줄로 알린다.
enum SpeechStatus {
  idle,
  listening,

  /// 다 듣고 받아 적은 글을 AI 가 바로잡는 중.
  restoring,

  /// 바로잡은 글을 칸에 넣었다 — [SpeechTyping.revert] 로 들은 그대로 되돌릴 수 있다.
  restored,

  /// 시작하지 못했다(권한 거절 · 인식기 없음).
  failed,
}

/// 말로 하기 — 알아들은 말을 입력 칸에 적고, 다 들으면 [restore] 로 바로잡아 바꿔 넣는다.
/// 보내지는 않는다: 사람이 보고 고친 뒤 보낸다(AI 모드 줄 · 물어보기 입력칸).
class SpeechTyping extends ChangeNotifier {
  SpeechTyping(this._speech, this._input, {this.maxLength, this.restore}) {
    _input.addListener(_onInput);
  }

  final SpeechInput _speech;
  final TextEditingController _input;

  /// 칸에 직접 넣는 값은 `TextField.maxLength` 를 거치지 않아 여기서 자른다.
  final int? maxLength;

  /// 받아 적은 글 → 바로잡은 글. 바로잡지 못하면 null. 없으면 들은 그대로 둔다.
  final Future<String?> Function(String heard)? restore;

  /// 인식기가 끝났다고 알린 뒤에도 마지막 글이 조금 늦게 온다.
  static const settle = Duration(milliseconds: 400);

  SpeechStatus get status => _status;
  SpeechStatus _status = SpeechStatus.idle;

  bool get listening => _status == SpeechStatus.listening;

  /// 듣기 전 칸의 글과 이번에 들은 말.
  String _before = '';
  String _heard = '';

  /// 바로잡는 동안 · 바로잡은 뒤 칸에 있어야 하는 글. 달라졌으면 사람이 고치기 시작한 것이다.
  String? _expected;

  /// 바로잡기 전 칸의 글.
  String? _original;

  /// 늦게 온 옛 결과를 버린다.
  int _turn = 0;
  Timer? _settling;
  bool _disposed = false;

  Future<void> toggle() async {
    if (listening) return stop();
    final turn = ++_turn;
    _settling?.cancel();
    _before = _input.text.trim();
    _heard = '';
    _expected = null;
    _set(SpeechStatus.listening);
    final started = await _speech.start(
      onWords: (words, _) {
        if (_disposed || turn != _turn) return;
        _heard = words;
        _write(_join(words));
        if (!listening) _settle(turn);
      },
      onEnd: () {
        if (_disposed || turn != _turn || !listening) return;
        _set(SpeechStatus.idle);
        _settle(turn);
      },
    );
    if (!started && turn == _turn) _set(SpeechStatus.failed);
  }

  Future<void> stop() async {
    if (listening) await _speech.stop();
  }

  /// 듣기를 멈추고, 늦게 오는 말 · 바로잡은 글도 버린다(보낼 때).
  void discard() {
    if (listening) unawaited(_speech.stop());
    _turn++;
    _settling?.cancel();
    _expected = null;
    _set(SpeechStatus.idle);
  }

  /// 들은 그대로 되돌린다.
  void revert() {
    final original = _original;
    if (_status != SpeechStatus.restored || original == null) return;
    _expected = null;
    _write(original);
    _set(SpeechStatus.idle);
  }

  void _settle(int turn) {
    if (restore == null) return;
    _settling?.cancel();
    _settling = Timer(settle, () => unawaited(_restore(turn)));
  }

  Future<void> _restore(int turn) async {
    final heard = _heard.trim();
    // 그사이 사람이 고쳤으면 건드리지 않는다.
    if (turn != _turn || heard.isEmpty || _input.text != _join(_heard)) return;
    final original = _input.text;
    _expected = original;
    _set(SpeechStatus.restoring);
    String? restored;
    try {
      restored = await restore!(heard);
    } on Object {
      restored = null;
    }
    if (_disposed || turn != _turn || _expected != original) return;
    if (restored == null || restored == heard) {
      _expected = null;
      _set(SpeechStatus.idle);
      return;
    }
    final text = _join(restored);
    _original = original;
    _expected = text;
    _write(text);
    _set(SpeechStatus.restored);
  }

  /// 사람이 고치기 시작하면 바로잡기를 그만두고 안내를 걷는다.
  void _onInput() {
    final expected = _expected;
    if (expected == null || _input.text == expected) return;
    _expected = null;
    _set(SpeechStatus.idle);
  }

  String _join(String words) {
    final said = _before.isEmpty ? words : '$_before $words';
    final max = maxLength;
    return max == null ? said : said.characters.take(max).toString();
  }

  void _write(String text) => _input.value = TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: text.length),
  );

  void _set(SpeechStatus status) {
    if (_disposed || _status == status) return;
    _status = status;
    notifyListeners();
  }

  @override
  void dispose() {
    if (listening) unawaited(_speech.stop());
    _disposed = true;
    _settling?.cancel();
    _input.removeListener(_onInput);
    super.dispose();
  }
}
