import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/ai_fill/ai_fill_draft.dart';
import '../../../domain/chat/attachment/attachment_rules.dart';
import '../../../domain/chat/attachment/chat_attachment.dart';
import '../../../domain/chat/chat_error_detail.dart';
import '../../../domain/chat/chat_vendor.dart';
import '../../../domain/chat/tool/write_plan.dart';
import '../../../domain/chat/usecase/chat_session.dart';
import '../../../domain/diary/entity/diary_entry.dart';
import '../../../domain/schedule/entity/todo_item.dart';
import '../widget/model_chip.dart';
import 'chat_progress.dart';

part 'chat_state.freezed.dart';

/// 채팅을 쓸 수 있는가. 키 · 동의를 읽기 전은 [checking]. [noModels] 는 키 · 동의는
/// 있는데 모델 목록을 한 번도 받지 못해 물을 모델을 정할 수 없다(스펙 §6.3).
enum ChatAccess { checking, noKey, needsConsent, noModels, ready }

enum ChatRole { user, assistant }

/// [📎] 를 막는 이유. 한 질문에 다 찼거나([perQuestion]) 이 대화의 사진 · 문서 자리가
/// 모두 없다([conversation]).
enum AttachBlock { perQuestion, conversation }

/// 첨부하지 못한 파일 하나와 그 이유. 화면이 스낵바로 보이고 consumeAttachmentNotice 로 비운다.
@freezed
class AttachmentNotice with _$AttachmentNotice {
  @override
  final String name;
  @override
  final AttachmentRejection reason;

  const AttachmentNotice({required this.name, required this.reason});
}

/// 승인을 기다리는 쓰기 하나. 화면이 승인 시트를 띄우고 cubit 의 approve · decline
/// 으로 답한다. toString 은 [WritePlan.toString] 이라 경로 · 내용이 없다.
@freezed
class PendingApproval with _$PendingApproval {
  @override
  final String callId;
  @override
  final WritePlan plan;

  const PendingApproval({required this.callId, required this.plan});
}

/// 승인한 쓰기가 성공했다 — 화면이 스낵바로 한 번 알리고 consumeSavedFile 로 비운다.
/// [path] 는 `out/<이름>`, [deleted] 면 지우기.
@freezed
class SavedFileNotice with _$SavedFileNotice {
  @override
  final String path;
  @override
  final String name;
  @override
  final bool deleted;

  const SavedFileNotice({
    required this.path,
    required this.name,
    required this.deleted,
  });

  /// 경로 · 이름은 남기지 않는다.
  @override
  String toString() => 'SavedFileNotice(deleted: $deleted)';
}

/// 답이 채운 할 일 묶음 하나(fill_todo_form). 말풍선 칩이 이것으로 확인 시트를 연다.
/// [saved] 면 사람이 넣었다 — 칩은 '넣음' 으로 눌리지 않는다. 대화 기록에는 남기지 않는다.
@Freezed(toStringOverride: false)
class ChatTodoForm with _$ChatTodoForm {
  @override
  final String callId;
  @override
  final List<TodoDraft> drafts;
  @override
  final bool saved;

  const ChatTodoForm({
    required this.callId,
    required this.drafts,
    this.saved = false,
  });

  /// 제목 · 메모는 남기지 않는다.
  @override
  String toString() =>
      'ChatTodoForm(callId: $callId, count: ${drafts.length}, saved: $saved)';
}

/// 답이 채운 "AI로 채우기" 초안 하나(`fill_<기능>_form`). 말풍선 칩이 이것으로 작성 화면을 연다 —
/// 어떤 화면인지는 [draft] 의 opener(`aiFillOpeners`)가 정한다. [saved] 면 사람이 저장했다 — 칩은
/// '저장함' 으로 눌리지 않는다. 대화 기록에는 남기지 않는다.
@Freezed(toStringOverride: false)
class ChatFormFill with _$ChatFormFill {
  @override
  final String callId;
  @override
  final AiFillDraft draft;
  @override
  final bool saved;

  const ChatFormFill({
    required this.callId,
    required this.draft,
    this.saved = false,
  });

  /// 초안 내용(제목 · 장소 · 메모)은 남기지 않는다.
  @override
  String toString() =>
      'ChatFormFill(callId: $callId, form: ${draft.formName}, saved: $saved)';
}

/// 말풍선 하나. assistant 말풍선은 답이 흘러나오는 동안 [text] 가 자란다.
@freezed
class ChatBubble with _$ChatBubble {
  @override
  final ChatRole role;

  @override
  final String text;

  /// 답이 근거로 쓴 일기 기록. 휴지통 · 없는 기록은 뺀다.
  @override
  final List<DiaryEntry> cited;

  /// 답을 끝까지 받지 못했다. 이미 받은 [text] 는 그대로 둔다.
  @override
  final ChatFailure? failure;

  /// [failure] 의 진단 한 줄(상태 코드 · 벤더 오류 · 잘라 가린 메시지). 저장하지 않는다.
  @override
  final ChatErrorDetail? failureDetail;

  /// [■ 멈춤]으로 끊긴 답. 받은 [text] 는 그대로 남는다.
  @override
  final bool stopped;

  /// 저장된 턴의 seq. 저장 전 · 임시 대화 · 실패한 말풍선은 null. 한 턴의 질문 · 답 말풍선이 같은 값.
  @override
  final int? seq;

  /// 답의 진행 단계 · 경과 초(assistant 말풍선만). 저장하지 않는다 — 연 대화 · 짧게 끝난
  /// 답(요약을 남기지 않을 때)은 null.
  @override
  final ChatProgress? progress;

  /// 질문에 붙은 파일(user 말풍선만). 본문은 없다.
  @override
  final List<ChatAttachmentRef> attachments;

  /// 이 답을 낸 모델 id(assistant 말풍선만) — 저장되는 턴의 model 과 같은 값. 파일로 저장할 때 쓴다.
  @override
  final String? model;

  /// 이 답이 채운 "AI로 채우기" 초안(assistant 말풍선만, 호출 순서). 저장하지 않는다.
  @override
  final List<ChatFormFill> forms;

  /// 이 답이 채운 할 일 묶음(assistant 말풍선만, 호출 순서). 저장하지 않는다.
  @override
  final List<ChatTodoForm> todoForms;

  const ChatBubble({
    required this.role,
    required this.text,
    this.cited = const [],
    this.failure,
    this.failureDetail,
    this.stopped = false,
    this.seq,
    this.progress,
    this.attachments = const [],
    this.model,
    this.forms = const [],
    this.todoForms = const [],
  });

  /// 글은 남기지 않는다 — 길이와 표시만. 진행 노트도 [ChatProgressStep.toString] 이 글을 뺀다.
  @override
  String toString() =>
      'ChatBubble(role: ${role.name}, textLength: ${text.length}, '
      'cited: ${cited.length}, failure: $failure, stopped: $stopped, seq: $seq, '
      'progress: $progress, attachments: ${attachments.length}, '
      'forms: ${forms.length}, todoForms: ${todoForms.length})';
}

@freezed
class ChatState with _$ChatState {
  @override
  final ChatAccess access;

  @override
  final List<ChatBubble> bubbles;

  /// 답을 받는 중.
  @override
  final bool busy;

  /// 글 없이 멈춰 입력칸에 되돌릴 질문. 화면이 채운 뒤 consumeRestoredDraft 로 비운다.
  @override
  final String? restoredDraft;

  /// 지금 열린 저장 대화. 첫 턴을 저장하기 전 · 임시 대화면 null.
  @override
  final String? conversationId;

  /// 임시 대화 중(D4).
  @override
  final bool temporary;

  /// 배너에 쓰는 지금 벤더. refresh 때 세션 target 에서 읽는다.
  @override
  final ChatVendor vendor;

  /// 저장된 대화를 읽어 들이는 중(열기 · 저장된 턴 지우기). 이 동안 send 는 무시한다.
  @override
  final bool loading;

  /// 앱바 아래 모델 칩. ready 가 아니거나 모델이 없으면 null.
  @override
  final ModelChipData? model;

  /// noModels 의 원인이 잘못된 키 — [다시 시도] 대신 [설정 열기].
  @override
  final bool modelsInvalidKey;

  /// 고른 모델이 없어져 추천으로 바꿨다 — 탭이 보일 때 한 번 알리고 consume 한다.
  @override
  final bool selectionReplaced;

  /// 입력칸에 담긴, 다음 질문과 함께 보낼 첨부.
  @override
  final List<ChatAttachment> pendingAttachments;

  /// 첨부하지 못한 이유 — 화면이 한 번 알리고 비운다.
  @override
  final AttachmentNotice? attachmentNotice;

  /// [📎] 를 막는 이유. null 이면 더 붙일 수 있다. cubit 이 emit 마다 다시 센다.
  @override
  final AttachBlock? attachBlock;

  /// 보내기 전 첨부의 inbox 사본을 넣는 중. 그동안 전송 · 첨부 빼기는 꺼진다(입력칸이
  /// 글을 비운 뒤 cubit 이 무시해 글을 잃지 않게).
  @override
  final bool preparing;

  bool get canAttach => attachBlock == null;

  /// [내 기록 참고] — 켜면 질문에 기록 도구 · 위키를 붙인다. 다음 질문부터 적용된다.
  @override
  final bool useRecords;

  /// 사용자 승인을 기다리는 쓰기. 승인 · 거절 · 멈춤 · 대화 전환 · 실패 · 끝에서 비운다.
  @override
  final PendingApproval? pendingApproval;

  /// 방금 성공한 쓰기 — 화면이 한 번 알리고 consumeSavedFile 로 비운다.
  @override
  final SavedFileNotice? savedFile;

  /// 방금 끝난 답이 채운 "AI로 채우기" 초안(첫 것) — 화면이 작성 화면을 한 번 열고 consumeFormRequest 로
  /// 비운다. 대화 전환 · 멈춤 · 실패에는 생기지 않는다.
  @override
  final ChatFormFill? formRequest;

  /// 방금 끝난 답이 채운 할 일([formRequest] 가 없을 때만) — 화면이 확인 시트를 한 번 열고
  /// consumeTodoFormRequest 로 비운다.
  @override
  final ChatTodoForm? todoFormRequest;

  const ChatState({
    required this.access,
    this.bubbles = const [],
    this.busy = false,
    this.restoredDraft,
    this.conversationId,
    this.temporary = false,
    this.vendor = ChatVendor.anthropic,
    this.loading = false,
    this.model,
    this.modelsInvalidKey = false,
    this.selectionReplaced = false,
    this.pendingAttachments = const [],
    this.attachmentNotice,
    this.attachBlock,
    this.preparing = false,
    this.useRecords = true,
    this.pendingApproval,
    this.savedFile,
    this.formRequest,
    this.todoFormRequest,
  });

  /// 질문 · 답 글(말풍선 · 되돌린 질문)은 남기지 않는다.
  @override
  String toString() =>
      'ChatState(access: ${access.name}, bubbles: $bubbles, busy: $busy, '
      'restoredDraftLength: ${restoredDraft?.length}, '
      'conversationId: $conversationId, temporary: $temporary, '
      'vendor: ${vendor.name}, loading: $loading, model: $model, '
      'modelsInvalidKey: $modelsInvalidKey, '
      'selectionReplaced: $selectionReplaced, '
      'pendingAttachments: ${pendingAttachments.length}, '
      'attachmentNotice: ${attachmentNotice?.reason.name}, '
      'attachBlock: ${attachBlock?.name}, preparing: $preparing, '
      'useRecords: $useRecords, pendingApproval: $pendingApproval, '
      'savedFile: $savedFile, formRequest: $formRequest, '
      'todoFormRequest: $todoFormRequest)';
}
