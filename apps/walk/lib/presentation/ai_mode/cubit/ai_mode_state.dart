import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/ai_action/ai_action.dart';
import '../../../domain/ai_fill/ai_fill_draft.dart';
import '../../../domain/chat/chat_error_detail.dart';
import '../../../domain/chat/chat_vendor.dart';
import '../../../domain/chat/usecase/chat_session.dart';

part 'ai_mode_state.freezed.dart';

/// AI 모드를 쓸 수 있는가. 키 · 동의를 읽기 전은 [checking].
enum AiModeAccess { checking, noKey, needsConsent, ready }

/// 기능의 ＋ 로 열었을 때 그 기능. 입력 칸 안내와 [직접 쓰기]를 고른다.
enum AiModeEntry { event, alarm, diary, gift }

/// 카드 한 장의 상태.
enum AiModeCardStatus {
  /// 저장했다 — [되돌리기]를 보인다.
  saved,
  undoing,
  undone,

  /// 그사이 다른 곳에서 바뀌어 되돌리지 못했다.
  undoFailed,

  /// 확인을 기다린다 — [취소] · [지우기/적용]을 보인다.
  confirming,

  /// 확인했다 — 저장 중.
  applying,
  declined,

  /// 확인했지만 하지 못했다(그사이 지워짐 등).
  failed,
}

/// AI 모드가 한 일 하나(결과 카드) 또는 확인을 기다리는 일 하나(확인 카드).
@freezed
class AiModeCard with _$AiModeCard {
  @override
  final String callId;
  @override
  final AiModeCardStatus status;

  /// 저장했으면 결과. 확인 카드는 저장하기 전까지 null.
  @override
  final AiActionReceipt? receipt;

  /// 확인 카드면 미리 보기.
  @override
  final AiActionPreview? preview;

  const AiModeCard({
    required this.callId,
    required this.status,
    this.receipt,
    this.preview,
  });
}

/// 질문 하나와 그 답 · 카드.
@freezed
class AiModeTurn with _$AiModeTurn {
  @override
  final String question;
  @override
  final String answer;
  @override
  final List<AiModeCard> cards;

  /// 답을 받는 중.
  @override
  final bool running;
  @override
  final ChatFailure? failure;
  @override
  final ChatErrorDetail? detail;

  /// 답이 채운 작성 화면 초안(사용자가 "화면 열어 줘" 라고 했을 때).
  @override
  final List<AiFillDraft> forms;

  const AiModeTurn({
    required this.question,
    this.answer = '',
    this.cards = const [],
    this.running = false,
    this.failure,
    this.detail,
    this.forms = const [],
  });
}

@freezed
class AiModeState with _$AiModeState {
  /// 입력 줄이 떠 있는가.
  @override
  final bool open;
  @override
  final AiModeAccess access;

  /// 연결된(또는 동의할) 벤더.
  @override
  final ChatVendor? vendor;
  @override
  final List<AiModeTurn> turns;

  /// 지난 대화까지 펼쳤는가. 접혀 있으면 마지막 질문만 보인다.
  @override
  final bool expanded;

  /// 답이 끝나 한 번 열 작성 화면. 화면이 열고 [AiModeCubit.consumeFormRequest] 로 비운다.
  @override
  final AiFillDraft? formRequest;

  /// ＋ 로 열었으면 그 기능 — [직접 쓰기]를 보인다.
  @override
  final AiModeEntry? entry;

  const AiModeState({
    this.open = false,
    this.access = AiModeAccess.checking,
    this.vendor,
    this.turns = const [],
    this.expanded = false,
    this.formRequest,
    this.entry,
  });

  bool get running => turns.lastOrNull?.running ?? false;
}
