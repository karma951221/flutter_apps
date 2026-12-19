import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubit/ai_mode_cubit.dart';
import 'cubit/ai_mode_state.dart';

/// 기능의 ＋ — AI 먼저(스펙 2026-12-18 §3). 키가 있으면 AI 모드 입력 줄을 그 기능 안내로 열고, 줄 안의
/// [직접 쓰기]가 [writeDirectly] 를 부른다. 키가 없거나 AI 모드가 없는 화면(테스트)이면 바로 [writeDirectly].
Future<void> openAiFirst(
  BuildContext context,
  AiModeEntry entry,
  Future<void> Function() writeDirectly,
) async {
  AiModeCubit? ai;
  try {
    ai = context.read<AiModeCubit>();
  } on Object {
    ai = null;
  }
  if (ai == null || !await ai.openFor(entry, writeDirectly)) {
    await writeDirectly();
  }
}
