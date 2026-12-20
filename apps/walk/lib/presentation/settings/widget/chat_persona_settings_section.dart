import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/chat/persona/persona_repository.dart';
import '../../../domain/chat/persona/persona_trait.dart';
import '../../chat/persona/page/persona_page.dart';
import '../../diary/page/diary_route.dart';

/// 물어보기 설정 화면의 "AI가 아는 나" 섹션(설계 2026-12-19 §3.3) — 화면 바로가기 한 줄.
/// 테스트 셸에 저장소가 없으면 그리지 않는다.
class ChatPersonaSettingsSection extends StatefulWidget {
  const ChatPersonaSettingsSection({super.key});

  @override
  State<ChatPersonaSettingsSection> createState() =>
      _ChatPersonaSettingsSectionState();
}

class _ChatPersonaSettingsSectionState
    extends State<ChatPersonaSettingsSection> {
  final _traits = getIt.isRegistered<PersonaRepository>()
      ? getIt<PersonaRepository>().watchAll()
      : null;

  @override
  Widget build(BuildContext context) {
    final traits = _traits;
    if (traits == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final clock = getIt<Clock>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(l10n.walkPersonaTitle),
        StreamBuilder<List<PersonaTrait>>(
          stream: traits,
          builder: (context, snapshot) {
            final now = clock.now();
            final shown = [
              for (final t in snapshot.data ?? const <PersonaTrait>[])
                if (t.effectiveStrength(now) >= personaPromptThreshold) t,
            ].length;
            return AppListTile(
              key: const Key('chat-persona-open'),
              leading: const Icon(Icons.face_outlined),
              title: Text(l10n.walkPersonaTitle),
              subtitle: Text(l10n.walkPersonaSummary(shown)),
              onTap: () => pushDiaryRoute<void>(
                context,
                page: (_) => const PersonaPage(),
              ),
            );
          },
        ),
      ],
    );
  }
}
