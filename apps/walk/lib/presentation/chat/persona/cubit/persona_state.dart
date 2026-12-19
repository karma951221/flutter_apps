import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../domain/chat/persona/persona_trait.dart';

part 'persona_state.freezed.dart';

/// "AI가 아는 나" 화면 상태. [traits] 는 저장소 순서(강도 높은 순).
@freezed
class PersonaState with _$PersonaState {
  @override
  final bool loading;
  @override
  final List<PersonaTrait> traits;

  /// 대화에서 배우기 스위치.
  @override
  final bool learn;

  /// 화면을 그릴 때의 지금(effective 강도 계산용).
  @override
  final DateTime now;

  const PersonaState({
    this.loading = true,
    this.traits = const [],
    this.learn = true,
    required this.now,
  });
}
