import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../domain/ai_action/ai_actions.dart';
import '../../domain/ai_fill/ai_fill_forms.dart';
import '../../domain/chat/chat_model.dart';
import '../../domain/chat/chat_settings.dart';
import '../../domain/chat/chat_style_settings.dart';
import '../../domain/chat/chat_trace.dart';
import '../../domain/chat/chat_usage_log.dart';
import '../../domain/chat/persona/persona_repository.dart';
import '../../domain/chat/persona/persona_settings.dart';
import '../../domain/chat/tool/life_tools.dart';
import '../../domain/chat/tool/wiki_tools.dart';
import '../../domain/chat/tool/workspace_tools.dart';
import '../../domain/chat/usecase/chat_model_choice.dart';
import '../../domain/chat/usecase/chat_session.dart';
import '../../domain/chat/wiki/wiki_context_policy.dart';
import '../../domain/profile/profile_repository.dart';

/// AI 모드 세션의 이름. 물어보기 탭의 세션(이름 없는 싱글턴)과 대화 · 진행을 나누지 않는다.
const aiModeSessionName = 'aiModeSession';

/// AI 모드가 쓰는 두 번째 [ChatSession]. 물어보기 탭과 같은 키 · 모델 · 사용량 기록 · 앱 조작 도구([AiActions])를
/// 쓰지만 대화는 저장하지 않는다(임시 대화 — 위키 · 지난 대화 찾기 없음). 답은 짧게(`aiMode`).
/// "AI가 아는 나" 성향은 싣는다(설계 2026-12-19 §5).
@module
abstract class AiModeModule {
  @lazySingleton
  @Named(aiModeSessionName)
  ChatSession aiModeSession(
    ChatModelRegistry registry,
    LifeTools tools,
    ChatSettings settings,
    ChatModelChoice choice,
    Clock clock,
    ChatUsageLog usage,
    IdGenerator ids,
    ChatTrace trace,
    WikiContextPolicy wiki,
    WikiTools wikiTools,
    WorkspaceTools workspaceTools,
    ProfileRepository profile,
    ChatStyleSettings style,
    AiFillForms forms,
    AiActions actions,
    PersonaRepository persona,
    PersonaSettings personaSettings,
  ) => ChatSession(
    registry,
    tools,
    settings,
    choice,
    clock,
    usage,
    ids,
    trace,
    wiki,
    wikiTools,
    workspaceTools,
    profile: profile,
    style: style,
    forms: forms,
    actions: actions,
    persona: persona,
    personaSettings: personaSettings,
    aiMode: true,
  )..reset(temporary: true);
}
