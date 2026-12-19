import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

import '../../domain/shortcut/app_shortcuts.dart';

/// `ShortcutChannel.kt`(`walk/shortcut`)의 `take` — 바로가기 이름(`translate`)을 읽으면 네이티브가 지운다.
///
/// 채널이 없거나(테스트) 모르는 이름 · 오류면 null.
@LazySingleton(as: AppShortcuts)
class ChannelAppShortcuts implements AppShortcuts {
  const ChannelAppShortcuts();

  static const channelName = 'walk/shortcut';
  static const _channel = MethodChannel(channelName);

  @override
  Future<AppShortcut?> take() async {
    try {
      final name = await _channel.invokeMethod<String>('take');
      return AppShortcut.values.asNameMap()[name];
    } on Object {
      return null;
    }
  }
}
