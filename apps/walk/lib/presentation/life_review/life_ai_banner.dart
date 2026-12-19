import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../domain/life_review/life_ai.dart';
import '../chat/widget/chat_vendor_icon.dart';

/// 실패 까닭 → 한 줄 안내.
String lifeAiErrorText(AppLocalizations l10n, LifeAiError error) =>
    switch (error) {
      LifeAiError.unavailable => l10n.walkLifeAiNoKey,
      LifeAiError.network => l10n.walkLifeAiErrorNetwork,
      LifeAiError.invalidKey => l10n.walkLifeAiErrorInvalidKey,
      LifeAiError.quota => l10n.walkLifeAiErrorQuota,
      LifeAiError.unusable => l10n.walkLifeAiErrorUnusable,
    };

/// 설정에서 고칠 실패인가(다시 시도로는 안 된다).
bool lifeAiNeedsSettings(LifeAiError error) =>
    error == LifeAiError.unavailable ||
    error == LifeAiError.invalidKey ||
    error == LifeAiError.quota;

/// 키 없음 · 동의 필요일 때의 안내 띠. 준비됐으면 아무것도 그리지 않는다.
///
/// [consentText] 는 무엇을 보내는지(기능마다 다르다). [onOpenSettings] 가 null 이면(셸 밖) 설정 버튼 없이 글만.
class LifeAiBanner extends StatelessWidget {
  const LifeAiBanner({
    required this.ai,
    required this.consentText,
    required this.onConsent,
    this.onOpenSettings,
    super.key,
  });

  final LifeAiAvailability? ai;
  final String Function(String vendorName) consentText;
  final VoidCallback onConsent;
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (ai) {
      null || LifeAiReady() => const SizedBox.shrink(),
      LifeAiUnavailable() => AppBanner(
        key: const Key('life-ai-no-key'),
        message: l10n.walkLifeAiNoKey,
        icon: Icons.key_outlined,
        actionLabel: onOpenSettings == null
            ? null
            : l10n.walkLifeAiOpenSettings,
        onAction: onOpenSettings,
      ),
      LifeAiConsentNeeded(:final vendor) => AppBanner(
        key: const Key('life-ai-consent'),
        message: consentText(chatVendorName(l10n, vendor)),
        icon: Icons.privacy_tip_outlined,
        actionLabel: l10n.walkLifeAiConsentAction,
        actionKey: const Key('life-ai-consent-action'),
        onAction: onConsent,
      ),
    };
  }
}
