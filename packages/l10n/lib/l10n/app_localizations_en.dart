// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get walkDiaryViewFeed => 'Feed';

  @override
  String get walkDiaryViewCalendar => 'Calendar';

  @override
  String get walkDiaryViewFolders => 'Folders';

  @override
  String get walkDiaryCalendarPrev => 'Previous month';

  @override
  String get walkDiaryCalendarNext => 'Next month';

  @override
  String get walkDiaryCalendarToday => 'Today';

  @override
  String walkDiaryCalendarCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String get walkDiaryCalendarEmptyDay => 'No entries on this day';

  @override
  String get walkDiaryCalendarWriteDay => 'Write for this day';

  @override
  String get walkDiaryFolderByMonth => 'Month';

  @override
  String get walkDiaryFolderByStory => 'Story';

  @override
  String get walkDiaryFolderByPlace => 'Place';

  @override
  String get walkDiaryFolderByTag => 'Tag';

  @override
  String walkDiaryFolderYear(int year) {
    return '$year';
  }

  @override
  String walkDiaryFolderSubtitle(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0 · last $date';
  }

  @override
  String get walkDiaryFolderEmpty => 'Nothing to group this way';

  @override
  String get walkReviewTitle => 'Look back';

  @override
  String get walkReviewWeekly => 'Weekly';

  @override
  String get walkReviewMonthly => 'Monthly';

  @override
  String get walkReviewAutoWeekly => 'Write automatically each week';

  @override
  String get walkReviewAutoMonthly => 'Write automatically each month';

  @override
  String get walkReviewAutoHint =>
      'Once a day when you open the diary, catching up a little';

  @override
  String get walkReviewAutoNotice =>
      'When a period ends, all diary text from it plus steps, wake-ups and place names are sent at once to the AI connected in Ask. No coordinates or photos. It uses your chosen Ask model, so it costs a little.';

  @override
  String get walkReviewAutoTurnOn => 'Turn on';

  @override
  String get walkReviewEndedHeader => 'Past periods';

  @override
  String get walkReviewNotYet => 'No write-up yet';

  @override
  String get walkReviewLastWeek => 'Last week';

  @override
  String get walkReviewLastMonth => 'Last month';

  @override
  String walkReviewCardTitle(String period) {
    return '$period in review';
  }

  @override
  String get walkReviewCardDismiss => 'Dismiss';

  @override
  String get walkReviewStepsHeader => 'Steps';

  @override
  String get walkReviewWakeHeader => 'Wake-ups';

  @override
  String get walkReviewPlacesHeader => 'Frequent places';

  @override
  String get walkReviewTextHeader => 'Write-up';

  @override
  String walkReviewAverageSteps(String steps) {
    return '$steps steps a day on average';
  }

  @override
  String walkReviewGoalDays(int done, int total) {
    return 'Goal met $done/$total days';
  }

  @override
  String get walkReviewVsLastWeek => 'vs last week';

  @override
  String get walkReviewVsLastMonth => 'vs last month';

  @override
  String get walkReviewNoSteps => 'No step data';

  @override
  String walkReviewAverageWake(String time) {
    return 'Woke up around $time';
  }

  @override
  String walkReviewWakeDays(int days, int snoozes) {
    return '$days alarm days · $snoozes snoozes';
  }

  @override
  String get walkReviewNoPlaces => 'No named places';

  @override
  String walkReviewPlaceDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String walkReviewEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count diary entries',
      one: '1 diary entry',
    );
    return '$_temp0';
  }

  @override
  String walkReviewConsent(String vendor) {
    return 'All diary text from this period plus steps, wake-ups and place names are sent to $vendor to write this. No coordinates or photos.';
  }

  @override
  String get walkReviewTooLittle =>
      'A write-up appears once there\'s more (2 entries or 3 days of location)';

  @override
  String get walkReviewWrite => 'Write it';

  @override
  String get walkReviewRewrite => 'Rewrite';

  @override
  String get walkReviewSaveAsDiary => 'Save as diary';

  @override
  String walkReviewMadeWith(String model, String date) {
    return 'Written by $model on $date';
  }

  @override
  String walkReviewEntryChip(String date) {
    return '$date entry';
  }

  @override
  String get walkReviewEntryChipGone => 'Deleted entry';

  @override
  String get walkReviewEntryGone =>
      'Some entries were deleted since — rewrite to update';

  @override
  String get walkLifeAiNoKey =>
      'Connect an AI in Ask to get questions and a written draft';

  @override
  String get walkLifeAiOpenSettings => 'Open settings';

  @override
  String get walkLifeAiConsentAction => 'Allow';

  @override
  String get walkLifeAiRetry => 'Try again';

  @override
  String get walkLifeAiErrorNetwork =>
      'Connection problem — please try again shortly';

  @override
  String get walkLifeAiErrorInvalidKey =>
      'The AI key was rejected — check it in settings';

  @override
  String get walkLifeAiErrorQuota =>
      'Out of credits — check your vendor console';

  @override
  String get walkLifeAiErrorUnusable =>
      'Couldn\'t read the answer — please try again';

  @override
  String get walkRecapTitleToday => 'Recap today';

  @override
  String get walkRecapTitleYesterday => 'Recap yesterday';

  @override
  String walkRecapConsent(String vendor) {
    return 'Your day (place names, times, steps, wake-ups, that day\'s diary) is sent to $vendor to make questions and a draft. No coordinates or photos.';
  }

  @override
  String get walkRecapQuestionsHeader => 'Fill in the gaps';

  @override
  String get walkRecapAsking => 'Picking a few questions…';

  @override
  String get walkRecapNoQuestions =>
      'Nothing to ask — even one line makes a draft';

  @override
  String get walkRecapAnswerHint => 'A few words is enough';

  @override
  String get walkRecapSkip => 'Skip';

  @override
  String get walkRecapUnskip => 'Answer';

  @override
  String get walkRecapExtraLabel => 'One more line';

  @override
  String get walkRecapExtraHint => 'Something to remember about today';

  @override
  String get walkRecapMakeDraft => 'Make a draft';

  @override
  String get walkRecapJustWrite => 'Just write';

  @override
  String get walkRecapDraftFailed =>
      'Couldn\'t make a draft — your notes were kept as-is';

  @override
  String get walkRecapEmptyFacts => 'No records collected — one line is fine';

  @override
  String get walkRecapNoLocation =>
      'Location history is off, so places are missing';

  @override
  String walkRecapWake(String time) {
    return 'Woke up $time';
  }

  @override
  String walkRecapSnoozes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Snoozed $count times',
      one: 'Snoozed once',
    );
    return '$_temp0';
  }

  @override
  String get walkRecapStayUnnamed => 'Unnamed place';

  @override
  String walkRecapStaySpan(String from, String to, int minutes) {
    return '$from–$to · $minutes min';
  }

  @override
  String get walkRecapEntry => 'Diary entry';

  @override
  String walkRecapSteps(String steps) {
    return '$steps steps';
  }

  @override
  String walkRecapStepGoal(String goal) {
    return 'Goal $goal steps';
  }

  @override
  String walkRecapCardPlaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String get walkRecapCardDismiss => 'Hide for today';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonShowValue => 'Show';

  @override
  String get commonHideValue => 'Hide';

  @override
  String get commonMoreActions => 'More';

  @override
  String get authSignInDescription =>
      'Record your day and share it with your neighbors.';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authForgotPassword => 'Forgot your password?';

  @override
  String get authNoAccountPrompt => 'Don\'t have an account yet?';

  @override
  String get authSignUp => 'Sign up';

  @override
  String get authBrowseFirst => 'Browse first';

  @override
  String get authSignUpDescription =>
      'An email and a nickname are all you need to start.';

  @override
  String get authNicknameLabel => 'Nickname (2-20 characters)';

  @override
  String get authPasswordWithRuleLabel => 'Password (8 characters or more)';

  @override
  String get authPasswordConfirmLabel => 'Confirm password';

  @override
  String get authSignUpSubmit => 'Create account';

  @override
  String get authPasswordResetTitle => 'Reset password';

  @override
  String get authPasswordResetDescription =>
      'We send a 6-digit code to your registered email.';

  @override
  String get authPasswordResetSendCode => 'Send code';

  @override
  String get authPasswordResetCodeTitle => 'Enter code';

  @override
  String authPasswordResetCodeDescription(String email) {
    return 'Enter the 6-digit code sent to $email.';
  }

  @override
  String get authPasswordResetCodeLabel => 'Verification code';

  @override
  String get authPasswordResetVerify => 'Confirm';

  @override
  String get authPasswordResetChangeEmail => 'Use a different email';

  @override
  String get authNewPasswordTitle => 'New password';

  @override
  String get authNewPasswordDescription =>
      'Enter the password you will use from now on.';

  @override
  String get authNewPasswordLabel => 'New password (8 characters or more)';

  @override
  String get authNewPasswordConfirmLabel => 'Confirm new password';

  @override
  String get authPasswordChangeSubmit => 'Change password';

  @override
  String get authPasswordChangedTitle => 'Your password has been changed.';

  @override
  String get authPasswordChangedDescription =>
      'Sign in again with your new password.';

  @override
  String get authGoToSignIn => 'Go to sign in';

  @override
  String get authPasswordShow => 'Show password';

  @override
  String get authPasswordHide => 'Hide password';

  @override
  String get feedLoadFailed => 'Couldn\'t load the feed';

  @override
  String get feedLoadFailedDescription =>
      'Check your connection and try again.';

  @override
  String get feedComposeTooltip => 'Write a new post';

  @override
  String get feedComposeLabel => 'Write';

  @override
  String get feedEmptyMessage => 'No posts yet';

  @override
  String get feedEmptyDescription => 'Leave your first post.';

  @override
  String get feedEmptyAction => 'Write the first post';

  @override
  String get feedEndOfList => 'You\'re all caught up';

  @override
  String get guestFeedTitle => 'Browse';

  @override
  String get guestPromptTitle => 'Sign up to react and comment';

  @override
  String get guestPromptDescription =>
      'All you need is an email and a nickname.';

  @override
  String get postEditTitle => 'Edit post';

  @override
  String get postCreateTitle => 'New post';

  @override
  String get postContentLabel => 'Today\'s record';

  @override
  String get postContentHint => 'Write down what comes to mind.';

  @override
  String get postTradeAttached => 'This round\'s result goes with the post';

  @override
  String get postContentRequired => 'Enter the post content.';

  @override
  String get postSaveButton => 'Save';

  @override
  String get postSubmitButton => 'Publish';

  @override
  String get postCreated => 'Post published.';

  @override
  String get postUpdated => 'Post updated.';

  @override
  String get postSaveFailed => 'Couldn\'t save the post.';

  @override
  String get postImagePrepareFailed => 'Couldn\'t prepare the image.';

  @override
  String get postDiscardEditTitle => 'Cancel editing?';

  @override
  String get postDiscardCreateTitle => 'Discard this draft?';

  @override
  String get postDiscardMessage => 'What you typed will not be saved.';

  @override
  String get postDiscardKeepWriting => 'Keep writing';

  @override
  String get postDiscardLeave => 'Discard';

  @override
  String postImageLimitReached(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You can add up to $count photos',
      one: 'You can add up to 1 photo',
    );
    return '$_temp0';
  }

  @override
  String postAddImages(int count, int max) {
    return 'Add photos ($count/$max)';
  }

  @override
  String get postRemoveImageTooltip => 'Remove photo';

  @override
  String get postCommentCountTooltip => 'Comments';

  @override
  String get postMenuTooltip => 'Post menu';

  @override
  String get postMenuEdit => 'Edit';

  @override
  String get postMenuReport => 'Report';

  @override
  String get postMenuBlockUser => 'Block this user';

  @override
  String get postDeleteConfirmTitle => 'Delete this post?';

  @override
  String get postDeleteConfirmMessage => 'A deleted post cannot be restored.';

  @override
  String get postDeleteSucceeded => 'Post deleted.';

  @override
  String get postDeleteFailed => 'Couldn\'t delete the post.';

  @override
  String get commentTitle => 'Comments';

  @override
  String get commentLoadFailed => 'Couldn\'t load the comments';

  @override
  String get commentEmptyMessage => 'Leave the first comment.';

  @override
  String get commentLoadMoreReplies => 'Show more replies';

  @override
  String get commentMenuTooltip => 'Comment menu';

  @override
  String get commentMenuReport => 'Report';

  @override
  String get commentDeletedPlaceholder => 'This comment was deleted';

  @override
  String get commentReply => 'Reply';

  @override
  String get commentHideReplies => 'Hide replies';

  @override
  String commentShowReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count replies',
      one: 'Show 1 reply',
    );
    return '$_temp0';
  }

  @override
  String get commentDeleteConfirmTitle => 'Delete this comment?';

  @override
  String get commentDeleteConfirmMessage =>
      'A deleted comment cannot be restored.';

  @override
  String get commentDeleteSucceeded => 'Comment deleted.';

  @override
  String get commentDeleteNotAllowed => 'This comment cannot be deleted.';

  @override
  String get commentDeleteFailed => 'Couldn\'t delete the comment.';

  @override
  String commentReplyingTo(String nickname) {
    return 'Replying to $nickname';
  }

  @override
  String get commentReplyCancelTooltip => 'Cancel reply';

  @override
  String get commentInputHint => 'Write a comment';

  @override
  String get commentReplyInputHint => 'Write a reply';

  @override
  String get commentSubmitTooltip => 'Post';

  @override
  String get commentSignInRequired => 'You need to sign in.';

  @override
  String get commentCreateFailed => 'Couldn\'t post the comment.';

  @override
  String get reactionSaveFailed => 'Couldn\'t save your reaction.';

  @override
  String get safetyReportSubmitted => 'Your report has been submitted';

  @override
  String get safetyBlockConfirmTitle => 'Block this user?';

  @override
  String get safetyBlockConfirmMessage =>
      'Once blocked, this user\'s posts and comments no longer appear.';

  @override
  String get safetyBlockConfirmAction => 'Block';

  @override
  String get safetyBlockSucceeded => 'User blocked.';

  @override
  String get safetyBlockFailed => 'Couldn\'t block the user.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsProfileEdit => 'Edit profile';

  @override
  String get settingsAccount => 'Account settings';

  @override
  String get settingsTheme => 'Appearance';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsBlockedUsers => 'Blocked users';

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get settingsSignOutConfirmTitle => 'Sign out?';

  @override
  String get settingsSignOutConfirmMessage =>
      'You will need to sign in again to use the app.';

  @override
  String get themeModeSystem => 'System default';

  @override
  String get themeModeLight => 'Light';

  @override
  String get themeModeDark => 'Dark';

  @override
  String get languageSystem => 'System default';

  @override
  String get homeTabTrade => 'Trade';

  @override
  String get homeTabFeed => 'Home';

  @override
  String get homeTabChat => 'Chat';

  @override
  String get homeTabProfile => 'Profile';

  @override
  String get homeTabSettings => 'Settings';

  @override
  String get chatTitle => 'Chat';

  @override
  String get chatLoadFailed => 'Couldn\'t load your chats';

  @override
  String get chatEmptyMessage => 'You haven\'t joined any rooms';

  @override
  String get chatEmptyDescription => 'Find an open room and join in.';

  @override
  String get chatEmptyAction => 'Browse rooms';

  @override
  String get chatExploreTooltip => 'Browse rooms';

  @override
  String get chatCreateRoomLabel => 'New room';

  @override
  String get chatNoMessagesYet => 'No messages yet';

  @override
  String get chatLastMessageImage => 'Photo';

  @override
  String get chatExploreTitle => 'Browse rooms';

  @override
  String get chatSearchHint => 'Search by room name';

  @override
  String get chatExploreEmptyMessage => 'No open rooms';

  @override
  String get chatExploreEmptyDescription => 'Be the first to make one.';

  @override
  String get chatExploreNoResult => 'No results';

  @override
  String get chatExploreLoadFailed => 'Couldn\'t load rooms';

  @override
  String get chatJoinTitle => 'Your name in this room';

  @override
  String get chatJoinDescription =>
      'You can use a different name in each room.';

  @override
  String get chatJoinNicknameLabel => 'Name in room';

  @override
  String get chatJoinAction => 'Join';

  @override
  String get chatJoinFailed => 'Couldn\'t join';

  @override
  String get chatCreateTitle => 'New room';

  @override
  String get chatRoomTitleLabel => 'Room name';

  @override
  String get chatRoomDescriptionLabel => 'Description (optional)';

  @override
  String get chatNicknameLabel => 'Name in room';

  @override
  String get chatCreateAction => 'Create';

  @override
  String get chatCreateFailed => 'Couldn\'t create the room';

  @override
  String get chatRoomEmptyMessage => 'Send the first message';

  @override
  String get chatRoomLoadFailed => 'Couldn\'t load the conversation';

  @override
  String get chatComposerHint => 'Message';

  @override
  String get chatSendTooltip => 'Send';

  @override
  String get chatAttachTooltip => 'Send a photo';

  @override
  String get chatRoomMenuTooltip => 'Room menu';

  @override
  String get chatMenuParticipants => 'Members';

  @override
  String get chatMenuLeave => 'Leave room';

  @override
  String get chatParticipantsTitle => 'Members';

  @override
  String get chatLeaveConfirmTitle => 'Leave this room?';

  @override
  String get chatLeaveConfirmMessage =>
      'It disappears from your list. Messages you sent stay in the room.';

  @override
  String get chatLeaveConfirmAction => 'Leave';

  @override
  String get chatLeaveFailed => 'Couldn\'t leave the room';

  @override
  String get chatMessageDelete => 'Delete';

  @override
  String get chatMessageReport => 'Report';

  @override
  String get chatDeleteConfirmTitle => 'Delete this message?';

  @override
  String get chatDeleteConfirmMessage => 'Deleted messages can\'t be restored.';

  @override
  String get chatSendFailed => 'Couldn\'t send the message';

  @override
  String get chatSendFailedShort => 'Failed';

  @override
  String get chatSending => 'Sending';

  @override
  String get chatRetry => 'Send again';

  @override
  String get chatImageLoadFailed => 'Couldn\'t load the photo';

  @override
  String get chatImagePrepareFailed => 'Couldn\'t prepare the photo.';

  @override
  String chatSystemJoined(String nickname) {
    return '$nickname joined';
  }

  @override
  String chatSystemLeft(String nickname) {
    return '$nickname left';
  }

  @override
  String chatMemberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String chatMemberLimitValue(int count) {
    return 'Limit: $count';
  }

  @override
  String get commonSave => 'Save';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileUserTitle => 'User profile';

  @override
  String get profileMenuTooltip => 'Profile menu';

  @override
  String get profileMenuUnblock => 'Unblock';

  @override
  String get profileLoadFailed => 'Couldn\'t load the profile';

  @override
  String get profileBioEmpty => 'Add a bio.';

  @override
  String profileCompletionTitle(int percent) {
    return 'Profile $percent% complete';
  }

  @override
  String get profileCompletionNickname => 'Pick a nickname';

  @override
  String get profileCompletionAvatar => 'Add a profile photo';

  @override
  String get profileCompletionBio => 'Write a bio';

  @override
  String get profileCompletionFirstPost => 'Write your first post';

  @override
  String get profileCompletionFirstFollow => 'Follow someone you like';

  @override
  String get profileEditAction => 'Edit profile';

  @override
  String get profileMessageButton => 'Message';

  @override
  String get profilePostsTitle => 'Posts';

  @override
  String get profilePostsReload => 'Reload posts';

  @override
  String get profilePostsEmpty => 'No posts yet';

  @override
  String get profileNicknameChecking => 'Checking…';

  @override
  String get profileNicknameAvailable => 'This nickname is available';

  @override
  String get profileNicknameTaken => 'This nickname is already in use';

  @override
  String get profileNicknameLabel => 'Nickname';

  @override
  String get profileAvatarPickFailed => 'Couldn\'t load the profile photo.';

  @override
  String get profileEditTitle => 'Edit profile';

  @override
  String get profileSetupTitle => 'Set up your profile';

  @override
  String get profileSetupDescription =>
      'A photo and a short bio help neighbors know you. You can change them later in Settings.';

  @override
  String get profileSetupSkip => 'Later';

  @override
  String get profileSetupContinue => 'Continue';

  @override
  String get profileSaveFailed => 'Couldn\'t save the profile';

  @override
  String get profileSaveSucceeded => 'Profile saved';

  @override
  String get profileChoosePhoto => 'Choose photo';

  @override
  String get profileBioLabel => 'Bio';

  @override
  String get safetyUnblockAction => 'Unblock';

  @override
  String get safetyUnblockSucceeded => 'User unblocked.';

  @override
  String get safetyUnblockFailed => 'Couldn\'t unblock the user.';

  @override
  String get safetyReportTitle => 'Report';

  @override
  String get safetyReportFailed => 'Couldn\'t submit the report';

  @override
  String get safetyReportDetailLabel => 'Details (optional)';

  @override
  String get safetyReportDetailHint => 'Tell us what is wrong';

  @override
  String get safetyReportAction => 'Submit report';

  @override
  String get safetyReportReasonSpam => 'Spam or advertising';

  @override
  String get safetyReportReasonAbuse => 'Abuse or hate speech';

  @override
  String get safetyReportReasonSexual => 'Sexual content';

  @override
  String get safetyReportReasonViolence => 'Violence or threats';

  @override
  String get safetyReportReasonOther => 'Other';

  @override
  String get safetyBlockedUsersTitle => 'Blocked users';

  @override
  String get safetyBlockedUsersLoadFailed => 'Couldn\'t load blocked users';

  @override
  String get safetyBlockedUsersEmpty => 'You haven\'t blocked anyone';

  @override
  String get accountSettingsTitle => 'Account settings';

  @override
  String get accountPasswordChange => 'Change password';

  @override
  String get accountDelete => 'Delete account';

  @override
  String get accountDeleteSubtitle =>
      'Your account and all activity will be deleted immediately';

  @override
  String get accountDeleteFailed => 'Couldn\'t delete the account. Try again.';

  @override
  String get accountDeleteConfirmTitle => 'Delete your account?';

  @override
  String get accountDeleteConfirmMessage =>
      'The following will be permanently deleted with your account:\n\n• Profile and profile photo\n• Posts and photos\n• Comments and reactions';

  @override
  String accountDeleteConfirmMessageCounted(int postCount, int commentCount) {
    String _temp0 = intl.Intl.pluralLogic(
      postCount,
      locale: localeName,
      other: '$postCount posts and their photos',
      one: '1 post and its photos',
    );
    String _temp1 = intl.Intl.pluralLogic(
      commentCount,
      locale: localeName,
      other: '$commentCount comments and reactions',
      one: '1 comment and reactions',
    );
    return 'The following will be permanently deleted with your account:\n\n• Profile and profile photo\n• $_temp0\n• $_temp1';
  }

  @override
  String get accountDeleteConfirmAction => 'Delete account';

  @override
  String get passwordChangeTitle => 'Change password';

  @override
  String get passwordChangeSucceeded => 'Password changed';

  @override
  String get passwordChangeFailed => 'Couldn\'t change the password';

  @override
  String get passwordChangeNewLabel => 'New password';

  @override
  String get passwordChangeConfirmLabel => 'Confirm new password';

  @override
  String get passwordChangeAction => 'Change';

  @override
  String get validationEmailRequired => 'Enter your email';

  @override
  String get validationEmailInvalid => 'Enter a valid email address';

  @override
  String get validationPasswordRequired => 'Enter your password';

  @override
  String get validationPasswordTooShort =>
      'Password must be at least 8 characters';

  @override
  String get validationPasswordConfirmationRequired =>
      'Enter your password again';

  @override
  String get validationPasswordMismatch => 'Passwords don\'t match';

  @override
  String get validationNicknameRequired => 'Enter a nickname';

  @override
  String get validationNicknameTooShort =>
      'Nickname must be at least 2 characters';

  @override
  String get validationNicknameTooLong =>
      'Nickname must be 20 characters or fewer';

  @override
  String get validationOtpRequired => 'Enter the code';

  @override
  String get validationOtpInvalid => 'Enter the 6-digit code';

  @override
  String get failureNetwork => 'Can\'t connect to the network';

  @override
  String get failureAuth => 'Authentication failed';

  @override
  String get failureForbidden => 'You don\'t have permission';

  @override
  String get failureNotFound => 'Couldn\'t find the requested item';

  @override
  String get failureValidation => 'Check your input';

  @override
  String get failureServer => 'A server error occurred';

  @override
  String get failureUnknown => 'An unknown error occurred';

  @override
  String get failureInvalidCredentials => 'Email or password is incorrect';

  @override
  String get failureSignInFailed => 'Couldn\'t sign in';

  @override
  String get failureSignUpFailed => 'Couldn\'t create the account';

  @override
  String get failureEmailAlreadyRegistered =>
      'This email is already registered';

  @override
  String get failureWeakPassword => 'Choose a stronger password';

  @override
  String get failureSamePassword =>
      'Enter a password different from your current one';

  @override
  String get failureOtpExpired => 'The code has expired. Request a new one';

  @override
  String get failureRateLimited => 'Too many requests. Try again later';

  @override
  String get failureDuplicateValue => 'This value is already in use';

  @override
  String get failureConstraintViolation =>
      'The input doesn\'t meet the requirements';

  @override
  String get failureReferencedTargetMissing =>
      'The referenced item doesn\'t exist';

  @override
  String get failureForbiddenOrDeleted =>
      'You don\'t have permission or the item was deleted';

  @override
  String get failureNicknameLength => 'Nickname must be 2–20 characters';

  @override
  String get failureBioTooLong => 'Bio must be 200 characters or fewer';

  @override
  String get failurePostContentLength => 'Post must be 1–500 characters';

  @override
  String get failureCommentContentLength => 'Comment must be 1–300 characters';

  @override
  String get failureUnsupportedReaction => 'This reaction isn\'t supported';

  @override
  String get failureReportAlreadySubmitted =>
      'You\'ve already reported this item';

  @override
  String get failureReportDetailTooLong =>
      'Details must be 500 characters or fewer';

  @override
  String get failureReportSelfNotAllowed => 'You can\'t report yourself';

  @override
  String get failureBlockSelfNotAllowed => 'You can\'t block yourself';

  @override
  String get failureBlockAlreadyExists => 'This user is already blocked';

  @override
  String get failureNestedReplyNotAllowed => 'You can\'t reply to a reply';

  @override
  String get failureReplyToDeletedCommentNotAllowed =>
      'You can\'t reply to a deleted comment';

  @override
  String get failureReplyParentPostMismatch =>
      'The parent comment belongs to another post';

  @override
  String get failureReplyParentMissing => 'The parent comment doesn\'t exist';

  @override
  String get failureReportTargetMissing => 'The item to report doesn\'t exist';

  @override
  String get failureReportOwnPostNotAllowed =>
      'You can\'t report your own post';

  @override
  String get failureReportOwnCommentNotAllowed =>
      'You can\'t report your own comment';

  @override
  String get failureCommentNotAllowed =>
      'Comments aren\'t available for this post';

  @override
  String get failureAuthenticationRequired => 'You need to sign in';

  @override
  String get failureOperationInProgress => 'This action is already in progress';

  @override
  String get failureCommentsRangeInvalid => 'Invalid comment range';

  @override
  String get failureCommentCursorInvalid => 'Invalid comment cursor';

  @override
  String get failureCommentContentRequired => 'Enter a comment';

  @override
  String get failureCommentTooLong => 'Comment must be 300 characters or fewer';

  @override
  String get failureCommentDeleteTargetMissing =>
      'Couldn\'t find the comment to delete';

  @override
  String get failureRoomTitleRequired => 'Enter a room name';

  @override
  String get failureRoomTitleTooLong =>
      'Room name must be 30 characters or fewer';

  @override
  String get failureRoomDescriptionTooLong =>
      'Description must be 200 characters or fewer';

  @override
  String get failureRoomMemberLimitInvalid =>
      'Room limit must be between 2 and 500 members';

  @override
  String get failureRoomNicknameTooShort =>
      'Name in room must be at least 2 characters';

  @override
  String get failureRoomNicknameTooLong =>
      'Name in room must be 20 characters or fewer';

  @override
  String get failureMessageContentRequired => 'Enter a message';

  @override
  String get failureMessageTooLong =>
      'Message must be 1,000 characters or fewer';

  @override
  String get failureFeedRangeInvalid => 'Invalid feed range';

  @override
  String get failureFeedCursorInvalid => 'Invalid feed cursor';

  @override
  String get failureFeedNotLoaded => 'Load the list first';

  @override
  String get failurePostNotFound => 'Couldn\'t find the post';

  @override
  String get failureMessageCursorInvalid => 'Invalid message cursor';

  @override
  String get failureRoomCursorInvalid => 'Invalid room cursor';

  @override
  String get failurePostIdRequired => 'Post ID is required';

  @override
  String get failurePostContentRequired => 'Enter post content';

  @override
  String get failurePostTooLong => 'Post must be 500 characters or fewer';

  @override
  String get failurePostImageLimit => 'You can attach up to 5 photos';

  @override
  String get failureAvatarUploadFailed => 'Couldn\'t upload the profile photo.';

  @override
  String get failureInvalidData => 'Received invalid data';

  @override
  String get reactionLike => 'Like';

  @override
  String get reactionDislike => 'Dislike';

  @override
  String avatarSemanticsLabel(String nickname) {
    return '$nickname\'s profile photo';
  }

  @override
  String get feedTabAll => 'All';

  @override
  String get feedTabFollowing => 'Following';

  @override
  String get feedFollowingEmptyMessage => 'You are not following anyone yet';

  @override
  String get feedFollowingEmptyDescription =>
      'Follow someone and their posts will show up here.';

  @override
  String get feedFollowingEmptyAction => 'Browse everyone';

  @override
  String get followAction => 'Follow';

  @override
  String get followFollowingAction => 'Following';

  @override
  String get followMutualAction => 'Mutual';

  @override
  String get followFailed => 'Couldn\'t follow';

  @override
  String get followUnfollowFailed => 'Couldn\'t unfollow';

  @override
  String get followFollowersLabel => 'Followers';

  @override
  String get followFollowingsLabel => 'Following';

  @override
  String get followFollowersTitle => 'Followers';

  @override
  String get followFollowingsTitle => 'Following';

  @override
  String get followFollowersEmpty => 'No followers yet';

  @override
  String get followFollowingsEmpty => 'Not following anyone yet';

  @override
  String get followListLoadFailed => 'Couldn\'t load the list';

  @override
  String get failureFollowUserIdRequired => 'User ID is required';

  @override
  String get failureFollowRangeInvalid => 'Invalid follow list range';

  @override
  String get failureFollowCursorInvalid => 'Invalid follow list cursor';

  @override
  String get failureFollowBlocked => 'You can\'t follow this account right now';

  @override
  String get failureRoomFull => 'This room is full';

  @override
  String get failureRoomNotFound => 'This room doesn\'t exist';

  @override
  String get failureDirectChatNotAllowed =>
      'You can\'t start this conversation right now';

  @override
  String get failureDirectChatSelfNotAllowed =>
      'You can\'t start a conversation with yourself';

  @override
  String get failureChatSendNotAllowed =>
      'You can\'t send this message right now';

  @override
  String get failureReportOwnMessageNotAllowed =>
      'You can\'t report your own message';

  @override
  String get failureTradeSessionAlreadyActive =>
      'You already have a session in progress';

  @override
  String get failureTradeSessionNotFound => 'Session not found';

  @override
  String get failureTradeSessionFinished => 'This session has already ended';

  @override
  String get failureTradeInsufficientCash => 'Insufficient cash balance';

  @override
  String get failureTradeInsufficientQuantity => 'Insufficient quantity held';

  @override
  String get failureTradeQuantityInvalid => 'Quantity must be greater than 0';

  @override
  String get failureTradeSessionNotShareable =>
      'Only finished sessions can be shared';

  @override
  String get failureCommuteNotConfigured =>
      'Set your home and work stations first';

  @override
  String get failureLocationPermissionDenied =>
      'Location permission is unavailable';

  @override
  String get failureLocationServiceDisabled =>
      'Location services are turned off';

  @override
  String get failureLocationStreamFailed => 'Location updates have stopped';

  @override
  String get failureLocationTimeout => 'Couldn\'t get your current location';

  @override
  String get failureRouteSearchFailed => 'Couldn\'t find a commute route';

  @override
  String get tradeHomeTitle => 'Paper trading';

  @override
  String get tradeStart => 'Start a new round';

  @override
  String get tradeResume => 'Resume';

  @override
  String tradeStepOf(int step, int total) {
    return '$step / $total';
  }

  @override
  String get tradeEquity => 'Equity';

  @override
  String get tradePastSessions => 'Past rounds';

  @override
  String get tradeEmptyTitle => 'No rounds yet';

  @override
  String get tradeEmptyDescription =>
      'Step through a real past chart one day at a time and trade it';

  @override
  String get tradeResultTitle => 'Result';

  @override
  String get tradeReturn => 'Return';

  @override
  String get tradeBuyHold => 'Buy & hold';

  @override
  String get tradeMaxDrawdown => 'Max drawdown';

  @override
  String get tradeCount => 'Trades';

  @override
  String tradeCountValue(int count) {
    return '$count';
  }

  @override
  String tradeBeatBuyHold(String diff) {
    return '$diff better than buy & hold';
  }

  @override
  String tradeLostToBuyHold(String diff) {
    return '$diff worse than buy & hold';
  }

  @override
  String get tradeResultNotReady => 'This round hasn\'t finished yet';

  @override
  String get tradeShare => 'Share';

  @override
  String tradeCardBuyHold(String pct) {
    return 'Buy & hold $pct';
  }

  @override
  String tradeCardMaxDrawdown(String pct) {
    return 'Max drawdown $pct';
  }

  @override
  String tradeCardCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trades',
      one: '1 trade',
    );
    return '$_temp0';
  }

  @override
  String get tradeSessionTitle => 'Paper trading';

  @override
  String get tradeFinishNow => 'Close out and finish';

  @override
  String get tradeFinishConfirmTitle => 'Finish now?';

  @override
  String get tradeFinishConfirmMessage =>
      'Your holdings are sold at the current price and the round ends. This can\'t be undone.';

  @override
  String get tradeCash => 'Cash';

  @override
  String get tradeQuantity => 'Holdings';

  @override
  String get tradeCurrentReturn => 'Current return';

  @override
  String get tradeCurrentPrice => 'Current price';

  @override
  String tradeChartSemantics(
    int visibleCount,
    int totalCount,
    String currentPrice,
  ) {
    return '$visibleCount of $totalCount candles revealed, current price $currentPrice';
  }

  @override
  String tradeChartEmptySemantics(int totalCount) {
    return 'No candles revealed yet. $totalCount total';
  }

  @override
  String get tradeBuy => 'Buy';

  @override
  String get tradeSell => 'Sell';

  @override
  String get tradeNextDay => 'Next day';

  @override
  String get tradeByAmount => 'Amount';

  @override
  String get tradeByQuantity => 'Quantity';

  @override
  String get tradeExpectedQuantity => 'Estimated quantity';

  @override
  String get tradeExpectedProceeds => 'Estimated proceeds';

  @override
  String get tradeFee => 'Fee';

  @override
  String get tradeRemainingCash => 'Cash after order';

  @override
  String get tradeRemainingQuantity => 'Holdings after order';

  @override
  String get tradeConfirmOrder => 'Place order';

  @override
  String get tradeInvalidNumber => 'Enter a valid number';

  @override
  String get tradeQuantityMustBePositive => 'Enter a value greater than zero';

  @override
  String get tradeOrderPlaced => 'Order filled';

  @override
  String tradeFractionLabel(int pct) {
    return '$pct%';
  }

  @override
  String get commuteSettingsTitle => 'Commute settings';

  @override
  String get commuteSettingsDescription =>
      'Choose stations near your home and workplace';

  @override
  String get commuteHomeStation => 'Home station';

  @override
  String get commuteWorkStation => 'Work station';

  @override
  String get commuteStationNotSet => 'Choose a station';

  @override
  String get commuteStationSearchTitle => 'Search stations';

  @override
  String get commuteStationSearchHint => 'Enter a station name';

  @override
  String get commuteStationSearchPrompt => 'Search by station name';

  @override
  String get commuteStationSearchEmpty => 'No stations found';

  @override
  String get commuteAppTitle => 'Commute time';

  @override
  String get commuteDirectionToWork => 'To work';

  @override
  String get commuteDirectionToHome => 'To home';

  @override
  String get commuteCurrentLocationOrigin => 'From your current location';

  @override
  String get commuteHomeFallbackOrigin => 'From home · Location unavailable';

  @override
  String get commuteWorkFallbackOrigin => 'From work · Location unavailable';

  @override
  String get commuteModeSubway => 'Subway';

  @override
  String get commuteModeBus => 'Bus';

  @override
  String get commuteModeBest => 'Best';

  @override
  String commuteDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String commuteTransferCount(int count) {
    return '$count transfers';
  }

  @override
  String get commuteSettingsRequiredTitle => 'Set up your commute stations';

  @override
  String get commuteSettingsRequiredDescription =>
      'Choose your home and work stations first';

  @override
  String get commuteOpenSettings => 'Open settings';

  @override
  String get commuteOpenSettingsTooltip => 'Commute settings';

  @override
  String get walkAppTitle => 'Life Log';

  @override
  String get walkToday => 'Today';

  @override
  String walkStepsCount(String steps) {
    return '$steps steps';
  }

  @override
  String walkGoalOf(String goal) {
    return 'Goal $goal';
  }

  @override
  String walkGoalRemaining(String steps) {
    return '$steps to go';
  }

  @override
  String walkGoalExceeded(String steps) {
    return '$steps past your goal';
  }

  @override
  String get walkGoalReached => 'Done';

  @override
  String walkGoalDaysReached(int reached, int total) {
    return 'Goal met $reached/$total days';
  }

  @override
  String walkGoalOfPercent(int percent) {
    return '$percent% of goal';
  }

  @override
  String walkGoalRingSemantics(String steps, String goal, int percent) {
    return '$steps today, $percent% of $goal goal';
  }

  @override
  String walkTodayCompactGoal(String goal, int percent) {
    return 'Goal $goal · $percent%';
  }

  @override
  String get walkTodayExpand => 'Expand';

  @override
  String get walkGoalLine => 'Goal';

  @override
  String get walkSettingsStepGoal => 'Daily goal';

  @override
  String get walkSettingsStepGoalSection => 'Goal';

  @override
  String get walkSettingsStepGoalSave => 'Save';

  @override
  String get walkTabWeek => 'Week';

  @override
  String get walkTabMonth => 'Month';

  @override
  String get walkTabHistory => 'History';

  @override
  String get walkTotalSteps => 'Total';

  @override
  String get walkAverageSteps => 'Daily average';

  @override
  String get walkPreviousPeriod => 'Previous';

  @override
  String get walkNextPeriod => 'Next';

  @override
  String get walkHealthConnectMissing => 'Health Connect is required';

  @override
  String get walkHealthConnectMissingDescription =>
      'Walk reads steps your health app saved to Health Connect';

  @override
  String get walkInstall => 'Install';

  @override
  String get walkHealthConnectUpdate => 'Please update Health Connect';

  @override
  String get walkUpdate => 'Update';

  @override
  String get walkPermissionNeeded => 'Permission to read your steps is needed';

  @override
  String get walkPermissionDescription =>
      'Walk only reads your steps. Nothing is stored or sent';

  @override
  String get walkGrantPermission => 'Allow access';

  @override
  String get walkOpenSettings => 'Open settings';

  @override
  String get walkLoadFailed => 'Couldn\'t load your activity';

  @override
  String get walkAlarmDefaultTitle => 'Alarm';

  @override
  String get walkAlarmStop => 'Stop alarm';

  @override
  String walkAlarmSnooze(int minutes) {
    return 'Snooze $minutes min';
  }

  @override
  String get walkReminderSoonTitle => 'Alarm coming up';

  @override
  String walkReminderSoonBody(String time, String label) {
    return '$time $label';
  }

  @override
  String get walkReminderTurnOffOnce => 'Skip this one';

  @override
  String get walkReminderHolidayTitle => 'Alarm on a holiday';

  @override
  String walkReminderHolidayBody(String date, String name, String time) {
    return 'Your $time alarm on $date falls on a holiday';
  }

  @override
  String walkReminderHolidayBodyNoName(String date, String time) {
    return 'Your $time alarm on $date falls on a holiday';
  }

  @override
  String get walkReminderSkip => 'Skip next alarm';

  @override
  String get walkReminderRing => 'Keep it';

  @override
  String get walkAlarmRingSettings => 'Ring settings';

  @override
  String get walkAlarmSoundSettings => 'Sound';

  @override
  String get walkAlarmSettingOn => 'On';

  @override
  String get walkAlarmSettingOff => 'Off';

  @override
  String get walkAlarmVolume => 'Volume';

  @override
  String walkAlarmPercent(int percent) {
    return '$percent%';
  }

  @override
  String get walkAlarmFade => 'Gradually louder';

  @override
  String get walkAlarmFadeOff => 'Off';

  @override
  String walkAlarmSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String get walkAlarmSnoozeInterval => 'Snooze interval';

  @override
  String get walkAlarmSnoozeLimit => 'Snooze limit';

  @override
  String get walkAlarmSnoozeUnlimited => 'Unlimited';

  @override
  String walkAlarmTimes(int count) {
    return '$count times';
  }

  @override
  String get walkAlarmAutoStop => 'Auto-stop';

  @override
  String get walkAlarmAutoStopNever => 'Never';

  @override
  String walkAlarmMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get walkAlarmRemindBefore => 'Remind me 30 min before';

  @override
  String get walkAlarmRemindBeforeHint =>
      'Turn off just this one from the notification';

  @override
  String get walkAlarmSkipNext => 'Skip next alarm';

  @override
  String get walkAlarmUnskip => 'Cancel skip';

  @override
  String get walkAlarmSkipped => 'Skipped';

  @override
  String get walkAlarmHolidayChip => 'Holiday';

  @override
  String get walkSettingsHolidayReminder => 'Holiday reminder';

  @override
  String get walkSettingsHolidaySection => 'Holidays';

  @override
  String get walkSettingsHolidayReminderDescription =>
      'Notifies you a day before a repeating alarm rings on a holiday';

  @override
  String get walkSettingsHolidaySource => 'Holiday source';

  @override
  String walkSettingsHolidaySourceDevice(String name) {
    return 'Phone calendar: $name';
  }

  @override
  String get walkSettingsHolidaySourceDeviceUnnamed => 'Phone calendar';

  @override
  String walkSettingsHolidaySourceBundled(String firstYear, String lastYear) {
    return 'Built-in table $firstYear–$lastYear';
  }

  @override
  String get walkSettingsCalendarGranted => 'Calendar allowed';

  @override
  String get walkSettingsCalendarNeedsPermission => 'Allow calendar ›';

  @override
  String get walkShellTabDiary => 'Diary';

  @override
  String get walkDiaryDailyStoryTitle => 'Daily';

  @override
  String get walkDiarySeeAll => 'See all';

  @override
  String get walkDiaryAllStories => 'All stories';

  @override
  String get walkDiaryPastStories => 'Past stories';

  @override
  String get walkDiaryPlayFromStart => 'Play from start';

  @override
  String get walkDiaryPlay => '▶ Play';

  @override
  String walkDiaryStoryStats(int entries, int photos) {
    String _temp0 = intl.Intl.pluralLogic(
      entries,
      locale: localeName,
      other: '$entries entries',
      one: '1 entry',
    );
    String _temp1 = intl.Intl.pluralLogic(
      photos,
      locale: localeName,
      other: '$photos photos',
      one: '1 photo',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get walkDiaryEmpty => 'No entries yet';

  @override
  String get walkDiaryEmptyHint => 'Tap ＋ to write your first entry';

  @override
  String get walkDiaryToday => 'Today';

  @override
  String get walkDiaryYesterday => 'Yesterday';

  @override
  String get walkDiaryNow => 'Just now';

  @override
  String get walkDiaryOngoing => 'Ongoing';

  @override
  String walkDiaryStoryPeriod(String start, String end) {
    return '$start – $end';
  }

  @override
  String get walkDiaryShowMore => 'More';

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
  String get walkDiaryLoadError => 'Couldn\'t load entries';

  @override
  String get walkAlarmEmpty => 'No alarms yet';

  @override
  String get walkAlarmEmptyDescription => 'Tap + to add a wake-up alarm';

  @override
  String get walkAlarmLongPressHint =>
      'Long-press an alarm to duplicate, skip or delete it';

  @override
  String get walkAlarmSoundDefaultSection => 'Default';

  @override
  String get walkAlarmAdd => 'Add alarm';

  @override
  String get walkAlarmNextTitle => 'Next alarm';

  @override
  String walkAlarmIn(String duration) {
    return 'in $duration';
  }

  @override
  String get walkAlarmNoneEnabled => 'No alarms are on';

  @override
  String get walkAlarmNoneScheduled => 'No alarms scheduled';

  @override
  String get walkAlarmNoneScheduledHint => 'Check permissions';

  @override
  String get walkAlarmLoadFailed => 'Couldn\'t load alarms';

  @override
  String get walkAlarmDayToday => 'Today';

  @override
  String get walkAlarmDayTomorrow => 'Tomorrow';

  @override
  String walkAlarmRingsIn(String duration) {
    return 'Alarm set for $duration from now';
  }

  @override
  String get walkAlarmSavedPausedOut =>
      'Alarms are paused, so this one won\'t ring';

  @override
  String get walkAlarmPausedOutRow => 'Paused';

  @override
  String walkAlarmDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String walkAlarmDurationHours(int hours) {
    return '$hours hr';
  }

  @override
  String walkAlarmDurationHoursMinutes(int hours, int minutes) {
    return '$hours hr $minutes min';
  }

  @override
  String walkAlarmDurationDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String walkAlarmDurationDaysHours(int days, int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0 $hours hr';
  }

  @override
  String get walkAlarmPermissionWarning => 'Alarms may not ring';

  @override
  String get walkAlarmPermissionWarningAction =>
      'Check permissions in Alarm settings';

  @override
  String get walkAlarmRepeatDaily => 'Every day';

  @override
  String get walkAlarmRepeatWeekdays => 'Weekdays';

  @override
  String get walkAlarmRepeatWeekends => 'Weekends';

  @override
  String get walkAlarmRepeatOnce => 'Once';

  @override
  String get walkAlarmEdit => 'Edit alarm';

  @override
  String get walkAlarmSound => 'Alarm sound';

  @override
  String get walkAlarmSoundSystem => 'System default';

  @override
  String get walkAlarmSoundBundledSection => 'App sounds';

  @override
  String get walkAlarmSoundDeviceSection => 'Device alarm sounds';

  @override
  String get walkAlarmSoundBeep => 'Beep';

  @override
  String get walkAlarmSoundMorning => 'Morning chime';

  @override
  String get walkAlarmSoundMarimba => 'Marimba';

  @override
  String get walkAlarmSoundClassic => 'Classic bell';

  @override
  String get walkAlarmSoundBirds => 'Birdsong';

  @override
  String get walkAlarmSoundSelect => 'Select';

  @override
  String get walkAlarmSoundDeviceUnavailable =>
      'Couldn\'t load device alarm sounds';

  @override
  String get walkAlarmSoundImportFailed => 'Can\'t use this alarm sound';

  @override
  String get walkAlarmSoundFileSection => 'My files';

  @override
  String get walkAlarmSoundPickFile => 'Choose a file';

  @override
  String get walkAlarmSoundFileDefaultTitle => 'My file';

  @override
  String get walkAlarmSoundFileFailed =>
      'This file can\'t be used as an alarm sound';

  @override
  String walkAlarmDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alarms deleted',
      one: 'Alarm deleted',
    );
    return '$_temp0';
  }

  @override
  String get walkAlarmUndo => 'Undo';

  @override
  String walkAlarmRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alarms restored',
      one: 'Alarm restored',
    );
    return '$_temp0';
  }

  @override
  String get walkAlarmRestoredExpired =>
      'Alarms whose time has passed were restored turned off';

  @override
  String get walkAlarmRestoredUnscheduled =>
      'Alarm restored, but it couldn\'t be scheduled. Reopen the app to schedule it again';

  @override
  String get walkAlarmRestoreFailed => 'Couldn\'t restore the alarm';

  @override
  String get walkAlarmDuplicate => 'Duplicate';

  @override
  String get walkAlarmPause => 'Pause alarms';

  @override
  String get walkAlarmPauseDescription =>
      'No alarm will ring on the chosen days. Switches stay as they are.';

  @override
  String get walkAlarmPauseToday => 'Today only';

  @override
  String get walkAlarmPauseUntilTomorrow => 'Until tomorrow';

  @override
  String get walkAlarmPauseWeekend => 'This weekend';

  @override
  String get walkAlarmPausePickDates => 'Pick dates';

  @override
  String walkAlarmPausedUntil(String until) {
    return 'Alarms paused until $until';
  }

  @override
  String walkAlarmPausedRange(String from, String until) {
    return 'Alarms paused from $from to $until';
  }

  @override
  String get walkAlarmPauseStop => 'Resume';

  @override
  String get walkAlarmHistory => 'Alarm history';

  @override
  String get walkAlarmHistoryEmpty => 'No history yet';

  @override
  String get walkAlarmHistoryEmptyHint =>
      'Alarms that ring and stop show up here for 30 days';

  @override
  String get walkAlarmHistoryLoadFailed => 'Couldn\'t load the history';

  @override
  String walkAlarmHistoryRang(String time) {
    return 'Rang $time';
  }

  @override
  String walkAlarmHistorySnoozes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Snoozed $count times',
      one: 'Snoozed once',
    );
    return '$_temp0';
  }

  @override
  String walkAlarmHistoryStopped(String time) {
    return 'Stopped $time';
  }

  @override
  String walkAlarmHistoryAutoStopped(String time) {
    return 'Stopped itself $time';
  }

  @override
  String get walkAlarmHistoryDeleted => 'Deleted alarm';

  @override
  String get walkAlarmSaveFailed => 'Couldn\'t save the alarm';

  @override
  String get walkAlarmKindTitle => 'What kind of alarm?';

  @override
  String get walkAlarmKindOneShot => 'Once';

  @override
  String get walkAlarmKindOneShotHint => 'Rings after a set time from now';

  @override
  String get walkAlarmKindRepeat => 'Repeating';

  @override
  String get walkAlarmKindRepeatHint => 'Rings on the days you choose';

  @override
  String get walkAlarmNewOneShot => 'One-time alarm';

  @override
  String get walkAlarmNewRepeat => 'Repeating alarm';

  @override
  String walkAlarmAfter(String duration) {
    return 'in $duration';
  }

  @override
  String walkAlarmRingsAtChip(String time) {
    return 'Rings at $time';
  }

  @override
  String walkAlarmWheelHourSemantics(int hour) {
    String _temp0 = intl.Intl.pluralLogic(
      hour,
      locale: localeName,
      other: '$hour hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String walkAlarmAddHour(int hours) {
    return '+$hours hr';
  }

  @override
  String walkAlarmAddMinutes(int minutes) {
    return '+$minutes min';
  }

  @override
  String get walkAlarmReset => 'Reset';

  @override
  String get walkAlarmNeedTime => 'Add some time';

  @override
  String get walkAlarmNeedDays => 'Choose at least one day';

  @override
  String get walkAlarmPickTimeConfirm => 'Use this time';

  @override
  String get walkAlarmPresetEveryday => 'Every day';

  @override
  String get walkAlarmPresetWeekdays => 'Weekdays';

  @override
  String get walkAlarmPresetWeekend => 'Weekend';

  @override
  String get walkAlarmTitle => 'Title';

  @override
  String get walkAlarmTitleHint => 'e.g. Work';

  @override
  String get walkAlarmAiFillHint => 'e.g. Weekdays at 7am for work';

  @override
  String walkChatAlarmFormOpen(String summary) {
    return 'Open new alarm — $summary';
  }

  @override
  String walkChatAlarmFormSaved(String summary) {
    return 'Saved — $summary';
  }

  @override
  String get walkAlarmSilentWhenMuted =>
      'Vibrate only in silent or vibrate mode';

  @override
  String get walkAlarmSilentWhenMutedHint =>
      'When your phone is on silent or vibrate, the alarm vibrates without sound';

  @override
  String walkAlarmOneShotRow(String remaining) {
    return 'Once · $remaining';
  }

  @override
  String get walkSettingsPermissions => 'Permissions';

  @override
  String get walkSettingsNotification => 'Notifications';

  @override
  String get walkSettingsNotificationDescription =>
      'Shows the alarm notification and its buttons';

  @override
  String get walkSettingsExactAlarm => 'Alarms & reminders';

  @override
  String get walkSettingsExactAlarmDescription => 'Rings exactly on time';

  @override
  String get walkSettingsFullScreen => 'Full-screen notifications';

  @override
  String get walkSettingsFullScreenDescription =>
      'Shows the alarm screen over the lock screen';

  @override
  String get walkSettingsHealthConnect => 'Health Connect';

  @override
  String get walkSettingsHealthConnectDescription => 'Reads your step history';

  @override
  String get walkSettingsGranted => 'Allowed';

  @override
  String get walkSettingsNeedsPermission => 'Allow ›';

  @override
  String get walkSettingsNeedsInstall => 'Install ›';

  @override
  String get walkSettingsNeedsUpdate => 'Update ›';

  @override
  String get walkSettingsThemeSystem => 'System default';

  @override
  String get walkSettingsThemeLight => 'Light';

  @override
  String get walkSettingsThemeDark => 'Dark';

  @override
  String get failureWalkDogRequired => 'Select the dog you walked with';

  @override
  String get failureWalkTrackingAlreadyActive =>
      'A walk is already in progress';

  @override
  String get failureWalkNotFound => 'Can\'t find this walk';

  @override
  String get failureWalkPhotoSaveFailed => 'Couldn\'t save the photo';

  @override
  String get failureDogNameRequired => 'Enter your dog\'s name';

  @override
  String get failureModakProfileRequired =>
      'Save your profile before using Modak';

  @override
  String get failureAgeConfirmationRequired =>
      'You must be 14 or older to sign up';

  @override
  String get failureInterestInvalid => 'That interest is not available';

  @override
  String get failureInterestLimitExceeded => 'You can pick up to 10 interests';

  @override
  String get failureModakBioTooLong => 'Bio must be 150 characters or fewer';

  @override
  String get failureRegionTooLong =>
      'Neighborhood must be 30 characters or fewer';

  @override
  String get failureGroupNameLength => 'Group name must be 2 to 30 characters';

  @override
  String get failureGroupDescriptionTooLong =>
      'Group description must be 500 characters or fewer';

  @override
  String get failureGroupRegionLength =>
      'Group neighborhood must be 1 to 30 characters';

  @override
  String get failureGroupInterestRequired => 'Pick an interest';

  @override
  String get failureGroupMemberLimitInvalid =>
      'Capacity must be between 3 and 100';

  @override
  String get failureGroupLimitBelowMembers =>
      'Capacity can\'t be lower than the current member count';

  @override
  String get failureGroupFull => 'This group is full';

  @override
  String get failureGroupClosed => 'This group is closed';

  @override
  String get failureGroupBanned => 'You can\'t join this group';

  @override
  String get failureGroupApprovalRequired =>
      'This group requires approval to join';

  @override
  String get failureGroupOwnerCannotLeave =>
      'The host can\'t leave. Close the group instead';

  @override
  String get failureGroupNotMember => 'Only group members can do this';

  @override
  String get failureKickSelfNotAllowed => 'You can\'t remove yourself';

  @override
  String get failureEventTitleLength => 'Title must be 2 to 40 characters';

  @override
  String get failureEventDescriptionTooLong =>
      'Description must be 500 characters or fewer';

  @override
  String get failureEventPlaceLength => 'Place must be 1 to 60 characters';

  @override
  String get failureEventCapacityInvalid =>
      'Capacity must be between 2 and 100';

  @override
  String get failureEventStartsTooSoon =>
      'Start time must be at least 10 minutes from now';

  @override
  String get failureEventStartsInPast => 'That time has already passed';

  @override
  String get failureEventFull => 'This meetup is full';

  @override
  String get failureEventStarted => 'This meetup has already started';

  @override
  String get failureEventCanceled => 'This meetup was canceled';

  @override
  String get failureReportDetailRequired => 'Describe the reason for \"Other\"';

  @override
  String get failureGroupCoverUploadFailed =>
      'Couldn\'t upload the cover photo';

  @override
  String get failureImagePrepareFailed =>
      'Couldn\'t prepare the photo. Please choose another one';

  @override
  String get failureContactsLoadFailed => 'Couldn\'t read your contacts';

  @override
  String get failurePersonNameLength => 'Enter a name of 1 to 30 characters';

  @override
  String get failurePersonPhoneTaken => 'This number is already registered';

  @override
  String get failurePersonPhoneInvalid => 'Check the phone number';

  @override
  String get failureRecordPersonRequired => 'Choose a person';

  @override
  String get failureRecordTitleLength => 'Enter a name of 1 to 200 characters';

  @override
  String get failureRecordAmountRequired => 'Enter an amount';

  @override
  String get failureRecordTypeNameLength =>
      'Enter a type name of 1 to 12 characters';

  @override
  String get failureRecordTypeNameTaken => 'This type already exists';

  @override
  String get failureRecordTypeInUse => 'A type with events can\'t be deleted';

  @override
  String get failureRecordTypeBuiltin =>
      'Built-in types can\'t be changed or deleted';

  @override
  String get failureRecordTypeLastVisible =>
      'At least one type must stay visible';

  @override
  String get failureNoteBodyLength => 'Enter a note of 1 to 200 characters';

  @override
  String get failureIdeaAlreadyRecorded => 'This idea is already recorded';

  @override
  String get failureOccasionDateInvalid => 'Check the date';

  @override
  String get failureOccasionTitleRequired =>
      'Enter a name of 1 to 30 characters';

  @override
  String get failureOccasionBirthdayTaken =>
      'Each person can have only one birthday';

  @override
  String get failureGiveEntryEmpty => 'Enter an amount or an item name';

  @override
  String get failureGiveEventTitleLength =>
      'Enter an event name of 1 to 50 characters';

  @override
  String get pawlogAppTitle => 'pawlog';

  @override
  String get walkDogListTitle => 'Dogs';

  @override
  String get walkDogListEmptyTitle => 'No dogs yet';

  @override
  String get walkDogListEmptyMessage => 'Add a dog to walk with';

  @override
  String get walkDogAddAction => 'Add dog';

  @override
  String get walkDogNewTitle => 'Add a dog';

  @override
  String get walkDogEditTitle => 'Edit dog';

  @override
  String get walkDogNameLabel => 'Name';

  @override
  String get walkDogBreedLabel => 'Breed';

  @override
  String get walkDogBirthdayLabel => 'Birthday';

  @override
  String get walkDogBirthdayUnset => 'Not set';

  @override
  String get walkDogPhotoChange => 'Change photo';

  @override
  String get walkDogSaveAction => 'Save';

  @override
  String get walkDogDeleteAction => 'Delete';

  @override
  String get walkDogDeleteConfirmTitle => 'Delete this dog?';

  @override
  String get walkDogDeleteConfirmMessage =>
      'Your walks stay, but this dog is removed from them.';

  @override
  String get walkActiveTitle => 'Walking';

  @override
  String get walkReadyTitle => 'Get ready';

  @override
  String get walkSelectDogs => 'Dogs on this walk';

  @override
  String get walkStart => 'Start walk';

  @override
  String get walkStop => 'End walk';

  @override
  String get walkStopConfirmTitle => 'End this walk?';

  @override
  String get walkStopConfirmMessage =>
      'Recording stops and you\'ll go to the save screen.';

  @override
  String get walkElapsedLabel => 'Time';

  @override
  String get walkDistanceLabel => 'Distance';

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
    return '$minutes min';
  }

  @override
  String get walkDurationUnderMinute => '< 1 min';

  @override
  String walkDurationHours(int hours) {
    return '$hours h';
  }

  @override
  String walkDurationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get walkTrackingNotificationTitle => 'Recording your walk';

  @override
  String get walkTrackingNotificationText =>
      'The route keeps recording even if you close the app';

  @override
  String get walkActiveNoDogsTitle => 'Add a dog first';

  @override
  String get walkActiveNoDogsMessage => 'A walk needs at least one dog';

  @override
  String get walkOpenDogsAction => 'Add a dog';

  @override
  String get walkLocationDeniedHint =>
      'Allow location access in Settings, then try again';

  @override
  String get walkLocationLostHint =>
      'Your walk is still being recorded. Try again to resume location updates';

  @override
  String get walkLocationServiceHint =>
      'Turn on location services, then try again';

  @override
  String get walkOpenLocationSettings => 'Open location settings';

  @override
  String get walkLocating => 'Finding your location…';

  @override
  String get walkEditNewTitle => 'Save walk';

  @override
  String get walkEditTitle => 'Edit walk';

  @override
  String get walkMemoLabel => 'Note';

  @override
  String get walkMemoHint => 'How was today\'s walk?';

  @override
  String get walkPhotosLabel => 'Photos';

  @override
  String get walkAddPhoto => 'Add photo';

  @override
  String get walkRemovePhoto => 'Remove photo';

  @override
  String get walkAddPhotoFromGallery => 'Choose from gallery';

  @override
  String get walkAddPhotoFromCamera => 'Take a photo';

  @override
  String get walkPhotoLimitReached => 'You can attach up to 10 photos';

  @override
  String get walkDiscard => 'Discard';

  @override
  String get walkDiscardConfirmTitle => 'Discard this walk?';

  @override
  String get walkDiscardConfirmMessage =>
      'The route and attached photos will be deleted.';

  @override
  String get walkNoSessionToSave => 'There is no walk to save';

  @override
  String get walkBackToFeed => 'Back to feed';

  @override
  String get walkDetailTitle => 'Walk';

  @override
  String get walkEdit => 'Edit';

  @override
  String get walkDeleteConfirmTitle => 'Delete this walk?';

  @override
  String get walkDeleteConfirmMessage =>
      'The route and photos will be deleted too.';

  @override
  String get walkNoTrack => 'No route was recorded';

  @override
  String get walkDogsLabel => 'Walked with';

  @override
  String get walkDateLabel => 'Date';

  @override
  String get walkFeedEmptyTitle => 'Start your first walk';

  @override
  String get walkFeedEmptyMessage =>
      'Your walks will show up here once you finish one';

  @override
  String get walkFeedEmptyActiveTitle =>
      'Your first walk will show up here soon';

  @override
  String get walkFeedEmptyActiveMessage =>
      'Finish and save it from the banner above';

  @override
  String get walkContinue => 'Continue walk';

  @override
  String get walkInProgressBanner => 'Walk in progress · tap to return';

  @override
  String get walkUnsavedBanner => 'You have an unsaved walk · tap to save';

  @override
  String get walkOpenDogsTooltip => 'Dogs';

  @override
  String get walkLockTitle => 'Your diary is locked';

  @override
  String get walkLockEnterPin => 'Enter your 4-digit PIN';

  @override
  String get walkLockEnterPattern => 'Draw your pattern';

  @override
  String get walkLockWrong => 'That\'s not right. Try again';

  @override
  String walkLockBlocked(int seconds) {
    return 'Try again in $seconds s';
  }

  @override
  String walkLockBlockedLong(int hours, int minutes) {
    return 'Phone verification failed. Try again in $hours h $minutes min';
  }

  @override
  String get walkLockForgot => 'I forgot';

  @override
  String get walkLockDeviceReason => 'Verify it’s you to reset the diary lock';

  @override
  String get walkLockDeviceUnavailable =>
      'Phone verification isn\'t available right now. Check your phone\'s screen lock';

  @override
  String get walkLockPinDelete => 'Delete';

  @override
  String get walkLockSetupTitle => 'Diary lock';

  @override
  String get walkLockSetupChoose => 'Choose a lock type';

  @override
  String get walkLockSetupPin => '4-digit PIN';

  @override
  String get walkLockSetupPattern => 'Pattern';

  @override
  String walkLockSetupInUse(String method) {
    return '$method (in use)';
  }

  @override
  String get walkLockSetupOff => 'Turn off lock';

  @override
  String get walkLockSetupVerify => 'Enter your current PIN or pattern';

  @override
  String get walkLockSetupNewPin => 'Enter a new 4-digit PIN';

  @override
  String get walkLockSetupNewPattern =>
      'Connect at least 4 dots to draw a new pattern';

  @override
  String get walkLockSetupConfirm => 'Enter it once more to confirm';

  @override
  String get walkLockSetupMismatch => 'That didn\'t match. Start again';

  @override
  String get walkLockSetupTooShort => 'Connect at least 4 dots';

  @override
  String get walkLockSetupPinInvalid => 'Enter 4 digits';

  @override
  String get walkLockSetupSaved => 'Diary lock settings saved';

  @override
  String get walkLockNeedsScreenLock =>
      'Set up a screen lock on your phone first to turn on the diary lock';

  @override
  String get walkLockOpenScreenLockSettings => 'Open screen lock settings';

  @override
  String get walkDiaryEditorNewTitle => 'New entry';

  @override
  String get walkDiaryEditorEditTitle => 'Edit entry';

  @override
  String get walkDiaryEditorPost => 'Post';

  @override
  String get walkDiaryEditorSave => 'Save';

  @override
  String get walkDiaryEditorClose => 'Close';

  @override
  String walkDiaryEditorTimeNow(String when) {
    return 'Now · $when';
  }

  @override
  String walkDiaryEditorDateTime(String date, String time) {
    return '$date $time';
  }

  @override
  String get walkDiaryEditorRevertTime => 'Back to posting time';

  @override
  String get walkDiaryEditorPickTimeConfirm => 'Done';

  @override
  String get walkDiaryEditorLocating => 'Finding your location…';

  @override
  String get walkDiaryEditorUnnamedPlace => 'Unnamed location';

  @override
  String get walkDiaryEditorPhotoPlace => 'Where the photo was taken';

  @override
  String get walkDiaryEditorRemoveLocation => 'Remove location';

  @override
  String get walkDiaryEditorPlaceHint => 'Place name';

  @override
  String get walkDiaryEditorPickStory => 'Choose a story';

  @override
  String get walkDiaryEditorRemoveMedia => 'Remove';

  @override
  String get walkDiaryEditorPickGallery => 'Choose from gallery';

  @override
  String get walkDiaryEditorTakePhoto => 'Take a photo';

  @override
  String get walkDiaryEditorTakeVideo => 'Record a video';

  @override
  String get walkDiaryEditorBodyHint => 'Write about your day';

  @override
  String get walkDiaryEditorTagHint => 'Add a tag';

  @override
  String get walkDiaryEditorDiscardTitle => 'Discard this entry?';

  @override
  String get walkDiaryEditorDiscardContent => 'What you wrote won\'t be saved.';

  @override
  String get walkDiaryEditorDiscardConfirm => 'Discard';

  @override
  String get walkDiaryErrorEmptyEntry => 'Add some text or a photo/video';

  @override
  String get walkDiaryErrorFutureTime => 'You can\'t pick a time in the future';

  @override
  String walkDiaryErrorTooManyMedia(int max) {
    return 'You can add up to $max photos/videos';
  }

  @override
  String walkDiaryErrorVideoTooLong(int seconds) {
    return 'Videos must be $seconds seconds or shorter';
  }

  @override
  String get walkDiaryErrorStoryClosed => 'This story is closed';

  @override
  String get walkDiaryErrorNotFound => 'Couldn\'t find this entry';

  @override
  String get walkDiaryErrorMediaProcessing => 'Couldn\'t load the photo/video';

  @override
  String get walkDiaryErrorEmptySpotName => 'Enter a place name';

  @override
  String get walkDiaryErrorSave => 'Couldn\'t save. Please try again';

  @override
  String get walkDiaryStoryEndedNotSelectable =>
      'That story has already ended, so you can\'t post a new entry to it';

  @override
  String walkDiaryEditorTagSuggestion(String name, int count) {
    return '#$name $count';
  }

  @override
  String walkDiaryEditorPlaceSuggestion(String name, int count) {
    return '$name $count';
  }

  @override
  String get walkDiaryStoryNew => 'New story';

  @override
  String get walkDiaryStoryRename => 'Rename';

  @override
  String get walkDiaryStoryCover => 'Change cover';

  @override
  String get walkDiaryStoryClose => 'Close';

  @override
  String get walkDiaryStoryReopen => 'Reopen';

  @override
  String get walkDiaryStoryDelete => 'Delete';

  @override
  String walkDiaryStoryDeleteTitle(String title) {
    return 'Delete the story \'$title\'?';
  }

  @override
  String get walkDiaryStoryDeleteContent =>
      'Its entries move to the trash. Restored entries go to \'Daily\'.';

  @override
  String get walkDiaryStoryTitleLabel => 'Title';

  @override
  String walkDiaryStoryStart(String date) {
    return 'Starts $date';
  }

  @override
  String walkDiaryStoryEnd(String date) {
    return 'Ends $date';
  }

  @override
  String get walkDiaryStoryNoEnd => 'No end date (ongoing)';

  @override
  String get walkDiaryStoryClearEnd => 'Clear end date';

  @override
  String get walkDiaryStoryCreate => 'Create';

  @override
  String get walkDiaryStorySave => 'Save';

  @override
  String get walkDiaryStoryCloseNow => 'Close now';

  @override
  String get walkDiaryStoryCloseOnDate => 'Close on a date';

  @override
  String get walkDiaryStoryCoverAuto => 'Automatic (latest photo)';

  @override
  String get walkDiaryStoryCoverEmpty => 'This story has no photos yet';

  @override
  String get walkDiaryStoryMoveTitle =>
      'Move \'Daily\' entries from this period?';

  @override
  String walkDiaryStoryMoveConfirm(int count) {
    return 'Move $count';
  }

  @override
  String get walkDiaryStoryMoveSkip => 'Skip';

  @override
  String walkDiaryStoryMoved(int count) {
    return 'Moved $count entries';
  }

  @override
  String get walkDiaryErrorEndBeforeStart =>
      'The end date can\'t be before the start date';

  @override
  String get walkDiaryErrorDefaultStoryLocked =>
      'The default story can\'t be closed or deleted';

  @override
  String get walkDiaryEntryEdit => 'Edit';

  @override
  String get walkDiaryEntryDelete => 'Delete';

  @override
  String get walkDiaryEntryDeleteTitle => 'Delete this entry?';

  @override
  String get walkDiaryEntryDeleteContent =>
      'It moves to the trash, where you can restore it.';

  @override
  String get walkDiaryEntryTrashed => 'Entry moved to the trash';

  @override
  String get walkDiaryEntryTrashFailed =>
      'Couldn\'t move to the trash. Please try again';

  @override
  String get walkDiaryEntryTrash => 'Move to trash';

  @override
  String get walkDiaryEntryMove => 'Move to story';

  @override
  String get walkDiaryEntryPlace => 'Organize place';

  @override
  String get walkDiarySpotSheetDescription =>
      'Entries written close together are grouped into one place. You can move this entry or keep it separate.';

  @override
  String walkDiarySpotAddress(String address) {
    return 'Address: $address';
  }

  @override
  String get walkDiarySpotDetach => 'Keep separate';

  @override
  String get walkDiarySpotDetachDescription =>
      'Don\'t group this entry with any place';

  @override
  String walkDiarySpotDistance(int meters) {
    return '$meters m away';
  }

  @override
  String get walkDiarySpotUnnamed => 'Unnamed place';

  @override
  String get walkDiarySpotMoved => 'Place changed';

  @override
  String get walkDiarySpotMoveFailed => 'Couldn\'t change the place';

  @override
  String get walkDiarySpotRename => 'Rename';

  @override
  String get walkDiarySpotRenameHint => 'Place name';

  @override
  String get walkDiarySpotRenamed =>
      'Renamed. All entries at this place show the new name';

  @override
  String get walkDiarySpotRenameFailed => 'Couldn\'t rename';

  @override
  String get walkDiarySpotNoneNearby => 'No places nearby';

  @override
  String get walkDiaryEntryActionsHint =>
      'Long-press to edit, move to a story, or move to trash';

  @override
  String walkDiaryEntryMoved(String story) {
    return 'Moved to $story';
  }

  @override
  String get walkDiaryEntryMoveFailed => 'Couldn\'t move it. Please try again';

  @override
  String get walkDiaryUndo => 'Undo';

  @override
  String walkDiaryDayNumber(int n) {
    return 'Day $n';
  }

  @override
  String get walkDiaryViewerClose => 'Close';

  @override
  String walkDiaryEntryDateTime(String date, String time) {
    return '$date $time';
  }

  @override
  String get walkDiarySearch => 'Search';

  @override
  String get walkDiarySearchHint => 'Search your diary';

  @override
  String get walkDiarySearchTabBody => 'Text';

  @override
  String get walkDiarySearchTabStory => 'Stories';

  @override
  String get walkDiarySearchTabTag => 'Hashtags';

  @override
  String get walkDiarySearchTabPlace => 'Places';

  @override
  String get walkDiarySearchPrompt =>
      'Search text, stories, hashtags and places';

  @override
  String walkDiarySearchSection(String name, int count) {
    return '$name $count';
  }

  @override
  String get walkDiarySearchNoResults => 'No results';

  @override
  String walkDiaryEntryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String get walkDiaryCollectionEmpty => 'No entries to show';

  @override
  String get walkDiaryMenuTrash => 'Trash';

  @override
  String get walkDiaryTrashEmpty => 'The trash is empty';

  @override
  String walkDiaryTrashDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get walkDiaryTrashDueToday => 'Deleted today';

  @override
  String get walkDiaryTrashNoBody => '(No text)';

  @override
  String get walkDiaryTrashRestore => 'Restore';

  @override
  String get walkDiaryTrashDeleteForever => 'Delete forever';

  @override
  String get walkDiaryTrashEmptyAll => 'Empty trash';

  @override
  String get walkDiaryTrashPurgeTitle => 'Delete forever?';

  @override
  String get walkDiaryTrashPurgeContent =>
      'This can\'t be undone. Photos and videos are deleted too.';

  @override
  String get walkDiaryTrashEmptyAllTitle => 'Empty the trash?';

  @override
  String walkDiaryTrashEmptyAllContent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0 will be deleted forever. This can\'t be undone.';
  }

  @override
  String get walkDiaryTrashRestored => 'Entry restored';

  @override
  String get walkDiaryTrashPurged => 'Entry deleted forever';

  @override
  String get walkDiaryTrashEmptied => 'Trash emptied';

  @override
  String get walkDiaryTrashRestoreFailed =>
      'Couldn\'t restore. Please try again';

  @override
  String get walkDiaryTrashDeleteFailed => 'Couldn\'t delete. Please try again';

  @override
  String get walkDiarySettingsLock => 'Lock';

  @override
  String get walkDiarySettingsLockOff => 'Off';

  @override
  String get walkDiarySettingsRelock => 'Lock again after';

  @override
  String get walkDiarySettingsRelockImmediate => 'Immediately';

  @override
  String get walkDiarySettingsRelock30s => 'After 30 seconds';

  @override
  String get walkDiarySettingsRelock1m => 'After 1 minute';

  @override
  String get walkDiarySettingsRelock5m => 'After 5 minutes';

  @override
  String get walkDiarySettingsRetention => 'Keep trash for';

  @override
  String get walkDiarySettingsRetention1d => '1 day';

  @override
  String get walkDiarySettingsRetention7d => '7 days';

  @override
  String get walkDiarySettingsRetention30d => '30 days';

  @override
  String get walkDiarySettingsRetentionNever => 'Never delete';

  @override
  String get walkDiarySettingsStorage => 'Storage';

  @override
  String get walkDiarySettingsStorageSection => 'Retention & storage';

  @override
  String walkDiarySettingsStorageUsage(String size) {
    return '$size in use';
  }

  @override
  String walkDiarySettingsStorageDetail(int photos, int videos, String trash) {
    String _temp0 = intl.Intl.pluralLogic(
      photos,
      locale: localeName,
      other: '$photos photos',
      one: '1 photo',
    );
    String _temp1 = intl.Intl.pluralLogic(
      videos,
      locale: localeName,
      other: '$videos videos',
      one: '1 video',
    );
    return '$_temp0 · $_temp1, including $trash in trash';
  }

  @override
  String get walkDiarySettingsLocalOnly =>
      'Entries are saved only on this phone. They\'re deleted along with the app.';

  @override
  String get walkStatsTitle => 'Walk stats';

  @override
  String get walkStatsWeek => 'Week';

  @override
  String get walkStatsMonth => 'Month';

  @override
  String get walkStatsPreviousTooltip => 'Previous';

  @override
  String get walkStatsNextTooltip => 'Next';

  @override
  String get walkStatsDistanceLabel => 'Distance';

  @override
  String get walkStatsDurationLabel => 'Time';

  @override
  String get walkStatsCountLabel => 'Walks';

  @override
  String walkStatsCountValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count walks',
      one: '1 walk',
    );
    return '$_temp0';
  }

  @override
  String walkStatsMoreThanLastWeek(String distance) {
    return '$distance more than last week';
  }

  @override
  String walkStatsLastWeek(String distance) {
    return 'Last week $distance';
  }

  @override
  String walkStatsMoreThanLastMonth(String distance) {
    return '$distance more than last month';
  }

  @override
  String walkStatsLastMonth(String distance) {
    return 'Last month $distance';
  }

  @override
  String walkStatsBarSemantics(String label, String distance) {
    return '$label $distance';
  }

  @override
  String get walkStatsRecordsTitle => 'Records';

  @override
  String get walkStatsCurrentStreak => 'Current streak';

  @override
  String get walkStatsLongestStreak => 'Longest streak';

  @override
  String walkStatsDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get walkStatsFarthestWalk => 'Farthest walk';

  @override
  String get walkStatsLongestWalk => 'Longest walk';

  @override
  String get walkStatsEmptyTitle => 'No stats yet';

  @override
  String get walkStatsEmptyMessage => 'Your walks will add up here';

  @override
  String walkFeedWeekSummary(String distance, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count walks',
      one: '1 walk',
    );
    return 'This week $distance · $_temp0';
  }

  @override
  String get walkFeedWeekSummaryEmpty => 'No walks yet this week';

  @override
  String get walkPause => 'Pause';

  @override
  String get walkUnpause => 'Resume';

  @override
  String get walkPausedLabel => 'Paused';

  @override
  String get walkPausedBanner => 'Walk paused';

  @override
  String get walkExportGpx => 'Export GPX';

  @override
  String get walkExportNoRoute => 'There\'s no route to export';

  @override
  String get walkExportFailed => 'Couldn\'t export the walk';

  @override
  String get walkBackupExport => 'Export backup';

  @override
  String get walkBackupImport => 'Import backup';

  @override
  String get walkBackupImportFromFirstRun => 'Restore from backup';

  @override
  String get walkBackupExportFailed => 'Couldn\'t create the backup';

  @override
  String walkBackupImported(int dogs, int walks) {
    String _temp0 = intl.Intl.pluralLogic(
      dogs,
      locale: localeName,
      other: '$dogs dogs',
      one: '1 dog',
    );
    String _temp1 = intl.Intl.pluralLogic(
      walks,
      locale: localeName,
      other: '$walks walks',
      one: '1 walk',
    );
    return 'Imported $_temp0 · $_temp1';
  }

  @override
  String get walkBackupNothingNew => 'Nothing new to import';

  @override
  String get walkBackupInvalid => 'This isn\'t a readable pawlog backup';

  @override
  String get walkBackupImportFailed => 'Couldn\'t import the backup';

  @override
  String get walkFeedMoreTooltip => 'More';

  @override
  String get walkFavoriteAdd => 'Add to favorites';

  @override
  String get walkFavoriteRemove => 'Remove from favorites';

  @override
  String get walkFeedShowFavorites => 'Show favorites only';

  @override
  String get walkFeedShowAll => 'Show all walks';

  @override
  String get walkFeedFavoritesEmptyTitle => 'No favorite walks yet';

  @override
  String get walkFeedFavoritesEmptyMessage =>
      'Tap the star on a walk to add it';

  @override
  String get walkFavoriteLabel => 'Favorite';

  @override
  String get walkSocialTitle => 'Community walks';

  @override
  String get walkSocialSignIn => 'Sign in';

  @override
  String get walkSocialSignUp => 'Sign up';

  @override
  String get walkSocialSignOut => 'Sign out';

  @override
  String get walkSocialEmail => 'Email';

  @override
  String get walkSocialPassword => 'Password';

  @override
  String get walkSocialNickname => 'Nickname';

  @override
  String get walkSocialSwitchToSignUp => 'New here? Sign up';

  @override
  String get walkSocialSwitchToSignIn => 'Have an account? Sign in';

  @override
  String get walkSocialSignInRequired => 'Sign in to share and like walks';

  @override
  String get walkSocialAuthFailed =>
      'Couldn\'t sign in. Check your email and password';

  @override
  String get walkSocialNicknameTaken => 'That nickname is taken';

  @override
  String get walkSocialEmpty => 'No shared walks yet';

  @override
  String get walkSocialOpenTooltip => 'Community walks';

  @override
  String get walkSocialLoadFailed => 'Couldn\'t load community walks';

  @override
  String get walkSocialShare => 'Share with everyone';

  @override
  String get walkSocialUnshare => 'Stop sharing';

  @override
  String get walkSocialShared => 'Shared';

  @override
  String get walkSocialUnshared => 'No longer shared';

  @override
  String get walkSocialShareFailed => 'Couldn\'t share the walk';

  @override
  String get walkSocialLikeTooltip => 'Like';

  @override
  String get walkSocialUnshareOnDeleteFailed =>
      'Deleted the walk, but couldn\'t stop sharing it';

  @override
  String get walkSocialUpdateFailed =>
      'Saved, but couldn\'t update the shared post';

  @override
  String get walkShellTabCommute => 'Commute';

  @override
  String get walkCommuteToWork => 'Going to work';

  @override
  String get walkCommuteToHome => 'Going home';

  @override
  String get walkCommuteQuery => 'Check';

  @override
  String get walkCommuteVerdictCatchFirst => 'You can catch it walking';

  @override
  String get walkCommuteVerdictCatchSecond =>
      'Walking, you\'ll miss this train — based on the next one';

  @override
  String get walkCommuteVerdictMissBoth => 'Walking, you\'ll miss both trains';

  @override
  String walkCommuteTrainMinutes(int minutes) {
    return 'In $minutes min';
  }

  @override
  String walkCommuteTrainMinutesEstimated(int minutes) {
    return 'In about $minutes min';
  }

  @override
  String walkCommuteTrainStationsAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops away',
      one: '1 stop away',
    );
    return '$_temp0';
  }

  @override
  String get walkCommuteTrainArriving => 'Arriving';

  @override
  String walkCommuteWalkToStation(int minutes) {
    return '$minutes min walk to the station';
  }

  @override
  String walkCommuteStationHeader(String station, String line, String way) {
    return '$station · $line toward $way';
  }

  @override
  String walkCommuteEta(String time) {
    return 'Arrive around $time';
  }

  @override
  String get walkCommuteEtaEstimated => '(est.)';

  @override
  String walkCommuteSummary(int minutes, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transfers',
      one: '1 transfer',
    );
    return '$minutes min total · $_temp0';
  }

  @override
  String walkCommuteLegWalk(int minutes) {
    return 'Walk $minutes';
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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count other routes',
      one: '1 other route',
    );
    return '$_temp0';
  }

  @override
  String walkCommuteQueriedAt(String time) {
    return 'Checked at $time';
  }

  @override
  String get walkCommuteStale => 'Check again';

  @override
  String get walkCommuteRealtimeUnavailable => 'No real-time info';

  @override
  String get walkCommuteRealtimeFailed => 'Couldn\'t load real-time info';

  @override
  String get walkCommuteMissingPlaces => 'Set your home and work first';

  @override
  String get walkCommuteMissingKey => 'No API key — config/commute_keys.json';

  @override
  String get walkCommuteNetwork => 'Can\'t connect to the network';

  @override
  String get walkCommuteNoRoute => 'No subway route for this trip';

  @override
  String walkCommuteServer(String message) {
    return 'Server error: $message';
  }

  @override
  String get walkCommutePlaceHome => 'Home';

  @override
  String get walkCommutePlaceWork => 'Work';

  @override
  String get walkCommutePlaceUnset => 'Set';

  @override
  String get walkCommutePlaceCurrent => 'Use current location';

  @override
  String get walkCommutePlaceSearchHint => 'Search address';

  @override
  String get walkCommutePlaceNoResults => 'No results';

  @override
  String get walkCommutePlaceLocateFailed => 'Couldn\'t get your location';

  @override
  String get walkCommuteRoutesTitle => 'Choose a route';

  @override
  String walkDiaryMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String walkDiaryHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String get walkChatSettingsChange => 'Change key';

  @override
  String get walkChatSettingsDelete => 'Disconnect';

  @override
  String get walkChatSettingsDeleteTitle => 'Disconnect?';

  @override
  String get walkChatSettingsDeleteBody =>
      'The key stored on this phone will be removed. You will need to enter it again to use chat.';

  @override
  String walkChatSettingsKeyDialogTitle(String vendor) {
    return 'Enter $vendor API key';
  }

  @override
  String get walkChatSettingsSave => 'Save';

  @override
  String get walkChatSettingsSaveFailed => 'Couldn\'t save the key';

  @override
  String walkChatSettingsNotice(String vendor) {
    return 'Your questions and the diary entries, photos, location history (names and times of places you stayed), steps, alarms and wake-up records needed to answer are sent to the AI you connected ($vendor). Your key stays only in this phone\'s secure storage.';
  }

  @override
  String get walkShellTabChat => 'Ask';

  @override
  String get walkChatNoKey => 'Add your key in Settings';

  @override
  String get walkChatOpenSettings => 'Open Settings';

  @override
  String walkChatConsentNotice(String vendor) {
    return 'Your questions and the diary entries, photos, location history (names and times of places you stayed), steps, alarms and wake-up records needed to answer are sent to the AI you connected ($vendor). Your key stays only in this phone\'s secure storage. Titles and summaries from your wiki are also sent with each question. When you ask, the AI adds or changes your schedule, to-dos, alarms, diary and more right away — each change shows as a card you can undo, and nothing is deleted until you confirm.';
  }

  @override
  String get walkChatConsentAccept => 'Agree and start';

  @override
  String get walkChatExampleYesterday => 'What did I do yesterday?';

  @override
  String get walkChatExampleAte => 'What did I eat last week?';

  @override
  String get walkChatExampleWake => 'What time do I wake up lately?';

  @override
  String get walkChatEmptyPrompt => 'Ask about your records';

  @override
  String get walkChatInputHint => 'Type a question';

  @override
  String get walkChatSend => 'Send';

  @override
  String get walkChatStop => 'Stop answer';

  @override
  String get walkChatStopped => 'Stopped';

  @override
  String get walkChatStoppedSnack => 'Stopped';

  @override
  String get walkChatAttach => 'Attach file';

  @override
  String get walkChatAttachRemove => 'Remove attachment';

  @override
  String get walkChatAttachUnsupported =>
      'This file type can\'t be attached (photos, PDF, text only)';

  @override
  String walkChatAttachTooLarge(String name) {
    return '$name is too large (photos 30MB, PDF 10MB, text 200KB)';
  }

  @override
  String walkChatAttachNotUtf8(String name) {
    return 'Couldn\'t read $name as text (UTF-8 only)';
  }

  @override
  String get walkChatAttachPerQuestionLimit =>
      'You can attach up to 3 files at a time';

  @override
  String get walkChatAttachDocLimit =>
      'No more PDFs or text files in this chat. Send them again in a [New chat]';

  @override
  String get walkChatAttachSizeLimit =>
      'The files sent in this chat are too large (PDF and text up to 18MB in total). Send them again in a [New chat]';

  @override
  String get walkChatAttachImageLimit =>
      'No more photos in this chat. Send them again in a [New chat]';

  @override
  String get walkChatAttachConversationFull =>
      'No more files in this chat. Send them again in a [New chat]';

  @override
  String get walkChatNewConversation => 'New chat';

  @override
  String get walkChatJumpToLatest => 'New reply';

  @override
  String get walkChatPhaseSending => 'Sending';

  @override
  String get walkChatPhaseThinking => 'Thinking';

  @override
  String get walkChatPhaseWriting => 'Writing';

  @override
  String get walkChatPhaseWritingDone => 'Answer';

  @override
  String get walkChatToolSearchDiary => 'Searching diary';

  @override
  String get walkChatToolViewPhotos => 'Viewing photos';

  @override
  String get walkChatToolDiaryIndex => 'Viewing diary index';

  @override
  String get walkChatToolDailySteps => 'Checking steps';

  @override
  String get walkChatToolWakeRecords => 'Checking alarm log';

  @override
  String get walkChatToolVisitedPlaces => 'Checking places visited';

  @override
  String get walkChatToolFrequentPlaces => 'Checking frequent places';

  @override
  String get walkChatToolAlarms => 'Checking alarms';

  @override
  String get walkChatToolWeather => 'Checking weather';

  @override
  String get walkChatToolReadWiki => 'Reading wiki';

  @override
  String get walkChatToolOther => 'Checking records';

  @override
  String get walkChatToolWebSearch => 'Searching the web';

  @override
  String get walkChatToolListFiles => 'Viewing workspace';

  @override
  String get walkChatToolReadFile => 'Reading file';

  @override
  String walkChatToolReadFileNamed(String name) {
    return 'Reading file · $name';
  }

  @override
  String walkChatToolFoundFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String walkChatToolDetail(String label, String detail) {
    return '$label ($detail)';
  }

  @override
  String walkChatToolRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String walkChatToolQuery(String query) {
    return '\"$query\"';
  }

  @override
  String walkChatToolDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String walkChatToolFoundEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Found $count entries',
      one: 'Found 1 entry',
    );
    return '$_temp0';
  }

  @override
  String walkChatToolFoundSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days of steps',
      one: '1 day of steps',
    );
    return '$_temp0';
  }

  @override
  String walkChatToolFoundWake(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wake records',
      one: '1 wake record',
    );
    return '$_temp0';
  }

  @override
  String walkChatToolFoundPlaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String walkChatToolFoundFrequent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frequent places',
      one: '1 frequent place',
    );
    return '$_temp0';
  }

  @override
  String walkChatToolFoundAlarms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alarms',
      one: '1 alarm',
    );
    return '$_temp0';
  }

  @override
  String walkChatToolFoundPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return '$_temp0';
  }

  @override
  String walkChatToolFoundIndex(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories',
      one: '1 story',
    );
    return '$_temp0';
  }

  @override
  String walkChatToolFoundWiki(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wiki notes',
      one: '1 wiki note',
    );
    return '$_temp0';
  }

  @override
  String get walkChatToolFoundNone => 'No records found';

  @override
  String get walkChatToolNoFiles => 'No files in workspace';

  @override
  String get walkChatToolAwaitingApproval => 'Waiting for approval';

  @override
  String walkChatToolAwaitingApprovalNamed(String name) {
    return 'Waiting for approval · $name';
  }

  @override
  String get walkChatToolWriteFile => 'Saving file';

  @override
  String walkChatToolWriteFileNamed(String name) {
    return 'Saving file · $name';
  }

  @override
  String get walkChatToolEditFile => 'Editing file';

  @override
  String walkChatToolEditFileNamed(String name) {
    return 'Editing file · $name';
  }

  @override
  String get walkChatToolDeleteFile => 'Deleting file';

  @override
  String walkChatToolDeleteFileNamed(String name) {
    return 'Deleting file · $name';
  }

  @override
  String get walkChatToolDeclined => 'Declined';

  @override
  String get walkChatToolWriteFailed => 'Not saved';

  @override
  String walkChatToolWriteFailedNamed(String name) {
    return 'Not saved · $name';
  }

  @override
  String walkChatToolWrote(String name) {
    return 'Saved · $name';
  }

  @override
  String walkChatToolEdited(String name) {
    return 'Edited · $name';
  }

  @override
  String walkChatToolDeleted(String name) {
    return 'Deleted · $name';
  }

  @override
  String walkChatProgressElapsed(int seconds) {
    return '${seconds}s';
  }

  @override
  String walkChatProgressLookups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Checked records $count times',
      one: 'Checked records once',
    );
    return '$_temp0';
  }

  @override
  String walkChatProgressJoin(String a, String b) {
    return '$a · $b';
  }

  @override
  String get walkChatProgressExpand => 'Show steps';

  @override
  String get walkChatCitedTitle => 'Records from chat';

  @override
  String get walkChatFailureNoKey => 'Add your key in Settings';

  @override
  String get walkChatFailureInvalidKey => 'Check your key';

  @override
  String get walkChatFailureQuotaExceeded =>
      'You\'re out of credits or hit a usage limit. Check your billing and limits';

  @override
  String walkChatFailureSpendLimit(String when) {
    return 'You reached this month\'s API spend limit. Raise it under Limits in the Anthropic Console, or try again after $when';
  }

  @override
  String get walkChatFailureSpendLimitNoDate =>
      'You reached this month\'s API spend limit. Raise it under Limits in the Anthropic Console';

  @override
  String get walkChatFailureModelUnavailable =>
      'This model isn\'t available right now. Try again later';

  @override
  String get walkChatFailureNoModels =>
      'Couldn\'t load the model list. Check your connection';

  @override
  String get walkChatFailureModelReplaced =>
      'We switched the model. Please ask again';

  @override
  String get walkChatFailureRateLimited =>
      'Too many requests. Please ask again in a moment';

  @override
  String get walkChatFailureOverloaded =>
      'Claude is busy. Please ask again in a moment';

  @override
  String get walkChatFailureNetwork =>
      'The connection dropped. Please ask again';

  @override
  String get walkChatFailureRefused => 'I can\'t answer this question';

  @override
  String get walkChatFailureTooManySteps =>
      'Stopped while searching records. Please narrow your question';

  @override
  String get walkChatFailureUnknown => 'Couldn\'t get an answer';

  @override
  String get walkAppSettingsTitle => 'App settings';

  @override
  String get walkAlarmSettingsTitle => 'Alarm settings';

  @override
  String get walkWalkSettingsTitle => 'Walking settings';

  @override
  String get walkDiarySettingsTitle => 'Diary settings';

  @override
  String get walkChatSettingsTitle => 'Ask settings';

  @override
  String get walkAppSettingsLock => 'Lock';

  @override
  String get walkAppSettingsLockDescription => 'Locks Diary and Ask together';

  @override
  String get walkAppSettingsDisplay => 'Display';

  @override
  String get walkAppSettingsFeatures => 'Feature settings';

  @override
  String get walkShellTabSettings => 'Settings';

  @override
  String get walkShellExitHint => 'Press back again to exit';

  @override
  String get walkSettingsConnections => 'API keys & connections';

  @override
  String get walkSettingsAiConnection => 'AI connection';

  @override
  String get walkSettingsAiNotConnected => 'Not connected';

  @override
  String get walkSettingsData => 'Data';

  @override
  String get walkSettingsLocation => 'Location';

  @override
  String get walkSettingsLocationOff => 'Off';

  @override
  String get walkSettingsLocationOn => 'On';

  @override
  String get walkSettingsLocationBlocked => 'Paused · permission needed';

  @override
  String get walkSettingsAbout => 'About';

  @override
  String get walkSettingsLicenses => 'Open source licenses';

  @override
  String get walkProfileTitle => 'Profile';

  @override
  String get walkProfileCreate => 'Create profile';

  @override
  String get walkProfileCreateHint => 'Photo · name · short bio';

  @override
  String get walkProfileName => 'Name';

  @override
  String get walkProfileBio => 'Short bio';

  @override
  String get walkProfilePhotoChange => 'Change photo';

  @override
  String get walkProfilePhotoGallery => 'Choose from gallery';

  @override
  String get walkProfilePhotoCamera => 'Take photo';

  @override
  String get walkProfilePhotoRemove => 'Remove photo';

  @override
  String get walkProfilePhotoFailed => 'Couldn\'t get the photo';

  @override
  String get walkProfileShareName => 'Tell Ask my name';

  @override
  String get walkProfileShareNameDescription =>
      'When on, your name is sent to Claude · GPT in chats. Your bio is not sent.';

  @override
  String get walkProfileSaved => 'Profile saved';

  @override
  String get walkProfileSaveFailed => 'Couldn\'t save the profile';

  @override
  String get walkProfileDiscardTitle => 'Discard changes?';

  @override
  String get walkProfileDiscardBody => 'Unsaved changes will be lost.';

  @override
  String get walkProfileDiscard => 'Discard';

  @override
  String get walkShellTabLog => 'Log';

  @override
  String get walkShellTabTools => 'Tools';

  @override
  String get walkToolsTabAlarm => 'Alarm';

  @override
  String get walkToolsTabSchedule => 'Schedule';

  @override
  String get walkLogTabWalk => 'Walking';

  @override
  String get walkChatVendorClaude => 'Claude';

  @override
  String get walkChatVendorAnthropic => 'Anthropic';

  @override
  String get walkChatVendorGpt => 'GPT';

  @override
  String get walkChatVendorOpenAi => 'OpenAI';

  @override
  String get walkChatConnectTitle => 'Connect AI';

  @override
  String get walkChatConnectDescription => 'Add a Claude or GPT key to use Ask';

  @override
  String get walkChatConnectAction => 'Connect';

  @override
  String get walkChatKeyStatusValid => 'Connected';

  @override
  String get walkChatKeyStatusUnverified => 'Not verified';

  @override
  String get walkChatKeyStatusInvalid => 'Check your key';

  @override
  String get walkChatKeyShow => 'Show key';

  @override
  String get walkChatKeyHide => 'Hide key';

  @override
  String walkChatKeyWrongPrefix(String vendor, String prefix) {
    return '$vendor keys start with $prefix';
  }

  @override
  String walkChatKeyOtherVendor(String vendor) {
    return 'This looks like a $vendor key';
  }

  @override
  String get walkChatKeyInvalid => 'This key couldn\'t connect';

  @override
  String walkChatCostWarningTitle(String vendor) {
    return 'Add this $vendor key?';
  }

  @override
  String walkChatCostWarningBody(String company) {
    return 'Using this API may incur charges from $company.';
  }

  @override
  String get walkChatCostWarningConfirm => 'OK';

  @override
  String walkChatConnected(String vendor) {
    return 'Connected to $vendor';
  }

  @override
  String get walkChatSavedUnverified =>
      'Key saved. We\'ll verify it once you\'re online';

  @override
  String get walkChatVendorSheetTitle => 'Choose an AI';

  @override
  String get walkChatSettingsSwitchVendor => 'Switch to another AI';

  @override
  String walkChatSwitchVendorTitle(String vendor) {
    return 'Switch to $vendor?';
  }

  @override
  String walkChatSwitchVendorBody(
    String company,
    String oldVendor,
    String vendor,
  ) {
    return 'Using this API may incur charges from $company. Your current $oldVendor key will be removed from this phone, and we\'ll ask for your consent again before the next question. This conversation continues with $vendor.';
  }

  @override
  String get walkChatSwitchVendorAction => 'Switch';

  @override
  String walkChatSwitchedVendor(String vendor) {
    return 'Switched to $vendor';
  }

  @override
  String walkChatSwitchedUnverified(String vendor) {
    return 'Switched to $vendor. The key isn\'t verified yet.';
  }

  @override
  String walkChatConsentContinues(String vendor) {
    return 'Earlier messages in this conversation will also be sent to $vendor.';
  }

  @override
  String get walkChatDisconnected => 'Disconnected';

  @override
  String get walkChatKeyNotApiKey =>
      'This isn\'t an API key. Use a key from API Keys in the Console.';

  @override
  String get walkChatSettingsDisconnectFailed => 'Couldn\'t disconnect';

  @override
  String get walkChatHistoryTitle => 'Conversations';

  @override
  String get walkChatHistoryEmpty => 'No saved conversations';

  @override
  String walkChatHistoryTurns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      one: '1 question',
    );
    return '$_temp0';
  }

  @override
  String get walkChatHistoryRename => 'Rename';

  @override
  String get walkChatHistoryLongPressHint =>
      'Long-press a chat to rename or delete it';

  @override
  String get walkChatHistoryRenameHint => 'Conversation name';

  @override
  String get walkChatHistoryDeleteTitle => 'Delete this conversation?';

  @override
  String get walkChatHistoryDeleteBody =>
      'The questions and answers will be removed from this phone.';

  @override
  String get walkChatHistoryDeleteAll => 'Delete all conversations';

  @override
  String get walkChatHistoryDeleteAllTitle => 'Delete all conversations?';

  @override
  String walkChatHistoryDeleteAllBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conversations will be deleted.',
      one: '1 conversation will be deleted.',
    );
    return '$_temp0 Your wiki and usage records are kept.';
  }

  @override
  String get walkChatHistoryDeleteAllConfirm => 'Delete all';

  @override
  String get walkChatHistorySettingsHeader => 'Conversation history';

  @override
  String get walkChatHistoryRetention => 'Keep conversations';

  @override
  String get walkChatHistoryRetentionNever => 'Forever';

  @override
  String get walkChatHistoryRetention30d => '30 days';

  @override
  String get walkChatHistoryRetention90d => '90 days';

  @override
  String get walkChatHistoryRetentionNote =>
      'Conversations older than this are deleted the next time you open the app. Usage records are kept for 13 months.';

  @override
  String get walkChatUsageTitle => 'Usage';

  @override
  String get walkChatUsagePrevMonth => 'Previous month';

  @override
  String get walkChatUsageNextMonth => 'Next month';

  @override
  String get walkChatUsageQuestions => 'Questions';

  @override
  String get walkChatUsageInput => 'Input tokens';

  @override
  String get walkChatUsageOutput => 'Output tokens';

  @override
  String get walkChatUsageCacheRead => 'Cached input tokens';

  @override
  String get walkChatUsageTotals => 'Totals';

  @override
  String get walkChatUsageByModel => 'By model';

  @override
  String get walkChatUsageWikiDistill => 'Wiki summary';

  @override
  String walkChatUsageModelLine(String questions, String input, String output) {
    return '$questions questions · $input in · $output out';
  }

  @override
  String get walkChatUsageEmpty => 'No usage this month';

  @override
  String get walkChatUsageCostNote =>
      'Check charges in each provider\'s console. Temporary chats are counted too (numbers only).';

  @override
  String get walkChatUsageClear => 'Clear usage records';

  @override
  String get walkChatUsageClearTitle => 'Clear all usage records?';

  @override
  String get walkChatUsageClearBody =>
      'Only token counts are removed. Conversations stay.';

  @override
  String get walkChatHistoryDeleteAllFailed => 'Couldn\'t delete conversations';

  @override
  String get walkChatHistoryLoadFailed => 'Couldn\'t load conversations';

  @override
  String get walkChatHistoryDeleteFailed => 'Couldn\'t delete the conversation';

  @override
  String get walkChatHistoryRenameFailed => 'Couldn\'t rename the conversation';

  @override
  String get walkChatHistoryRetentionFailed =>
      'Couldn\'t change how long conversations are kept';

  @override
  String get walkChatClosedSnack => 'Chat closed';

  @override
  String get walkChatReopen => 'Reopen';

  @override
  String walkChatResumeSubtitle(String when) {
    return 'Continue chat · $when';
  }

  @override
  String get walkChatResumeJustNow => 'just now';

  @override
  String walkChatResumeMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes min ago',
      one: '1 min ago',
    );
    return '$_temp0';
  }

  @override
  String get walkChatUsageLoadFailed => 'Couldn\'t load usage';

  @override
  String get walkChatUsageClearFailed => 'Couldn\'t clear usage records';

  @override
  String get walkChatCostPeriodDay => 'Day';

  @override
  String get walkChatCostPeriodWeek => 'Week';

  @override
  String get walkChatCostPeriodMonth => 'Month';

  @override
  String get walkChatCostCurrentDay => 'Today';

  @override
  String get walkChatCostCurrentWeek => 'This week';

  @override
  String get walkChatCostCurrentMonth => 'This month';

  @override
  String get walkChatCostPreviousDay => 'Yesterday';

  @override
  String get walkChatCostPreviousWeek => 'Last week';

  @override
  String get walkChatCostPreviousMonth => 'Last month';

  @override
  String walkChatCostHeadline(String label) {
    return 'Estimated cost · $label';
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
  String get walkChatCostByVendor => 'By provider';

  @override
  String get walkChatCostByFeature => 'By feature';

  @override
  String get walkChatCostFeatureChat => 'Ask';

  @override
  String get walkChatCostFeatureDiary => 'Diary auto-writing';

  @override
  String get walkChatCostFeatureMemory => 'Auto memory · Wiki';

  @override
  String get walkChatCostFeatureImage => 'Image generation';

  @override
  String get walkChatCostFeatureOther => 'Other';

  @override
  String walkChatCostLine(String requests, String input, String output) {
    return '$requests requests · $input in · $output out';
  }

  @override
  String walkChatCostEstimateNote(String date) {
    return 'These are estimates. Check actual charges in each provider\'s console. Prices as of $date. Temporary chats are included.';
  }

  @override
  String walkChatCostUnpricedNote(String count) {
    return '$count requests to models with unknown prices aren\'t included in the amounts (shown as —).';
  }

  @override
  String get walkChatCostEmptyBucket => 'No usage in this period';

  @override
  String get walkChatCostEmpty => 'No usage yet';

  @override
  String walkChatCostChartSemantics(
    String count,
    String total,
    String maxLabel,
    String maxAmount,
  ) {
    return 'Estimated cost bar chart, $count periods, total $total, highest $maxLabel $maxAmount';
  }

  @override
  String walkChatCostBarSemantics(String label, String amount) {
    return '$label, $amount';
  }

  @override
  String get walkChatTemporaryStart => 'Start temporary chat';

  @override
  String walkChatTemporaryBanner(String vendor) {
    return 'Temporary chat · Not saved on this phone. Your questions and the records found are sent to $vendor, and the app can\'t control how long they keep them.';
  }

  @override
  String get walkChatTurnDelete => 'Delete this question and answer';

  @override
  String get walkChatSaveToFile => 'Save as file';

  @override
  String get walkChatSavedToWorkspace => 'Saved to the workspace';

  @override
  String get walkChatSaveFailed => 'Couldn\'t save';

  @override
  String get walkChatTurnDeleteTitle => 'Delete this question and answer?';

  @override
  String get walkChatTurnDeleteBody =>
      'It will be removed from this conversation and won\'t be used as context for later questions.';

  @override
  String get walkChatModelPickerTitle => 'Choose a model';

  @override
  String get walkChatQuickSettings => 'Chat settings';

  @override
  String get walkChatModelRowTitle => 'Model';

  @override
  String get walkChatUseRecordsTitle => 'Use my records';

  @override
  String get walkChatUseRecordsOnHint =>
      'Looks up your diary, steps, places, alarms, weather and wiki';

  @override
  String get walkChatUseRecordsOffHint => 'Answers without your records';

  @override
  String get walkChatModelRecommended => 'Recommended';

  @override
  String get walkChatModelNew => 'NEW';

  @override
  String get walkChatModelInUse => 'In use';

  @override
  String get walkChatModelNoImages => 'Can\'t view photos';

  @override
  String get walkChatModelNewerAvailable => 'A newer model is available';

  @override
  String get walkChatFastMode => 'Faster answers';

  @override
  String walkChatFastModeSubtitle(String factor) {
    return 'Answers come faster but cost more (about $factor×)';
  }

  @override
  String get walkChatFastModeConfirmTitle => 'Turn on faster answers?';

  @override
  String walkChatFastModeConfirmBody(String company, String factor) {
    return 'Each answer in this mode costs about $factor× from $company.';
  }

  @override
  String get walkChatFastModeConfirmAction => 'Turn on';

  @override
  String get walkChatNoModelsTitle => 'Couldn\'t load the model list';

  @override
  String get walkChatModelReplacedNotice =>
      'Your chosen model is gone, so we switched to the recommended one';

  @override
  String get walkChatSettingsModel => 'Model';

  @override
  String walkChatSettingsModelFast(String model) {
    return '$model · Fast';
  }

  @override
  String get walkChatSettingsModelsUnavailable =>
      'Couldn\'t load the list · Try again';

  @override
  String get walkChatWikiTitle => 'Wiki';

  @override
  String get walkChatWikiEmpty =>
      'Tap [Save to wiki] in a conversation to pick what to keep';

  @override
  String walkChatWikiNotice(String vendor) {
    return 'The wiki index (titles and summaries) is sent to $vendor with every question, and note bodies only when the model needs them. Nothing is sent in temporary chats.';
  }

  @override
  String walkChatWikiNotIndexed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes aren\'t in the index',
      one: '1 note isn\'t in the index',
    );
    return '$_temp0 · Change index size';
  }

  @override
  String get walkChatWikiNotIndexedRow => 'Not in index';

  @override
  String get walkChatWikiAdd => 'Add note';

  @override
  String get walkChatWikiNewTitle => 'New note';

  @override
  String get walkChatWikiEditTitle => 'Edit note';

  @override
  String get walkChatWikiFieldTitle => 'Title';

  @override
  String get walkChatWikiFieldSummary => 'One-line summary';

  @override
  String get walkChatWikiFieldSummaryHelp =>
      'Shown to the model with every question';

  @override
  String get walkChatWikiFieldBody => 'Body';

  @override
  String get walkChatWikiErrorEmptyTitle => 'Enter a title';

  @override
  String get walkChatWikiErrorEmptySummary => 'Enter a summary';

  @override
  String get walkChatWikiErrorSave => 'Couldn\'t save';

  @override
  String get walkChatWikiLinkTooLong => 'The body is too long to add a link.';

  @override
  String get walkChatWikiLinkNote => 'Link note';

  @override
  String get walkChatWikiLinkEntry => 'Link entry';

  @override
  String get walkChatWikiPickNoteTitle => 'Choose a note';

  @override
  String get walkChatWikiPickNoteSearch => 'Search by title';

  @override
  String get walkChatWikiPickEntryTitle => 'Choose an entry';

  @override
  String get walkChatWikiPickEntrySuggested =>
      'Entries cited in this conversation';

  @override
  String get walkChatWikiPickEntryByDate => 'Find by date';

  @override
  String get walkChatWikiPickEntryNone => 'No entries that day';

  @override
  String get walkChatWikiSaved => 'Saved to wiki';

  @override
  String get walkChatWikiSearch => 'Search notes';

  @override
  String get walkChatWikiSearchHint => 'Search titles, summaries and text';

  @override
  String get walkChatWikiSearchClose => 'Close search';

  @override
  String walkChatWikiSearchNoResults(String query) {
    return 'No notes contain \'$query\'';
  }

  @override
  String get walkChatWikiCopy => 'Copy text';

  @override
  String get walkChatWikiCopied => 'Copied the text';

  @override
  String get walkChatWikiAddFromBubble => 'Add to wiki';

  @override
  String get walkChatWikiDeleteAll => 'Delete entire wiki';

  @override
  String get walkChatWikiDeleteAllTitle => 'Delete the entire wiki?';

  @override
  String walkChatWikiDeleteAllBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes will be deleted.',
      one: '1 note will be deleted.',
    );
    return '$_temp0 Conversations and usage records are kept.';
  }

  @override
  String get walkChatWikiDeleteAllConfirm => 'Delete all';

  @override
  String get walkChatWikiNoteDeleteTitle => 'Delete this note?';

  @override
  String get walkChatWikiNoteDeleteBody =>
      'Links from other notes will show as \"Deleted note\".';

  @override
  String get walkChatWikiBacklinks => 'Notes linking here';

  @override
  String get walkChatWikiOpenConversation => 'View conversation';

  @override
  String get walkChatWikiDeletedNote => 'Deleted note';

  @override
  String get walkChatWikiDeletedEntry => 'Deleted entry';

  @override
  String get walkChatWikiDiaryTitle => 'Entries in this note';

  @override
  String walkChatWikiUpdated(String date) {
    return 'Edited $date';
  }

  @override
  String get walkChatWikiLoadFailed => 'Couldn\'t load the wiki';

  @override
  String get walkChatWikiDeleteFailed => 'Couldn\'t delete the note';

  @override
  String get walkChatWikiIndexSize => 'Wiki index size';

  @override
  String get walkChatWikiIndexSizeSmall => 'Small';

  @override
  String get walkChatWikiIndexSizeStandard => 'Default';

  @override
  String get walkChatWikiIndexSizeLarge => 'Large';

  @override
  String get walkChatWikiIndexSizeAll => 'All';

  @override
  String walkChatWikiIndexSizeDetail(String notes, String chars) {
    return 'Up to $notes recent notes · $chars characters';
  }

  @override
  String walkChatWikiIndexSizeAllDetail(String chars) {
    return 'No note limit · up to $chars characters';
  }

  @override
  String get walkChatWikiIndexSizeSmallNote =>
      'Sends the least with each question';

  @override
  String get walkChatWikiIndexSizeLargeNote =>
      'For many notes. Uses more tokens per question';

  @override
  String get walkChatWikiIndexSizeAllNote =>
      'Anything past the safety limit is cut off';

  @override
  String walkChatWikiIndexSizeCurrent(int count, String chars) {
    return 'Wiki now: $count notes · index about $chars characters';
  }

  @override
  String get walkChatWikiIndexSizeFailed => 'Couldn\'t change the index size';

  @override
  String get walkChatUsageWiki => 'Wiki';

  @override
  String get walkChatUsageWikiIndexAvg => 'Average index per question';

  @override
  String walkChatUsageWikiIndexAvgValue(String notes, String chars) {
    return '$notes notes · $chars chars';
  }

  @override
  String get walkChatUsageWikiReadRatio => 'Questions that opened wiki notes';

  @override
  String walkChatUsageWikiReadRatioValue(String count, String questions) {
    return '$count / $questions';
  }

  @override
  String get walkChatWikiDistill => 'Save to wiki';

  @override
  String get walkChatWikiDistilling =>
      'Picking what to keep from this conversation…';

  @override
  String get walkChatWikiDistillNone => 'Nothing worth keeping was found';

  @override
  String get walkChatWikiDistillUnparsable => 'Couldn\'t summarize. Try again';

  @override
  String walkChatWikiDistillDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saved $count notes',
      one: 'Saved 1 note',
      zero: 'No notes saved',
    );
    return '$_temp0';
  }

  @override
  String get walkChatWikiDistillClose => 'Close';

  @override
  String get walkChatWikiCandidateNew => 'New note';

  @override
  String walkChatWikiCandidateUpdate(int id) {
    return 'Update [[$id]]';
  }

  @override
  String get walkChatWikiCandidateCurrent => 'Current';

  @override
  String get walkChatWikiCandidateProposed => 'Proposed';

  @override
  String get walkChatWikiCandidateEdit => 'Edit and save';

  @override
  String get walkChatWikiCandidateDiscard => 'Discard';

  @override
  String get walkChatWikiCandidateSavedLabel => 'Saved';

  @override
  String get walkChatWikiCandidateDiscardedLabel => 'Discarded';

  @override
  String get walkMapSettingsTitle => 'Map settings';

  @override
  String get walkMapSettingsRecord => 'Record location';

  @override
  String get walkMapSettingsRecordDescription =>
      'Stays on this phone and is never sent to a server';

  @override
  String get walkMapSettingsRetention => 'Keep records for';

  @override
  String get walkMapSettingsRetentionThreeMonths => '3 months';

  @override
  String get walkMapSettingsRetentionOneYear => '1 year';

  @override
  String get walkMapSettingsRetentionNever => 'Never delete';

  @override
  String get walkMapSettingsBattery => 'Exclude from battery optimization';

  @override
  String get walkMapSettingsBatteryDescription =>
      'Keeps recording from being cut off';

  @override
  String get walkMapSettingsPermissions => 'Permissions';

  @override
  String get walkMapSettingsLocationAlways => 'Location: always allow';

  @override
  String get walkMapSettingsLocationAlwaysDescription =>
      'Needed to record while the app is closed';

  @override
  String get walkMapSettingsActivity => 'Physical activity';

  @override
  String get walkMapSettingsActivityDescription =>
      'Detects when you are still to save battery';

  @override
  String get walkMapSettingsStillOff => 'Still detection off ›';

  @override
  String get walkMapSettingsNotification => 'Notifications';

  @override
  String get walkMapSettingsNotificationDescription =>
      'Shows that recording is on';

  @override
  String get walkMapSettingsDeleteAll => 'Delete all records';

  @override
  String get walkMapSettingsDeleteAllDescription =>
      'Deletes the location records on this phone';

  @override
  String get walkMapSettingsDeleteTitle => 'Delete all location records?';

  @override
  String get walkMapSettingsDeleteBody => 'Deleted records cannot be restored.';

  @override
  String get walkMapSettingsDeleted => 'Location records deleted';

  @override
  String get walkMapSettingsNeedsAlways =>
      'Set location to \"Always allow\" in settings to record';

  @override
  String get walkMapSettingsBlocked =>
      'Recording is paused until permission is granted';

  @override
  String get walkMapSettingsOpenSettings => 'Open settings';

  @override
  String get walkMapRationaleTitle => 'Allow location all the time';

  @override
  String get walkMapRationaleBody =>
      'To keep your route while the app is closed, location must be set to \"Allow all the time\". When the settings screen opens next, choose \"Allow all the time\".\n\nPhysical activity lets recording pause while you stay still to save battery, and notifications show that recording is on. Recording still works if you deny them.\n\nYour location history stays on this phone.';

  @override
  String get walkMapRationaleContinue => 'Continue';

  @override
  String get walkMapSettingsDenied =>
      'Could not turn on recording without location permission';

  @override
  String get walkMapEnableFailed =>
      'Could not turn on location recording. Please try again later';

  @override
  String get walkMapDisableFailed =>
      'Could not turn off location recording. Please try again later';

  @override
  String get walkLogTabMap => 'Map';

  @override
  String get walkMapSegmentDay => 'Today';

  @override
  String get walkMapSegmentMonth => 'Month';

  @override
  String get walkMapSegmentStory => 'Story';

  @override
  String get walkMapPrevious => 'Previous';

  @override
  String get walkMapNext => 'Next';

  @override
  String get walkMapPeriodTitle => 'View by';

  @override
  String get walkMapPeriodChange => 'Change period';

  @override
  String get walkMapFirstRunTitle => 'Keep the places you go on a map';

  @override
  String get walkMapFirstRunBody =>
      'Locations stay on this phone only. Look back by day, month, or story';

  @override
  String get walkMapEnable => 'Turn on location history';

  @override
  String get walkMapEmptyDay => 'Nothing recorded on this day';

  @override
  String get walkMapEmptyMonth => 'Nothing recorded this month';

  @override
  String get walkMapEmptyStory => 'Nothing recorded during this story';

  @override
  String get walkMapLoadFailed => 'Could not load your map';

  @override
  String get walkMapRetry => 'Try again';

  @override
  String get walkMapViewStoryOnMap => 'View on map';

  @override
  String get walkRecordInterval => 'Recording interval';

  @override
  String get walkRecordIntervalHint =>
      'Shorter intervals follow your path more closely but use more battery. A point is saved only after moving more than 10 m';

  @override
  String get walkRecordIntervalNormal => 'Normal';

  @override
  String get walkRecordIntervalNormalDetail =>
      'Every few minutes · pauses while you stay still. Uses the least battery';

  @override
  String walkRecordIntervalSeconds(int seconds) {
    return 'Every $seconds s';
  }

  @override
  String walkRecordIntervalMinutes(int minutes) {
    return 'Every $minutes min';
  }

  @override
  String walkRecordIntervalMinutesSeconds(int minutes, int seconds) {
    return 'Every $minutes min $seconds s';
  }

  @override
  String get walkRecordIntervalCustom => 'Set your own';

  @override
  String get walkRecordIntervalCustomDetail =>
      'Anywhere from 5 seconds to 10 minutes';

  @override
  String get walkRecordOff => 'Stop recording';

  @override
  String get walkRecordOffDetail =>
      'Tap \"Recording off\" on the map to turn it back on';

  @override
  String get walkRecordIntervalCustomField => 'Interval (seconds)';

  @override
  String get walkRecordIntervalCustomUnit => 's';

  @override
  String walkRecordIntervalCustomRange(int min, int max) {
    return 'Enter $min to $max seconds';
  }

  @override
  String get walkRecordIntervalShortDetail =>
      'Follows your path closely · uses a lot of battery';

  @override
  String get walkRecordIntervalLongDetail =>
      'Occasional points · uses a bit more battery';

  @override
  String walkMapRecordOnInterval(String interval) {
    return 'Recording location · $interval';
  }

  @override
  String walkSettingsLocationInterval(String interval) {
    return 'On · $interval';
  }

  @override
  String get walkMapRecordOn => 'Recording location';

  @override
  String get walkMapChipOff => 'Recording off';

  @override
  String get walkMapChipBlocked => 'Permission needed';

  @override
  String get walkMapChipBlockedTooltip =>
      'Recording off · location permission needed';

  @override
  String get walkMapStyle => 'Map type';

  @override
  String get walkMapFullscreen => 'Full screen';

  @override
  String get walkMapFullscreenExit => 'Exit full screen';

  @override
  String get walkMapStyleStandard => 'Standard';

  @override
  String get walkMapStyleStandardDetail =>
      'Roads, buildings and shops in detail';

  @override
  String get walkMapStyleSimple => 'Simple';

  @override
  String get walkMapStyleSimpleDetail =>
      'Muted colors so your route stands out';

  @override
  String get walkMapStyleTerrain => 'Terrain';

  @override
  String get walkMapStyleTerrainDetail => 'Contour lines and peak heights';

  @override
  String get walkMapStyleSatellite => 'Satellite';

  @override
  String get walkMapStyleSatelliteDetail => 'Satellite imagery';

  @override
  String get walkMapStyleDark => 'Dark';

  @override
  String get walkMapStyleDarkDetail => 'The standard map, dimmed';

  @override
  String get walkMapTimelineTitle => 'Timeline';

  @override
  String get walkMapTimelineEmpty => 'No stops yet';

  @override
  String get walkMapFrequentTitle => 'Frequent places';

  @override
  String get walkMapSpotRanking => 'Most-logged places';

  @override
  String walkMapSpotRankingDescription(String period) {
    return '$period · by number of entries';
  }

  @override
  String get walkMapSpotRankingEmpty =>
      'No entries with a place in this period';

  @override
  String walkMapSpotSummary(int count, String range) {
    return '$count entries · $range';
  }

  @override
  String walkMapSpotPin(String name, int count) {
    return '$name, $count entries';
  }

  @override
  String get walkMapSpotEntriesEmpty => 'No entries left at this place';

  @override
  String get walkMapUnnamedPlace => 'Unnamed place';

  @override
  String walkMapFrequentRank(int rank) {
    return 'Place #$rank';
  }

  @override
  String walkMapFrequentVisits(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count visits · $duration',
      one: '1 visit · $duration',
    );
    return '$_temp0';
  }

  @override
  String walkMapDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String walkMapDurationHours(int hours) {
    return '$hours h';
  }

  @override
  String walkMapDurationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get walkMapStoryPickerTitle => 'Choose a story';

  @override
  String get walkMapStoryPickerEmpty => 'No stories to choose';

  @override
  String get walkMapStoryOpen => 'Ongoing';

  @override
  String walkMapPinCount(int count) {
    return '$count entries';
  }

  @override
  String get walkMapPinPreviewOpen => 'View entry';

  @override
  String walkMapTimeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get walkMapNow => 'Now';

  @override
  String get walkMapStart => 'Start';

  @override
  String get walkMapEnd => 'End';

  @override
  String walkMapStopNumber(int number) {
    return 'Stop $number';
  }

  @override
  String walkMapMoveBetween(String from, String to) {
    return '$from → $to';
  }

  @override
  String walkMapMoveFrom(String from) {
    return 'From $from';
  }

  @override
  String walkMapMoveTo(String to) {
    return 'To $to';
  }

  @override
  String get walkMapMoveUnknown => 'Moved';

  @override
  String walkMapMoveDetail(String range, String distance, String duration) {
    return '$range · $distance · $duration';
  }

  @override
  String walkMapStayDetail(String range, String duration) {
    return '$range · $duration';
  }

  @override
  String get walkMapGap => 'No record';

  @override
  String get walkMapCurrentPlace => 'current location';

  @override
  String get walkMapEraseDay => 'Delete this day\'s location records';

  @override
  String walkMapEraseTitle(String date) {
    return 'Delete location records for $date?';
  }

  @override
  String get walkMapEraseBody =>
      'Deleted records can\'t be restored. Locations on your diary entries and photos stay.';

  @override
  String walkMapErased(String date) {
    return 'Deleted location records for $date';
  }

  @override
  String get walkMapEraseNone => 'No location records in that period';

  @override
  String get walkMapEraseFailed =>
      'Couldn\'t delete the location records. Try again later';

  @override
  String get walkMapSettingsErasePick => 'Delete by date';

  @override
  String get walkMapSettingsErasePickDescription =>
      'Deletes location records for the days you pick';

  @override
  String get walkWorkspaceTitle => 'Workspace';

  @override
  String get walkWorkspaceOutSection => 'Saved results';

  @override
  String get walkWorkspaceInboxSection => 'Attached files';

  @override
  String walkWorkspaceUsage(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0 · $size';
  }

  @override
  String get walkWorkspaceEmpty => 'No files yet';

  @override
  String get walkWorkspaceEmptyHint =>
      'Attach a file with 📎 in Ask, or save an answer as a file.';

  @override
  String get walkWorkspaceLoadFailed => 'Couldn\'t read the workspace';

  @override
  String get walkWorkspaceAttach => 'Attach to Ask';

  @override
  String get walkWorkspaceLongPressHint =>
      'Long-press a file to attach, share or delete it';

  @override
  String get walkWorkspaceShare => 'Share';

  @override
  String get walkWorkspaceDelete => 'Delete';

  @override
  String get walkWorkspaceDeleteTitle => 'Delete file';

  @override
  String walkWorkspaceDeleteBody(String name) {
    return 'Delete $name? This can\'t be undone.';
  }

  @override
  String get walkWorkspaceDeleteFailed => 'Couldn\'t delete';

  @override
  String get walkWorkspaceShareFailed => 'Couldn\'t share';

  @override
  String get walkWorkspaceFileMissing => 'This file was deleted';

  @override
  String get walkWorkspaceDeletedChip => 'Deleted';

  @override
  String get walkWorkspaceView => 'View';

  @override
  String get walkWorkspaceImageUnreadable =>
      'This photo can\'t be shown in the app';

  @override
  String get walkChatWriteTitleCreate => 'Create file';

  @override
  String get walkChatWriteTitleOverwrite => 'Overwrite file';

  @override
  String get walkChatWriteTitleEdit => 'Edit file';

  @override
  String get walkChatWriteTitleDelete => 'Delete file';

  @override
  String walkChatWriteIntentCreate(String assistant) {
    return '$assistant wants to create this file';
  }

  @override
  String walkChatWriteIntentOverwrite(String assistant) {
    return '$assistant wants to overwrite this file';
  }

  @override
  String walkChatWriteIntentEdit(String assistant) {
    return '$assistant wants to edit this file';
  }

  @override
  String walkChatWriteIntentDelete(String assistant) {
    return '$assistant wants to delete this file';
  }

  @override
  String walkChatWriteReplaces(int count) {
    return 'Replaces the current $count characters';
  }

  @override
  String get walkChatWriteContext => 'Where it changes';

  @override
  String get walkChatWriteOldText => 'Remove';

  @override
  String get walkChatWriteNewText => 'Insert';

  @override
  String walkChatWriteMoreLines(int count) {
    return '… $count more lines';
  }

  @override
  String get walkChatWriteDecline => 'Decline';

  @override
  String get walkChatWriteSave => 'Save';

  @override
  String get walkChatWriteEdit => 'Edit';

  @override
  String get walkChatWriteDelete => 'Delete';

  @override
  String walkChatWriteSaved(String name) {
    return 'Saved to $name';
  }

  @override
  String get walkChatWriteDeleted => 'Deleted';

  @override
  String get walkChatWriteOpen => 'Open';

  @override
  String get walkToolsTabWeather => 'Weather';

  @override
  String get walkToolsTabTransit => 'Transit';

  @override
  String get walkWeatherCurrentPlace => 'Current location';

  @override
  String get walkWeatherLastPlace => 'last location';

  @override
  String get walkWeatherConditionClear => 'Clear';

  @override
  String get walkWeatherConditionPartlyCloudy => 'Partly cloudy';

  @override
  String get walkWeatherConditionCloudy => 'Cloudy';

  @override
  String get walkWeatherConditionFog => 'Fog';

  @override
  String get walkWeatherConditionDrizzle => 'Drizzle';

  @override
  String get walkWeatherConditionRain => 'Rain';

  @override
  String get walkWeatherConditionShowers => 'Showers';

  @override
  String get walkWeatherConditionSnow => 'Snow';

  @override
  String get walkWeatherConditionThunderstorm => 'Thunderstorm';

  @override
  String get walkWeatherConditionUnknown => 'Unknown';

  @override
  String walkWeatherTomorrowTime(String time) {
    return 'tomorrow $time';
  }

  @override
  String walkWeatherRainLater(String time) {
    return 'Rain from around $time';
  }

  @override
  String walkWeatherSnowLater(String time) {
    return 'Snow from around $time';
  }

  @override
  String walkWeatherRainNowStops(String time) {
    return 'Raining now · stops around $time';
  }

  @override
  String walkWeatherSnowNowStops(String time) {
    return 'Snowing now · stops around $time';
  }

  @override
  String get walkWeatherRainNowLate => 'Raining now · stops after tonight';

  @override
  String get walkWeatherSnowNowLate => 'Snowing now · stops after tonight';

  @override
  String get walkWeatherNoRain => 'No rain expected today';

  @override
  String walkWeatherRainAmount(int probability, String amount) {
    return 'Up to $probability% · $amount mm';
  }

  @override
  String walkWeatherRainChance(int probability) {
    return 'Chance of rain up to $probability%';
  }

  @override
  String get walkWeatherNow => 'Now';

  @override
  String get walkWeatherToday => 'Today';

  @override
  String get walkWeatherTomorrow => 'Tomorrow';

  @override
  String walkWeatherFeelsLike(String temperature) {
    return 'Feels like $temperature';
  }

  @override
  String walkWeatherHighLow(String high, String low) {
    return 'High $high Low $low';
  }

  @override
  String get walkWeatherHourly => 'Hourly';

  @override
  String get walkWeatherDaily => 'Daily';

  @override
  String walkWeatherHumidity(int percent) {
    return 'Humidity $percent%';
  }

  @override
  String walkWeatherWind(String speed) {
    return 'Wind $speed m/s';
  }

  @override
  String walkWeatherSunrise(String time) {
    return 'Sunrise $time';
  }

  @override
  String walkWeatherSunset(String time) {
    return 'Sunset $time';
  }

  @override
  String walkWeatherUpdated(String time) {
    return 'Updated $time · Open-Meteo';
  }

  @override
  String walkWeatherMinutesAgo(int minutes) {
    return '$minutes min ago';
  }

  @override
  String walkWeatherHoursAgo(int hours) {
    return '$hours h ago';
  }

  @override
  String walkWeatherProblemStale(String reason, String age, String place) {
    return '$reason — showing the $place forecast from $age';
  }

  @override
  String walkWeatherProblemLastPlace(String reason, String place) {
    return '$reason — showing the forecast for your last location ($place)';
  }

  @override
  String walkWeatherProblemLastPlaceUnnamed(String reason) {
    return '$reason — showing the forecast for your last location';
  }

  @override
  String get walkWeatherReasonLocationOff => 'Location is off';

  @override
  String get walkWeatherReasonLocationDenied => 'No location permission';

  @override
  String get walkWeatherReasonLocationUnavailable =>
      'Couldn\'t get your location';

  @override
  String get walkWeatherReasonOffline => 'No internet connection';

  @override
  String get walkWeatherReasonServer => 'Weather service unavailable';

  @override
  String get walkWeatherEmptyLocationOff => 'Location is off';

  @override
  String get walkWeatherEmptyLocationDenied => 'Location permission needed';

  @override
  String get walkWeatherEmptyLocationDescription =>
      'Weather uses your current location';

  @override
  String get walkWeatherEmptyLocationUnavailable =>
      'Couldn\'t get your location';

  @override
  String get walkWeatherEmptyOffline => 'No internet connection';

  @override
  String get walkWeatherEmptyServer => 'Couldn\'t load the weather';

  @override
  String get walkWeatherGrantPermission => 'Allow';

  @override
  String get walkWeatherTurnOnLocation => 'Turn on location';

  @override
  String get walkDiaryComposerDraft => 'Write a draft';

  @override
  String get walkDiaryComposerPosted => 'Posted';

  @override
  String walkDiaryComposerPostedTo(String story) {
    return 'Posted to \'$story\'';
  }

  @override
  String get walkDiaryComposerStory => 'Story';

  @override
  String get walkChatUsageDiaryDraft => 'Diary draft';

  @override
  String get walkChatUsageChatSuggest => 'Suggested questions';

  @override
  String get walkChatSuggestCaption => 'Suggested from your recent questions';

  @override
  String get walkChatSuggestRefresh => 'Refresh suggestions';

  @override
  String get walkChatSuggestFailed => 'Couldn\'t make suggestions';

  @override
  String get walkDiaryDraftSettingsSection => 'Auto draft';

  @override
  String get walkDiaryLocationSettingsSection => 'Location';

  @override
  String get walkDiaryAutoLocation => 'Record location automatically';

  @override
  String get walkDiaryAutoLocationDescription =>
      'Adds your current location to new entries (only when location access is allowed). If a photo has its own location, that\'s used first. Locations stay on this device.';

  @override
  String get walkDiaryDraftSettingsStyle => 'Default style';

  @override
  String get walkDiaryDraftSettingsIncludePhotosDescription =>
      'Same as Show photos in the composer toolbar. While on, photos (up to 4) are sent to the AI when writing a draft.';

  @override
  String get walkDiaryDraftSettingsAutoTags => 'Add hashtags automatically';

  @override
  String get walkDiaryDraftSettingsAutoTagsDescription =>
      'Adds hashtags that fit the draft (up to 5), preferring tags you use often.';

  @override
  String get walkDiaryDraftIncludePhotos => 'Show photos';

  @override
  String get walkDiaryDraftStyleDiary => 'Diary';

  @override
  String get walkDiaryDraftStylePolite => 'Polite';

  @override
  String get walkDiaryDraftStyleSns => 'Social post';

  @override
  String get walkDiaryDraftStyleMemo => 'Notes';

  @override
  String get walkDiaryDraftStyleDiaryExample =>
      'Read a book at a cafe in Seongsu. The window seat was warm.';

  @override
  String get walkDiaryDraftStylePoliteExample =>
      'I read a book at a cafe in Seongsu. The window seat was warm.';

  @override
  String get walkDiaryDraftStyleSnsExample =>
      'Reading time at a Seongsu cafe ☕ window seat was the best';

  @override
  String get walkDiaryDraftStyleMemoExample =>
      'Seongsu cafe, reading. Window seat, warm.';

  @override
  String walkDiaryDraftStyleOption(String name, String example) {
    return '$name — $example';
  }

  @override
  String get walkDiaryDraftTitle => 'Write a draft';

  @override
  String get walkDiaryDraftStop => 'Stop';

  @override
  String get walkDiaryDraftNoKey => 'Add a key in Ask settings to use this.';

  @override
  String get walkDiaryDraftOpenSettings => 'Open settings';

  @override
  String get walkDiaryComposerDraftRewrite => 'Rewrite';

  @override
  String get walkDiaryComposerDraftNeedsInput =>
      'Write a line or turn on Show photos';

  @override
  String get walkDiaryComposerPhotosUnsupported =>
      'This model can\'t see photos';

  @override
  String walkDiaryDraftPhotosConfirm(int count, String vendor) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Up to $count photos',
      one: '1 photo',
    );
    return '$_temp0 will be sent to $vendor. While on, they are sent every time you write a draft.';
  }

  @override
  String walkDiaryDraftPhotosConfirmNoVendor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Up to $count photos',
      one: '1 photo',
    );
    return '$_temp0 will be sent to the AI. While on, they are sent every time you write a draft.';
  }

  @override
  String get walkDiaryDraftPhotosConfirmAccept => 'Turn on';

  @override
  String walkDiaryEditorUseTakenTime(String when) {
    return 'Use photo time ($when)';
  }

  @override
  String get walkDiaryDraftConsentTitle => 'Send to AI';

  @override
  String get walkDiaryComposerDraftApplied => 'Replaced with the draft';

  @override
  String get walkDiaryComposerDraftUndo => 'Undo';

  @override
  String walkDiaryDraftConsentNotice(String vendor) {
    return 'When writing a draft, the memo in the text box and the entry time, place name and tags are sent to $vendor. Photos are sent only when Show photos is on. Your key stays in this phone\'s secure storage.';
  }

  @override
  String get walkBackupSettingsTitle => 'Backup';

  @override
  String get walkBackupSettingsCreate => 'Create backup file';

  @override
  String get walkBackupSettingsRestore => 'Restore from backup';

  @override
  String get walkBackupSettingsUndo => 'Undo last restore';

  @override
  String walkBackupSettingsLastAt(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days ago',
      one: 'yesterday',
      zero: 'today',
    );
    return 'Last backup: $_temp0';
  }

  @override
  String get walkBackupSettingsNever => 'No backup yet';

  @override
  String get walkBackupSettingsStale => 'Outdated';

  @override
  String get walkBackupSettingsExcluded =>
      'API keys and the lock aren\'t included. Set them again after restoring.';

  @override
  String get walkBackupSettingsCloudNote =>
      'Photos, videos and attachments aren\'t part of Google\'s automatic backup. Keep a backup file.';

  @override
  String get walkBackupSettingsLocked =>
      'Unlock the diary to back up or restore';

  @override
  String get walkBackupAreaDiary => 'Diary';

  @override
  String get walkBackupAreaChat => 'Ask conversations';

  @override
  String get walkBackupAreaWiki => 'LLM wiki';

  @override
  String get walkBackupAreaAlarm => 'Alarms';

  @override
  String get walkBackupAreaSettings => 'App settings';

  @override
  String get walkBackupAreaLocation => 'Location history';

  @override
  String get walkBackupAreaSchedule => 'Schedule';

  @override
  String walkBackupCountDiary(int entries, int media) {
    final intl.NumberFormat entriesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String entriesString = entriesNumberFormat.format(entries);
    final intl.NumberFormat mediaNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String mediaString = mediaNumberFormat.format(media);

    return '$entriesString entries · $mediaString photos/videos';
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

    return '$conversationsString chats · $filesString files';
  }

  @override
  String walkBackupCountNotes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString notes',
      one: '1 note',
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
      other: '$countString alarms',
      one: '1 alarm',
    );
    return '$_temp0';
  }

  @override
  String walkBackupCountPoints(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return '$pointsString points';
  }

  @override
  String walkBackupCountSchedule(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString events',
      one: '$countString event',
    );
    return '$_temp0';
  }

  @override
  String walkBackupSizeSuffix(String counts, String size) {
    return '$counts ($size)';
  }

  @override
  String get walkBackupSheetTitle => 'Include';

  @override
  String get walkBackupSheetEncrypt => 'Lock with a password';

  @override
  String get walkBackupSheetUnencrypted => 'Anyone can open this file';

  @override
  String get walkBackupSheetLocationUnencrypted =>
      'Location history will be saved without encryption';

  @override
  String get walkBackupSheetPassword => 'Password';

  @override
  String get walkBackupSheetPasswordAgain => 'Enter again';

  @override
  String get walkBackupSheetPasswordHint => 'At least 8 characters';

  @override
  String get walkBackupSheetPasswordMismatch => 'Passwords don\'t match';

  @override
  String get walkBackupSheetForgetAck =>
      'If I forget the password, I can\'t restore';

  @override
  String get walkBackupSheetSave => 'Choose where to save';

  @override
  String walkBackupExported(String size) {
    return 'Backed up ($size)';
  }

  @override
  String get walkBackupPasswordTitle => 'Backup password';

  @override
  String get walkBackupPasswordOpen => 'Open';

  @override
  String get walkBackupPasswordShow => 'Show password';

  @override
  String get walkBackupPasswordHide => 'Hide password';

  @override
  String get walkBackupRestoreSheetTitle => 'Restore';

  @override
  String walkBackupRestoreSheetCreated(String date) {
    return 'Backup from $date';
  }

  @override
  String get walkBackupRestoreSheetReplaces => 'Replaces current data';

  @override
  String get walkBackupRestoreSheetNewer => 'Update the app to restore this';

  @override
  String get walkGiveBackupOlder => 'Old format — can\'t be restored';

  @override
  String get walkGivePeopleSection => 'People you’ve exchanged with';

  @override
  String get walkGiveContactsSection => 'Phone contacts';

  @override
  String get walkGiveFindInContacts => 'Find in contacts';

  @override
  String walkGiveAddName(String name) {
    return 'Add “$name”';
  }

  @override
  String walkGiveSamePersonAsk(String name, String josa) {
    return 'Is this the same person as $name, already saved?';
  }

  @override
  String get walkGiveSamePerson => 'Same person';

  @override
  String get walkGiveOtherPerson => 'Someone else';

  @override
  String get walkGiveTypeWedding => 'Wedding';

  @override
  String get walkGiveTypeFuneral => 'Funeral';

  @override
  String get walkGiveTypeBirthday => 'Birthday';

  @override
  String get walkGiveTypeFirstBirthday => 'First birthday';

  @override
  String get walkGiveTypeHoliday => 'Holiday';

  @override
  String get walkGiveTypeOther => 'Other';

  @override
  String walkGiveEventOf(String name, String type) {
    return '$name’s $type';
  }

  @override
  String walkGiveEventMine(String type) {
    return 'My $type';
  }

  @override
  String walkGiveEventInMonth(String month, String type) {
    return '$type, $month';
  }

  @override
  String walkGiveItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get walkGiveItem => 'Item (optional)';

  @override
  String walkGiveNewEventOn(String when) {
    return 'New event · $when';
  }

  @override
  String get walkGiveToday => 'today';

  @override
  String get walkGiveEventGone => 'This event was deleted';

  @override
  String get walkGiveEventSheetTitle => 'Which event?';

  @override
  String walkGiveBaseDate(String date) {
    return 'Date · $date';
  }

  @override
  String get walkGiveBaseDateHint =>
      'Finds an event around this date, or adds a new one';

  @override
  String get walkGiveNewEvent => 'Make a new event';

  @override
  String get walkGiveNewEventHint =>
      'Kept separate even if a similar event exists';

  @override
  String walkGiveTypeEvents(String type) {
    return '$type events';
  }

  @override
  String get walkGiveEventTitle => 'Event name';

  @override
  String walkGiveGivenTo(String name, String type) {
    return 'Given to $name ($type)';
  }

  @override
  String walkGiveReceivedFrom(String name, String type) {
    return 'Received from $name ($type)';
  }

  @override
  String walkGiveMoreEntries(int count) {
    return '+$count more';
  }

  @override
  String walkGiveSavedNotice(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saved $name · $count people so far',
      one: 'Saved $name · 1 person so far',
    );
    return '$_temp0';
  }

  @override
  String get walkGiveTypeNameHint => 'e.g. housewarming, hospital visit';

  @override
  String get walkGiveDiscardTitle => 'Discard this record?';

  @override
  String get walkGiveDiscardBody => 'What you entered won’t be saved.';

  @override
  String get walkGiveDiscard => 'Discard';

  @override
  String get walkBackupRestoreAction => 'Restore';

  @override
  String get walkBackupRestoreConfirmTitle => 'Restore?';

  @override
  String walkBackupRestoreConfirmBody(String date) {
    return 'Current data in the chosen areas will be replaced with the backup ($date). Current data is kept for now so you can undo.';
  }

  @override
  String get walkBackupUndoConfirmTitle => 'Undo the last restore?';

  @override
  String get walkBackupUndoConfirmBody =>
      'Areas changed by the last restore go back to how they were. You can do this only once.';

  @override
  String get walkBackupUndoConfirmAction => 'Undo';

  @override
  String get walkBackupResultTitle => 'Restore finished';

  @override
  String get walkBackupResultRestart => 'The app will restart.';

  @override
  String get walkBackupRestartAction => 'Restart';

  @override
  String get walkBackupNoticeAlarmSound =>
      'Alarm sounds missing from the backup were set to the default sound.';

  @override
  String get walkBackupNoticeAlarmResync =>
      'Couldn\'t reschedule alarms. Open the alarm screen to try again.';

  @override
  String get walkBackupNoticeScheduleResync =>
      'Couldn\'t reschedule event reminders. Open the schedule screen to try again.';

  @override
  String get walkBackupNoticeAlarmPermission => 'Turn on alarm permissions.';

  @override
  String get walkBackupNoticeLocationOff =>
      'Location recording is off. Turn it on in map settings.';

  @override
  String get walkBackupNoticeLocationRetention =>
      'Location history older than the retention period is removed at the next cleanup.';

  @override
  String get walkBackupNoticeApiKey => 'Enter your Ask API key again.';

  @override
  String get walkBackupNoticeTransitKey =>
      'Enter your transit directions (ODsay) key again.';

  @override
  String get walkBackupRecoveryTitle => 'Please restart the app';

  @override
  String get walkBackupRecoveryBody =>
      'The restore didn\'t finish. Restarting returns your data to how it was before.';

  @override
  String get walkBackupStepExporting => 'Creating backup file…';

  @override
  String get walkBackupStepSaving => 'Saving…';

  @override
  String get walkBackupStepInspecting => 'Checking backup file…';

  @override
  String get walkBackupStepRestoring => 'Restoring…';

  @override
  String get walkBackupStepUndoing => 'Undoing…';

  @override
  String get walkBackupFailNotBackup => 'This isn\'t a backup file';

  @override
  String get walkBackupFailNewer =>
      'This backup is from a newer app version. Please update the app';

  @override
  String get walkBackupFailPassword => 'Wrong password or damaged file';

  @override
  String get walkBackupFailIntegrity => 'The backup file is damaged';

  @override
  String get walkBackupFailNoSpace => 'Not enough storage';

  @override
  String get walkBackupFailCancelled => 'Cancelled';

  @override
  String get walkBackupFailIo => 'Couldn\'t complete the backup task';

  @override
  String get walkTransitSettingsTitle => 'Directions settings';

  @override
  String get walkTransitKeyTitle => 'ODsay key';

  @override
  String get walkTransitKeyEmpty => 'No key yet';

  @override
  String get walkTransitKeyStatusConnected => 'Connected';

  @override
  String get walkTransitKeyStatusUnverified => 'Not verified';

  @override
  String get walkTransitKeyInputHint => 'Paste your key';

  @override
  String get walkTransitKeySave => 'Save';

  @override
  String get walkTransitKeyDelete => 'Delete key';

  @override
  String get walkTransitKeyDeleteTitle => 'Delete the directions key?';

  @override
  String get walkTransitKeyDeleteBody =>
      'The saved key is removed from this device. You\'ll need to enter a key again to use directions.';

  @override
  String get walkTransitKeySaved => 'Directions key connected';

  @override
  String get walkTransitKeySavedUnverified => 'Saved without verifying';

  @override
  String get walkTransitKeySaveFailed => 'Couldn\'t save the key';

  @override
  String get walkTransitKeyDeleted => 'Key deleted';

  @override
  String get walkTransitKeyDeleteFailed => 'Couldn\'t delete the key';

  @override
  String get walkTransitKeyUnverifiedTitle => 'Couldn\'t verify the key';

  @override
  String get walkTransitKeyUnverifiedBody => 'Save it anyway?';

  @override
  String get walkTransitKeyUnverifiedConfirm => 'Save anyway';

  @override
  String get walkTransitFailureCause => 'Cause';

  @override
  String get walkTransitKeyNetworkFailed => 'Couldn\'t reach ODsay';

  @override
  String get walkTransitKeyRejectedHint =>
      'Check this key\'s platform and registered value in the ODsay console (lab.odsay.com). An Android key works only with package name com.karma.walk, a server key only from its registered IP, and a web key only from its registered URI.';

  @override
  String walkTransitKeyUnverifiedBodyWithCause(String cause) {
    return 'Cause: $cause\n\nSave it anyway?';
  }

  @override
  String get walkTransitUnexpected => 'Something unexpected went wrong';

  @override
  String get walkTransitKeyGuide =>
      'Get a key at lab.odsay.com. Register the platform as Android and the package name as com.karma.walk.';

  @override
  String get walkTransitFrom => 'From';

  @override
  String get walkTransitTo => 'To';

  @override
  String get walkTransitSwap => 'Swap start and destination';

  @override
  String get walkTransitPickHint => 'Tap to choose';

  @override
  String get walkTransitLocating => 'Finding your location…';

  @override
  String get walkTransitLocationFailed =>
      'Couldn\'t find your location · Tap to choose';

  @override
  String get walkTransitCurrentLocation => 'Current location';

  @override
  String get walkTransitHome => 'Home';

  @override
  String get walkTransitWork => 'Work';

  @override
  String get walkTransitMyPlaces => 'My places';

  @override
  String get walkTransitFrequent => 'Frequent places';

  @override
  String get walkTransitRecent => 'Recent';

  @override
  String get walkTransitPlaceFallback => 'Chosen place';

  @override
  String get walkTransitIdle => 'Choose a destination';

  @override
  String get walkTransitIdleFrom => 'Choose a starting point';

  @override
  String get walkTransitIdleBody =>
      'Routes appear as soon as both places are set';

  @override
  String walkTransitFetchedAgo(int minutes) {
    return 'Results from $minutes min ago';
  }

  @override
  String get walkTransitFetchedJustNow => 'Just updated';

  @override
  String get walkTransitRefresh => 'Refresh';

  @override
  String get walkTransitNote => 'Transfer and wait times may not be included';

  @override
  String walkTransitTotal(int minutes) {
    return '$minutes min';
  }

  @override
  String walkTransitTotalHours(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String walkTransitTotalHoursOnly(int hours) {
    return '$hours h';
  }

  @override
  String walkTransitTransfers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transfers',
      one: '1 transfer',
    );
    return '$_temp0';
  }

  @override
  String walkTransitWalk(int minutes) {
    return 'Walk $minutes min';
  }

  @override
  String walkTransitFare(String fare) {
    return '₩$fare';
  }

  @override
  String get walkTransitMissingKey => 'A directions key is needed';

  @override
  String get walkTransitMissingKeyBody =>
      'Add an ODsay key to see transit routes';

  @override
  String get walkTransitOpenKeySettings => 'Key settings';

  @override
  String get walkTransitKeyRejected => 'ODsay didn\'t accept the key';

  @override
  String get walkTransitQuota => 'Today\'s free quota is used up';

  @override
  String get walkTransitQuotaBody => 'You can search again tomorrow';

  @override
  String get walkTransitNetwork => 'Check your internet connection';

  @override
  String get walkTransitNoRoute => 'No transit route found';

  @override
  String get walkTransitTooClose => 'It\'s within walking distance';

  @override
  String get walkTransitTooCloseBody =>
      'The places are too close for a transit route';

  @override
  String get walkTransitServer => 'Couldn\'t find routes';

  @override
  String get walkTransitMenuKeySettings => 'Directions key settings';

  @override
  String get walkTransitSearchHint => 'Search stations, stops, addresses';

  @override
  String get walkTransitSetHome => 'Set home';

  @override
  String get walkTransitSetWork => 'Set work';

  @override
  String get walkTransitSaveHint => 'Long-press to save the current choice';

  @override
  String get walkTransitSavedHome => 'Saved as home';

  @override
  String get walkTransitSavedWork => 'Saved as work';

  @override
  String get walkTransitSaveNothing => 'Choose a place first';

  @override
  String get walkTransitSaveFailed => 'Couldn\'t save';

  @override
  String get walkTransitResults => 'Results';

  @override
  String walkTransitFindAddress(String query) {
    return 'Search address: \"$query\"';
  }

  @override
  String get walkTransitLocateFailed => 'Couldn\'t find your location';

  @override
  String get walkTransitDetailTitle => 'Route details';

  @override
  String walkTransitLegWalk(int minutes, int meters) {
    return 'Walk $minutes min ($meters m)';
  }

  @override
  String walkTransitLegTransferWalk(int minutes) {
    return 'Transfer walk $minutes min';
  }

  @override
  String walkTransitLegStops(String start, String end) {
    return '$start → $end';
  }

  @override
  String walkTransitLegSubwayInfo(int count, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stations',
      one: '1 station',
    );
    return '$_temp0 · $minutes min';
  }

  @override
  String walkTransitLegWay(String way) {
    return 'toward $way';
  }

  @override
  String walkTransitLegBusInfo(int count, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops',
      one: '1 stop',
    );
    return '$_temp0 · $minutes min';
  }

  @override
  String get walkChatUsageStoryClassify => 'Story pick';

  @override
  String get walkDiaryStoryAiTitle => 'Post to this story?';

  @override
  String get walkDiaryStoryAiNewLabel => 'New story';

  @override
  String get walkDiaryStoryAiNewHint => 'Story name';

  @override
  String get walkDiaryStoryAiAccept => 'Post here';

  @override
  String get walkDiaryStoryAiCreateAccept => 'Create and post';

  @override
  String get walkDiaryStoryAiOther => 'Pick another story';

  @override
  String get walkDiaryStoryAiConsentTitle => 'Let AI pick the story';

  @override
  String walkDiaryStoryAiConsentNotice(String vendor) {
    return 'When you post, the text, time, place name and tags, plus your ongoing story names and the start of a few recent entries in each, are sent to $vendor to pick a matching story. You can turn this off in Diary settings.';
  }

  @override
  String get walkDiaryStoryAiConsentAccept => 'Turn on';

  @override
  String get walkDiaryStoryAiConsentDecline => 'Not now';

  @override
  String get walkDiaryStoryAiSetting => 'Let AI pick the story';

  @override
  String get walkDiaryStoryAiSettingDescription =>
      'Suggests a matching story, or a new one, when you post. Uses the key connected in Ask.';

  @override
  String walkDiaryStoryBundled(int count, String title) {
    return 'Grouped $count entries into the story \'$title\'';
  }

  @override
  String get walkDiaryStoryAutoBadge => 'Auto';

  @override
  String get walkChatToolGenerateImage => 'Drawing a picture';

  @override
  String get walkChatToolMadeImage => 'Picture made';

  @override
  String get walkChatToolFillForm => 'Filling in the form';

  @override
  String get walkChatToolFilledForm => 'Form filled';

  @override
  String walkChatEventFormOpen(String title, String when) {
    return 'Open event form — $title · $when';
  }

  @override
  String walkChatEventFormSaved(String title, String when) {
    return 'Saved — $title · $when';
  }

  @override
  String walkChatDiaryFormOpen(String first) {
    return 'Open diary entry — $first';
  }

  @override
  String walkChatDiaryFormSaved(String first) {
    return 'Posted — $first';
  }

  @override
  String get walkDiaryAiFillHint =>
      'e.g. Rode bikes by the river with a friend today';

  @override
  String get walkChatEventSaved => 'Saved to your schedule';

  @override
  String get walkChatToolImageFailed => 'Couldn\'t make the picture';

  @override
  String get walkChatUsageImageGenerate => 'Picture';

  @override
  String get walkChatToolSearchChats => 'Searching past chats';

  @override
  String walkChatToolFoundChats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count past chats',
      one: '1 past chat',
    );
    return '$_temp0';
  }

  @override
  String get walkChatUsageAutoMemory => 'Auto memory';

  @override
  String get walkChatAutoMemory => 'Remember chats automatically';

  @override
  String get walkChatAutoMemoryNote =>
      'When you leave a chat (new chat, another chat, switching tabs, closing the app), lasting details from it (facts about you, preferences, ongoing work, decisions) are saved to the wiki, and later chats can search past chats. The chat text is sent to the connected vendor\'s low-cost model to do this.';

  @override
  String get walkChatAutoMemoryFailed => 'Couldn\'t change the setting';

  @override
  String get walkChatWikiAutoBadge => 'Auto';

  @override
  String get walkChatToneTitle => 'Tone';

  @override
  String get walkChatToneStandard => 'Default';

  @override
  String get walkChatToneWarm => 'Warm and polite';

  @override
  String get walkChatToneCasual => 'Casual, like a friend';

  @override
  String get walkChatToneTerse => 'Short and dry';

  @override
  String get walkChatToneCustom => 'Custom';

  @override
  String get walkChatToneCustomTitle => 'Custom tone';

  @override
  String get walkChatToneCustomHint => 'e.g. Polite, with a few emoji';

  @override
  String get walkChatToneSheetHint => 'Applies from your next question';

  @override
  String get walkChatImageGenTitle => 'Make pictures';

  @override
  String get walkChatImageGenHint =>
      'When connected to OpenAI, makes a picture on request and adds it to the answer. Each picture is billed';

  @override
  String get walkChatAnswerSection => 'Answers';

  @override
  String get walkChatImageMissing => 'Picture not found';

  @override
  String get walkChatCopyText => 'Copy text';

  @override
  String get walkChatCopied => 'Copied';

  @override
  String get walkScheduleAllDay => 'All day';

  @override
  String get walkScheduleTomorrow => 'Tomorrow';

  @override
  String walkScheduleDayOf(int index, int total) {
    return '(day $index/$total)';
  }

  @override
  String walkScheduleEveryDay(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Every $n days',
      one: 'Every day',
    );
    return '$_temp0';
  }

  @override
  String walkScheduleEveryWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Every $n weeks',
      one: 'Every week',
    );
    return '$_temp0';
  }

  @override
  String walkScheduleEveryMonth(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Every $n months',
      one: 'Every month',
    );
    return '$_temp0';
  }

  @override
  String walkScheduleEveryYear(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Every $n years',
      one: 'Every year',
    );
    return '$_temp0';
  }

  @override
  String get walkScheduleWeekdaySeparator => ', ';

  @override
  String walkScheduleOnWeekdays(String days) {
    return 'on $days';
  }

  @override
  String walkScheduleOnMonthDay(int day) {
    return 'on day $day';
  }

  @override
  String walkScheduleOnNthWeekday(String nth, String weekday) {
    String _temp0 = intl.Intl.selectLogic(nth, {
      '1': '1st',
      '2': '2nd',
      '3': '3rd',
      'other': '${nth}th',
    });
    return 'on the $_temp0 $weekday';
  }

  @override
  String walkScheduleOnLastWeekday(String weekday) {
    return 'on the last $weekday';
  }

  @override
  String get walkScheduleOnLastDay => 'on the last day';

  @override
  String walkScheduleUntil(String date) {
    return 'until $date';
  }

  @override
  String walkScheduleCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n times',
      one: '1 time',
    );
    return '$_temp0';
  }

  @override
  String get walkScheduleReminderAtStart => 'At start time';

  @override
  String get walkScheduleReminderSameDay => 'On the day';

  @override
  String walkScheduleReminderMinutesBefore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n minutes before',
      one: '1 minute before',
    );
    return '$_temp0';
  }

  @override
  String walkScheduleReminderHoursBefore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hours before',
      one: '1 hour before',
    );
    return '$_temp0';
  }

  @override
  String walkScheduleReminderDaysBefore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days before',
      one: '1 day before',
    );
    return '$_temp0';
  }

  @override
  String walkScheduleReminderWeeksBefore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n weeks before',
      one: '1 week before',
    );
    return '$_temp0';
  }

  @override
  String get walkScheduleViewMonth => 'Month';

  @override
  String get walkScheduleViewWeek => 'Week';

  @override
  String get walkScheduleViewDay => 'Day';

  @override
  String get walkScheduleViewList => 'List';

  @override
  String get walkScheduleToday => 'Today';

  @override
  String get walkSchedulePrevious => 'Previous';

  @override
  String get walkScheduleNext => 'Next';

  @override
  String get walkScheduleEmptyFirst =>
      'Add your plans and get reminded on time';

  @override
  String get walkScheduleEmptyDay => 'Nothing planned for this day';

  @override
  String get walkScheduleEmptyUpcoming => 'Nothing coming up';

  @override
  String walkScheduleShowEarlier(String month) {
    return 'Show $month';
  }

  @override
  String get walkScheduleListRange => 'Showing the next 12 months';

  @override
  String get walkScheduleLoadFailed => 'Couldn\'t load your schedule';

  @override
  String walkScheduleDayCell(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$date, $count events',
      one: '$date, 1 event',
      zero: '$date, no events',
    );
    return '$_temp0';
  }

  @override
  String walkScheduleMore(int count) {
    return '+$count';
  }

  @override
  String get walkScheduleRepeats => 'Repeats';

  @override
  String get walkScheduleDefaultCategory => 'My events';

  @override
  String get walkScheduleNewEvent => 'New event';

  @override
  String get walkScheduleNewAllDayEvent => 'New all-day event';

  @override
  String get walkScheduleEditEvent => 'Edit event';

  @override
  String get walkScheduleEdit => 'Edit';

  @override
  String get walkScheduleDuplicate => 'Duplicate';

  @override
  String get walkScheduleDelete => 'Delete';

  @override
  String get walkScheduleClose => 'Close';

  @override
  String get walkScheduleTitle => 'Title';

  @override
  String get walkScheduleUntitled => '(No title)';

  @override
  String get walkScheduleStart => 'Start';

  @override
  String get walkScheduleEnd => 'End';

  @override
  String get walkScheduleEndBeforeStart => 'The end is before the start';

  @override
  String walkScheduleOverlap(String title, int others) {
    String _temp0 = intl.Intl.pluralLogic(
      others,
      locale: localeName,
      other: 'Overlaps with $title and $others more',
      one: 'Overlaps with $title and 1 more',
      zero: 'Overlaps with $title',
    );
    return '$_temp0';
  }

  @override
  String get walkScheduleCategory => 'Category';

  @override
  String get walkSchedulePlace => 'Place';

  @override
  String get walkScheduleFindPlace => 'Find a place';

  @override
  String get walkScheduleNote => 'Notes';

  @override
  String get walkScheduleReminder => 'Reminders';

  @override
  String get walkScheduleWhen => 'Date and time';

  @override
  String get walkScheduleDiscardTitle => 'Discard changes?';

  @override
  String get walkScheduleDiscardContent => 'Your changes won\'t be saved.';

  @override
  String get walkScheduleDiscardConfirm => 'Discard';

  @override
  String get walkScheduleSaveFailed => 'Couldn\'t save the event';

  @override
  String get walkScheduleGone => 'This event was deleted';

  @override
  String get walkScheduleRuleUnreadable =>
      'Couldn\'t read the repeat rule, so only the first event is shown';

  @override
  String get walkScheduleDeleteTitle => 'Delete this event?';

  @override
  String get walkScheduleDeleteContent =>
      'It moves to the trash and is deleted for good after 30 days.';

  @override
  String get walkScheduleDeleteSeriesContent =>
      'All repeats of this event move to the trash and are deleted for good after 30 days.';

  @override
  String get walkScheduleTrashed => 'Event moved to the trash';

  @override
  String get walkScheduleTrashFailed =>
      'Couldn\'t move to the trash. Please try again';

  @override
  String get walkScheduleUndo => 'Undo';

  @override
  String get walkScheduleRestoreFailed => 'Couldn\'t undo';

  @override
  String get walkScheduleEmptyFirstHint => 'Tap ＋ to add your first event';

  @override
  String get walkScheduleLongPressHint =>
      'Long-press an event to edit, duplicate or delete it';

  @override
  String get walkScheduleGridHint =>
      'Long-press an empty time to add an event, or an event to edit, duplicate or delete it';

  @override
  String get walkScheduleRepeatNone => 'Never';

  @override
  String get walkScheduleRepeatCustom => 'Custom';

  @override
  String get walkScheduleRepeatInterval => 'Interval';

  @override
  String get walkScheduleRepeatIntervalRange => 'Enter a number from 1 to 99';

  @override
  String get walkScheduleRepeatUnitDay => 'Days';

  @override
  String get walkScheduleRepeatUnitWeek => 'Weeks';

  @override
  String get walkScheduleRepeatUnitMonth => 'Months';

  @override
  String get walkScheduleRepeatUnitYear => 'Years';

  @override
  String get walkScheduleRepeatWeekdays => 'Days of the week';

  @override
  String get walkScheduleRepeatMonthDay => 'Day of the month';

  @override
  String get walkScheduleRepeatEnds => 'Ends';

  @override
  String get walkScheduleRepeatEndNever => 'Never';

  @override
  String get walkScheduleRepeatEndUntil => 'On a date';

  @override
  String get walkScheduleRepeatEndCount => 'After a number of times';

  @override
  String get walkScheduleRepeatCountRange => 'Enter a number from 1 to 999';

  @override
  String get walkScheduleRepeatLastDay => 'Last date';

  @override
  String get walkScheduleRepeatUntilBeforeStart =>
      'The repeat ends before the first event';

  @override
  String get walkScheduleRepeatDone => 'Done';

  @override
  String walkScheduleRepeatMovedStart(String date) {
    return 'To match the repeat, it will be saved on $date';
  }

  @override
  String walkScheduleRepeatMovedFollowing(String date) {
    return 'With “This and following events”, it starts on $date';
  }

  @override
  String walkScheduleAllBecomes(String date, String rule) {
    return 'The whole series changes: $rule, starting $date.';
  }

  @override
  String walkScheduleAllSingle(String date) {
    return 'Only $date remains.';
  }

  @override
  String walkScheduleViewedGone(String date) {
    return 'It no longer takes place on $date, the day you were viewing.';
  }

  @override
  String walkScheduleViewedStays(String date) {
    return 'It still takes place on $date, the day you were viewing.';
  }

  @override
  String get walkScheduleRepeatShifted =>
      'The repeat follows the new date. It stays the same if you change only this event';

  @override
  String get walkScheduleRepeatOverridden =>
      'This event was changed on its own, so its repeat can\'t be changed here';

  @override
  String get walkScheduleRepeatUnreadable => 'Unreadable repeat';

  @override
  String get walkScheduleRepeatUnreadableLocked =>
      'The repeat rule couldn\'t be read, so the date, time and repeat can\'t be changed. Other changes are saved to all repeats';

  @override
  String get walkScheduleRepeatAllOnly =>
      'Your changes will be saved to all repeats';

  @override
  String get walkScheduleScopeEditTitle => 'Which events should change?';

  @override
  String get walkScheduleScopeDeleteTitle => 'Which events should be deleted?';

  @override
  String get walkScheduleScopeThis => 'This event only';

  @override
  String get walkScheduleScopeFollowing => 'This and following events';

  @override
  String get walkScheduleScopeAll => 'All events';

  @override
  String get walkScheduleDropTitle => 'Save these changes?';

  @override
  String walkScheduleDropOverrides(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days changed on their own',
      one: '1 day changed on its own',
    );
    return '$_temp0';
  }

  @override
  String walkScheduleDropCancelled(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n deleted days',
      one: '1 deleted day',
    );
    return '$_temp0';
  }

  @override
  String walkScheduleDropContent(String items) {
    return 'You will lose: $items.';
  }

  @override
  String get walkScheduleChangedMeanwhile =>
      'This event changed in the meantime. Please check and save again';

  @override
  String get walkScheduleChangedMeanwhileDelete =>
      'This event changed in the meantime, so it wasn\'t deleted';

  @override
  String get walkScheduleEdited => 'Event updated';

  @override
  String get walkScheduleEditedAll => 'Saved to all repeats';

  @override
  String get walkScheduleDeleted => 'Event deleted';

  @override
  String get walkScheduleDeleteFailed =>
      'Couldn\'t delete the event. Please try again';

  @override
  String get walkScheduleUndoConflict =>
      'This event changed in the meantime, so it wasn\'t undone';

  @override
  String get walkScheduleSettingsTitle => 'Schedule settings';

  @override
  String get walkScheduleWeekStart => 'Week starts on';

  @override
  String get walkScheduleWeekStartHint =>
      'Applies only to the schedule calendar';

  @override
  String get walkScheduleDefaultReminders => 'Default reminders';

  @override
  String get walkScheduleDefaultRemindersHint => 'Added to new events';

  @override
  String get walkScheduleTimedEvents => 'Timed events';

  @override
  String get walkScheduleAllDayEvents => 'All-day events';

  @override
  String get walkScheduleAllDayReminderTime => 'All-day reminder time';

  @override
  String get walkScheduleReminderNone => 'None';

  @override
  String get walkScheduleNotificationDescription => 'Shows event reminders';

  @override
  String get walkScheduleExactAlarmDescription =>
      'Event reminders arrive on time';

  @override
  String get walkScheduleSettingsSaveFailed => 'Couldn\'t save the setting';

  @override
  String get walkScheduleCategories => 'Manage categories';

  @override
  String get walkScheduleCategoryNew => 'New category';

  @override
  String get walkScheduleCategoryEdit => 'Edit category';

  @override
  String get walkScheduleCategoryName => 'Name';

  @override
  String get walkScheduleCategoryColor => 'Color';

  @override
  String walkScheduleColorName(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'blue': 'Blue',
      'red': 'Red',
      'green': 'Green',
      'orange': 'Orange',
      'purple': 'Purple',
      'cyan': 'Cyan',
      'pink': 'Pink',
      'other': 'Olive',
    });
    return '$_temp0';
  }

  @override
  String get walkScheduleCategorySave => 'Save';

  @override
  String get walkScheduleCategoryHint =>
      'Events in a hidden category stay out of sight, but their reminders still arrive. Long-press a category to edit or delete it';

  @override
  String get walkScheduleCategoryDeleteTitle => 'Delete this category?';

  @override
  String walkScheduleCategoryDeleteContent(String target) {
    return 'Its events move to “$target”.';
  }

  @override
  String get walkScheduleCategoryDeleted => 'Category deleted';

  @override
  String get walkScheduleCategoryDeleteFailed =>
      'Couldn\'t delete the category. Please try again';

  @override
  String get walkScheduleCategorySaveFailed =>
      'Couldn\'t save the category. Please try again';

  @override
  String get walkScheduleCategoriesLoadFailed => 'Couldn\'t load categories';

  @override
  String get walkScheduleTrash => 'Trash';

  @override
  String get walkScheduleTrashEmpty => 'The trash is empty';

  @override
  String walkScheduleTrashDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get walkScheduleTrashDueToday => 'Will be deleted today';

  @override
  String get walkScheduleTrashHint =>
      'Tap an event to restore it or delete it forever. Events are deleted after 30 days.';

  @override
  String get walkScheduleTrashRestore => 'Restore';

  @override
  String get walkScheduleTrashPurge => 'Delete forever';

  @override
  String get walkScheduleTrashPurgeTitle => 'Delete forever?';

  @override
  String get walkScheduleTrashPurgeContent => 'This can\'t be undone.';

  @override
  String get walkScheduleTrashPurgeSeriesContent =>
      'The whole repeating series is deleted. This can\'t be undone.';

  @override
  String get walkScheduleTrashRestored => 'Event restored';

  @override
  String get walkScheduleTrashPurged => 'Event deleted forever';

  @override
  String get walkScheduleTrashRestoreFailed =>
      'Couldn\'t restore. Please try again';

  @override
  String get walkScheduleTrashPurgeFailed =>
      'Couldn\'t delete. Please try again';

  @override
  String get walkScheduleReminderAdd => 'Add reminder';

  @override
  String walkScheduleReminderMax(int n) {
    return 'Up to $n reminders';
  }

  @override
  String walkScheduleReminderRemove(String label) {
    return 'Remove reminder: $label';
  }

  @override
  String get walkScheduleReminderCustom => 'Custom';

  @override
  String get walkScheduleReminderAmount => 'How long before';

  @override
  String get walkScheduleReminderUnitMinute => 'Min';

  @override
  String get walkScheduleReminderUnitHour => 'Hours';

  @override
  String get walkScheduleReminderUnitDay => 'Days';

  @override
  String walkScheduleReminderTooFar(int days) {
    return 'Up to $days days before';
  }

  @override
  String get walkScheduleReminderDuplicate => 'This reminder is already set';

  @override
  String get walkScheduleReminderAddConfirm => 'Add';

  @override
  String get walkScheduleRemindersFailed => 'Couldn\'t set reminders';

  @override
  String get walkScheduleNotificationBlocked =>
      'Notifications are off, so event reminders can\'t be shown';

  @override
  String get walkScheduleSearch => 'Search events';

  @override
  String get walkScheduleSearchHint => 'Search title, note or place';

  @override
  String get walkScheduleSearchPrompt => 'Type something to search for';

  @override
  String get walkScheduleSearchNoResults => 'No matching events';

  @override
  String walkScheduleHiddenCategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hidden categories',
      one: '1 hidden category',
    );
    return '$_temp0';
  }

  @override
  String get walkScheduleHiddenCategoriesShow => 'See categories';

  @override
  String get walkScheduleCategoryHidden => 'Hidden';

  @override
  String get walkScheduleSavedHidden =>
      'Saved to a hidden category. It won\'t appear in your schedule';

  @override
  String get walkScheduleCategoryDeleteHidden =>
      'That category is hidden right now, so they won\'t appear in your schedule. Reminders still arrive.';

  @override
  String get walkScheduleViewTodo => 'To-do';

  @override
  String get walkTodoAddTitle => 'Add to-do';

  @override
  String walkScheduleDayTodos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count to-dos',
      one: '1 to-do',
    );
    return '$_temp0';
  }

  @override
  String get walkTodoGroupOverdue => 'Overdue';

  @override
  String get walkTodoGroupToday => 'Today';

  @override
  String get walkTodoGroupUpcoming => 'Upcoming';

  @override
  String get walkTodoGroupSomeday => 'No date';

  @override
  String walkTodoGroupDone(int count) {
    return 'Done $count';
  }

  @override
  String get walkTodoClearDone => 'Clear done';

  @override
  String walkTodoClearDoneTitle(int count) {
    return 'Delete $count completed to-dos?';
  }

  @override
  String get walkTodoClearDoneBody => 'This can\'t be undone.';

  @override
  String get walkTodoEmpty => 'Jot down what you need to do';

  @override
  String get walkTodoInputHint => 'Type a quick to-do';

  @override
  String get walkTodoSend => 'Add';

  @override
  String get walkTodoAiWorking => 'Sorting…';

  @override
  String get walkTodoAiFailed =>
      'Couldn\'t sort with AI, so it was added as typed';

  @override
  String get walkTodoDeleted => 'To-do deleted';

  @override
  String get walkTodoUndo => 'Undo';

  @override
  String walkTodoAdded(int count) {
    return 'Added $count to-dos';
  }

  @override
  String get walkTodoSaveFailed => 'Couldn\'t save the to-do';

  @override
  String get walkTodoLoadFailed => 'Couldn\'t load to-dos';

  @override
  String get walkTodoConfirmTitle => 'Review to-dos';

  @override
  String walkTodoConfirmAdd(int count) {
    return 'Add $count';
  }

  @override
  String get walkTodoDueNone => 'No due date';

  @override
  String get walkTodoDueClear => 'Clear due date';

  @override
  String get walkTodoDueLabel => 'Due';

  @override
  String get walkTodoEditTitle => 'Edit to-do';

  @override
  String get walkTodoTitleLabel => 'Title';

  @override
  String get walkTodoNoteLabel => 'Note';

  @override
  String get walkTodoDone => 'Done';

  @override
  String get walkChatUsageTodoParse => 'To-do sorting';

  @override
  String get walkAiFillHint => 'Fill with AI — describe it briefly';

  @override
  String get walkAiFillSend => 'Fill with AI';

  @override
  String get walkAiFillWorking => 'AI is filling in…';

  @override
  String get walkAiFillConsentTitle => 'Fill with AI';

  @override
  String get walkAiFillConsentAccept => 'Turn on';

  @override
  String get walkAiFillConsentDecline => 'Not now';

  @override
  String get walkAiFillSettingTitle => 'Fill with AI';

  @override
  String get walkAiFillSettingHint =>
      'On forms like events, write a short line and your connected AI fills in the fields. You still tap save';

  @override
  String get walkChatUsageAiFill => 'Fill with AI';

  @override
  String get walkScheduleAiFillHint => 'e.g. Dinner in Gangnam tomorrow at 7pm';

  @override
  String walkAiFillConsentNotice(String vendor) {
    return 'When you fill, what you wrote and today\'s date are sent to $vendor to fill in the form. You still tap save. You can turn this off in Ask settings.';
  }

  @override
  String walkChatTodoFormOpen(int count) {
    return 'Review $count to-dos';
  }

  @override
  String walkChatTodoFormSaved(int count) {
    return 'Added — $count to-dos';
  }

  @override
  String get walkShellTabFeed => 'Feed';

  @override
  String get walkFunFeedNotConfigured => 'No feed server is set up';

  @override
  String get walkFunFeedNotConfiguredHint =>
      'Put the URL and key in config/feed.json and build with --dart-define-from-file=config/feed.json';

  @override
  String get walkFunFeedUnreachable => 'Is Supabase running on your Mac?';

  @override
  String get walkFunFeedUnreachableHint => 'Couldn\'t reach the feed server';

  @override
  String walkFunFeedServerError(int status) {
    return 'Couldn\'t load the feed ($status)';
  }

  @override
  String get walkFunFeedEmpty => 'No new posts';

  @override
  String get walkFunFeedEmptyHint => 'New posts will show up here';

  @override
  String get walkFunFeedBookmarks => 'Bookmarks';

  @override
  String get walkFunFeedLike => 'Like';

  @override
  String get walkFunFeedBookmark => 'Bookmark';

  @override
  String get walkFunFeedOpenOriginal => 'Open original';

  @override
  String get walkFunFeedBestComments => 'Top comments';

  @override
  String walkFunFeedReplies(int count) {
    return '$count replies';
  }

  @override
  String get walkFunFeedLikeFailed => 'Couldn\'t save your like';

  @override
  String get walkFunFeedBookmarkFailed => 'Couldn\'t save the bookmark';

  @override
  String get walkFunFeedOpenFailed => 'Couldn\'t open the original post';

  @override
  String get walkFunFeedImageFailed => 'Couldn\'t load the image';

  @override
  String get walkFunFeedBookmarksEmpty => 'No bookmarks yet';

  @override
  String get walkFunFeedBookmarksLoadFailed => 'Couldn\'t load bookmarks';

  @override
  String get walkFunFeedBookmarkRemove => 'Remove bookmark';

  @override
  String get walkFunFeedBookmarksFootnote =>
      'Long-press a post to remove its bookmark';

  @override
  String get walkFunFeedEnd => 'You\'re all caught up';

  @override
  String get walkFunFeedEndHint => 'Reload to see posts collected since';

  @override
  String get walkFunFeedReload => 'Reload';

  @override
  String get walkChatUsageDiaryMemory => 'Diary auto memory';

  @override
  String get walkChatUsageTasteProfile => 'Taste profile';

  @override
  String get walkChatDiaryMemory => 'Remember diary automatically';

  @override
  String get walkChatTasteProfile => 'Taste profile';

  @override
  String walkChatMemoryAutoNote(int days) {
    return 'Diary auto memory runs once a day when you open the app (while the diary is unlocked) and saves lasting details from new or edited entries to the wiki. When first turned on, it starts from the last $days days. Taste profile rewrites the \"내 취향\" note once a week from your wiki, diary tags and places, alarm stop times, and feed likes (pinned at the top of the wiki; deleting it turns this off). Diary text and the wiki are sent automatically to the low-cost model of the AI connected in Ask.';
  }

  @override
  String walkChatMemorySaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Remembered $count notes in the wiki',
      one: 'Remembered 1 note in the wiki',
    );
    return '$_temp0';
  }

  @override
  String get walkChatMemoryView => 'View';

  @override
  String get walkChatWikiMemorizeNow => 'Organize now';

  @override
  String get walkChatWikiMemorizing =>
      'Looking for things to remember in recent chats and diary…';

  @override
  String get walkChatWikiMemorizeNone => 'Nothing new to remember';

  @override
  String get walkChatWikiMemorizeUnavailable =>
      'Connect an AI and agree to sending in Ask settings to organize';

  @override
  String get walkChatWikiPinnedBadge => 'Pinned';

  @override
  String get walkToolsTabTranslate => 'Translate';

  @override
  String get walkChatCostFeatureTranslate => 'Photo translation';

  @override
  String get walkTranslateTakePhoto => 'Take photo';

  @override
  String get walkTranslatePickPhoto => 'From gallery';

  @override
  String walkTranslateTarget(String language) {
    return 'Translate to $language';
  }

  @override
  String get walkTranslateEmpty =>
      'Take a photo of a menu or sign to translate and explain it';

  @override
  String get walkTranslateRecent => 'Recent';

  @override
  String get walkTranslateNoKey => 'Connect an AI key in Ask to translate';

  @override
  String get walkTranslateOpenChatSettings => 'Connect';

  @override
  String get walkTranslateConsentTitle => 'Send the photo?';

  @override
  String walkTranslateConsentNotice(String vendor) {
    return 'To translate, the area you choose is sent to $vendor. Keep faces and card numbers out of the photo.';
  }

  @override
  String get walkTranslateConsentAccept => 'Send';

  @override
  String get walkTranslateConsentDecline => 'Cancel';

  @override
  String get walkTranslateCropTitle => 'Area to translate';

  @override
  String get walkTranslateCropHint => 'Drag the corners to frame the text';

  @override
  String get walkTranslateCropAction => 'Translate';

  @override
  String get walkTranslateClose => 'Close';

  @override
  String get walkTranslateStartFailed => 'Couldn\'t load the photo';

  @override
  String get walkTranslateResultTitle => 'Translation';

  @override
  String get walkTranslateWorking => 'Translating…';

  @override
  String get walkTranslateStop => 'Stop';

  @override
  String get walkTranslateRetry => 'Retry';

  @override
  String get walkTranslateRetryAccurate => 'Retry more accurately';

  @override
  String get walkTranslateDelete => 'Delete';

  @override
  String get walkTranslateDeleted => 'Translation deleted';

  @override
  String get walkTranslateUndo => 'Undo';

  @override
  String get walkTranslatePartial => 'Only part was translated';

  @override
  String get walkTranslateFailed =>
      'Couldn\'t translate. Check your connection and try again';

  @override
  String get walkTranslateNone => 'No text to translate';

  @override
  String walkTranslateSame(String language) {
    return 'Already in $language';
  }

  @override
  String get walkTranslateKindMenu => 'Menu';

  @override
  String get walkTranslateKindText => 'Text';

  @override
  String get walkTranslateKindMixed => 'Menu & text';

  @override
  String walkTranslateShow(int count) {
    return 'Show ($count)';
  }

  @override
  String get walkTranslateShowTitle => 'Show to staff';

  @override
  String get walkTranslateSelectHint =>
      'Tap items to pick them and show the original to staff. Long-press to copy';

  @override
  String get walkTranslateCopied => 'Original copied';

  @override
  String get walkTranslateLess => 'Remove one';

  @override
  String get walkTranslateMore => 'Add one';

  @override
  String get walkTranslateSettings => 'Translation settings';

  @override
  String get walkTranslateSettingTarget => 'Translate to';

  @override
  String get walkTranslateSettingAccurate => 'More accurate';

  @override
  String get walkTranslateSettingAccurateHint =>
      'Slower and pricier, better with handwriting and blurry photos';

  @override
  String get walkTranslateSettingReading => 'Show pronunciation';

  @override
  String get walkTranslateSettingDataSaver => 'Data saver';

  @override
  String get walkTranslateSettingDataSaverHint =>
      'Sends a smaller photo: faster, but may miss small text';

  @override
  String get walkTranslateGptUnverified =>
      'Translating with GPT hasn\'t been tested';

  @override
  String get walkTranslateShowPhoto => 'View photo';

  @override
  String get walkTranslateFollowUp => 'Ask a follow-up';

  @override
  String get walkTranslateOpenConversation => 'Open conversation';

  @override
  String get walkTranslateFollowUpFile => 'Translation';

  @override
  String get walkTranslateAttachPhoto => 'Attach photo';

  @override
  String get walkTranslateAskNotSpicy => 'Which ones aren\'t spicy?';

  @override
  String get walkTranslateAskCilantro => 'Any with cilantro?';

  @override
  String get walkTranslateAskCombo => 'Suggest a good combo for two';

  @override
  String get walkTranslateAskExplain => 'Explain in more detail';

  @override
  String get walkChatSeedPrompt => 'Ask about the attached content';

  @override
  String get walkBackupAreaTranslate => 'Photo translation';

  @override
  String walkBackupCountTranslations(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString translations',
      one: '$countString translation',
    );
    return '$_temp0';
  }

  @override
  String get walkTranslateSearch => 'Search translations';

  @override
  String get walkTranslateSearchHint => 'Search original, translation, notes';

  @override
  String get walkTranslateSearchEmpty => 'No matching translations';

  @override
  String get walkTranslateHistoryHint => 'Long-press to delete';

  @override
  String walkTranslateStorage(String size) {
    return 'Translation photos use $size';
  }

  @override
  String get walkTranslateSettingHow => 'How to translate';

  @override
  String walkAlarmRingSummary(int volume, String snooze, String autoStop) {
    return 'Volume $volume% · Snooze $snooze · Auto-stop $autoStop';
  }

  @override
  String get walkAlarmAutoStopNone => 'off';

  @override
  String get walkChatToolAppAction => 'Working in the app';

  @override
  String get walkAiModeOpen => 'Turn on AI mode';

  @override
  String get walkAiModeTitle => 'AI mode';

  @override
  String get walkAiModeClose => 'Close AI mode';

  @override
  String get walkAiModeExpand => 'Show conversation';

  @override
  String get walkAiModeCollapse => 'Hide conversation';

  @override
  String get walkAiModeHint => 'Tell AI what to do';

  @override
  String get walkAiModeFollowUpHint => 'Ask for more';

  @override
  String get walkAiModeSend => 'Send';

  @override
  String get walkAiModeStop => 'Stop';

  @override
  String get walkAiModeWorking => 'Working…';

  @override
  String get walkAiModeExamples =>
      'e.g. Move Friday\'s meeting to 3pm · Add \"buy milk\" to my to-dos';

  @override
  String get walkAiModeNoKey => 'Connect a Claude or GPT key to use AI mode';

  @override
  String get walkAiModeConnect => 'Connect';

  @override
  String walkAiModeConsent(String vendor) {
    return 'AI reads your schedule and to-dos and adds or changes them right away when you ask. Each change shows as a card you can undo. Nothing is deleted until you confirm. Content is sent to $vendor.';
  }

  @override
  String get walkAiModeConsentAccept => 'Turn on';

  @override
  String get walkAiModeUndo => 'Undo';

  @override
  String get walkAiModeUndone => 'Undone';

  @override
  String get walkAiModeUndoFailed => 'Changed since — couldn\'t undo';

  @override
  String get walkAiModeCancel => 'Cancel';

  @override
  String get walkAiModeApply => 'Apply';

  @override
  String get walkAiModeDelete => 'Delete';

  @override
  String get walkAiModeDeclined => 'Cancelled';

  @override
  String get walkAiModeFailed => 'Couldn\'t do it';

  @override
  String get walkAiModeSeries => 'This changes several repeats';

  @override
  String walkAiModeMoreTitles(int count) {
    return '$count more';
  }

  @override
  String walkAiModeAction(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'event_created': 'Event added',
      'event_updated': 'Event changed',
      'event_moved': 'Event moved',
      'event_deleted': 'Event deleted',
      'todo_created': 'To-do added',
      'todo_updated': 'To-do changed',
      'todo_completed': 'To-do done',
      'todo_reopened': 'To-do reopened',
      'todo_deleted': 'To-do deleted',
      'alarm_created': 'Alarm added',
      'alarm_updated': 'Alarm changed',
      'alarm_turnedOn': 'Alarm on',
      'alarm_turnedOff': 'Alarm off',
      'alarm_skipped': 'Next alarm skipped',
      'alarm_deleted': 'Alarm deleted',
      'diary_created': 'Diary posted',
      'diary_deleted': 'Diary moved to trash',
      'walk_updated': 'Step goal changed',
      'feed_turnedOn': 'Bookmarked',
      'feed_turnedOff': 'Bookmark removed',
      'settings_updated': 'Theme changed',
      'alarm_paused': 'Alarms paused',
      'alarm_resumed': 'Alarm pause ended',
      'diary_updated': 'Diary edited',
      'other': 'Changed',
    });
    return '$_temp0';
  }

  @override
  String walkAiModeConfirmTitle(String action, int count) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'event_deleted': 'Delete event',
      'event_updated': 'Change repeating event',
      'event_moved': 'Move repeating event',
      'todo_deleted': 'Delete $count to-dos',
      'alarm_deleted': 'Delete alarm',
      'diary_deleted': 'Move diary to trash',
      'diary_updated': 'Edit diary',
      'other': 'Confirm',
    });
    return '$_temp0';
  }

  @override
  String walkAiModeTitleMore(String title, int count) {
    return '$title and $count more';
  }

  @override
  String get walkAiModeDirect => 'Write myself';

  @override
  String walkAiModeEntryExample(String entry) {
    String _temp0 = intl.Intl.selectLogic(entry, {
      'event': 'e.g. Dentist tomorrow at 3pm · Yoga every Friday at 7pm',
      'alarm': 'e.g. Weekdays at 7 · Wake me in 30 minutes',
      'diary': 'e.g. Walked by the river today, the sunset was lovely',
      'other': 'Tell me what to do',
    });
    return '$_temp0';
  }

  @override
  String get walkAiModeSpeak => 'Speak';

  @override
  String get walkAiModeStopListening => 'Stop listening';

  @override
  String get walkAiModeListening =>
      'Listening… it\'s written in the box when you pause';

  @override
  String get walkAiModeSpeechUnavailable =>
      'Speech recognition isn\'t available — check the microphone permission and your phone\'s speech app';

  @override
  String get walkChatUsagePersonaLearn => 'Persona learning';

  @override
  String get walkChatFeedbackLike => 'Good answer';

  @override
  String get walkChatFeedbackDislike => 'Bad answer';

  @override
  String get walkChatDislikeTitle => 'What could be better?';

  @override
  String get walkChatDislikeSend => 'Send';

  @override
  String get walkChatDislikeNoteHint => 'Anything else? (optional)';

  @override
  String get walkChatDislikeTooLong => 'Too long';

  @override
  String get walkChatDislikeTooShort => 'Too short';

  @override
  String get walkChatDislikeWrong => 'Wrong';

  @override
  String get walkChatDislikeNotMyTaste => 'Not my taste';

  @override
  String get walkChatDislikeGeneric => 'Too generic';

  @override
  String get walkChatDislikeTone => 'Didn\'t like the tone';

  @override
  String get walkChatDislikeMisread => 'Misread my records';

  @override
  String get walkPersonaTitle => 'What AI knows about me';

  @override
  String get walkPersonaLearn => 'Learn from conversations';

  @override
  String get walkPersonaLearnNote =>
      'Learned from your conversations and the 👍 👎 you leave on answers. Only things confirmed at least twice are sent with your questions. Anything not confirmed again for 60 days slowly fades.';

  @override
  String get walkPersonaEmpty =>
      'Chat or leave 👍 👎 on answers and it builds up here.';

  @override
  String get walkPersonaSaveFailed => 'Couldn\'t save. Please try again.';

  @override
  String get walkPersonaDeleted => 'Deleted. It won\'t be learned again.';

  @override
  String get walkPersonaUndo => 'Undo';

  @override
  String get walkPersonaDeleteAll => 'Delete all';

  @override
  String get walkPersonaDeleteAllTitle => 'Delete everything learned?';

  @override
  String get walkPersonaDeleteAllBody =>
      'Conversations and ratings are kept, and it can learn again.';

  @override
  String get walkPersonaPending => 'Checking';

  @override
  String get walkPersonaCategoryStyle => 'How to answer';

  @override
  String get walkPersonaCategoryTaste => 'Tastes';

  @override
  String get walkPersonaCategoryDecision => 'How I decide';

  @override
  String get walkPersonaCategoryAvoid => 'Avoid';

  @override
  String walkPersonaTraitLine(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count signals',
      one: '1 signal',
    );
    return '$_temp0 · $date';
  }

  @override
  String walkPersonaSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count traits used in answers',
      one: '1 trait used in answers',
      zero: 'Nothing used in answers yet',
    );
    return '$_temp0';
  }

  @override
  String get walkChatUsagePersonaImport => 'Import from writing';

  @override
  String get walkPersonaImportOpen => 'Import from my writing';

  @override
  String get walkPersonaImportTitle => 'Import from writing';

  @override
  String get walkPersonaImportModeLink => 'Link';

  @override
  String get walkPersonaImportModeText => 'Text';

  @override
  String get walkPersonaImportLinkHint => 'Blog or post URL';

  @override
  String get walkPersonaImportLinkNote =>
      'A Naver blog address reads its 15 latest posts. Any other address reads just that page.';

  @override
  String get walkPersonaImportTextHint => 'Paste something you wrote';

  @override
  String get walkPersonaImportSendNote =>
      'The text is sent to your connected AI to find trait suggestions. The text isn\'t saved — only the traits you pick.';

  @override
  String get walkPersonaImportStart => 'Import';

  @override
  String get walkPersonaImportConsentTitle => 'Send the text to AI?';

  @override
  String get walkPersonaImportConsentBody =>
      'Only import things you wrote. The text goes to your connected AI provider to find trait suggestions and isn\'t kept in the app.';

  @override
  String get walkPersonaImportNotReady =>
      'You need an Ask key and send consent to import.';

  @override
  String get walkPersonaImportLearnOff =>
      'Learning is off, so saved traits won\'t be used in answers.';

  @override
  String get walkPersonaImportFetching => 'Fetching the text';

  @override
  String walkPersonaImportAnalyzing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count posts',
      one: '1 post',
    );
    return 'Finding traits ($_temp0)';
  }

  @override
  String walkPersonaImportFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count posts',
      one: '1 post',
    );
    return 'Found in $_temp0. Only the checked ones are saved.';
  }

  @override
  String get walkPersonaImportNone => 'No traits found in the text';

  @override
  String get walkPersonaImportRetry => 'Try again';

  @override
  String get walkPersonaImportExisting => 'Already known';

  @override
  String walkPersonaImportSave(int count) {
    return 'Save $count';
  }

  @override
  String walkPersonaImportNoRoom(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count won\'t fit',
      one: '1 won\'t fit',
    );
    return '$_temp0 (30 max)';
  }

  @override
  String walkPersonaImportSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saved $count',
      one: 'Saved 1',
      zero: 'Nothing new saved',
    );
    return '$_temp0';
  }

  @override
  String walkPersonaImportSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count didn\'t fit',
      one: '1 didn\'t fit',
    );
    return '$_temp0';
  }

  @override
  String get walkPersonaImportErrorInvalidUrl => 'Check the address';

  @override
  String get walkPersonaImportErrorUnreachable =>
      'Couldn\'t fetch the text. Check your connection and try again.';

  @override
  String get walkPersonaImportErrorNotFound => 'Nothing found at that address';

  @override
  String get walkPersonaImportErrorUnsupported =>
      'That format can\'t be read (image, file, too large or text encoding)';

  @override
  String get walkPersonaImportErrorEmpty =>
      'There\'s no readable text. Make sure it\'s public.';

  @override
  String get walkPersonaImportErrorInvalidKey =>
      'Your key was rejected. Check it in Ask settings.';

  @override
  String get walkPersonaImportErrorAi =>
      'Couldn\'t find traits. Try again in a moment.';

  @override
  String get walkPersonaImportErrorSave => 'Couldn\'t save';

  @override
  String get walkShellTabAi => 'AI';

  @override
  String get walkAiModeOpenChat => 'Full screen · history';

  @override
  String get walkToolsTabGift => 'Gifts';

  @override
  String get walkGiftSegmentRecords => 'Records';

  @override
  String get walkGiftSegmentPeople => 'People';

  @override
  String get walkGiftNewRecord => 'Add record';

  @override
  String get walkGiftEditRecord => 'Edit record';

  @override
  String get walkGiftGiven => 'Given';

  @override
  String get walkGiftReceived => 'Received';

  @override
  String get walkGiftRelationFamily => 'Family';

  @override
  String get walkGiftRelationPartner => 'Partner';

  @override
  String get walkGiftRelationFriend => 'Friend';

  @override
  String get walkGiftRelationWork => 'Work';

  @override
  String get walkGiftRelationOther => 'Other';

  @override
  String get walkGiftTypeGift => 'Gift';

  @override
  String get walkGiftTypeCongratulation => 'Congratulatory money';

  @override
  String get walkGiftTypeCondolence => 'Condolence money';

  @override
  String get walkGiftTypeAllowance => 'Pocket money';

  @override
  String get walkGiftAll => 'All';

  @override
  String get walkGiftAllTypes => 'All types';

  @override
  String walkGiftWon(String amount) {
    return '₩$amount';
  }

  @override
  String get walkGiftWonUnit => 'KRW';

  @override
  String walkGiftQuickAmount(int man, String amount) {
    return '₩$amount';
  }

  @override
  String walkGiftYear(String year) {
    return '$year';
  }

  @override
  String get walkGiftRecordsEmpty => 'No records yet';

  @override
  String get walkGiftRecordsEmptyHint =>
      'Note down gifts you gave or money you received.';

  @override
  String get walkGiftRecordsNoMatch => 'No matching records';

  @override
  String get walkGiftPersonRecords => 'Given and received';

  @override
  String get walkGiftPersonRecordsEmpty =>
      'No records yet. Add something you gave or received.';

  @override
  String get walkGiftPeopleEmpty => 'No people yet';

  @override
  String get walkGiftPeopleEmptyHint =>
      'Start with someone you exchanged a gift with.';

  @override
  String get walkGiftPeopleNoMatch => 'No matching people';

  @override
  String get walkGiftImportContacts => 'Import from contacts';

  @override
  String get walkGiftCreatePerson => 'Add manually';

  @override
  String get walkGiftPersonNew => 'New person';

  @override
  String get walkGiftPersonEdit => 'Edit person';

  @override
  String get walkGiftSearchPeople => 'Search name or number';

  @override
  String get walkGiftName => 'Name';

  @override
  String get walkGiftNameOptional => 'Name (optional)';

  @override
  String get walkGiftTitleHint => 'e.g. pour-over set';

  @override
  String get walkGiftPhone => 'Phone (optional)';

  @override
  String get walkGiftRelation => 'Relationship';

  @override
  String get walkGiftMemo => 'Memo (optional)';

  @override
  String get walkGiftAmount => 'Amount';

  @override
  String get walkGiftAmountOptional => 'Amount (optional)';

  @override
  String get walkGiftReason => 'Occasion (optional)';

  @override
  String get walkGiftReasonHint => 'e.g. wedding, birthday';

  @override
  String walkGiftPhoneTaken(String name) {
    return 'Number already registered · $name';
  }

  @override
  String walkGiftOpenPerson(String name) {
    return 'View $name';
  }

  @override
  String get walkGiftPersonGone => 'This person was deleted';

  @override
  String get walkGiftEdit => 'Edit';

  @override
  String get walkGiftDelete => 'Delete';

  @override
  String get walkGiftIrreversible => 'This can\'t be undone.';

  @override
  String walkGiftPersonDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String walkGiftPersonDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records will be deleted too.',
      one: '1 record will be deleted too.',
    );
    return '$_temp0 This can\'t be undone.';
  }

  @override
  String get walkGiftRecordDeleteTitle => 'Delete this record?';

  @override
  String get walkGiftPickPerson => 'Choose a person';

  @override
  String get walkGiftPersonFixed => 'The person can\'t be changed';

  @override
  String get walkGiftType => 'Type';

  @override
  String get walkGiftNewType => 'New type';

  @override
  String get walkGiftSaveAndAdd => 'Save and add another';

  @override
  String walkGiftSavedNotice(String name, int count) {
    return 'Saved $name · $count so far';
  }

  @override
  String get walkGiftPickerTitle => 'Who was it with?';

  @override
  String get walkGiftTypeSheetHint =>
      'You can\'t switch between item and money later.';

  @override
  String get walkGiftTypeName => 'Type name';

  @override
  String get walkGiftTypeNameHint => 'e.g. baby ring, hospital visit';

  @override
  String get walkGiftCreate => 'Create';

  @override
  String get walkGiftThing => 'Item';

  @override
  String get walkGiftThingHint => 'Name is required, amount is optional';

  @override
  String get walkGiftCash => 'Money';

  @override
  String get walkGiftCashHint => 'Amount is required, name is optional';

  @override
  String walkGiftImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Imported $count people',
      one: 'Imported 1 person',
    );
    return '$_temp0';
  }

  @override
  String walkGiftImportedSkipped(int count, int skipped) {
    return 'Imported $count. Skipped $skipped already added or sharing a number';
  }

  @override
  String get walkGiftContactsEmpty => 'Your contacts are empty';

  @override
  String get walkGiftContactsNoMatch => 'No matching contacts';

  @override
  String get walkGiftContactsDenied => 'Can\'t access contacts';

  @override
  String get walkGiftContactsDeniedHint =>
      'Only the names and numbers you pick are saved, on this phone.';

  @override
  String get walkGiftAllowInSettings => 'Allow in settings';

  @override
  String get walkGiftAllowAgain => 'Allow access';

  @override
  String get walkGiftImportPick => 'Choose people to import';

  @override
  String walkGiftImportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count people',
      one: 'Import 1 person',
    );
    return '$_temp0';
  }

  @override
  String get walkGiftNoPhone => 'No number';

  @override
  String get walkGiftRegistered => 'Added';

  @override
  String get walkGiftIdeas => 'Ideas';

  @override
  String get walkGiftIdeasEmpty =>
      'Jot down gift ideas and turn them into records when you give them.';

  @override
  String get walkGiftIdeaAdd => 'Add idea';

  @override
  String get walkGiftIdeaEdit => 'Edit idea';

  @override
  String get walkGiftIdeaGave => 'I gave this';

  @override
  String get walkGiftTastes => 'Tastes';

  @override
  String get walkGiftTastesEmpty =>
      'Note likes, dislikes and sizes, one line each.';

  @override
  String get walkGiftTasteAdd => 'Add taste';

  @override
  String get walkGiftTasteEdit => 'Edit taste';

  @override
  String get walkGiftNoteLike => 'Likes';

  @override
  String get walkGiftNoteDislike => 'Dislikes';

  @override
  String get walkGiftNoteSize => 'Size';

  @override
  String get walkGiftNoteBody => 'One-line note';

  @override
  String get walkGiftNoteLikeHint => 'e.g. bright, acidic coffee';

  @override
  String get walkGiftNoteDislikeHint => 'e.g. strong scents';

  @override
  String get walkGiftNoteSizeHint => 'e.g. shoes 240 mm';

  @override
  String get walkGiftNoteDeleteTitle => 'Delete this note?';

  @override
  String get walkBackupAreaGift => 'Gifts';

  @override
  String walkBackupCountGift(int people, int records) {
    String _temp0 = intl.Intl.pluralLogic(
      people,
      locale: localeName,
      other: '$people people',
      one: '1 person',
    );
    String _temp1 = intl.Intl.pluralLogic(
      records,
      locale: localeName,
      other: '$records records',
      one: '1 record',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get walkGiveSegmentEvents => 'Events';

  @override
  String get walkGiveSegmentPeople => 'People';

  @override
  String get walkGiveSegmentTypes => 'Types';

  @override
  String walkGiveTotalOut(String value) {
    return 'Total out $value';
  }

  @override
  String walkGiveTotalIn(String value) {
    return 'Total in $value';
  }

  @override
  String walkGiveOut(String value) {
    return 'Out $value';
  }

  @override
  String walkGiveIn(String value) {
    return 'In $value';
  }

  @override
  String walkGiveGiven(String value) {
    return 'Given $value';
  }

  @override
  String walkGiveReceived(String value) {
    return 'Received $value';
  }

  @override
  String walkGivePeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String get walkGiveEmpty => 'Write down what you give and receive';

  @override
  String get walkGiveTypeEventsEmpty => 'No events yet';

  @override
  String get walkGiveTypeActionsHint =>
      'Long-press a type you added to rename or delete it';

  @override
  String get walkGiveTypeRename => 'Rename';

  @override
  String walkGiveTypeDeleteTitle(String name) {
    return 'Delete the type “$name”?';
  }

  @override
  String get walkGiveColumnGiven => 'I gave';

  @override
  String get walkGiveColumnReceived => 'I received';

  @override
  String walkGiveCounterGiven(String type, String value) {
    return 'I gave ($type): $value';
  }

  @override
  String walkGiveCounterReceived(String type, String value) {
    return 'I received ($type): $value';
  }

  @override
  String get walkGiveEntryHint => 'Tap a record to edit it';

  @override
  String get walkGiveAddPerson => 'Add person';

  @override
  String get walkGiveEventEmpty => 'No one added yet';

  @override
  String get walkGivePersonEmpty => 'Nothing given or received yet';

  @override
  String get walkGiveEventNew => 'New event';

  @override
  String get walkGiveEventEdit => 'Edit event';

  @override
  String walkGiveEventDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String walkGiveEventDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records will be deleted too.',
      one: '1 record will be deleted too.',
    );
    return '$_temp0 This can\'t be undone.';
  }

  @override
  String get walkGiveOwner => 'Whose event';

  @override
  String get walkGiveOwnerMe => 'Mine';

  @override
  String get walkGiveOwnerPerson => 'Someone else’s';

  @override
  String get walkGiveOwnerPick => 'Whose event is it?';

  @override
  String get walkGiveOwnerRequired => 'Choose whose event it is';

  @override
  String walkGiveAutoTitleHint(String name) {
    return 'If left blank, it shows as: $name';
  }
}
