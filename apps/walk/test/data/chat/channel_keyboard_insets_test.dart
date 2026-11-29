import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/chat/channel_keyboard_insets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(
    () =>
        messenger.setMockMethodCallHandler(ChannelKeyboardInsets.channel, null),
  );

  test('resync 는 채널의 resync 를 부른다', () async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(ChannelKeyboardInsets.channel, (
      call,
    ) async {
      calls.add(call);
      return null;
    });

    await ChannelKeyboardInsets().resync();

    expect(calls.map((c) => c.method), ['resync']);
  });

  test('핸들러가 없거나 PlatformException 이어도 던지지 않는다', () async {
    await ChannelKeyboardInsets().resync();

    messenger.setMockMethodCallHandler(
      ChannelKeyboardInsets.channel,
      (_) async => throw PlatformException(code: 'boom'),
    );
    await ChannelKeyboardInsets().resync();
  });
}
