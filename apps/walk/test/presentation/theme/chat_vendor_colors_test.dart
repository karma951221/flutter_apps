import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/presentation/theme/chat_vendor_colors.dart';
import 'package:walk/presentation/theme/walk_theme.dart';

void main() {
  test('걷기 테마가 밝기에 맞는 벤더 색을 싣는다', () {
    expect(
      WalkTheme.light().extension<ChatVendorColors>(),
      ChatVendorColors.light,
    );
    expect(
      WalkTheme.dark().extension<ChatVendorColors>(),
      ChatVendorColors.dark,
    );
  });

  test('벤더마다 다른 색', () {
    for (final c in [ChatVendorColors.light, ChatVendorColors.dark]) {
      expect(
        c.colorOf(ChatVendor.anthropic),
        isNot(c.colorOf(ChatVendor.openai)),
      );
    }
  });

  testWidgets('확장이 없는 테마는 밝기에 맞는 기본값', (tester) async {
    late ChatVendorColors got;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: Brightness.dark),
        home: Builder(
          builder: (context) {
            got = ChatVendorColors.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(got, same(ChatVendorColors.dark));
  });
}
