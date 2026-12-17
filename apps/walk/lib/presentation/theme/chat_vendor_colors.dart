import 'package:flutter/material.dart';

import '../../domain/chat/chat_vendor.dart';

/// 벤더 식별 색 — 비용 그래프의 쌓은 막대 · 범례가 쓴다. 색은 벤더를 따라간다(순위 · 금액과 무관).
///
/// 데이터 시각화 기본 팔레트의 두 칸(주황 · 파랑)에서 골랐다. 라이트 · 다크 각각
/// 색각 이상 ΔE ≥ 26, 일반 ΔE ≥ 33 으로 검증했다. 라이트 주황은 흰 바탕 대비 2.9:1 이라
/// 그래프 아래 벤더별 줄(이름 + 금액 글자)이 같은 값을 함께 보여 준다.
@immutable
class ChatVendorColors extends ThemeExtension<ChatVendorColors> {
  const ChatVendorColors({required this.anthropic, required this.openai});

  final Color anthropic;
  final Color openai;

  static const light = ChatVendorColors(
    anthropic: Color(0xFFF47230),
    openai: Color(0xFF257DE0),
  );

  static const dark = ChatVendorColors(
    anthropic: Color(0xFFE76624),
    openai: Color(0xFF338CED),
  );

  Color colorOf(ChatVendor vendor) => switch (vendor) {
    ChatVendor.anthropic => anthropic,
    ChatVendor.openai => openai,
  };

  /// 테마에 확장이 없으면(테스트 · 다른 앱 테마) 밝기에 맞는 기본값.
  static ChatVendorColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<ChatVendorColors>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  @override
  ChatVendorColors copyWith({Color? anthropic, Color? openai}) =>
      ChatVendorColors(
        anthropic: anthropic ?? this.anthropic,
        openai: openai ?? this.openai,
      );

  @override
  ChatVendorColors lerp(ThemeExtension<ChatVendorColors>? other, double t) {
    if (other is! ChatVendorColors) return this;
    return ChatVendorColors(
      anthropic: Color.lerp(anthropic, other.anthropic, t)!,
      openai: Color.lerp(openai, other.openai, t)!,
    );
  }
}
