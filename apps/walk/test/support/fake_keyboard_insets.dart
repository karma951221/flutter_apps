import 'package:walk/domain/chat/keyboard_insets.dart';

/// [resync] 횟수를 세는 [KeyboardInsets].
class FakeKeyboardInsets implements KeyboardInsets {
  int resyncs = 0;

  @override
  Future<void> resync() async => resyncs++;
}
