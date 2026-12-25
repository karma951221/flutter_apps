// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get walkDiaryViewFeed => 'フィード';

  @override
  String get walkDiaryViewCalendar => 'カレンダー';

  @override
  String get walkDiaryViewFolders => 'フォルダ';

  @override
  String get walkDiaryCalendarPrev => '前の月';

  @override
  String get walkDiaryCalendarNext => '次の月';

  @override
  String get walkDiaryCalendarToday => '今日';

  @override
  String walkDiaryCalendarCount(int count) {
    return '記録 $count件';
  }

  @override
  String get walkDiaryCalendarEmptyDay => 'この日の記録はありません';

  @override
  String get walkDiaryCalendarWriteDay => 'この日の記録を書く';

  @override
  String get walkDiaryFolderByMonth => '月';

  @override
  String get walkDiaryFolderByStory => 'ストーリー';

  @override
  String get walkDiaryFolderByPlace => '場所';

  @override
  String get walkDiaryFolderByTag => 'タグ';

  @override
  String walkDiaryFolderYear(int year) {
    return '$year年';
  }

  @override
  String walkDiaryFolderSubtitle(int count, String date) {
    return '記録 $count件 · 最後 $date';
  }

  @override
  String get walkDiaryFolderEmpty => 'この基準でまとめる記録はありません';

  @override
  String get walkReviewTitle => 'ふり返り';

  @override
  String get walkReviewWeekly => '週ごと';

  @override
  String get walkReviewMonthly => '月ごと';

  @override
  String get walkReviewAutoWeekly => '週が終わったら自動で作る';

  @override
  String get walkReviewAutoMonthly => '月が終わったら自動で作る';

  @override
  String get walkReviewAutoHint => '日記タブを開いたとき1日1回、逃した期間も少しさかのぼります';

  @override
  String get walkReviewAutoNotice =>
      '期間が終わると、その期間の日記の文章すべてと歩数・起床・滞在先の名前を「質問」につないだAIにまとめて送り、文章を作ります。座標・写真は送りません。「質問」で選んだモデルを使うので少し費用がかかります。';

  @override
  String get walkReviewAutoTurnOn => 'オンにする';

  @override
  String get walkReviewEndedHeader => '過去の期間';

  @override
  String get walkReviewNotYet => 'まだ文章はありません';

  @override
  String get walkReviewLastWeek => '先週';

  @override
  String get walkReviewLastMonth => '先月';

  @override
  String walkReviewCardTitle(String period) {
    return '$periodのふり返り';
  }

  @override
  String get walkReviewCardDismiss => '閉じる';

  @override
  String get walkReviewStepsHeader => '歩数';

  @override
  String get walkReviewWakeHeader => '起床';

  @override
  String get walkReviewPlacesHeader => 'よく行った場所';

  @override
  String get walkReviewTextHeader => '文章';

  @override
  String walkReviewAverageSteps(String steps) {
    return '1日平均 $steps歩';
  }

  @override
  String walkReviewGoalDays(int done, int total) {
    return '目標達成 $done/$total日';
  }

  @override
  String get walkReviewVsLastWeek => '先週より';

  @override
  String get walkReviewVsLastMonth => '先月より';

  @override
  String get walkReviewNoSteps => '歩数の記録がありません';

  @override
  String walkReviewAverageWake(String time) {
    return '平均 $time 起床';
  }

  @override
  String walkReviewWakeDays(int days, int snoozes) {
    return 'アラーム $days日 · スヌーズ $snoozes回';
  }

  @override
  String get walkReviewNoPlaces => '名前のある滞在先がありません';

  @override
  String walkReviewPlaceDays(int days) {
    return '$days日';
  }

  @override
  String walkReviewEntries(int count) {
    return '日記 $count件';
  }

  @override
  String walkReviewConsent(String vendor) {
    return 'この期間の日記の文章すべてと歩数・起床・滞在先の名前を$vendorに送って文章を作ります。座標・写真は送りません。';
  }

  @override
  String get walkReviewTooLittle => '記録がもう少したまると文章がつきます（日記2件または位置記録3日）';

  @override
  String get walkReviewWrite => '文章を作る';

  @override
  String get walkReviewRewrite => '書き直す';

  @override
  String get walkReviewSaveAsDiary => '日記に残す';

  @override
  String walkReviewMadeWith(String model, String date) {
    return '$model · $date に作成';
  }

  @override
  String walkReviewEntryChip(String date) {
    return '$dateの日記';
  }

  @override
  String get walkReviewEntryChipGone => '削除した日記';

  @override
  String get walkReviewEntryGone => '作成後に日記が削除されました — 書き直すと今の記録で直します';

  @override
  String get walkLifeAiNoKey => '「質問」にAIをつなぐと、すき間を尋ねて文章を書いてくれます';

  @override
  String get walkLifeAiOpenSettings => '設定を開く';

  @override
  String get walkLifeAiConsentAction => '送ってOK';

  @override
  String get walkLifeAiRetry => '再試行';

  @override
  String get walkLifeAiErrorNetwork => '接続が不安定です — 少し後で再試行してください';

  @override
  String get walkLifeAiErrorInvalidKey => 'AIキーが拒否されました — 設定で確認してください';

  @override
  String get walkLifeAiErrorQuota => 'クレジットが不足しています — ベンダーのコンソールで確認してください';

  @override
  String get walkLifeAiErrorUnusable => '回答を読み取れませんでした — 再試行してください';

  @override
  String get walkRecapTitleToday => '今日をふり返る';

  @override
  String get walkRecapTitleYesterday => '昨日をふり返る';

  @override
  String walkRecapConsent(String vendor) {
    return '一日の記録（滞在先の名前・時間・歩数・起床・その日の日記）を$vendorに送って質問と下書きを作ります。座標・写真は送りません。';
  }

  @override
  String get walkRecapQuestionsHeader => 'すき間をうめる';

  @override
  String get walkRecapAsking => '質問を選んでいます…';

  @override
  String get walkRecapNoQuestions => '特に聞くことはありません — 一行でも下書きを作ります';

  @override
  String get walkRecapAnswerHint => '短くどうぞ';

  @override
  String get walkRecapSkip => 'スキップ';

  @override
  String get walkRecapUnskip => '答える';

  @override
  String get walkRecapExtraLabel => 'もう一行';

  @override
  String get walkRecapExtraHint => '今日おぼえておきたいこと';

  @override
  String get walkRecapMakeDraft => '下書きを作る';

  @override
  String get walkRecapJustWrite => 'そのまま書く';

  @override
  String get walkRecapDraftFailed => '下書きを作れなかったので、書いた内容をそのまま入れました';

  @override
  String get walkRecapEmptyFacts => 'アプリが集めた記録はありません — 一行でも大丈夫です';

  @override
  String get walkRecapNoLocation => '位置の記録がオフなので、行った場所は入っていません';

  @override
  String walkRecapWake(String time) {
    return '$time 起床';
  }

  @override
  String walkRecapSnoozes(int count) {
    return 'スヌーズ $count回';
  }

  @override
  String get walkRecapStayUnnamed => '名前のない場所';

  @override
  String walkRecapStaySpan(String from, String to, int minutes) {
    return '$from–$to · $minutes分';
  }

  @override
  String get walkRecapEntry => '書いた日記';

  @override
  String walkRecapSteps(String steps) {
    return '$steps歩';
  }

  @override
  String walkRecapStepGoal(String goal) {
    return '目標 $goal歩';
  }

  @override
  String walkRecapCardPlaces(int count) {
    return '行った場所 $count';
  }

  @override
  String get walkRecapCardDismiss => '今日は閉じる';

  @override
  String get commonCancel => 'キャンセル';

  @override
  String get commonDelete => '削除';

  @override
  String get commonRetry => '再試行';

  @override
  String get commonShowValue => '表示';

  @override
  String get commonHideValue => '隠す';

  @override
  String get commonMoreActions => 'その他';

  @override
  String get authSignInDescription => '今日一日を記録して、ご近所と分かち合いましょう。';

  @override
  String get authEmailLabel => 'メールアドレス';

  @override
  String get authPasswordLabel => 'パスワード';

  @override
  String get authSignIn => 'ログイン';

  @override
  String get authForgotPassword => 'パスワードをお忘れですか？';

  @override
  String get authNoAccountPrompt => 'まだアカウントをお持ちではありませんか？';

  @override
  String get authSignUp => '新規登録';

  @override
  String get authBrowseFirst => 'まず見てみる';

  @override
  String get authSignUpDescription => 'メールアドレスとニックネームだけですぐに始められます。';

  @override
  String get authNicknameLabel => 'ニックネーム（2〜20文字）';

  @override
  String get authPasswordWithRuleLabel => 'パスワード（8文字以上）';

  @override
  String get authPasswordConfirmLabel => 'パスワード確認';

  @override
  String get authSignUpSubmit => '登録';

  @override
  String get authPasswordResetTitle => 'パスワード再設定';

  @override
  String get authPasswordResetDescription => '登録したメールアドレスに6桁のコードをお送りします。';

  @override
  String get authPasswordResetSendCode => 'コードを送信';

  @override
  String get authPasswordResetCodeTitle => 'コード入力';

  @override
  String authPasswordResetCodeDescription(String email) {
    return '$email に送信した6桁のコードを入力してください。';
  }

  @override
  String get authPasswordResetCodeLabel => '認証コード';

  @override
  String get authPasswordResetVerify => '確認';

  @override
  String get authPasswordResetChangeEmail => 'メールアドレスを入力し直す';

  @override
  String get authNewPasswordTitle => '新しいパスワード';

  @override
  String get authNewPasswordDescription => 'これから使用するパスワードを入力してください。';

  @override
  String get authNewPasswordLabel => '新しいパスワード（8文字以上）';

  @override
  String get authNewPasswordConfirmLabel => '新しいパスワード確認';

  @override
  String get authPasswordChangeSubmit => 'パスワード変更';

  @override
  String get authPasswordChangedTitle => 'パスワードを変更しました。';

  @override
  String get authPasswordChangedDescription => '新しいパスワードでもう一度ログインしてください。';

  @override
  String get authGoToSignIn => 'ログインへ進む';

  @override
  String get authPasswordShow => 'パスワードを表示';

  @override
  String get authPasswordHide => 'パスワードを非表示';

  @override
  String get feedLoadFailed => 'フィードを読み込めませんでした';

  @override
  String get feedLoadFailedDescription => '接続を確認してもう一度お試しください。';

  @override
  String get feedComposeTooltip => '新しい投稿を作成';

  @override
  String get feedComposeLabel => '投稿';

  @override
  String get feedEmptyMessage => 'まだ投稿がありません';

  @override
  String get feedEmptyDescription => '最初の投稿を残してみましょう。';

  @override
  String get feedEmptyAction => '最初の投稿を書く';

  @override
  String get feedEndOfList => 'すべて確認しました';

  @override
  String get guestFeedTitle => '見てみる';

  @override
  String get guestPromptTitle => '登録するとリアクションやコメントができます';

  @override
  String get guestPromptDescription => 'メールアドレスとニックネームだけで始められます。';

  @override
  String get postEditTitle => '投稿を編集';

  @override
  String get postCreateTitle => '新しい投稿';

  @override
  String get postContentLabel => '今日の記録';

  @override
  String get postContentHint => 'いま思い浮かんだことを残してみましょう。';

  @override
  String get postTradeAttached => 'この回の結果も一緒に投稿されます';

  @override
  String get postContentRequired => '投稿の内容を入力してください。';

  @override
  String get postSaveButton => '保存';

  @override
  String get postSubmitButton => '投稿';

  @override
  String get postCreated => '投稿を作成しました。';

  @override
  String get postUpdated => '投稿を編集しました。';

  @override
  String get postSaveFailed => '投稿を保存できませんでした。';

  @override
  String get postImagePrepareFailed => '画像を準備できませんでした。';

  @override
  String get postDiscardEditTitle => '編集を取り消しますか？';

  @override
  String get postDiscardCreateTitle => '作成中の内容を破棄しますか？';

  @override
  String get postDiscardMessage => '入力した内容は保存されません。';

  @override
  String get postDiscardKeepWriting => '書き続ける';

  @override
  String get postDiscardLeave => '破棄';

  @override
  String postImageLimitReached(int count) {
    return '写真は$count枚までアップロードできます';
  }

  @override
  String postAddImages(int count, int max) {
    return '写真を追加（$count/$max）';
  }

  @override
  String get postRemoveImageTooltip => '写真を削除';

  @override
  String get postCommentCountTooltip => 'コメント';

  @override
  String get postMenuTooltip => '投稿メニュー';

  @override
  String get postMenuEdit => '編集';

  @override
  String get postMenuReport => '報告';

  @override
  String get postMenuBlockUser => 'このユーザーをブロック';

  @override
  String get postDeleteConfirmTitle => '投稿を削除しますか？';

  @override
  String get postDeleteConfirmMessage => '削除した投稿は元に戻せません。';

  @override
  String get postDeleteSucceeded => '投稿を削除しました。';

  @override
  String get postDeleteFailed => '投稿を削除できませんでした。';

  @override
  String get commentTitle => 'コメント';

  @override
  String get commentLoadFailed => 'コメントを読み込めませんでした';

  @override
  String get commentEmptyMessage => '最初のコメントを残してみましょう。';

  @override
  String get commentLoadMoreReplies => '返信をもっと見る';

  @override
  String get commentMenuTooltip => 'コメントメニュー';

  @override
  String get commentMenuReport => '報告';

  @override
  String get commentDeletedPlaceholder => '削除されたコメントです';

  @override
  String get commentReply => '返信';

  @override
  String get commentHideReplies => '返信を隠す';

  @override
  String commentShowReplies(int count) {
    return '返信$count件を見る';
  }

  @override
  String get commentDeleteConfirmTitle => 'コメントを削除しますか？';

  @override
  String get commentDeleteConfirmMessage => '削除したコメントは元に戻せません。';

  @override
  String get commentDeleteSucceeded => 'コメントを削除しました。';

  @override
  String get commentDeleteNotAllowed => '削除できるコメントではありません。';

  @override
  String get commentDeleteFailed => 'コメントを削除できませんでした。';

  @override
  String commentReplyingTo(String nickname) {
    return '$nicknameさんへの返信';
  }

  @override
  String get commentReplyCancelTooltip => '返信を取り消す';

  @override
  String get commentInputHint => 'コメントする';

  @override
  String get commentReplyInputHint => '返信する';

  @override
  String get commentSubmitTooltip => '送信';

  @override
  String get commentSignInRequired => 'ログインが必要です。';

  @override
  String get commentCreateFailed => 'コメントを投稿できませんでした。';

  @override
  String get reactionSaveFailed => 'リアクションを保存できませんでした。';

  @override
  String get safetyReportSubmitted => '報告を受け付けました';

  @override
  String get safetyBlockConfirmTitle => 'このユーザーをブロックしますか？';

  @override
  String get safetyBlockConfirmMessage => 'ブロックすると、このユーザーの投稿とコメントは表示されなくなります。';

  @override
  String get safetyBlockConfirmAction => 'ブロック';

  @override
  String get safetyBlockSucceeded => 'ブロックしました。';

  @override
  String get safetyBlockFailed => 'ブロックできませんでした。';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsProfileEdit => 'プロフィール編集';

  @override
  String get settingsAccount => 'アカウント設定';

  @override
  String get settingsTheme => 'テーマ';

  @override
  String get settingsLanguage => '言語';

  @override
  String get settingsBlockedUsers => 'ブロックしたユーザー';

  @override
  String get settingsSignOut => 'ログアウト';

  @override
  String get settingsSignOutConfirmTitle => 'ログアウトしますか？';

  @override
  String get settingsSignOutConfirmMessage => '再び利用するにはログインが必要です。';

  @override
  String get themeModeSystem => 'システムに合わせる';

  @override
  String get themeModeLight => 'ライト';

  @override
  String get themeModeDark => 'ダーク';

  @override
  String get languageSystem => 'システムに合わせる';

  @override
  String get homeTabTrade => '投資';

  @override
  String get homeTabFeed => 'ホーム';

  @override
  String get homeTabChat => 'チャット';

  @override
  String get homeTabProfile => 'プロフィール';

  @override
  String get homeTabSettings => '設定';

  @override
  String get chatTitle => 'チャット';

  @override
  String get chatLoadFailed => 'チャット一覧を読み込めませんでした';

  @override
  String get chatEmptyMessage => '参加中のルームがありません';

  @override
  String get chatEmptyDescription => '公開ルームを探して参加してみましょう。';

  @override
  String get chatEmptyAction => 'ルームを探す';

  @override
  String get chatExploreTooltip => 'ルームを探す';

  @override
  String get chatCreateRoomLabel => 'ルーム作成';

  @override
  String get chatNoMessagesYet => 'まだ会話がありません';

  @override
  String get chatLastMessageImage => '写真';

  @override
  String get chatExploreTitle => 'ルームを探す';

  @override
  String get chatSearchHint => 'ルーム名で検索';

  @override
  String get chatExploreEmptyMessage => '公開ルームがありません';

  @override
  String get chatExploreEmptyDescription => '最初のルームを作ってみましょう。';

  @override
  String get chatExploreNoResult => '検索結果がありません';

  @override
  String get chatExploreLoadFailed => 'ルーム一覧を読み込めませんでした';

  @override
  String get chatJoinTitle => 'このルームで使う名前';

  @override
  String get chatJoinDescription => 'ルームごとに違う名前を使えます。';

  @override
  String get chatJoinNicknameLabel => 'ルームでの名前';

  @override
  String get chatJoinAction => '参加';

  @override
  String get chatJoinFailed => '参加できませんでした';

  @override
  String get chatCreateTitle => 'ルーム作成';

  @override
  String get chatRoomTitleLabel => 'ルーム名';

  @override
  String get chatRoomDescriptionLabel => '説明（任意）';

  @override
  String get chatNicknameLabel => 'ルームでの名前';

  @override
  String get chatCreateAction => '作成';

  @override
  String get chatCreateFailed => 'ルームを作成できませんでした';

  @override
  String get chatRoomEmptyMessage => '最初のメッセージを送ってみましょう';

  @override
  String get chatRoomLoadFailed => '会話を読み込めませんでした';

  @override
  String get chatComposerHint => 'メッセージを入力';

  @override
  String get chatSendTooltip => '送信';

  @override
  String get chatAttachTooltip => '写真を送る';

  @override
  String get chatRoomMenuTooltip => 'ルームメニュー';

  @override
  String get chatMenuParticipants => '参加者';

  @override
  String get chatMenuLeave => 'ルームを退出';

  @override
  String get chatParticipantsTitle => '参加者';

  @override
  String get chatLeaveConfirmTitle => 'ルームを退出しますか？';

  @override
  String get chatLeaveConfirmMessage => '一覧から消えます。送信したメッセージはルームに残ります。';

  @override
  String get chatLeaveConfirmAction => '退出';

  @override
  String get chatLeaveFailed => '退出できませんでした';

  @override
  String get chatMessageDelete => '削除';

  @override
  String get chatMessageReport => '報告';

  @override
  String get chatDeleteConfirmTitle => 'メッセージを削除しますか？';

  @override
  String get chatDeleteConfirmMessage => '削除したメッセージは元に戻せません。';

  @override
  String get chatSendFailed => 'メッセージを送信できませんでした';

  @override
  String get chatSendFailedShort => '送信失敗';

  @override
  String get chatSending => '送信中';

  @override
  String get chatRetry => '再送信';

  @override
  String get chatImageLoadFailed => '写真を読み込めませんでした';

  @override
  String get chatImagePrepareFailed => '写真を準備できませんでした。';

  @override
  String chatSystemJoined(String nickname) {
    return '$nicknameさんが入室しました';
  }

  @override
  String chatSystemLeft(String nickname) {
    return '$nicknameさんが退室しました';
  }

  @override
  String chatMemberCount(int count) {
    return '$count人';
  }

  @override
  String chatMemberLimitValue(int count) {
    return '定員 $count人';
  }

  @override
  String get commonSave => '保存';

  @override
  String get profileTitle => 'プロフィール';

  @override
  String get profileUserTitle => 'ユーザープロフィール';

  @override
  String get profileMenuTooltip => 'プロフィールメニュー';

  @override
  String get profileMenuUnblock => 'ブロック解除';

  @override
  String get profileLoadFailed => 'プロフィールを読み込めませんでした';

  @override
  String get profileBioEmpty => '自己紹介を書いてみましょう。';

  @override
  String profileCompletionTitle(int percent) {
    return 'プロフィール完成度 $percent%';
  }

  @override
  String get profileCompletionNickname => 'ニックネームを決める';

  @override
  String get profileCompletionAvatar => 'プロフィール写真を追加';

  @override
  String get profileCompletionBio => '自己紹介を書く';

  @override
  String get profileCompletionFirstPost => '最初の投稿を書く';

  @override
  String get profileCompletionFirstFollow => '気になる人をフォロー';

  @override
  String get profileEditAction => 'プロフィール編集';

  @override
  String get profileMessageButton => 'メッセージ';

  @override
  String get profilePostsTitle => '投稿';

  @override
  String get profilePostsReload => '投稿を再読み込み';

  @override
  String get profilePostsEmpty => 'まだ投稿がありません';

  @override
  String get profileNicknameChecking => '確認中…';

  @override
  String get profileNicknameAvailable => 'このニックネームは使用できます';

  @override
  String get profileNicknameTaken => 'このニックネームはすでに使用されています';

  @override
  String get profileNicknameLabel => 'ニックネーム';

  @override
  String get profileAvatarPickFailed => 'プロフィール写真を読み込めませんでした。';

  @override
  String get profileEditTitle => 'プロフィール編集';

  @override
  String get profileSetupTitle => 'プロフィールを整える';

  @override
  String get profileSetupDescription =>
      '写真とひとこと紹介で、ご近所に自分を知ってもらいましょう。あとで設定から変更できます。';

  @override
  String get profileSetupSkip => 'あとで';

  @override
  String get profileSetupContinue => '続ける';

  @override
  String get profileSaveFailed => 'プロフィールを保存できませんでした';

  @override
  String get profileSaveSucceeded => 'プロフィールを保存しました';

  @override
  String get profileChoosePhoto => '写真を選択';

  @override
  String get profileBioLabel => '自己紹介';

  @override
  String get safetyUnblockAction => 'ブロック解除';

  @override
  String get safetyUnblockSucceeded => 'ブロックを解除しました。';

  @override
  String get safetyUnblockFailed => 'ブロックを解除できませんでした。';

  @override
  String get safetyReportTitle => '報告';

  @override
  String get safetyReportFailed => '報告を送信できませんでした';

  @override
  String get safetyReportDetailLabel => '詳細（任意）';

  @override
  String get safetyReportDetailHint => '問題の内容を入力してください';

  @override
  String get safetyReportAction => '報告を送信';

  @override
  String get safetyReportReasonSpam => 'スパムまたは広告';

  @override
  String get safetyReportReasonAbuse => '暴言またはヘイトスピーチ';

  @override
  String get safetyReportReasonSexual => '性的なコンテンツ';

  @override
  String get safetyReportReasonViolence => '暴力または脅迫';

  @override
  String get safetyReportReasonOther => 'その他';

  @override
  String get safetyBlockedUsersTitle => 'ブロックしたユーザー';

  @override
  String get safetyBlockedUsersLoadFailed => 'ブロック一覧を読み込めませんでした';

  @override
  String get safetyBlockedUsersEmpty => 'ブロックしたユーザーはいません';

  @override
  String get accountSettingsTitle => 'アカウント設定';

  @override
  String get accountPasswordChange => 'パスワード変更';

  @override
  String get accountDelete => 'アカウント削除';

  @override
  String get accountDeleteSubtitle => 'アカウントとすべての記録がすぐに削除されます';

  @override
  String get accountDeleteFailed => 'アカウントを削除できませんでした。もう一度お試しください。';

  @override
  String get accountDeleteConfirmTitle => 'アカウントを削除しますか？';

  @override
  String get accountDeleteConfirmMessage =>
      'アカウントとともに以下がすべて削除され、元に戻せません。\n\n・プロフィールとプロフィール写真\n・投稿と写真\n・コメントとリアクション';

  @override
  String accountDeleteConfirmMessageCounted(int postCount, int commentCount) {
    return 'アカウントとともに以下がすべて削除され、元に戻せません。\n\n・プロフィールとプロフィール写真\n・投稿 $postCount件と写真\n・コメント $commentCount件とリアクション';
  }

  @override
  String get accountDeleteConfirmAction => 'アカウントを削除';

  @override
  String get passwordChangeTitle => 'パスワード変更';

  @override
  String get passwordChangeSucceeded => 'パスワードを変更しました';

  @override
  String get passwordChangeFailed => 'パスワードを変更できませんでした';

  @override
  String get passwordChangeNewLabel => '新しいパスワード';

  @override
  String get passwordChangeConfirmLabel => '新しいパスワード確認';

  @override
  String get passwordChangeAction => '変更';

  @override
  String get validationEmailRequired => 'メールアドレスを入力してください';

  @override
  String get validationEmailInvalid => '正しいメールアドレスを入力してください';

  @override
  String get validationPasswordRequired => 'パスワードを入力してください';

  @override
  String get validationPasswordTooShort => 'パスワードは8文字以上で入力してください';

  @override
  String get validationPasswordConfirmationRequired => 'パスワードをもう一度入力してください';

  @override
  String get validationPasswordMismatch => 'パスワードが一致しません';

  @override
  String get validationNicknameRequired => 'ニックネームを入力してください';

  @override
  String get validationNicknameTooShort => 'ニックネームは2文字以上で入力してください';

  @override
  String get validationNicknameTooLong => 'ニックネームは20文字以内で入力してください';

  @override
  String get validationOtpRequired => 'コードを入力してください';

  @override
  String get validationOtpInvalid => '6桁の数字を入力してください';

  @override
  String get failureNetwork => 'ネットワークに接続できません';

  @override
  String get failureAuth => '認証に失敗しました';

  @override
  String get failureForbidden => '権限がありません';

  @override
  String get failureNotFound => '対象が見つかりません';

  @override
  String get failureValidation => '入力内容を確認してください';

  @override
  String get failureServer => 'サーバーエラーが発生しました';

  @override
  String get failureUnknown => '不明なエラーが発生しました';

  @override
  String get failureInvalidCredentials => 'メールアドレスまたはパスワードが正しくありません';

  @override
  String get failureSignInFailed => 'ログインできませんでした';

  @override
  String get failureSignUpFailed => 'アカウントを作成できませんでした';

  @override
  String get failureEmailAlreadyRegistered => 'このメールアドレスはすでに登録されています';

  @override
  String get failureWeakPassword => 'より強いパスワードを設定してください';

  @override
  String get failureSamePassword => '現在と異なるパスワードを入力してください';

  @override
  String get failureOtpExpired => 'コードの有効期限が切れました。再度リクエストしてください';

  @override
  String get failureRateLimited => 'リクエストが多すぎます。しばらくしてからお試しください';

  @override
  String get failureDuplicateValue => 'この値はすでに使用されています';

  @override
  String get failureConstraintViolation => '入力内容が条件を満たしていません';

  @override
  String get failureReferencedTargetMissing => '参照先が存在しません';

  @override
  String get failureForbiddenOrDeleted => '権限がないか、対象が削除されています';

  @override
  String get failureNicknameLength => 'ニックネームは2〜20文字で入力してください';

  @override
  String get failureBioTooLong => '自己紹介は200文字以内で入力してください';

  @override
  String get failurePostContentLength => '投稿は1〜500文字で入力してください';

  @override
  String get failureCommentContentLength => 'コメントは1〜300文字で入力してください';

  @override
  String get failureUnsupportedReaction => '対応していないリアクションです';

  @override
  String get failureReportAlreadySubmitted => 'この項目はすでに報告済みです';

  @override
  String get failureReportDetailTooLong => '詳細は500文字以内で入力してください';

  @override
  String get failureReportSelfNotAllowed => '自分自身を報告することはできません';

  @override
  String get failureBlockSelfNotAllowed => '自分自身をブロックすることはできません';

  @override
  String get failureBlockAlreadyExists => 'このユーザーはすでにブロックされています';

  @override
  String get failureNestedReplyNotAllowed => '返信に返信することはできません';

  @override
  String get failureReplyToDeletedCommentNotAllowed => '削除されたコメントには返信できません';

  @override
  String get failureReplyParentPostMismatch => '親コメントは別の投稿に属しています';

  @override
  String get failureReplyParentMissing => '親コメントが存在しません';

  @override
  String get failureReportTargetMissing => '報告する対象が存在しません';

  @override
  String get failureReportOwnPostNotAllowed => '自分の投稿を報告することはできません';

  @override
  String get failureReportOwnCommentNotAllowed => '自分のコメントを報告することはできません';

  @override
  String get failureCommentNotAllowed => 'この投稿にはコメントできません';

  @override
  String get failureAuthenticationRequired => 'ログインが必要です';

  @override
  String get failureOperationInProgress => 'すでに処理中です';

  @override
  String get failureCommentsRangeInvalid => 'コメントの取得範囲が正しくありません';

  @override
  String get failureCommentCursorInvalid => 'コメントカーソルが正しくありません';

  @override
  String get failureCommentContentRequired => 'コメントを入力してください';

  @override
  String get failureCommentTooLong => 'コメントは300文字以内で入力してください';

  @override
  String get failureCommentDeleteTargetMissing => '削除するコメントが見つかりません';

  @override
  String get failureRoomTitleRequired => 'ルーム名を入力してください';

  @override
  String get failureRoomTitleTooLong => 'ルーム名は30文字以内で入力してください';

  @override
  String get failureRoomDescriptionTooLong => '説明は200文字以内で入力してください';

  @override
  String get failureRoomMemberLimitInvalid => '定員は2〜500人で設定してください';

  @override
  String get failureRoomNicknameTooShort => 'ルームでの名前は2文字以上で入力してください';

  @override
  String get failureRoomNicknameTooLong => 'ルームでの名前は20文字以内で入力してください';

  @override
  String get failureMessageContentRequired => 'メッセージを入力してください';

  @override
  String get failureMessageTooLong => 'メッセージは1000文字以内で入力してください';

  @override
  String get failureFeedRangeInvalid => 'フィードの取得範囲が正しくありません';

  @override
  String get failureFeedCursorInvalid => 'フィードカーソルが正しくありません';

  @override
  String get failureFeedNotLoaded => '先に一覧を読み込んでください';

  @override
  String get failurePostNotFound => '投稿が見つかりません';

  @override
  String get failureMessageCursorInvalid => 'メッセージカーソルが正しくありません';

  @override
  String get failureRoomCursorInvalid => 'ルームカーソルが正しくありません';

  @override
  String get failurePostIdRequired => '投稿IDが必要です';

  @override
  String get failurePostContentRequired => '投稿内容を入力してください';

  @override
  String get failurePostTooLong => '投稿は500文字以内で入力してください';

  @override
  String get failurePostImageLimit => '写真は5枚まで添付できます';

  @override
  String get failureAvatarUploadFailed => 'プロフィール写真をアップロードできませんでした。';

  @override
  String get failureInvalidData => '正しくないデータを受信しました';

  @override
  String get reactionLike => 'いいね';

  @override
  String get reactionDislike => 'よくないね';

  @override
  String avatarSemanticsLabel(String nickname) {
    return '$nicknameさんのプロフィール写真';
  }

  @override
  String get feedTabAll => 'すべて';

  @override
  String get feedTabFollowing => 'フォロー中';

  @override
  String get feedFollowingEmptyMessage => 'フォロー中の人がいません';

  @override
  String get feedFollowingEmptyDescription => '気になる人をフォローすると、ここに投稿が集まります。';

  @override
  String get feedFollowingEmptyAction => 'みんなの投稿を見る';

  @override
  String get followAction => 'フォロー';

  @override
  String get followFollowingAction => 'フォロー中';

  @override
  String get followMutualAction => '相互フォロー';

  @override
  String get followFailed => 'フォローできませんでした';

  @override
  String get followUnfollowFailed => 'フォローを解除できませんでした';

  @override
  String get followFollowersLabel => 'フォロワー';

  @override
  String get followFollowingsLabel => 'フォロー中';

  @override
  String get followFollowersTitle => 'フォロワー';

  @override
  String get followFollowingsTitle => 'フォロー中';

  @override
  String get followFollowersEmpty => 'まだフォロワーがいません';

  @override
  String get followFollowingsEmpty => 'まだ誰もフォローしていません';

  @override
  String get followListLoadFailed => 'リストを読み込めませんでした';

  @override
  String get failureFollowUserIdRequired => 'ユーザーIDが必要です';

  @override
  String get failureFollowRangeInvalid => 'フォロー一覧の取得範囲が正しくありません';

  @override
  String get failureFollowCursorInvalid => 'フォロー一覧のカーソルが正しくありません';

  @override
  String get failureFollowBlocked => '現在このアカウントはフォローできません';

  @override
  String get failureRoomFull => 'このルームは満員です';

  @override
  String get failureRoomNotFound => 'このルームは存在しません';

  @override
  String get failureDirectChatNotAllowed => '現在この会話を開始できません';

  @override
  String get failureDirectChatSelfNotAllowed => '自分自身とは会話できません';

  @override
  String get failureChatSendNotAllowed => '現在メッセージを送信できません';

  @override
  String get failureReportOwnMessageNotAllowed => '自分のメッセージは報告できません';

  @override
  String get failureTradeSessionAlreadyActive => '進行中のセッションがあります';

  @override
  String get failureTradeSessionNotFound => 'セッションが見つかりません';

  @override
  String get failureTradeSessionFinished => 'すでに終了したセッションです';

  @override
  String get failureTradeInsufficientCash => '残高が不足しています';

  @override
  String get failureTradeInsufficientQuantity => '保有数量が不足しています';

  @override
  String get failureTradeQuantityInvalid => '数量は0より大きくなければなりません';

  @override
  String get failureTradeSessionNotShareable => '終了したセッションのみ共有できます';

  @override
  String get failureCommuteNotConfigured => '自宅駅と勤務先駅を先に設定してください';

  @override
  String get failureLocationPermissionDenied => '位置情報の権限を利用できません';

  @override
  String get failureLocationServiceDisabled => '位置情報サービスがオフになっています';

  @override
  String get failureLocationStreamFailed => '位置情報を受け取れていません';

  @override
  String get failureLocationTimeout => '現在地を取得できませんでした';

  @override
  String get failureRouteSearchFailed => '通勤経路を検索できませんでした';

  @override
  String get tradeHomeTitle => '模擬投資';

  @override
  String get tradeStart => '新しい回を始める';

  @override
  String get tradeResume => '続きから';

  @override
  String tradeStepOf(int step, int total) {
    return '$step / $total';
  }

  @override
  String get tradeEquity => '評価額';

  @override
  String get tradePastSessions => 'これまでの回';

  @override
  String get tradeEmptyTitle => 'まだ遊んだ回がありません';

  @override
  String get tradeEmptyDescription => '過去のチャートを1日ずつ進めながら売買してみましょう';

  @override
  String get tradeResultTitle => '結果';

  @override
  String get tradeReturn => '収益率';

  @override
  String get tradeBuyHold => '保有し続けた場合';

  @override
  String get tradeMaxDrawdown => '最大ドローダウン';

  @override
  String get tradeCount => '売買回数';

  @override
  String tradeCountValue(int count) {
    return '$count回';
  }

  @override
  String tradeBeatBuyHold(String diff) {
    return '保有より$diff良い結果です';
  }

  @override
  String tradeLostToBuyHold(String diff) {
    return '保有より$diff劣る結果です';
  }

  @override
  String get tradeResultNotReady => 'まだ終わっていない回です';

  @override
  String get tradeShare => '共有する';

  @override
  String tradeCardBuyHold(String pct) {
    return '保有のみ $pct';
  }

  @override
  String tradeCardMaxDrawdown(String pct) {
    return '最大ドローダウン $pct';
  }

  @override
  String tradeCardCount(int count) {
    return '売買 $count回';
  }

  @override
  String get tradeSessionTitle => '模擬投資';

  @override
  String get tradeFinishNow => '清算して終了';

  @override
  String get tradeFinishConfirmTitle => '今すぐ終了しますか？';

  @override
  String get tradeFinishConfirmMessage => '保有数量を現在価格ですべて売却して結果を表示します。取り消せません。';

  @override
  String get tradeCash => '現金';

  @override
  String get tradeQuantity => '保有数量';

  @override
  String get tradeCurrentReturn => '現在の収益率';

  @override
  String get tradeCurrentPrice => '現在価格';

  @override
  String tradeChartSemantics(
    int visibleCount,
    int totalCount,
    String currentPrice,
  ) {
    return '全$totalCount本中$visibleCount本を表示、現在価格$currentPrice';
  }

  @override
  String tradeChartEmptySemantics(int totalCount) {
    return 'まだローソク足は表示されていません。全$totalCount本';
  }

  @override
  String get tradeBuy => '買う';

  @override
  String get tradeSell => '売る';

  @override
  String get tradeNextDay => '次の日';

  @override
  String get tradeByAmount => '金額';

  @override
  String get tradeByQuantity => '数量';

  @override
  String get tradeExpectedQuantity => '予想数量';

  @override
  String get tradeExpectedProceeds => '予想受取額';

  @override
  String get tradeFee => '手数料';

  @override
  String get tradeRemainingCash => '注文後の現金';

  @override
  String get tradeRemainingQuantity => '注文後の保有数量';

  @override
  String get tradeConfirmOrder => '注文する';

  @override
  String get tradeInvalidNumber => '有効な数値を入力してください';

  @override
  String get tradeQuantityMustBePositive => '0より大きい値を入力してください';

  @override
  String get tradeOrderPlaced => '注文が約定しました';

  @override
  String tradeFractionLabel(int pct) {
    return '$pct%';
  }

  @override
  String get commuteSettingsTitle => '通勤設定';

  @override
  String get commuteSettingsDescription => '自宅と職場の近くの駅を選択してください';

  @override
  String get commuteHomeStation => '自宅の駅';

  @override
  String get commuteWorkStation => '職場の駅';

  @override
  String get commuteStationNotSet => '駅を選択してください';

  @override
  String get commuteStationSearchTitle => '駅を検索';

  @override
  String get commuteStationSearchHint => '駅名を入力してください';

  @override
  String get commuteStationSearchPrompt => '駅名で検索してください';

  @override
  String get commuteStationSearchEmpty => '駅が見つかりません';

  @override
  String get commuteAppTitle => '通勤時間';

  @override
  String get commuteDirectionToWork => '出勤';

  @override
  String get commuteDirectionToHome => '帰宅';

  @override
  String get commuteCurrentLocationOrigin => '現在地から';

  @override
  String get commuteHomeFallbackOrigin => '自宅から · 位置情報を取得できませんでした';

  @override
  String get commuteWorkFallbackOrigin => '職場から · 位置情報を取得できませんでした';

  @override
  String get commuteModeSubway => '地下鉄';

  @override
  String get commuteModeBus => 'バス';

  @override
  String get commuteModeBest => '最適';

  @override
  String commuteDurationMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String commuteTransferCount(int count) {
    return '乗換 $count回';
  }

  @override
  String get commuteSettingsRequiredTitle => '通勤駅の設定が必要です';

  @override
  String get commuteSettingsRequiredDescription => '自宅と職場の駅を先に選択してください';

  @override
  String get commuteOpenSettings => '設定する';

  @override
  String get commuteOpenSettingsTooltip => '通勤設定';

  @override
  String get walkAppTitle => 'Life Log';

  @override
  String get walkToday => '今日';

  @override
  String walkStepsCount(String steps) {
    return '$steps 歩';
  }

  @override
  String walkGoalOf(String goal) {
    return '目標 $goal';
  }

  @override
  String walkGoalRemaining(String steps) {
    return '目標まで $steps';
  }

  @override
  String walkGoalExceeded(String steps) {
    return '目標より $steps 多く歩きました';
  }

  @override
  String get walkGoalReached => '達成';

  @override
  String walkGoalDaysReached(int reached, int total) {
    return '達成 $reached/$total日';
  }

  @override
  String walkGoalOfPercent(int percent) {
    return '目標の $percent%';
  }

  @override
  String walkGoalRingSemantics(String steps, String goal, int percent) {
    return '今日 $steps、目標 $goal の $percent%';
  }

  @override
  String walkTodayCompactGoal(String goal, int percent) {
    return '目標 $goal · $percent%';
  }

  @override
  String get walkTodayExpand => '広げる';

  @override
  String get walkGoalLine => '目標';

  @override
  String get walkSettingsStepGoal => '1日の目標';

  @override
  String get walkSettingsStepGoalSection => '目標';

  @override
  String get walkSettingsStepGoalSave => '保存';

  @override
  String get walkTabWeek => '週間';

  @override
  String get walkTabMonth => '月間';

  @override
  String get walkTabHistory => '記録';

  @override
  String get walkTotalSteps => '合計';

  @override
  String get walkAverageSteps => '1日平均';

  @override
  String get walkPreviousPeriod => '前へ';

  @override
  String get walkNextPeriod => '次へ';

  @override
  String get walkHealthConnectMissing => 'Health Connect が必要です';

  @override
  String get walkHealthConnectMissingDescription =>
      'ヘルスアプリが Health Connect に記録した歩数を読み取ります';

  @override
  String get walkInstall => 'インストール';

  @override
  String get walkHealthConnectUpdate => 'Health Connect をアップデートしてください';

  @override
  String get walkUpdate => 'アップデート';

  @override
  String get walkPermissionNeeded => '歩数を読み取る許可が必要です';

  @override
  String get walkPermissionDescription => '歩数を読み取るだけで、保存や送信はしません';

  @override
  String get walkGrantPermission => '許可する';

  @override
  String get walkOpenSettings => '設定を開く';

  @override
  String get walkLoadFailed => '記録を読み込めませんでした';

  @override
  String get walkAlarmDefaultTitle => 'アラーム';

  @override
  String get walkAlarmStop => 'アラームを止める';

  @override
  String walkAlarmSnooze(int minutes) {
    return '$minutes分後に再通知';
  }

  @override
  String get walkReminderSoonTitle => 'まもなくアラームが鳴ります';

  @override
  String walkReminderSoonBody(String time, String label) {
    return '$time $label';
  }

  @override
  String get walkReminderTurnOffOnce => '今回だけオフ';

  @override
  String get walkReminderHolidayTitle => '祝日に鳴るアラーム';

  @override
  String walkReminderHolidayBody(String date, String name, String time) {
    return '$date $timeのアラームは祝日に鳴ります';
  }

  @override
  String walkReminderHolidayBodyNoName(String date, String time) {
    return '$date $timeのアラームは祝日に鳴ります';
  }

  @override
  String get walkReminderSkip => '次のアラームをスキップ';

  @override
  String get walkReminderRing => '鳴らす';

  @override
  String get walkAlarmRingSettings => '鳴動設定';

  @override
  String get walkAlarmSoundSettings => 'サウンド';

  @override
  String get walkAlarmSettingOn => 'オン';

  @override
  String get walkAlarmSettingOff => 'オフ';

  @override
  String get walkAlarmVolume => '音量';

  @override
  String walkAlarmPercent(int percent) {
    return '$percent%';
  }

  @override
  String get walkAlarmFade => 'だんだん大きく';

  @override
  String get walkAlarmFadeOff => 'オフ';

  @override
  String walkAlarmSeconds(int seconds) {
    return '$seconds秒';
  }

  @override
  String get walkAlarmSnoozeInterval => 'スヌーズ間隔';

  @override
  String get walkAlarmSnoozeLimit => 'スヌーズ回数';

  @override
  String get walkAlarmSnoozeUnlimited => '無制限';

  @override
  String walkAlarmTimes(int count) {
    return '$count回';
  }

  @override
  String get walkAlarmAutoStop => '自動停止';

  @override
  String get walkAlarmAutoStopNever => 'しない';

  @override
  String walkAlarmMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String get walkAlarmRemindBefore => '30分前に知らせる';

  @override
  String get walkAlarmRemindBeforeHint => '通知から今回だけオフにできます';

  @override
  String get walkAlarmSkipNext => '次のアラームをスキップ';

  @override
  String get walkAlarmUnskip => 'スキップを取り消す';

  @override
  String get walkAlarmSkipped => 'スキップ';

  @override
  String get walkAlarmHolidayChip => '祝日';

  @override
  String get walkSettingsHolidayReminder => '祝日のお知らせ';

  @override
  String get walkSettingsHolidaySection => '祝日';

  @override
  String get walkSettingsHolidayReminderDescription =>
      '繰り返しアラームが祝日に鳴るとき前日にお知らせします';

  @override
  String get walkSettingsHolidaySource => '祝日の情報元';

  @override
  String walkSettingsHolidaySourceDevice(String name) {
    return '端末のカレンダー: $name';
  }

  @override
  String get walkSettingsHolidaySourceDeviceUnnamed => '端末のカレンダー';

  @override
  String walkSettingsHolidaySourceBundled(String firstYear, String lastYear) {
    return '内蔵の表 $firstYear–$lastYear';
  }

  @override
  String get walkSettingsCalendarGranted => 'カレンダー許可済み';

  @override
  String get walkSettingsCalendarNeedsPermission => 'カレンダーの許可が必要 ›';

  @override
  String get walkShellTabDiary => '日記';

  @override
  String get walkDiaryDailyStoryTitle => '日常';

  @override
  String get walkDiarySeeAll => 'すべて見る';

  @override
  String get walkDiaryAllStories => 'すべてのストーリー';

  @override
  String get walkDiaryPastStories => '過去のストーリー';

  @override
  String get walkDiaryPlayFromStart => '最初から見る';

  @override
  String get walkDiaryPlay => '▶ 見る';

  @override
  String walkDiaryStoryStats(int entries, int photos) {
    return '記録 $entries · 写真 $photos';
  }

  @override
  String get walkDiaryEmpty => 'まだ記録がありません';

  @override
  String get walkDiaryEmptyHint => '＋ をタップして最初の記録を残しましょう';

  @override
  String get walkDiaryToday => '今日';

  @override
  String get walkDiaryYesterday => '昨日';

  @override
  String get walkDiaryNow => 'たった今';

  @override
  String get walkDiaryOngoing => '進行中';

  @override
  String walkDiaryStoryPeriod(String start, String end) {
    return '$start〜$end';
  }

  @override
  String get walkDiaryShowMore => 'もっと見る';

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
  String get walkDiaryLoadError => '記録を読み込めませんでした';

  @override
  String get walkAlarmEmpty => 'アラームがありません';

  @override
  String get walkAlarmEmptyDescription => '＋をタップして目覚ましを追加しましょう';

  @override
  String get walkAlarmLongPressHint => 'アラームを長押しすると複製・スキップ・削除ができます';

  @override
  String get walkAlarmSoundDefaultSection => 'デフォルト';

  @override
  String get walkAlarmAdd => 'アラームを追加';

  @override
  String get walkAlarmNextTitle => '次のアラーム';

  @override
  String walkAlarmIn(String duration) {
    return '$duration後';
  }

  @override
  String get walkAlarmNoneEnabled => 'オンのアラームはありません';

  @override
  String get walkAlarmNoneScheduled => '予約されたアラームはありません';

  @override
  String get walkAlarmNoneScheduledHint => '権限を確認してください';

  @override
  String get walkAlarmLoadFailed => 'アラームを読み込めませんでした';

  @override
  String get walkAlarmDayToday => '今日';

  @override
  String get walkAlarmDayTomorrow => '明日';

  @override
  String walkAlarmRingsIn(String duration) {
    return '$duration後に鳴ります';
  }

  @override
  String get walkAlarmSavedPausedOut => 'アラームを休む期間なので鳴りません';

  @override
  String get walkAlarmPausedOutRow => '休み中';

  @override
  String walkAlarmDurationMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String walkAlarmDurationHours(int hours) {
    return '$hours時間';
  }

  @override
  String walkAlarmDurationHoursMinutes(int hours, int minutes) {
    return '$hours時間$minutes分';
  }

  @override
  String walkAlarmDurationDays(int days) {
    return '$days日';
  }

  @override
  String walkAlarmDurationDaysHours(int days, int hours) {
    return '$days日$hours時間';
  }

  @override
  String get walkAlarmPermissionWarning => 'アラームが鳴らない可能性があります';

  @override
  String get walkAlarmPermissionWarningAction => 'アラーム設定で権限を確認してください';

  @override
  String get walkAlarmRepeatDaily => '毎日';

  @override
  String get walkAlarmRepeatWeekdays => '平日';

  @override
  String get walkAlarmRepeatWeekends => '週末';

  @override
  String get walkAlarmRepeatOnce => '1回';

  @override
  String get walkAlarmEdit => 'アラームを編集';

  @override
  String get walkAlarmSound => 'アラーム音';

  @override
  String get walkAlarmSoundSystem => 'システムのデフォルト';

  @override
  String get walkAlarmSoundBundledSection => 'アプリのサウンド';

  @override
  String get walkAlarmSoundDeviceSection => '端末のアラーム音';

  @override
  String get walkAlarmSoundBeep => 'ビープ';

  @override
  String get walkAlarmSoundMorning => '朝のチャイム';

  @override
  String get walkAlarmSoundMarimba => 'マリンバ';

  @override
  String get walkAlarmSoundClassic => 'クラシックベル';

  @override
  String get walkAlarmSoundBirds => '鳥のさえずり';

  @override
  String get walkAlarmSoundSelect => '選択';

  @override
  String get walkAlarmSoundDeviceUnavailable => '端末のアラーム音を読み込めませんでした';

  @override
  String get walkAlarmSoundImportFailed => 'このアラーム音は使えません';

  @override
  String get walkAlarmSoundFileSection => 'マイファイル';

  @override
  String get walkAlarmSoundPickFile => 'ファイルから選ぶ';

  @override
  String get walkAlarmSoundFileDefaultTitle => 'マイファイル';

  @override
  String get walkAlarmSoundFileFailed => 'このファイルはアラーム音に使えません';

  @override
  String walkAlarmDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'アラームを$count件削除しました',
    );
    return '$_temp0';
  }

  @override
  String get walkAlarmUndo => '元に戻す';

  @override
  String walkAlarmRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'アラームを$count件元に戻しました',
    );
    return '$_temp0';
  }

  @override
  String get walkAlarmRestoredExpired => '時刻を過ぎたアラームはオフのまま元に戻しました';

  @override
  String get walkAlarmRestoredUnscheduled =>
      'アラームは元に戻しましたが、予約できませんでした。アプリを開き直すともう一度予約します';

  @override
  String get walkAlarmRestoreFailed => 'アラームを元に戻せませんでした';

  @override
  String get walkAlarmDuplicate => '複製';

  @override
  String get walkAlarmPause => 'アラームを休む';

  @override
  String get walkAlarmPauseDescription => '選んだ期間はすべてのアラームが鳴りません。スイッチはそのままです。';

  @override
  String get walkAlarmPauseToday => '今日だけ';

  @override
  String get walkAlarmPauseUntilTomorrow => '明日まで';

  @override
  String get walkAlarmPauseWeekend => '今週末';

  @override
  String get walkAlarmPausePickDates => '日付を選ぶ';

  @override
  String walkAlarmPausedUntil(String until) {
    return '$untilまでアラームを休みます';
  }

  @override
  String walkAlarmPausedRange(String from, String until) {
    return '$fromから$untilまでアラームを休みます';
  }

  @override
  String get walkAlarmPauseStop => '休むのをやめる';

  @override
  String get walkAlarmHistory => '鳴動履歴';

  @override
  String get walkAlarmHistoryEmpty => 'まだ履歴がありません';

  @override
  String get walkAlarmHistoryEmptyHint => 'アラームが鳴って止まると、ここに30日間残ります';

  @override
  String get walkAlarmHistoryLoadFailed => '履歴を読み込めませんでした';

  @override
  String walkAlarmHistoryRang(String time) {
    return '$time 鳴動';
  }

  @override
  String walkAlarmHistorySnoozes(int count) {
    return 'スヌーズ $count回';
  }

  @override
  String walkAlarmHistoryStopped(String time) {
    return '$time 停止';
  }

  @override
  String walkAlarmHistoryAutoStopped(String time) {
    return '$time 自動停止';
  }

  @override
  String get walkAlarmHistoryDeleted => '削除したアラーム';

  @override
  String get walkAlarmSaveFailed => 'アラームを保存できませんでした';

  @override
  String get walkAlarmKindTitle => 'どんなアラームにしますか';

  @override
  String get walkAlarmKindOneShot => '1回';

  @override
  String get walkAlarmKindOneShotHint => '今から指定した時間後に鳴ります';

  @override
  String get walkAlarmKindRepeat => '繰り返し';

  @override
  String get walkAlarmKindRepeatHint => '選んだ曜日ごとに鳴ります';

  @override
  String get walkAlarmNewOneShot => '1回のアラーム';

  @override
  String get walkAlarmNewRepeat => '繰り返しアラーム';

  @override
  String walkAlarmAfter(String duration) {
    return '$duration後';
  }

  @override
  String walkAlarmRingsAtChip(String time) {
    return '$timeに鳴ります';
  }

  @override
  String walkAlarmWheelHourSemantics(int hour) {
    return '$hour時';
  }

  @override
  String walkAlarmAddHour(int hours) {
    return '+$hours時間';
  }

  @override
  String walkAlarmAddMinutes(int minutes) {
    return '+$minutes分';
  }

  @override
  String get walkAlarmReset => 'リセット';

  @override
  String get walkAlarmNeedTime => '時間を追加してください';

  @override
  String get walkAlarmNeedDays => '曜日を選んでください';

  @override
  String get walkAlarmPickTimeConfirm => 'この時刻にする';

  @override
  String get walkAlarmPresetEveryday => '毎日';

  @override
  String get walkAlarmPresetWeekdays => '平日';

  @override
  String get walkAlarmPresetWeekend => '週末';

  @override
  String get walkAlarmTitle => 'タイトル';

  @override
  String get walkAlarmTitleHint => '例: 出勤';

  @override
  String get walkAlarmAiFillHint => '例: 平日の朝7時に出勤';

  @override
  String walkChatAlarmFormOpen(String summary) {
    return 'アラームの作成を開く — $summary';
  }

  @override
  String walkChatAlarmFormSaved(String summary) {
    return '保存済み — $summary';
  }

  @override
  String get walkAlarmSilentWhenMuted => 'マナー・サイレントモードでは振動のみ';

  @override
  String get walkAlarmSilentWhenMutedHint => '端末がマナーやサイレントモードのときは音を出さず振動で知らせます';

  @override
  String walkAlarmOneShotRow(String remaining) {
    return '1回 · $remaining';
  }

  @override
  String get walkSettingsPermissions => '権限';

  @override
  String get walkSettingsNotification => '通知';

  @override
  String get walkSettingsNotificationDescription => 'アラーム通知と停止ボタンを表示します';

  @override
  String get walkSettingsExactAlarm => 'アラームとリマインダー';

  @override
  String get walkSettingsExactAlarmDescription => '設定した時刻ちょうどに鳴ります';

  @override
  String get walkSettingsFullScreen => '全画面通知';

  @override
  String get walkSettingsFullScreenDescription => 'ロック画面にアラーム画面を表示します';

  @override
  String get walkSettingsHealthConnect => 'ヘルスコネクト';

  @override
  String get walkSettingsHealthConnectDescription => '歩数の記録を読み取ります';

  @override
  String get walkSettingsGranted => '許可済み';

  @override
  String get walkSettingsNeedsPermission => '許可が必要 ›';

  @override
  String get walkSettingsNeedsInstall => 'インストールが必要 ›';

  @override
  String get walkSettingsNeedsUpdate => 'アップデートが必要 ›';

  @override
  String get walkSettingsThemeSystem => 'システム設定';

  @override
  String get walkSettingsThemeLight => 'ライト';

  @override
  String get walkSettingsThemeDark => 'ダーク';

  @override
  String get failureWalkDogRequired => '一緒に散歩した犬を選んでください';

  @override
  String get failureWalkTrackingAlreadyActive => 'すでに散歩が進行中です';

  @override
  String get failureWalkNotFound => '散歩の記録が見つかりません';

  @override
  String get failureWalkPhotoSaveFailed => '写真を保存できませんでした';

  @override
  String get failureDogNameRequired => '犬の名前を入力してください';

  @override
  String get failureModakProfileRequired => 'モダックを使う前にプロフィールを保存してください';

  @override
  String get failureAgeConfirmationRequired => '14歳以上の方のみ登録できます';

  @override
  String get failureInterestInvalid => '存在しない趣味です';

  @override
  String get failureInterestLimitExceeded => '趣味は10個まで選べます';

  @override
  String get failureModakBioTooLong => '自己紹介は150文字以内で入力してください';

  @override
  String get failureRegionTooLong => '地域は30文字以内で入力してください';

  @override
  String get failureGroupNameLength => 'グループ名は2〜30文字で入力してください';

  @override
  String get failureGroupDescriptionTooLong => 'グループの紹介は500文字以内で入力してください';

  @override
  String get failureGroupRegionLength => 'グループの地域は1〜30文字で入力してください';

  @override
  String get failureGroupInterestRequired => '趣味を選んでください';

  @override
  String get failureGroupMemberLimitInvalid => '定員は3〜100人で設定してください';

  @override
  String get failureGroupLimitBelowMembers => '定員を現在の人数より少なくできません';

  @override
  String get failureGroupFull => 'このグループは満員です';

  @override
  String get failureGroupClosed => 'このグループは閉じられています';

  @override
  String get failureGroupBanned => 'このグループには参加できません';

  @override
  String get failureGroupApprovalRequired => 'このグループは参加に承認が必要です';

  @override
  String get failureGroupOwnerCannotLeave => 'ホストは退出できません。グループを閉じてください';

  @override
  String get failureGroupNotMember => 'グループのメンバーだけができます';

  @override
  String get failureKickSelfNotAllowed => '自分自身は退出させられません';

  @override
  String get failureEventTitleLength => 'タイトルは2〜40文字で入力してください';

  @override
  String get failureEventDescriptionTooLong => '説明は500文字以内で入力してください';

  @override
  String get failureEventPlaceLength => '場所は1〜60文字で入力してください';

  @override
  String get failureEventCapacityInvalid => '定員は2〜100人で設定してください';

  @override
  String get failureEventStartsTooSoon => '開始時刻は今から10分後以降にしてください';

  @override
  String get failureEventStartsInPast => 'すでに過ぎた時刻です';

  @override
  String get failureEventFull => 'このイベントは満員です';

  @override
  String get failureEventStarted => 'このイベントはすでに始まっています';

  @override
  String get failureEventCanceled => 'このイベントは中止されました';

  @override
  String get failureReportDetailRequired => '「その他」の理由を入力してください';

  @override
  String get failureGroupCoverUploadFailed => 'カバー写真をアップロードできませんでした';

  @override
  String get failureImagePrepareFailed => '写真を準備できませんでした。別の写真を選んでください';

  @override
  String get failureContactsLoadFailed => '連絡先を読み込めませんでした';

  @override
  String get failurePersonNameLength => '名前は1〜30文字で入力してください';

  @override
  String get failurePersonPhoneTaken => 'この番号は登録済みです';

  @override
  String get failurePersonPhoneInvalid => '電話番号を確認してください';

  @override
  String get failureRecordPersonRequired => '相手を選んでください';

  @override
  String get failureRecordTitleLength => '名前は1〜200文字で入力してください';

  @override
  String get failureRecordAmountRequired => '金額を入力してください';

  @override
  String get failureRecordTypeNameLength => '種類の名前は1〜12文字で入力してください';

  @override
  String get failureRecordTypeNameTaken => 'この種類は既にあります';

  @override
  String get failureRecordTypeInUse => '行事がある種類は削除できません';

  @override
  String get failureRecordTypeBuiltin => '基本の種類は変更・削除できません';

  @override
  String get failureRecordTypeLastVisible => '少なくとも1つの種類を表示してください';

  @override
  String get failureNoteBodyLength => 'メモは1〜200文字で入力してください';

  @override
  String get failureIdeaAlreadyRecorded => 'このアイデアは記録済みです';

  @override
  String get failureOccasionDateInvalid => '日付を確認してください';

  @override
  String get failureOccasionTitleRequired => '記念日の名前は1〜30文字で入力してください';

  @override
  String get failureOccasionBirthdayTaken => '誕生日は1人につき1つまでです';

  @override
  String get failureGiveEntryEmpty => '金額か品物の名前を入力してください';

  @override
  String get failureGiveEventTitleLength => '行事の名前は1〜50文字で入力してください';

  @override
  String get pawlogAppTitle => 'pawlog';

  @override
  String get walkDogListTitle => 'わんちゃん';

  @override
  String get walkDogListEmptyTitle => '登録されたわんちゃんがいません';

  @override
  String get walkDogListEmptyMessage => '一緒に散歩するわんちゃんを登録してください';

  @override
  String get walkDogAddAction => 'わんちゃんを追加';

  @override
  String get walkDogNewTitle => 'わんちゃんの登録';

  @override
  String get walkDogEditTitle => 'わんちゃんの編集';

  @override
  String get walkDogNameLabel => '名前';

  @override
  String get walkDogBreedLabel => '犬種';

  @override
  String get walkDogBirthdayLabel => '誕生日';

  @override
  String get walkDogBirthdayUnset => '未設定';

  @override
  String get walkDogPhotoChange => '写真を変更';

  @override
  String get walkDogSaveAction => '保存';

  @override
  String get walkDogDeleteAction => '削除';

  @override
  String get walkDogDeleteConfirmTitle => 'わんちゃんを削除しますか？';

  @override
  String get walkDogDeleteConfirmMessage => '散歩の記録は残り、記録からこのわんちゃんだけが外れます。';

  @override
  String get walkActiveTitle => '散歩中';

  @override
  String get walkReadyTitle => '散歩の準備';

  @override
  String get walkSelectDogs => '一緒に歩くわんちゃん';

  @override
  String get walkStart => '散歩を始める';

  @override
  String get walkStop => '散歩を終える';

  @override
  String get walkStopConfirmTitle => '散歩を終えますか？';

  @override
  String get walkStopConfirmMessage => '記録を止めて保存画面に移動します。';

  @override
  String get walkElapsedLabel => '時間';

  @override
  String get walkDistanceLabel => '距離';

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
    return '$minutes分';
  }

  @override
  String get walkDurationUnderMinute => '1分未満';

  @override
  String walkDurationHours(int hours) {
    return '$hours時間';
  }

  @override
  String walkDurationHoursMinutes(int hours, int minutes) {
    return '$hours時間$minutes分';
  }

  @override
  String get walkTrackingNotificationTitle => '散歩を記録しています';

  @override
  String get walkTrackingNotificationText => 'アプリを閉じても経路は記録され続けます';

  @override
  String get walkActiveNoDogsTitle => 'まずわんちゃんを登録してください';

  @override
  String get walkActiveNoDogsMessage => '散歩にはわんちゃんが1匹以上必要です';

  @override
  String get walkOpenDogsAction => 'わんちゃんを登録する';

  @override
  String get walkLocationDeniedHint => '設定で位置情報の権限を許可してからもう一度お試しください';

  @override
  String get walkLocationLostHint => '散歩の記録は続いています。再試行すると位置情報を受け取り直します';

  @override
  String get walkLocationServiceHint => '位置情報サービスをオンにしてからもう一度お試しください';

  @override
  String get walkOpenLocationSettings => '位置情報の設定を開く';

  @override
  String get walkLocating => '位置情報を探しています…';

  @override
  String get walkEditNewTitle => '散歩を保存';

  @override
  String get walkEditTitle => '散歩を編集';

  @override
  String get walkMemoLabel => 'メモ';

  @override
  String get walkMemoHint => '今日の散歩はどうでしたか？';

  @override
  String get walkPhotosLabel => '写真';

  @override
  String get walkAddPhoto => '写真を追加';

  @override
  String get walkRemovePhoto => '写真を削除';

  @override
  String get walkAddPhotoFromGallery => 'アルバムから選ぶ';

  @override
  String get walkAddPhotoFromCamera => 'カメラで撮る';

  @override
  String get walkPhotoLimitReached => '写真は最大10枚まで添付できます';

  @override
  String get walkDiscard => '破棄';

  @override
  String get walkDiscardConfirmTitle => 'この散歩を破棄しますか？';

  @override
  String get walkDiscardConfirmMessage => 'ルートと添付した写真がすべて削除されます。';

  @override
  String get walkNoSessionToSave => '保存する散歩がありません';

  @override
  String get walkBackToFeed => 'フィードに戻る';

  @override
  String get walkDetailTitle => '散歩の記録';

  @override
  String get walkEdit => '編集';

  @override
  String get walkDeleteConfirmTitle => '散歩の記録を削除しますか？';

  @override
  String get walkDeleteConfirmMessage => 'ルートと写真も一緒に削除されます。';

  @override
  String get walkNoTrack => '記録されたルートがありません';

  @override
  String get walkDogsLabel => '一緒に歩いたわんちゃん';

  @override
  String get walkDateLabel => '日付';

  @override
  String get walkFeedEmptyTitle => '最初の散歩を始めましょう';

  @override
  String get walkFeedEmptyMessage => '散歩を終えると、ここに記録が貯まります';

  @override
  String get walkFeedEmptyActiveTitle => '最初の散歩がもうすぐここに表示されます';

  @override
  String get walkFeedEmptyActiveMessage => '上のバナーから散歩を終えて保存してください';

  @override
  String get walkContinue => '散歩を続ける';

  @override
  String get walkInProgressBanner => '散歩中です · タップして戻る';

  @override
  String get walkUnsavedBanner => '保存していない散歩があります · タップして保存';

  @override
  String get walkOpenDogsTooltip => 'わんちゃん';

  @override
  String get walkLockTitle => '日記はロックされています';

  @override
  String get walkLockEnterPin => '4桁のPINを入力してください';

  @override
  String get walkLockEnterPattern => 'パターンを描いてください';

  @override
  String get walkLockWrong => '違います。もう一度お試しください';

  @override
  String walkLockBlocked(int seconds) {
    return '$seconds秒後にもう一度お試しください';
  }

  @override
  String walkLockBlockedLong(int hours, int minutes) {
    return '本人確認に失敗しました。$hours時間$minutes分後にもう一度お試しください';
  }

  @override
  String get walkLockForgot => '忘れました';

  @override
  String get walkLockDeviceReason => '日記のロックを再設定するには本人確認が必要です';

  @override
  String get walkLockDeviceUnavailable => '今は本人確認を使えません。スマホの画面ロック設定を確認してください';

  @override
  String get walkLockPinDelete => '削除';

  @override
  String get walkLockSetupTitle => '日記のロック';

  @override
  String get walkLockSetupChoose => 'ロック方法を選んでください';

  @override
  String get walkLockSetupPin => '4桁のPIN';

  @override
  String get walkLockSetupPattern => 'パターン';

  @override
  String walkLockSetupInUse(String method) {
    return '$method（使用中）';
  }

  @override
  String get walkLockSetupOff => 'ロックをオフにする';

  @override
  String get walkLockSetupVerify => '今のPIN・パターンを入力してください';

  @override
  String get walkLockSetupNewPin => '新しい4桁のPINを入力してください';

  @override
  String get walkLockSetupNewPattern => '4つ以上の点をつないで新しいパターンを描いてください';

  @override
  String get walkLockSetupConfirm => '確認のためもう一度入力してください';

  @override
  String get walkLockSetupMismatch => '最初の入力と違います。最初からやり直してください';

  @override
  String get walkLockSetupTooShort => '4つ以上の点をつないでください';

  @override
  String get walkLockSetupPinInvalid => '4桁の数字を入力してください';

  @override
  String get walkLockSetupSaved => '日記のロック設定を保存しました';

  @override
  String get walkLockNeedsScreenLock => '日記のロックをオンにするには、先にスマホの画面ロックを設定してください';

  @override
  String get walkLockOpenScreenLockSettings => '画面ロックの設定を開く';

  @override
  String get walkDiaryEditorNewTitle => '新しい記録';

  @override
  String get walkDiaryEditorEditTitle => '記録を編集';

  @override
  String get walkDiaryEditorPost => '投稿';

  @override
  String get walkDiaryEditorSave => '保存';

  @override
  String get walkDiaryEditorClose => '閉じる';

  @override
  String walkDiaryEditorTimeNow(String when) {
    return '今 · $when';
  }

  @override
  String walkDiaryEditorDateTime(String date, String time) {
    return '$date $time';
  }

  @override
  String get walkDiaryEditorRevertTime => '投稿時刻に戻す';

  @override
  String get walkDiaryEditorPickTimeConfirm => '決定';

  @override
  String get walkDiaryEditorLocating => '位置を取得中…';

  @override
  String get walkDiaryEditorUnnamedPlace => '名前のない場所';

  @override
  String get walkDiaryEditorPhotoPlace => '写真を撮った場所';

  @override
  String get walkDiaryEditorRemoveLocation => '位置を外す';

  @override
  String get walkDiaryEditorPlaceHint => '場所の名前';

  @override
  String get walkDiaryEditorPickStory => 'ストーリーを選ぶ';

  @override
  String get walkDiaryEditorRemoveMedia => '外す';

  @override
  String get walkDiaryEditorPickGallery => 'アルバムから選ぶ';

  @override
  String get walkDiaryEditorTakePhoto => '写真を撮る';

  @override
  String get walkDiaryEditorTakeVideo => '動画を撮る';

  @override
  String get walkDiaryEditorBodyHint => '今日あったことを書いてみましょう';

  @override
  String get walkDiaryEditorTagHint => 'タグを追加';

  @override
  String get walkDiaryEditorDiscardTitle => '作成をやめますか?';

  @override
  String get walkDiaryEditorDiscardContent => '書いた内容は保存されません。';

  @override
  String get walkDiaryEditorDiscardConfirm => 'やめる';

  @override
  String get walkDiaryErrorEmptyEntry => '文章か写真・動画を入れてください';

  @override
  String get walkDiaryErrorFutureTime => '未来の時刻は選べません';

  @override
  String walkDiaryErrorTooManyMedia(int max) {
    return '写真・動画は$max件まで追加できます';
  }

  @override
  String walkDiaryErrorVideoTooLong(int seconds) {
    return '$seconds秒以下の動画のみ追加できます';
  }

  @override
  String get walkDiaryErrorStoryClosed => '終了したストーリーには書けません';

  @override
  String get walkDiaryErrorNotFound => '記録が見つかりません';

  @override
  String get walkDiaryErrorMediaProcessing => '写真・動画を読み込めませんでした';

  @override
  String get walkDiaryErrorEmptySpotName => '場所の名前を入力してください';

  @override
  String get walkDiaryErrorSave => '保存できませんでした。もう一度お試しください';

  @override
  String get walkDiaryStoryEndedNotSelectable => '終了したストーリーには新しい記録を投稿できません';

  @override
  String walkDiaryEditorTagSuggestion(String name, int count) {
    return '#$name $count';
  }

  @override
  String walkDiaryEditorPlaceSuggestion(String name, int count) {
    return '$name $count';
  }

  @override
  String get walkDiaryStoryNew => '新しいストーリー';

  @override
  String get walkDiaryStoryRename => '名前を変更';

  @override
  String get walkDiaryStoryCover => 'カバーを変更';

  @override
  String get walkDiaryStoryClose => '終了';

  @override
  String get walkDiaryStoryReopen => '再開';

  @override
  String get walkDiaryStoryDelete => '削除';

  @override
  String walkDiaryStoryDeleteTitle(String title) {
    return '「$title」を削除しますか?';
  }

  @override
  String get walkDiaryStoryDeleteContent =>
      'このストーリーの記録はゴミ箱に移動します。復元すると「日常」に戻ります。';

  @override
  String get walkDiaryStoryTitleLabel => 'タイトル';

  @override
  String walkDiaryStoryStart(String date) {
    return '開始日 $date';
  }

  @override
  String walkDiaryStoryEnd(String date) {
    return '終了日 $date';
  }

  @override
  String get walkDiaryStoryNoEnd => '終了日なし(進行中)';

  @override
  String get walkDiaryStoryClearEnd => '終了日を消す';

  @override
  String get walkDiaryStoryCreate => '作成';

  @override
  String get walkDiaryStorySave => '保存';

  @override
  String get walkDiaryStoryCloseNow => '今すぐ終了';

  @override
  String get walkDiaryStoryCloseOnDate => '日付を選んで終了';

  @override
  String get walkDiaryStoryCoverAuto => '自動(最新の写真)';

  @override
  String get walkDiaryStoryCoverEmpty => 'このストーリーにはまだ写真がありません';

  @override
  String get walkDiaryStoryMoveTitle => 'この期間の「日常」の記録を移動しますか?';

  @override
  String walkDiaryStoryMoveConfirm(int count) {
    return '$count件を移動';
  }

  @override
  String get walkDiaryStoryMoveSkip => 'スキップ';

  @override
  String walkDiaryStoryMoved(int count) {
    return '$count件の記録を移動しました';
  }

  @override
  String get walkDiaryErrorEndBeforeStart => '終了日を開始日より前にはできません';

  @override
  String get walkDiaryErrorDefaultStoryLocked => 'デフォルトのストーリーは終了・削除できません';

  @override
  String get walkDiaryEntryEdit => '編集';

  @override
  String get walkDiaryEntryDelete => '削除';

  @override
  String get walkDiaryEntryDeleteTitle => '記録を削除しますか?';

  @override
  String get walkDiaryEntryDeleteContent => 'ゴミ箱に移動します。ゴミ箱から復元できます。';

  @override
  String get walkDiaryEntryTrashed => '記録をゴミ箱に移動しました';

  @override
  String get walkDiaryEntryTrashFailed => 'ゴミ箱に移動できませんでした。もう一度お試しください';

  @override
  String get walkDiaryEntryTrash => 'ゴミ箱へ';

  @override
  String get walkDiaryEntryMove => 'ストーリーを移動';

  @override
  String get walkDiaryEntryPlace => '場所を整理';

  @override
  String get walkDiarySpotSheetDescription =>
      '近くで書いた記録はひとつの場所にまとまります。別の場所へ移したり、分けておけます。';

  @override
  String walkDiarySpotAddress(String address) {
    return '詳しい住所: $address';
  }

  @override
  String get walkDiarySpotDetach => '分けておく';

  @override
  String get walkDiarySpotDetachDescription => 'この記録はどの場所にもまとめません';

  @override
  String walkDiarySpotDistance(int meters) {
    return '${meters}m 先';
  }

  @override
  String get walkDiarySpotUnnamed => '名前のない場所';

  @override
  String get walkDiarySpotMoved => '場所を変えました';

  @override
  String get walkDiarySpotMoveFailed => '場所を変えられませんでした';

  @override
  String get walkDiarySpotRename => '名前を変更';

  @override
  String get walkDiarySpotRenameHint => '場所の名前';

  @override
  String get walkDiarySpotRenamed => '名前を変えました。この場所の記録すべてに表示されます';

  @override
  String get walkDiarySpotRenameFailed => '名前を変えられませんでした';

  @override
  String get walkDiarySpotNoneNearby => '近くに場所がありません';

  @override
  String get walkDiaryEntryActionsHint => '長押しで編集・ストーリー移動・ゴミ箱';

  @override
  String walkDiaryEntryMoved(String story) {
    return '$storyに移動しました';
  }

  @override
  String get walkDiaryEntryMoveFailed => '移動できませんでした。もう一度お試しください';

  @override
  String get walkDiaryUndo => '元に戻す';

  @override
  String walkDiaryDayNumber(int n) {
    return '$n日目';
  }

  @override
  String get walkDiaryViewerClose => '閉じる';

  @override
  String walkDiaryEntryDateTime(String date, String time) {
    return '$date $time';
  }

  @override
  String get walkDiarySearch => '検索';

  @override
  String get walkDiarySearchHint => '日記を検索';

  @override
  String get walkDiarySearchTabBody => '本文';

  @override
  String get walkDiarySearchTabStory => 'ストーリー';

  @override
  String get walkDiarySearchTabTag => 'ハッシュタグ';

  @override
  String get walkDiarySearchTabPlace => '場所';

  @override
  String get walkDiarySearchPrompt => '本文・ストーリー・ハッシュタグ・場所から探します';

  @override
  String walkDiarySearchSection(String name, int count) {
    return '$name $count';
  }

  @override
  String get walkDiarySearchNoResults => '見つかりませんでした';

  @override
  String walkDiaryEntryCount(int count) {
    return '記録$count件';
  }

  @override
  String get walkDiaryCollectionEmpty => '表示する記録がありません';

  @override
  String get walkDiaryMenuTrash => 'ごみ箱';

  @override
  String get walkDiaryTrashEmpty => 'ごみ箱は空です';

  @override
  String walkDiaryTrashDaysLeft(int days) {
    return 'あと$days日';
  }

  @override
  String get walkDiaryTrashDueToday => '今日削除されます';

  @override
  String get walkDiaryTrashNoBody => '(本文なし)';

  @override
  String get walkDiaryTrashRestore => '元に戻す';

  @override
  String get walkDiaryTrashDeleteForever => '完全に削除';

  @override
  String get walkDiaryTrashEmptyAll => 'ごみ箱を空にする';

  @override
  String get walkDiaryTrashPurgeTitle => '完全に削除しますか?';

  @override
  String get walkDiaryTrashPurgeContent => '元に戻せません。写真と動画も一緒に削除されます。';

  @override
  String get walkDiaryTrashEmptyAllTitle => 'ごみ箱を空にしますか?';

  @override
  String walkDiaryTrashEmptyAllContent(int count) {
    return '記録$count件が完全に削除されます。元に戻せません。';
  }

  @override
  String get walkDiaryTrashRestored => '記録を元に戻しました';

  @override
  String get walkDiaryTrashPurged => '記録を完全に削除しました';

  @override
  String get walkDiaryTrashEmptied => 'ごみ箱を空にしました';

  @override
  String get walkDiaryTrashRestoreFailed => '復元できませんでした。もう一度お試しください';

  @override
  String get walkDiaryTrashDeleteFailed => '削除できませんでした。もう一度お試しください';

  @override
  String get walkDiarySettingsLock => 'ロック';

  @override
  String get walkDiarySettingsLockOff => 'オフ';

  @override
  String get walkDiarySettingsRelock => '再ロックまでの時間';

  @override
  String get walkDiarySettingsRelockImmediate => 'すぐ';

  @override
  String get walkDiarySettingsRelock30s => '30秒後';

  @override
  String get walkDiarySettingsRelock1m => '1分後';

  @override
  String get walkDiarySettingsRelock5m => '5分後';

  @override
  String get walkDiarySettingsRetention => 'ゴミ箱の保管期間';

  @override
  String get walkDiarySettingsRetention1d => '1日';

  @override
  String get walkDiarySettingsRetention7d => '7日';

  @override
  String get walkDiarySettingsRetention30d => '30日';

  @override
  String get walkDiarySettingsRetentionNever => '削除しない';

  @override
  String get walkDiarySettingsStorage => '保存容量';

  @override
  String get walkDiarySettingsStorageSection => '保管';

  @override
  String walkDiarySettingsStorageUsage(String size) {
    return '使用中 $size';
  }

  @override
  String walkDiarySettingsStorageDetail(int photos, int videos, String trash) {
    return '写真$photos枚・動画$videos本、ゴミ箱$trashを含む';
  }

  @override
  String get walkDiarySettingsLocalOnly =>
      '記録はこのスマホにだけ保存されます。アプリを削除するといっしょに消えます。';

  @override
  String get walkStatsTitle => '散歩の記録';

  @override
  String get walkStatsWeek => '週';

  @override
  String get walkStatsMonth => '月';

  @override
  String get walkStatsPreviousTooltip => '前の期間';

  @override
  String get walkStatsNextTooltip => '次の期間';

  @override
  String get walkStatsDistanceLabel => '距離';

  @override
  String get walkStatsDurationLabel => '時間';

  @override
  String get walkStatsCountLabel => '散歩';

  @override
  String walkStatsCountValue(int count) {
    return '$count回';
  }

  @override
  String walkStatsMoreThanLastWeek(String distance) {
    return '先週より$distance多く歩きました';
  }

  @override
  String walkStatsLastWeek(String distance) {
    return '先週 $distance';
  }

  @override
  String walkStatsMoreThanLastMonth(String distance) {
    return '先月より$distance多く歩きました';
  }

  @override
  String walkStatsLastMonth(String distance) {
    return '先月 $distance';
  }

  @override
  String walkStatsBarSemantics(String label, String distance) {
    return '$label $distance';
  }

  @override
  String get walkStatsRecordsTitle => '記録';

  @override
  String get walkStatsCurrentStreak => '連続散歩';

  @override
  String get walkStatsLongestStreak => '最長連続';

  @override
  String walkStatsDays(int count) {
    return '$count日';
  }

  @override
  String get walkStatsFarthestWalk => 'いちばん遠い散歩';

  @override
  String get walkStatsLongestWalk => 'いちばん長い散歩';

  @override
  String get walkStatsEmptyTitle => 'まだ記録がありません';

  @override
  String get walkStatsEmptyMessage => '散歩を記録するとここに積み上がります';

  @override
  String walkFeedWeekSummary(String distance, int count) {
    return '今週 $distance・$count回';
  }

  @override
  String get walkFeedWeekSummaryEmpty => '今週はまだ散歩していません';

  @override
  String get walkPause => '一時停止';

  @override
  String get walkUnpause => '再開';

  @override
  String get walkPausedLabel => '一時停止中';

  @override
  String get walkPausedBanner => '散歩を一時停止中';

  @override
  String get walkExportGpx => 'GPXで書き出す';

  @override
  String get walkExportNoRoute => '書き出せる経路がありません';

  @override
  String get walkExportFailed => '書き出せませんでした';

  @override
  String get walkBackupExport => 'バックアップを書き出す';

  @override
  String get walkBackupImport => 'バックアップを読み込む';

  @override
  String get walkBackupImportFromFirstRun => 'バックアップから復元';

  @override
  String get walkBackupExportFailed => 'バックアップを作成できませんでした';

  @override
  String walkBackupImported(int dogs, int walks) {
    return '犬$dogs匹・散歩$walks件を読み込みました';
  }

  @override
  String get walkBackupNothingNew => '新しく読み込む記録はありません';

  @override
  String get walkBackupInvalid => 'バックアップファイルを読み込めませんでした';

  @override
  String get walkBackupImportFailed => '読み込めませんでした';

  @override
  String get walkFeedMoreTooltip => 'その他';

  @override
  String get walkFavoriteAdd => 'お気に入りに追加';

  @override
  String get walkFavoriteRemove => 'お気に入りから外す';

  @override
  String get walkFeedShowFavorites => 'お気に入りだけ表示';

  @override
  String get walkFeedShowAll => 'すべての散歩を表示';

  @override
  String get walkFeedFavoritesEmptyTitle => 'お気に入りの散歩はまだありません';

  @override
  String get walkFeedFavoritesEmptyMessage => '散歩の詳細で星をタップしてください';

  @override
  String get walkFavoriteLabel => 'お気に入り';

  @override
  String get walkSocialTitle => 'みんなの散歩';

  @override
  String get walkSocialSignIn => 'ログイン';

  @override
  String get walkSocialSignUp => '登録';

  @override
  String get walkSocialSignOut => 'ログアウト';

  @override
  String get walkSocialEmail => 'メール';

  @override
  String get walkSocialPassword => 'パスワード';

  @override
  String get walkSocialNickname => 'ニックネーム';

  @override
  String get walkSocialSwitchToSignUp => '初めての方は登録';

  @override
  String get walkSocialSwitchToSignIn => 'アカウントをお持ちの方はログイン';

  @override
  String get walkSocialSignInRequired => 'ログインすると共有やいいねができます';

  @override
  String get walkSocialAuthFailed => 'ログインできませんでした。メールとパスワードを確認してください';

  @override
  String get walkSocialNicknameTaken => 'そのニックネームは使われています';

  @override
  String get walkSocialEmpty => 'まだ共有された散歩はありません';

  @override
  String get walkSocialOpenTooltip => 'みんなの散歩';

  @override
  String get walkSocialLoadFailed => 'みんなの散歩を読み込めませんでした';

  @override
  String get walkSocialShare => 'みんなに共有';

  @override
  String get walkSocialUnshare => '共有をやめる';

  @override
  String get walkSocialShared => '共有しました';

  @override
  String get walkSocialUnshared => '共有をやめました';

  @override
  String get walkSocialShareFailed => '共有できませんでした';

  @override
  String get walkSocialLikeTooltip => 'いいね';

  @override
  String get walkSocialUnshareOnDeleteFailed => '散歩は削除しましたが、共有をやめられませんでした';

  @override
  String get walkSocialUpdateFailed => '記録は保存しましたが、共有した投稿は更新できませんでした';

  @override
  String get walkShellTabCommute => '通勤';

  @override
  String get walkCommuteToWork => '出勤';

  @override
  String get walkCommuteToHome => '退勤';

  @override
  String get walkCommuteQuery => '照会';

  @override
  String get walkCommuteVerdictCatchFirst => '歩いても間に合います';

  @override
  String get walkCommuteVerdictCatchSecond => '歩くと今の電車には間に合いません — 次の電車基準';

  @override
  String get walkCommuteVerdictMissBoth => '歩くと2本とも間に合いません';

  @override
  String walkCommuteTrainMinutes(int minutes) {
    return '$minutes分後';
  }

  @override
  String walkCommuteTrainMinutesEstimated(int minutes) {
    return '約$minutes分後';
  }

  @override
  String walkCommuteTrainStationsAway(int count) {
    return '$count駅前';
  }

  @override
  String get walkCommuteTrainArriving => 'まもなく到着';

  @override
  String walkCommuteWalkToStation(int minutes) {
    return '駅まで徒歩$minutes分';
  }

  @override
  String walkCommuteStationHeader(String station, String line, String way) {
    return '$station · $line $way方面';
  }

  @override
  String walkCommuteEta(String time) {
    return '到着予定 $time';
  }

  @override
  String get walkCommuteEtaEstimated => '(推定)';

  @override
  String walkCommuteSummary(int minutes, int count) {
    return '合計$minutes分 · 乗換$count回';
  }

  @override
  String walkCommuteLegWalk(int minutes) {
    return '徒歩 $minutes';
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
    return '他のルート$count件';
  }

  @override
  String walkCommuteQueriedAt(String time) {
    return '$time 照会';
  }

  @override
  String get walkCommuteStale => 'もう一度照会してください';

  @override
  String get walkCommuteRealtimeUnavailable => 'リアルタイム情報なし';

  @override
  String get walkCommuteRealtimeFailed => 'リアルタイム情報を読み込めませんでした';

  @override
  String get walkCommuteMissingPlaces => '先に自宅と会社を設定してください';

  @override
  String get walkCommuteMissingKey => 'APIキーがありません — config/commute_keys.json';

  @override
  String get walkCommuteNetwork => 'ネットワークに接続できません';

  @override
  String get walkCommuteNoRoute => 'この区間の地下鉄ルートがありません';

  @override
  String walkCommuteServer(String message) {
    return 'サーバーエラー: $message';
  }

  @override
  String get walkCommutePlaceHome => '自宅';

  @override
  String get walkCommutePlaceWork => '会社';

  @override
  String get walkCommutePlaceUnset => '設定';

  @override
  String get walkCommutePlaceCurrent => '現在地を使う';

  @override
  String get walkCommutePlaceSearchHint => '住所を検索';

  @override
  String get walkCommutePlaceNoResults => '検索結果がありません';

  @override
  String get walkCommutePlaceLocateFailed => '位置を取得できませんでした';

  @override
  String get walkCommuteRoutesTitle => 'ルートを選ぶ';

  @override
  String walkDiaryMinutesAgo(int minutes) {
    return '$minutes分前';
  }

  @override
  String walkDiaryHoursAgo(int hours) {
    return '$hours時間前';
  }

  @override
  String get walkChatSettingsChange => 'キーを変更';

  @override
  String get walkChatSettingsDelete => '接続を解除';

  @override
  String get walkChatSettingsDeleteTitle => '接続を解除しますか？';

  @override
  String get walkChatSettingsDeleteBody =>
      'この端末に保存されたキーが消えます。再び使うにはキーを入れ直してください。';

  @override
  String walkChatSettingsKeyDialogTitle(String vendor) {
    return '$vendor の API キーを入力';
  }

  @override
  String get walkChatSettingsSave => '保存';

  @override
  String get walkChatSettingsSaveFailed => 'キーを保存できませんでした';

  @override
  String walkChatSettingsNotice(String vendor) {
    return '質問と、回答に必要な日記・写真・位置記録（滞在した場所の名前・時間）・歩数・アラーム・起床記録が接続した AI（$vendor）に送信されます。キーはこの端末の安全な保管領域にだけ保存されます。';
  }

  @override
  String get walkShellTabChat => '質問';

  @override
  String get walkChatNoKey => '設定でキーを入れてください';

  @override
  String get walkChatOpenSettings => '設定を開く';

  @override
  String walkChatConsentNotice(String vendor) {
    return '質問と、回答に必要な日記・写真・位置記録（滞在した場所の名前・時間）・歩数・アラーム・起床記録が接続した AI（$vendor）に送信されます。キーはこの端末の安全な保管領域にだけ保存されます。整理したWikiのタイトル・要約も質問ごとに送信されます。頼むとAIが予定・ToDo・アラーム・日記などをすぐ追加・変更します。したことはカードで表示されて元に戻せ、削除は確認してからだけです。';
  }

  @override
  String get walkChatConsentAccept => '同意して始める';

  @override
  String get walkChatExampleYesterday => '昨日は何をした？';

  @override
  String get walkChatExampleAte => '先週は何を食べた？';

  @override
  String get walkChatExampleWake => '最近は何時に起きてる？';

  @override
  String get walkChatEmptyPrompt => '自分の記録について聞いてみましょう';

  @override
  String get walkChatInputHint => '質問を入力';

  @override
  String get walkChatSend => '送信';

  @override
  String get walkChatStop => '回答を止める';

  @override
  String get walkChatStopped => '停止';

  @override
  String get walkChatStoppedSnack => '停止しました';

  @override
  String get walkChatAttach => 'ファイルを添付';

  @override
  String get walkChatAttachRemove => '添付を外す';

  @override
  String get walkChatAttachUnsupported => 'この形式は添付できません(写真・PDF・テキストのみ)';

  @override
  String walkChatAttachTooLarge(String name) {
    return '$name が大きすぎます(写真30MB・PDF 10MB・テキスト200KBまで)';
  }

  @override
  String walkChatAttachNotUtf8(String name) {
    return '$name を文字として読めませんでした(UTF-8のみ)';
  }

  @override
  String get walkChatAttachPerQuestionLimit => '一度に添付できるのは3つまでです';

  @override
  String get walkChatAttachDocLimit =>
      'この会話ではPDF・テキストをこれ以上送れません。[新しい会話]で送り直してください';

  @override
  String get walkChatAttachSizeLimit =>
      'この会話で送ったファイルが大きすぎます(PDF・テキストは合計18MBまで)。[新しい会話]で送り直してください';

  @override
  String get walkChatAttachImageLimit => 'この会話では写真をこれ以上送れません。[新しい会話]で送り直してください';

  @override
  String get walkChatAttachConversationFull =>
      'この会話ではファイルをこれ以上送れません。[新しい会話]で送り直してください';

  @override
  String get walkChatNewConversation => '新しい会話';

  @override
  String get walkChatJumpToLatest => '新しい回答';

  @override
  String get walkChatPhaseSending => '送信中';

  @override
  String get walkChatPhaseThinking => '考え中';

  @override
  String get walkChatPhaseWriting => '回答を作成中';

  @override
  String get walkChatPhaseWritingDone => '回答';

  @override
  String get walkChatToolSearchDiary => '日記を検索中';

  @override
  String get walkChatToolViewPhotos => '写真を確認中';

  @override
  String get walkChatToolDiaryIndex => '日記の一覧を確認中';

  @override
  String get walkChatToolDailySteps => '歩数を確認中';

  @override
  String get walkChatToolWakeRecords => 'アラーム記録を確認中';

  @override
  String get walkChatToolVisitedPlaces => '滞在した場所を確認中';

  @override
  String get walkChatToolFrequentPlaces => 'よく行く場所を確認中';

  @override
  String get walkChatToolAlarms => 'アラーム設定を確認中';

  @override
  String get walkChatToolWeather => '天気を確認中';

  @override
  String get walkChatToolReadWiki => 'Wikiを確認中';

  @override
  String get walkChatToolOther => '記録を確認中';

  @override
  String get walkChatToolWebSearch => 'ウェブ検索中';

  @override
  String get walkChatToolListFiles => '作業フォルダを確認中';

  @override
  String get walkChatToolReadFile => 'ファイルを読み込み中';

  @override
  String walkChatToolReadFileNamed(String name) {
    return 'ファイルを読み込み中・$name';
  }

  @override
  String walkChatToolFoundFiles(int count) {
    return 'ファイル$count件';
  }

  @override
  String walkChatToolDetail(String label, String detail) {
    return '$label（$detail）';
  }

  @override
  String walkChatToolRange(String from, String to) {
    return '$from〜$to';
  }

  @override
  String walkChatToolQuery(String query) {
    return '「$query」';
  }

  @override
  String walkChatToolDays(int count) {
    return '$count日';
  }

  @override
  String walkChatToolFoundEntries(int count) {
    return '日記$count件';
  }

  @override
  String walkChatToolFoundSteps(int count) {
    return '歩数$count日分';
  }

  @override
  String walkChatToolFoundWake(int count) {
    return '起床記録$count回';
  }

  @override
  String walkChatToolFoundPlaces(int count) {
    return '滞在場所$count件';
  }

  @override
  String walkChatToolFoundFrequent(int count) {
    return 'よく行く場所$count件';
  }

  @override
  String walkChatToolFoundAlarms(int count) {
    return 'アラーム$count件';
  }

  @override
  String walkChatToolFoundPhotos(int count) {
    return '写真$count枚';
  }

  @override
  String walkChatToolFoundIndex(int count) {
    return 'ストーリー$count件';
  }

  @override
  String walkChatToolFoundWiki(int count) {
    return 'Wiki$count件';
  }

  @override
  String get walkChatToolFoundNone => '記録なし';

  @override
  String get walkChatToolNoFiles => '作業フォルダにファイルなし';

  @override
  String get walkChatToolAwaitingApproval => '承認待ち';

  @override
  String walkChatToolAwaitingApprovalNamed(String name) {
    return '承認待ち・$name';
  }

  @override
  String get walkChatToolWriteFile => 'ファイルを保存中';

  @override
  String walkChatToolWriteFileNamed(String name) {
    return 'ファイルを保存中・$name';
  }

  @override
  String get walkChatToolEditFile => 'ファイルを編集中';

  @override
  String walkChatToolEditFileNamed(String name) {
    return 'ファイルを編集中・$name';
  }

  @override
  String get walkChatToolDeleteFile => 'ファイルを削除中';

  @override
  String walkChatToolDeleteFileNamed(String name) {
    return 'ファイルを削除中・$name';
  }

  @override
  String get walkChatToolDeclined => '拒否';

  @override
  String get walkChatToolWriteFailed => '保存できず';

  @override
  String walkChatToolWriteFailedNamed(String name) {
    return '保存できず・$name';
  }

  @override
  String walkChatToolWrote(String name) {
    return '保存済み・$name';
  }

  @override
  String walkChatToolEdited(String name) {
    return '編集済み・$name';
  }

  @override
  String walkChatToolDeleted(String name) {
    return '削除済み・$name';
  }

  @override
  String walkChatProgressElapsed(int seconds) {
    return '$seconds秒';
  }

  @override
  String walkChatProgressLookups(int count) {
    return '記録を$count回確認';
  }

  @override
  String walkChatProgressJoin(String a, String b) {
    return '$a・$b';
  }

  @override
  String get walkChatProgressExpand => '経過を表示';

  @override
  String get walkChatCitedTitle => '会話の記録';

  @override
  String get walkChatFailureNoKey => '設定でキーを入れてください';

  @override
  String get walkChatFailureInvalidKey => 'キーを確認してください';

  @override
  String get walkChatFailureQuotaExceeded =>
      'クレジットか利用上限が尽きました。請求と上限の設定を確認してください';

  @override
  String walkChatFailureSpendLimit(String when) {
    return '今月の API 利用上限に達しました。Anthropic コンソールの Limits で上限を上げるか、$when 以降にもう一度お試しください';
  }

  @override
  String get walkChatFailureSpendLimitNoDate =>
      '今月の API 利用上限に達しました。Anthropic コンソールの Limits で上限を上げてください';

  @override
  String get walkChatFailureModelUnavailable =>
      '現在このモデルは使えません。しばらくしてからもう一度質問してください';

  @override
  String get walkChatFailureNoModels => 'モデル一覧を取得できませんでした。接続を確認してください';

  @override
  String get walkChatFailureModelReplaced => 'モデルを切り替えました。もう一度質問してください';

  @override
  String get walkChatFailureRateLimited => 'リクエストが多すぎます。少し待ってからもう一度聞いてください';

  @override
  String get walkChatFailureOverloaded => 'Claudeが混み合っています。少し待ってからもう一度聞いてください';

  @override
  String get walkChatFailureNetwork => '接続が切れました。もう一度聞いてください';

  @override
  String get walkChatFailureRefused => 'この質問には答えられません';

  @override
  String get walkChatFailureTooManySteps => '記録を探す途中で止まりました。質問を絞ってください';

  @override
  String get walkChatFailureUnknown => '回答を受け取れませんでした';

  @override
  String get walkAppSettingsTitle => 'アプリ設定';

  @override
  String get walkAlarmSettingsTitle => 'アラーム設定';

  @override
  String get walkWalkSettingsTitle => 'ウォーキング設定';

  @override
  String get walkDiarySettingsTitle => '日記設定';

  @override
  String get walkChatSettingsTitle => '質問の設定';

  @override
  String get walkAppSettingsLock => 'ロック';

  @override
  String get walkAppSettingsLockDescription => '日記と質問をまとめてロックします';

  @override
  String get walkAppSettingsDisplay => '表示';

  @override
  String get walkAppSettingsFeatures => '機能別の設定';

  @override
  String get walkShellTabSettings => '設定';

  @override
  String get walkShellExitHint => 'もう一度押すと終了します';

  @override
  String get walkSettingsConnections => 'APIキー・接続';

  @override
  String get walkSettingsAiConnection => 'AI 接続';

  @override
  String get walkSettingsAiNotConnected => '未接続';

  @override
  String get walkSettingsData => 'データ';

  @override
  String get walkSettingsLocation => '位置';

  @override
  String get walkSettingsLocationOff => 'オフ';

  @override
  String get walkSettingsLocationOn => 'オン';

  @override
  String get walkSettingsLocationBlocked => '停止・権限が必要';

  @override
  String get walkSettingsAbout => 'アプリ情報';

  @override
  String get walkSettingsLicenses => 'オープンソースライセンス';

  @override
  String get walkProfileTitle => 'プロフィール';

  @override
  String get walkProfileCreate => 'プロフィールを作成';

  @override
  String get walkProfileCreateHint => '写真・名前・ひとこと';

  @override
  String get walkProfileName => '名前';

  @override
  String get walkProfileBio => 'ひとこと紹介';

  @override
  String get walkProfilePhotoChange => '写真を変更';

  @override
  String get walkProfilePhotoGallery => 'アルバムから選ぶ';

  @override
  String get walkProfilePhotoCamera => '写真を撮る';

  @override
  String get walkProfilePhotoRemove => '写真を削除';

  @override
  String get walkProfilePhotoFailed => '写真を取得できませんでした';

  @override
  String get walkProfileShareName => '質問に名前を伝える';

  @override
  String get walkProfileShareNameDescription =>
      'オンにすると会話のとき名前が Claude・GPT に送信されます。ひとこと紹介は送信しません。';

  @override
  String get walkProfileSaved => 'プロフィールを保存しました';

  @override
  String get walkProfileSaveFailed => 'プロフィールを保存できませんでした';

  @override
  String get walkProfileDiscardTitle => '変更を破棄しますか？';

  @override
  String get walkProfileDiscardBody => '保存していない変更は失われます。';

  @override
  String get walkProfileDiscard => '破棄';

  @override
  String get walkShellTabLog => '記録';

  @override
  String get walkShellTabTools => 'ツール';

  @override
  String get walkToolsTabAlarm => 'アラーム';

  @override
  String get walkToolsTabSchedule => '予定';

  @override
  String get walkLogTabWalk => 'ウォーキング';

  @override
  String get walkChatVendorClaude => 'Claude';

  @override
  String get walkChatVendorAnthropic => 'Anthropic';

  @override
  String get walkChatVendorGpt => 'GPT';

  @override
  String get walkChatVendorOpenAi => 'OpenAI';

  @override
  String get walkChatConnectTitle => 'AI を接続';

  @override
  String get walkChatConnectDescription => 'Claude か GPT のキーを入れると質問を使えます';

  @override
  String get walkChatConnectAction => '接続する';

  @override
  String get walkChatKeyStatusValid => '接続済み';

  @override
  String get walkChatKeyStatusUnverified => '未確認';

  @override
  String get walkChatKeyStatusInvalid => 'キーを確認してください';

  @override
  String get walkChatKeyShow => 'キーを表示';

  @override
  String get walkChatKeyHide => 'キーを隠す';

  @override
  String walkChatKeyWrongPrefix(String vendor, String prefix) {
    return '$vendor のキーは $prefix で始まります';
  }

  @override
  String walkChatKeyOtherVendor(String vendor) {
    return '$vendor のキーのようです';
  }

  @override
  String get walkChatKeyInvalid => 'このキーでは接続できません';

  @override
  String walkChatCostWarningTitle(String vendor) {
    return '$vendor のキーを登録しますか？';
  }

  @override
  String walkChatCostWarningBody(String company) {
    return 'この API を使うと $company から料金が請求されることがあります。';
  }

  @override
  String get walkChatCostWarningConfirm => 'OK';

  @override
  String walkChatConnected(String vendor) {
    return '$vendor に接続しました';
  }

  @override
  String get walkChatSavedUnverified => 'キーを保存しました。接続できたら確認します';

  @override
  String get walkChatVendorSheetTitle => 'AI を選ぶ';

  @override
  String get walkChatSettingsSwitchVendor => '別の AI に切り替える';

  @override
  String walkChatSwitchVendorTitle(String vendor) {
    return '$vendor に切り替えますか？';
  }

  @override
  String walkChatSwitchVendorBody(
    String company,
    String oldVendor,
    String vendor,
  ) {
    return 'この API を使うと $company から料金が請求されることがあります。今の $oldVendor のキーはこの端末から削除され、次の質問の前に送信への同意をもう一度確認します。今の会話は $vendor で続きます。';
  }

  @override
  String get walkChatSwitchVendorAction => '切り替える';

  @override
  String walkChatSwitchedVendor(String vendor) {
    return '$vendor に切り替えました';
  }

  @override
  String walkChatSwitchedUnverified(String vendor) {
    return '$vendor に切り替えました。キーはまだ確認できていません。';
  }

  @override
  String walkChatConsentContinues(String vendor) {
    return 'この会話のこれまでの内容も $vendor に送られます。';
  }

  @override
  String get walkChatDisconnected => '接続を解除しました';

  @override
  String get walkChatKeyNotApiKey =>
      'API キーではありません。Console の API Keys で作ったキーを入れてください';

  @override
  String get walkChatSettingsDisconnectFailed => '接続を解除できませんでした';

  @override
  String get walkChatHistoryTitle => '会話一覧';

  @override
  String get walkChatHistoryEmpty => '保存された会話はありません';

  @override
  String walkChatHistoryTurns(int count) {
    return '質問$count件';
  }

  @override
  String get walkChatHistoryRename => '名前を変更';

  @override
  String get walkChatHistoryLongPressHint => '会話を長押しすると名前の変更・削除';

  @override
  String get walkChatHistoryRenameHint => '会話の名前';

  @override
  String get walkChatHistoryDeleteTitle => 'この会話を削除しますか？';

  @override
  String get walkChatHistoryDeleteBody => '質問と回答がこの端末から削除されます。';

  @override
  String get walkChatHistoryDeleteAll => 'すべての会話を削除';

  @override
  String get walkChatHistoryDeleteAllTitle => 'すべての会話を削除しますか？';

  @override
  String walkChatHistoryDeleteAllBody(int count) {
    return '$count件の会話を削除します。Wikiと使用量の記録は残ります。';
  }

  @override
  String get walkChatHistoryDeleteAllConfirm => 'すべて削除';

  @override
  String get walkChatHistorySettingsHeader => '会話の記録';

  @override
  String get walkChatHistoryRetention => '会話の保存期間';

  @override
  String get walkChatHistoryRetentionNever => '削除しない';

  @override
  String get walkChatHistoryRetention30d => '30日';

  @override
  String get walkChatHistoryRetention90d => '90日';

  @override
  String get walkChatHistoryRetentionNote =>
      '保存期間を過ぎた会話は次にアプリを開いたときに削除されます。使用量の記録は13か月残ります。';

  @override
  String get walkChatUsageTitle => '使用量';

  @override
  String get walkChatUsagePrevMonth => '前の月';

  @override
  String get walkChatUsageNextMonth => '次の月';

  @override
  String get walkChatUsageQuestions => '質問';

  @override
  String get walkChatUsageInput => '入力トークン';

  @override
  String get walkChatUsageOutput => '出力トークン';

  @override
  String get walkChatUsageCacheRead => 'キャッシュ読み取りトークン';

  @override
  String get walkChatUsageTotals => '合計';

  @override
  String get walkChatUsageByModel => 'モデル別';

  @override
  String get walkChatUsageWikiDistill => 'Wiki整理';

  @override
  String walkChatUsageModelLine(String questions, String input, String output) {
    return '質問 $questions · 入力 $input · 出力 $output';
  }

  @override
  String get walkChatUsageEmpty => 'この月の使用記録はありません';

  @override
  String get walkChatUsageCostNote =>
      '料金は各ベンダーのコンソールで確認してください。一時的な会話も数値のみ集計します。';

  @override
  String get walkChatUsageClear => '使用量の記録を削除';

  @override
  String get walkChatUsageClearTitle => '使用量の記録をすべて削除しますか？';

  @override
  String get walkChatUsageClearBody => 'トークン数の記録だけが削除され、会話は残ります。';

  @override
  String get walkChatHistoryDeleteAllFailed => '会話を削除できませんでした';

  @override
  String get walkChatHistoryLoadFailed => '会話一覧を読み込めませんでした';

  @override
  String get walkChatHistoryDeleteFailed => '会話を削除できませんでした';

  @override
  String get walkChatHistoryRenameFailed => '名前を変更できませんでした';

  @override
  String get walkChatHistoryRetentionFailed => '保存期間を変更できませんでした';

  @override
  String get walkChatClosedSnack => '会話を閉じました';

  @override
  String get walkChatReopen => '開き直す';

  @override
  String walkChatResumeSubtitle(String when) {
    return '会話を続ける · $when';
  }

  @override
  String get walkChatResumeJustNow => 'たった今';

  @override
  String walkChatResumeMinutesAgo(int minutes) {
    return '$minutes分前';
  }

  @override
  String get walkChatUsageLoadFailed => '使用量を読み込めませんでした';

  @override
  String get walkChatUsageClearFailed => '使用量の記録を削除できませんでした';

  @override
  String get walkChatCostPeriodDay => '日';

  @override
  String get walkChatCostPeriodWeek => '週';

  @override
  String get walkChatCostPeriodMonth => '月';

  @override
  String get walkChatCostCurrentDay => '今日';

  @override
  String get walkChatCostCurrentWeek => '今週';

  @override
  String get walkChatCostCurrentMonth => '今月';

  @override
  String get walkChatCostPreviousDay => '昨日';

  @override
  String get walkChatCostPreviousWeek => '先週';

  @override
  String get walkChatCostPreviousMonth => '先月';

  @override
  String walkChatCostHeadline(String label) {
    return '$labelの推定コスト';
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
  String get walkChatCostByVendor => 'ベンダー別';

  @override
  String get walkChatCostByFeature => '機能別';

  @override
  String get walkChatCostFeatureChat => '質問';

  @override
  String get walkChatCostFeatureDiary => '日記の自動作成';

  @override
  String get walkChatCostFeatureMemory => '自動メモ · Wiki';

  @override
  String get walkChatCostFeatureImage => '画像生成';

  @override
  String get walkChatCostFeatureOther => 'その他';

  @override
  String walkChatCostLine(String requests, String input, String output) {
    return 'リクエスト $requests · 入力 $input · 出力 $output';
  }

  @override
  String walkChatCostEstimateNote(String date) {
    return '推定値です。実際の請求額は各ベンダーのコンソールで確認してください。価格基準日 $date。一時的な会話も含みます。';
  }

  @override
  String walkChatCostUnpricedNote(String count) {
    return '価格が不明なモデルへのリクエスト $count 件は金額に含めていません(—で表示)。';
  }

  @override
  String get walkChatCostEmptyBucket => 'この期間の使用記録はありません';

  @override
  String get walkChatCostEmpty => 'まだ使用記録がありません';

  @override
  String walkChatCostChartSemantics(
    String count,
    String total,
    String maxLabel,
    String maxAmount,
  ) {
    return '推定コストの棒グラフ、期間 $count 件、合計 $total、最大 $maxLabel $maxAmount';
  }

  @override
  String walkChatCostBarSemantics(String label, String amount) {
    return '$label、$amount';
  }

  @override
  String get walkChatTemporaryStart => '一時的な会話を始める';

  @override
  String walkChatTemporaryBanner(String vendor) {
    return '一時的な会話・この端末には保存されません。質問と見つかった記録は$vendorに送信され、その保存方針はアプリでは決められません。';
  }

  @override
  String get walkChatTurnDelete => 'この質問と回答を削除';

  @override
  String get walkChatSaveToFile => 'ファイルに保存';

  @override
  String get walkChatSavedToWorkspace => '作業フォルダに保存しました';

  @override
  String get walkChatSaveFailed => '保存できませんでした';

  @override
  String get walkChatTurnDeleteTitle => 'この質問と回答を削除しますか？';

  @override
  String get walkChatTurnDeleteBody => 'この会話から削除され、次の質問の文脈にも使われません。';

  @override
  String get walkChatModelPickerTitle => 'モデルを選ぶ';

  @override
  String get walkChatQuickSettings => '会話の設定';

  @override
  String get walkChatModelRowTitle => 'モデル';

  @override
  String get walkChatUseRecordsTitle => '自分の記録を参照';

  @override
  String get walkChatUseRecordsOnHint => '日記・歩数・場所・アラーム・天気・ウィキを調べて答えます';

  @override
  String get walkChatUseRecordsOffHint => '記録を使わずに答えます';

  @override
  String get walkChatModelRecommended => 'おすすめ';

  @override
  String get walkChatModelNew => 'NEW';

  @override
  String get walkChatModelInUse => '使用中';

  @override
  String get walkChatModelNoImages => '写真は見られません';

  @override
  String get walkChatModelNewerAvailable => '新しいモデルがあります';

  @override
  String get walkChatFastMode => '速く答える';

  @override
  String walkChatFastModeSubtitle(String factor) {
    return '回答は速くなりますが料金が上がります（約$factor倍）';
  }

  @override
  String get walkChatFastModeConfirmTitle => '速く答えるをオンにしますか？';

  @override
  String walkChatFastModeConfirmBody(String company, String factor) {
    return 'このモードでは回答ごとに $company の料金が約$factor倍かかります。';
  }

  @override
  String get walkChatFastModeConfirmAction => 'オンにする';

  @override
  String get walkChatNoModelsTitle => 'モデル一覧を取得できませんでした';

  @override
  String get walkChatModelReplacedNotice => '選んだモデルがなくなったため、おすすめのモデルに切り替えました';

  @override
  String get walkChatSettingsModel => 'モデル';

  @override
  String walkChatSettingsModelFast(String model) {
    return '$model · 高速';
  }

  @override
  String get walkChatSettingsModelsUnavailable => '一覧を取得できませんでした・再試行';

  @override
  String get walkChatWikiTitle => 'Wiki';

  @override
  String get walkChatWikiEmpty => '会話で[Wikiに整理]を押すと、残したい内容を選んで保存できます';

  @override
  String walkChatWikiNotice(String vendor) {
    return 'Wikiの索引（タイトル・要約）は質問のたびに、本文はモデルが必要なときに$vendorへ送信されます。一時的な会話では送信しません。';
  }

  @override
  String walkChatWikiNotIndexed(int count) {
    return '索引に含まれていないメモ$count件・索引サイズを変更';
  }

  @override
  String get walkChatWikiNotIndexedRow => '索引外';

  @override
  String get walkChatWikiAdd => 'メモを追加';

  @override
  String get walkChatWikiNewTitle => '新しいメモ';

  @override
  String get walkChatWikiEditTitle => 'メモを編集';

  @override
  String get walkChatWikiFieldTitle => 'タイトル';

  @override
  String get walkChatWikiFieldSummary => '一行要約';

  @override
  String get walkChatWikiFieldSummaryHelp => '質問のたびにモデルに表示されます';

  @override
  String get walkChatWikiFieldBody => '本文';

  @override
  String get walkChatWikiErrorEmptyTitle => 'タイトルを入力してください';

  @override
  String get walkChatWikiErrorEmptySummary => '要約を入力してください';

  @override
  String get walkChatWikiErrorSave => '保存できませんでした';

  @override
  String get walkChatWikiLinkTooLong => '本文が長いためリンクを追加できません。';

  @override
  String get walkChatWikiLinkNote => 'メモをリンク';

  @override
  String get walkChatWikiLinkEntry => '日記をリンク';

  @override
  String get walkChatWikiPickNoteTitle => 'メモを選ぶ';

  @override
  String get walkChatWikiPickNoteSearch => 'タイトルで検索';

  @override
  String get walkChatWikiPickEntryTitle => '日記を選ぶ';

  @override
  String get walkChatWikiPickEntrySuggested => 'この会話の根拠の日記';

  @override
  String get walkChatWikiPickEntryByDate => '日付で探す';

  @override
  String get walkChatWikiPickEntryNone => 'その日の記録はありません';

  @override
  String get walkChatWikiSaved => 'Wikiに保存しました';

  @override
  String get walkChatWikiSearch => 'メモを検索';

  @override
  String get walkChatWikiSearchHint => 'タイトル・要約・本文から検索';

  @override
  String get walkChatWikiSearchClose => '検索を閉じる';

  @override
  String walkChatWikiSearchNoResults(String query) {
    return '「$query」を含むメモはありません';
  }

  @override
  String get walkChatWikiCopy => '本文をコピー';

  @override
  String get walkChatWikiCopied => '本文をコピーしました';

  @override
  String get walkChatWikiAddFromBubble => 'Wikiに追加';

  @override
  String get walkChatWikiDeleteAll => 'Wikiをすべて削除';

  @override
  String get walkChatWikiDeleteAllTitle => 'Wikiをすべて削除しますか？';

  @override
  String walkChatWikiDeleteAllBody(int count) {
    return 'メモ$count件を削除します。会話と使用量の記録は残ります。';
  }

  @override
  String get walkChatWikiDeleteAllConfirm => 'すべて削除';

  @override
  String get walkChatWikiNoteDeleteTitle => 'このメモを削除しますか？';

  @override
  String get walkChatWikiNoteDeleteBody => '他のメモのリンクは「削除されたメモ」として残ります。';

  @override
  String get walkChatWikiBacklinks => 'このメモを参照しているメモ';

  @override
  String get walkChatWikiOpenConversation => '会話を見る';

  @override
  String get walkChatWikiDeletedNote => '削除されたメモ';

  @override
  String get walkChatWikiDeletedEntry => '削除された日記';

  @override
  String get walkChatWikiDiaryTitle => 'このメモの日記';

  @override
  String walkChatWikiUpdated(String date) {
    return '$date 更新';
  }

  @override
  String get walkChatWikiLoadFailed => 'Wikiを読み込めませんでした';

  @override
  String get walkChatWikiDeleteFailed => 'メモを削除できませんでした';

  @override
  String get walkChatWikiIndexSize => 'Wiki索引のサイズ';

  @override
  String get walkChatWikiIndexSizeSmall => '小';

  @override
  String get walkChatWikiIndexSizeStandard => '標準';

  @override
  String get walkChatWikiIndexSizeLarge => '大';

  @override
  String get walkChatWikiIndexSizeAll => 'すべて';

  @override
  String walkChatWikiIndexSizeDetail(String notes, String chars) {
    return '最近の$notes件・$chars文字まで';
  }

  @override
  String walkChatWikiIndexSizeAllDetail(String chars) {
    return '件数制限なし・$chars文字まで';
  }

  @override
  String get walkChatWikiIndexSizeSmallNote => '質問ごとの送信量が最も少ない';

  @override
  String get walkChatWikiIndexSizeLargeNote => 'メモが多いとき。質問ごとのトークンが増えます';

  @override
  String get walkChatWikiIndexSizeAllNote => '安全上限を超えた分は省かれます';

  @override
  String walkChatWikiIndexSizeCurrent(int count, String chars) {
    return '現在のWiki $count件・索引 約$chars文字';
  }

  @override
  String get walkChatWikiIndexSizeFailed => '索引のサイズを変更できませんでした';

  @override
  String get walkChatUsageWiki => 'Wiki';

  @override
  String get walkChatUsageWikiIndexAvg => '質問あたりの平均索引';

  @override
  String walkChatUsageWikiIndexAvgValue(String notes, String chars) {
    return '$notes件・$chars文字';
  }

  @override
  String get walkChatUsageWikiReadRatio => 'Wikiを開いた質問';

  @override
  String walkChatUsageWikiReadRatioValue(String count, String questions) {
    return '$count / $questions';
  }

  @override
  String get walkChatWikiDistill => 'Wikiに整理';

  @override
  String get walkChatWikiDistilling => 'この会話から残す内容を選んでいます…';

  @override
  String get walkChatWikiDistillNone => '残す内容が見つかりませんでした';

  @override
  String get walkChatWikiDistillUnparsable => '整理できませんでした。もう一度お試しください';

  @override
  String walkChatWikiDistillDone(int count) {
    return 'メモを$count件保存しました';
  }

  @override
  String get walkChatWikiDistillClose => '閉じる';

  @override
  String get walkChatWikiCandidateNew => '新しいメモ';

  @override
  String walkChatWikiCandidateUpdate(int id) {
    return '[[$id]]を更新';
  }

  @override
  String get walkChatWikiCandidateCurrent => '現在';

  @override
  String get walkChatWikiCandidateProposed => '変更後';

  @override
  String get walkChatWikiCandidateEdit => '編集して保存';

  @override
  String get walkChatWikiCandidateDiscard => '破棄';

  @override
  String get walkChatWikiCandidateSavedLabel => '保存済み';

  @override
  String get walkChatWikiCandidateDiscardedLabel => '破棄しました';

  @override
  String get walkMapSettingsTitle => '地図の設定';

  @override
  String get walkMapSettingsRecord => '位置の記録';

  @override
  String get walkMapSettingsRecordDescription => 'この端末にだけ保存され、サーバーには送りません';

  @override
  String get walkMapSettingsRetention => '保管期間';

  @override
  String get walkMapSettingsRetentionThreeMonths => '3か月';

  @override
  String get walkMapSettingsRetentionOneYear => '1年';

  @override
  String get walkMapSettingsRetentionNever => '削除しない';

  @override
  String get walkMapSettingsBattery => '電池の最適化から除外';

  @override
  String get walkMapSettingsBatteryDescription => '除外すると記録が途切れません';

  @override
  String get walkMapSettingsPermissions => '権限';

  @override
  String get walkMapSettingsLocationAlways => '位置情報を常に許可';

  @override
  String get walkMapSettingsLocationAlwaysDescription => 'アプリを閉じても記録するために必要です';

  @override
  String get walkMapSettingsActivity => '身体活動';

  @override
  String get walkMapSettingsActivityDescription => '静止を検知して電池を節約します';

  @override
  String get walkMapSettingsStillOff => '静止検知オフ ›';

  @override
  String get walkMapSettingsNotification => '通知';

  @override
  String get walkMapSettingsNotificationDescription => '記録中であることをお知らせします';

  @override
  String get walkMapSettingsDeleteAll => '記録をすべて削除';

  @override
  String get walkMapSettingsDeleteAllDescription => 'この端末の位置記録を削除します';

  @override
  String get walkMapSettingsDeleteTitle => '位置の記録をすべて削除しますか？';

  @override
  String get walkMapSettingsDeleteBody => '削除した記録は元に戻せません。';

  @override
  String get walkMapSettingsDeleted => '位置の記録を削除しました';

  @override
  String get walkMapSettingsNeedsAlways => '位置情報を「常に許可」に変更してください';

  @override
  String get walkMapSettingsBlocked => '権限が必要なため記録が停止しています';

  @override
  String get walkMapSettingsOpenSettings => '設定を開く';

  @override
  String get walkMapRationaleTitle => '位置情報を「常に許可」にしてください';

  @override
  String get walkMapRationaleBody =>
      'アプリを閉じても歩いた道を残すには、位置情報を「常に許可」にする必要があります。次に設定画面が開いたら「常に許可」を選んでください。\n\n身体活動はじっとしている間の記録を休んで電池を節約するため、通知は記録中であることを示すために使います。拒否しても記録はできます。\n\n位置の記録はこの端末だけに残ります。';

  @override
  String get walkMapRationaleContinue => '続ける';

  @override
  String get walkMapSettingsDenied => '位置情報の権限がないため記録をオンにできませんでした';

  @override
  String get walkMapEnableFailed => '位置情報の記録をオンにできませんでした。しばらくしてからもう一度お試しください';

  @override
  String get walkMapDisableFailed => '位置情報の記録をオフにできませんでした。しばらくしてからもう一度お試しください';

  @override
  String get walkLogTabMap => '地図';

  @override
  String get walkMapSegmentDay => '今日';

  @override
  String get walkMapSegmentMonth => '1か月';

  @override
  String get walkMapSegmentStory => 'ストーリー';

  @override
  String get walkMapPrevious => '前へ';

  @override
  String get walkMapNext => '次へ';

  @override
  String get walkMapPeriodTitle => '表示する期間';

  @override
  String get walkMapPeriodChange => '期間を変更';

  @override
  String get walkMapFirstRunTitle => '歩いた道を地図に残します';

  @override
  String get walkMapFirstRunBody => '位置はこの端末にだけ保存され、日・月・ストーリーごとに振り返れます';

  @override
  String get walkMapEnable => '位置記録をオンにする';

  @override
  String get walkMapEmptyDay => 'この日の記録はありません';

  @override
  String get walkMapEmptyMonth => 'この月の記録はありません';

  @override
  String get walkMapEmptyStory => 'このストーリーの期間の記録はありません';

  @override
  String get walkMapLoadFailed => '地図の記録を読み込めませんでした';

  @override
  String get walkMapRetry => '再試行';

  @override
  String get walkMapViewStoryOnMap => '地図で見る';

  @override
  String get walkRecordInterval => '記録の間隔';

  @override
  String get walkRecordIntervalHint =>
      '短いほど道を細かく追えますが、電池を多く使います。10m以上動いたときだけ記録します';

  @override
  String get walkRecordIntervalNormal => '通常';

  @override
  String get walkRecordIntervalNormalDetail => '数分ごと・止まっている間は休みます。電池の消費が最も少ない';

  @override
  String walkRecordIntervalSeconds(int seconds) {
    return '$seconds秒ごと';
  }

  @override
  String walkRecordIntervalMinutes(int minutes) {
    return '$minutes分ごと';
  }

  @override
  String walkRecordIntervalMinutesSeconds(int minutes, int seconds) {
    return '$minutes分$seconds秒ごと';
  }

  @override
  String get walkRecordIntervalCustom => '自分で決める';

  @override
  String get walkRecordIntervalCustomDetail => '5秒から10分のあいだで決めます';

  @override
  String get walkRecordOff => '記録をオフにする';

  @override
  String get walkRecordOffDetail => '再開するには地図の「記録オフ」をタップします';

  @override
  String get walkRecordIntervalCustomField => '記録の間隔（秒）';

  @override
  String get walkRecordIntervalCustomUnit => '秒';

  @override
  String walkRecordIntervalCustomRange(int min, int max) {
    return '$min秒から$max秒のあいだで入力してください';
  }

  @override
  String get walkRecordIntervalShortDetail => '道を細かく追います・電池を多く使います';

  @override
  String get walkRecordIntervalLongDetail => 'ときどき記録・電池を少し多く使います';

  @override
  String walkMapRecordOnInterval(String interval) {
    return '位置を記録中・$interval';
  }

  @override
  String walkSettingsLocationInterval(String interval) {
    return 'オン・$interval';
  }

  @override
  String get walkMapRecordOn => '位置を記録中';

  @override
  String get walkMapChipOff => '記録オフ';

  @override
  String get walkMapChipBlocked => '権限が必要';

  @override
  String get walkMapChipBlockedTooltip => '記録オフ・位置の権限が必要';

  @override
  String get walkMapStyle => '地図の種類';

  @override
  String get walkMapFullscreen => '全画面で表示';

  @override
  String get walkMapFullscreenExit => '全画面を終了';

  @override
  String get walkMapStyleStandard => '標準';

  @override
  String get walkMapStyleStandardDetail => '道・建物・お店まで詳しく';

  @override
  String get walkMapStyleSimple => 'シンプル';

  @override
  String get walkMapStyleSimpleDetail => '色を抑えて動線を見やすく';

  @override
  String get walkMapStyleTerrain => '地形';

  @override
  String get walkMapStyleTerrainDetail => '等高線・山の高さまで';

  @override
  String get walkMapStyleSatellite => '衛星';

  @override
  String get walkMapStyleSatelliteDetail => '衛星写真';

  @override
  String get walkMapStyleDark => 'ダーク';

  @override
  String get walkMapStyleDarkDetail => '標準の地図を暗く';

  @override
  String get walkMapTimelineTitle => 'タイムライン';

  @override
  String get walkMapTimelineEmpty => '滞在した場所はありません';

  @override
  String get walkMapFrequentTitle => 'よく行く場所';

  @override
  String get walkMapSpotRanking => '記録の多い場所';

  @override
  String walkMapSpotRankingDescription(String period) {
    return '$period · 記録数順';
  }

  @override
  String get walkMapSpotRankingEmpty => 'この期間に場所付きの記録はありません';

  @override
  String walkMapSpotSummary(int count, String range) {
    return '記録$count件 · $range';
  }

  @override
  String walkMapSpotPin(String name, int count) {
    return '$name、記録$count件';
  }

  @override
  String get walkMapSpotEntriesEmpty => 'この場所に残っている記録はありません';

  @override
  String get walkMapUnnamedPlace => '名前のない場所';

  @override
  String walkMapFrequentRank(int rank) {
    return '$rank位の場所';
  }

  @override
  String walkMapFrequentVisits(int count, String duration) {
    return '$count回・$duration';
  }

  @override
  String walkMapDurationMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String walkMapDurationHours(int hours) {
    return '$hours時間';
  }

  @override
  String walkMapDurationHoursMinutes(int hours, int minutes) {
    return '$hours時間$minutes分';
  }

  @override
  String get walkMapStoryPickerTitle => 'ストーリーを選ぶ';

  @override
  String get walkMapStoryPickerEmpty => '選べるストーリーがありません';

  @override
  String get walkMapStoryOpen => '進行中';

  @override
  String walkMapPinCount(int count) {
    return '記録$count件';
  }

  @override
  String get walkMapPinPreviewOpen => '記録を見る';

  @override
  String walkMapTimeRange(String start, String end) {
    return '$start〜$end';
  }

  @override
  String get walkMapNow => '今';

  @override
  String get walkMapStart => '出発';

  @override
  String get walkMapEnd => '到着';

  @override
  String walkMapStopNumber(int number) {
    return '$number番の場所';
  }

  @override
  String walkMapMoveBetween(String from, String to) {
    return '$from → $to';
  }

  @override
  String walkMapMoveFrom(String from) {
    return '$fromを出発';
  }

  @override
  String walkMapMoveTo(String to) {
    return '$toに到着';
  }

  @override
  String get walkMapMoveUnknown => '移動';

  @override
  String walkMapMoveDetail(String range, String distance, String duration) {
    return '$range · $distance · $duration';
  }

  @override
  String walkMapStayDetail(String range, String duration) {
    return '$range · $duration';
  }

  @override
  String get walkMapGap => '記録なし';

  @override
  String get walkMapCurrentPlace => '現在地';

  @override
  String get walkMapEraseDay => 'この日の位置記録を削除';

  @override
  String walkMapEraseTitle(String date) {
    return '$dateの位置記録を削除しますか？';
  }

  @override
  String get walkMapEraseBody => '削除した記録は元に戻せません。日記と写真の位置はそのまま残ります。';

  @override
  String walkMapErased(String date) {
    return '$dateの位置記録を削除しました';
  }

  @override
  String get walkMapEraseNone => 'その期間に位置記録はありません';

  @override
  String get walkMapEraseFailed => '位置記録を削除できませんでした。後でもう一度お試しください';

  @override
  String get walkMapSettingsErasePick => '日付を選んで削除';

  @override
  String get walkMapSettingsErasePickDescription => '選んだ日の位置記録だけを削除します';

  @override
  String get walkWorkspaceTitle => '作業フォルダ';

  @override
  String get walkWorkspaceOutSection => '保存した結果';

  @override
  String get walkWorkspaceInboxSection => '添付したファイル';

  @override
  String walkWorkspaceUsage(int count, String size) {
    return '$count件 · $size';
  }

  @override
  String get walkWorkspaceEmpty => 'まだファイルがありません';

  @override
  String get walkWorkspaceEmptyHint => '質問で📎から添付するか、回答をファイルに保存してみてください。';

  @override
  String get walkWorkspaceLoadFailed => '作業フォルダを読み込めませんでした';

  @override
  String get walkWorkspaceAttach => '質問に添付';

  @override
  String get walkWorkspaceLongPressHint => 'ファイルを長押しすると添付・共有・削除';

  @override
  String get walkWorkspaceShare => '共有';

  @override
  String get walkWorkspaceDelete => '削除';

  @override
  String get walkWorkspaceDeleteTitle => 'ファイルを削除';

  @override
  String walkWorkspaceDeleteBody(String name) {
    return '$nameを削除しますか？元に戻せません。';
  }

  @override
  String get walkWorkspaceDeleteFailed => '削除できませんでした';

  @override
  String get walkWorkspaceShareFailed => '共有できませんでした';

  @override
  String get walkWorkspaceFileMissing => '削除されたファイルです';

  @override
  String get walkWorkspaceDeletedChip => '削除済み';

  @override
  String get walkWorkspaceView => '表示';

  @override
  String get walkWorkspaceImageUnreadable => 'この写真はアプリで表示できません';

  @override
  String get walkChatWriteTitleCreate => 'ファイルを作成';

  @override
  String get walkChatWriteTitleOverwrite => 'ファイルを上書き';

  @override
  String get walkChatWriteTitleEdit => 'ファイルを編集';

  @override
  String get walkChatWriteTitleDelete => 'ファイルを削除';

  @override
  String walkChatWriteIntentCreate(String assistant) {
    return '$assistantがこのファイルを作成しようとしています';
  }

  @override
  String walkChatWriteIntentOverwrite(String assistant) {
    return '$assistantがこのファイルを上書きしようとしています';
  }

  @override
  String walkChatWriteIntentEdit(String assistant) {
    return '$assistantがこのファイルを編集しようとしています';
  }

  @override
  String walkChatWriteIntentDelete(String assistant) {
    return '$assistantがこのファイルを削除しようとしています';
  }

  @override
  String walkChatWriteReplaces(int count) {
    return '現在の内容$count文字を置き換えます';
  }

  @override
  String get walkChatWriteContext => '変更箇所';

  @override
  String get walkChatWriteOldText => '削除する部分';

  @override
  String get walkChatWriteNewText => '挿入する部分';

  @override
  String walkChatWriteMoreLines(int count) {
    return '… あと$count行';
  }

  @override
  String get walkChatWriteDecline => '拒否';

  @override
  String get walkChatWriteSave => '保存';

  @override
  String get walkChatWriteEdit => '編集';

  @override
  String get walkChatWriteDelete => '削除';

  @override
  String walkChatWriteSaved(String name) {
    return '$nameに保存しました';
  }

  @override
  String get walkChatWriteDeleted => '削除しました';

  @override
  String get walkChatWriteOpen => '開く';

  @override
  String get walkToolsTabWeather => '天気';

  @override
  String get walkToolsTabTransit => '乗換案内';

  @override
  String get walkWeatherCurrentPlace => '現在地';

  @override
  String get walkWeatherLastPlace => '前回の位置';

  @override
  String get walkWeatherConditionClear => '晴れ';

  @override
  String get walkWeatherConditionPartlyCloudy => '晴れ時々曇り';

  @override
  String get walkWeatherConditionCloudy => '曇り';

  @override
  String get walkWeatherConditionFog => '霧';

  @override
  String get walkWeatherConditionDrizzle => '霧雨';

  @override
  String get walkWeatherConditionRain => '雨';

  @override
  String get walkWeatherConditionShowers => 'にわか雨';

  @override
  String get walkWeatherConditionSnow => '雪';

  @override
  String get walkWeatherConditionThunderstorm => '雷雨';

  @override
  String get walkWeatherConditionUnknown => '不明';

  @override
  String walkWeatherTomorrowTime(String time) {
    return '明日$time';
  }

  @override
  String walkWeatherRainLater(String time) {
    return '$timeごろから雨が降ります';
  }

  @override
  String walkWeatherSnowLater(String time) {
    return '$timeごろから雪が降ります';
  }

  @override
  String walkWeatherRainNowStops(String time) {
    return '今、雨が降っています・$timeごろ止みます';
  }

  @override
  String walkWeatherSnowNowStops(String time) {
    return '今、雪が降っています・$timeごろ止みます';
  }

  @override
  String get walkWeatherRainNowLate => '今、雨が降っています・今夜以降に止みます';

  @override
  String get walkWeatherSnowNowLate => '今、雪が降っています・今夜以降に止みます';

  @override
  String get walkWeatherNoRain => '今日は雨の予報はありません';

  @override
  String walkWeatherRainAmount(int probability, String amount) {
    return '最大$probability%・${amount}mm';
  }

  @override
  String walkWeatherRainChance(int probability) {
    return '降水確率 最大$probability%';
  }

  @override
  String get walkWeatherNow => '今';

  @override
  String get walkWeatherToday => '今日';

  @override
  String get walkWeatherTomorrow => '明日';

  @override
  String walkWeatherFeelsLike(String temperature) {
    return '体感 $temperature';
  }

  @override
  String walkWeatherHighLow(String high, String low) {
    return '最高 $high 最低 $low';
  }

  @override
  String get walkWeatherHourly => '1時間ごと';

  @override
  String get walkWeatherDaily => '日ごと';

  @override
  String walkWeatherHumidity(int percent) {
    return '湿度 $percent%';
  }

  @override
  String walkWeatherWind(String speed) {
    return '風 ${speed}m/s';
  }

  @override
  String walkWeatherSunrise(String time) {
    return '日の出 $time';
  }

  @override
  String walkWeatherSunset(String time) {
    return '日の入り $time';
  }

  @override
  String walkWeatherUpdated(String time) {
    return '$time 更新・Open-Meteo';
  }

  @override
  String walkWeatherMinutesAgo(int minutes) {
    return '$minutes分前';
  }

  @override
  String walkWeatherHoursAgo(int hours) {
    return '$hours時間前';
  }

  @override
  String walkWeatherProblemStale(String reason, String age, String place) {
    return '$reason、$ageの$placeの予報です';
  }

  @override
  String walkWeatherProblemLastPlace(String reason, String place) {
    return '$reason、前回の位置($place)の予報です';
  }

  @override
  String walkWeatherProblemLastPlaceUnnamed(String reason) {
    return '$reason、前回の位置の予報です';
  }

  @override
  String get walkWeatherReasonLocationOff => '位置情報がオフのため';

  @override
  String get walkWeatherReasonLocationDenied => '位置情報の権限がないため';

  @override
  String get walkWeatherReasonLocationUnavailable => '位置を取得できないため';

  @override
  String get walkWeatherReasonOffline => 'インターネットに接続されていないため';

  @override
  String get walkWeatherReasonServer => '天気サーバーに接続できないため';

  @override
  String get walkWeatherEmptyLocationOff => '位置情報がオフです';

  @override
  String get walkWeatherEmptyLocationDenied => '位置情報の権限が必要です';

  @override
  String get walkWeatherEmptyLocationDescription => '現在地の天気を表示するには位置情報が必要です';

  @override
  String get walkWeatherEmptyLocationUnavailable => '位置を取得できませんでした';

  @override
  String get walkWeatherEmptyOffline => 'インターネットに接続されていません';

  @override
  String get walkWeatherEmptyServer => '天気を取得できませんでした';

  @override
  String get walkWeatherGrantPermission => '許可する';

  @override
  String get walkWeatherTurnOnLocation => '位置情報をオン';

  @override
  String get walkDiaryComposerDraft => '下書きを作る';

  @override
  String get walkDiaryComposerPosted => '投稿しました';

  @override
  String walkDiaryComposerPostedTo(String story) {
    return '「$story」に投稿しました';
  }

  @override
  String get walkDiaryComposerStory => 'ストーリー';

  @override
  String get walkChatUsageDiaryDraft => '日記の下書き';

  @override
  String get walkChatUsageChatSuggest => 'おすすめの質問';

  @override
  String get walkChatSuggestCaption => '最近の質問から作ったおすすめ';

  @override
  String get walkChatSuggestRefresh => 'おすすめを作り直す';

  @override
  String get walkChatSuggestFailed => 'おすすめの質問を作れませんでした';

  @override
  String get walkDiaryDraftSettingsSection => '自動下書き';

  @override
  String get walkDiaryLocationSettingsSection => '位置';

  @override
  String get walkDiaryAutoLocation => '位置を自動で記録';

  @override
  String get walkDiaryAutoLocationDescription =>
      '新しい記録に現在地を付けます(位置情報を許可しているときのみ)。写真に撮影場所があればそれを優先します。位置は端末にのみ保存されます。';

  @override
  String get walkDiaryDraftSettingsStyle => '基本の文体';

  @override
  String get walkDiaryDraftSettingsIncludePhotosDescription =>
      '作成画面ツールバーの「写真を見せる」と同じ値です。オンの間は下書きを書くときに写真(最大4枚)がAIに送られます。';

  @override
  String get walkDiaryDraftSettingsAutoTags => 'ハッシュタグを自動で付ける';

  @override
  String get walkDiaryDraftSettingsAutoTagsDescription =>
      '下書きを書くとき、内容に合うハッシュタグ(最大5個)も付けます。よく使うタグを優先します。';

  @override
  String get walkDiaryDraftIncludePhotos => '写真を見せる';

  @override
  String get walkDiaryDraftStyleDiary => '日記体';

  @override
  String get walkDiaryDraftStylePolite => '丁寧語';

  @override
  String get walkDiaryDraftStyleSns => 'SNS投稿風';

  @override
  String get walkDiaryDraftStyleMemo => 'メモ体';

  @override
  String get walkDiaryDraftStyleDiaryExample => '聖水洞のカフェで本を読んだ。窓際の席が暖かかった。';

  @override
  String get walkDiaryDraftStylePoliteExample =>
      '聖水洞のカフェで本を読みました。窓際の席が暖かかったです。';

  @override
  String get walkDiaryDraftStyleSnsExample => '聖水洞のカフェで読書タイム ☕ 窓際の席が最高だった';

  @override
  String get walkDiaryDraftStyleMemoExample => '聖水洞のカフェ、読書。窓際の席、暖かい。';

  @override
  String walkDiaryDraftStyleOption(String name, String example) {
    return '$name — $example';
  }

  @override
  String get walkDiaryDraftTitle => '下書きを書く';

  @override
  String get walkDiaryDraftStop => '止める';

  @override
  String get walkDiaryDraftNoKey => '質問の設定でキーを入れると使えます。';

  @override
  String get walkDiaryDraftOpenSettings => '設定を開く';

  @override
  String get walkDiaryComposerDraftRewrite => '書き直す';

  @override
  String get walkDiaryComposerDraftNeedsInput => 'ひとこと書くか、写真を見せるをオンにしてください';

  @override
  String get walkDiaryComposerPhotosUnsupported => 'このモデルは写真を見られません';

  @override
  String walkDiaryDraftPhotosConfirm(int count, String vendor) {
    return '写真が最大$count枚$vendorに送られます。オンの間は下書きを書くたびに送ります。';
  }

  @override
  String walkDiaryDraftPhotosConfirmNoVendor(int count) {
    return '写真が最大$count枚AIに送られます。オンの間は下書きを書くたびに送ります。';
  }

  @override
  String get walkDiaryDraftPhotosConfirmAccept => 'オンにする';

  @override
  String walkDiaryEditorUseTakenTime(String when) {
    return '撮影時刻にする($when)';
  }

  @override
  String get walkDiaryDraftConsentTitle => 'AIに送る';

  @override
  String get walkDiaryComposerDraftApplied => '下書きに置き換えました';

  @override
  String get walkDiaryComposerDraftUndo => '元に戻す';

  @override
  String walkDiaryDraftConsentNotice(String vendor) {
    return '下書きを作るとき、本文欄のメモと記録の時刻・場所の名前・タグが$vendorに送信されます。写真は「写真を見せる」をオンにしたときだけ送ります。キーはこの端末の安全な保存領域にだけあります。';
  }

  @override
  String get walkBackupSettingsTitle => 'バックアップ';

  @override
  String get walkBackupSettingsCreate => 'バックアップファイルを作成';

  @override
  String get walkBackupSettingsRestore => 'バックアップから復元';

  @override
  String get walkBackupSettingsUndo => '復元前に戻す';

  @override
  String walkBackupSettingsLastAt(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日前',
      zero: '今日',
    );
    return '最終バックアップ: $_temp0';
  }

  @override
  String get walkBackupSettingsNever => 'まだバックアップがありません';

  @override
  String get walkBackupSettingsStale => '古い';

  @override
  String get walkBackupSettingsExcluded => 'APIキーとロックは含まれません。復元後にもう一度設定してください。';

  @override
  String get walkBackupSettingsCloudNote =>
      '写真・動画・添付ファイルはGoogleの自動バックアップに含まれません。バックアップファイルを作っておいてください。';

  @override
  String get walkBackupSettingsLocked => '日記のロックを解除するとバックアップ・復元できます';

  @override
  String get walkBackupAreaDiary => '日記';

  @override
  String get walkBackupAreaChat => '質問の会話';

  @override
  String get walkBackupAreaWiki => 'LLMウィキ';

  @override
  String get walkBackupAreaAlarm => 'アラーム';

  @override
  String get walkBackupAreaSettings => 'アプリ設定';

  @override
  String get walkBackupAreaLocation => '位置記録';

  @override
  String get walkBackupAreaSchedule => '予定';

  @override
  String walkBackupCountDiary(int entries, int media) {
    final intl.NumberFormat entriesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String entriesString = entriesNumberFormat.format(entries);
    final intl.NumberFormat mediaNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String mediaString = mediaNumberFormat.format(media);

    return '記録 $entriesString・写真/動画 $mediaString';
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

    return '$conversationsString件・ファイル $filesString';
  }

  @override
  String walkBackupCountNotes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'メモ $countString件',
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
      other: 'アラーム $countString件',
    );
    return '$_temp0';
  }

  @override
  String walkBackupCountPoints(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return '地点 $pointsString';
  }

  @override
  String walkBackupCountSchedule(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '予定 $countString件',
    );
    return '$_temp0';
  }

  @override
  String walkBackupSizeSuffix(String counts, String size) {
    return '$counts（$size）';
  }

  @override
  String get walkBackupSheetTitle => '含めるもの';

  @override
  String get walkBackupSheetEncrypt => 'パスワードでロック';

  @override
  String get walkBackupSheetUnencrypted => 'このファイルは誰でも開けます';

  @override
  String get walkBackupSheetLocationUnencrypted => '位置記録が暗号化されずに保存されます';

  @override
  String get walkBackupSheetPassword => 'パスワード';

  @override
  String get walkBackupSheetPasswordAgain => 'もう一度入力';

  @override
  String get walkBackupSheetPasswordHint => '8文字以上';

  @override
  String get walkBackupSheetPasswordMismatch => 'パスワードが一致しません';

  @override
  String get walkBackupSheetForgetAck => 'パスワードを忘れると復元できません';

  @override
  String get walkBackupSheetSave => '保存先を選ぶ';

  @override
  String walkBackupExported(String size) {
    return 'バックアップしました（$size）';
  }

  @override
  String get walkBackupPasswordTitle => 'バックアップのパスワード';

  @override
  String get walkBackupPasswordOpen => '開く';

  @override
  String get walkBackupPasswordShow => 'パスワードを表示';

  @override
  String get walkBackupPasswordHide => 'パスワードを隠す';

  @override
  String get walkBackupRestoreSheetTitle => '復元するもの';

  @override
  String walkBackupRestoreSheetCreated(String date) {
    return '$date のバックアップ';
  }

  @override
  String get walkBackupRestoreSheetReplaces => '今のデータを置き換えます';

  @override
  String get walkBackupRestoreSheetNewer => 'アプリを更新すると復元できます';

  @override
  String get walkGiveBackupOlder => '古い形式のため復元できません';

  @override
  String get walkGivePeopleSection => 'やりとりした人';

  @override
  String get walkGiveContactsSection => '電話帳';

  @override
  String get walkGiveFindInContacts => '電話帳から探す';

  @override
  String walkGiveAddName(String name) {
    return '「$name」を新しく追加';
  }

  @override
  String walkGiveSamePersonAsk(String name, String josa) {
    return '登録済みの$nameさんと同じ人ですか？';
  }

  @override
  String get walkGiveSamePerson => '同じ人';

  @override
  String get walkGiveOtherPerson => '別の人';

  @override
  String get walkGiveTypeWedding => '結婚';

  @override
  String get walkGiveTypeFuneral => '葬儀';

  @override
  String get walkGiveTypeBirthday => '誕生日';

  @override
  String get walkGiveTypeFirstBirthday => '1歳のお祝い';

  @override
  String get walkGiveTypeHoliday => '季節の行事';

  @override
  String get walkGiveTypeOther => 'その他';

  @override
  String walkGiveEventOf(String name, String type) {
    return '$nameさんの$type';
  }

  @override
  String walkGiveEventMine(String type) {
    return '自分の$type';
  }

  @override
  String walkGiveEventInMonth(String month, String type) {
    return '$monthの$type';
  }

  @override
  String walkGiveItemCount(int count) {
    return '品物$count点';
  }

  @override
  String get walkGiveItem => '品物（任意）';

  @override
  String walkGiveNewEventOn(String when) {
    return '新しい行事 · $when';
  }

  @override
  String get walkGiveToday => '今日';

  @override
  String get walkGiveEventGone => '削除された行事です';

  @override
  String get walkGiveEventSheetTitle => 'どの行事ですか？';

  @override
  String walkGiveBaseDate(String date) {
    return '基準日 · $date';
  }

  @override
  String get walkGiveBaseDateHint => 'この日付で行事を探し、なければ新しく作ります';

  @override
  String get walkGiveNewEvent => '新しい行事にする';

  @override
  String get walkGiveNewEventHint => '似た行事があっても別に記録します';

  @override
  String walkGiveTypeEvents(String type) {
    return '$typeの行事';
  }

  @override
  String get walkGiveEventTitle => '行事の名前';

  @override
  String walkGiveGivenTo(String name, String type) {
    return '$nameさんにあげたもの（$type）';
  }

  @override
  String walkGiveReceivedFrom(String name, String type) {
    return '$nameさんからもらったもの（$type）';
  }

  @override
  String walkGiveMoreEntries(int count) {
    return 'ほか$count件';
  }

  @override
  String walkGiveSavedNotice(String name, int count) {
    return '$nameさんを記録しました · 今回$count人';
  }

  @override
  String get walkGiveTypeNameHint => '例: 引っ越し祝い、お見舞い';

  @override
  String get walkGiveDiscardTitle => '入力中の内容を破棄しますか？';

  @override
  String get walkGiveDiscardBody => '入力した内容は保存されません。';

  @override
  String get walkGiveDiscard => '破棄';

  @override
  String get walkBackupRestoreAction => '復元';

  @override
  String get walkBackupRestoreConfirmTitle => '復元しますか？';

  @override
  String walkBackupRestoreConfirmBody(String date) {
    return '選んだ項目の今のデータをバックアップ（$date）のものに置き換えます。今のデータは元に戻すためにしばらく保管されます。';
  }

  @override
  String get walkBackupUndoConfirmTitle => '復元前に戻しますか？';

  @override
  String get walkBackupUndoConfirmBody => '最後の復元で変わった項目を復元前のデータに戻します。一度だけできます。';

  @override
  String get walkBackupUndoConfirmAction => '元に戻す';

  @override
  String get walkBackupResultTitle => '復元が完了しました';

  @override
  String get walkBackupResultRestart => 'アプリを再起動します。';

  @override
  String get walkBackupRestartAction => '再起動';

  @override
  String get walkBackupNoticeAlarmSound => 'バックアップにないアラーム音は標準の音に変更しました。';

  @override
  String get walkBackupNoticeAlarmResync =>
      'アラームを再設定できませんでした。アラーム画面を開くと再設定します。';

  @override
  String get walkBackupNoticeScheduleResync =>
      '予定の通知を再設定できませんでした。予定画面を開くと再設定します。';

  @override
  String get walkBackupNoticeAlarmPermission => 'アラームの権限をオンにしてください。';

  @override
  String get walkBackupNoticeLocationOff => '位置記録はオフです。地図設定でオンにしてください。';

  @override
  String get walkBackupNoticeLocationRetention => '保管期間を過ぎた位置記録は次の整理で削除されます。';

  @override
  String get walkBackupNoticeApiKey => '質問のAPIキーをもう一度入力してください。';

  @override
  String get walkBackupNoticeTransitKey => '乗換案内のODsayキーをもう一度入力してください。';

  @override
  String get walkBackupRecoveryTitle => 'アプリを再起動してください';

  @override
  String get walkBackupRecoveryBody => '復元を完了できませんでした。再起動すると復元前のデータに戻します。';

  @override
  String get walkBackupStepExporting => 'バックアップファイルを作成中…';

  @override
  String get walkBackupStepSaving => '保存中…';

  @override
  String get walkBackupStepInspecting => 'バックアップファイルを確認中…';

  @override
  String get walkBackupStepRestoring => '復元中…';

  @override
  String get walkBackupStepUndoing => '元に戻しています…';

  @override
  String get walkBackupFailNotBackup => 'バックアップファイルではありません';

  @override
  String get walkBackupFailNewer => '新しいバージョンのアプリで作ったバックアップです。アプリを更新してください';

  @override
  String get walkBackupFailPassword => 'パスワードが違うか、ファイルが壊れています';

  @override
  String get walkBackupFailIntegrity => 'バックアップファイルが壊れています';

  @override
  String get walkBackupFailNoSpace => '空き容量が足りません';

  @override
  String get walkBackupFailCancelled => 'キャンセルしました';

  @override
  String get walkBackupFailIo => 'バックアップ作業ができませんでした';

  @override
  String get walkTransitSettingsTitle => '乗換案内の設定';

  @override
  String get walkTransitKeyTitle => 'ODsayキー';

  @override
  String get walkTransitKeyEmpty => 'キーがありません';

  @override
  String get walkTransitKeyStatusConnected => '接続済み';

  @override
  String get walkTransitKeyStatusUnverified => '未確認';

  @override
  String get walkTransitKeyInputHint => 'キーを貼り付け';

  @override
  String get walkTransitKeySave => '保存';

  @override
  String get walkTransitKeyDelete => 'キーを削除';

  @override
  String get walkTransitKeyDeleteTitle => '乗換案内のキーを削除しますか？';

  @override
  String get walkTransitKeyDeleteBody =>
      '保存したキーがこの端末から削除されます。再び使うにはキーを入れ直してください。';

  @override
  String get walkTransitKeySaved => '乗換案内のキーを接続しました';

  @override
  String get walkTransitKeySavedUnverified => '確認せずに保存しました';

  @override
  String get walkTransitKeySaveFailed => 'キーを保存できませんでした';

  @override
  String get walkTransitKeyDeleted => 'キーを削除しました';

  @override
  String get walkTransitKeyDeleteFailed => 'キーを削除できませんでした';

  @override
  String get walkTransitKeyUnverifiedTitle => 'キーを確認できませんでした';

  @override
  String get walkTransitKeyUnverifiedBody => 'それでも保存しますか？';

  @override
  String get walkTransitKeyUnverifiedConfirm => 'それでも保存';

  @override
  String get walkTransitFailureCause => '原因';

  @override
  String get walkTransitKeyNetworkFailed => 'ODsayに接続できませんでした';

  @override
  String get walkTransitKeyRejectedHint =>
      'ODsayコンソール(lab.odsay.com)でこのキーのプラットフォームと登録値を確認してください。Androidキーはパッケージ名com.karma.walk、サーバーキーは登録したIP、WebキーはURIから呼ぶときだけ使えます。';

  @override
  String walkTransitKeyUnverifiedBodyWithCause(String cause) {
    return '原因: $cause\n\nそれでも保存しますか?';
  }

  @override
  String get walkTransitUnexpected => '予期しないエラーが発生しました';

  @override
  String get walkTransitKeyGuide =>
      'lab.odsay.com でキーを発行します。プラットフォームはAndroid、パッケージ名は com.karma.walk で登録してください。';

  @override
  String get walkTransitFrom => '出発';

  @override
  String get walkTransitTo => '到着';

  @override
  String get walkTransitSwap => '出発・到着を入れ替え';

  @override
  String get walkTransitPickHint => 'タップして選択';

  @override
  String get walkTransitLocating => '現在地を取得中…';

  @override
  String get walkTransitLocationFailed => '現在地を取得できません・タップして選択';

  @override
  String get walkTransitCurrentLocation => '現在地';

  @override
  String get walkTransitHome => '自宅';

  @override
  String get walkTransitWork => '職場';

  @override
  String get walkTransitMyPlaces => 'マイプレイス';

  @override
  String get walkTransitFrequent => 'よく行く場所';

  @override
  String get walkTransitRecent => '最近';

  @override
  String get walkTransitPlaceFallback => '選んだ場所';

  @override
  String get walkTransitIdle => '到着地を選んでください';

  @override
  String get walkTransitIdleFrom => '出発地を選んでください';

  @override
  String get walkTransitIdleBody => '出発と到着が決まるとすぐに経路を検索します';

  @override
  String walkTransitFetchedAgo(int minutes) {
    return '$minutes分前の結果';
  }

  @override
  String get walkTransitFetchedJustNow => 'たった今の結果';

  @override
  String get walkTransitRefresh => '更新';

  @override
  String get walkTransitNote => '乗換・待ち時間は含まれない場合があります';

  @override
  String walkTransitTotal(int minutes) {
    return '$minutes分';
  }

  @override
  String walkTransitTotalHours(int hours, int minutes) {
    return '$hours時間$minutes分';
  }

  @override
  String walkTransitTotalHoursOnly(int hours) {
    return '$hours時間';
  }

  @override
  String walkTransitTransfers(int count) {
    return '乗換 $count';
  }

  @override
  String walkTransitWalk(int minutes) {
    return '徒歩 $minutes分';
  }

  @override
  String walkTransitFare(String fare) {
    return '$fareウォン';
  }

  @override
  String get walkTransitMissingKey => '乗換案内のキーが必要です';

  @override
  String get walkTransitMissingKeyBody => 'ODsayキーを入れると公共交通の経路が見られます';

  @override
  String get walkTransitOpenKeySettings => 'キー設定';

  @override
  String get walkTransitKeyRejected => 'ODsayがキーを受け付けませんでした';

  @override
  String get walkTransitQuota => '今日の無料枠を使い切りました';

  @override
  String get walkTransitQuotaBody => '明日また検索できます';

  @override
  String get walkTransitNetwork => 'インターネット接続を確認してください';

  @override
  String get walkTransitNoRoute => '公共交通の経路がありません';

  @override
  String get walkTransitTooClose => '歩いて行ける距離です';

  @override
  String get walkTransitTooCloseBody => '出発地と到着地が近すぎて経路がありません';

  @override
  String get walkTransitServer => '経路を検索できませんでした';

  @override
  String get walkTransitMenuKeySettings => '乗換案内のキー設定';

  @override
  String get walkTransitSearchHint => '駅・停留所・住所を検索';

  @override
  String get walkTransitSetHome => '自宅を設定';

  @override
  String get walkTransitSetWork => '職場を設定';

  @override
  String get walkTransitSaveHint => '長押しで今の場所を保存';

  @override
  String get walkTransitSavedHome => '自宅として保存しました';

  @override
  String get walkTransitSavedWork => '職場として保存しました';

  @override
  String get walkTransitSaveNothing => '先に場所を選んでください';

  @override
  String get walkTransitSaveFailed => '保存できませんでした';

  @override
  String get walkTransitResults => '検索結果';

  @override
  String walkTransitFindAddress(String query) {
    return '住所で検索:「$query」';
  }

  @override
  String get walkTransitLocateFailed => '現在地を取得できませんでした';

  @override
  String get walkTransitDetailTitle => '経路の詳細';

  @override
  String walkTransitLegWalk(int minutes, int meters) {
    return '徒歩 $minutes分(${meters}m)';
  }

  @override
  String walkTransitLegTransferWalk(int minutes) {
    return '乗換徒歩 $minutes分';
  }

  @override
  String walkTransitLegStops(String start, String end) {
    return '$start → $end';
  }

  @override
  String walkTransitLegSubwayInfo(int count, int minutes) {
    return '$count駅・$minutes分';
  }

  @override
  String walkTransitLegWay(String way) {
    return '$way方面';
  }

  @override
  String walkTransitLegBusInfo(int count, int minutes) {
    return '$count停留所・$minutes分';
  }

  @override
  String get walkChatUsageStoryClassify => 'ストーリー選び';

  @override
  String get walkDiaryStoryAiTitle => 'このストーリーに投稿しますか？';

  @override
  String get walkDiaryStoryAiNewLabel => '新しいストーリー';

  @override
  String get walkDiaryStoryAiNewHint => 'ストーリー名';

  @override
  String get walkDiaryStoryAiAccept => 'ここに投稿';

  @override
  String get walkDiaryStoryAiCreateAccept => '作って投稿';

  @override
  String get walkDiaryStoryAiOther => '別のストーリーを選ぶ';

  @override
  String get walkDiaryStoryAiConsentTitle => 'AIがストーリーを選ぶ';

  @override
  String walkDiaryStoryAiConsentNotice(String vendor) {
    return '投稿するとき、本文・時刻・場所の名前・タグと、進行中のストーリー名・各ストーリーの最近の記録数件の冒頭が$vendorに送信され、合うストーリーを選びます。日記の設定でオフにできます。';
  }

  @override
  String get walkDiaryStoryAiConsentAccept => 'オンにする';

  @override
  String get walkDiaryStoryAiConsentDecline => '使わない';

  @override
  String get walkDiaryStoryAiSetting => 'AIがストーリーを選ぶ';

  @override
  String get walkDiaryStoryAiSettingDescription =>
      '投稿するときに合うストーリーをおすすめしたり、新しいストーリーを提案します。「質問」で接続したキーを使います。';

  @override
  String walkDiaryStoryBundled(int count, String title) {
    return '$count件の記録をストーリー「$title」にまとめました';
  }

  @override
  String get walkDiaryStoryAutoBadge => '自動';

  @override
  String get walkChatToolGenerateImage => '画像を作成中';

  @override
  String get walkChatToolMadeImage => '画像を作成しました';

  @override
  String get walkChatToolFillForm => '作成画面を入力中';

  @override
  String get walkChatToolFilledForm => '作成画面を入力しました';

  @override
  String walkChatEventFormOpen(String title, String when) {
    return '予定の作成を開く — $title · $when';
  }

  @override
  String walkChatEventFormSaved(String title, String when) {
    return '保存済み — $title · $when';
  }

  @override
  String walkChatDiaryFormOpen(String first) {
    return '日記を開く — $first';
  }

  @override
  String walkChatDiaryFormSaved(String first) {
    return '投稿済み — $first';
  }

  @override
  String get walkDiaryAiFillHint => '例: 今日は友だちと川沿いを自転車で走った';

  @override
  String get walkChatEventSaved => '予定に保存しました';

  @override
  String get walkChatToolImageFailed => '画像を作れませんでした';

  @override
  String get walkChatUsageImageGenerate => '画像作成';

  @override
  String get walkChatToolSearchChats => '過去の会話を検索中';

  @override
  String walkChatToolFoundChats(int count) {
    return '過去の会話$count件';
  }

  @override
  String get walkChatUsageAutoMemory => '自動メモリ';

  @override
  String get walkChatAutoMemory => '会話を自動で記憶';

  @override
  String get walkChatAutoMemoryNote =>
      '会話を離れると(新しい会話・別の会話・タブ移動・アプリを閉じる)、その会話から長く使える内容(あなたについての事実・好み・進行中のこと・決めたこと)をWikiに保存し、次の会話で過去の会話を検索して参考にします。整理のため会話の文章が接続したベンダーの低価格モデルに送られます。';

  @override
  String get walkChatAutoMemoryFailed => '設定を変更できませんでした';

  @override
  String get walkChatWikiAutoBadge => '自動';

  @override
  String get walkChatToneTitle => '口調';

  @override
  String get walkChatToneStandard => '標準';

  @override
  String get walkChatToneWarm => 'やさしい丁寧語';

  @override
  String get walkChatToneCasual => '友達みたいにタメ口';

  @override
  String get walkChatToneTerse => '短くそっけなく';

  @override
  String get walkChatToneCustom => '自分で入力';

  @override
  String get walkChatToneCustomTitle => '口調を入力';

  @override
  String get walkChatToneCustomHint => '例: 丁寧語で、絵文字は少しだけ';

  @override
  String get walkChatToneSheetHint => '次の質問からこの口調で答えます';

  @override
  String get walkChatImageGenTitle => '画像を作る';

  @override
  String get walkChatImageGenHint =>
      'OpenAIに接続しているとき、頼むと画像を作って回答に添えます。1枚ごとに料金がかかります';

  @override
  String get walkChatAnswerSection => '回答';

  @override
  String get walkChatImageMissing => '画像が見つかりません';

  @override
  String get walkChatCopyText => 'テキストをコピー';

  @override
  String get walkChatCopied => 'コピーしました';

  @override
  String get walkScheduleAllDay => '終日';

  @override
  String get walkScheduleTomorrow => '明日';

  @override
  String walkScheduleDayOf(int index, int total) {
    return '($index/$total日目)';
  }

  @override
  String walkScheduleEveryDay(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n日ごと',
      one: '毎日',
    );
    return '$_temp0';
  }

  @override
  String walkScheduleEveryWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n週間ごと',
      one: '毎週',
    );
    return '$_temp0';
  }

  @override
  String walkScheduleEveryMonth(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$nか月ごと',
      one: '毎月',
    );
    return '$_temp0';
  }

  @override
  String walkScheduleEveryYear(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n年ごと',
      one: '毎年',
    );
    return '$_temp0';
  }

  @override
  String get walkScheduleWeekdaySeparator => '、';

  @override
  String walkScheduleOnWeekdays(String days) {
    return '$days';
  }

  @override
  String walkScheduleOnMonthDay(int day) {
    return '$day日';
  }

  @override
  String walkScheduleOnNthWeekday(String nth, String weekday) {
    return '第$nth$weekday';
  }

  @override
  String walkScheduleOnLastWeekday(String weekday) {
    return '最終$weekday';
  }

  @override
  String get walkScheduleOnLastDay => '月末';

  @override
  String walkScheduleUntil(String date) {
    return '$dateまで';
  }

  @override
  String walkScheduleCount(int n) {
    return '$n回';
  }

  @override
  String get walkScheduleReminderAtStart => '開始時刻';

  @override
  String get walkScheduleReminderSameDay => '当日';

  @override
  String walkScheduleReminderMinutesBefore(int n) {
    return '$n分前';
  }

  @override
  String walkScheduleReminderHoursBefore(int n) {
    return '$n時間前';
  }

  @override
  String walkScheduleReminderDaysBefore(int n) {
    return '$n日前';
  }

  @override
  String walkScheduleReminderWeeksBefore(int n) {
    return '$n週間前';
  }

  @override
  String get walkScheduleViewMonth => '月';

  @override
  String get walkScheduleViewWeek => '週';

  @override
  String get walkScheduleViewDay => '日';

  @override
  String get walkScheduleViewList => 'リスト';

  @override
  String get walkScheduleToday => '今日';

  @override
  String get walkSchedulePrevious => '前へ';

  @override
  String get walkScheduleNext => '次へ';

  @override
  String get walkScheduleEmptyFirst => '予定を書いておくと時間どおりにお知らせします';

  @override
  String get walkScheduleEmptyDay => 'この日の予定はありません';

  @override
  String get walkScheduleEmptyUpcoming => 'これからの予定はありません';

  @override
  String walkScheduleShowEarlier(String month) {
    return '$monthの予定を見る';
  }

  @override
  String get walkScheduleListRange => '1年先までの予定です';

  @override
  String get walkScheduleLoadFailed => '予定を読み込めませんでした';

  @override
  String walkScheduleDayCell(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$date、予定$count件',
      zero: '$date、予定なし',
    );
    return '$_temp0';
  }

  @override
  String walkScheduleMore(int count) {
    return '+$count';
  }

  @override
  String get walkScheduleRepeats => '繰り返し';

  @override
  String get walkScheduleDefaultCategory => 'マイ予定';

  @override
  String get walkScheduleNewEvent => '新しい予定';

  @override
  String get walkScheduleNewAllDayEvent => '新しい終日の予定';

  @override
  String get walkScheduleEditEvent => '予定を編集';

  @override
  String get walkScheduleEdit => '編集';

  @override
  String get walkScheduleDuplicate => '複製';

  @override
  String get walkScheduleDelete => '削除';

  @override
  String get walkScheduleClose => '閉じる';

  @override
  String get walkScheduleTitle => 'タイトル';

  @override
  String get walkScheduleUntitled => '(タイトルなし)';

  @override
  String get walkScheduleStart => '開始';

  @override
  String get walkScheduleEnd => '終了';

  @override
  String get walkScheduleEndBeforeStart => '終了が開始より前になっています';

  @override
  String walkScheduleOverlap(String title, int others) {
    String _temp0 = intl.Intl.pluralLogic(
      others,
      locale: localeName,
      other: '同じ時間に別の予定があります: $title ほか$others件',
      zero: '同じ時間に別の予定があります: $title',
    );
    return '$_temp0';
  }

  @override
  String get walkScheduleCategory => 'カテゴリ';

  @override
  String get walkSchedulePlace => '場所';

  @override
  String get walkScheduleFindPlace => '場所を探す';

  @override
  String get walkScheduleNote => 'メモ';

  @override
  String get walkScheduleReminder => '通知';

  @override
  String get walkScheduleWhen => '日時';

  @override
  String get walkScheduleDiscardTitle => '編集をやめますか?';

  @override
  String get walkScheduleDiscardContent => '変更した内容は保存されません。';

  @override
  String get walkScheduleDiscardConfirm => 'やめる';

  @override
  String get walkScheduleSaveFailed => '予定を保存できませんでした';

  @override
  String get walkScheduleGone => '削除された予定です';

  @override
  String get walkScheduleRuleUnreadable => '繰り返しルールを読み取れないため、最初の予定だけを表示しています';

  @override
  String get walkScheduleDeleteTitle => '予定を削除しますか?';

  @override
  String get walkScheduleDeleteContent => 'ごみ箱に移動します。30日後に完全に削除されます。';

  @override
  String get walkScheduleDeleteSeriesContent =>
      'この予定の繰り返しをすべてごみ箱に移動します。30日後に完全に削除されます。';

  @override
  String get walkScheduleTrashed => '予定をごみ箱に移動しました';

  @override
  String get walkScheduleTrashFailed => 'ごみ箱に移動できませんでした。もう一度お試しください';

  @override
  String get walkScheduleUndo => '元に戻す';

  @override
  String get walkScheduleRestoreFailed => '元に戻せませんでした';

  @override
  String get walkScheduleEmptyFirstHint => '＋ をタップして最初の予定を追加しましょう';

  @override
  String get walkScheduleLongPressHint => '予定を長押しすると編集・複製・削除';

  @override
  String get walkScheduleGridHint => '空いた時間を長押しすると新しい予定、予定を長押しすると編集・複製・削除';

  @override
  String get walkScheduleRepeatNone => 'なし';

  @override
  String get walkScheduleRepeatCustom => 'カスタム';

  @override
  String get walkScheduleRepeatInterval => '間隔';

  @override
  String get walkScheduleRepeatIntervalRange => '1〜99で入力してください';

  @override
  String get walkScheduleRepeatUnitDay => '日';

  @override
  String get walkScheduleRepeatUnitWeek => '週';

  @override
  String get walkScheduleRepeatUnitMonth => 'か月';

  @override
  String get walkScheduleRepeatUnitYear => '年';

  @override
  String get walkScheduleRepeatWeekdays => '曜日';

  @override
  String get walkScheduleRepeatMonthDay => '日にち';

  @override
  String get walkScheduleRepeatEnds => '繰り返しの終了';

  @override
  String get walkScheduleRepeatEndNever => 'なし';

  @override
  String get walkScheduleRepeatEndUntil => '日付まで';

  @override
  String get walkScheduleRepeatEndCount => '回数';

  @override
  String get walkScheduleRepeatCountRange => '1〜999で入力してください';

  @override
  String get walkScheduleRepeatLastDay => '最終日';

  @override
  String get walkScheduleRepeatUntilBeforeStart => '繰り返しの終了日が最初の予定より前です';

  @override
  String get walkScheduleRepeatDone => '完了';

  @override
  String walkScheduleRepeatMovedStart(String date) {
    return '繰り返しに合わせて$dateに移して保存します';
  }

  @override
  String walkScheduleRepeatMovedFollowing(String date) {
    return '「これ以降すべて」で変更すると$dateからになります';
  }

  @override
  String walkScheduleAllBecomes(String date, String rule) {
    return '繰り返し全体が変わります。$dateから$rule。';
  }

  @override
  String walkScheduleAllSingle(String date) {
    return '$dateだけが残ります。';
  }

  @override
  String walkScheduleViewedGone(String date) {
    return '表示していた$dateにはなくなります。';
  }

  @override
  String walkScheduleViewedStays(String date) {
    return '表示していた$dateにはそのまま残ります。';
  }

  @override
  String get walkScheduleRepeatShifted =>
      '移した日付に合わせた繰り返しです。この予定だけ変更する場合、繰り返しはそのままです';

  @override
  String get walkScheduleRepeatOverridden => '個別に変更した予定のため、ここでは繰り返しを変更できません';

  @override
  String get walkScheduleRepeatUnreadable => '読み取れない繰り返し';

  @override
  String get walkScheduleRepeatUnreadableLocked =>
      '繰り返しのルールを読み取れないため、日時と繰り返しは変更できません。その他の変更は繰り返し全体に保存します';

  @override
  String get walkScheduleRepeatAllOnly => '変更はすべての繰り返しに保存されます';

  @override
  String get walkScheduleScopeEditTitle => 'どこまで変更しますか？';

  @override
  String get walkScheduleScopeDeleteTitle => 'どこまで削除しますか？';

  @override
  String get walkScheduleScopeThis => 'この予定のみ';

  @override
  String get walkScheduleScopeFollowing => 'これ以降すべて';

  @override
  String get walkScheduleScopeAll => 'すべて';

  @override
  String get walkScheduleDropTitle => 'このまま保存しますか？';

  @override
  String walkScheduleDropOverrides(int n) {
    return '個別に変更した日$n件';
  }

  @override
  String walkScheduleDropCancelled(int n) {
    return '削除した日$n件';
  }

  @override
  String walkScheduleDropContent(String items) {
    return '$itemsがなくなります。';
  }

  @override
  String get walkScheduleChangedMeanwhile => 'その間に予定が変わりました。確認してもう一度保存してください';

  @override
  String get walkScheduleChangedMeanwhileDelete => 'その間に予定が変わったため、削除しませんでした';

  @override
  String get walkScheduleEdited => '予定を変更しました';

  @override
  String get walkScheduleEditedAll => 'すべての繰り返しに保存しました';

  @override
  String get walkScheduleDeleted => '予定を削除しました';

  @override
  String get walkScheduleDeleteFailed => '予定を削除できませんでした。もう一度お試しください';

  @override
  String get walkScheduleUndoConflict => 'その間に予定が変わったため、元に戻しませんでした';

  @override
  String get walkScheduleSettingsTitle => '予定設定';

  @override
  String get walkScheduleWeekStart => '週の始まり';

  @override
  String get walkScheduleWeekStartHint => '予定のカレンダーにだけ適用されます';

  @override
  String get walkScheduleDefaultReminders => 'デフォルトの通知';

  @override
  String get walkScheduleDefaultRemindersHint => '新しい予定に付く通知です';

  @override
  String get walkScheduleTimedEvents => '時刻のある予定';

  @override
  String get walkScheduleAllDayEvents => '終日の予定';

  @override
  String get walkScheduleAllDayReminderTime => '終日の予定の通知時刻';

  @override
  String get walkScheduleReminderNone => 'なし';

  @override
  String get walkScheduleNotificationDescription => '予定の通知を表示します';

  @override
  String get walkScheduleExactAlarmDescription => '予定の通知が時刻どおりに届きます';

  @override
  String get walkScheduleSettingsSaveFailed => '設定を保存できませんでした';

  @override
  String get walkScheduleCategories => 'カテゴリ管理';

  @override
  String get walkScheduleCategoryNew => '新しいカテゴリ';

  @override
  String get walkScheduleCategoryEdit => 'カテゴリを編集';

  @override
  String get walkScheduleCategoryName => '名前';

  @override
  String get walkScheduleCategoryColor => '色';

  @override
  String walkScheduleColorName(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'blue': '青',
      'red': '赤',
      'green': '緑',
      'orange': 'オレンジ',
      'purple': '紫',
      'cyan': '青緑',
      'pink': 'ピンク',
      'other': 'オリーブ',
    });
    return '$_temp0';
  }

  @override
  String get walkScheduleCategorySave => '保存';

  @override
  String get walkScheduleCategoryHint =>
      'オフにしたカテゴリの予定は表示されませんが、通知は届きます。カテゴリを長押しすると編集・削除';

  @override
  String get walkScheduleCategoryDeleteTitle => 'カテゴリを削除しますか?';

  @override
  String walkScheduleCategoryDeleteContent(String target) {
    return 'このカテゴリの予定は「$target」に移動します。';
  }

  @override
  String get walkScheduleCategoryDeleted => 'カテゴリを削除しました';

  @override
  String get walkScheduleCategoryDeleteFailed => 'カテゴリを削除できませんでした。もう一度お試しください';

  @override
  String get walkScheduleCategorySaveFailed => 'カテゴリを保存できませんでした。もう一度お試しください';

  @override
  String get walkScheduleCategoriesLoadFailed => 'カテゴリを読み込めませんでした';

  @override
  String get walkScheduleTrash => 'ごみ箱';

  @override
  String get walkScheduleTrashEmpty => 'ごみ箱は空です';

  @override
  String walkScheduleTrashDaysLeft(int days) {
    return 'あと$days日';
  }

  @override
  String get walkScheduleTrashDueToday => '今日削除されます';

  @override
  String get walkScheduleTrashHint => '予定をタップすると元に戻すか完全に削除できます。30日後に自動で削除されます。';

  @override
  String get walkScheduleTrashRestore => '元に戻す';

  @override
  String get walkScheduleTrashPurge => '完全に削除';

  @override
  String get walkScheduleTrashPurgeTitle => '完全に削除しますか?';

  @override
  String get walkScheduleTrashPurgeContent => '元に戻せません。';

  @override
  String get walkScheduleTrashPurgeSeriesContent =>
      'この予定の繰り返しすべてが削除されます。元に戻せません。';

  @override
  String get walkScheduleTrashRestored => '予定を元に戻しました';

  @override
  String get walkScheduleTrashPurged => '予定を完全に削除しました';

  @override
  String get walkScheduleTrashRestoreFailed => '元に戻せませんでした。もう一度お試しください';

  @override
  String get walkScheduleTrashPurgeFailed => '削除できませんでした。もう一度お試しください';

  @override
  String get walkScheduleReminderAdd => '通知を追加';

  @override
  String walkScheduleReminderMax(int n) {
    return '$n件まで追加できます';
  }

  @override
  String walkScheduleReminderRemove(String label) {
    return '通知を外す: $label';
  }

  @override
  String get walkScheduleReminderCustom => 'カスタム';

  @override
  String get walkScheduleReminderAmount => 'どのくらい前';

  @override
  String get walkScheduleReminderUnitMinute => '分';

  @override
  String get walkScheduleReminderUnitHour => '時間';

  @override
  String get walkScheduleReminderUnitDay => '日';

  @override
  String walkScheduleReminderTooFar(int days) {
    return '$days日前まで設定できます';
  }

  @override
  String get walkScheduleReminderDuplicate => 'すでに設定されている通知です';

  @override
  String get walkScheduleReminderAddConfirm => '追加';

  @override
  String get walkScheduleRemindersFailed => '通知を設定できませんでした';

  @override
  String get walkScheduleNotificationBlocked => '通知がオフのため、予定をお知らせできません';

  @override
  String get walkScheduleSearch => '予定を検索';

  @override
  String get walkScheduleSearchHint => 'タイトル・メモ・場所で探す';

  @override
  String get walkScheduleSearchPrompt => '探す言葉を入力してください';

  @override
  String get walkScheduleSearchNoResults => '見つかる予定がありません';

  @override
  String walkScheduleHiddenCategories(int count) {
    return '非表示のカテゴリ $count件';
  }

  @override
  String get walkScheduleHiddenCategoriesShow => 'カテゴリを見る';

  @override
  String get walkScheduleCategoryHidden => '非表示';

  @override
  String get walkScheduleSavedHidden => '非表示のカテゴリに保存しました。予定画面には表示されません';

  @override
  String get walkScheduleCategoryDeleteHidden =>
      'そのカテゴリは現在非表示のため、予定画面には表示されません。通知は届きます。';

  @override
  String get walkScheduleViewTodo => 'やること';

  @override
  String get walkTodoAddTitle => 'やることを追加';

  @override
  String walkScheduleDayTodos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'やること$count件',
    );
    return '$_temp0';
  }

  @override
  String get walkTodoGroupOverdue => '期限切れ';

  @override
  String get walkTodoGroupToday => '今日';

  @override
  String get walkTodoGroupUpcoming => 'これから';

  @override
  String get walkTodoGroupSomeday => '日付なし';

  @override
  String walkTodoGroupDone(int count) {
    return '完了 $count';
  }

  @override
  String get walkTodoClearDone => '完了を消す';

  @override
  String walkTodoClearDoneTitle(int count) {
    return '完了した$count件を削除しますか？';
  }

  @override
  String get walkTodoClearDoneBody => '削除すると元に戻せません。';

  @override
  String get walkTodoEmpty => 'やることを書き留めましょう';

  @override
  String get walkTodoInputHint => 'やることを短く入力';

  @override
  String get walkTodoSend => '追加';

  @override
  String get walkTodoAiWorking => '整理中…';

  @override
  String get walkTodoAiFailed => 'AIで整理できなかったので、そのまま追加しました';

  @override
  String get walkTodoDeleted => 'やることを削除しました';

  @override
  String get walkTodoUndo => '元に戻す';

  @override
  String walkTodoAdded(int count) {
    return 'やることを$count件追加しました';
  }

  @override
  String get walkTodoSaveFailed => 'やることを保存できませんでした';

  @override
  String get walkTodoLoadFailed => 'やることを読み込めませんでした';

  @override
  String get walkTodoConfirmTitle => 'やることを確認';

  @override
  String walkTodoConfirmAdd(int count) {
    return '$count件追加';
  }

  @override
  String get walkTodoDueNone => '期限なし';

  @override
  String get walkTodoDueClear => '期限をクリア';

  @override
  String get walkTodoDueLabel => '期限';

  @override
  String get walkTodoEditTitle => 'やることを編集';

  @override
  String get walkTodoTitleLabel => 'タイトル';

  @override
  String get walkTodoNoteLabel => 'メモ';

  @override
  String get walkTodoDone => '完了';

  @override
  String get walkChatUsageTodoParse => 'やること整理';

  @override
  String get walkAiFillHint => 'AIで入力 — 短く書いてください';

  @override
  String get walkAiFillSend => 'AIで入力';

  @override
  String get walkAiFillWorking => 'AIが入力中…';

  @override
  String get walkAiFillConsentTitle => 'AIで入力';

  @override
  String get walkAiFillConsentAccept => 'オンにする';

  @override
  String get walkAiFillConsentDecline => 'しない';

  @override
  String get walkAiFillSettingTitle => 'AIで入力';

  @override
  String get walkAiFillSettingHint => '予定などの作成画面で短く書くと、接続したAIが欄を埋めます。保存はご自身で';

  @override
  String get walkChatUsageAiFill => 'AIで入力';

  @override
  String get walkScheduleAiFillHint => '例: 明日19時に江南で夕食';

  @override
  String walkAiFillConsentNotice(String vendor) {
    return '入力するとき、書いた文と今日の日付が$vendorに送られ作成画面を埋めます。保存はご自身で。「質問」設定でオフにできます。';
  }

  @override
  String walkChatTodoFormOpen(int count) {
    return 'やること$count件を確認';
  }

  @override
  String walkChatTodoFormSaved(int count) {
    return '追加済み — $count件';
  }

  @override
  String get walkShellTabFeed => 'フィード';

  @override
  String get walkFunFeedNotConfigured => 'フィードサーバーが設定されていません';

  @override
  String get walkFunFeedNotConfiguredHint =>
      'config/feed.json にURLとキーを入れ、--dart-define-from-file=config/feed.json でビルドしてください';

  @override
  String get walkFunFeedUnreachable => 'MacでSupabaseは起動していますか?';

  @override
  String get walkFunFeedUnreachableHint => 'フィードサーバーに接続できませんでした';

  @override
  String walkFunFeedServerError(int status) {
    return 'フィードを読み込めませんでした ($status)';
  }

  @override
  String get walkFunFeedEmpty => '新しい投稿はありません';

  @override
  String get walkFunFeedEmptyHint => '新しい投稿が集まるとここに表示されます';

  @override
  String get walkFunFeedBookmarks => 'ブックマーク';

  @override
  String get walkFunFeedLike => 'いいね';

  @override
  String get walkFunFeedBookmark => 'ブックマーク';

  @override
  String get walkFunFeedOpenOriginal => '元の投稿を開く';

  @override
  String get walkFunFeedBestComments => 'ベストコメント';

  @override
  String walkFunFeedReplies(int count) {
    return '返信 $count';
  }

  @override
  String get walkFunFeedLikeFailed => 'いいねを保存できませんでした';

  @override
  String get walkFunFeedBookmarkFailed => 'ブックマークを保存できませんでした';

  @override
  String get walkFunFeedOpenFailed => '元の投稿を開けませんでした';

  @override
  String get walkFunFeedImageFailed => '画像を読み込めませんでした';

  @override
  String get walkFunFeedBookmarksEmpty => 'ブックマークした投稿はありません';

  @override
  String get walkFunFeedBookmarksLoadFailed => 'ブックマークを読み込めませんでした';

  @override
  String get walkFunFeedBookmarkRemove => 'ブックマークを解除';

  @override
  String get walkFunFeedBookmarksFootnote => '長押しでブックマークを解除できます';

  @override
  String get walkFunFeedEnd => '新しい投稿はすべて見ました';

  @override
  String get walkFunFeedEndHint => '再読み込みするとその間に集まった投稿を表示します';

  @override
  String get walkFunFeedReload => '再読み込み';

  @override
  String get walkChatUsageDiaryMemory => '日記の自動記憶';

  @override
  String get walkChatUsageTasteProfile => '好みプロフィール';

  @override
  String get walkChatDiaryMemory => '日記を自動で記憶';

  @override
  String get walkChatTasteProfile => '好みプロフィール';

  @override
  String walkChatMemoryAutoNote(int days) {
    return '日記の自動記憶は1日1回、アプリを開いたとき(日記がロックされていないとき)に新しく書いた・直した日記を整理してWikiに残します。初めてオンにすると直近$days日分から見ます。好みプロフィールは週に1回、Wiki・日記のタグと場所・アラームを止めた時刻・フィードのいいねから「내 취향」メモを書き直します(Wikiの一番上に固定、削除するとオフになります)。このとき日記の文章とWikiが「質問」に接続したAIの低価格モデルへ自動で送信されます。';
  }

  @override
  String walkChatMemorySaved(int count) {
    return 'Wikiに$count件記憶しました';
  }

  @override
  String get walkChatMemoryView => '見る';

  @override
  String get walkChatWikiMemorizeNow => '今すぐ整理';

  @override
  String get walkChatWikiMemorizing => '最近の会話・日記から記憶する内容を探しています…';

  @override
  String get walkChatWikiMemorizeNone => '新しく記憶する内容はありません';

  @override
  String get walkChatWikiMemorizeUnavailable => '「質問」の設定でAIを接続し送信に同意すると整理できます';

  @override
  String get walkChatWikiPinnedBadge => '固定';

  @override
  String get walkToolsTabTranslate => '翻訳';

  @override
  String get walkChatCostFeatureTranslate => '写真翻訳';

  @override
  String get walkTranslateTakePhoto => '撮影';

  @override
  String get walkTranslatePickPhoto => 'アルバムから';

  @override
  String walkTranslateTarget(String language) {
    return '$languageに翻訳';
  }

  @override
  String get walkTranslateEmpty => 'メニューや案内を撮ると、翻訳して説明します';

  @override
  String get walkTranslateRecent => '最近の翻訳';

  @override
  String get walkTranslateNoKey => '翻訳するには「質問」でAIキーを接続してください';

  @override
  String get walkTranslateOpenChatSettings => '接続する';

  @override
  String get walkTranslateConsentTitle => '写真を送信しますか？';

  @override
  String walkTranslateConsentNotice(String vendor) {
    return '翻訳のため、選んだ範囲の写真が$vendorに送信されます。人の顔やカード番号が写らないようにしてください。';
  }

  @override
  String get walkTranslateConsentAccept => '送信';

  @override
  String get walkTranslateConsentDecline => 'キャンセル';

  @override
  String get walkTranslateCropTitle => '翻訳する範囲';

  @override
  String get walkTranslateCropHint => '角をドラッグして翻訳する範囲を選んでください';

  @override
  String get walkTranslateCropAction => '翻訳';

  @override
  String get walkTranslateClose => '閉じる';

  @override
  String get walkTranslateStartFailed => '写真を読み込めませんでした';

  @override
  String get walkTranslateResultTitle => '翻訳';

  @override
  String get walkTranslateWorking => '翻訳中…';

  @override
  String get walkTranslateStop => '停止';

  @override
  String get walkTranslateRetry => '再試行';

  @override
  String get walkTranslateRetryAccurate => 'より正確に再翻訳';

  @override
  String get walkTranslateDelete => '削除';

  @override
  String get walkTranslateDeleted => '翻訳を削除しました';

  @override
  String get walkTranslateUndo => '元に戻す';

  @override
  String get walkTranslatePartial => '一部だけ翻訳しました';

  @override
  String get walkTranslateFailed => '翻訳できませんでした。接続を確認してもう一度お試しください';

  @override
  String get walkTranslateNone => '翻訳する文字が見つかりませんでした';

  @override
  String walkTranslateSame(String language) {
    return 'すでに$languageです';
  }

  @override
  String get walkTranslateKindMenu => 'メニュー';

  @override
  String get walkTranslateKindText => '文章';

  @override
  String get walkTranslateKindMixed => 'メニュー・案内';

  @override
  String walkTranslateShow(int count) {
    return '見せる（$count）';
  }

  @override
  String get walkTranslateShowTitle => '店員に見せる';

  @override
  String get walkTranslateSelectHint => '項目をタップして選ぶと、原文を大きく店員に見せられます。長押しでコピー';

  @override
  String get walkTranslateCopied => '原文をコピーしました';

  @override
  String get walkTranslateLess => '1つ減らす';

  @override
  String get walkTranslateMore => '1つ増やす';

  @override
  String get walkTranslateSettings => '翻訳設定';

  @override
  String get walkTranslateSettingTarget => '翻訳先の言語';

  @override
  String get walkTranslateSettingAccurate => '高精度';

  @override
  String get walkTranslateSettingAccurateHint => '遅く料金も高めですが、手書きやぼやけた写真に強いです';

  @override
  String get walkTranslateSettingReading => '読み方を表示';

  @override
  String get walkTranslateSettingDataSaver => 'データ節約';

  @override
  String get walkTranslateSettingDataSaverHint =>
      '写真を小さく送るので速くなりますが、小さな文字を見落とすことがあります';

  @override
  String get walkTranslateGptUnverified => 'GPTでの翻訳はテストしていません';

  @override
  String get walkTranslateShowPhoto => '写真を拡大';

  @override
  String get walkTranslateFollowUp => '続けて質問';

  @override
  String get walkTranslateOpenConversation => '会話を開く';

  @override
  String get walkTranslateFollowUpFile => '翻訳結果';

  @override
  String get walkTranslateAttachPhoto => '写真を添付';

  @override
  String get walkTranslateAskNotSpicy => '辛くないものだけ選んで';

  @override
  String get walkTranslateAskCilantro => 'パクチーが入っているものは？';

  @override
  String get walkTranslateAskCombo => '2人で食べるのにいい組み合わせは？';

  @override
  String get walkTranslateAskExplain => 'もっと詳しく説明して';

  @override
  String get walkChatSeedPrompt => '添付した内容について質問してください';

  @override
  String get walkBackupAreaTranslate => '写真翻訳';

  @override
  String walkBackupCountTranslations(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '翻訳 $countString件',
    );
    return '$_temp0';
  }

  @override
  String get walkTranslateSearch => '翻訳を検索';

  @override
  String get walkTranslateSearchHint => '原文・翻訳・説明で検索';

  @override
  String get walkTranslateSearchEmpty => '該当する翻訳はありません';

  @override
  String get walkTranslateHistoryHint => '長押しで削除できます';

  @override
  String walkTranslateStorage(String size) {
    return '翻訳の写真が$size使用しています';
  }

  @override
  String get walkTranslateSettingHow => '翻訳の方法';

  @override
  String walkAlarmRingSummary(int volume, String snooze, String autoStop) {
    return '音量 $volume% · スヌーズ $snooze · 自動停止 $autoStop';
  }

  @override
  String get walkAlarmAutoStopNone => 'なし';

  @override
  String get walkChatToolAppAction => 'アプリを操作中';

  @override
  String get walkAiModeOpen => 'AIモードをオン';

  @override
  String get walkAiModeTitle => 'AIモード';

  @override
  String get walkAiModeClose => 'AIモードを閉じる';

  @override
  String get walkAiModeExpand => '会話を広げる';

  @override
  String get walkAiModeCollapse => '会話をたたむ';

  @override
  String get walkAiModeHint => 'AIに頼むこと';

  @override
  String get walkAiModeFollowUpHint => '続けて頼む';

  @override
  String get walkAiModeSend => '送信';

  @override
  String get walkAiModeStop => '停止';

  @override
  String get walkAiModeWorking => '作業中…';

  @override
  String get walkAiModeExamples => '例: 金曜の会議を15時に移して・「牛乳を買う」をToDoに追加';

  @override
  String get walkAiModeNoKey => 'AIモードを使うにはClaude・GPTのキーを接続してください';

  @override
  String get walkAiModeConnect => '接続';

  @override
  String walkAiModeConsent(String vendor) {
    return 'AIが予定・ToDoを読み、頼んだとおりにすぐ追加・変更します。したことはカードで表示され、元に戻せます。削除は確認してからだけです。内容は$vendorに送信されます。';
  }

  @override
  String get walkAiModeConsentAccept => 'オンにする';

  @override
  String get walkAiModeUndo => '元に戻す';

  @override
  String get walkAiModeUndone => '元に戻しました';

  @override
  String get walkAiModeUndoFailed => 'その後変更されたため元に戻せませんでした';

  @override
  String get walkAiModeCancel => 'キャンセル';

  @override
  String get walkAiModeApply => '適用';

  @override
  String get walkAiModeDelete => '削除';

  @override
  String get walkAiModeDeclined => 'キャンセルしました';

  @override
  String get walkAiModeFailed => 'できませんでした';

  @override
  String get walkAiModeSeries => '繰り返し予定の複数の回が変わります';

  @override
  String walkAiModeMoreTitles(int count) {
    return 'ほか$count件';
  }

  @override
  String walkAiModeAction(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'event_created': '予定を追加',
      'event_updated': '予定を変更',
      'event_moved': '予定を移動',
      'event_deleted': '予定を削除',
      'todo_created': 'ToDoを追加',
      'todo_updated': 'ToDoを変更',
      'todo_completed': 'ToDoを完了',
      'todo_reopened': 'ToDoを戻す',
      'todo_deleted': 'ToDoを削除',
      'alarm_created': 'アラームを追加',
      'alarm_updated': 'アラームを変更',
      'alarm_turnedOn': 'アラームをオン',
      'alarm_turnedOff': 'アラームをオフ',
      'alarm_skipped': '次のアラームをスキップ',
      'alarm_deleted': 'アラームを削除',
      'diary_created': '日記を投稿',
      'diary_deleted': '日記をゴミ箱へ',
      'walk_updated': '歩数目標を変更',
      'feed_turnedOn': 'ブックマーク',
      'feed_turnedOff': 'ブックマーク解除',
      'settings_updated': '画面テーマを変更',
      'alarm_paused': 'アラームを休止',
      'alarm_resumed': 'アラーム休止を終了',
      'diary_updated': '日記を修正',
      'other': '変更',
    });
    return '$_temp0';
  }

  @override
  String walkAiModeConfirmTitle(String action, int count) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'event_deleted': '予定を削除',
      'event_updated': '繰り返し予定を変更',
      'event_moved': '繰り返し予定を移動',
      'todo_deleted': 'ToDoを$count件削除',
      'alarm_deleted': 'アラームを削除',
      'diary_deleted': '日記をゴミ箱へ移動',
      'diary_updated': '日記を修正',
      'other': '確認',
    });
    return '$_temp0';
  }

  @override
  String walkAiModeTitleMore(String title, int count) {
    return '$titleほか$count件';
  }

  @override
  String get walkAiModeDirect => '自分で書く';

  @override
  String walkAiModeEntryExample(String entry) {
    String _temp0 = intl.Intl.selectLogic(entry, {
      'event': '例: 明日15時に歯医者・毎週金曜19時にヨガ',
      'alarm': '例: 平日7時に起床・30分後に起こして',
      'diary': '例: 今日は川沿いを歩いた、夕焼けがきれいだった',
      'other': 'してほしいことを入力',
    });
    return '$_temp0';
  }

  @override
  String get walkAiModeSpeak => '話して入力';

  @override
  String get walkAiModeStopListening => '聞き取りを止める';

  @override
  String get walkAiModeListening => '聞き取り中… 話し終えると欄に入ります';

  @override
  String get walkAiModeSpeechUnavailable =>
      '音声認識を使えません — マイクの権限と端末の音声認識アプリを確認してください';

  @override
  String get walkChatUsagePersonaLearn => '性格の学習';

  @override
  String get walkChatFeedbackLike => 'いいね';

  @override
  String get walkChatFeedbackDislike => 'よくない';

  @override
  String get walkChatDislikeTitle => 'どこが物足りなかったですか？';

  @override
  String get walkChatDislikeSend => '送信';

  @override
  String get walkChatDislikeNoteHint => 'ひとこと（任意）';

  @override
  String get walkChatDislikeTooLong => '長すぎる';

  @override
  String get walkChatDislikeTooShort => '短すぎる';

  @override
  String get walkChatDislikeWrong => '間違っている';

  @override
  String get walkChatDislikeNotMyTaste => '好みじゃない';

  @override
  String get walkChatDislikeGeneric => 'ありきたり';

  @override
  String get walkChatDislikeTone => '口調が微妙';

  @override
  String get walkChatDislikeMisread => '記録を読み違えた';

  @override
  String get walkPersonaTitle => 'AIが知っている私';

  @override
  String get walkPersonaLearn => '会話から学ぶ';

  @override
  String get walkPersonaLearnNote =>
      '会話と回答に残した 👍 👎 から学んだことです。2回以上確かめられたものだけを質問と一緒に送ります。60日間確かめられないと少しずつ弱まります。';

  @override
  String get walkPersonaEmpty => '会話したり回答に 👍 👎 を残すと、ここにたまります。';

  @override
  String get walkPersonaSaveFailed => '保存できませんでした。もう一度お試しください。';

  @override
  String get walkPersonaDeleted => '削除しました。もう学びません。';

  @override
  String get walkPersonaUndo => '元に戻す';

  @override
  String get walkPersonaDeleteAll => 'すべて削除';

  @override
  String get walkPersonaDeleteAllTitle => '学んだことをすべて削除しますか？';

  @override
  String get walkPersonaDeleteAllBody => '会話と評価は残り、また学ぶことができます。';

  @override
  String get walkPersonaPending => '確認中';

  @override
  String get walkPersonaCategoryStyle => '答え方';

  @override
  String get walkPersonaCategoryTaste => '好み';

  @override
  String get walkPersonaCategoryDecision => '判断の基準';

  @override
  String get walkPersonaCategoryAvoid => '避けること';

  @override
  String walkPersonaTraitLine(int count, String date) {
    return '根拠 $count回 · $date';
  }

  @override
  String walkPersonaSummary(int count) {
    return '回答に使う性格 $count件';
  }

  @override
  String get walkChatUsagePersonaImport => '文章から取り込み';

  @override
  String get walkPersonaImportOpen => '自分の文章から取り込む';

  @override
  String get walkPersonaImportTitle => '文章から取り込み';

  @override
  String get walkPersonaImportModeLink => 'リンク';

  @override
  String get walkPersonaImportModeText => '文章';

  @override
  String get walkPersonaImportLinkHint => 'ブログや記事のURL';

  @override
  String get walkPersonaImportLinkNote =>
      'NAVERブログのアドレスなら最新15件、それ以外はそのページだけを読みます。';

  @override
  String get walkPersonaImportTextHint => '自分で書いた文章を貼り付けてください';

  @override
  String get walkPersonaImportSendNote =>
      '取り込んだ文章は接続中のAIに送って傾向の候補を見つけます。文章は保存せず、選んだ傾向だけを保存します。';

  @override
  String get walkPersonaImportStart => '取り込む';

  @override
  String get walkPersonaImportConsentTitle => '文章をAIに送りますか？';

  @override
  String get walkPersonaImportConsentBody =>
      '自分で書いた文章だけを取り込んでください。文章は接続中のAI事業者に送って傾向の候補を見つけ、アプリには保存しません。';

  @override
  String get walkPersonaImportNotReady => '取り込むには質問のキーと送信の同意が必要です。';

  @override
  String get walkPersonaImportLearnOff => '「会話から学ぶ」がオフなので、保存しても回答には使われません。';

  @override
  String get walkPersonaImportFetching => '文章を取得中';

  @override
  String walkPersonaImportAnalyzing(int count) {
    return '傾向を探しています（$count件）';
  }

  @override
  String walkPersonaImportFound(int count) {
    return '$count件の文章から見つけました。選んだものだけ保存します。';
  }

  @override
  String get walkPersonaImportNone => '文章から傾向が見つかりませんでした';

  @override
  String get walkPersonaImportRetry => 'やり直す';

  @override
  String get walkPersonaImportExisting => '登録済み';

  @override
  String walkPersonaImportSave(int count) {
    return '$count件を保存';
  }

  @override
  String walkPersonaImportNoRoom(int count) {
    return '枠がないため$count件は入りません';
  }

  @override
  String walkPersonaImportSaved(int count) {
    return '$count件を保存しました';
  }

  @override
  String walkPersonaImportSkipped(int count) {
    return '$count件は枠がなく入りませんでした';
  }

  @override
  String get walkPersonaImportErrorInvalidUrl => 'アドレスを確認してください';

  @override
  String get walkPersonaImportErrorUnreachable =>
      '文章を取得できませんでした。ネットワークを確認してもう一度お試しください。';

  @override
  String get walkPersonaImportErrorNotFound => 'そのアドレスに文章が見つかりませんでした';

  @override
  String get walkPersonaImportErrorUnsupported =>
      '読めない形式です（画像・ファイル・大きすぎる・文字コード）';

  @override
  String get walkPersonaImportErrorEmpty => '読める文章がありません。公開されているか確認してください。';

  @override
  String get walkPersonaImportErrorInvalidKey =>
      'キーが拒否されました。質問の設定でキーを確認してください。';

  @override
  String get walkPersonaImportErrorAi => '傾向を見つけられませんでした。しばらくしてからお試しください。';

  @override
  String get walkPersonaImportErrorSave => '保存できませんでした';

  @override
  String get walkShellTabAi => 'AI';

  @override
  String get walkAiModeOpenChat => '会話履歴・全画面';

  @override
  String get walkToolsTabGift => 'ギフト';

  @override
  String get walkGiftSegmentRecords => '記録';

  @override
  String get walkGiftSegmentPeople => '人';

  @override
  String get walkGiftNewRecord => '記録する';

  @override
  String get walkGiftEditRecord => '記録を編集';

  @override
  String get walkGiftGiven => 'あげた';

  @override
  String get walkGiftReceived => 'もらった';

  @override
  String get walkGiftRelationFamily => '家族';

  @override
  String get walkGiftRelationPartner => '恋人';

  @override
  String get walkGiftRelationFriend => '友だち';

  @override
  String get walkGiftRelationWork => '職場';

  @override
  String get walkGiftRelationOther => 'その他';

  @override
  String get walkGiftTypeGift => '贈り物';

  @override
  String get walkGiftTypeCongratulation => 'ご祝儀';

  @override
  String get walkGiftTypeCondolence => '香典';

  @override
  String get walkGiftTypeAllowance => 'お小遣い';

  @override
  String get walkGiftAll => 'すべて';

  @override
  String get walkGiftAllTypes => 'すべての種類';

  @override
  String walkGiftWon(String amount) {
    return '$amountウォン';
  }

  @override
  String get walkGiftWonUnit => 'ウォン';

  @override
  String walkGiftQuickAmount(int man, String amount) {
    return '$man万';
  }

  @override
  String walkGiftYear(String year) {
    return '$year年';
  }

  @override
  String get walkGiftRecordsEmpty => 'まだ記録がありません';

  @override
  String get walkGiftRecordsEmptyHint => 'あげた贈り物やもらったご祝儀を書いておきましょう。';

  @override
  String get walkGiftRecordsNoMatch => '該当する記録がありません';

  @override
  String get walkGiftPersonRecords => 'やり取りの記録';

  @override
  String get walkGiftPersonRecordsEmpty => 'まだ記録がありません。あげたもの・もらったものを書いてみましょう。';

  @override
  String get walkGiftPeopleEmpty => 'まだ誰も登録していません';

  @override
  String get walkGiftPeopleEmptyHint => '贈り物やご祝儀をやり取りした人から始めましょう。';

  @override
  String get walkGiftPeopleNoMatch => '該当する人がいません';

  @override
  String get walkGiftImportContacts => '連絡先から取り込む';

  @override
  String get walkGiftCreatePerson => '自分で登録する';

  @override
  String get walkGiftPersonNew => '人を登録';

  @override
  String get walkGiftPersonEdit => '人を編集';

  @override
  String get walkGiftSearchPeople => '名前・番号で検索';

  @override
  String get walkGiftName => '名前';

  @override
  String get walkGiftNameOptional => '名前（任意）';

  @override
  String get walkGiftTitleHint => '例: ハンドドリップセット';

  @override
  String get walkGiftPhone => '電話番号（任意）';

  @override
  String get walkGiftRelation => '関係';

  @override
  String get walkGiftMemo => 'メモ（任意）';

  @override
  String get walkGiftAmount => '金額';

  @override
  String get walkGiftAmountOptional => '金額（任意）';

  @override
  String get walkGiftReason => 'きっかけ（任意）';

  @override
  String get walkGiftReasonHint => '例: 結婚式、誕生日、引っ越し祝い';

  @override
  String walkGiftPhoneTaken(String name) {
    return '登録済みの番号です · $name';
  }

  @override
  String walkGiftOpenPerson(String name) {
    return '$nameを見る';
  }

  @override
  String get walkGiftPersonGone => '削除された人です';

  @override
  String get walkGiftEdit => '編集';

  @override
  String get walkGiftDelete => '削除';

  @override
  String get walkGiftIrreversible => '元に戻せません。';

  @override
  String walkGiftPersonDeleteTitle(String name) {
    return '$nameさんを削除しますか？';
  }

  @override
  String walkGiftPersonDeleteBody(int count) {
    return 'やり取りの記録$count件も一緒に削除されます。元に戻せません。';
  }

  @override
  String get walkGiftRecordDeleteTitle => 'この記録を削除しますか？';

  @override
  String get walkGiftPickPerson => '人を選ぶ';

  @override
  String get walkGiftPersonFixed => '人は変更できません';

  @override
  String get walkGiftType => '種類';

  @override
  String get walkGiftNewType => '新しい種類';

  @override
  String get walkGiftSaveAndAdd => '保存して続けて追加';

  @override
  String walkGiftSavedNotice(String name, int count) {
    return '$nameさんを記録しました · 今回$count件';
  }

  @override
  String get walkGiftPickerTitle => '誰とのやり取りですか？';

  @override
  String get walkGiftTypeSheetHint => '品物かお金かは作った後に変更できません。';

  @override
  String get walkGiftTypeName => '種類の名前';

  @override
  String get walkGiftTypeNameHint => '例: お見舞い、出産祝い';

  @override
  String get walkGiftCreate => '作成';

  @override
  String get walkGiftThing => '品物';

  @override
  String get walkGiftThingHint => '名前は必須、金額は任意です';

  @override
  String get walkGiftCash => 'お金';

  @override
  String get walkGiftCashHint => '金額は必須、名前は任意です';

  @override
  String walkGiftImported(int count) {
    return '$count人を取り込みました';
  }

  @override
  String walkGiftImportedSkipped(int count, int skipped) {
    return '$count人を取り込みました。$skipped人は登録済みか番号が重複したため飛ばしました';
  }

  @override
  String get walkGiftContactsEmpty => '連絡先が空です';

  @override
  String get walkGiftContactsNoMatch => '該当する連絡先がありません';

  @override
  String get walkGiftContactsDenied => '連絡先を表示できません';

  @override
  String get walkGiftContactsDeniedHint => '選んだ人の名前と番号だけをこの端末に保存します。';

  @override
  String get walkGiftAllowInSettings => '設定で許可する';

  @override
  String get walkGiftAllowAgain => 'もう一度許可する';

  @override
  String get walkGiftImportPick => '取り込む人を選んでください';

  @override
  String walkGiftImportCount(int count) {
    return '$count人を取り込む';
  }

  @override
  String get walkGiftNoPhone => '番号なし';

  @override
  String get walkGiftRegistered => '登録済み';

  @override
  String get walkGiftIdeas => 'アイデア';

  @override
  String get walkGiftIdeasEmpty => '思いついた贈り物を書いておくと、あげたときにそのまま記録になります。';

  @override
  String get walkGiftIdeaAdd => 'アイデアを追加';

  @override
  String get walkGiftIdeaEdit => 'アイデアを編集';

  @override
  String get walkGiftIdeaGave => 'あげました';

  @override
  String get walkGiftTastes => '好み';

  @override
  String get walkGiftTastesEmpty => '好きなもの・苦手なもの・サイズを一行ずつ書いておきましょう。';

  @override
  String get walkGiftTasteAdd => '好みを追加';

  @override
  String get walkGiftTasteEdit => '好みを編集';

  @override
  String get walkGiftNoteLike => '好き';

  @override
  String get walkGiftNoteDislike => '苦手';

  @override
  String get walkGiftNoteSize => 'サイズ';

  @override
  String get walkGiftNoteBody => '一行メモ';

  @override
  String get walkGiftNoteLikeHint => '例: 酸味のあるコーヒー豆';

  @override
  String get walkGiftNoteDislikeHint => '例: 香りの強いもの';

  @override
  String get walkGiftNoteSizeHint => '例: 靴 24cm';

  @override
  String get walkGiftNoteDeleteTitle => 'このメモを削除しますか？';

  @override
  String get walkBackupAreaGift => 'ギフト';

  @override
  String walkBackupCountGift(int people, int records) {
    return '$people人 · 記録$records件';
  }

  @override
  String get walkGiveSegmentEvents => '行事';

  @override
  String get walkGiveSegmentPeople => '人';

  @override
  String get walkGiveSegmentTypes => '種類';

  @override
  String walkGiveTotalOut(String value) {
    return '出した合計 $value';
  }

  @override
  String walkGiveTotalIn(String value) {
    return 'もらった合計 $value';
  }

  @override
  String walkGiveOut(String value) {
    return '出 $value';
  }

  @override
  String walkGiveIn(String value) {
    return '入 $value';
  }

  @override
  String walkGiveGiven(String value) {
    return 'あげた $value';
  }

  @override
  String walkGiveReceived(String value) {
    return 'もらった $value';
  }

  @override
  String walkGivePeopleCount(int count) {
    return '$count人';
  }

  @override
  String get walkGiveEmpty => 'やりとりを記録しましょう';

  @override
  String get walkGiveTypeEventsEmpty => 'まだ行事はありません';

  @override
  String get walkGiveTypeActionsHint => '自分で作った種類は長押しで名前の変更と削除ができます';

  @override
  String get walkGiveTypeRename => '名前を変更';

  @override
  String walkGiveTypeDeleteTitle(String name) {
    return '種類「$name」を削除しますか？';
  }

  @override
  String get walkGiveColumnGiven => 'あげたもの';

  @override
  String get walkGiveColumnReceived => 'もらったもの';

  @override
  String walkGiveCounterGiven(String type, String value) {
    return 'あげたもの（$type） $value';
  }

  @override
  String walkGiveCounterReceived(String type, String value) {
    return 'もらったもの（$type） $value';
  }

  @override
  String get walkGiveEntryHint => '記録をタップすると編集できます';

  @override
  String get walkGiveAddPerson => '人を追加';

  @override
  String get walkGiveEventEmpty => 'まだ誰も記録していません';

  @override
  String get walkGivePersonEmpty => 'まだやりとりはありません';

  @override
  String get walkGiveEventNew => '行事を作る';

  @override
  String get walkGiveEventEdit => '行事を編集';

  @override
  String walkGiveEventDeleteTitle(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String walkGiveEventDeleteBody(int count) {
    return '記録$count件も一緒に削除されます。元に戻せません。';
  }

  @override
  String get walkGiveOwner => '誰の行事';

  @override
  String get walkGiveOwnerMe => '自分の行事';

  @override
  String get walkGiveOwnerPerson => 'ほかの人の行事';

  @override
  String get walkGiveOwnerPick => '誰の行事ですか？';

  @override
  String get walkGiveOwnerRequired => '誰の行事か選んでください';

  @override
  String walkGiveAutoTitleHint(String name) {
    return '空欄にするとこう表示されます · $name';
  }
}
