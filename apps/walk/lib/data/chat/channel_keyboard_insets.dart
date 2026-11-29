import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

import '../../domain/chat/keyboard_insets.dart';

/// `MainActivity` 의 채널로 지금 창의 insets 를 다시 보내게 한다(`ImeInsetsResync`).
/// 안드로이드가 아니면(MissingPluginException) · PlatformException 이면 조용히 넘어간다.
@LazySingleton(as: KeyboardInsets)
class ChannelKeyboardInsets implements KeyboardInsets {
  static const channel = MethodChannel('com.karma.walk/keyboard_insets');

  @override
  Future<void> resync() async {
    try {
      await channel.invokeMethod<void>('resync');
    } on PlatformException {
      // 다시 맞추지 못했다. 다음 키보드 애니메이션 끝에 네이티브가 한 번 더 맞춘다.
    } on MissingPluginException {
      // 안드로이드가 아닌 환경.
    }
  }
}
