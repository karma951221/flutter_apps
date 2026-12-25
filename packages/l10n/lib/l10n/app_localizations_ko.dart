// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get walkDiaryViewFeed => '피드';

  @override
  String get walkDiaryViewCalendar => '달력';

  @override
  String get walkDiaryViewFolders => '폴더';

  @override
  String get walkDiaryCalendarPrev => '이전 달';

  @override
  String get walkDiaryCalendarNext => '다음 달';

  @override
  String get walkDiaryCalendarToday => '오늘';

  @override
  String walkDiaryCalendarCount(int count) {
    return '기록 $count개';
  }

  @override
  String get walkDiaryCalendarEmptyDay => '이 날 쓴 기록이 없어요';

  @override
  String get walkDiaryCalendarWriteDay => '이 날 기록 쓰기';

  @override
  String get walkDiaryFolderByMonth => '달';

  @override
  String get walkDiaryFolderByStory => '스토리';

  @override
  String get walkDiaryFolderByPlace => '장소';

  @override
  String get walkDiaryFolderByTag => '태그';

  @override
  String walkDiaryFolderYear(int year) {
    return '$year년';
  }

  @override
  String walkDiaryFolderSubtitle(int count, String date) {
    return '기록 $count개 · 마지막 $date';
  }

  @override
  String get walkDiaryFolderEmpty => '이 기준으로 묶을 기록이 없어요';

  @override
  String get walkReviewTitle => '돌아보기';

  @override
  String get walkReviewWeekly => '주간';

  @override
  String get walkReviewMonthly => '월간';

  @override
  String get walkReviewAutoWeekly => '주가 끝나면 저절로 만들기';

  @override
  String get walkReviewAutoMonthly => '달이 끝나면 저절로 만들기';

  @override
  String get walkReviewAutoHint => '일기 탭을 열 때 하루 한 번, 놓친 기간도 조금 거슬러 만들어요';

  @override
  String get walkReviewAutoNotice =>
      '기간이 끝나면 그 기간 일기 글 전부와 걸음 · 기상 · 머문 곳 이름을 물어보기에 연결한 AI 에 한 번에 보내 글을 만들어요. 좌표 · 사진은 보내지 않아요. 물어보기에서 고른 모델을 써서 비용이 조금 들어요.';

  @override
  String get walkReviewAutoTurnOn => '켜기';

  @override
  String get walkReviewEndedHeader => '지난 기간';

  @override
  String get walkReviewNotYet => '아직 글이 없어요';

  @override
  String get walkReviewLastWeek => '지난주';

  @override
  String get walkReviewLastMonth => '지난달';

  @override
  String walkReviewCardTitle(String period) {
    return '$period 돌아보기';
  }

  @override
  String get walkReviewCardDismiss => '닫기';

  @override
  String get walkReviewStepsHeader => '걸음';

  @override
  String get walkReviewWakeHeader => '기상';

  @override
  String get walkReviewPlacesHeader => '자주 간 곳';

  @override
  String get walkReviewTextHeader => '글';

  @override
  String walkReviewAverageSteps(String steps) {
    return '하루 평균 $steps걸음';
  }

  @override
  String walkReviewGoalDays(int done, int total) {
    return '목표 달성 $done/$total일';
  }

  @override
  String get walkReviewVsLastWeek => '지난주보다';

  @override
  String get walkReviewVsLastMonth => '지난달보다';

  @override
  String get walkReviewNoSteps => '걸음 기록이 없어요';

  @override
  String walkReviewAverageWake(String time) {
    return '평균 $time 기상';
  }

  @override
  String walkReviewWakeDays(int days, int snoozes) {
    return '알람 $days일 · 스누즈 $snoozes번';
  }

  @override
  String get walkReviewNoPlaces => '이름이 붙은 머문 곳이 없어요';

  @override
  String walkReviewPlaceDays(int days) {
    return '$days일';
  }

  @override
  String walkReviewEntries(int count) {
    return '일기 $count편';
  }

  @override
  String walkReviewConsent(String vendor) {
    return '이 기간의 일기 글 전부와 걸음 · 기상 · 머문 곳 이름을 $vendor 에 보내 글을 만들어요. 좌표 · 사진은 보내지 않아요.';
  }

  @override
  String get walkReviewTooLittle => '기록이 더 쌓이면 글이 붙어요(일기 2편 또는 위치 기록 3일)';

  @override
  String get walkReviewWrite => '글 만들기';

  @override
  String get walkReviewRewrite => '다시 쓰기';

  @override
  String get walkReviewSaveAsDiary => '일기로 남기기';

  @override
  String walkReviewMadeWith(String model, String date) {
    return '$model · $date 에 썼어요';
  }

  @override
  String walkReviewEntryChip(String date) {
    return '$date 일기';
  }

  @override
  String get walkReviewEntryChipGone => '지운 일기';

  @override
  String get walkReviewEntryGone => '글을 쓴 뒤 일기가 지워졌어요 — 다시 쓰면 지금 기록으로 고쳐요';

  @override
  String get walkLifeAiNoKey => '물어보기에 AI 를 연결하면 빈 곳을 물어보고 글을 써 줘요';

  @override
  String get walkLifeAiOpenSettings => '설정 열기';

  @override
  String get walkLifeAiConsentAction => '보내도 돼요';

  @override
  String get walkLifeAiRetry => '다시 시도';

  @override
  String get walkLifeAiErrorNetwork => '연결이 불안정해요 — 잠시 뒤 다시 시도해 주세요';

  @override
  String get walkLifeAiErrorInvalidKey => 'AI 키가 거부됐어요 — 설정에서 확인해 주세요';

  @override
  String get walkLifeAiErrorQuota => '크레딧이 부족해요 — 벤더 콘솔에서 확인해 주세요';

  @override
  String get walkLifeAiErrorUnusable => '답을 읽지 못했어요 — 다시 시도해 주세요';

  @override
  String get walkRecapTitleToday => '오늘 되짚기';

  @override
  String get walkRecapTitleYesterday => '어제 되짚기';

  @override
  String walkRecapConsent(String vendor) {
    return '하루 기록(머문 곳 이름 · 시간 · 걸음 · 기상 · 그날 일기)을 $vendor 에 보내 질문과 초안을 만들어요. 좌표 · 사진은 보내지 않아요.';
  }

  @override
  String get walkRecapQuestionsHeader => '빈 곳 채우기';

  @override
  String get walkRecapAsking => '물어볼 것을 고르는 중…';

  @override
  String get walkRecapNoQuestions => '따로 물어볼 게 없어요 — 한 줄만 적어도 초안을 만들어요';

  @override
  String get walkRecapAnswerHint => '짧게 적어 주세요';

  @override
  String get walkRecapSkip => '건너뛰기';

  @override
  String get walkRecapUnskip => '적기';

  @override
  String get walkRecapExtraLabel => '한 줄 더';

  @override
  String get walkRecapExtraHint => '오늘 기억하고 싶은 것';

  @override
  String get walkRecapMakeDraft => '초안 만들기';

  @override
  String get walkRecapJustWrite => '그냥 쓰기';

  @override
  String get walkRecapDraftFailed => '초안을 만들지 못해 적은 글을 그대로 넣었어요';

  @override
  String get walkRecapEmptyFacts => '앱이 모은 기록이 없어요 — 한 줄만 적어도 돼요';

  @override
  String get walkRecapNoLocation => '위치 기록이 꺼져 있어 다닌 곳은 빠졌어요';

  @override
  String walkRecapWake(String time) {
    return '$time 기상';
  }

  @override
  String walkRecapSnoozes(int count) {
    return '스누즈 $count번';
  }

  @override
  String get walkRecapStayUnnamed => '이름 모를 곳';

  @override
  String walkRecapStaySpan(String from, String to, int minutes) {
    return '$from–$to · $minutes분';
  }

  @override
  String get walkRecapEntry => '이미 쓴 일기';

  @override
  String walkRecapSteps(String steps) {
    return '$steps걸음';
  }

  @override
  String walkRecapStepGoal(String goal) {
    return '목표 $goal걸음';
  }

  @override
  String walkRecapCardPlaces(int count) {
    return '다닌 곳 $count';
  }

  @override
  String get walkRecapCardDismiss => '오늘은 닫기';

  @override
  String get commonCancel => '취소';

  @override
  String get commonDelete => '삭제';

  @override
  String get commonRetry => '다시 시도';

  @override
  String get commonShowValue => '보기';

  @override
  String get commonHideValue => '숨기기';

  @override
  String get commonMoreActions => '더보기';

  @override
  String get authSignInDescription => '오늘 하루를 기록하고 이웃과 나눠보세요.';

  @override
  String get authEmailLabel => '이메일';

  @override
  String get authPasswordLabel => '비밀번호';

  @override
  String get authSignIn => '로그인';

  @override
  String get authForgotPassword => '비밀번호를 잊으셨나요?';

  @override
  String get authNoAccountPrompt => '아직 계정이 없으신가요?';

  @override
  String get authSignUp => '회원가입';

  @override
  String get authBrowseFirst => '먼저 둘러보기';

  @override
  String get authSignUpDescription => '이메일과 닉네임만 있으면 바로 시작할 수 있습니다.';

  @override
  String get authNicknameLabel => '닉네임 (2~20자)';

  @override
  String get authPasswordWithRuleLabel => '비밀번호 (8자 이상)';

  @override
  String get authPasswordConfirmLabel => '비밀번호 확인';

  @override
  String get authSignUpSubmit => '가입하기';

  @override
  String get authPasswordResetTitle => '비밀번호 재설정';

  @override
  String get authPasswordResetDescription => '가입한 이메일로 6자리 코드를 보내드립니다.';

  @override
  String get authPasswordResetSendCode => '코드 받기';

  @override
  String get authPasswordResetCodeTitle => '코드 입력';

  @override
  String authPasswordResetCodeDescription(String email) {
    return '$email 주소로 보낸 6자리 코드를 입력하세요.';
  }

  @override
  String get authPasswordResetCodeLabel => '인증 코드';

  @override
  String get authPasswordResetVerify => '확인';

  @override
  String get authPasswordResetChangeEmail => '이메일 다시 입력';

  @override
  String get authNewPasswordTitle => '새 비밀번호';

  @override
  String get authNewPasswordDescription => '앞으로 사용할 비밀번호를 입력하세요.';

  @override
  String get authNewPasswordLabel => '새 비밀번호 (8자 이상)';

  @override
  String get authNewPasswordConfirmLabel => '새 비밀번호 확인';

  @override
  String get authPasswordChangeSubmit => '비밀번호 변경';

  @override
  String get authPasswordChangedTitle => '비밀번호가 변경되었습니다.';

  @override
  String get authPasswordChangedDescription => '새 비밀번호로 다시 로그인하세요.';

  @override
  String get authGoToSignIn => '로그인하러 가기';

  @override
  String get authPasswordShow => '비밀번호 표시';

  @override
  String get authPasswordHide => '비밀번호 숨기기';

  @override
  String get feedLoadFailed => '피드를 불러오지 못했습니다';

  @override
  String get feedLoadFailedDescription => '연결을 확인하고 다시 시도해 주세요.';

  @override
  String get feedComposeTooltip => '새 게시물 작성';

  @override
  String get feedComposeLabel => '작성';

  @override
  String get feedEmptyMessage => '아직 게시물이 없습니다';

  @override
  String get feedEmptyDescription => '첫 게시물을 남겨보세요.';

  @override
  String get feedEmptyAction => '첫 게시물 쓰기';

  @override
  String get feedEndOfList => '모두 확인했습니다';

  @override
  String get guestFeedTitle => '둘러보기';

  @override
  String get guestPromptTitle => '가입하면 반응과 댓글을 남길 수 있어요';

  @override
  String get guestPromptDescription => '이메일과 닉네임만 있으면 됩니다.';

  @override
  String get postEditTitle => '게시물 수정';

  @override
  String get postCreateTitle => '새 게시물';

  @override
  String get postContentLabel => '오늘의 기록';

  @override
  String get postContentHint => '지금 떠오르는 생각을 남겨보세요.';

  @override
  String get postTradeAttached => '판 결과가 함께 올라갑니다';

  @override
  String get postContentRequired => '게시물 내용을 입력하세요.';

  @override
  String get postSaveButton => '저장';

  @override
  String get postSubmitButton => '올리기';

  @override
  String get postCreated => '게시물을 작성했습니다.';

  @override
  String get postUpdated => '게시물을 수정했습니다.';

  @override
  String get postSaveFailed => '게시물을 저장하지 못했습니다.';

  @override
  String get postImagePrepareFailed => '이미지를 준비하지 못했습니다.';

  @override
  String get postDiscardEditTitle => '수정을 취소할까요?';

  @override
  String get postDiscardCreateTitle => '작성 중인 내용을 버릴까요?';

  @override
  String get postDiscardMessage => '입력한 내용은 저장되지 않습니다.';

  @override
  String get postDiscardKeepWriting => '계속 쓰기';

  @override
  String get postDiscardLeave => '나가기';

  @override
  String postImageLimitReached(int count) {
    return '사진은 $count장까지 올릴 수 있습니다';
  }

  @override
  String postAddImages(int count, int max) {
    return '사진 추가 ($count/$max)';
  }

  @override
  String get postRemoveImageTooltip => '사진 삭제';

  @override
  String get postCommentCountTooltip => '댓글';

  @override
  String get postMenuTooltip => '게시물 메뉴';

  @override
  String get postMenuEdit => '수정';

  @override
  String get postMenuReport => '신고';

  @override
  String get postMenuBlockUser => '이 사용자 차단';

  @override
  String get postDeleteConfirmTitle => '게시물을 삭제할까요?';

  @override
  String get postDeleteConfirmMessage => '삭제한 게시물은 되돌릴 수 없습니다.';

  @override
  String get postDeleteSucceeded => '게시물을 삭제했습니다.';

  @override
  String get postDeleteFailed => '게시물을 삭제하지 못했습니다.';

  @override
  String get commentTitle => '댓글';

  @override
  String get commentLoadFailed => '댓글을 불러오지 못했습니다';

  @override
  String get commentEmptyMessage => '첫 댓글을 남겨보세요.';

  @override
  String get commentLoadMoreReplies => '답글 더 보기';

  @override
  String get commentMenuTooltip => '댓글 메뉴';

  @override
  String get commentMenuReport => '신고';

  @override
  String get commentDeletedPlaceholder => '삭제된 댓글입니다';

  @override
  String get commentReply => '답글';

  @override
  String get commentHideReplies => '답글 숨기기';

  @override
  String commentShowReplies(int count) {
    return '답글 $count개 보기';
  }

  @override
  String get commentDeleteConfirmTitle => '댓글을 삭제할까요?';

  @override
  String get commentDeleteConfirmMessage => '삭제한 댓글은 되돌릴 수 없습니다.';

  @override
  String get commentDeleteSucceeded => '댓글을 삭제했습니다.';

  @override
  String get commentDeleteNotAllowed => '삭제할 수 있는 댓글이 아닙니다.';

  @override
  String get commentDeleteFailed => '댓글을 삭제하지 못했습니다.';

  @override
  String commentReplyingTo(String nickname) {
    return '$nickname 님에게 답글';
  }

  @override
  String get commentReplyCancelTooltip => '답글 취소';

  @override
  String get commentInputHint => '댓글 달기';

  @override
  String get commentReplyInputHint => '답글 달기';

  @override
  String get commentSubmitTooltip => '등록';

  @override
  String get commentSignInRequired => '로그인이 필요합니다.';

  @override
  String get commentCreateFailed => '댓글을 남기지 못했습니다.';

  @override
  String get reactionSaveFailed => '감정표현을 남기지 못했습니다.';

  @override
  String get safetyReportSubmitted => '신고가 접수되었습니다';

  @override
  String get safetyBlockConfirmTitle => '이 사용자를 차단할까요?';

  @override
  String get safetyBlockConfirmMessage => '차단하면 이 사용자의 게시물과 댓글이 더 이상 보이지 않습니다.';

  @override
  String get safetyBlockConfirmAction => '차단';

  @override
  String get safetyBlockSucceeded => '차단했습니다.';

  @override
  String get safetyBlockFailed => '차단하지 못했습니다.';

  @override
  String get settingsTitle => '설정';

  @override
  String get settingsProfileEdit => '프로필 편집';

  @override
  String get settingsAccount => '계정 설정';

  @override
  String get settingsTheme => '화면 테마';

  @override
  String get settingsLanguage => '언어';

  @override
  String get settingsBlockedUsers => '차단한 사용자';

  @override
  String get settingsSignOut => '로그아웃';

  @override
  String get settingsSignOutConfirmTitle => '로그아웃할까요?';

  @override
  String get settingsSignOutConfirmMessage => '다시 사용하려면 로그인해야 합니다.';

  @override
  String get themeModeSystem => '시스템 설정';

  @override
  String get themeModeLight => '라이트';

  @override
  String get themeModeDark => '다크';

  @override
  String get languageSystem => '시스템 설정';

  @override
  String get homeTabTrade => '투자';

  @override
  String get homeTabFeed => '홈';

  @override
  String get homeTabChat => '채팅';

  @override
  String get homeTabProfile => '프로필';

  @override
  String get homeTabSettings => '설정';

  @override
  String get chatTitle => '채팅';

  @override
  String get chatLoadFailed => '채팅 목록을 불러오지 못했습니다';

  @override
  String get chatEmptyMessage => '참여 중인 방이 없습니다';

  @override
  String get chatEmptyDescription => '공개방을 찾아 들어가 보세요.';

  @override
  String get chatEmptyAction => '방 탐색하기';

  @override
  String get chatExploreTooltip => '방 탐색';

  @override
  String get chatCreateRoomLabel => '방 만들기';

  @override
  String get chatNoMessagesYet => '아직 대화가 없습니다';

  @override
  String get chatLastMessageImage => '사진';

  @override
  String get chatExploreTitle => '방 탐색';

  @override
  String get chatSearchHint => '방 이름 검색';

  @override
  String get chatExploreEmptyMessage => '공개방이 없습니다';

  @override
  String get chatExploreEmptyDescription => '첫 방을 만들어 보세요.';

  @override
  String get chatExploreNoResult => '검색 결과가 없습니다';

  @override
  String get chatExploreLoadFailed => '방 목록을 불러오지 못했습니다';

  @override
  String get chatJoinTitle => '이 방에서 쓸 이름';

  @override
  String get chatJoinDescription => '방마다 다른 이름을 쓸 수 있습니다.';

  @override
  String get chatJoinNicknameLabel => '방에서 쓸 이름';

  @override
  String get chatJoinAction => '입장';

  @override
  String get chatJoinFailed => '입장하지 못했습니다';

  @override
  String get chatCreateTitle => '방 만들기';

  @override
  String get chatRoomTitleLabel => '방 이름';

  @override
  String get chatRoomDescriptionLabel => '소개 (선택)';

  @override
  String get chatNicknameLabel => '방에서 쓸 이름';

  @override
  String get chatCreateAction => '만들기';

  @override
  String get chatCreateFailed => '방을 만들지 못했습니다';

  @override
  String get chatRoomEmptyMessage => '첫 메시지를 남겨보세요';

  @override
  String get chatRoomLoadFailed => '대화를 불러오지 못했습니다';

  @override
  String get chatComposerHint => '메시지 입력';

  @override
  String get chatSendTooltip => '보내기';

  @override
  String get chatAttachTooltip => '사진 보내기';

  @override
  String get chatRoomMenuTooltip => '방 메뉴';

  @override
  String get chatMenuParticipants => '참여자';

  @override
  String get chatMenuLeave => '방 나가기';

  @override
  String get chatParticipantsTitle => '참여자';

  @override
  String get chatLeaveConfirmTitle => '방에서 나갈까요?';

  @override
  String get chatLeaveConfirmMessage => '나가면 목록에서 사라집니다. 남긴 메시지는 방에 그대로 남습니다.';

  @override
  String get chatLeaveConfirmAction => '나가기';

  @override
  String get chatLeaveFailed => '방에서 나가지 못했습니다';

  @override
  String get chatMessageDelete => '삭제';

  @override
  String get chatMessageReport => '신고';

  @override
  String get chatDeleteConfirmTitle => '메시지를 삭제할까요?';

  @override
  String get chatDeleteConfirmMessage => '삭제한 메시지는 되돌릴 수 없습니다.';

  @override
  String get chatSendFailed => '메시지를 보내지 못했습니다';

  @override
  String get chatSendFailedShort => '전송 실패';

  @override
  String get chatSending => '보내는 중';

  @override
  String get chatRetry => '다시 보내기';

  @override
  String get chatImageLoadFailed => '사진을 불러오지 못했습니다';

  @override
  String get chatImagePrepareFailed => '사진을 준비하지 못했습니다.';

  @override
  String chatSystemJoined(String nickname) {
    return '$nickname 님이 들어왔습니다';
  }

  @override
  String chatSystemLeft(String nickname) {
    return '$nickname 님이 나갔습니다';
  }

  @override
  String chatMemberCount(int count) {
    return '$count명';
  }

  @override
  String chatMemberLimitValue(int count) {
    return '정원 $count명';
  }

  @override
  String get commonSave => '저장';

  @override
  String get profileTitle => '프로필';

  @override
  String get profileUserTitle => '사용자 프로필';

  @override
  String get profileMenuTooltip => '프로필 메뉴';

  @override
  String get profileMenuUnblock => '차단 해제';

  @override
  String get profileLoadFailed => '프로필을 불러오지 못했습니다';

  @override
  String get profileBioEmpty => '자기소개를 작성해보세요';

  @override
  String profileCompletionTitle(int percent) {
    return '프로필 완성 $percent%';
  }

  @override
  String get profileCompletionNickname => '닉네임 정하기';

  @override
  String get profileCompletionAvatar => '프로필 사진 올리기';

  @override
  String get profileCompletionBio => '자기소개 쓰기';

  @override
  String get profileCompletionFirstPost => '첫 게시물 남기기';

  @override
  String get profileCompletionFirstFollow => '마음에 드는 사람 팔로우하기';

  @override
  String get profileEditAction => '프로필 편집';

  @override
  String get profileMessageButton => '메시지';

  @override
  String get profilePostsTitle => '게시물';

  @override
  String get profilePostsReload => '게시물을 다시 불러오기';

  @override
  String get profilePostsEmpty => '아직 게시물이 없습니다';

  @override
  String get profileNicknameChecking => '확인 중…';

  @override
  String get profileNicknameAvailable => '사용할 수 있는 닉네임입니다';

  @override
  String get profileNicknameTaken => '이미 사용 중인 닉네임입니다';

  @override
  String get profileNicknameLabel => '닉네임';

  @override
  String get profileAvatarPickFailed => '프로필 사진을 불러오지 못했습니다.';

  @override
  String get profileEditTitle => '프로필 편집';

  @override
  String get profileSetupTitle => '프로필 꾸미기';

  @override
  String get profileSetupDescription =>
      '사진과 한 줄 소개로 이웃에게 나를 알려보세요. 나중에 설정에서 바꿀 수 있습니다.';

  @override
  String get profileSetupSkip => '나중에';

  @override
  String get profileSetupContinue => '계속';

  @override
  String get profileSaveFailed => '프로필을 저장하지 못했습니다';

  @override
  String get profileSaveSucceeded => '프로필을 저장했습니다';

  @override
  String get profileChoosePhoto => '사진 선택';

  @override
  String get profileBioLabel => '자기소개';

  @override
  String get safetyUnblockAction => '차단 해제';

  @override
  String get safetyUnblockSucceeded => '차단을 해제했습니다.';

  @override
  String get safetyUnblockFailed => '차단을 해제하지 못했습니다.';

  @override
  String get safetyReportTitle => '신고';

  @override
  String get safetyReportFailed => '신고를 접수하지 못했습니다';

  @override
  String get safetyReportDetailLabel => '상세 설명 (선택)';

  @override
  String get safetyReportDetailHint => '무엇이 문제인지 적어주세요';

  @override
  String get safetyReportAction => '신고하기';

  @override
  String get safetyReportReasonSpam => '스팸 또는 광고';

  @override
  String get safetyReportReasonAbuse => '욕설 또는 혐오 표현';

  @override
  String get safetyReportReasonSexual => '음란물 또는 선정적인 내용';

  @override
  String get safetyReportReasonViolence => '폭력 또는 위협';

  @override
  String get safetyReportReasonOther => '기타';

  @override
  String get safetyBlockedUsersTitle => '차단한 사용자';

  @override
  String get safetyBlockedUsersLoadFailed => '차단 목록을 불러오지 못했습니다';

  @override
  String get safetyBlockedUsersEmpty => '차단한 사용자가 없습니다';

  @override
  String get accountSettingsTitle => '계정 설정';

  @override
  String get accountPasswordChange => '비밀번호 변경';

  @override
  String get accountDelete => '회원 탈퇴';

  @override
  String get accountDeleteSubtitle => '계정과 모든 기록이 즉시 삭제됩니다';

  @override
  String get accountDeleteFailed => '탈퇴하지 못했습니다. 다시 시도해 주세요.';

  @override
  String get accountDeleteConfirmTitle => '정말 탈퇴할까요?';

  @override
  String get accountDeleteConfirmMessage =>
      '계정과 함께 아래가 모두 삭제되며 되돌릴 수 없습니다.\n\n· 프로필과 프로필 사진\n· 작성한 게시물과 사진\n· 남긴 댓글과 감정표현';

  @override
  String accountDeleteConfirmMessageCounted(int postCount, int commentCount) {
    return '계정과 함께 아래가 모두 삭제되며 되돌릴 수 없습니다.\n\n· 프로필과 프로필 사진\n· 작성한 게시물 $postCount개와 사진\n· 남긴 댓글 $commentCount개와 감정표현';
  }

  @override
  String get accountDeleteConfirmAction => '탈퇴';

  @override
  String get passwordChangeTitle => '비밀번호 변경';

  @override
  String get passwordChangeSucceeded => '비밀번호를 변경했습니다';

  @override
  String get passwordChangeFailed => '비밀번호를 변경하지 못했습니다';

  @override
  String get passwordChangeNewLabel => '새 비밀번호';

  @override
  String get passwordChangeConfirmLabel => '새 비밀번호 확인';

  @override
  String get passwordChangeAction => '변경';

  @override
  String get validationEmailRequired => '이메일을 입력하세요';

  @override
  String get validationEmailInvalid => '이메일 형식이 올바르지 않습니다';

  @override
  String get validationPasswordRequired => '비밀번호를 입력하세요';

  @override
  String get validationPasswordTooShort => '비밀번호는 8자 이상이어야 합니다';

  @override
  String get validationPasswordConfirmationRequired => '비밀번호를 한 번 더 입력하세요';

  @override
  String get validationPasswordMismatch => '비밀번호가 일치하지 않습니다';

  @override
  String get validationNicknameRequired => '닉네임을 입력하세요';

  @override
  String get validationNicknameTooShort => '닉네임은 2자 이상이어야 합니다';

  @override
  String get validationNicknameTooLong => '닉네임은 20자 이하여야 합니다';

  @override
  String get validationOtpRequired => '코드를 입력하세요';

  @override
  String get validationOtpInvalid => '6자리 숫자를 입력하세요';

  @override
  String get failureNetwork => '네트워크에 연결할 수 없습니다';

  @override
  String get failureAuth => '인증에 실패했습니다';

  @override
  String get failureForbidden => '권한이 없습니다';

  @override
  String get failureNotFound => '대상을 찾을 수 없습니다';

  @override
  String get failureValidation => '입력값을 확인하세요';

  @override
  String get failureServer => '서버 오류가 발생했습니다';

  @override
  String get failureUnknown => '알 수 없는 오류가 발생했습니다';

  @override
  String get failureInvalidCredentials => '이메일 또는 비밀번호가 올바르지 않습니다';

  @override
  String get failureSignInFailed => '로그인에 실패했습니다';

  @override
  String get failureSignUpFailed => '가입에 실패했습니다';

  @override
  String get failureEmailAlreadyRegistered => '이미 가입된 이메일입니다';

  @override
  String get failureWeakPassword => '비밀번호가 너무 단순합니다';

  @override
  String get failureSamePassword => '이전과 다른 비밀번호를 입력하세요';

  @override
  String get failureOtpExpired => '코드가 만료되었습니다. 다시 요청하세요';

  @override
  String get failureRateLimited => '요청이 너무 잦습니다. 잠시 후 다시 시도하세요';

  @override
  String get failureDuplicateValue => '이미 사용 중인 값입니다';

  @override
  String get failureConstraintViolation => '입력값이 조건을 만족하지 않습니다';

  @override
  String get failureReferencedTargetMissing => '참조 대상이 존재하지 않습니다';

  @override
  String get failureForbiddenOrDeleted => '권한이 없거나 삭제된 대상입니다';

  @override
  String get failureNicknameLength => '닉네임은 2자 이상 20자 이하여야 합니다';

  @override
  String get failureBioTooLong => '자기소개는 200자 이하여야 합니다';

  @override
  String get failurePostContentLength => '게시물은 1자 이상 500자 이하여야 합니다';

  @override
  String get failureCommentContentLength => '댓글은 1자 이상 300자 이하여야 합니다';

  @override
  String get failureUnsupportedReaction => '지원하지 않는 감정표현입니다';

  @override
  String get failureReportAlreadySubmitted => '이미 신고한 항목입니다';

  @override
  String get failureReportDetailTooLong => '상세 설명은 500자 이하여야 합니다';

  @override
  String get failureReportSelfNotAllowed => '자기 자신은 신고할 수 없습니다';

  @override
  String get failureBlockSelfNotAllowed => '자기 자신은 차단할 수 없습니다';

  @override
  String get failureBlockAlreadyExists => '이미 차단한 사용자입니다';

  @override
  String get failureNestedReplyNotAllowed => '답글에는 답글을 달 수 없습니다';

  @override
  String get failureReplyToDeletedCommentNotAllowed => '삭제된 댓글에는 답글을 달 수 없습니다';

  @override
  String get failureReplyParentPostMismatch => '부모 댓글이 다른 게시물의 댓글입니다';

  @override
  String get failureReplyParentMissing => '부모 댓글이 없습니다';

  @override
  String get failureReportTargetMissing => '신고할 대상이 없습니다';

  @override
  String get failureReportOwnPostNotAllowed => '내 게시물은 신고할 수 없습니다';

  @override
  String get failureReportOwnCommentNotAllowed => '내 댓글은 신고할 수 없습니다';

  @override
  String get failureCommentNotAllowed => '이 게시물에는 댓글을 달 수 없습니다';

  @override
  String get failureAuthenticationRequired => '로그인이 필요합니다';

  @override
  String get failureOperationInProgress => '이미 처리 중입니다';

  @override
  String get failureCommentsRangeInvalid => '올바른 댓글 조회 범위가 아닙니다';

  @override
  String get failureCommentCursorInvalid => '잘못된 댓글 커서입니다';

  @override
  String get failureCommentContentRequired => '댓글 내용을 입력해 주세요';

  @override
  String get failureCommentTooLong => '댓글은 300자까지 쓸 수 있습니다';

  @override
  String get failureCommentDeleteTargetMissing => '삭제할 댓글을 찾을 수 없습니다';

  @override
  String get failureRoomTitleRequired => '방 이름을 입력하세요';

  @override
  String get failureRoomTitleTooLong => '방 이름은 30자 이하여야 합니다';

  @override
  String get failureRoomDescriptionTooLong => '소개는 200자 이하여야 합니다';

  @override
  String get failureRoomMemberLimitInvalid => '정원은 2명 이상 500명 이하여야 합니다';

  @override
  String get failureRoomNicknameTooShort => '방에서 쓸 이름은 2자 이상이어야 합니다';

  @override
  String get failureRoomNicknameTooLong => '방에서 쓸 이름은 20자 이하여야 합니다';

  @override
  String get failureMessageContentRequired => '보낼 내용을 입력하세요';

  @override
  String get failureMessageTooLong => '메시지는 1000자 이하여야 합니다';

  @override
  String get failureFeedRangeInvalid => '올바른 피드 조회 범위가 아닙니다';

  @override
  String get failureFeedCursorInvalid => '잘못된 피드 커서입니다';

  @override
  String get failureFeedNotLoaded => '목록을 먼저 읽어야 합니다';

  @override
  String get failurePostNotFound => '게시물을 찾을 수 없습니다';

  @override
  String get failureMessageCursorInvalid => '잘못된 메시지 커서입니다';

  @override
  String get failureRoomCursorInvalid => '잘못된 방 커서입니다';

  @override
  String get failurePostIdRequired => '게시물 식별자가 필요합니다';

  @override
  String get failurePostContentRequired => '게시물 내용을 입력하세요';

  @override
  String get failurePostTooLong => '게시물은 500자 이하여야 합니다';

  @override
  String get failurePostImageLimit => '사진은 5장까지 첨부할 수 있습니다';

  @override
  String get failureAvatarUploadFailed => '프로필 사진을 업로드하지 못했습니다.';

  @override
  String get failureInvalidData => '올바르지 않은 데이터를 받았습니다';

  @override
  String get reactionLike => '좋아요';

  @override
  String get reactionDislike => '싫어요';

  @override
  String avatarSemanticsLabel(String nickname) {
    return '$nickname 프로필 사진';
  }

  @override
  String get feedTabAll => '전체';

  @override
  String get feedTabFollowing => '팔로잉';

  @override
  String get feedFollowingEmptyMessage => '팔로우한 사람이 없습니다';

  @override
  String get feedFollowingEmptyDescription => '마음에 드는 사람을 팔로우하면 여기에 글이 모입니다.';

  @override
  String get feedFollowingEmptyAction => '사람 둘러보기';

  @override
  String get followAction => '팔로우';

  @override
  String get followFollowingAction => '팔로잉';

  @override
  String get followMutualAction => '맞팔로우';

  @override
  String get followFailed => '팔로우하지 못했습니다';

  @override
  String get followUnfollowFailed => '팔로우를 해제하지 못했습니다';

  @override
  String get followFollowersLabel => '팔로워';

  @override
  String get followFollowingsLabel => '팔로잉';

  @override
  String get followFollowersTitle => '팔로워';

  @override
  String get followFollowingsTitle => '팔로잉';

  @override
  String get followFollowersEmpty => '아직 팔로워가 없습니다';

  @override
  String get followFollowingsEmpty => '아직 팔로우한 사람이 없습니다';

  @override
  String get followListLoadFailed => '목록을 불러오지 못했습니다';

  @override
  String get failureFollowUserIdRequired => '사용자 식별자가 필요합니다';

  @override
  String get failureFollowRangeInvalid => '올바른 팔로우 조회 범위가 아닙니다';

  @override
  String get failureFollowCursorInvalid => '잘못된 팔로우 커서입니다';

  @override
  String get failureFollowBlocked => '지금은 팔로우할 수 없습니다';

  @override
  String get failureRoomFull => '정원이 가득 찬 방입니다';

  @override
  String get failureRoomNotFound => '없는 방입니다';

  @override
  String get failureDirectChatNotAllowed => '대화를 시작할 수 없습니다';

  @override
  String get failureDirectChatSelfNotAllowed => '자기 자신과는 대화할 수 없습니다';

  @override
  String get failureChatSendNotAllowed => '메시지를 보낼 수 없습니다';

  @override
  String get failureReportOwnMessageNotAllowed => '내 메시지는 신고할 수 없습니다';

  @override
  String get failureTradeSessionAlreadyActive => '진행 중인 판이 있습니다';

  @override
  String get failureTradeSessionNotFound => '판을 찾을 수 없습니다';

  @override
  String get failureTradeSessionFinished => '이미 끝난 판입니다';

  @override
  String get failureTradeInsufficientCash => '잔고가 부족합니다';

  @override
  String get failureTradeInsufficientQuantity => '보유 수량이 부족합니다';

  @override
  String get failureTradeQuantityInvalid => '수량은 0보다 커야 합니다';

  @override
  String get failureTradeSessionNotShareable => '끝난 판만 공유할 수 있습니다';

  @override
  String get failureCommuteNotConfigured => '집과 회사 역을 먼저 설정해 주세요';

  @override
  String get failureLocationPermissionDenied => '위치 권한을 사용할 수 없습니다';

  @override
  String get failureLocationServiceDisabled => '위치 서비스가 꺼져 있습니다';

  @override
  String get failureLocationStreamFailed => '위치를 받아 오지 못하고 있습니다';

  @override
  String get failureLocationTimeout => '현재 위치를 가져오지 못했습니다';

  @override
  String get failureRouteSearchFailed => '통근 경로를 찾지 못했습니다';

  @override
  String get tradeHomeTitle => '모의투자';

  @override
  String get tradeStart => '새 판 시작';

  @override
  String get tradeResume => '이어하기';

  @override
  String tradeStepOf(int step, int total) {
    return '$step / $total';
  }

  @override
  String get tradeEquity => '평가액';

  @override
  String get tradePastSessions => '지난 판';

  @override
  String get tradeEmptyTitle => '아직 해본 판이 없습니다';

  @override
  String get tradeEmptyDescription => '과거 시세를 하루씩 넘기며 매매해 보세요';

  @override
  String get tradeResultTitle => '결과';

  @override
  String get tradeReturn => '수익률';

  @override
  String get tradeBuyHold => '보유만 했을 때';

  @override
  String get tradeMaxDrawdown => '최대낙폭';

  @override
  String get tradeCount => '매매 횟수';

  @override
  String tradeCountValue(int count) {
    return '$count회';
  }

  @override
  String tradeBeatBuyHold(String diff) {
    return '보유보다 $diff 나았습니다';
  }

  @override
  String tradeLostToBuyHold(String diff) {
    return '보유보다 $diff 못했습니다';
  }

  @override
  String get tradeResultNotReady => '아직 끝나지 않은 판입니다';

  @override
  String get tradeShare => '공유하기';

  @override
  String tradeCardBuyHold(String pct) {
    return '보유만 했을 때 $pct';
  }

  @override
  String tradeCardMaxDrawdown(String pct) {
    return '최대낙폭 $pct';
  }

  @override
  String tradeCardCount(int count) {
    return '매매 $count회';
  }

  @override
  String get tradeSessionTitle => '모의투자';

  @override
  String get tradeFinishNow => '청산하고 끝내기';

  @override
  String get tradeFinishConfirmTitle => '지금 끝낼까요?';

  @override
  String get tradeFinishConfirmMessage =>
      '보유 수량을 현재가로 모두 팔고 결과를 봅니다. 되돌릴 수 없습니다.';

  @override
  String get tradeCash => '현금';

  @override
  String get tradeQuantity => '보유 수량';

  @override
  String get tradeCurrentReturn => '현재 수익률';

  @override
  String get tradeCurrentPrice => '현재가';

  @override
  String tradeChartSemantics(
    int visibleCount,
    int totalCount,
    String currentPrice,
  ) {
    return '총 $totalCount개 봉 중 $visibleCount개 공개, 현재가 $currentPrice';
  }

  @override
  String tradeChartEmptySemantics(int totalCount) {
    return '아직 공개된 봉이 없습니다. 전체 $totalCount개';
  }

  @override
  String get tradeBuy => '매수';

  @override
  String get tradeSell => '매도';

  @override
  String get tradeNextDay => '다음 날';

  @override
  String get tradeByAmount => '금액';

  @override
  String get tradeByQuantity => '수량';

  @override
  String get tradeExpectedQuantity => '예상 수량';

  @override
  String get tradeExpectedProceeds => '예상 수령액';

  @override
  String get tradeFee => '수수료';

  @override
  String get tradeRemainingCash => '주문 후 현금';

  @override
  String get tradeRemainingQuantity => '주문 후 보유 수량';

  @override
  String get tradeConfirmOrder => '주문하기';

  @override
  String get tradeInvalidNumber => '올바른 숫자를 입력해 주세요';

  @override
  String get tradeQuantityMustBePositive => '0보다 큰 값을 입력해 주세요';

  @override
  String get tradeOrderPlaced => '주문이 체결됐습니다';

  @override
  String tradeFractionLabel(int pct) {
    return '$pct%';
  }

  @override
  String get commuteSettingsTitle => '통근 설정';

  @override
  String get commuteSettingsDescription => '집과 회사에서 가까운 역을 선택하세요';

  @override
  String get commuteHomeStation => '집 역';

  @override
  String get commuteWorkStation => '회사 역';

  @override
  String get commuteStationNotSet => '역을 선택해 주세요';

  @override
  String get commuteStationSearchTitle => '역 검색';

  @override
  String get commuteStationSearchHint => '역 이름을 입력하세요';

  @override
  String get commuteStationSearchPrompt => '역 이름을 검색해 주세요';

  @override
  String get commuteStationSearchEmpty => '검색 결과가 없습니다';

  @override
  String get commuteAppTitle => '통근 시간';

  @override
  String get commuteDirectionToWork => '출근';

  @override
  String get commuteDirectionToHome => '퇴근';

  @override
  String get commuteCurrentLocationOrigin => '현 위치 기준';

  @override
  String get commuteHomeFallbackOrigin => '집 기준 · 위치를 못 가져왔어요';

  @override
  String get commuteWorkFallbackOrigin => '회사 기준 · 위치를 못 가져왔어요';

  @override
  String get commuteModeSubway => '지하철';

  @override
  String get commuteModeBus => '버스';

  @override
  String get commuteModeBest => '최적';

  @override
  String commuteDurationMinutes(int minutes) {
    return '$minutes분';
  }

  @override
  String commuteTransferCount(int count) {
    return '환승 $count회';
  }

  @override
  String get commuteSettingsRequiredTitle => '통근 역 설정이 필요해요';

  @override
  String get commuteSettingsRequiredDescription => '집과 회사 역을 먼저 선택해 주세요';

  @override
  String get commuteOpenSettings => '설정하기';

  @override
  String get commuteOpenSettingsTooltip => '통근 설정';

  @override
  String get walkAppTitle => 'Life Log';

  @override
  String get walkToday => '오늘';

  @override
  String walkStepsCount(String steps) {
    return '$steps 걸음';
  }

  @override
  String walkGoalOf(String goal) {
    return '목표 $goal';
  }

  @override
  String walkGoalRemaining(String steps) {
    return '목표까지 $steps';
  }

  @override
  String walkGoalExceeded(String steps) {
    return '목표보다 $steps 더 걸었어요';
  }

  @override
  String get walkGoalReached => '달성';

  @override
  String walkGoalDaysReached(int reached, int total) {
    return '달성 $reached/$total일';
  }

  @override
  String walkGoalOfPercent(int percent) {
    return '목표 $percent%';
  }

  @override
  String walkGoalRingSemantics(String steps, String goal, int percent) {
    return '오늘 $steps, 목표 $goal의 $percent%';
  }

  @override
  String walkTodayCompactGoal(String goal, int percent) {
    return '목표 $goal · $percent%';
  }

  @override
  String get walkTodayExpand => '펼치기';

  @override
  String get walkGoalLine => '목표';

  @override
  String get walkSettingsStepGoal => '하루 목표';

  @override
  String get walkSettingsStepGoalSection => '목표';

  @override
  String get walkSettingsStepGoalSave => '저장';

  @override
  String get walkTabWeek => '주간';

  @override
  String get walkTabMonth => '월간';

  @override
  String get walkTabHistory => '기록';

  @override
  String get walkTotalSteps => '합계';

  @override
  String get walkAverageSteps => '일평균';

  @override
  String get walkPreviousPeriod => '이전';

  @override
  String get walkNextPeriod => '다음';

  @override
  String get walkHealthConnectMissing => 'Health Connect 가 필요해요';

  @override
  String get walkHealthConnectMissingDescription =>
      '폰의 헬스 앱이 기록한 걸음을 Health Connect 에서 읽어요';

  @override
  String get walkInstall => '설치하기';

  @override
  String get walkHealthConnectUpdate => 'Health Connect 를 업데이트해 주세요';

  @override
  String get walkUpdate => '업데이트하기';

  @override
  String get walkPermissionNeeded => '걸음 기록을 읽을 권한이 필요해요';

  @override
  String get walkPermissionDescription => '걸음 수를 읽기만 하고 저장하거나 보내지 않아요';

  @override
  String get walkGrantPermission => '권한 허용';

  @override
  String get walkOpenSettings => '설정 열기';

  @override
  String get walkLoadFailed => '기록을 불러오지 못했어요';

  @override
  String get walkAlarmDefaultTitle => '알람';

  @override
  String get walkAlarmStop => '알람 끄기';

  @override
  String walkAlarmSnooze(int minutes) {
    return '$minutes분 뒤 다시 울림';
  }

  @override
  String get walkReminderSoonTitle => '곧 알람이 울려요';

  @override
  String walkReminderSoonBody(String time, String label) {
    return '$time $label';
  }

  @override
  String get walkReminderTurnOffOnce => '이번만 끄기';

  @override
  String get walkReminderHolidayTitle => '공휴일에 울리는 알람';

  @override
  String walkReminderHolidayBody(String date, String name, String time) {
    return '$date($name) $time 알람이 공휴일에 울려요';
  }

  @override
  String walkReminderHolidayBodyNoName(String date, String time) {
    return '$date $time 알람이 공휴일에 울려요';
  }

  @override
  String get walkReminderSkip => '다음 알람 건너뛰기';

  @override
  String get walkReminderRing => '울리기';

  @override
  String get walkAlarmRingSettings => '울림 설정';

  @override
  String get walkAlarmSoundSettings => '소리';

  @override
  String get walkAlarmSettingOn => '켬';

  @override
  String get walkAlarmSettingOff => '끔';

  @override
  String get walkAlarmVolume => '볼륨';

  @override
  String walkAlarmPercent(int percent) {
    return '$percent%';
  }

  @override
  String get walkAlarmFade => '점점 커지기';

  @override
  String get walkAlarmFadeOff => '끔';

  @override
  String walkAlarmSeconds(int seconds) {
    return '$seconds초';
  }

  @override
  String get walkAlarmSnoozeInterval => '스누즈 간격';

  @override
  String get walkAlarmSnoozeLimit => '스누즈 횟수';

  @override
  String get walkAlarmSnoozeUnlimited => '무제한';

  @override
  String walkAlarmTimes(int count) {
    return '$count회';
  }

  @override
  String get walkAlarmAutoStop => '자동 멈춤';

  @override
  String get walkAlarmAutoStopNever => '안 함';

  @override
  String walkAlarmMinutes(int minutes) {
    return '$minutes분';
  }

  @override
  String get walkAlarmRemindBefore => '30분 전에 알려 주기';

  @override
  String get walkAlarmRemindBeforeHint => '알림에서 이번만 끌 수 있어요';

  @override
  String get walkAlarmSkipNext => '다음 알람 건너뛰기';

  @override
  String get walkAlarmUnskip => '건너뛰기 취소';

  @override
  String get walkAlarmSkipped => '건너뜀';

  @override
  String get walkAlarmHolidayChip => '공휴일';

  @override
  String get walkSettingsHolidayReminder => '공휴일 미리 알림';

  @override
  String get walkSettingsHolidaySection => '공휴일';

  @override
  String get walkSettingsHolidayReminderDescription =>
      '반복 알람이 공휴일에 울리면 하루 전에 알려요';

  @override
  String get walkSettingsHolidaySource => '공휴일 출처';

  @override
  String walkSettingsHolidaySourceDevice(String name) {
    return '폰 캘린더: $name';
  }

  @override
  String get walkSettingsHolidaySourceDeviceUnnamed => '폰 캘린더';

  @override
  String walkSettingsHolidaySourceBundled(String firstYear, String lastYear) {
    return '내장 표 $firstYear–$lastYear';
  }

  @override
  String get walkSettingsCalendarGranted => '캘린더 허용됨';

  @override
  String get walkSettingsCalendarNeedsPermission => '캘린더 허용 필요 ›';

  @override
  String get walkShellTabDiary => '일기';

  @override
  String get walkDiaryDailyStoryTitle => '일상';

  @override
  String get walkDiarySeeAll => '모두 보기';

  @override
  String get walkDiaryAllStories => '모든 스토리';

  @override
  String get walkDiaryPastStories => '지난 스토리';

  @override
  String get walkDiaryPlayFromStart => '처음부터 보기';

  @override
  String get walkDiaryPlay => '▶ 보기';

  @override
  String walkDiaryStoryStats(int entries, int photos) {
    return '기록 $entries · 사진 $photos';
  }

  @override
  String get walkDiaryEmpty => '아직 기록이 없어요';

  @override
  String get walkDiaryEmptyHint => '＋ 를 눌러 첫 기록을 남겨 보세요';

  @override
  String get walkDiaryToday => '오늘';

  @override
  String get walkDiaryYesterday => '어제';

  @override
  String get walkDiaryNow => '지금';

  @override
  String get walkDiaryOngoing => '진행 중';

  @override
  String walkDiaryStoryPeriod(String start, String end) {
    return '$start ~ $end';
  }

  @override
  String get walkDiaryShowMore => '더 보기';

  @override
  String walkDiaryPlace(String name) {
    return '📍 $name';
  }

  @override
  String walkDiaryTag(String name) {
    return '#$name';
  }

  @override
  String walkDiaryMediaPosition(int index, int count) {
    return '$index/$count';
  }

  @override
  String get walkDiaryLoadError => '기록을 불러오지 못했어요';

  @override
  String get walkAlarmEmpty => '알람이 없어요';

  @override
  String get walkAlarmEmptyDescription => '+ 를 눌러 기상 알람을 추가하세요';

  @override
  String get walkAlarmLongPressHint => '알람을 길게 누르면 복제 · 건너뛰기 · 삭제할 수 있어요';

  @override
  String get walkAlarmSoundDefaultSection => '기본';

  @override
  String get walkAlarmAdd => '알람 추가';

  @override
  String get walkAlarmNextTitle => '다음 알람';

  @override
  String walkAlarmIn(String duration) {
    return '$duration 뒤';
  }

  @override
  String get walkAlarmNoneEnabled => '켜진 알람이 없어요';

  @override
  String get walkAlarmNoneScheduled => '예약된 알람이 없어요';

  @override
  String get walkAlarmNoneScheduledHint => '권한을 확인하세요';

  @override
  String get walkAlarmLoadFailed => '알람을 불러오지 못했어요';

  @override
  String get walkAlarmDayToday => '오늘';

  @override
  String get walkAlarmDayTomorrow => '내일';

  @override
  String walkAlarmRingsIn(String duration) {
    return '$duration 뒤에 울려요';
  }

  @override
  String get walkAlarmSavedPausedOut => '쉬는 기간이라 울리지 않아요';

  @override
  String get walkAlarmPausedOutRow => '쉬는 중';

  @override
  String walkAlarmDurationMinutes(int minutes) {
    return '$minutes분';
  }

  @override
  String walkAlarmDurationHours(int hours) {
    return '$hours시간';
  }

  @override
  String walkAlarmDurationHoursMinutes(int hours, int minutes) {
    return '$hours시간 $minutes분';
  }

  @override
  String walkAlarmDurationDays(int days) {
    return '$days일';
  }

  @override
  String walkAlarmDurationDaysHours(int days, int hours) {
    return '$days일 $hours시간';
  }

  @override
  String get walkAlarmPermissionWarning => '알람이 울리지 않을 수 있어요';

  @override
  String get walkAlarmPermissionWarningAction => '알람 설정에서 권한을 확인하세요';

  @override
  String get walkAlarmRepeatDaily => '매일';

  @override
  String get walkAlarmRepeatWeekdays => '평일';

  @override
  String get walkAlarmRepeatWeekends => '주말';

  @override
  String get walkAlarmRepeatOnce => '1회';

  @override
  String get walkAlarmEdit => '알람 수정';

  @override
  String get walkAlarmSound => '알람음';

  @override
  String get walkAlarmSoundSystem => '시스템 기본';

  @override
  String get walkAlarmSoundBundledSection => '앱 소리';

  @override
  String get walkAlarmSoundDeviceSection => '기기 알람음';

  @override
  String get walkAlarmSoundBeep => '비프';

  @override
  String get walkAlarmSoundMorning => '아침 차임';

  @override
  String get walkAlarmSoundMarimba => '마림바';

  @override
  String get walkAlarmSoundClassic => '클래식 벨';

  @override
  String get walkAlarmSoundBirds => '새소리';

  @override
  String get walkAlarmSoundSelect => '선택';

  @override
  String get walkAlarmSoundDeviceUnavailable => '기기 알람음을 불러오지 못했어요';

  @override
  String get walkAlarmSoundImportFailed => '이 알람음을 쓸 수 없어요';

  @override
  String get walkAlarmSoundFileSection => '내 파일';

  @override
  String get walkAlarmSoundPickFile => '파일에서 고르기';

  @override
  String get walkAlarmSoundFileDefaultTitle => '내 파일';

  @override
  String get walkAlarmSoundFileFailed => '이 파일은 알람음으로 쓸 수 없어요';

  @override
  String walkAlarmDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '알람 $count개를 삭제했어요',
      one: '알람을 삭제했어요',
    );
    return '$_temp0';
  }

  @override
  String get walkAlarmUndo => '되돌리기';

  @override
  String walkAlarmRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '알람 $count개를 되돌렸어요',
      one: '알람을 되돌렸어요',
    );
    return '$_temp0';
  }

  @override
  String get walkAlarmRestoredExpired => '울릴 시각이 지난 알람은 꺼진 채로 되돌렸어요';

  @override
  String get walkAlarmRestoredUnscheduled =>
      '알람은 되돌렸지만 예약하지 못했어요. 앱을 다시 열면 다시 예약해요';

  @override
  String get walkAlarmRestoreFailed => '알람을 되돌리지 못했어요';

  @override
  String get walkAlarmDuplicate => '복제';

  @override
  String get walkAlarmPause => '알람 쉬기';

  @override
  String get walkAlarmPauseDescription => '고른 기간에는 모든 알람이 울리지 않아요. 스위치는 그대로예요.';

  @override
  String get walkAlarmPauseToday => '오늘만';

  @override
  String get walkAlarmPauseUntilTomorrow => '내일까지';

  @override
  String get walkAlarmPauseWeekend => '이번 주말';

  @override
  String get walkAlarmPausePickDates => '날짜 고르기';

  @override
  String walkAlarmPausedUntil(String until) {
    return '$until까지 알람을 쉬어요';
  }

  @override
  String walkAlarmPausedRange(String from, String until) {
    return '$from부터 $until까지 알람을 쉬어요';
  }

  @override
  String get walkAlarmPauseStop => '그만 쉬기';

  @override
  String get walkAlarmHistory => '울림 기록';

  @override
  String get walkAlarmHistoryEmpty => '아직 기록이 없어요';

  @override
  String get walkAlarmHistoryEmptyHint => '알람이 울리고 꺼지면 여기에 30일 동안 남아요';

  @override
  String get walkAlarmHistoryLoadFailed => '기록을 불러오지 못했어요';

  @override
  String walkAlarmHistoryRang(String time) {
    return '$time 울림';
  }

  @override
  String walkAlarmHistorySnoozes(int count) {
    return '스누즈 $count번';
  }

  @override
  String walkAlarmHistoryStopped(String time) {
    return '$time 끔';
  }

  @override
  String walkAlarmHistoryAutoStopped(String time) {
    return '$time 자동 멈춤';
  }

  @override
  String get walkAlarmHistoryDeleted => '지운 알람';

  @override
  String get walkAlarmSaveFailed => '알람을 저장하지 못했어요';

  @override
  String get walkAlarmKindTitle => '어떤 알람을 만들까요';

  @override
  String get walkAlarmKindOneShot => '한 번';

  @override
  String get walkAlarmKindOneShotHint => '지금부터 얼마 뒤에 울려요';

  @override
  String get walkAlarmKindRepeat => '반복';

  @override
  String get walkAlarmKindRepeatHint => '정한 요일마다 울려요';

  @override
  String get walkAlarmNewOneShot => '한 번 알람';

  @override
  String get walkAlarmNewRepeat => '반복 알람';

  @override
  String walkAlarmAfter(String duration) {
    return '$duration 뒤';
  }

  @override
  String walkAlarmRingsAtChip(String time) {
    return '$time에 울림';
  }

  @override
  String walkAlarmWheelHourSemantics(int hour) {
    return '$hour시';
  }

  @override
  String walkAlarmAddHour(int hours) {
    return '+$hours시간';
  }

  @override
  String walkAlarmAddMinutes(int minutes) {
    return '+$minutes분';
  }

  @override
  String get walkAlarmReset => '초기화';

  @override
  String get walkAlarmNeedTime => '시간을 더해 주세요';

  @override
  String get walkAlarmNeedDays => '요일을 골라 주세요';

  @override
  String get walkAlarmPickTimeConfirm => '이 시각으로';

  @override
  String get walkAlarmPresetEveryday => '매일';

  @override
  String get walkAlarmPresetWeekdays => '평일';

  @override
  String get walkAlarmPresetWeekend => '주말';

  @override
  String get walkAlarmTitle => '제목';

  @override
  String get walkAlarmTitleHint => '예: 출근';

  @override
  String get walkAlarmAiFillHint => '예: 평일 아침 7시 출근';

  @override
  String walkChatAlarmFormOpen(String summary) {
    return '알람 만들기 열기 — $summary';
  }

  @override
  String walkChatAlarmFormSaved(String summary) {
    return '저장함 — $summary';
  }

  @override
  String get walkAlarmSilentWhenMuted => '무음 · 진동 모드에선 진동만';

  @override
  String get walkAlarmSilentWhenMutedHint => '폰이 무음이나 진동 모드면 소리 없이 진동으로 울려요';

  @override
  String walkAlarmOneShotRow(String remaining) {
    return '한 번 · $remaining';
  }

  @override
  String get walkSettingsPermissions => '권한';

  @override
  String get walkSettingsNotification => '알림';

  @override
  String get walkSettingsNotificationDescription => '알람 알림과 끄기 버튼을 보여줘요';

  @override
  String get walkSettingsExactAlarm => '정확한 알람';

  @override
  String get walkSettingsExactAlarmDescription => '정한 시각에 정확히 울려요';

  @override
  String get walkSettingsFullScreen => '전체 화면 알림';

  @override
  String get walkSettingsFullScreenDescription => '잠금 화면에서 알람 화면을 띄워요';

  @override
  String get walkSettingsHealthConnect => 'Health Connect';

  @override
  String get walkSettingsHealthConnectDescription => '걸음 기록을 읽어요';

  @override
  String get walkSettingsGranted => '허용됨';

  @override
  String get walkSettingsNeedsPermission => '허용 필요 ›';

  @override
  String get walkSettingsNeedsInstall => '설치 필요 ›';

  @override
  String get walkSettingsNeedsUpdate => '업데이트 필요 ›';

  @override
  String get walkSettingsThemeSystem => '시스템 설정';

  @override
  String get walkSettingsThemeLight => '라이트';

  @override
  String get walkSettingsThemeDark => '다크';

  @override
  String get failureWalkDogRequired => '함께 산책한 반려견을 선택해 주세요';

  @override
  String get failureWalkTrackingAlreadyActive => '이미 진행 중인 산책이 있습니다';

  @override
  String get failureWalkNotFound => '산책 기록을 찾을 수 없습니다';

  @override
  String get failureWalkPhotoSaveFailed => '사진을 저장하지 못했습니다';

  @override
  String get failureDogNameRequired => '반려견 이름을 입력해 주세요';

  @override
  String get failureModakProfileRequired => '모닥을 쓰려면 내 정보를 먼저 저장해 주세요';

  @override
  String get failureAgeConfirmationRequired => '만 14세 이상만 가입할 수 있어요';

  @override
  String get failureInterestInvalid => '없는 관심사예요';

  @override
  String get failureInterestLimitExceeded => '관심사는 10개까지 고를 수 있어요';

  @override
  String get failureModakBioTooLong => '소개는 150자 이하여야 해요';

  @override
  String get failureRegionTooLong => '동네는 30자 이하여야 해요';

  @override
  String get failureGroupNameLength => '모닥 이름은 2자 이상 30자 이하여야 해요';

  @override
  String get failureGroupDescriptionTooLong => '모닥 소개는 500자 이하여야 해요';

  @override
  String get failureGroupRegionLength => '모닥 동네는 1자 이상 30자 이하여야 해요';

  @override
  String get failureGroupInterestRequired => '관심사를 골라 주세요';

  @override
  String get failureGroupMemberLimitInvalid => '정원은 3명에서 100명 사이여야 해요';

  @override
  String get failureGroupLimitBelowMembers => '정원을 지금 인원보다 적게 줄일 수 없어요';

  @override
  String get failureGroupFull => '자리가 다 찼어요';

  @override
  String get failureGroupClosed => '닫힌 모닥이에요';

  @override
  String get failureGroupBanned => '이 모닥에는 들어갈 수 없어요';

  @override
  String get failureGroupApprovalRequired => '승인이 필요한 모닥이에요';

  @override
  String get failureGroupOwnerCannotLeave => '모닥지기는 나갈 수 없어요. 모닥을 닫아 주세요';

  @override
  String get failureGroupNotMember => '모닥 멤버만 할 수 있어요';

  @override
  String get failureKickSelfNotAllowed => '자기 자신은 내보낼 수 없어요';

  @override
  String get failureEventTitleLength => '제목은 2자 이상 40자 이하여야 해요';

  @override
  String get failureEventDescriptionTooLong => '설명은 500자 이하여야 해요';

  @override
  String get failureEventPlaceLength => '곳은 1자 이상 60자 이하여야 해요';

  @override
  String get failureEventCapacityInvalid => '정원은 2명에서 100명 사이여야 해요';

  @override
  String get failureEventStartsTooSoon => '시작 시각은 지금부터 10분 뒤 이후여야 해요';

  @override
  String get failureEventStartsInPast => '이미 지난 시각이에요';

  @override
  String get failureEventFull => '자리가 다 찼어요';

  @override
  String get failureEventStarted => '이미 시작한 불이에요';

  @override
  String get failureEventCanceled => '꺼진 불이에요';

  @override
  String get failureReportDetailRequired => '기타 사유는 내용을 적어 주세요';

  @override
  String get failureGroupCoverUploadFailed => '대표사진을 올리지 못했어요';

  @override
  String get failureImagePrepareFailed => '사진을 준비하지 못했어요. 다른 사진을 골라 주세요';

  @override
  String get failureContactsLoadFailed => '연락처를 읽지 못했어요';

  @override
  String get failurePersonNameLength => '이름을 1~30자로 적어 주세요';

  @override
  String get failurePersonPhoneTaken => '이미 등록된 번호예요';

  @override
  String get failurePersonPhoneInvalid => '전화번호를 확인해 주세요';

  @override
  String get failureRecordPersonRequired => '누구와 주고받았는지 골라 주세요';

  @override
  String get failureRecordTitleLength => '이름을 1~200자로 적어 주세요';

  @override
  String get failureRecordAmountRequired => '금액을 적어 주세요';

  @override
  String get failureRecordTypeNameLength => '유형 이름을 1~12자로 적어 주세요';

  @override
  String get failureRecordTypeNameTaken => '이미 있는 유형이에요';

  @override
  String get failureRecordTypeInUse => '행사가 있는 유형은 지울 수 없어요';

  @override
  String get failureRecordTypeBuiltin => '기본 유형은 바꾸거나 지울 수 없어요';

  @override
  String get failureRecordTypeLastVisible => '유형이 하나는 보여야 해요';

  @override
  String get failureNoteBodyLength => '메모를 1~200자로 적어 주세요';

  @override
  String get failureIdeaAlreadyRecorded => '이미 기록한 아이디어예요';

  @override
  String get failureOccasionDateInvalid => '날짜를 확인해 주세요';

  @override
  String get failureOccasionTitleRequired => '기념일 이름을 1~30자로 적어 주세요';

  @override
  String get failureOccasionBirthdayTaken => '생일은 한 사람에 하나만 넣을 수 있어요';

  @override
  String get failureGiveEntryEmpty => '금액이나 물건 이름을 적어 주세요';

  @override
  String get failureGiveEventTitleLength => '행사 이름을 1~50자로 적어 주세요';

  @override
  String get pawlogAppTitle => 'pawlog';

  @override
  String get walkDogListTitle => '반려견';

  @override
  String get walkDogListEmptyTitle => '등록된 반려견이 없습니다';

  @override
  String get walkDogListEmptyMessage => '함께 산책할 반려견을 등록해 주세요';

  @override
  String get walkDogAddAction => '반려견 추가';

  @override
  String get walkDogNewTitle => '반려견 등록';

  @override
  String get walkDogEditTitle => '반려견 수정';

  @override
  String get walkDogNameLabel => '이름';

  @override
  String get walkDogBreedLabel => '품종';

  @override
  String get walkDogBirthdayLabel => '생일';

  @override
  String get walkDogBirthdayUnset => '설정 안 함';

  @override
  String get walkDogPhotoChange => '사진 변경';

  @override
  String get walkDogSaveAction => '저장';

  @override
  String get walkDogDeleteAction => '삭제';

  @override
  String get walkDogDeleteConfirmTitle => '반려견을 삭제할까요?';

  @override
  String get walkDogDeleteConfirmMessage => '산책 기록은 남고, 기록에서 이 반려견만 빠집니다.';

  @override
  String get walkActiveTitle => '산책 중';

  @override
  String get walkReadyTitle => '산책 준비';

  @override
  String get walkSelectDogs => '함께 걷는 반려견';

  @override
  String get walkStart => '산책 시작';

  @override
  String get walkStop => '산책 종료';

  @override
  String get walkStopConfirmTitle => '산책을 끝낼까요?';

  @override
  String get walkStopConfirmMessage => '기록을 멈추고 저장 화면으로 이동합니다.';

  @override
  String get walkElapsedLabel => '시간';

  @override
  String get walkDistanceLabel => '거리';

  @override
  String walkDistanceMeters(int meters) {
    return '$meters m';
  }

  @override
  String walkDistanceKm(String km) {
    return '$km km';
  }

  @override
  String walkDurationMinutes(int minutes) {
    return '$minutes분';
  }

  @override
  String get walkDurationUnderMinute => '1분 미만';

  @override
  String walkDurationHours(int hours) {
    return '$hours시간';
  }

  @override
  String walkDurationHoursMinutes(int hours, int minutes) {
    return '$hours시간 $minutes분';
  }

  @override
  String get walkTrackingNotificationTitle => '산책을 기록하고 있어요';

  @override
  String get walkTrackingNotificationText => '앱을 닫아도 경로가 계속 기록됩니다';

  @override
  String get walkActiveNoDogsTitle => '먼저 반려견을 등록해 주세요';

  @override
  String get walkActiveNoDogsMessage => '산책에는 반려견이 한 마리 이상 필요합니다';

  @override
  String get walkOpenDogsAction => '반려견 등록하기';

  @override
  String get walkLocationDeniedHint => '설정에서 위치 권한을 허용한 뒤 다시 시도해 주세요';

  @override
  String get walkLocationLostHint => '산책 기록은 이어집니다. 다시 시도하면 위치를 다시 받아요';

  @override
  String get walkLocationServiceHint => '위치 서비스를 켠 뒤 다시 시도해 주세요';

  @override
  String get walkOpenLocationSettings => '위치 설정 열기';

  @override
  String get walkLocating => '위치를 찾는 중…';

  @override
  String get walkEditNewTitle => '산책 저장';

  @override
  String get walkEditTitle => '산책 수정';

  @override
  String get walkMemoLabel => '메모';

  @override
  String get walkMemoHint => '오늘 산책은 어땠나요?';

  @override
  String get walkPhotosLabel => '사진';

  @override
  String get walkAddPhoto => '사진 추가';

  @override
  String get walkRemovePhoto => '사진 삭제';

  @override
  String get walkAddPhotoFromGallery => '앨범에서 고르기';

  @override
  String get walkAddPhotoFromCamera => '카메라로 찍기';

  @override
  String get walkPhotoLimitReached => '사진은 최대 10장까지 붙일 수 있어요';

  @override
  String get walkDiscard => '버리기';

  @override
  String get walkDiscardConfirmTitle => '이 산책을 버릴까요?';

  @override
  String get walkDiscardConfirmMessage => '경로와 붙인 사진이 모두 지워집니다.';

  @override
  String get walkNoSessionToSave => '저장할 산책이 없습니다';

  @override
  String get walkBackToFeed => '피드로 돌아가기';

  @override
  String get walkDetailTitle => '산책 기록';

  @override
  String get walkEdit => '수정';

  @override
  String get walkDeleteConfirmTitle => '산책 기록을 삭제할까요?';

  @override
  String get walkDeleteConfirmMessage => '경로와 사진이 함께 삭제됩니다.';

  @override
  String get walkNoTrack => '기록된 경로가 없습니다';

  @override
  String get walkDogsLabel => '함께한 반려견';

  @override
  String get walkDateLabel => '날짜';

  @override
  String get walkFeedEmptyTitle => '첫 산책을 시작해 보세요';

  @override
  String get walkFeedEmptyMessage => '산책을 마치면 여기에 기록이 쌓입니다';

  @override
  String get walkFeedEmptyActiveTitle => '첫 산책이 곧 여기에 보여요';

  @override
  String get walkFeedEmptyActiveMessage => '위 배너에서 산책을 마치고 저장해 주세요';

  @override
  String get walkContinue => '산책 계속';

  @override
  String get walkInProgressBanner => '산책 중이에요 · 눌러서 돌아가기';

  @override
  String get walkUnsavedBanner => '저장하지 않은 산책이 있어요 · 눌러서 저장하기';

  @override
  String get walkOpenDogsTooltip => '반려견';

  @override
  String get walkLockTitle => '일기가 잠겨 있어요';

  @override
  String get walkLockEnterPin => 'PIN 4자리를 입력하세요';

  @override
  String get walkLockEnterPattern => '패턴을 그리세요';

  @override
  String get walkLockWrong => '맞지 않아요. 다시 해 보세요';

  @override
  String walkLockBlocked(int seconds) {
    return '$seconds초 뒤에 다시 시도할 수 있어요';
  }

  @override
  String walkLockBlockedLong(int hours, int minutes) {
    return '폰 인증에 실패했어요. $hours시간 $minutes분 뒤에 다시 시도할 수 있어요';
  }

  @override
  String get walkLockForgot => '잊어버렸어요';

  @override
  String get walkLockDeviceReason => '일기 잠금을 다시 설정하려면 본인 확인이 필요해요';

  @override
  String get walkLockDeviceUnavailable =>
      '지금은 폰 인증을 쓸 수 없어요. 폰 화면 잠금 설정을 확인해 주세요';

  @override
  String get walkLockPinDelete => '지우기';

  @override
  String get walkLockSetupTitle => '일기 잠금';

  @override
  String get walkLockSetupChoose => '잠금 방식을 고르세요';

  @override
  String get walkLockSetupPin => 'PIN 4자리';

  @override
  String get walkLockSetupPattern => '패턴';

  @override
  String walkLockSetupInUse(String method) {
    return '$method (사용 중)';
  }

  @override
  String get walkLockSetupOff => '잠금 끄기';

  @override
  String get walkLockSetupVerify => '지금 쓰는 PIN · 패턴을 입력하세요';

  @override
  String get walkLockSetupNewPin => '새 PIN 4자리를 입력하세요';

  @override
  String get walkLockSetupNewPattern => '점 4개 이상을 이어 새 패턴을 그리세요';

  @override
  String get walkLockSetupConfirm => '확인을 위해 한 번 더 입력하세요';

  @override
  String get walkLockSetupMismatch => '처음 입력과 달라요. 처음부터 다시 입력하세요';

  @override
  String get walkLockSetupTooShort => '점을 4개 이상 이어 주세요';

  @override
  String get walkLockSetupPinInvalid => '숫자 4자리를 입력해 주세요';

  @override
  String get walkLockSetupSaved => '일기 잠금 설정을 저장했어요';

  @override
  String get walkLockNeedsScreenLock => '폰 화면 잠금을 먼저 설정해야 일기 잠금을 켤 수 있어요';

  @override
  String get walkLockOpenScreenLockSettings => '화면 잠금 설정 열기';

  @override
  String get walkDiaryEditorNewTitle => '새 기록';

  @override
  String get walkDiaryEditorEditTitle => '기록 고치기';

  @override
  String get walkDiaryEditorPost => '올리기';

  @override
  String get walkDiaryEditorSave => '저장';

  @override
  String get walkDiaryEditorClose => '닫기';

  @override
  String walkDiaryEditorTimeNow(String when) {
    return '지금 · $when';
  }

  @override
  String walkDiaryEditorDateTime(String date, String time) {
    return '$date $time';
  }

  @override
  String get walkDiaryEditorRevertTime => '올린 시각으로 되돌리기';

  @override
  String get walkDiaryEditorPickTimeConfirm => '확인';

  @override
  String get walkDiaryEditorLocating => '위치를 찾는 중…';

  @override
  String get walkDiaryEditorUnnamedPlace => '이름 없는 위치';

  @override
  String get walkDiaryEditorPhotoPlace => '사진을 찍은 곳';

  @override
  String get walkDiaryEditorRemoveLocation => '위치 빼기';

  @override
  String get walkDiaryEditorPlaceHint => '장소 이름';

  @override
  String get walkDiaryEditorPickStory => '스토리 고르기';

  @override
  String get walkDiaryEditorRemoveMedia => '빼기';

  @override
  String get walkDiaryEditorPickGallery => '앨범에서 고르기';

  @override
  String get walkDiaryEditorTakePhoto => '사진 찍기';

  @override
  String get walkDiaryEditorTakeVideo => '영상 찍기';

  @override
  String get walkDiaryEditorBodyHint => '오늘 있었던 일을 적어 보세요';

  @override
  String get walkDiaryEditorTagHint => '태그 추가';

  @override
  String get walkDiaryEditorDiscardTitle => '작성을 그만둘까요?';

  @override
  String get walkDiaryEditorDiscardContent => '쓴 내용은 저장되지 않아요.';

  @override
  String get walkDiaryEditorDiscardConfirm => '그만두기';

  @override
  String get walkDiaryErrorEmptyEntry => '글이나 사진·영상을 넣어 주세요';

  @override
  String get walkDiaryErrorFutureTime => '앞으로의 시각으로는 쓸 수 없어요';

  @override
  String walkDiaryErrorTooManyMedia(int max) {
    return '사진·영상은 $max개까지 넣을 수 있어요';
  }

  @override
  String walkDiaryErrorVideoTooLong(int seconds) {
    return '$seconds초 이하 영상만 넣을 수 있어요';
  }

  @override
  String get walkDiaryErrorStoryClosed => '닫힌 스토리에는 쓸 수 없어요';

  @override
  String get walkDiaryErrorNotFound => '기록을 찾을 수 없어요';

  @override
  String get walkDiaryErrorMediaProcessing => '사진·영상을 불러오지 못했어요';

  @override
  String get walkDiaryErrorEmptySpotName => '장소 이름을 적어 주세요';

  @override
  String get walkDiaryErrorSave => '저장하지 못했어요. 다시 시도해 주세요';

  @override
  String get walkDiaryStoryEndedNotSelectable => '끝난 스토리라 새 기록을 올릴 수 없어요';

  @override
  String walkDiaryEditorTagSuggestion(String name, int count) {
    return '#$name $count';
  }

  @override
  String walkDiaryEditorPlaceSuggestion(String name, int count) {
    return '$name $count';
  }

  @override
  String get walkDiaryStoryNew => '새 스토리';

  @override
  String get walkDiaryStoryRename => '이름 바꾸기';

  @override
  String get walkDiaryStoryCover => '표지 바꾸기';

  @override
  String get walkDiaryStoryClose => '닫기';

  @override
  String get walkDiaryStoryReopen => '다시 열기';

  @override
  String get walkDiaryStoryDelete => '삭제';

  @override
  String walkDiaryStoryDeleteTitle(String title) {
    return '\'$title\' 스토리를 삭제할까요?';
  }

  @override
  String get walkDiaryStoryDeleteContent =>
      '이 스토리의 기록은 휴지통으로 가요. 복원하면 \'일상\'으로 돌아와요.';

  @override
  String get walkDiaryStoryTitleLabel => '제목';

  @override
  String walkDiaryStoryStart(String date) {
    return '시작일 $date';
  }

  @override
  String walkDiaryStoryEnd(String date) {
    return '종료일 $date';
  }

  @override
  String get walkDiaryStoryNoEnd => '종료일 없음 (진행 중)';

  @override
  String get walkDiaryStoryClearEnd => '종료일 지우기';

  @override
  String get walkDiaryStoryCreate => '만들기';

  @override
  String get walkDiaryStorySave => '저장';

  @override
  String get walkDiaryStoryCloseNow => '지금 닫기';

  @override
  String get walkDiaryStoryCloseOnDate => '날짜를 골라 닫기';

  @override
  String get walkDiaryStoryCoverAuto => '자동 (가장 최근 사진)';

  @override
  String get walkDiaryStoryCoverEmpty => '이 스토리에는 아직 사진이 없어요';

  @override
  String get walkDiaryStoryMoveTitle => '이 기간의 \'일상\' 기록을 옮길까요?';

  @override
  String walkDiaryStoryMoveConfirm(int count) {
    return '$count개 옮기기';
  }

  @override
  String get walkDiaryStoryMoveSkip => '건너뛰기';

  @override
  String walkDiaryStoryMoved(int count) {
    return '기록 $count개를 옮겼어요';
  }

  @override
  String get walkDiaryErrorEndBeforeStart => '종료일이 시작일보다 빠를 수 없어요';

  @override
  String get walkDiaryErrorDefaultStoryLocked => '기본 스토리는 닫거나 지울 수 없어요';

  @override
  String get walkDiaryEntryEdit => '수정';

  @override
  String get walkDiaryEntryDelete => '삭제';

  @override
  String get walkDiaryEntryDeleteTitle => '기록을 삭제할까요?';

  @override
  String get walkDiaryEntryDeleteContent => '휴지통으로 옮겨요. 휴지통에서 복원할 수 있어요.';

  @override
  String get walkDiaryEntryTrashed => '기록을 휴지통으로 옮겼어요';

  @override
  String get walkDiaryEntryTrashFailed => '휴지통으로 옮기지 못했어요. 다시 시도해 주세요';

  @override
  String get walkDiaryEntryTrash => '휴지통으로';

  @override
  String get walkDiaryEntryMove => '스토리 옮기기';

  @override
  String get walkDiaryEntryPlace => '장소 정리';

  @override
  String get walkDiarySpotSheetDescription =>
      '가까운 곳에서 쓴 기록은 한 장소로 묶여요. 다른 장소로 옮기거나 따로 둘 수 있어요.';

  @override
  String walkDiarySpotAddress(String address) {
    return '자세한 주소: $address';
  }

  @override
  String get walkDiarySpotDetach => '따로 두기';

  @override
  String get walkDiarySpotDetachDescription => '이 기록만 어느 장소에도 묶지 않아요';

  @override
  String walkDiarySpotDistance(int meters) {
    return '${meters}m 떨어진 곳';
  }

  @override
  String get walkDiarySpotUnnamed => '이름 없는 곳';

  @override
  String get walkDiarySpotMoved => '장소를 바꿨어요';

  @override
  String get walkDiarySpotMoveFailed => '장소를 바꾸지 못했어요';

  @override
  String get walkDiarySpotRename => '이름 바꾸기';

  @override
  String get walkDiarySpotRenameHint => '장소 이름';

  @override
  String get walkDiarySpotRenamed => '장소 이름을 바꿨어요. 이 장소의 기록에 모두 보여요';

  @override
  String get walkDiarySpotRenameFailed => '이름을 바꾸지 못했어요';

  @override
  String get walkDiarySpotNoneNearby => '가까운 장소가 없어요';

  @override
  String get walkDiaryEntryActionsHint => '길게 누르면 수정 · 스토리 옮기기 · 휴지통';

  @override
  String walkDiaryEntryMoved(String story) {
    return '$story 스토리로 옮겼어요';
  }

  @override
  String get walkDiaryEntryMoveFailed => '옮기지 못했어요. 다시 시도해 주세요';

  @override
  String get walkDiaryUndo => '되돌리기';

  @override
  String walkDiaryDayNumber(int n) {
    return '$n일차';
  }

  @override
  String get walkDiaryViewerClose => '닫기';

  @override
  String walkDiaryEntryDateTime(String date, String time) {
    return '$date $time';
  }

  @override
  String get walkDiarySearch => '검색';

  @override
  String get walkDiarySearchHint => '일기 검색';

  @override
  String get walkDiarySearchTabBody => '글';

  @override
  String get walkDiarySearchTabStory => '스토리';

  @override
  String get walkDiarySearchTabTag => '해시태그';

  @override
  String get walkDiarySearchTabPlace => '장소';

  @override
  String get walkDiarySearchPrompt => '글 · 스토리 · 해시태그 · 장소에서 찾아요';

  @override
  String walkDiarySearchSection(String name, int count) {
    return '$name $count';
  }

  @override
  String get walkDiarySearchNoResults => '찾는 결과가 없어요';

  @override
  String walkDiaryEntryCount(int count) {
    return '기록 $count개';
  }

  @override
  String get walkDiaryCollectionEmpty => '모아 볼 기록이 없어요';

  @override
  String get walkDiaryMenuTrash => '휴지통';

  @override
  String get walkDiaryTrashEmpty => '휴지통이 비어 있어요';

  @override
  String walkDiaryTrashDaysLeft(int days) {
    return '$days일 남음';
  }

  @override
  String get walkDiaryTrashDueToday => '오늘 삭제돼요';

  @override
  String get walkDiaryTrashNoBody => '(글 없는 기록)';

  @override
  String get walkDiaryTrashRestore => '복원';

  @override
  String get walkDiaryTrashDeleteForever => '영구 삭제';

  @override
  String get walkDiaryTrashEmptyAll => '휴지통 비우기';

  @override
  String get walkDiaryTrashPurgeTitle => '영구 삭제할까요?';

  @override
  String get walkDiaryTrashPurgeContent => '되돌릴 수 없어요. 사진과 영상도 함께 지워져요.';

  @override
  String get walkDiaryTrashEmptyAllTitle => '휴지통을 비울까요?';

  @override
  String walkDiaryTrashEmptyAllContent(int count) {
    return '기록 $count개가 영구 삭제돼요. 되돌릴 수 없어요.';
  }

  @override
  String get walkDiaryTrashRestored => '기록을 복원했어요';

  @override
  String get walkDiaryTrashPurged => '기록을 영구 삭제했어요';

  @override
  String get walkDiaryTrashEmptied => '휴지통을 비웠어요';

  @override
  String get walkDiaryTrashRestoreFailed => '복원하지 못했어요. 다시 시도해 주세요';

  @override
  String get walkDiaryTrashDeleteFailed => '삭제하지 못했어요. 다시 시도해 주세요';

  @override
  String get walkDiarySettingsLock => '잠금';

  @override
  String get walkDiarySettingsLockOff => '꺼짐';

  @override
  String get walkDiarySettingsRelock => '다시 잠기는 시간';

  @override
  String get walkDiarySettingsRelockImmediate => '바로';

  @override
  String get walkDiarySettingsRelock30s => '30초 뒤';

  @override
  String get walkDiarySettingsRelock1m => '1분 뒤';

  @override
  String get walkDiarySettingsRelock5m => '5분 뒤';

  @override
  String get walkDiarySettingsRetention => '휴지통 보관 기간';

  @override
  String get walkDiarySettingsRetention1d => '1일';

  @override
  String get walkDiarySettingsRetention7d => '7일';

  @override
  String get walkDiarySettingsRetention30d => '30일';

  @override
  String get walkDiarySettingsRetentionNever => '지우지 않음';

  @override
  String get walkDiarySettingsStorage => '저장 공간';

  @override
  String get walkDiarySettingsStorageSection => '보관';

  @override
  String walkDiarySettingsStorageUsage(String size) {
    return '사용 중 $size';
  }

  @override
  String walkDiarySettingsStorageDetail(int photos, int videos, String trash) {
    return '사진 $photos장 · 영상 $videos개, 휴지통 $trash 포함';
  }

  @override
  String get walkDiarySettingsLocalOnly => '기록은 이 폰에만 저장돼요. 앱을 지우면 함께 사라져요.';

  @override
  String get walkStatsTitle => '산책 통계';

  @override
  String get walkStatsWeek => '주';

  @override
  String get walkStatsMonth => '월';

  @override
  String get walkStatsPreviousTooltip => '이전 기간';

  @override
  String get walkStatsNextTooltip => '다음 기간';

  @override
  String get walkStatsDistanceLabel => '걸은 거리';

  @override
  String get walkStatsDurationLabel => '걸은 시간';

  @override
  String get walkStatsCountLabel => '산책';

  @override
  String walkStatsCountValue(int count) {
    return '$count번';
  }

  @override
  String walkStatsMoreThanLastWeek(String distance) {
    return '지난주보다 $distance 더 걸었어요';
  }

  @override
  String walkStatsLastWeek(String distance) {
    return '지난주 $distance';
  }

  @override
  String walkStatsMoreThanLastMonth(String distance) {
    return '지난달보다 $distance 더 걸었어요';
  }

  @override
  String walkStatsLastMonth(String distance) {
    return '지난달 $distance';
  }

  @override
  String walkStatsBarSemantics(String label, String distance) {
    return '$label $distance';
  }

  @override
  String get walkStatsRecordsTitle => '기록';

  @override
  String get walkStatsCurrentStreak => '연속 산책';

  @override
  String get walkStatsLongestStreak => '최장 연속';

  @override
  String walkStatsDays(int count) {
    return '$count일';
  }

  @override
  String get walkStatsFarthestWalk => '가장 먼 산책';

  @override
  String get walkStatsLongestWalk => '가장 오래 걸은 산책';

  @override
  String get walkStatsEmptyTitle => '아직 통계가 없어요';

  @override
  String get walkStatsEmptyMessage => '산책을 기록하면 여기에 쌓여요';

  @override
  String walkFeedWeekSummary(String distance, int count) {
    return '이번 주 $distance · $count번';
  }

  @override
  String get walkFeedWeekSummaryEmpty => '이번 주는 아직 산책 전이에요';

  @override
  String get walkPause => '일시정지';

  @override
  String get walkUnpause => '계속 걷기';

  @override
  String get walkPausedLabel => '일시정지 중';

  @override
  String get walkPausedBanner => '산책을 잠시 멈췄어요';

  @override
  String get walkExportGpx => 'GPX로 내보내기';

  @override
  String get walkExportNoRoute => '경로가 없어 내보낼 수 없어요';

  @override
  String get walkExportFailed => '내보내지 못했어요';

  @override
  String get walkBackupExport => '백업 내보내기';

  @override
  String get walkBackupImport => '백업 가져오기';

  @override
  String get walkBackupImportFromFirstRun => '백업에서 가져오기';

  @override
  String get walkBackupExportFailed => '백업을 만들지 못했어요';

  @override
  String walkBackupImported(int dogs, int walks) {
    return '반려견 $dogs마리 · 산책 $walks개를 가져왔어요';
  }

  @override
  String get walkBackupNothingNew => '새로 가져올 기록이 없어요';

  @override
  String get walkBackupInvalid => '백업 파일을 읽지 못했어요';

  @override
  String get walkBackupImportFailed => '가져오지 못했어요';

  @override
  String get walkFeedMoreTooltip => '더보기';

  @override
  String get walkFavoriteAdd => '즐겨찾기에 추가';

  @override
  String get walkFavoriteRemove => '즐겨찾기에서 빼기';

  @override
  String get walkFeedShowFavorites => '즐겨찾기만 보기';

  @override
  String get walkFeedShowAll => '모든 산책 보기';

  @override
  String get walkFeedFavoritesEmptyTitle => '즐겨찾기한 산책이 없어요';

  @override
  String get walkFeedFavoritesEmptyMessage => '산책 상세에서 별을 눌러 보세요';

  @override
  String get walkFavoriteLabel => '즐겨찾기';

  @override
  String get walkSocialTitle => '모두의 산책';

  @override
  String get walkSocialSignIn => '로그인';

  @override
  String get walkSocialSignUp => '가입하기';

  @override
  String get walkSocialSignOut => '로그아웃';

  @override
  String get walkSocialEmail => '이메일';

  @override
  String get walkSocialPassword => '비밀번호';

  @override
  String get walkSocialNickname => '닉네임';

  @override
  String get walkSocialSwitchToSignUp => '처음이면 가입하기';

  @override
  String get walkSocialSwitchToSignIn => '이미 계정이 있으면 로그인';

  @override
  String get walkSocialSignInRequired => '로그인하면 공유하고 좋아요를 누를 수 있어요';

  @override
  String get walkSocialAuthFailed => '로그인하지 못했어요. 이메일과 비밀번호를 확인해 주세요';

  @override
  String get walkSocialNicknameTaken => '이미 쓰는 닉네임이에요';

  @override
  String get walkSocialEmpty => '아직 공유된 산책이 없어요';

  @override
  String get walkSocialOpenTooltip => '모두의 산책';

  @override
  String get walkSocialLoadFailed => '모두의 산책을 불러오지 못했어요';

  @override
  String get walkSocialShare => '모두에게 공유';

  @override
  String get walkSocialUnshare => '공유 취소';

  @override
  String get walkSocialShared => '공유했어요';

  @override
  String get walkSocialUnshared => '공유를 취소했어요';

  @override
  String get walkSocialShareFailed => '공유하지 못했어요';

  @override
  String get walkSocialLikeTooltip => '좋아요';

  @override
  String get walkSocialUnshareOnDeleteFailed => '산책은 지웠지만 공유를 취소하지 못했어요';

  @override
  String get walkSocialUpdateFailed => '기록은 고쳤지만 공유한 글은 바꾸지 못했어요';

  @override
  String get walkShellTabCommute => '통근';

  @override
  String get walkCommuteToWork => '출근';

  @override
  String get walkCommuteToHome => '퇴근';

  @override
  String get walkCommuteQuery => '조회';

  @override
  String get walkCommuteVerdictCatchFirst => '걸어가면 탈 수 있어요';

  @override
  String get walkCommuteVerdictCatchSecond => '걸어서는 이번 열차를 놓쳐요 — 다음 열차 기준';

  @override
  String get walkCommuteVerdictMissBoth => '걸어서는 두 열차 모두 어려워요';

  @override
  String walkCommuteTrainMinutes(int minutes) {
    return '$minutes분 후';
  }

  @override
  String walkCommuteTrainMinutesEstimated(int minutes) {
    return '약 $minutes분 후';
  }

  @override
  String walkCommuteTrainStationsAway(int count) {
    return '$count번째 전역';
  }

  @override
  String get walkCommuteTrainArriving => '곧 도착';

  @override
  String walkCommuteWalkToStation(int minutes) {
    return '역까지 도보 $minutes분';
  }

  @override
  String walkCommuteStationHeader(String station, String line, String way) {
    return '$station · $line $way 방면';
  }

  @override
  String walkCommuteEta(String time) {
    return '도착 예상 $time';
  }

  @override
  String get walkCommuteEtaEstimated => '(예상)';

  @override
  String walkCommuteSummary(int minutes, int count) {
    return '총 $minutes분 · 환승 $count회';
  }

  @override
  String walkCommuteLegWalk(int minutes) {
    return '도보 $minutes';
  }

  @override
  String walkCommuteLegSubway(
    String line,
    String from,
    String to,
    int minutes,
  ) {
    return '$line $from→$to $minutes';
  }

  @override
  String walkCommuteAlternatives(int count) {
    return '다른 경로 $count개';
  }

  @override
  String walkCommuteQueriedAt(String time) {
    return '$time 조회';
  }

  @override
  String get walkCommuteStale => '다시 조회하세요';

  @override
  String get walkCommuteRealtimeUnavailable => '실시간 정보 없음';

  @override
  String get walkCommuteRealtimeFailed => '실시간을 불러오지 못했어요';

  @override
  String get walkCommuteMissingPlaces => '집과 회사를 먼저 정해 주세요';

  @override
  String get walkCommuteMissingKey => 'API 키가 없어요 — config/commute_keys.json';

  @override
  String get walkCommuteNetwork => '네트워크에 연결할 수 없어요';

  @override
  String get walkCommuteNoRoute => '이 구간의 지하철 경로가 없어요';

  @override
  String walkCommuteServer(String message) {
    return '서버 오류: $message';
  }

  @override
  String get walkCommutePlaceHome => '집';

  @override
  String get walkCommutePlaceWork => '회사';

  @override
  String get walkCommutePlaceUnset => '정하기';

  @override
  String get walkCommutePlaceCurrent => '현재 위치로';

  @override
  String get walkCommutePlaceSearchHint => '주소 검색';

  @override
  String get walkCommutePlaceNoResults => '검색 결과가 없어요';

  @override
  String get walkCommutePlaceLocateFailed => '위치를 가져오지 못했어요';

  @override
  String get walkCommuteRoutesTitle => '경로 선택';

  @override
  String walkDiaryMinutesAgo(int minutes) {
    return '$minutes분 전';
  }

  @override
  String walkDiaryHoursAgo(int hours) {
    return '$hours시간 전';
  }

  @override
  String get walkChatSettingsChange => '키 바꾸기';

  @override
  String get walkChatSettingsDelete => '연결 끊기';

  @override
  String get walkChatSettingsDeleteTitle => '연결을 끊을까요?';

  @override
  String get walkChatSettingsDeleteBody =>
      '이 폰에 저장된 키가 지워져요. 다시 쓰려면 키를 새로 넣어야 해요.';

  @override
  String walkChatSettingsKeyDialogTitle(String vendor) {
    return '$vendor API 키 넣기';
  }

  @override
  String get walkChatSettingsSave => '저장';

  @override
  String get walkChatSettingsSaveFailed => '키를 저장하지 못했어요';

  @override
  String walkChatSettingsNotice(String vendor) {
    return '질문과, 답에 필요한 일기 · 사진 · 위치 기록(머문 곳 이름 · 시간) · 걸음 · 알람 · 기상 기록이 연결한 AI($vendor)로 전송돼요. 키는 이 폰의 보안 저장소에만 있어요.';
  }

  @override
  String get walkShellTabChat => '물어보기';

  @override
  String get walkChatNoKey => '설정에서 키를 넣어 주세요';

  @override
  String get walkChatOpenSettings => '설정 열기';

  @override
  String walkChatConsentNotice(String vendor) {
    return '질문과, 답에 필요한 일기 · 사진 · 위치 기록(머문 곳 이름 · 시간) · 걸음 · 알람 · 기상 기록이 연결한 AI($vendor)로 전송돼요. 키는 이 폰의 보안 저장소에만 있어요. 정리해 둔 위키의 제목 · 요약도 질문마다 함께 보내져요. 시키면 AI 가 일정 · 할 일 · 알람 · 일기 등을 바로 만들고 바꿔요 — 한 일은 카드로 보이고 되돌릴 수 있으며, 지우기는 확인한 뒤에만 해요.';
  }

  @override
  String get walkChatConsentAccept => '동의하고 시작';

  @override
  String get walkChatExampleYesterday => '어제 뭐 했어?';

  @override
  String get walkChatExampleAte => '지난주에 뭐 먹었지?';

  @override
  String get walkChatExampleWake => '요즘 몇 시에 일어나?';

  @override
  String get walkChatEmptyPrompt => '내 기록에 대해 물어보세요';

  @override
  String get walkChatInputHint => '질문 입력';

  @override
  String get walkChatSend => '보내기';

  @override
  String get walkChatStop => '답 멈추기';

  @override
  String get walkChatStopped => '멈춤';

  @override
  String get walkChatStoppedSnack => '멈췄어요';

  @override
  String get walkChatAttach => '파일 첨부';

  @override
  String get walkChatAttachRemove => '첨부 빼기';

  @override
  String get walkChatAttachUnsupported => '이 형식은 첨부할 수 없어요(사진 · PDF · 텍스트만)';

  @override
  String walkChatAttachTooLarge(String name) {
    return '$name 이(가) 너무 커요(사진 30MB · PDF 10MB · 텍스트 200KB까지)';
  }

  @override
  String walkChatAttachNotUtf8(String name) {
    return '$name 을(를) 글자로 읽지 못했어요(UTF-8만)';
  }

  @override
  String get walkChatAttachPerQuestionLimit => '한 번에 3개까지 첨부할 수 있어요';

  @override
  String get walkChatAttachDocLimit =>
      '이 대화에서는 PDF · 텍스트를 더 보낼 수 없어요. [새 대화]에서 다시 보내 주세요';

  @override
  String get walkChatAttachSizeLimit =>
      '이 대화에서 보낸 파일이 너무 커요(PDF · 텍스트 합계 18MB까지). [새 대화]에서 다시 보내 주세요';

  @override
  String get walkChatAttachImageLimit =>
      '이 대화에서는 사진을 더 보낼 수 없어요. [새 대화]에서 다시 보내 주세요';

  @override
  String get walkChatAttachConversationFull =>
      '이 대화에서는 파일을 더 보낼 수 없어요. [새 대화]에서 다시 보내 주세요';

  @override
  String get walkChatNewConversation => '새 대화';

  @override
  String get walkChatJumpToLatest => '새 답';

  @override
  String get walkChatPhaseSending => '보내는 중';

  @override
  String get walkChatPhaseThinking => '생각하는 중';

  @override
  String get walkChatPhaseWriting => '답 쓰는 중';

  @override
  String get walkChatPhaseWritingDone => '답 쓰기';

  @override
  String get walkChatToolSearchDiary => '일기 찾는 중';

  @override
  String get walkChatToolViewPhotos => '사진 보는 중';

  @override
  String get walkChatToolDiaryIndex => '일기 목록 보는 중';

  @override
  String get walkChatToolDailySteps => '걸음 수 보는 중';

  @override
  String get walkChatToolWakeRecords => '알람 기록 보는 중';

  @override
  String get walkChatToolVisitedPlaces => '머문 곳 보는 중';

  @override
  String get walkChatToolFrequentPlaces => '자주 간 곳 보는 중';

  @override
  String get walkChatToolAlarms => '알람 설정 보는 중';

  @override
  String get walkChatToolWeather => '날씨 보는 중';

  @override
  String get walkChatToolReadWiki => '위키 읽는 중';

  @override
  String get walkChatToolOther => '기록 보는 중';

  @override
  String get walkChatToolWebSearch => '웹 검색 중';

  @override
  String get walkChatToolListFiles => '작업 폴더 보는 중';

  @override
  String get walkChatToolReadFile => '파일 읽는 중';

  @override
  String walkChatToolReadFileNamed(String name) {
    return '파일 읽는 중 · $name';
  }

  @override
  String walkChatToolFoundFiles(int count) {
    return '파일 $count개';
  }

  @override
  String walkChatToolDetail(String label, String detail) {
    return '$label($detail)';
  }

  @override
  String walkChatToolRange(String from, String to) {
    return '$from~$to';
  }

  @override
  String walkChatToolQuery(String query) {
    return '\'$query\'';
  }

  @override
  String walkChatToolDays(int count) {
    return '$count일';
  }

  @override
  String walkChatToolFoundEntries(int count) {
    return '일기 $count개 찾음';
  }

  @override
  String walkChatToolFoundSteps(int count) {
    return '걸음 $count일치';
  }

  @override
  String walkChatToolFoundWake(int count) {
    return '기상 기록 $count회';
  }

  @override
  String walkChatToolFoundPlaces(int count) {
    return '머문 곳 $count곳';
  }

  @override
  String walkChatToolFoundFrequent(int count) {
    return '자주 간 곳 $count곳';
  }

  @override
  String walkChatToolFoundAlarms(int count) {
    return '알람 $count개';
  }

  @override
  String walkChatToolFoundPhotos(int count) {
    return '사진 $count장';
  }

  @override
  String walkChatToolFoundIndex(int count) {
    return '스토리 $count개';
  }

  @override
  String walkChatToolFoundWiki(int count) {
    return '위키 $count개';
  }

  @override
  String get walkChatToolFoundNone => '찾은 기록 없음';

  @override
  String get walkChatToolNoFiles => '작업 폴더에 파일 없음';

  @override
  String get walkChatToolAwaitingApproval => '승인 기다리는 중';

  @override
  String walkChatToolAwaitingApprovalNamed(String name) {
    return '승인 기다리는 중 · $name';
  }

  @override
  String get walkChatToolWriteFile => '파일 저장 중';

  @override
  String walkChatToolWriteFileNamed(String name) {
    return '파일 저장 중 · $name';
  }

  @override
  String get walkChatToolEditFile => '파일 고치는 중';

  @override
  String walkChatToolEditFileNamed(String name) {
    return '파일 고치는 중 · $name';
  }

  @override
  String get walkChatToolDeleteFile => '파일 지우는 중';

  @override
  String walkChatToolDeleteFileNamed(String name) {
    return '파일 지우는 중 · $name';
  }

  @override
  String get walkChatToolDeclined => '거절함';

  @override
  String get walkChatToolWriteFailed => '저장 못 함';

  @override
  String walkChatToolWriteFailedNamed(String name) {
    return '저장 못 함 · $name';
  }

  @override
  String walkChatToolWrote(String name) {
    return '저장함 · $name';
  }

  @override
  String walkChatToolEdited(String name) {
    return '고침 · $name';
  }

  @override
  String walkChatToolDeleted(String name) {
    return '지움 · $name';
  }

  @override
  String walkChatProgressElapsed(int seconds) {
    return '$seconds초';
  }

  @override
  String walkChatProgressLookups(int count) {
    return '기록 $count번 찾아봄';
  }

  @override
  String walkChatProgressJoin(String a, String b) {
    return '$a · $b';
  }

  @override
  String get walkChatProgressExpand => '진행 과정 펼치기';

  @override
  String get walkChatCitedTitle => '대화 속 기록';

  @override
  String get walkChatFailureNoKey => '설정에서 키를 넣어 주세요';

  @override
  String get walkChatFailureInvalidKey => '키를 확인해 주세요';

  @override
  String get walkChatFailureQuotaExceeded =>
      '크레딧이나 사용 한도가 다 됐어요. 결제 · 한도 설정을 확인해 주세요';

  @override
  String walkChatFailureSpendLimit(String when) {
    return '이번 달 API 사용 한도에 닿았어요. Anthropic 콘솔의 Limits 에서 한도를 올리거나 $when 뒤에 다시 써 주세요';
  }

  @override
  String get walkChatFailureSpendLimitNoDate =>
      '이번 달 API 사용 한도에 닿았어요. Anthropic 콘솔의 Limits 에서 한도를 올려 주세요';

  @override
  String get walkChatFailureModelUnavailable =>
      '지금 모델을 쓸 수 없어요. 잠시 뒤 다시 물어봐 주세요';

  @override
  String get walkChatFailureNoModels => '모델 목록을 받지 못했어요. 연결을 확인해 주세요';

  @override
  String get walkChatFailureModelReplaced => '모델을 바꿨어요. 다시 물어봐 주세요';

  @override
  String get walkChatFailureRateLimited => '요청이 많아요. 잠시 뒤 다시 물어봐 주세요';

  @override
  String get walkChatFailureOverloaded => 'Claude 가 바빠요. 잠시 뒤 다시 물어봐 주세요';

  @override
  String get walkChatFailureNetwork => '연결이 끊겼어요. 다시 물어봐 주세요';

  @override
  String get walkChatFailureRefused => '이 질문에는 답할 수 없어요';

  @override
  String get walkChatFailureTooManySteps => '기록을 찾다가 멈췄어요. 질문을 좁혀 주세요';

  @override
  String get walkChatFailureUnknown => '답을 받지 못했어요';

  @override
  String get walkAppSettingsTitle => '앱 설정';

  @override
  String get walkAlarmSettingsTitle => '알람 설정';

  @override
  String get walkWalkSettingsTitle => '걷기 설정';

  @override
  String get walkDiarySettingsTitle => '일기 설정';

  @override
  String get walkChatSettingsTitle => '물어보기 설정';

  @override
  String get walkAppSettingsLock => '잠금';

  @override
  String get walkAppSettingsLockDescription => '일기와 물어보기를 함께 잠급니다';

  @override
  String get walkAppSettingsDisplay => '화면';

  @override
  String get walkAppSettingsFeatures => '기능별 설정';

  @override
  String get walkShellTabSettings => '설정';

  @override
  String get walkShellExitHint => '한 번 더 누르면 종료돼요';

  @override
  String get walkSettingsConnections => 'API 키 · 연결';

  @override
  String get walkSettingsAiConnection => 'AI 연결';

  @override
  String get walkSettingsAiNotConnected => '연결 안 됨';

  @override
  String get walkSettingsData => '데이터';

  @override
  String get walkSettingsLocation => '위치';

  @override
  String get walkSettingsLocationOff => '꺼짐';

  @override
  String get walkSettingsLocationOn => '켜짐';

  @override
  String get walkSettingsLocationBlocked => '멈춤 · 권한 필요';

  @override
  String get walkSettingsAbout => '앱 정보';

  @override
  String get walkSettingsLicenses => '오픈소스 라이선스';

  @override
  String get walkProfileTitle => '프로필';

  @override
  String get walkProfileCreate => '프로필 만들기';

  @override
  String get walkProfileCreateHint => '사진 · 이름 · 한 줄 소개';

  @override
  String get walkProfileName => '이름';

  @override
  String get walkProfileBio => '한 줄 소개';

  @override
  String get walkProfilePhotoChange => '사진 바꾸기';

  @override
  String get walkProfilePhotoGallery => '앨범에서 고르기';

  @override
  String get walkProfilePhotoCamera => '사진 찍기';

  @override
  String get walkProfilePhotoRemove => '사진 지우기';

  @override
  String get walkProfilePhotoFailed => '사진을 가져오지 못했어요';

  @override
  String get walkProfileShareName => '물어보기에 내 이름 알려주기';

  @override
  String get walkProfileShareNameDescription =>
      '켜면 대화할 때 이름이 Claude · GPT 로 전송됩니다. 한 줄 소개는 보내지 않습니다.';

  @override
  String get walkProfileSaved => '프로필을 저장했어요';

  @override
  String get walkProfileSaveFailed => '프로필을 저장하지 못했어요';

  @override
  String get walkProfileDiscardTitle => '바꾼 내용을 버릴까요?';

  @override
  String get walkProfileDiscardBody => '저장하지 않은 변경이 사라집니다.';

  @override
  String get walkProfileDiscard => '버리기';

  @override
  String get walkShellTabLog => '기록';

  @override
  String get walkShellTabTools => '도구';

  @override
  String get walkToolsTabAlarm => '알람';

  @override
  String get walkToolsTabSchedule => '일정';

  @override
  String get walkLogTabWalk => '걷기';

  @override
  String get walkChatVendorClaude => 'Claude';

  @override
  String get walkChatVendorAnthropic => 'Anthropic';

  @override
  String get walkChatVendorGpt => 'GPT';

  @override
  String get walkChatVendorOpenAi => 'OpenAI';

  @override
  String get walkChatConnectTitle => 'AI 연결';

  @override
  String get walkChatConnectDescription =>
      'Claude · GPT 중 하나의 키를 넣으면 물어보기를 쓸 수 있어요';

  @override
  String get walkChatConnectAction => '연결하기';

  @override
  String get walkChatKeyStatusValid => '연결됨';

  @override
  String get walkChatKeyStatusUnverified => '확인 전';

  @override
  String get walkChatKeyStatusInvalid => '키를 확인해 주세요';

  @override
  String get walkChatKeyShow => '키 보기';

  @override
  String get walkChatKeyHide => '키 숨기기';

  @override
  String walkChatKeyWrongPrefix(String vendor, String prefix) {
    return '$vendor 키는 $prefix 로 시작해요';
  }

  @override
  String walkChatKeyOtherVendor(String vendor) {
    return '$vendor 키 같아요';
  }

  @override
  String get walkChatKeyInvalid => '이 키로는 연결되지 않아요';

  @override
  String walkChatCostWarningTitle(String vendor) {
    return '$vendor 키를 등록할까요?';
  }

  @override
  String walkChatCostWarningBody(String company) {
    return '이 API 를 쓰면 $company 에 요금이 청구될 수 있어요.';
  }

  @override
  String get walkChatCostWarningConfirm => '확인';

  @override
  String walkChatConnected(String vendor) {
    return '$vendor 에 연결했어요';
  }

  @override
  String get walkChatSavedUnverified => '키를 저장했어요. 연결되면 확인할게요';

  @override
  String get walkChatVendorSheetTitle => 'AI 고르기';

  @override
  String get walkChatSettingsSwitchVendor => '다른 AI 로 바꾸기';

  @override
  String walkChatSwitchVendorTitle(String vendor) {
    return '$vendor 로 바꿀까요?';
  }

  @override
  String walkChatSwitchVendorBody(
    String company,
    String oldVendor,
    String vendor,
  ) {
    return '이 API 를 쓰면 $company 에 요금이 청구될 수 있어요. 지금 연결된 $oldVendor 키는 이 폰에서 지워지고, 다음 질문 때 전송 동의를 다시 받아요. 지금 대화는 $vendor 로 이어져요.';
  }

  @override
  String get walkChatSwitchVendorAction => '바꾸기';

  @override
  String walkChatSwitchedVendor(String vendor) {
    return '$vendor 로 바꿨어요';
  }

  @override
  String walkChatSwitchedUnverified(String vendor) {
    return '$vendor(으)로 바꿨어요. 키는 아직 확인하지 못했어요';
  }

  @override
  String walkChatConsentContinues(String vendor) {
    return '지금 대화의 이전 내용도 $vendor 로 보내져요.';
  }

  @override
  String get walkChatDisconnected => '연결을 끊었어요';

  @override
  String get walkChatKeyNotApiKey =>
      'API 키가 아니에요. Console 의 API Keys 에서 만든 키를 넣어 주세요';

  @override
  String get walkChatSettingsDisconnectFailed => '연결을 끊지 못했어요';

  @override
  String get walkChatHistoryTitle => '대화 목록';

  @override
  String get walkChatHistoryEmpty => '저장된 대화가 없어요';

  @override
  String walkChatHistoryTurns(int count) {
    return '질문 $count개';
  }

  @override
  String get walkChatHistoryRename => '이름 바꾸기';

  @override
  String get walkChatHistoryLongPressHint => '대화를 길게 누르면 이름 바꾸기 · 지우기';

  @override
  String get walkChatHistoryRenameHint => '대화 이름';

  @override
  String get walkChatHistoryDeleteTitle => '이 대화를 지울까요?';

  @override
  String get walkChatHistoryDeleteBody => '질문과 답이 이 폰에서 지워져요.';

  @override
  String get walkChatHistoryDeleteAll => '대화 모두 지우기';

  @override
  String get walkChatHistoryDeleteAllTitle => '대화를 모두 지울까요?';

  @override
  String walkChatHistoryDeleteAllBody(int count) {
    return '대화 $count개를 지워요. 위키와 사용량 기록은 남아요.';
  }

  @override
  String get walkChatHistoryDeleteAllConfirm => '모두 지우기';

  @override
  String get walkChatHistorySettingsHeader => '대화 기록';

  @override
  String get walkChatHistoryRetention => '대화 보관 기간';

  @override
  String get walkChatHistoryRetentionNever => '지우지 않음';

  @override
  String get walkChatHistoryRetention30d => '30일';

  @override
  String get walkChatHistoryRetention90d => '90일';

  @override
  String get walkChatHistoryRetentionNote =>
      '보관 기간이 지난 대화는 다음에 앱을 열 때 지워져요. 사용량 기록은 13개월 동안 남아요.';

  @override
  String get walkChatUsageTitle => '사용량';

  @override
  String get walkChatUsagePrevMonth => '지난 달';

  @override
  String get walkChatUsageNextMonth => '다음 달';

  @override
  String get walkChatUsageQuestions => '질문';

  @override
  String get walkChatUsageInput => '입력 토큰';

  @override
  String get walkChatUsageOutput => '출력 토큰';

  @override
  String get walkChatUsageCacheRead => '캐시 읽기 토큰';

  @override
  String get walkChatUsageTotals => '합계';

  @override
  String get walkChatUsageByModel => '모델별';

  @override
  String get walkChatUsageWikiDistill => '위키 정리';

  @override
  String walkChatUsageModelLine(String questions, String input, String output) {
    return '질문 $questions · 입력 $input · 출력 $output';
  }

  @override
  String get walkChatUsageEmpty => '이 달에는 사용 기록이 없어요';

  @override
  String get walkChatUsageCostNote => '요금은 각 벤더 콘솔에서 확인하세요. 임시 대화도 숫자만 함께 세요.';

  @override
  String get walkChatUsageClear => '사용량 기록 지우기';

  @override
  String get walkChatUsageClearTitle => '사용량 기록을 모두 지울까요?';

  @override
  String get walkChatUsageClearBody => '토큰 숫자 기록만 지워지고 대화는 남아요.';

  @override
  String get walkChatHistoryDeleteAllFailed => '대화를 지우지 못했어요';

  @override
  String get walkChatHistoryLoadFailed => '대화 목록을 불러오지 못했어요';

  @override
  String get walkChatHistoryDeleteFailed => '대화를 지우지 못했어요';

  @override
  String get walkChatHistoryRenameFailed => '이름을 바꾸지 못했어요';

  @override
  String get walkChatHistoryRetentionFailed => '보관 기간을 바꾸지 못했어요';

  @override
  String get walkChatClosedSnack => '대화를 닫았어요';

  @override
  String get walkChatReopen => '다시 열기';

  @override
  String walkChatResumeSubtitle(String when) {
    return '이어서 대화하기 · $when';
  }

  @override
  String get walkChatResumeJustNow => '방금';

  @override
  String walkChatResumeMinutesAgo(int minutes) {
    return '$minutes분 전';
  }

  @override
  String get walkChatUsageLoadFailed => '사용량을 불러오지 못했어요';

  @override
  String get walkChatUsageClearFailed => '사용량 기록을 지우지 못했어요';

  @override
  String get walkChatCostPeriodDay => '일';

  @override
  String get walkChatCostPeriodWeek => '주';

  @override
  String get walkChatCostPeriodMonth => '월';

  @override
  String get walkChatCostCurrentDay => '오늘';

  @override
  String get walkChatCostCurrentWeek => '이번 주';

  @override
  String get walkChatCostCurrentMonth => '이번 달';

  @override
  String get walkChatCostPreviousDay => '어제';

  @override
  String get walkChatCostPreviousWeek => '지난주';

  @override
  String get walkChatCostPreviousMonth => '지난달';

  @override
  String walkChatCostHeadline(String label) {
    return '$label 추정 비용';
  }

  @override
  String walkChatCostPrevious(String label, String amount) {
    return '$label $amount';
  }

  @override
  String walkChatCostRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get walkChatCostByVendor => '벤더별';

  @override
  String get walkChatCostByFeature => '기능별';

  @override
  String get walkChatCostFeatureChat => '물어보기';

  @override
  String get walkChatCostFeatureDiary => '일기 자동 생성';

  @override
  String get walkChatCostFeatureMemory => '자동 기억 · 위키';

  @override
  String get walkChatCostFeatureImage => '그림 만들기';

  @override
  String get walkChatCostFeatureOther => '기타';

  @override
  String walkChatCostLine(String requests, String input, String output) {
    return '요청 $requests · 입력 $input · 출력 $output';
  }

  @override
  String walkChatCostEstimateNote(String date) {
    return '추정치예요. 실제 청구 금액은 각 벤더 콘솔에서 확인하세요. 가격 기준일 $date. 임시 대화도 함께 세요.';
  }

  @override
  String walkChatCostUnpricedNote(String count) {
    return '가격을 모르는 모델의 요청 $count건은 금액에 넣지 않았어요(—로 표시).';
  }

  @override
  String get walkChatCostEmptyBucket => '이 기간에는 사용 기록이 없어요';

  @override
  String get walkChatCostEmpty => '아직 사용 기록이 없어요';

  @override
  String walkChatCostChartSemantics(
    String count,
    String total,
    String maxLabel,
    String maxAmount,
  ) {
    return '추정 비용 막대그래프, 기간 $count개, 합계 $total, 가장 큰 기간 $maxLabel $maxAmount';
  }

  @override
  String walkChatCostBarSemantics(String label, String amount) {
    return '$label, $amount';
  }

  @override
  String get walkChatTemporaryStart => '임시 대화로 시작';

  @override
  String walkChatTemporaryBanner(String vendor) {
    return '임시 대화 · 이 폰에 저장되지 않아요. 질문과 찾은 기록은 $vendor에 전송되고, 그곳의 보관 정책은 앱이 정할 수 없어요.';
  }

  @override
  String get walkChatTurnDelete => '이 질문과 답 지우기';

  @override
  String get walkChatSaveToFile => '파일로 저장';

  @override
  String get walkChatSavedToWorkspace => '작업 폴더에 저장했어요';

  @override
  String get walkChatSaveFailed => '저장하지 못했어요';

  @override
  String get walkChatTurnDeleteTitle => '이 질문과 답을 지울까요?';

  @override
  String get walkChatTurnDeleteBody => '이 대화에서 빠지고, 다음 질문의 문맥에도 들어가지 않아요.';

  @override
  String get walkChatModelPickerTitle => '모델 고르기';

  @override
  String get walkChatQuickSettings => '대화 설정';

  @override
  String get walkChatModelRowTitle => '모델';

  @override
  String get walkChatUseRecordsTitle => '내 기록 참고';

  @override
  String get walkChatUseRecordsOnHint =>
      '일기 · 걸음 · 위치 · 알람 · 날씨 · 위키를 찾아보고 답해요';

  @override
  String get walkChatUseRecordsOffHint => '내 기록 없이 답해요';

  @override
  String get walkChatModelRecommended => '추천';

  @override
  String get walkChatModelNew => 'NEW';

  @override
  String get walkChatModelInUse => '사용 중';

  @override
  String get walkChatModelNoImages => '사진은 못 봐요';

  @override
  String get walkChatModelNewerAvailable => '새 모델이 있어요';

  @override
  String get walkChatFastMode => '빠르게 답하기';

  @override
  String walkChatFastModeSubtitle(String factor) {
    return '답이 더 빨리 나오지만 요금이 더 들어요(약 $factor배)';
  }

  @override
  String get walkChatFastModeConfirmTitle => '빠르게 답하기를 켤까요?';

  @override
  String walkChatFastModeConfirmBody(String company, String factor) {
    return '이 모드로 답할 때마다 $company 요금이 약 $factor배 들어요.';
  }

  @override
  String get walkChatFastModeConfirmAction => '켜기';

  @override
  String get walkChatNoModelsTitle => '모델 목록을 받지 못했어요';

  @override
  String get walkChatModelReplacedNotice => '고른 모델이 없어져 추천 모델로 바꿨어요';

  @override
  String get walkChatSettingsModel => '모델';

  @override
  String walkChatSettingsModelFast(String model) {
    return '$model · 빠르게';
  }

  @override
  String get walkChatSettingsModelsUnavailable => '목록을 받지 못했어요 · 다시 시도';

  @override
  String get walkChatWikiTitle => '위키';

  @override
  String get walkChatWikiEmpty => '대화에서 [위키로 정리]를 누르면 남길 내용을 골라 저장할 수 있어요';

  @override
  String walkChatWikiNotice(String vendor) {
    return '위키 색인(제목 · 요약)은 질문할 때마다, 본문은 모델이 필요할 때 $vendor로 보내져요. 임시 대화에는 보내지 않아요.';
  }

  @override
  String walkChatWikiNotIndexed(int count) {
    return '색인에 안 실린 메모 $count개 · 색인 크기 바꾸기';
  }

  @override
  String get walkChatWikiNotIndexedRow => '색인에 안 실림';

  @override
  String get walkChatWikiAdd => '메모 추가';

  @override
  String get walkChatWikiNewTitle => '새 메모';

  @override
  String get walkChatWikiEditTitle => '메모 편집';

  @override
  String get walkChatWikiFieldTitle => '제목';

  @override
  String get walkChatWikiFieldSummary => '한 줄 요약';

  @override
  String get walkChatWikiFieldSummaryHelp => '질문할 때마다 모델에게 보여요';

  @override
  String get walkChatWikiFieldBody => '본문';

  @override
  String get walkChatWikiErrorEmptyTitle => '제목을 적어 주세요';

  @override
  String get walkChatWikiErrorEmptySummary => '한 줄 요약을 적어 주세요';

  @override
  String get walkChatWikiErrorSave => '저장하지 못했어요';

  @override
  String get walkChatWikiLinkTooLong => '본문이 길어 링크를 넣지 못했어요';

  @override
  String get walkChatWikiLinkNote => '메모 링크';

  @override
  String get walkChatWikiLinkEntry => '일기 링크';

  @override
  String get walkChatWikiPickNoteTitle => '메모 고르기';

  @override
  String get walkChatWikiPickNoteSearch => '제목으로 찾기';

  @override
  String get walkChatWikiPickEntryTitle => '일기 고르기';

  @override
  String get walkChatWikiPickEntrySuggested => '이 대화의 근거 일기';

  @override
  String get walkChatWikiPickEntryByDate => '날짜로 찾기';

  @override
  String get walkChatWikiPickEntryNone => '그날 기록이 없어요';

  @override
  String get walkChatWikiSaved => '위키에 저장했어요';

  @override
  String get walkChatWikiSearch => '메모 찾기';

  @override
  String get walkChatWikiSearchHint => '제목 · 요약 · 본문에서 찾기';

  @override
  String get walkChatWikiSearchClose => '검색 닫기';

  @override
  String walkChatWikiSearchNoResults(String query) {
    return '\'$query\'에 맞는 메모가 없어요';
  }

  @override
  String get walkChatWikiCopy => '본문 복사';

  @override
  String get walkChatWikiCopied => '본문을 복사했어요';

  @override
  String get walkChatWikiAddFromBubble => '위키에 추가';

  @override
  String get walkChatWikiDeleteAll => '위키 모두 지우기';

  @override
  String get walkChatWikiDeleteAllTitle => '위키를 모두 지울까요?';

  @override
  String walkChatWikiDeleteAllBody(int count) {
    return '메모 $count개를 지워요. 대화와 사용량 기록은 남아요.';
  }

  @override
  String get walkChatWikiDeleteAllConfirm => '모두 지우기';

  @override
  String get walkChatWikiNoteDeleteTitle => '이 메모를 지울까요?';

  @override
  String get walkChatWikiNoteDeleteBody => '다른 메모의 링크는 \'지워진 메모\'로 남아요.';

  @override
  String get walkChatWikiBacklinks => '이 메모를 가리키는 메모';

  @override
  String get walkChatWikiOpenConversation => '대화 보기';

  @override
  String get walkChatWikiDeletedNote => '지워진 메모';

  @override
  String get walkChatWikiDeletedEntry => '지워진 일기';

  @override
  String get walkChatWikiDiaryTitle => '위키의 일기';

  @override
  String walkChatWikiUpdated(String date) {
    return '$date 수정';
  }

  @override
  String get walkChatWikiLoadFailed => '위키를 불러오지 못했어요';

  @override
  String get walkChatWikiDeleteFailed => '메모를 지우지 못했어요';

  @override
  String get walkChatWikiIndexSize => '위키 색인 크기';

  @override
  String get walkChatWikiIndexSizeSmall => '작게';

  @override
  String get walkChatWikiIndexSizeStandard => '기본';

  @override
  String get walkChatWikiIndexSizeLarge => '크게';

  @override
  String get walkChatWikiIndexSizeAll => '모두';

  @override
  String walkChatWikiIndexSizeDetail(String notes, String chars) {
    return '최근 $notes개 · $chars자까지';
  }

  @override
  String walkChatWikiIndexSizeAllDetail(String chars) {
    return '개수 제한 없음 · $chars자까지';
  }

  @override
  String get walkChatWikiIndexSizeSmallNote => '질문마다 보내는 양이 가장 적어요';

  @override
  String get walkChatWikiIndexSizeLargeNote => '메모가 많을 때. 질문마다 토큰이 늘어요';

  @override
  String get walkChatWikiIndexSizeAllNote => '안전 상한을 넘는 부분은 잘려요';

  @override
  String walkChatWikiIndexSizeCurrent(int count, String chars) {
    return '지금 위키 $count개 · 색인 약 $chars자';
  }

  @override
  String get walkChatWikiIndexSizeFailed => '색인 크기를 바꾸지 못했어요';

  @override
  String get walkChatUsageWiki => '위키';

  @override
  String get walkChatUsageWikiIndexAvg => '질문당 평균 색인';

  @override
  String walkChatUsageWikiIndexAvgValue(String notes, String chars) {
    return '$notes개 · $chars자';
  }

  @override
  String get walkChatUsageWikiReadRatio => 'read_wiki 를 부른 질문';

  @override
  String walkChatUsageWikiReadRatioValue(String count, String questions) {
    return '$count / $questions';
  }

  @override
  String get walkChatWikiDistill => '위키로 정리';

  @override
  String get walkChatWikiDistilling => '이 대화에서 남길 내용을 고르는 중…';

  @override
  String get walkChatWikiDistillNone => '남길 만한 내용을 찾지 못했어요';

  @override
  String get walkChatWikiDistillUnparsable => '정리하지 못했어요. 다시 해 보세요';

  @override
  String walkChatWikiDistillDone(int count) {
    return '메모 $count개를 저장했어요';
  }

  @override
  String get walkChatWikiDistillClose => '닫기';

  @override
  String get walkChatWikiCandidateNew => '새 메모';

  @override
  String walkChatWikiCandidateUpdate(int id) {
    return '[[$id]] 고치기';
  }

  @override
  String get walkChatWikiCandidateCurrent => '지금';

  @override
  String get walkChatWikiCandidateProposed => '바뀔 내용';

  @override
  String get walkChatWikiCandidateEdit => '고쳐서 저장';

  @override
  String get walkChatWikiCandidateDiscard => '버림';

  @override
  String get walkChatWikiCandidateSavedLabel => '저장함';

  @override
  String get walkChatWikiCandidateDiscardedLabel => '버렸어요';

  @override
  String get walkMapSettingsTitle => '지도 설정';

  @override
  String get walkMapSettingsRecord => '위치 기록';

  @override
  String get walkMapSettingsRecordDescription => '이 폰에만 쌓이고 서버로 보내지 않아요';

  @override
  String get walkMapSettingsRetention => '보관 기간';

  @override
  String get walkMapSettingsRetentionThreeMonths => '3개월';

  @override
  String get walkMapSettingsRetentionOneYear => '1년';

  @override
  String get walkMapSettingsRetentionNever => '지우지 않음';

  @override
  String get walkMapSettingsBattery => '배터리 최적화 제외';

  @override
  String get walkMapSettingsBatteryDescription => '제외하면 기록이 끊기지 않아요';

  @override
  String get walkMapSettingsPermissions => '권한';

  @override
  String get walkMapSettingsLocationAlways => '위치 항상 허용';

  @override
  String get walkMapSettingsLocationAlwaysDescription => '앱을 닫아도 기록하려면 필요해요';

  @override
  String get walkMapSettingsActivity => '신체 활동';

  @override
  String get walkMapSettingsActivityDescription => '멈춰 있는 걸 알아채 배터리를 아껴요';

  @override
  String get walkMapSettingsStillOff => '정지 감지 꺼짐 ›';

  @override
  String get walkMapSettingsNotification => '알림';

  @override
  String get walkMapSettingsNotificationDescription => '기록 중임을 알려요';

  @override
  String get walkMapSettingsDeleteAll => '기록 모두 지우기';

  @override
  String get walkMapSettingsDeleteAllDescription => '이 폰에 쌓인 위치 기록을 지워요';

  @override
  String get walkMapSettingsDeleteTitle => '위치 기록을 모두 지울까요?';

  @override
  String get walkMapSettingsDeleteBody => '지운 기록은 되돌릴 수 없어요.';

  @override
  String get walkMapSettingsDeleted => '위치 기록을 지웠어요';

  @override
  String get walkMapSettingsNeedsAlways =>
      '위치를 \"항상 허용\"으로 바꿔야 기록할 수 있어요. 설정에서 바꿔 주세요';

  @override
  String get walkMapSettingsBlocked => '권한이 필요해 기록이 꺼져 있어요';

  @override
  String get walkMapSettingsOpenSettings => '설정 열기';

  @override
  String get walkMapRationaleTitle => '위치를 항상 허용해 주세요';

  @override
  String get walkMapRationaleBody =>
      '앱을 닫아도 다닌 길을 남기려면 위치를 \"항상 허용\"해야 해요. 다음에 설정 화면이 열리면 \"항상 허용\"을 골라 주세요.\n\n신체 활동은 가만히 있을 때 기록을 쉬어 배터리를 아끼는 데, 알림은 기록 중임을 보여 주는 데 써요. 거부해도 기록은 돼요.\n\n위치 기록은 이 폰에만 남아요.';

  @override
  String get walkMapRationaleContinue => '계속';

  @override
  String get walkMapSettingsDenied => '위치 권한이 없어 기록을 켜지 못했어요';

  @override
  String get walkMapEnableFailed => '위치 기록을 켜지 못했어요. 잠시 뒤 다시 시도해 주세요';

  @override
  String get walkMapDisableFailed => '위치 기록을 끄지 못했어요. 잠시 뒤 다시 시도해 주세요';

  @override
  String get walkLogTabMap => '지도';

  @override
  String get walkMapSegmentDay => '오늘';

  @override
  String get walkMapSegmentMonth => '한 달';

  @override
  String get walkMapSegmentStory => '스토리';

  @override
  String get walkMapPrevious => '이전';

  @override
  String get walkMapNext => '다음';

  @override
  String get walkMapPeriodTitle => '기간 보기';

  @override
  String get walkMapPeriodChange => '기간 바꾸기';

  @override
  String get walkMapFirstRunTitle => '다닌 길을 지도에 남겨요';

  @override
  String get walkMapFirstRunBody =>
      '켜 두면 위치가 이 폰에만 쌓이고, 하루 · 한 달 · 스토리별로 다시 볼 수 있어요';

  @override
  String get walkMapEnable => '위치 기록 켜기';

  @override
  String get walkMapEmptyDay => '이 날은 기록이 없어요';

  @override
  String get walkMapEmptyMonth => '이 달은 기록이 없어요';

  @override
  String get walkMapEmptyStory => '이 스토리 기간엔 기록이 없어요';

  @override
  String get walkMapLoadFailed => '지도 기록을 불러오지 못했어요';

  @override
  String get walkMapRetry => '다시 시도';

  @override
  String get walkMapViewStoryOnMap => '지도로 보기';

  @override
  String get walkRecordInterval => '기록 주기';

  @override
  String get walkRecordIntervalHint =>
      '짧을수록 다닌 길을 자세히 따라가지만 배터리를 더 써요. 10m 넘게 움직일 때만 점을 남겨요';

  @override
  String get walkRecordIntervalNormal => '평소';

  @override
  String get walkRecordIntervalNormalDetail =>
      '몇 분마다 · 멈춰 있으면 쉬어요. 배터리를 가장 적게 써요';

  @override
  String walkRecordIntervalSeconds(int seconds) {
    return '$seconds초마다';
  }

  @override
  String walkRecordIntervalMinutes(int minutes) {
    return '$minutes분마다';
  }

  @override
  String walkRecordIntervalMinutesSeconds(int minutes, int seconds) {
    return '$minutes분 $seconds초마다';
  }

  @override
  String get walkRecordIntervalCustom => '직접 정하기';

  @override
  String get walkRecordIntervalCustomDetail => '5초에서 10분 사이로 정해요';

  @override
  String get walkRecordOff => '기록 끄기';

  @override
  String get walkRecordOffDetail => '다시 켜려면 지도의 기록 꺼짐을 눌러요';

  @override
  String get walkRecordIntervalCustomField => '기록 주기(초)';

  @override
  String get walkRecordIntervalCustomUnit => '초';

  @override
  String walkRecordIntervalCustomRange(int min, int max) {
    return '$min초에서 $max초 사이로 적어 주세요';
  }

  @override
  String get walkRecordIntervalShortDetail => '길을 자세히 따라가요 · 배터리를 많이 써요';

  @override
  String get walkRecordIntervalLongDetail => '가끔 찍어요 · 배터리를 조금 더 써요';

  @override
  String walkMapRecordOnInterval(String interval) {
    return '위치 기록 중 · $interval';
  }

  @override
  String walkSettingsLocationInterval(String interval) {
    return '켜짐 · $interval';
  }

  @override
  String get walkMapRecordOn => '위치 기록 중';

  @override
  String get walkMapChipOff => '기록 꺼짐';

  @override
  String get walkMapChipBlocked => '권한 필요';

  @override
  String get walkMapChipBlockedTooltip => '기록 꺼짐 · 위치 권한 필요';

  @override
  String get walkMapStyle => '지도 종류';

  @override
  String get walkMapFullscreen => '전체화면으로 보기';

  @override
  String get walkMapFullscreenExit => '전체화면 나가기';

  @override
  String get walkMapStyleStandard => '기본';

  @override
  String get walkMapStyleStandardDetail => '길 · 건물 · 가게까지 자세히';

  @override
  String get walkMapStyleSimple => '단순';

  @override
  String get walkMapStyleSimpleDetail => '색을 빼고 옅게 — 동선이 잘 보여요';

  @override
  String get walkMapStyleTerrain => '지형';

  @override
  String get walkMapStyleTerrainDetail => '등고선 · 산 높이까지';

  @override
  String get walkMapStyleSatellite => '위성';

  @override
  String get walkMapStyleSatelliteDetail => '위성 사진';

  @override
  String get walkMapStyleDark => '어둡게';

  @override
  String get walkMapStyleDarkDetail => '기본 지도를 어둡게';

  @override
  String get walkMapTimelineTitle => '타임라인';

  @override
  String get walkMapTimelineEmpty => '머문 곳이 없어요';

  @override
  String get walkMapFrequentTitle => '자주 간 곳';

  @override
  String get walkMapSpotRanking => '기록 많은 곳';

  @override
  String walkMapSpotRankingDescription(String period) {
    return '$period · 일기 기록 수 순';
  }

  @override
  String get walkMapSpotRankingEmpty => '이 기간에 장소가 붙은 기록이 없어요';

  @override
  String walkMapSpotSummary(int count, String range) {
    return '기록 $count개 · $range';
  }

  @override
  String walkMapSpotPin(String name, int count) {
    return '$name, 기록 $count개';
  }

  @override
  String get walkMapSpotEntriesEmpty => '이 장소에 남은 기록이 없어요';

  @override
  String get walkMapUnnamedPlace => '이름 없는 곳';

  @override
  String walkMapFrequentRank(int rank) {
    return '$rank위 장소';
  }

  @override
  String walkMapFrequentVisits(int count, String duration) {
    return '$count번 · $duration';
  }

  @override
  String walkMapDurationMinutes(int minutes) {
    return '$minutes분';
  }

  @override
  String walkMapDurationHours(int hours) {
    return '$hours시간';
  }

  @override
  String walkMapDurationHoursMinutes(int hours, int minutes) {
    return '$hours시간 $minutes분';
  }

  @override
  String get walkMapStoryPickerTitle => '스토리 고르기';

  @override
  String get walkMapStoryPickerEmpty => '고를 스토리가 없어요';

  @override
  String get walkMapStoryOpen => '진행 중';

  @override
  String walkMapPinCount(int count) {
    return '기록 $count개';
  }

  @override
  String get walkMapPinPreviewOpen => '기록 보기';

  @override
  String walkMapTimeRange(String start, String end) {
    return '$start ~ $end';
  }

  @override
  String get walkMapNow => '지금';

  @override
  String get walkMapStart => '출발';

  @override
  String get walkMapEnd => '도착';

  @override
  String walkMapStopNumber(int number) {
    return '$number번 장소';
  }

  @override
  String walkMapMoveBetween(String from, String to) {
    return '$from → $to';
  }

  @override
  String walkMapMoveFrom(String from) {
    return '$from 출발';
  }

  @override
  String walkMapMoveTo(String to) {
    return '$to 도착';
  }

  @override
  String get walkMapMoveUnknown => '이동';

  @override
  String walkMapMoveDetail(String range, String distance, String duration) {
    return '$range · $distance · $duration';
  }

  @override
  String walkMapStayDetail(String range, String duration) {
    return '$range · $duration';
  }

  @override
  String get walkMapGap => '기록 없음';

  @override
  String get walkMapCurrentPlace => '지금 위치';

  @override
  String get walkMapEraseDay => '이 날의 위치 기록 지우기';

  @override
  String walkMapEraseTitle(String date) {
    return '$date 위치 기록을 지울까요?';
  }

  @override
  String get walkMapEraseBody => '지운 기록은 되돌릴 수 없어요. 일기 글과 사진의 위치는 그대로 남아요.';

  @override
  String walkMapErased(String date) {
    return '$date 위치 기록을 지웠어요';
  }

  @override
  String get walkMapEraseNone => '그 기간에는 위치 기록이 없어요';

  @override
  String get walkMapEraseFailed => '위치 기록을 지우지 못했어요. 잠시 뒤 다시 시도해 주세요';

  @override
  String get walkMapSettingsErasePick => '날짜 골라 지우기';

  @override
  String get walkMapSettingsErasePickDescription => '고른 날의 위치 기록만 지워요';

  @override
  String get walkWorkspaceTitle => '작업 폴더';

  @override
  String get walkWorkspaceOutSection => '저장한 결과';

  @override
  String get walkWorkspaceInboxSection => '첨부한 파일';

  @override
  String walkWorkspaceUsage(int count, String size) {
    return '$count개 · $size';
  }

  @override
  String get walkWorkspaceEmpty => '아직 파일이 없어요';

  @override
  String get walkWorkspaceEmptyHint => '물어보기에서 📎 로 첨부하거나 답을 파일로 저장해 보세요.';

  @override
  String get walkWorkspaceLoadFailed => '작업 폴더를 읽지 못했어요';

  @override
  String get walkWorkspaceAttach => '물어보기에 첨부';

  @override
  String get walkWorkspaceLongPressHint => '파일을 길게 누르면 첨부 · 공유 · 지우기';

  @override
  String get walkWorkspaceShare => '공유';

  @override
  String get walkWorkspaceDelete => '지우기';

  @override
  String get walkWorkspaceDeleteTitle => '파일 지우기';

  @override
  String walkWorkspaceDeleteBody(String name) {
    return '$name 을(를) 지울까요? 되돌릴 수 없어요.';
  }

  @override
  String get walkWorkspaceDeleteFailed => '지우지 못했어요';

  @override
  String get walkWorkspaceShareFailed => '공유하지 못했어요';

  @override
  String get walkWorkspaceFileMissing => '지운 파일이에요';

  @override
  String get walkWorkspaceDeletedChip => '지운 파일';

  @override
  String get walkWorkspaceView => '보기';

  @override
  String get walkWorkspaceImageUnreadable => '이 사진은 앱에서 열 수 없어요';

  @override
  String get walkChatWriteTitleCreate => '파일 만들기';

  @override
  String get walkChatWriteTitleOverwrite => '파일 덮어쓰기';

  @override
  String get walkChatWriteTitleEdit => '파일 고치기';

  @override
  String get walkChatWriteTitleDelete => '파일 지우기';

  @override
  String walkChatWriteIntentCreate(String assistant) {
    return '$assistant 가 이 파일을 만들려고 해요';
  }

  @override
  String walkChatWriteIntentOverwrite(String assistant) {
    return '$assistant 가 이 파일을 덮어쓰려고 해요';
  }

  @override
  String walkChatWriteIntentEdit(String assistant) {
    return '$assistant 가 이 파일을 고치려고 해요';
  }

  @override
  String walkChatWriteIntentDelete(String assistant) {
    return '$assistant 가 이 파일을 지우려고 해요';
  }

  @override
  String walkChatWriteReplaces(int count) {
    return '지금 내용 $count자를 바꿔요';
  }

  @override
  String get walkChatWriteContext => '바뀌는 곳';

  @override
  String get walkChatWriteOldText => '지울 부분';

  @override
  String get walkChatWriteNewText => '넣을 부분';

  @override
  String walkChatWriteMoreLines(int count) {
    return '… $count줄 더';
  }

  @override
  String get walkChatWriteDecline => '거절';

  @override
  String get walkChatWriteSave => '저장';

  @override
  String get walkChatWriteEdit => '고치기';

  @override
  String get walkChatWriteDelete => '지우기';

  @override
  String walkChatWriteSaved(String name) {
    return '$name 에 저장했어요';
  }

  @override
  String get walkChatWriteDeleted => '지웠어요';

  @override
  String get walkChatWriteOpen => '열기';

  @override
  String get walkToolsTabWeather => '날씨';

  @override
  String get walkToolsTabTransit => '길찾기';

  @override
  String get walkWeatherCurrentPlace => '현재 위치';

  @override
  String get walkWeatherLastPlace => '마지막 위치';

  @override
  String get walkWeatherConditionClear => '맑음';

  @override
  String get walkWeatherConditionPartlyCloudy => '구름 조금';

  @override
  String get walkWeatherConditionCloudy => '흐림';

  @override
  String get walkWeatherConditionFog => '안개';

  @override
  String get walkWeatherConditionDrizzle => '이슬비';

  @override
  String get walkWeatherConditionRain => '비';

  @override
  String get walkWeatherConditionShowers => '소나기';

  @override
  String get walkWeatherConditionSnow => '눈';

  @override
  String get walkWeatherConditionThunderstorm => '뇌우';

  @override
  String get walkWeatherConditionUnknown => '알 수 없음';

  @override
  String walkWeatherTomorrowTime(String time) {
    return '내일 $time';
  }

  @override
  String walkWeatherRainLater(String time) {
    return '$time쯤부터 비가 와요';
  }

  @override
  String walkWeatherSnowLater(String time) {
    return '$time쯤부터 눈이 와요';
  }

  @override
  String walkWeatherRainNowStops(String time) {
    return '지금 비가 와요 · $time쯤 그쳐요';
  }

  @override
  String walkWeatherSnowNowStops(String time) {
    return '지금 눈이 와요 · $time쯤 그쳐요';
  }

  @override
  String get walkWeatherRainNowLate => '지금 비가 와요 · 오늘 밤 이후에 그쳐요';

  @override
  String get walkWeatherSnowNowLate => '지금 눈이 와요 · 오늘 밤 이후에 그쳐요';

  @override
  String get walkWeatherNoRain => '오늘은 비 소식이 없어요';

  @override
  String walkWeatherRainAmount(int probability, String amount) {
    return '최대 $probability% · ${amount}mm';
  }

  @override
  String walkWeatherRainChance(int probability) {
    return '최대 강수확률 $probability%';
  }

  @override
  String get walkWeatherNow => '지금';

  @override
  String get walkWeatherToday => '오늘';

  @override
  String get walkWeatherTomorrow => '내일';

  @override
  String walkWeatherFeelsLike(String temperature) {
    return '체감 $temperature';
  }

  @override
  String walkWeatherHighLow(String high, String low) {
    return '최고 $high 최저 $low';
  }

  @override
  String get walkWeatherHourly => '시간별';

  @override
  String get walkWeatherDaily => '일별';

  @override
  String walkWeatherHumidity(int percent) {
    return '습도 $percent%';
  }

  @override
  String walkWeatherWind(String speed) {
    return '바람 ${speed}m/s';
  }

  @override
  String walkWeatherSunrise(String time) {
    return '일출 $time';
  }

  @override
  String walkWeatherSunset(String time) {
    return '일몰 $time';
  }

  @override
  String walkWeatherUpdated(String time) {
    return '$time 갱신 · Open-Meteo';
  }

  @override
  String walkWeatherMinutesAgo(int minutes) {
    return '$minutes분 전';
  }

  @override
  String walkWeatherHoursAgo(int hours) {
    return '$hours시간 전';
  }

  @override
  String walkWeatherProblemStale(String reason, String age, String place) {
    return '$reason $age $place 예보예요';
  }

  @override
  String walkWeatherProblemLastPlace(String reason, String place) {
    return '$reason 마지막 위치($place)의 예보예요';
  }

  @override
  String walkWeatherProblemLastPlaceUnnamed(String reason) {
    return '$reason 마지막 위치의 예보예요';
  }

  @override
  String get walkWeatherReasonLocationOff => '위치가 꺼져 있어';

  @override
  String get walkWeatherReasonLocationDenied => '위치 권한이 없어';

  @override
  String get walkWeatherReasonLocationUnavailable => '위치를 못 읽어';

  @override
  String get walkWeatherReasonOffline => '인터넷에 연결되지 않아';

  @override
  String get walkWeatherReasonServer => '날씨 서버에 닿지 않아';

  @override
  String get walkWeatherEmptyLocationOff => '위치가 꺼져 있어요';

  @override
  String get walkWeatherEmptyLocationDenied => '위치 권한이 필요해요';

  @override
  String get walkWeatherEmptyLocationDescription => '지금 위치의 날씨를 보려면 위치가 필요해요';

  @override
  String get walkWeatherEmptyLocationUnavailable => '위치를 읽지 못했어요';

  @override
  String get walkWeatherEmptyOffline => '인터넷에 연결되지 않았어요';

  @override
  String get walkWeatherEmptyServer => '날씨를 받아 오지 못했어요';

  @override
  String get walkWeatherGrantPermission => '권한 허용';

  @override
  String get walkWeatherTurnOnLocation => '위치 켜기';

  @override
  String get walkDiaryComposerDraft => '초안 쓰기';

  @override
  String get walkDiaryComposerPosted => '올렸어요';

  @override
  String walkDiaryComposerPostedTo(String story) {
    return '\'$story\'에 올렸어요';
  }

  @override
  String get walkDiaryComposerStory => '스토리';

  @override
  String get walkChatUsageDiaryDraft => '일기 초안';

  @override
  String get walkChatUsageChatSuggest => '추천 질문';

  @override
  String get walkChatSuggestCaption => '최근 질문으로 만든 추천';

  @override
  String get walkChatSuggestRefresh => '추천 질문 새로 만들기';

  @override
  String get walkChatSuggestFailed => '추천 질문을 만들지 못했어요';

  @override
  String get walkDiaryDraftSettingsSection => '자동 초안';

  @override
  String get walkDiaryLocationSettingsSection => '위치';

  @override
  String get walkDiaryAutoLocation => '위치 자동 기록';

  @override
  String get walkDiaryAutoLocationDescription =>
      '새 기록에 지금 위치를 붙여요(위치 권한을 허용했을 때만). 사진에 찍은 곳이 있으면 그곳을 먼저 써요. 위치는 기기에만 저장돼요.';

  @override
  String get walkDiaryDraftSettingsStyle => '기본 문체';

  @override
  String get walkDiaryDraftSettingsIncludePhotosDescription =>
      '작성 화면 도구줄의 사진 보여 주기와 같은 값이에요. 켜 두면 사진(최대 4장)이 초안을 쓸 때 AI로 보내져요.';

  @override
  String get walkDiaryDraftSettingsAutoTags => '해시태그 자동 달기';

  @override
  String get walkDiaryDraftSettingsAutoTagsDescription =>
      '초안을 쓸 때 글에 맞는 해시태그(최대 5개)를 함께 붙여요. 자주 쓴 태그를 먼저 골라요.';

  @override
  String get walkDiaryDraftIncludePhotos => '사진 보여 주기';

  @override
  String get walkDiaryDraftStyleDiary => '일기체';

  @override
  String get walkDiaryDraftStylePolite => '존댓말';

  @override
  String get walkDiaryDraftStyleSns => 'SNS 포스트체';

  @override
  String get walkDiaryDraftStyleMemo => '메모체';

  @override
  String get walkDiaryDraftStyleDiaryExample => '성수동 카페에서 책을 읽었다. 창가 자리가 따뜻했다.';

  @override
  String get walkDiaryDraftStylePoliteExample =>
      '성수동 카페에서 책을 읽었어요. 창가 자리가 따뜻했어요.';

  @override
  String get walkDiaryDraftStyleSnsExample => '성수동 카페에서 독서 타임 ☕ 창가 자리 최고였다';

  @override
  String get walkDiaryDraftStyleMemoExample => '성수동 카페, 독서. 창가 자리 따뜻함.';

  @override
  String walkDiaryDraftStyleOption(String name, String example) {
    return '$name — $example';
  }

  @override
  String get walkDiaryDraftTitle => '초안 쓰기';

  @override
  String get walkDiaryDraftStop => '멈추기';

  @override
  String get walkDiaryDraftNoKey => '물어보기 설정에서 키를 넣으면 쓸 수 있어요.';

  @override
  String get walkDiaryDraftOpenSettings => '설정 열기';

  @override
  String get walkDiaryComposerDraftRewrite => '다시 쓰기';

  @override
  String get walkDiaryComposerDraftNeedsInput => '한 줄 적거나 사진 보여 주기를 켜세요';

  @override
  String get walkDiaryComposerPhotosUnsupported => '이 모델은 사진을 볼 수 없어요';

  @override
  String walkDiaryDraftPhotosConfirm(int count, String vendor) {
    return '사진 $count장까지 $vendor로 보내져요. 켜 두면 초안을 쓸 때마다 보내요.';
  }

  @override
  String walkDiaryDraftPhotosConfirmNoVendor(int count) {
    return '사진 $count장까지 AI로 보내져요. 켜 두면 초안을 쓸 때마다 보내요.';
  }

  @override
  String get walkDiaryDraftPhotosConfirmAccept => '켜기';

  @override
  String walkDiaryEditorUseTakenTime(String when) {
    return '찍은 시각으로($when)';
  }

  @override
  String get walkDiaryDraftConsentTitle => 'AI로 보내기';

  @override
  String get walkDiaryComposerDraftApplied => '초안으로 바꿨어요';

  @override
  String get walkDiaryComposerDraftUndo => '되돌리기';

  @override
  String walkDiaryDraftConsentNotice(String vendor) {
    return '초안을 쓸 때 글 칸의 메모와 기록 시각 · 장소 이름 · 태그가 $vendor로 전송돼요. 사진은 사진 보여 주기를 켰을 때만 보내요. 키는 이 폰의 보안 저장소에만 있어요.';
  }

  @override
  String get walkBackupSettingsTitle => '백업';

  @override
  String get walkBackupSettingsCreate => '백업 파일 만들기';

  @override
  String get walkBackupSettingsRestore => '백업에서 복원';

  @override
  String get walkBackupSettingsUndo => '복원 전으로 되돌리기';

  @override
  String walkBackupSettingsLastAt(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일 전',
      zero: '오늘',
    );
    return '마지막 백업: $_temp0';
  }

  @override
  String get walkBackupSettingsNever => '아직 백업 파일이 없어요';

  @override
  String get walkBackupSettingsStale => '오래됨';

  @override
  String get walkBackupSettingsExcluded => 'API 키와 잠금은 담지 않습니다. 복원 후 다시 입력하세요.';

  @override
  String get walkBackupSettingsCloudNote =>
      '사진 · 동영상 · 첨부 파일은 구글 자동 백업에 들어가지 않아요. 백업 파일을 만들어 두세요.';

  @override
  String get walkBackupSettingsLocked => '일기 잠금을 풀면 백업 · 복원할 수 있어요';

  @override
  String get walkBackupAreaDiary => '일기';

  @override
  String get walkBackupAreaChat => '물어보기 대화';

  @override
  String get walkBackupAreaWiki => 'LLM 위키';

  @override
  String get walkBackupAreaAlarm => '알람';

  @override
  String get walkBackupAreaSettings => '앱 설정';

  @override
  String get walkBackupAreaLocation => '위치 기록';

  @override
  String get walkBackupAreaSchedule => '일정';

  @override
  String walkBackupCountDiary(int entries, int media) {
    final intl.NumberFormat entriesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String entriesString = entriesNumberFormat.format(entries);
    final intl.NumberFormat mediaNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String mediaString = mediaNumberFormat.format(media);

    return '기록 $entriesString · 사진·영상 $mediaString';
  }

  @override
  String walkBackupCountChat(int conversations, int files) {
    final intl.NumberFormat conversationsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String conversationsString = conversationsNumberFormat.format(
      conversations,
    );
    final intl.NumberFormat filesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String filesString = filesNumberFormat.format(files);

    return '$conversationsString개 · 파일 $filesString';
  }

  @override
  String walkBackupCountNotes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '메모 $countString개',
    );
    return '$_temp0';
  }

  @override
  String walkBackupCountAlarms(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '알람 $countString개',
    );
    return '$_temp0';
  }

  @override
  String walkBackupCountPoints(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return '점 $pointsString';
  }

  @override
  String walkBackupCountSchedule(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '일정 $countString개',
    );
    return '$_temp0';
  }

  @override
  String walkBackupSizeSuffix(String counts, String size) {
    return '$counts ($size)';
  }

  @override
  String get walkBackupSheetTitle => '담을 것';

  @override
  String get walkBackupSheetEncrypt => '비밀번호로 잠그기';

  @override
  String get walkBackupSheetUnencrypted => '이 파일은 누구나 열 수 있어요';

  @override
  String get walkBackupSheetLocationUnencrypted => '위치 기록이 암호화 없이 저장돼요';

  @override
  String get walkBackupSheetPassword => '비밀번호';

  @override
  String get walkBackupSheetPasswordAgain => '다시 입력';

  @override
  String get walkBackupSheetPasswordHint => '8자 이상';

  @override
  String get walkBackupSheetPasswordMismatch => '비밀번호가 서로 달라요';

  @override
  String get walkBackupSheetForgetAck => '비밀번호를 잊으면 복원할 수 없어요';

  @override
  String get walkBackupSheetSave => '저장 위치 고르기';

  @override
  String walkBackupExported(String size) {
    return '백업했어요 ($size)';
  }

  @override
  String get walkBackupPasswordTitle => '백업 비밀번호';

  @override
  String get walkBackupPasswordOpen => '열기';

  @override
  String get walkBackupPasswordShow => '비밀번호 보기';

  @override
  String get walkBackupPasswordHide => '비밀번호 숨기기';

  @override
  String get walkBackupRestoreSheetTitle => '복원할 것';

  @override
  String walkBackupRestoreSheetCreated(String date) {
    return '$date 백업';
  }

  @override
  String get walkBackupRestoreSheetReplaces => '지금 데이터를 바꿉니다';

  @override
  String get walkBackupRestoreSheetNewer => '앱을 업데이트해야 복원할 수 있어요';

  @override
  String get walkGiveBackupOlder => '예전 형식이라 복원할 수 없어요';

  @override
  String get walkGivePeopleSection => '주고받은 사람';

  @override
  String get walkGiveContactsSection => '전화번호부';

  @override
  String get walkGiveFindInContacts => '전화번호부에서 찾기';

  @override
  String walkGiveAddName(String name) {
    return '\'$name\' 새로 추가';
  }

  @override
  String walkGiveSamePersonAsk(String name, String josa) {
    String _temp0 = intl.Intl.selectLogic(josa, {'gwa': '과', 'other': '와'});
    return '이미 있는 $name$_temp0 같은 사람인가요?';
  }

  @override
  String get walkGiveSamePerson => '같은 사람';

  @override
  String get walkGiveOtherPerson => '다른 사람';

  @override
  String get walkGiveTypeWedding => '결혼';

  @override
  String get walkGiveTypeFuneral => '장례';

  @override
  String get walkGiveTypeBirthday => '생일';

  @override
  String get walkGiveTypeFirstBirthday => '돌잔치';

  @override
  String get walkGiveTypeHoliday => '명절';

  @override
  String get walkGiveTypeOther => '기타';

  @override
  String walkGiveEventOf(String name, String type) {
    return '$name $type';
  }

  @override
  String walkGiveEventMine(String type) {
    return '내 $type';
  }

  @override
  String walkGiveEventInMonth(String month, String type) {
    return '$month $type';
  }

  @override
  String walkGiveItemCount(int count) {
    return '물건 $count개';
  }

  @override
  String get walkGiveItem => '물건 (선택)';

  @override
  String walkGiveNewEventOn(String when) {
    return '새 행사 · $when';
  }

  @override
  String get walkGiveToday => '오늘';

  @override
  String get walkGiveEventGone => '지워진 행사예요';

  @override
  String get walkGiveEventSheetTitle => '어느 행사인가요?';

  @override
  String walkGiveBaseDate(String date) {
    return '기준 날짜 · $date';
  }

  @override
  String get walkGiveBaseDateHint => '이 날짜로 행사를 찾고, 없으면 새로 만들어요';

  @override
  String get walkGiveNewEvent => '새 행사로 만들기';

  @override
  String get walkGiveNewEventHint => '비슷한 행사가 있어도 따로 적어요';

  @override
  String walkGiveTypeEvents(String type) {
    return '$type 행사';
  }

  @override
  String get walkGiveEventTitle => '행사 이름';

  @override
  String walkGiveGivenTo(String name, String type) {
    return '$name에게 준 것 ($type)';
  }

  @override
  String walkGiveReceivedFrom(String name, String type) {
    return '$name에게 받은 것 ($type)';
  }

  @override
  String walkGiveMoreEntries(int count) {
    return '외 $count건';
  }

  @override
  String walkGiveSavedNotice(String name, int count) {
    return '$name 님을 적었어요 · 이번에 $count명';
  }

  @override
  String get walkGiveTypeNameHint => '예: 집들이, 병문안';

  @override
  String get walkGiveDiscardTitle => '적던 것을 버릴까요?';

  @override
  String get walkGiveDiscardBody => '적은 내용은 저장되지 않아요.';

  @override
  String get walkGiveDiscard => '버리기';

  @override
  String get walkBackupRestoreAction => '복원';

  @override
  String get walkBackupRestoreConfirmTitle => '복원할까요?';

  @override
  String walkBackupRestoreConfirmBody(String date) {
    return '고른 영역의 지금 데이터를 백업($date) 것으로 바꿉니다. 지금 데이터는 되돌리기용으로 잠시 보관됩니다.';
  }

  @override
  String get walkBackupUndoConfirmTitle => '복원 전으로 되돌릴까요?';

  @override
  String get walkBackupUndoConfirmBody =>
      '마지막 복원으로 바뀐 영역을 복원 전 데이터로 되돌립니다. 한 번만 할 수 있어요.';

  @override
  String get walkBackupUndoConfirmAction => '되돌리기';

  @override
  String get walkBackupResultTitle => '복원을 마쳤어요';

  @override
  String get walkBackupResultRestart => '앱을 다시 시작합니다.';

  @override
  String get walkBackupRestartAction => '다시 시작';

  @override
  String get walkBackupNoticeAlarmSound => '백업에 없는 알람음은 기본 알람음으로 바꿨어요.';

  @override
  String get walkBackupNoticeAlarmResync => '알람을 다시 걸지 못했어요. 알람 화면을 열면 다시 걸어요.';

  @override
  String get walkBackupNoticeScheduleResync =>
      '일정 알림을 다시 걸지 못했어요. 일정 화면을 열면 다시 걸어요.';

  @override
  String get walkBackupNoticeAlarmPermission => '알람 권한을 켜 주세요.';

  @override
  String get walkBackupNoticeLocationOff => '위치 기록은 꺼져 있어요. 지도 설정에서 켜세요.';

  @override
  String get walkBackupNoticeLocationRetention =>
      '보관 기간이 지난 위치 기록은 다음 정리 때 지워져요.';

  @override
  String get walkBackupNoticeApiKey => '물어보기 API 키를 다시 넣어 주세요.';

  @override
  String get walkBackupNoticeTransitKey => '길찾기 ODsay 키를 다시 넣어 주세요.';

  @override
  String get walkBackupRecoveryTitle => '앱을 다시 시작해 주세요';

  @override
  String get walkBackupRecoveryBody => '복원을 끝내지 못했어요. 다시 시작하면 복원 전 데이터로 되돌립니다.';

  @override
  String get walkBackupStepExporting => '백업 파일을 만드는 중…';

  @override
  String get walkBackupStepSaving => '저장하는 중…';

  @override
  String get walkBackupStepInspecting => '백업 파일을 확인하는 중…';

  @override
  String get walkBackupStepRestoring => '복원하는 중…';

  @override
  String get walkBackupStepUndoing => '되돌리는 중…';

  @override
  String get walkBackupFailNotBackup => '백업 파일이 아니에요';

  @override
  String get walkBackupFailNewer => '더 새 버전의 앱에서 만든 백업이에요. 앱을 업데이트해 주세요';

  @override
  String get walkBackupFailPassword => '비밀번호가 틀렸거나 파일이 손상됐어요';

  @override
  String get walkBackupFailIntegrity => '백업 파일이 손상됐어요';

  @override
  String get walkBackupFailNoSpace => '저장 공간이 부족해요';

  @override
  String get walkBackupFailCancelled => '취소했어요';

  @override
  String get walkBackupFailIo => '백업 작업을 하지 못했어요';

  @override
  String get walkTransitSettingsTitle => '길찾기 설정';

  @override
  String get walkTransitKeyTitle => 'ODsay 키';

  @override
  String get walkTransitKeyEmpty => '키가 없어요';

  @override
  String get walkTransitKeyStatusConnected => '연결됨';

  @override
  String get walkTransitKeyStatusUnverified => '확인 전';

  @override
  String get walkTransitKeyInputHint => '키 붙여넣기';

  @override
  String get walkTransitKeySave => '저장';

  @override
  String get walkTransitKeyDelete => '키 삭제';

  @override
  String get walkTransitKeyDeleteTitle => '길찾기 키를 지울까요?';

  @override
  String get walkTransitKeyDeleteBody =>
      '저장한 키가 이 기기에서 지워져요. 다시 쓰려면 키를 새로 넣어야 해요.';

  @override
  String get walkTransitKeySaved => '길찾기 키를 연결했어요';

  @override
  String get walkTransitKeySavedUnverified => '확인 없이 저장했어요';

  @override
  String get walkTransitKeySaveFailed => '키를 저장하지 못했어요';

  @override
  String get walkTransitKeyDeleted => '키를 지웠어요';

  @override
  String get walkTransitKeyDeleteFailed => '키를 지우지 못했어요';

  @override
  String get walkTransitKeyUnverifiedTitle => '확인 못 했어요';

  @override
  String get walkTransitKeyUnverifiedBody => '그래도 저장할까요?';

  @override
  String get walkTransitKeyUnverifiedConfirm => '그래도 저장';

  @override
  String get walkTransitFailureCause => '원인';

  @override
  String get walkTransitKeyNetworkFailed => 'ODsay 에 연결하지 못했어요';

  @override
  String get walkTransitKeyRejectedHint =>
      'ODsay 콘솔(lab.odsay.com)에서 이 키의 플랫폼과 등록값을 확인해 주세요. Android 키는 패키지 이름 com.karma.walk, 서버 키는 등록한 IP, 웹 키는 등록한 URI 에서 부를 때만 통해요.';

  @override
  String walkTransitKeyUnverifiedBodyWithCause(String cause) {
    return '원인: $cause\n\n그래도 저장할까요?';
  }

  @override
  String get walkTransitUnexpected => '예상하지 못한 오류가 났어요';

  @override
  String get walkTransitKeyGuide =>
      'lab.odsay.com 에서 키를 발급받아요. 플랫폼은 Android, 패키지 이름은 com.karma.walk 로 등록해 주세요.';

  @override
  String get walkTransitFrom => '출발';

  @override
  String get walkTransitTo => '도착';

  @override
  String get walkTransitSwap => '출발 · 도착 바꾸기';

  @override
  String get walkTransitPickHint => '눌러서 고르기';

  @override
  String get walkTransitLocating => '현재 위치 찾는 중…';

  @override
  String get walkTransitLocationFailed => '현재 위치를 못 찾았어요 · 눌러서 고르기';

  @override
  String get walkTransitCurrentLocation => '현재 위치';

  @override
  String get walkTransitHome => '집';

  @override
  String get walkTransitWork => '회사';

  @override
  String get walkTransitMyPlaces => '내 장소';

  @override
  String get walkTransitFrequent => '자주 간 곳';

  @override
  String get walkTransitRecent => '최근';

  @override
  String get walkTransitPlaceFallback => '고른 곳';

  @override
  String get walkTransitIdle => '도착을 골라 주세요';

  @override
  String get walkTransitIdleFrom => '출발을 골라 주세요';

  @override
  String get walkTransitIdleBody => '출발과 도착이 정해지면 바로 길을 찾아요';

  @override
  String walkTransitFetchedAgo(int minutes) {
    return '$minutes분 전 결과';
  }

  @override
  String get walkTransitFetchedJustNow => '방금 받은 결과';

  @override
  String get walkTransitRefresh => '새로고침';

  @override
  String get walkTransitNote => '환승 · 배차 대기 시간은 빠질 수 있어요';

  @override
  String walkTransitTotal(int minutes) {
    return '$minutes분';
  }

  @override
  String walkTransitTotalHours(int hours, int minutes) {
    return '$hours시간 $minutes분';
  }

  @override
  String walkTransitTotalHoursOnly(int hours) {
    return '$hours시간';
  }

  @override
  String walkTransitTransfers(int count) {
    return '환승 $count';
  }

  @override
  String walkTransitWalk(int minutes) {
    return '도보 $minutes분';
  }

  @override
  String walkTransitFare(String fare) {
    return '$fare원';
  }

  @override
  String get walkTransitMissingKey => '길찾기 키가 필요해요';

  @override
  String get walkTransitMissingKeyBody => 'ODsay 키를 넣으면 대중교통 경로를 볼 수 있어요';

  @override
  String get walkTransitOpenKeySettings => '키 설정';

  @override
  String get walkTransitKeyRejected => 'ODsay 가 키를 받지 않았어요';

  @override
  String get walkTransitQuota => '오늘 무료 한도를 다 썼어요';

  @override
  String get walkTransitQuotaBody => '내일 다시 찾아볼 수 있어요';

  @override
  String get walkTransitNetwork => '인터넷 연결을 확인해 주세요';

  @override
  String get walkTransitNoRoute => '대중교통 경로가 없어요';

  @override
  String get walkTransitTooClose => '걸어서 가는 거리예요';

  @override
  String get walkTransitTooCloseBody => '출발과 도착이 가까워 대중교통 경로가 없어요';

  @override
  String get walkTransitServer => '길을 찾지 못했어요';

  @override
  String get walkTransitMenuKeySettings => '길찾기 키 설정';

  @override
  String get walkTransitSearchHint => '역 · 정류장 · 주소 검색';

  @override
  String get walkTransitSetHome => '집 정하기';

  @override
  String get walkTransitSetWork => '회사 정하기';

  @override
  String get walkTransitSaveHint => '길게 눌러 지금 고른 곳으로 저장';

  @override
  String get walkTransitSavedHome => '지금 고른 곳을 집으로 저장했어요';

  @override
  String get walkTransitSavedWork => '지금 고른 곳을 회사로 저장했어요';

  @override
  String get walkTransitSaveNothing => '먼저 장소를 골라 주세요';

  @override
  String get walkTransitSaveFailed => '저장하지 못했어요';

  @override
  String get walkTransitResults => '검색 결과';

  @override
  String walkTransitFindAddress(String query) {
    return '주소로 찾기: \"$query\"';
  }

  @override
  String get walkTransitLocateFailed => '현재 위치를 찾지 못했어요';

  @override
  String get walkTransitDetailTitle => '경로 상세';

  @override
  String walkTransitLegWalk(int minutes, int meters) {
    return '도보 $minutes분(${meters}m)';
  }

  @override
  String walkTransitLegTransferWalk(int minutes) {
    return '환승 도보 $minutes분';
  }

  @override
  String walkTransitLegStops(String start, String end) {
    return '$start → $end';
  }

  @override
  String walkTransitLegSubwayInfo(int count, int minutes) {
    return '$count개 역 · $minutes분';
  }

  @override
  String walkTransitLegWay(String way) {
    return '$way 방면';
  }

  @override
  String walkTransitLegBusInfo(int count, int minutes) {
    return '$count개 정류장 · $minutes분';
  }

  @override
  String get walkChatUsageStoryClassify => '스토리 고르기';

  @override
  String get walkDiaryStoryAiTitle => '이 스토리에 올릴까요?';

  @override
  String get walkDiaryStoryAiNewLabel => '새 스토리';

  @override
  String get walkDiaryStoryAiNewHint => '스토리 이름';

  @override
  String get walkDiaryStoryAiAccept => '여기에 올리기';

  @override
  String get walkDiaryStoryAiCreateAccept => '만들고 올리기';

  @override
  String get walkDiaryStoryAiOther => '다른 스토리 고르기';

  @override
  String get walkDiaryStoryAiConsentTitle => 'AI가 스토리 고르기';

  @override
  String walkDiaryStoryAiConsentNotice(String vendor) {
    return '올릴 때 글 · 시각 · 장소 이름 · 태그와 진행 중인 스토리 이름, 스토리마다 최근 기록 몇 개의 앞부분이 $vendor로 전송돼 어울리는 스토리를 골라요. 일기 설정에서 끌 수 있어요.';
  }

  @override
  String get walkDiaryStoryAiConsentAccept => '켜기';

  @override
  String get walkDiaryStoryAiConsentDecline => '안 함';

  @override
  String get walkDiaryStoryAiSetting => 'AI가 스토리 고르기';

  @override
  String get walkDiaryStoryAiSettingDescription =>
      '올릴 때 어울리는 스토리를 추천하거나 새 스토리를 제안해요. 물어보기에 연결한 키를 써요.';

  @override
  String walkDiaryStoryBundled(int count, String title) {
    return '기록 $count개를 \'$title\' 스토리로 묶었어요';
  }

  @override
  String get walkDiaryStoryAutoBadge => '자동';

  @override
  String get walkChatToolGenerateImage => '그림 그리는 중';

  @override
  String get walkChatToolMadeImage => '그림 만듦';

  @override
  String get walkChatToolFillForm => '작성 화면 채우는 중';

  @override
  String get walkChatToolFilledForm => '작성 화면 채움';

  @override
  String walkChatEventFormOpen(String title, String when) {
    return '일정 작성 열기 — $title · $when';
  }

  @override
  String walkChatEventFormSaved(String title, String when) {
    return '저장함 — $title · $when';
  }

  @override
  String walkChatDiaryFormOpen(String first) {
    return '일기 쓰기 열기 — $first';
  }

  @override
  String walkChatDiaryFormSaved(String first) {
    return '올림 — $first';
  }

  @override
  String get walkDiaryAiFillHint => '예: 오늘 한강에서 친구랑 자전거 탔어';

  @override
  String get walkChatEventSaved => '일정에 저장했어요';

  @override
  String get walkChatToolImageFailed => '그림 못 만듦';

  @override
  String get walkChatUsageImageGenerate => '그림 만들기';

  @override
  String get walkChatToolSearchChats => '지난 대화 찾는 중';

  @override
  String walkChatToolFoundChats(int count) {
    return '지난 대화 $count개';
  }

  @override
  String get walkChatUsageAutoMemory => '자동 기억';

  @override
  String get walkChatAutoMemory => '대화 자동 기억';

  @override
  String get walkChatAutoMemoryNote =>
      '대화를 떠나면(새 대화 · 다른 대화 · 탭 이동 · 앱 닫기) 그 대화에서 오래 쓸 내용(나에 대한 사실 · 선호 · 진행 중인 일 · 결정)을 위키에 저장하고, 다음 대화에서 지난 대화를 찾아 참고해요. 정리할 때 대화 글이 연결한 벤더의 저렴한 모델로 보내져요.';

  @override
  String get walkChatAutoMemoryFailed => '설정을 바꾸지 못했어요';

  @override
  String get walkChatWikiAutoBadge => '자동';

  @override
  String get walkChatToneTitle => '말투';

  @override
  String get walkChatToneStandard => '기본';

  @override
  String get walkChatToneWarm => '다정한 존댓말';

  @override
  String get walkChatToneCasual => '친구처럼 반말';

  @override
  String get walkChatToneTerse => '짧고 건조하게';

  @override
  String get walkChatToneCustom => '직접 입력';

  @override
  String get walkChatToneCustomTitle => '말투 직접 입력';

  @override
  String get walkChatToneCustomHint => '예: 존댓말로, 이모지는 조금만';

  @override
  String get walkChatToneSheetHint => '다음 질문부터 이 말투로 답해요';

  @override
  String get walkChatImageGenTitle => '그림 만들기';

  @override
  String get walkChatImageGenHint =>
      'OpenAI 에 연결했을 때 요청하면 그림을 만들어 답에 붙여요. 한 장마다 요금이 들어요';

  @override
  String get walkChatAnswerSection => '답';

  @override
  String get walkChatImageMissing => '그림을 찾을 수 없어요';

  @override
  String get walkChatCopyText => '글 복사';

  @override
  String get walkChatCopied => '복사했어요';

  @override
  String get walkScheduleAllDay => '종일';

  @override
  String get walkScheduleTomorrow => '내일';

  @override
  String walkScheduleDayOf(int index, int total) {
    return '($index/$total일)';
  }

  @override
  String walkScheduleEveryDay(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n일마다',
      one: '매일',
    );
    return '$_temp0';
  }

  @override
  String walkScheduleEveryWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n주마다',
      one: '매주',
    );
    return '$_temp0';
  }

  @override
  String walkScheduleEveryMonth(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n개월마다',
      one: '매월',
    );
    return '$_temp0';
  }

  @override
  String walkScheduleEveryYear(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n년마다',
      one: '매년',
    );
    return '$_temp0';
  }

  @override
  String get walkScheduleWeekdaySeparator => ', ';

  @override
  String walkScheduleOnWeekdays(String days) {
    return '$days';
  }

  @override
  String walkScheduleOnMonthDay(int day) {
    return '$day일';
  }

  @override
  String walkScheduleOnNthWeekday(String nth, String weekday) {
    return '$nth번째 $weekday';
  }

  @override
  String walkScheduleOnLastWeekday(String weekday) {
    return '마지막 $weekday';
  }

  @override
  String get walkScheduleOnLastDay => '마지막 날';

  @override
  String walkScheduleUntil(String date) {
    return '$date까지';
  }

  @override
  String walkScheduleCount(int n) {
    return '$n회';
  }

  @override
  String get walkScheduleReminderAtStart => '정각';

  @override
  String get walkScheduleReminderSameDay => '당일';

  @override
  String walkScheduleReminderMinutesBefore(int n) {
    return '$n분 전';
  }

  @override
  String walkScheduleReminderHoursBefore(int n) {
    return '$n시간 전';
  }

  @override
  String walkScheduleReminderDaysBefore(int n) {
    return '$n일 전';
  }

  @override
  String walkScheduleReminderWeeksBefore(int n) {
    return '$n주 전';
  }

  @override
  String get walkScheduleViewMonth => '월';

  @override
  String get walkScheduleViewWeek => '주';

  @override
  String get walkScheduleViewDay => '일';

  @override
  String get walkScheduleViewList => '목록';

  @override
  String get walkScheduleToday => '오늘';

  @override
  String get walkSchedulePrevious => '이전';

  @override
  String get walkScheduleNext => '다음';

  @override
  String get walkScheduleEmptyFirst => '일정을 적어 두면 제때 알려 줘요';

  @override
  String get walkScheduleEmptyDay => '이 날은 일정이 없어요';

  @override
  String get walkScheduleEmptyUpcoming => '다가오는 일정이 없어요';

  @override
  String walkScheduleShowEarlier(String month) {
    return '$month 일정 보기';
  }

  @override
  String get walkScheduleListRange => '1년 뒤까지의 일정이에요';

  @override
  String get walkScheduleLoadFailed => '일정을 불러오지 못했어요';

  @override
  String walkScheduleDayCell(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$date, 일정 $count개',
      zero: '$date, 일정 없음',
    );
    return '$_temp0';
  }

  @override
  String walkScheduleMore(int count) {
    return '+$count';
  }

  @override
  String get walkScheduleRepeats => '반복';

  @override
  String get walkScheduleDefaultCategory => '내 일정';

  @override
  String get walkScheduleNewEvent => '새 일정';

  @override
  String get walkScheduleNewAllDayEvent => '새 종일 일정';

  @override
  String get walkScheduleEditEvent => '일정 고치기';

  @override
  String get walkScheduleEdit => '고치기';

  @override
  String get walkScheduleDuplicate => '복제';

  @override
  String get walkScheduleDelete => '지우기';

  @override
  String get walkScheduleClose => '닫기';

  @override
  String get walkScheduleTitle => '제목';

  @override
  String get walkScheduleUntitled => '(제목 없음)';

  @override
  String get walkScheduleStart => '시작';

  @override
  String get walkScheduleEnd => '끝';

  @override
  String get walkScheduleEndBeforeStart => '끝이 시작보다 앞이에요';

  @override
  String walkScheduleOverlap(String title, int others) {
    String _temp0 = intl.Intl.pluralLogic(
      others,
      locale: localeName,
      other: '같은 시간에 다른 일정이 있어요: $title 외 $others개',
      zero: '같은 시간에 다른 일정이 있어요: $title',
    );
    return '$_temp0';
  }

  @override
  String get walkScheduleCategory => '분류';

  @override
  String get walkSchedulePlace => '장소';

  @override
  String get walkScheduleFindPlace => '장소 찾기';

  @override
  String get walkScheduleNote => '메모';

  @override
  String get walkScheduleReminder => '알림';

  @override
  String get walkScheduleWhen => '날짜와 시각';

  @override
  String get walkScheduleDiscardTitle => '작성을 그만둘까요?';

  @override
  String get walkScheduleDiscardContent => '바꾼 내용은 저장되지 않아요.';

  @override
  String get walkScheduleDiscardConfirm => '그만두기';

  @override
  String get walkScheduleSaveFailed => '일정을 저장하지 못했어요';

  @override
  String get walkScheduleGone => '지워진 일정이에요';

  @override
  String get walkScheduleRuleUnreadable => '반복 규칙을 읽을 수 없어 첫 일정만 보여요';

  @override
  String get walkScheduleDeleteTitle => '일정을 지울까요?';

  @override
  String get walkScheduleDeleteContent => '휴지통으로 옮겨요. 30일 뒤에 완전히 지워져요.';

  @override
  String get walkScheduleDeleteSeriesContent =>
      '이 일정의 반복 전체를 휴지통으로 옮겨요. 30일 뒤에 완전히 지워져요.';

  @override
  String get walkScheduleTrashed => '일정을 휴지통으로 옮겼어요';

  @override
  String get walkScheduleTrashFailed => '휴지통으로 옮기지 못했어요. 다시 시도해 주세요';

  @override
  String get walkScheduleUndo => '되돌리기';

  @override
  String get walkScheduleRestoreFailed => '되돌리지 못했어요';

  @override
  String get walkScheduleEmptyFirstHint => '＋ 를 눌러 첫 일정을 적어 보세요';

  @override
  String get walkScheduleLongPressHint => '일정을 길게 누르면 고치기 · 복제 · 지우기';

  @override
  String get walkScheduleGridHint =>
      '빈 시간을 길게 누르면 새 일정, 일정을 길게 누르면 고치기 · 복제 · 지우기';

  @override
  String get walkScheduleRepeatNone => '안 함';

  @override
  String get walkScheduleRepeatCustom => '직접';

  @override
  String get walkScheduleRepeatInterval => '간격';

  @override
  String get walkScheduleRepeatIntervalRange => '1~99 사이로 적어 주세요';

  @override
  String get walkScheduleRepeatUnitDay => '일';

  @override
  String get walkScheduleRepeatUnitWeek => '주';

  @override
  String get walkScheduleRepeatUnitMonth => '월';

  @override
  String get walkScheduleRepeatUnitYear => '년';

  @override
  String get walkScheduleRepeatWeekdays => '요일';

  @override
  String get walkScheduleRepeatMonthDay => '날';

  @override
  String get walkScheduleRepeatEnds => '반복 끝';

  @override
  String get walkScheduleRepeatEndNever => '없음';

  @override
  String get walkScheduleRepeatEndUntil => '날짜까지';

  @override
  String get walkScheduleRepeatEndCount => '횟수';

  @override
  String get walkScheduleRepeatCountRange => '1~999 사이로 적어 주세요';

  @override
  String get walkScheduleRepeatLastDay => '마지막 날짜';

  @override
  String get walkScheduleRepeatUntilBeforeStart => '반복이 끝나는 날이 첫 일정보다 앞이에요';

  @override
  String get walkScheduleRepeatDone => '완료';

  @override
  String walkScheduleRepeatMovedStart(String date) {
    return '반복에 맞춰 $date로 옮겨 저장해요';
  }

  @override
  String walkScheduleRepeatMovedFollowing(String date) {
    return '‘이후 모두’로 고치면 $date부터예요';
  }

  @override
  String walkScheduleAllBecomes(String date, String rule) {
    return '반복 전체가 바뀌어요. $date부터 $rule.';
  }

  @override
  String walkScheduleAllSingle(String date) {
    return '$date 하루만 남아요.';
  }

  @override
  String walkScheduleViewedGone(String date) {
    return '보고 있던 $date에는 더 이상 없어요.';
  }

  @override
  String walkScheduleViewedStays(String date) {
    return '보고 있던 $date에는 그대로 있어요.';
  }

  @override
  String get walkScheduleRepeatShifted =>
      '옮긴 날짜에 맞춘 반복이에요. 이 일정만 고치면 반복은 그대로예요';

  @override
  String get walkScheduleRepeatOverridden => '따로 고친 일정이라 반복은 여기서 바꿀 수 없어요';

  @override
  String get walkScheduleRepeatUnreadable => '읽을 수 없는 반복';

  @override
  String get walkScheduleRepeatUnreadableLocked =>
      '반복 규칙을 읽을 수 없어 날짜와 시각, 반복은 바꿀 수 없어요. 다른 내용은 반복 전체에 저장해요';

  @override
  String get walkScheduleRepeatAllOnly => '바꾼 내용이 모든 반복에 저장돼요';

  @override
  String get walkScheduleScopeEditTitle => '어디까지 고칠까요?';

  @override
  String get walkScheduleScopeDeleteTitle => '어디까지 지울까요?';

  @override
  String get walkScheduleScopeThis => '이 일정만';

  @override
  String get walkScheduleScopeFollowing => '이후 모두';

  @override
  String get walkScheduleScopeAll => '모두';

  @override
  String get walkScheduleDropTitle => '이대로 저장할까요?';

  @override
  String walkScheduleDropOverrides(int n) {
    return '따로 고친 날 $n개';
  }

  @override
  String walkScheduleDropCancelled(int n) {
    return '지운 날 $n개';
  }

  @override
  String walkScheduleDropContent(String items) {
    return '$items가 사라져요.';
  }

  @override
  String get walkScheduleChangedMeanwhile => '그사이 일정이 바뀌었어요. 확인하고 다시 저장해 주세요';

  @override
  String get walkScheduleChangedMeanwhileDelete => '그사이 일정이 바뀌어 지우지 않았어요';

  @override
  String get walkScheduleEdited => '일정을 고쳤어요';

  @override
  String get walkScheduleEditedAll => '모든 반복에 저장했어요';

  @override
  String get walkScheduleDeleted => '일정을 지웠어요';

  @override
  String get walkScheduleDeleteFailed => '일정을 지우지 못했어요. 다시 시도해 주세요';

  @override
  String get walkScheduleUndoConflict => '그사이 일정이 바뀌어 되돌리지 않았어요';

  @override
  String get walkScheduleSettingsTitle => '일정 설정';

  @override
  String get walkScheduleWeekStart => '한 주의 시작';

  @override
  String get walkScheduleWeekStartHint => '일정 달력에만 적용돼요';

  @override
  String get walkScheduleDefaultReminders => '기본 알림';

  @override
  String get walkScheduleDefaultRemindersHint => '새 일정에 붙는 알림이에요';

  @override
  String get walkScheduleTimedEvents => '시각 있는 일정';

  @override
  String get walkScheduleAllDayEvents => '종일 일정';

  @override
  String get walkScheduleAllDayReminderTime => '종일 일정 알림 시각';

  @override
  String get walkScheduleReminderNone => '없음';

  @override
  String get walkScheduleNotificationDescription => '일정 알림을 보여줘요';

  @override
  String get walkScheduleExactAlarmDescription => '일정 알림이 제시각에 와요';

  @override
  String get walkScheduleSettingsSaveFailed => '설정을 저장하지 못했어요';

  @override
  String get walkScheduleCategories => '분류 관리';

  @override
  String get walkScheduleCategoryNew => '새 분류';

  @override
  String get walkScheduleCategoryEdit => '분류 고치기';

  @override
  String get walkScheduleCategoryName => '이름';

  @override
  String get walkScheduleCategoryColor => '색';

  @override
  String walkScheduleColorName(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'blue': '파랑',
      'red': '빨강',
      'green': '초록',
      'orange': '주황',
      'purple': '보라',
      'cyan': '청록',
      'pink': '분홍',
      'other': '올리브',
    });
    return '$_temp0';
  }

  @override
  String get walkScheduleCategorySave => '저장';

  @override
  String get walkScheduleCategoryHint =>
      '끈 분류의 일정은 보이지 않지만 알림은 와요. 분류를 길게 누르면 고치기 · 지우기';

  @override
  String get walkScheduleCategoryDeleteTitle => '분류를 지울까요?';

  @override
  String walkScheduleCategoryDeleteContent(String target) {
    return '이 분류의 일정은 ‘$target’ 분류로 옮겨요.';
  }

  @override
  String get walkScheduleCategoryDeleted => '분류를 지웠어요';

  @override
  String get walkScheduleCategoryDeleteFailed => '분류를 지우지 못했어요. 다시 시도해 주세요';

  @override
  String get walkScheduleCategorySaveFailed => '분류를 저장하지 못했어요. 다시 시도해 주세요';

  @override
  String get walkScheduleCategoriesLoadFailed => '분류를 불러오지 못했어요';

  @override
  String get walkScheduleTrash => '휴지통';

  @override
  String get walkScheduleTrashEmpty => '휴지통이 비어 있어요';

  @override
  String walkScheduleTrashDaysLeft(int days) {
    return '$days일 남음';
  }

  @override
  String get walkScheduleTrashDueToday => '오늘 지워져요';

  @override
  String get walkScheduleTrashHint =>
      '일정을 누르면 되살리거나 완전히 지울 수 있어요. 30일이 지나면 저절로 지워져요.';

  @override
  String get walkScheduleTrashRestore => '되살리기';

  @override
  String get walkScheduleTrashPurge => '완전히 지우기';

  @override
  String get walkScheduleTrashPurgeTitle => '완전히 지울까요?';

  @override
  String get walkScheduleTrashPurgeContent => '되돌릴 수 없어요.';

  @override
  String get walkScheduleTrashPurgeSeriesContent =>
      '이 일정의 반복 전체가 지워져요. 되돌릴 수 없어요.';

  @override
  String get walkScheduleTrashRestored => '일정을 되살렸어요';

  @override
  String get walkScheduleTrashPurged => '일정을 완전히 지웠어요';

  @override
  String get walkScheduleTrashRestoreFailed => '되살리지 못했어요. 다시 시도해 주세요';

  @override
  String get walkScheduleTrashPurgeFailed => '지우지 못했어요. 다시 시도해 주세요';

  @override
  String get walkScheduleReminderAdd => '알림 추가';

  @override
  String walkScheduleReminderMax(int n) {
    return '$n개까지 넣을 수 있어요';
  }

  @override
  String walkScheduleReminderRemove(String label) {
    return '알림 빼기: $label';
  }

  @override
  String get walkScheduleReminderCustom => '직접 입력';

  @override
  String get walkScheduleReminderAmount => '얼마나 전에';

  @override
  String get walkScheduleReminderUnitMinute => '분';

  @override
  String get walkScheduleReminderUnitHour => '시간';

  @override
  String get walkScheduleReminderUnitDay => '일';

  @override
  String walkScheduleReminderTooFar(int days) {
    return '$days일 전까지 넣을 수 있어요';
  }

  @override
  String get walkScheduleReminderDuplicate => '이미 있는 알림이에요';

  @override
  String get walkScheduleReminderAddConfirm => '추가';

  @override
  String get walkScheduleRemindersFailed => '알림을 걸지 못했어요';

  @override
  String get walkScheduleNotificationBlocked => '알림이 꺼져 있어 일정을 알려 드릴 수 없어요';

  @override
  String get walkScheduleSearch => '일정 검색';

  @override
  String get walkScheduleSearchHint => '제목 · 메모 · 장소로 찾기';

  @override
  String get walkScheduleSearchPrompt => '찾을 말을 입력해 보세요';

  @override
  String get walkScheduleSearchNoResults => '찾는 일정이 없어요';

  @override
  String walkScheduleHiddenCategories(int count) {
    return '숨긴 분류 $count개';
  }

  @override
  String get walkScheduleHiddenCategoriesShow => '분류 보기';

  @override
  String get walkScheduleCategoryHidden => '숨김';

  @override
  String get walkScheduleSavedHidden => '숨긴 분류에 저장했어요. 일정 화면에는 보이지 않아요';

  @override
  String get walkScheduleCategoryDeleteHidden =>
      '그 분류는 지금 숨겨져 있어 일정 화면에 보이지 않아요. 알림은 와요.';

  @override
  String get walkScheduleViewTodo => '할 일';

  @override
  String get walkTodoAddTitle => '할 일 추가';

  @override
  String walkScheduleDayTodos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '할 일 $count개',
    );
    return '$_temp0';
  }

  @override
  String get walkTodoGroupOverdue => '지난 마감';

  @override
  String get walkTodoGroupToday => '오늘';

  @override
  String get walkTodoGroupUpcoming => '앞으로';

  @override
  String get walkTodoGroupSomeday => '날짜 없음';

  @override
  String walkTodoGroupDone(int count) {
    return '완료 $count';
  }

  @override
  String get walkTodoClearDone => '완료 비우기';

  @override
  String walkTodoClearDoneTitle(int count) {
    return '완료한 할 일 $count개를 지울까요?';
  }

  @override
  String get walkTodoClearDoneBody => '지우면 되돌릴 수 없어요.';

  @override
  String get walkTodoEmpty => '할 일을 적어 두세요';

  @override
  String get walkTodoInputHint => '할 일을 짧게 적어 보세요';

  @override
  String get walkTodoSend => '넣기';

  @override
  String get walkTodoAiWorking => '정리하는 중…';

  @override
  String get walkTodoAiFailed => 'AI 정리를 못 해 적은 그대로 넣었어요';

  @override
  String get walkTodoDeleted => '할 일을 지웠어요';

  @override
  String get walkTodoUndo => '되돌리기';

  @override
  String walkTodoAdded(int count) {
    return '할 일 $count개를 넣었어요';
  }

  @override
  String get walkTodoSaveFailed => '할 일을 저장하지 못했어요';

  @override
  String get walkTodoLoadFailed => '할 일을 불러오지 못했어요';

  @override
  String get walkTodoConfirmTitle => '할 일 확인';

  @override
  String walkTodoConfirmAdd(int count) {
    return '$count개 넣기';
  }

  @override
  String get walkTodoDueNone => '마감 없음';

  @override
  String get walkTodoDueClear => '마감 지우기';

  @override
  String get walkTodoDueLabel => '마감';

  @override
  String get walkTodoEditTitle => '할 일 고치기';

  @override
  String get walkTodoTitleLabel => '제목';

  @override
  String get walkTodoNoteLabel => '메모';

  @override
  String get walkTodoDone => '끝냄';

  @override
  String get walkChatUsageTodoParse => '할 일 정리';

  @override
  String get walkAiFillHint => 'AI로 채우기 — 짧게 적어 보세요';

  @override
  String get walkAiFillSend => 'AI로 채우기';

  @override
  String get walkAiFillWorking => 'AI가 채우는 중…';

  @override
  String get walkAiFillConsentTitle => 'AI로 채우기';

  @override
  String get walkAiFillConsentAccept => '켜기';

  @override
  String get walkAiFillConsentDecline => '안 함';

  @override
  String get walkAiFillSettingTitle => 'AI로 채우기';

  @override
  String get walkAiFillSettingHint =>
      '일정 같은 작성 화면에서 짧게 적으면 연결한 AI가 칸을 채워요. 저장은 직접 눌러요';

  @override
  String get walkChatUsageAiFill => 'AI로 채우기';

  @override
  String get walkScheduleAiFillHint => '예: 내일 저녁 7시 강남에서 저녁 약속';

  @override
  String walkAiFillConsentNotice(String vendor) {
    return '채울 때 적은 글과 오늘 날짜가 $vendor로 전송돼 작성 화면을 채워요. 저장은 직접 눌러요. 물어보기 설정에서 끌 수 있어요.';
  }

  @override
  String walkChatTodoFormOpen(int count) {
    return '할 일 $count개 확인';
  }

  @override
  String walkChatTodoFormSaved(int count) {
    return '넣음 — 할 일 $count개';
  }

  @override
  String get walkShellTabFeed => '피드';

  @override
  String get walkFunFeedNotConfigured => '피드 서버 설정이 없어요';

  @override
  String get walkFunFeedNotConfiguredHint =>
      'config/feed.json 에 주소와 키를 넣고 --dart-define-from-file=config/feed.json 으로 빌드해 주세요';

  @override
  String get walkFunFeedUnreachable => '맥에서 Supabase 가 켜져 있나요?';

  @override
  String get walkFunFeedUnreachableHint => '피드 서버에 닿지 못했어요';

  @override
  String walkFunFeedServerError(int status) {
    return '피드를 불러오지 못했어요 ($status)';
  }

  @override
  String get walkFunFeedEmpty => '새 글이 없어요';

  @override
  String get walkFunFeedEmptyHint => '새 글이 모이면 여기에 보여요';

  @override
  String get walkFunFeedBookmarks => '북마크';

  @override
  String get walkFunFeedLike => '좋아요';

  @override
  String get walkFunFeedBookmark => '북마크';

  @override
  String get walkFunFeedOpenOriginal => '원문 보기';

  @override
  String get walkFunFeedBestComments => '베스트 댓글';

  @override
  String walkFunFeedReplies(int count) {
    return '답글 $count';
  }

  @override
  String get walkFunFeedLikeFailed => '좋아요를 저장하지 못했어요';

  @override
  String get walkFunFeedBookmarkFailed => '북마크를 저장하지 못했어요';

  @override
  String get walkFunFeedOpenFailed => '원문을 열지 못했어요';

  @override
  String get walkFunFeedImageFailed => '이미지를 불러오지 못했어요';

  @override
  String get walkFunFeedBookmarksEmpty => '북마크한 글이 없어요';

  @override
  String get walkFunFeedBookmarksLoadFailed => '북마크를 불러오지 못했어요';

  @override
  String get walkFunFeedBookmarkRemove => '북마크 해제';

  @override
  String get walkFunFeedBookmarksFootnote => '길게 누르면 북마크를 해제해요';

  @override
  String get walkFunFeedEnd => '새 글을 다 봤어요';

  @override
  String get walkFunFeedEndHint => '다시 불러오면 그 사이 모인 글을 보여 줘요';

  @override
  String get walkFunFeedReload => '다시 불러오기';

  @override
  String get walkChatUsageDiaryMemory => '일기 자동 기억';

  @override
  String get walkChatUsageTasteProfile => '취향 프로필';

  @override
  String get walkChatDiaryMemory => '일기 자동 기억';

  @override
  String get walkChatTasteProfile => '취향 프로필';

  @override
  String walkChatMemoryAutoNote(int days) {
    return '일기 자동 기억은 하루 한 번, 앱을 열 때(일기가 잠겨 있지 않을 때) 새로 쓰거나 고친 일기를 정리해 위키에 남겨요. 처음 켜면 최근 $days일 일기부터 봐요. 취향 프로필은 일주일에 한 번 위키 · 일기 태그와 장소 · 알람을 끈 시각 · 피드 좋아요로 \'내 취향\' 메모를 고쳐 써요(위키 맨 위에 고정, 지우면 꺼져요). 이때 일기 글과 위키가 물어보기에 연결한 AI의 저렴한 모델로 자동으로 보내져요.';
  }

  @override
  String walkChatMemorySaved(int count) {
    return '위키에 $count개 기억했어요';
  }

  @override
  String get walkChatMemoryView => '보기';

  @override
  String get walkChatWikiMemorizeNow => '지금 정리';

  @override
  String get walkChatWikiMemorizing => '최근 대화 · 일기에서 기억할 내용을 찾는 중…';

  @override
  String get walkChatWikiMemorizeNone => '새로 기억할 내용이 없어요';

  @override
  String get walkChatWikiMemorizeUnavailable =>
      '물어보기 설정에서 AI를 연결하고 보내기에 동의하면 정리할 수 있어요';

  @override
  String get walkChatWikiPinnedBadge => '고정';

  @override
  String get walkToolsTabTranslate => '번역';

  @override
  String get walkChatCostFeatureTranslate => '사진 번역';

  @override
  String get walkTranslateTakePhoto => '사진 찍기';

  @override
  String get walkTranslatePickPhoto => '앨범에서';

  @override
  String walkTranslateTarget(String language) {
    return '$language로 번역';
  }

  @override
  String get walkTranslateEmpty => '메뉴판이나 안내문을 찍으면 번역하고 설명해 드려요';

  @override
  String get walkTranslateRecent => '최근 번역';

  @override
  String get walkTranslateNoKey => '번역하려면 물어보기에 AI 키를 연결해 주세요';

  @override
  String get walkTranslateOpenChatSettings => '연결하러 가기';

  @override
  String get walkTranslateConsentTitle => '사진을 보낼까요?';

  @override
  String walkTranslateConsentNotice(String vendor) {
    return '번역하려면 고른 부분의 사진이 $vendor로 보내져요. 사람 얼굴이나 카드 번호가 찍히지 않게 해 주세요.';
  }

  @override
  String get walkTranslateConsentAccept => '보내기';

  @override
  String get walkTranslateConsentDecline => '취소';

  @override
  String get walkTranslateCropTitle => '번역할 부분';

  @override
  String get walkTranslateCropHint => '모서리를 끌어 번역할 부분을 고르세요';

  @override
  String get walkTranslateCropAction => '번역';

  @override
  String get walkTranslateClose => '닫기';

  @override
  String get walkTranslateStartFailed => '사진을 불러오지 못했어요';

  @override
  String get walkTranslateResultTitle => '번역';

  @override
  String get walkTranslateWorking => '번역하는 중…';

  @override
  String get walkTranslateStop => '멈추기';

  @override
  String get walkTranslateRetry => '다시';

  @override
  String get walkTranslateRetryAccurate => '더 정확하게 다시';

  @override
  String get walkTranslateDelete => '지우기';

  @override
  String get walkTranslateDeleted => '번역을 지웠어요';

  @override
  String get walkTranslateUndo => '되돌리기';

  @override
  String get walkTranslatePartial => '일부만 번역했어요';

  @override
  String get walkTranslateFailed => '번역하지 못했어요. 연결을 확인하고 다시 해 보세요';

  @override
  String get walkTranslateNone => '번역할 글자를 찾지 못했어요';

  @override
  String walkTranslateSame(String language) {
    return '이미 $language예요';
  }

  @override
  String get walkTranslateKindMenu => '메뉴판';

  @override
  String get walkTranslateKindText => '안내문';

  @override
  String get walkTranslateKindMixed => '메뉴 · 안내';

  @override
  String walkTranslateShow(int count) {
    return '보여주기 ($count)';
  }

  @override
  String get walkTranslateShowTitle => '직원에게 보여주기';

  @override
  String get walkTranslateSelectHint =>
      '항목을 누르면 골라서 직원에게 원문을 크게 보여줄 수 있어요. 길게 누르면 원문을 복사해요';

  @override
  String get walkTranslateCopied => '원문을 복사했어요';

  @override
  String get walkTranslateLess => '하나 빼기';

  @override
  String get walkTranslateMore => '하나 더';

  @override
  String get walkTranslateSettings => '번역 설정';

  @override
  String get walkTranslateSettingTarget => '번역할 언어';

  @override
  String get walkTranslateSettingAccurate => '정확하게';

  @override
  String get walkTranslateSettingAccurateHint => '느리고 비싸지만 손글씨 · 흐린 사진에 강해요';

  @override
  String get walkTranslateSettingReading => '읽는 법 보이기';

  @override
  String get walkTranslateSettingDataSaver => '데이터 절약';

  @override
  String get walkTranslateSettingDataSaverHint =>
      '사진을 작게 보내 빨라지지만 작은 글씨는 놓칠 수 있어요';

  @override
  String get walkTranslateGptUnverified => 'GPT 로 번역하는 것은 시험하지 않았어요';

  @override
  String get walkTranslateShowPhoto => '사진 크게 보기';

  @override
  String get walkTranslateFollowUp => '이어서 묻기';

  @override
  String get walkTranslateOpenConversation => '대화 열기';

  @override
  String get walkTranslateFollowUpFile => '번역 결과';

  @override
  String get walkTranslateAttachPhoto => '사진 붙이기';

  @override
  String get walkTranslateAskNotSpicy => '안 매운 것만 골라 줘';

  @override
  String get walkTranslateAskCilantro => '고수 들어간 게 있어?';

  @override
  String get walkTranslateAskCombo => '둘이 먹기 좋은 조합 추천해 줘';

  @override
  String get walkTranslateAskExplain => '더 자세히 설명해 줘';

  @override
  String get walkChatSeedPrompt => '붙인 내용에 대해 물어보세요';

  @override
  String get walkBackupAreaTranslate => '사진 번역';

  @override
  String walkBackupCountTranslations(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '번역 $countString개',
    );
    return '$_temp0';
  }

  @override
  String get walkTranslateSearch => '번역 찾기';

  @override
  String get walkTranslateSearchHint => '원문 · 번역 · 설명으로 찾기';

  @override
  String get walkTranslateSearchEmpty => '찾는 번역이 없어요';

  @override
  String get walkTranslateHistoryHint => '길게 누르면 지울 수 있어요';

  @override
  String walkTranslateStorage(String size) {
    return '번역 사진이 $size 쓰고 있어요';
  }

  @override
  String get walkTranslateSettingHow => '번역하는 방법';

  @override
  String walkAlarmRingSummary(int volume, String snooze, String autoStop) {
    return '볼륨 $volume% · 스누즈 $snooze · 자동 멈춤 $autoStop';
  }

  @override
  String get walkAlarmAutoStopNone => '없음';

  @override
  String get walkChatToolAppAction => '앱 조작 중';

  @override
  String get walkAiModeOpen => 'AI 모드 켜기';

  @override
  String get walkAiModeTitle => 'AI 모드';

  @override
  String get walkAiModeClose => 'AI 모드 닫기';

  @override
  String get walkAiModeExpand => '대화 펼치기';

  @override
  String get walkAiModeCollapse => '대화 접기';

  @override
  String get walkAiModeHint => 'AI 에게 시킬 일';

  @override
  String get walkAiModeFollowUpHint => '이어서 시키기';

  @override
  String get walkAiModeSend => '보내기';

  @override
  String get walkAiModeStop => '멈추기';

  @override
  String get walkAiModeWorking => '하는 중…';

  @override
  String get walkAiModeExamples => '예: 금요일 회의 3시로 옮겨 줘 · 우유 사기 할 일 넣어 줘';

  @override
  String get walkAiModeNoKey => 'AI 모드를 쓰려면 Claude · GPT 키를 연결하세요';

  @override
  String get walkAiModeConnect => '연결하기';

  @override
  String walkAiModeConsent(String vendor) {
    return 'AI 가 일정 · 할 일을 읽고, 시키는 대로 바로 넣고 고쳐요. 한 일은 카드로 보이고 되돌릴 수 있어요. 지우기는 확인한 뒤에만 해요. 내용은 $vendor 로 보내져요.';
  }

  @override
  String get walkAiModeConsentAccept => '켜기';

  @override
  String get walkAiModeUndo => '되돌리기';

  @override
  String get walkAiModeUndone => '되돌림';

  @override
  String get walkAiModeUndoFailed => '그사이 바뀌어 되돌리지 못했어요';

  @override
  String get walkAiModeCancel => '취소';

  @override
  String get walkAiModeApply => '적용';

  @override
  String get walkAiModeDelete => '지우기';

  @override
  String get walkAiModeDeclined => '취소함';

  @override
  String get walkAiModeFailed => '하지 못했어요';

  @override
  String get walkAiModeSeries => '반복 일정의 여러 회차가 바뀌어요';

  @override
  String walkAiModeMoreTitles(int count) {
    return '그 밖 $count개';
  }

  @override
  String walkAiModeAction(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'event_created': '일정 추가',
      'event_updated': '일정 고침',
      'event_moved': '일정 옮김',
      'event_deleted': '일정 지움',
      'todo_created': '할 일 추가',
      'todo_updated': '할 일 고침',
      'todo_completed': '할 일 끝냄',
      'todo_reopened': '할 일 되살림',
      'todo_deleted': '할 일 지움',
      'alarm_created': '알람 추가',
      'alarm_updated': '알람 고침',
      'alarm_turnedOn': '알람 켬',
      'alarm_turnedOff': '알람 끔',
      'alarm_skipped': '다음 알람 건너뜀',
      'alarm_deleted': '알람 지움',
      'diary_created': '일기 올림',
      'diary_deleted': '일기 휴지통으로',
      'walk_updated': '걸음 목표 바꿈',
      'feed_turnedOn': '북마크함',
      'feed_turnedOff': '북마크 뺌',
      'settings_updated': '화면 테마 바꿈',
      'alarm_paused': '알람 쉬기',
      'alarm_resumed': '알람 쉬기 끝',
      'diary_updated': '일기 고침',
      'other': '바꿈',
    });
    return '$_temp0';
  }

  @override
  String walkAiModeConfirmTitle(String action, int count) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'event_deleted': '일정 지우기',
      'event_updated': '반복 일정 고치기',
      'event_moved': '반복 일정 옮기기',
      'todo_deleted': '할 일 $count개 지우기',
      'alarm_deleted': '알람 지우기',
      'diary_deleted': '일기 휴지통으로 보내기',
      'diary_updated': '일기 고치기',
      'other': '확인',
    });
    return '$_temp0';
  }

  @override
  String walkAiModeTitleMore(String title, int count) {
    return '$title 외 $count개';
  }

  @override
  String get walkAiModeDirect => '직접 쓰기';

  @override
  String walkAiModeEntryExample(String entry) {
    String _temp0 = intl.Intl.selectLogic(entry, {
      'event': '예: 내일 오후 3시 치과 · 금요일마다 저녁 7시 요가',
      'alarm': '예: 평일 7시 기상 · 30분 뒤 깨워 줘',
      'diary': '예: 오늘 한강에서 걸었는데 노을이 예뻤어',
      'other': '시킬 일을 적어 주세요',
    });
    return '$_temp0';
  }

  @override
  String get walkAiModeSpeak => '말로 하기';

  @override
  String get walkAiModeStopListening => '듣기 멈추기';

  @override
  String get walkAiModeListening => '듣는 중… 말을 멈추면 칸에 적혀요';

  @override
  String get walkAiModeSpeechUnavailable =>
      '음성 인식을 쓸 수 없어요 — 마이크 권한 · 폰의 음성 인식 앱을 확인해 주세요';

  @override
  String get walkChatUsagePersonaLearn => '성향 배우기';

  @override
  String get walkChatFeedbackLike => '좋아요';

  @override
  String get walkChatFeedbackDislike => '싫어요';

  @override
  String get walkChatDislikeTitle => '어떤 점이 아쉬웠어요?';

  @override
  String get walkChatDislikeSend => '보내기';

  @override
  String get walkChatDislikeNoteHint => '한 줄 더 (선택)';

  @override
  String get walkChatDislikeTooLong => '너무 길어';

  @override
  String get walkChatDislikeTooShort => '너무 짧아';

  @override
  String get walkChatDislikeWrong => '틀렸어';

  @override
  String get walkChatDislikeNotMyTaste => '내 취향 아니야';

  @override
  String get walkChatDislikeGeneric => '뻔해';

  @override
  String get walkChatDislikeTone => '말투가 별로';

  @override
  String get walkChatDislikeMisread => '기록을 잘못 봤어';

  @override
  String get walkPersonaTitle => 'AI가 아는 나';

  @override
  String get walkPersonaLearn => '대화에서 배우기';

  @override
  String get walkPersonaLearnNote =>
      '대화와 답에 남긴 👍 👎 로 배운 것이에요. 두 번 이상 확인된 것만 질문할 때 함께 보내요. 60일 동안 다시 확인되지 않으면 조금씩 약해져요.';

  @override
  String get walkPersonaEmpty => '대화하거나 답에 👍 👎 를 남기면 여기에 쌓여요.';

  @override
  String get walkPersonaSaveFailed => '저장하지 못했어요. 다시 시도해 주세요.';

  @override
  String get walkPersonaDeleted => '지웠어요. 다시 배우지 않아요.';

  @override
  String get walkPersonaUndo => '되돌리기';

  @override
  String get walkPersonaDeleteAll => '모두 지우기';

  @override
  String get walkPersonaDeleteAllTitle => '배운 것을 모두 지울까요?';

  @override
  String get walkPersonaDeleteAllBody => '대화와 평가는 남고, 앞으로 다시 배울 수 있어요.';

  @override
  String get walkPersonaPending => '확인 중';

  @override
  String get walkPersonaCategoryStyle => '답 방식';

  @override
  String get walkPersonaCategoryTaste => '취향';

  @override
  String get walkPersonaCategoryDecision => '판단 기준';

  @override
  String get walkPersonaCategoryAvoid => '피하기';

  @override
  String walkPersonaTraitLine(int count, String date) {
    return '근거 $count번 · $date';
  }

  @override
  String walkPersonaSummary(int count) {
    return '답에 쓰는 성향 $count개';
  }

  @override
  String get walkChatUsagePersonaImport => '글에서 가져오기';

  @override
  String get walkPersonaImportOpen => '글에서 가져오기';

  @override
  String get walkPersonaImportTitle => '글에서 가져오기';

  @override
  String get walkPersonaImportModeLink => '링크';

  @override
  String get walkPersonaImportModeText => '글';

  @override
  String get walkPersonaImportLinkHint => '블로그나 글 주소';

  @override
  String get walkPersonaImportLinkNote =>
      '네이버 블로그 주소를 넣으면 최근 글 15개를 읽어요. 그 밖의 주소는 그 페이지 하나를 읽어요.';

  @override
  String get walkPersonaImportTextHint => '내가 쓴 글을 붙여 넣어 주세요';

  @override
  String get walkPersonaImportSendNote =>
      '가져온 글은 연결된 AI 로 보내 성향 후보를 뽑아요. 글은 저장하지 않고, 고른 성향만 저장해요.';

  @override
  String get walkPersonaImportStart => '가져오기';

  @override
  String get walkPersonaImportConsentTitle => '글을 AI 로 보낼까요?';

  @override
  String get walkPersonaImportConsentBody =>
      '내가 쓴 글만 가져와 주세요. 가져온 글은 연결된 AI 회사로 보내 성향 후보를 뽑고, 앱에는 저장하지 않아요.';

  @override
  String get walkPersonaImportNotReady => '물어보기 키와 전송 동의가 있어야 가져올 수 있어요.';

  @override
  String get walkPersonaImportLearnOff =>
      '\'대화에서 배우기\'가 꺼져 있어 저장해도 답에는 쓰이지 않아요.';

  @override
  String get walkPersonaImportFetching => '글 가져오는 중';

  @override
  String walkPersonaImportAnalyzing(int count) {
    return '성향 찾는 중(글 $count개)';
  }

  @override
  String walkPersonaImportFound(int count) {
    return '글 $count개에서 찾았어요. 고른 것만 저장해요.';
  }

  @override
  String get walkPersonaImportNone => '글에서 성향을 찾지 못했어요';

  @override
  String get walkPersonaImportRetry => '다시';

  @override
  String get walkPersonaImportExisting => '이미 있음';

  @override
  String walkPersonaImportSave(int count) {
    return '$count개 저장';
  }

  @override
  String walkPersonaImportNoRoom(int count) {
    return '자리가 없어 $count개는 빠져요';
  }

  @override
  String walkPersonaImportSaved(int count) {
    return '$count개를 저장했어요';
  }

  @override
  String walkPersonaImportSkipped(int count) {
    return '$count개는 자리가 없어 빠졌어요';
  }

  @override
  String get walkPersonaImportErrorInvalidUrl => '주소를 확인해 주세요';

  @override
  String get walkPersonaImportErrorUnreachable =>
      '글을 가져오지 못했어요. 네트워크를 확인하고 다시 해 주세요.';

  @override
  String get walkPersonaImportErrorNotFound => '그 주소에서 글을 찾지 못했어요';

  @override
  String get walkPersonaImportErrorUnsupported =>
      '읽을 수 없는 형식이에요(그림 · 파일 · 너무 큼 · 글자 인코딩)';

  @override
  String get walkPersonaImportErrorEmpty => '읽을 글이 없어요. 공개 글인지 확인해 주세요.';

  @override
  String get walkPersonaImportErrorInvalidKey =>
      '키가 거절됐어요. 물어보기 설정에서 키를 확인해 주세요.';

  @override
  String get walkPersonaImportErrorAi => '성향을 찾지 못했어요. 잠시 뒤 다시 해 주세요.';

  @override
  String get walkPersonaImportErrorSave => '저장하지 못했어요';

  @override
  String get walkShellTabAi => 'AI';

  @override
  String get walkAiModeOpenChat => '대화 기록 · 전체 화면';

  @override
  String get walkToolsTabGift => '선물';

  @override
  String get walkGiftSegmentRecords => '기록';

  @override
  String get walkGiftSegmentPeople => '사람';

  @override
  String get walkGiftNewRecord => '기록 적기';

  @override
  String get walkGiftEditRecord => '기록 고치기';

  @override
  String get walkGiftGiven => '줬어요';

  @override
  String get walkGiftReceived => '받았어요';

  @override
  String get walkGiftRelationFamily => '가족';

  @override
  String get walkGiftRelationPartner => '연인';

  @override
  String get walkGiftRelationFriend => '친구';

  @override
  String get walkGiftRelationWork => '직장';

  @override
  String get walkGiftRelationOther => '기타';

  @override
  String get walkGiftTypeGift => '선물';

  @override
  String get walkGiftTypeCongratulation => '축의금';

  @override
  String get walkGiftTypeCondolence => '부의금';

  @override
  String get walkGiftTypeAllowance => '용돈';

  @override
  String get walkGiftAll => '전체';

  @override
  String get walkGiftAllTypes => '모든 유형';

  @override
  String walkGiftWon(String amount) {
    return '$amount원';
  }

  @override
  String get walkGiftWonUnit => '원';

  @override
  String walkGiftQuickAmount(int man, String amount) {
    return '$man만';
  }

  @override
  String walkGiftYear(String year) {
    return '$year년';
  }

  @override
  String get walkGiftRecordsEmpty => '아직 기록이 없어요';

  @override
  String get walkGiftRecordsEmptyHint => '준 선물, 받은 축의금처럼 기억해 둘 것을 적어 보세요.';

  @override
  String get walkGiftRecordsNoMatch => '맞는 기록이 없어요';

  @override
  String get walkGiftPersonRecords => '주고받은 기록';

  @override
  String get walkGiftPersonRecordsEmpty => '아직 기록이 없어요. 준 것이나 받은 것을 적어 보세요.';

  @override
  String get walkGiftPeopleEmpty => '아직 등록한 사람이 없어요';

  @override
  String get walkGiftPeopleEmptyHint => '선물이나 경조사비를 주고받은 사람부터 가져와 보세요.';

  @override
  String get walkGiftPeopleNoMatch => '맞는 사람이 없어요';

  @override
  String get walkGiftImportContacts => '전화번호부에서 가져오기';

  @override
  String get walkGiftCreatePerson => '직접 등록하기';

  @override
  String get walkGiftPersonNew => '사람 등록';

  @override
  String get walkGiftPersonEdit => '사람 고치기';

  @override
  String get walkGiftSearchPeople => '이름 · 번호로 찾기';

  @override
  String get walkGiftName => '이름';

  @override
  String get walkGiftNameOptional => '이름 (선택)';

  @override
  String get walkGiftTitleHint => '예: 핸드드립 세트';

  @override
  String get walkGiftPhone => '전화번호 (선택)';

  @override
  String get walkGiftRelation => '관계';

  @override
  String get walkGiftMemo => '메모 (선택)';

  @override
  String get walkGiftAmount => '금액';

  @override
  String get walkGiftAmountOptional => '금액 (선택)';

  @override
  String get walkGiftReason => '계기 (선택)';

  @override
  String get walkGiftReasonHint => '예: 결혼식, 생일, 집들이';

  @override
  String walkGiftPhoneTaken(String name) {
    return '이미 등록된 번호예요 · $name';
  }

  @override
  String walkGiftOpenPerson(String name) {
    return '$name 보기';
  }

  @override
  String get walkGiftPersonGone => '지워진 사람이에요';

  @override
  String get walkGiftEdit => '고치기';

  @override
  String get walkGiftDelete => '지우기';

  @override
  String get walkGiftIrreversible => '되돌릴 수 없어요.';

  @override
  String walkGiftPersonDeleteTitle(String name) {
    return '$name 님을 지울까요?';
  }

  @override
  String walkGiftPersonDeleteBody(int count) {
    return '주고받은 기록 $count개도 함께 지워져요. 되돌릴 수 없어요.';
  }

  @override
  String get walkGiftRecordDeleteTitle => '기록을 지울까요?';

  @override
  String get walkGiftPickPerson => '사람 고르기';

  @override
  String get walkGiftPersonFixed => '사람은 바꿀 수 없어요';

  @override
  String get walkGiftType => '유형';

  @override
  String get walkGiftNewType => '새 유형';

  @override
  String get walkGiftSaveAndAdd => '저장하고 계속 추가';

  @override
  String walkGiftSavedNotice(String name, int count) {
    return '$name 님을 적었어요 · 이번에 $count건';
  }

  @override
  String get walkGiftPickerTitle => '누구와 주고받았나요?';

  @override
  String get walkGiftTypeSheetHint => '물건인지 돈인지는 만든 뒤 바꿀 수 없어요.';

  @override
  String get walkGiftTypeName => '유형 이름';

  @override
  String get walkGiftTypeNameHint => '예: 돌반지, 병문안';

  @override
  String get walkGiftCreate => '만들기';

  @override
  String get walkGiftThing => '물건';

  @override
  String get walkGiftThingHint => '이름을 꼭 적고 금액은 선택이에요';

  @override
  String get walkGiftCash => '돈';

  @override
  String get walkGiftCashHint => '금액을 꼭 적고 이름은 선택이에요';

  @override
  String walkGiftImported(int count) {
    return '$count명을 가져왔어요';
  }

  @override
  String walkGiftImportedSkipped(int count, int skipped) {
    return '$count명을 가져왔어요. $skipped명은 이미 있거나 번호가 겹쳐 건너뛰었어요';
  }

  @override
  String get walkGiftContactsEmpty => '전화번호부가 비어 있어요';

  @override
  String get walkGiftContactsNoMatch => '맞는 연락처가 없어요';

  @override
  String get walkGiftContactsDenied => '연락처를 볼 수 없어요';

  @override
  String get walkGiftContactsDeniedHint => '고른 사람의 이름과 번호만 이 폰에 저장해요.';

  @override
  String get walkGiftAllowInSettings => '설정에서 허용하기';

  @override
  String get walkGiftAllowAgain => '다시 허용하기';

  @override
  String get walkGiftImportPick => '가져올 사람을 골라 주세요';

  @override
  String walkGiftImportCount(int count) {
    return '$count명 가져오기';
  }

  @override
  String get walkGiftNoPhone => '번호 없음';

  @override
  String get walkGiftRegistered => '등록됨';

  @override
  String get walkGiftIdeas => '아이디어';

  @override
  String get walkGiftIdeasEmpty => '떠오른 선물을 적어 두면 줄 때 바로 기록이 돼요.';

  @override
  String get walkGiftIdeaAdd => '아이디어 추가';

  @override
  String get walkGiftIdeaEdit => '아이디어 고치기';

  @override
  String get walkGiftIdeaGave => '선물했어요';

  @override
  String get walkGiftTastes => '취향';

  @override
  String get walkGiftTastesEmpty => '좋아하는 것, 싫어하는 것, 사이즈를 한 줄씩 적어 두세요.';

  @override
  String get walkGiftTasteAdd => '취향 추가';

  @override
  String get walkGiftTasteEdit => '취향 고치기';

  @override
  String get walkGiftNoteLike => '좋아함';

  @override
  String get walkGiftNoteDislike => '싫어함';

  @override
  String get walkGiftNoteSize => '사이즈';

  @override
  String get walkGiftNoteBody => '한 줄 메모';

  @override
  String get walkGiftNoteLikeHint => '예: 산미 있는 원두';

  @override
  String get walkGiftNoteDislikeHint => '예: 향이 센 것';

  @override
  String get walkGiftNoteSizeHint => '예: 신발 240';

  @override
  String get walkGiftNoteDeleteTitle => '메모를 지울까요?';

  @override
  String get walkBackupAreaGift => '선물';

  @override
  String walkBackupCountGift(int people, int records) {
    return '사람 $people명 · 기록 $records개';
  }

  @override
  String get walkGiveSegmentEvents => '행사';

  @override
  String get walkGiveSegmentPeople => '사람';

  @override
  String get walkGiveSegmentTypes => '유형';

  @override
  String walkGiveTotalOut(String value) {
    return '나간 것 $value';
  }

  @override
  String walkGiveTotalIn(String value) {
    return '들어온 것 $value';
  }

  @override
  String walkGiveOut(String value) {
    return '나감 $value';
  }

  @override
  String walkGiveIn(String value) {
    return '들어옴 $value';
  }

  @override
  String walkGiveGiven(String value) {
    return '준 것 $value';
  }

  @override
  String walkGiveReceived(String value) {
    return '받은 것 $value';
  }

  @override
  String walkGivePeopleCount(int count) {
    return '$count명';
  }

  @override
  String get walkGiveEmpty => '주고받은 것을 적어 보세요';

  @override
  String get walkGiveTypeEventsEmpty => '아직 행사가 없어요';

  @override
  String get walkGiveTypeActionsHint => '직접 만든 유형은 길게 눌러 이름을 바꾸거나 지워요';

  @override
  String get walkGiveTypeRename => '이름 바꾸기';

  @override
  String walkGiveTypeDeleteTitle(String name) {
    return '$name 유형을 지울까요?';
  }

  @override
  String get walkGiveColumnGiven => '내가 준 것';

  @override
  String get walkGiveColumnReceived => '내가 받은 것';

  @override
  String walkGiveCounterGiven(String type, String value) {
    return '내가 준 것($type) $value';
  }

  @override
  String walkGiveCounterReceived(String type, String value) {
    return '내가 받은 것($type) $value';
  }

  @override
  String get walkGiveEntryHint => '기록을 누르면 고칠 수 있어요';

  @override
  String get walkGiveAddPerson => '사람 추가';

  @override
  String get walkGiveEventEmpty => '아직 적은 사람이 없어요';

  @override
  String get walkGivePersonEmpty => '아직 주고받은 것이 없어요';

  @override
  String get walkGiveEventNew => '행사 만들기';

  @override
  String get walkGiveEventEdit => '행사 고치기';

  @override
  String walkGiveEventDeleteTitle(String name) {
    return '$name 행사를 지울까요?';
  }

  @override
  String walkGiveEventDeleteBody(int count) {
    return '기록 $count개도 함께 지워져요. 되돌릴 수 없어요.';
  }

  @override
  String get walkGiveOwner => '누구의 행사';

  @override
  String get walkGiveOwnerMe => '내 행사';

  @override
  String get walkGiveOwnerPerson => '다른 사람 행사';

  @override
  String get walkGiveOwnerPick => '누구의 행사인가요?';

  @override
  String get walkGiveOwnerRequired => '누구의 행사인지 골라 주세요';

  @override
  String walkGiveAutoTitleHint(String name) {
    return '비워 두면 이렇게 보여요 · $name';
  }
}
