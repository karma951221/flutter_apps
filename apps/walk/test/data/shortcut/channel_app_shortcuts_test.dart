import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/shortcut/channel_app_shortcuts.dart';
import 'package:walk/domain/shortcut/app_shortcuts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel(ChannelAppShortcuts.channelName);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  Future<AppShortcut?> takeWith(Object? Function(MethodCall) answer) {
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'take');
      return answer(call);
    });
    return const ChannelAppShortcuts().take();
  }

  test('translate 를 읽는다', () async {
    expect(await takeWith((_) => 'translate'), AppShortcut.translate);
  });

  test('없음 · 모르는 이름 · 오류는 null', () async {
    expect(await takeWith((_) => null), isNull);
    expect(await takeWith((_) => 'unknown'), isNull);
    expect(
      await takeWith((_) => throw PlatformException(code: 'failed')),
      isNull,
    );
  });

  test('채널이 없으면(테스트 · 미연결) null', () async {
    expect(await const ChannelAppShortcuts().take(), isNull);
  });
}
