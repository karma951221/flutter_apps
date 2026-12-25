import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('ko'),
  ];

  /// 일기 보기 전환: 피드
  ///
  /// In ko, this message translates to:
  /// **'피드'**
  String get walkDiaryViewFeed;

  /// 일기 보기 전환: 달력
  ///
  /// In ko, this message translates to:
  /// **'달력'**
  String get walkDiaryViewCalendar;

  /// 일기 보기 전환: 폴더
  ///
  /// In ko, this message translates to:
  /// **'폴더'**
  String get walkDiaryViewFolders;

  /// 일기 달력: 이전 달 툴팁
  ///
  /// In ko, this message translates to:
  /// **'이전 달'**
  String get walkDiaryCalendarPrev;

  /// 일기 달력: 다음 달 툴팁
  ///
  /// In ko, this message translates to:
  /// **'다음 달'**
  String get walkDiaryCalendarNext;

  /// 일기 달력: 오늘로
  ///
  /// In ko, this message translates to:
  /// **'오늘'**
  String get walkDiaryCalendarToday;

  /// 일기 달력: 그날 기록 수
  ///
  /// In ko, this message translates to:
  /// **'기록 {count}개'**
  String walkDiaryCalendarCount(int count);

  /// 일기 달력: 기록 없는 날
  ///
  /// In ko, this message translates to:
  /// **'이 날 쓴 기록이 없어요'**
  String get walkDiaryCalendarEmptyDay;

  /// 일기 달력: 고른 날 기록 쓰기
  ///
  /// In ko, this message translates to:
  /// **'이 날 기록 쓰기'**
  String get walkDiaryCalendarWriteDay;

  /// 일기 폴더: 달로 묶기
  ///
  /// In ko, this message translates to:
  /// **'달'**
  String get walkDiaryFolderByMonth;

  /// 일기 폴더: 스토리로 묶기
  ///
  /// In ko, this message translates to:
  /// **'스토리'**
  String get walkDiaryFolderByStory;

  /// 일기 폴더: 장소로 묶기
  ///
  /// In ko, this message translates to:
  /// **'장소'**
  String get walkDiaryFolderByPlace;

  /// 일기 폴더: 태그로 묶기
  ///
  /// In ko, this message translates to:
  /// **'태그'**
  String get walkDiaryFolderByTag;

  /// 일기 폴더: 해 머리
  ///
  /// In ko, this message translates to:
  /// **'{year}년'**
  String walkDiaryFolderYear(int year);

  /// 일기 폴더: 기록 수 · 마지막 날
  ///
  /// In ko, this message translates to:
  /// **'기록 {count}개 · 마지막 {date}'**
  String walkDiaryFolderSubtitle(int count, String date);

  /// 일기 폴더: 빈 상태
  ///
  /// In ko, this message translates to:
  /// **'이 기준으로 묶을 기록이 없어요'**
  String get walkDiaryFolderEmpty;

  /// 돌아보기: 목록 제목 · 일기 ⋮ 항목
  ///
  /// In ko, this message translates to:
  /// **'돌아보기'**
  String get walkReviewTitle;

  /// 돌아보기: 주간 세그먼트
  ///
  /// In ko, this message translates to:
  /// **'주간'**
  String get walkReviewWeekly;

  /// 돌아보기: 월간 세그먼트
  ///
  /// In ko, this message translates to:
  /// **'월간'**
  String get walkReviewMonthly;

  /// 돌아보기: 주간 자동 스위치
  ///
  /// In ko, this message translates to:
  /// **'주가 끝나면 저절로 만들기'**
  String get walkReviewAutoWeekly;

  /// 돌아보기: 월간 자동 스위치
  ///
  /// In ko, this message translates to:
  /// **'달이 끝나면 저절로 만들기'**
  String get walkReviewAutoMonthly;

  /// 돌아보기: 자동 스위치 설명
  ///
  /// In ko, this message translates to:
  /// **'일기 탭을 열 때 하루 한 번, 놓친 기간도 조금 거슬러 만들어요'**
  String get walkReviewAutoHint;

  /// 돌아보기: 자동 켜기 안내 다이얼로그
  ///
  /// In ko, this message translates to:
  /// **'기간이 끝나면 그 기간 일기 글 전부와 걸음 · 기상 · 머문 곳 이름을 물어보기에 연결한 AI 에 한 번에 보내 글을 만들어요. 좌표 · 사진은 보내지 않아요. 물어보기에서 고른 모델을 써서 비용이 조금 들어요.'**
  String get walkReviewAutoNotice;

  /// 돌아보기: 자동 켜기 확인
  ///
  /// In ko, this message translates to:
  /// **'켜기'**
  String get walkReviewAutoTurnOn;

  /// 돌아보기: 목록 섹션 머리
  ///
  /// In ko, this message translates to:
  /// **'지난 기간'**
  String get walkReviewEndedHeader;

  /// 돌아보기: 글 없는 기간
  ///
  /// In ko, this message translates to:
  /// **'아직 글이 없어요'**
  String get walkReviewNotYet;

  /// 돌아보기: 지난주
  ///
  /// In ko, this message translates to:
  /// **'지난주'**
  String get walkReviewLastWeek;

  /// 돌아보기: 지난달
  ///
  /// In ko, this message translates to:
  /// **'지난달'**
  String get walkReviewLastMonth;

  /// 돌아보기 카드 제목
  ///
  /// In ko, this message translates to:
  /// **'{period} 돌아보기'**
  String walkReviewCardTitle(String period);

  /// 돌아보기 카드: 닫기 툴팁
  ///
  /// In ko, this message translates to:
  /// **'닫기'**
  String get walkReviewCardDismiss;

  /// 돌아보기: 걸음 섹션
  ///
  /// In ko, this message translates to:
  /// **'걸음'**
  String get walkReviewStepsHeader;

  /// 돌아보기: 기상 섹션
  ///
  /// In ko, this message translates to:
  /// **'기상'**
  String get walkReviewWakeHeader;

  /// 돌아보기: 자주 간 곳 섹션
  ///
  /// In ko, this message translates to:
  /// **'자주 간 곳'**
  String get walkReviewPlacesHeader;

  /// 돌아보기: 글 섹션
  ///
  /// In ko, this message translates to:
  /// **'글'**
  String get walkReviewTextHeader;

  /// 돌아보기: 평균 걸음
  ///
  /// In ko, this message translates to:
  /// **'하루 평균 {steps}걸음'**
  String walkReviewAverageSteps(String steps);

  /// 돌아보기: 목표 달성 일수
  ///
  /// In ko, this message translates to:
  /// **'목표 달성 {done}/{total}일'**
  String walkReviewGoalDays(int done, int total);

  /// 돌아보기: 지난주 비교 앞말
  ///
  /// In ko, this message translates to:
  /// **'지난주보다'**
  String get walkReviewVsLastWeek;

  /// 돌아보기: 지난달 비교 앞말
  ///
  /// In ko, this message translates to:
  /// **'지난달보다'**
  String get walkReviewVsLastMonth;

  /// 돌아보기: 걸음 없음
  ///
  /// In ko, this message translates to:
  /// **'걸음 기록이 없어요'**
  String get walkReviewNoSteps;

  /// 돌아보기: 평균 기상
  ///
  /// In ko, this message translates to:
  /// **'평균 {time} 기상'**
  String walkReviewAverageWake(String time);

  /// 돌아보기: 기상 일수 · 스누즈
  ///
  /// In ko, this message translates to:
  /// **'알람 {days}일 · 스누즈 {snoozes}번'**
  String walkReviewWakeDays(int days, int snoozes);

  /// 돌아보기: 자주 간 곳 없음
  ///
  /// In ko, this message translates to:
  /// **'이름이 붙은 머문 곳이 없어요'**
  String get walkReviewNoPlaces;

  /// 돌아보기: 머문 날 수
  ///
  /// In ko, this message translates to:
  /// **'{days}일'**
  String walkReviewPlaceDays(int days);

  /// 돌아보기: 일기 수
  ///
  /// In ko, this message translates to:
  /// **'일기 {count}편'**
  String walkReviewEntries(int count);

  /// 돌아보기: 전송 동의 안내
  ///
  /// In ko, this message translates to:
  /// **'이 기간의 일기 글 전부와 걸음 · 기상 · 머문 곳 이름을 {vendor} 에 보내 글을 만들어요. 좌표 · 사진은 보내지 않아요.'**
  String walkReviewConsent(String vendor);

  /// 돌아보기: 기록 부족
  ///
  /// In ko, this message translates to:
  /// **'기록이 더 쌓이면 글이 붙어요(일기 2편 또는 위치 기록 3일)'**
  String get walkReviewTooLittle;

  /// 돌아보기: 글 만들기
  ///
  /// In ko, this message translates to:
  /// **'글 만들기'**
  String get walkReviewWrite;

  /// 돌아보기: 다시 쓰기
  ///
  /// In ko, this message translates to:
  /// **'다시 쓰기'**
  String get walkReviewRewrite;

  /// 돌아보기: 일기로 남기기
  ///
  /// In ko, this message translates to:
  /// **'일기로 남기기'**
  String get walkReviewSaveAsDiary;

  /// 돌아보기: 글 출처 줄
  ///
  /// In ko, this message translates to:
  /// **'{model} · {date} 에 썼어요'**
  String walkReviewMadeWith(String model, String date);

  /// 돌아보기: 근거 일기 칩
  ///
  /// In ko, this message translates to:
  /// **'{date} 일기'**
  String walkReviewEntryChip(String date);

  /// 돌아보기: 지운 근거 일기 칩
  ///
  /// In ko, this message translates to:
  /// **'지운 일기'**
  String get walkReviewEntryChipGone;

  /// 돌아보기: 근거 일기가 지워짐
  ///
  /// In ko, this message translates to:
  /// **'글을 쓴 뒤 일기가 지워졌어요 — 다시 쓰면 지금 기록으로 고쳐요'**
  String get walkReviewEntryGone;

  /// 하루 되짚기 · 돌아보기: 키가 없을 때 안내
  ///
  /// In ko, this message translates to:
  /// **'물어보기에 AI 를 연결하면 빈 곳을 물어보고 글을 써 줘요'**
  String get walkLifeAiNoKey;

  /// 하루 되짚기 · 돌아보기: 물어보기 설정 열기 버튼
  ///
  /// In ko, this message translates to:
  /// **'설정 열기'**
  String get walkLifeAiOpenSettings;

  /// 하루 되짚기 · 돌아보기: 전송 동의 버튼
  ///
  /// In ko, this message translates to:
  /// **'보내도 돼요'**
  String get walkLifeAiConsentAction;

  /// 하루 되짚기 · 돌아보기: 다시 시도 버튼
  ///
  /// In ko, this message translates to:
  /// **'다시 시도'**
  String get walkLifeAiRetry;

  /// 하루 되짚기 · 돌아보기: 오프라인 · 서버 오류
  ///
  /// In ko, this message translates to:
  /// **'연결이 불안정해요 — 잠시 뒤 다시 시도해 주세요'**
  String get walkLifeAiErrorNetwork;

  /// 하루 되짚기 · 돌아보기: 키 거부
  ///
  /// In ko, this message translates to:
  /// **'AI 키가 거부됐어요 — 설정에서 확인해 주세요'**
  String get walkLifeAiErrorInvalidKey;

  /// 하루 되짚기 · 돌아보기: 크레딧 부족
  ///
  /// In ko, this message translates to:
  /// **'크레딧이 부족해요 — 벤더 콘솔에서 확인해 주세요'**
  String get walkLifeAiErrorQuota;

  /// 하루 되짚기 · 돌아보기: 거절 · 읽을 수 없는 답
  ///
  /// In ko, this message translates to:
  /// **'답을 읽지 못했어요 — 다시 시도해 주세요'**
  String get walkLifeAiErrorUnusable;

  /// 하루 되짚기: 제목 · 메뉴 · 카드(오늘)
  ///
  /// In ko, this message translates to:
  /// **'오늘 되짚기'**
  String get walkRecapTitleToday;

  /// 하루 되짚기: 제목 · 카드(새벽 4시 전 — 어제)
  ///
  /// In ko, this message translates to:
  /// **'어제 되짚기'**
  String get walkRecapTitleYesterday;

  /// 하루 되짚기: 첫 전송 동의 안내
  ///
  /// In ko, this message translates to:
  /// **'하루 기록(머문 곳 이름 · 시간 · 걸음 · 기상 · 그날 일기)을 {vendor} 에 보내 질문과 초안을 만들어요. 좌표 · 사진은 보내지 않아요.'**
  String walkRecapConsent(String vendor);

  /// 하루 되짚기: 질문 섹션 머리
  ///
  /// In ko, this message translates to:
  /// **'빈 곳 채우기'**
  String get walkRecapQuestionsHeader;

  /// 하루 되짚기: 질문 받는 중
  ///
  /// In ko, this message translates to:
  /// **'물어볼 것을 고르는 중…'**
  String get walkRecapAsking;

  /// 하루 되짚기: 질문이 0개
  ///
  /// In ko, this message translates to:
  /// **'따로 물어볼 게 없어요 — 한 줄만 적어도 초안을 만들어요'**
  String get walkRecapNoQuestions;

  /// 하루 되짚기: 답 칸 힌트
  ///
  /// In ko, this message translates to:
  /// **'짧게 적어 주세요'**
  String get walkRecapAnswerHint;

  /// 하루 되짚기: 질문 건너뛰기
  ///
  /// In ko, this message translates to:
  /// **'건너뛰기'**
  String get walkRecapSkip;

  /// 하루 되짚기: 건너뛴 질문 다시 적기
  ///
  /// In ko, this message translates to:
  /// **'적기'**
  String get walkRecapUnskip;

  /// 하루 되짚기: 자유 메모 섹션 머리
  ///
  /// In ko, this message translates to:
  /// **'한 줄 더'**
  String get walkRecapExtraLabel;

  /// 하루 되짚기: 자유 메모 힌트
  ///
  /// In ko, this message translates to:
  /// **'오늘 기억하고 싶은 것'**
  String get walkRecapExtraHint;

  /// 하루 되짚기: 초안 만들기 버튼
  ///
  /// In ko, this message translates to:
  /// **'초안 만들기'**
  String get walkRecapMakeDraft;

  /// 하루 되짚기: AI 없이 작성 화면 열기
  ///
  /// In ko, this message translates to:
  /// **'그냥 쓰기'**
  String get walkRecapJustWrite;

  /// 하루 되짚기: 초안 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'초안을 만들지 못해 적은 글을 그대로 넣었어요'**
  String get walkRecapDraftFailed;

  /// 하루 되짚기: 사실이 없을 때
  ///
  /// In ko, this message translates to:
  /// **'앱이 모은 기록이 없어요 — 한 줄만 적어도 돼요'**
  String get walkRecapEmptyFacts;

  /// 하루 되짚기: 위치 기록 없음 안내
  ///
  /// In ko, this message translates to:
  /// **'위치 기록이 꺼져 있어 다닌 곳은 빠졌어요'**
  String get walkRecapNoLocation;

  /// 하루 되짚기: 기상 행
  ///
  /// In ko, this message translates to:
  /// **'{time} 기상'**
  String walkRecapWake(String time);

  /// 하루 되짚기: 스누즈 횟수
  ///
  /// In ko, this message translates to:
  /// **'스누즈 {count}번'**
  String walkRecapSnoozes(int count);

  /// 하루 되짚기: 이름 없는 머문 곳
  ///
  /// In ko, this message translates to:
  /// **'이름 모를 곳'**
  String get walkRecapStayUnnamed;

  /// 하루 되짚기: 머문 시간
  ///
  /// In ko, this message translates to:
  /// **'{from}–{to} · {minutes}분'**
  String walkRecapStaySpan(String from, String to, int minutes);

  /// 하루 되짚기: 그날 일기 행
  ///
  /// In ko, this message translates to:
  /// **'이미 쓴 일기'**
  String get walkRecapEntry;

  /// 하루 되짚기: 걸음 수
  ///
  /// In ko, this message translates to:
  /// **'{steps}걸음'**
  String walkRecapSteps(String steps);

  /// 하루 되짚기: 걸음 목표
  ///
  /// In ko, this message translates to:
  /// **'목표 {goal}걸음'**
  String walkRecapStepGoal(String goal);

  /// 하루 되짚기 카드: 다닌 곳 수
  ///
  /// In ko, this message translates to:
  /// **'다닌 곳 {count}'**
  String walkRecapCardPlaces(int count);

  /// 하루 되짚기 카드: 닫기 툴팁
  ///
  /// In ko, this message translates to:
  /// **'오늘은 닫기'**
  String get walkRecapCardDismiss;

  /// 다이얼로그의 취소 버튼
  ///
  /// In ko, this message translates to:
  /// **'취소'**
  String get commonCancel;

  /// 삭제 확인 다이얼로그·메뉴의 삭제 버튼
  ///
  /// In ko, this message translates to:
  /// **'삭제'**
  String get commonDelete;

  /// 오류 화면의 재시도 버튼
  ///
  /// In ko, this message translates to:
  /// **'다시 시도'**
  String get commonRetry;

  /// ObscuredKeyField 의 가린 값 보기 툴팁 기본값
  ///
  /// In ko, this message translates to:
  /// **'보기'**
  String get commonShowValue;

  /// ObscuredKeyField 의 값 가리기 툴팁 기본값
  ///
  /// In ko, this message translates to:
  /// **'숨기기'**
  String get commonHideValue;

  /// AppOverflowMenu 의 기본 툴팁
  ///
  /// In ko, this message translates to:
  /// **'더보기'**
  String get commonMoreActions;

  /// 로그인 화면 헤더 설명
  ///
  /// In ko, this message translates to:
  /// **'오늘 하루를 기록하고 이웃과 나눠보세요.'**
  String get authSignInDescription;

  /// 이메일 입력 필드 라벨
  ///
  /// In ko, this message translates to:
  /// **'이메일'**
  String get authEmailLabel;

  /// 비밀번호 입력 필드 라벨 (로그인)
  ///
  /// In ko, this message translates to:
  /// **'비밀번호'**
  String get authPasswordLabel;

  /// 로그인 화면 제출 버튼
  ///
  /// In ko, this message translates to:
  /// **'로그인'**
  String get authSignIn;

  /// 비밀번호 재설정으로 가는 텍스트 버튼
  ///
  /// In ko, this message translates to:
  /// **'비밀번호를 잊으셨나요?'**
  String get authForgotPassword;

  /// 회원가입 유도 안내 문구
  ///
  /// In ko, this message translates to:
  /// **'아직 계정이 없으신가요?'**
  String get authNoAccountPrompt;

  /// 회원가입 화면 제목이자 로그인 화면의 회원가입 버튼
  ///
  /// In ko, this message translates to:
  /// **'회원가입'**
  String get authSignUp;

  /// 로그인 화면 맨 아래. 가입 없이 전체 피드를 읽기 전용으로 본다
  ///
  /// In ko, this message translates to:
  /// **'먼저 둘러보기'**
  String get authBrowseFirst;

  /// 회원가입 화면 헤더 설명
  ///
  /// In ko, this message translates to:
  /// **'이메일과 닉네임만 있으면 바로 시작할 수 있습니다.'**
  String get authSignUpDescription;

  /// 회원가입 닉네임 입력 필드 라벨
  ///
  /// In ko, this message translates to:
  /// **'닉네임 (2~20자)'**
  String get authNicknameLabel;

  /// 회원가입 비밀번호 입력 필드 라벨
  ///
  /// In ko, this message translates to:
  /// **'비밀번호 (8자 이상)'**
  String get authPasswordWithRuleLabel;

  /// 회원가입 비밀번호 확인 입력 필드 라벨
  ///
  /// In ko, this message translates to:
  /// **'비밀번호 확인'**
  String get authPasswordConfirmLabel;

  /// 회원가입 화면 제출 버튼
  ///
  /// In ko, this message translates to:
  /// **'가입하기'**
  String get authSignUpSubmit;

  /// 비밀번호 재설정 1단계 헤더 제목
  ///
  /// In ko, this message translates to:
  /// **'비밀번호 재설정'**
  String get authPasswordResetTitle;

  /// 비밀번호 재설정 1단계 헤더 설명
  ///
  /// In ko, this message translates to:
  /// **'가입한 이메일로 6자리 코드를 보내드립니다.'**
  String get authPasswordResetDescription;

  /// 비밀번호 재설정 1단계 제출 버튼
  ///
  /// In ko, this message translates to:
  /// **'코드 받기'**
  String get authPasswordResetSendCode;

  /// 비밀번호 재설정 2단계 헤더 제목
  ///
  /// In ko, this message translates to:
  /// **'코드 입력'**
  String get authPasswordResetCodeTitle;

  /// 비밀번호 재설정 2단계 헤더 설명
  ///
  /// In ko, this message translates to:
  /// **'{email} 주소로 보낸 6자리 코드를 입력하세요.'**
  String authPasswordResetCodeDescription(String email);

  /// 비밀번호 재설정 2단계 코드 입력 필드 라벨
  ///
  /// In ko, this message translates to:
  /// **'인증 코드'**
  String get authPasswordResetCodeLabel;

  /// 비밀번호 재설정 2단계 제출 버튼
  ///
  /// In ko, this message translates to:
  /// **'확인'**
  String get authPasswordResetVerify;

  /// 비밀번호 재설정 2단계에서 1단계로 되돌아가는 버튼
  ///
  /// In ko, this message translates to:
  /// **'이메일 다시 입력'**
  String get authPasswordResetChangeEmail;

  /// 비밀번호 재설정 3단계 헤더 제목
  ///
  /// In ko, this message translates to:
  /// **'새 비밀번호'**
  String get authNewPasswordTitle;

  /// 비밀번호 재설정 3단계 헤더 설명
  ///
  /// In ko, this message translates to:
  /// **'앞으로 사용할 비밀번호를 입력하세요.'**
  String get authNewPasswordDescription;

  /// 비밀번호 재설정 3단계 새 비밀번호 입력 필드 라벨
  ///
  /// In ko, this message translates to:
  /// **'새 비밀번호 (8자 이상)'**
  String get authNewPasswordLabel;

  /// 비밀번호 재설정 3단계 새 비밀번호 확인 입력 필드 라벨
  ///
  /// In ko, this message translates to:
  /// **'새 비밀번호 확인'**
  String get authNewPasswordConfirmLabel;

  /// 비밀번호 재설정 3단계 제출 버튼
  ///
  /// In ko, this message translates to:
  /// **'비밀번호 변경'**
  String get authPasswordChangeSubmit;

  /// 비밀번호 재설정 완료 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'비밀번호가 변경되었습니다.'**
  String get authPasswordChangedTitle;

  /// 비밀번호 재설정 완료 화면 설명
  ///
  /// In ko, this message translates to:
  /// **'새 비밀번호로 다시 로그인하세요.'**
  String get authPasswordChangedDescription;

  /// 비밀번호 재설정 완료 화면에서 로그인으로 돌아가는 버튼
  ///
  /// In ko, this message translates to:
  /// **'로그인하러 가기'**
  String get authGoToSignIn;

  /// 비밀번호 보기 토글 tooltip — 지금은 가려져 있다
  ///
  /// In ko, this message translates to:
  /// **'비밀번호 표시'**
  String get authPasswordShow;

  /// 비밀번호 보기 토글 tooltip — 지금은 보이는 상태다
  ///
  /// In ko, this message translates to:
  /// **'비밀번호 숨기기'**
  String get authPasswordHide;

  /// 피드 조회 실패 안내 (서버 문구가 없을 때)
  ///
  /// In ko, this message translates to:
  /// **'피드를 불러오지 못했습니다'**
  String get feedLoadFailed;

  /// 피드 조회 실패 보조 설명
  ///
  /// In ko, this message translates to:
  /// **'연결을 확인하고 다시 시도해 주세요.'**
  String get feedLoadFailedDescription;

  /// 피드 작성 FAB tooltip
  ///
  /// In ko, this message translates to:
  /// **'새 게시물 작성'**
  String get feedComposeTooltip;

  /// 피드 작성 FAB 라벨
  ///
  /// In ko, this message translates to:
  /// **'작성'**
  String get feedComposeLabel;

  /// 피드가 비었을 때 안내
  ///
  /// In ko, this message translates to:
  /// **'아직 게시물이 없습니다'**
  String get feedEmptyMessage;

  /// 피드가 비었을 때 보조 설명
  ///
  /// In ko, this message translates to:
  /// **'첫 게시물을 남겨보세요.'**
  String get feedEmptyDescription;

  /// 피드가 비었을 때 작성 버튼
  ///
  /// In ko, this message translates to:
  /// **'첫 게시물 쓰기'**
  String get feedEmptyAction;

  /// 목록 끝 꼬리표
  ///
  /// In ko, this message translates to:
  /// **'모두 확인했습니다'**
  String get feedEndOfList;

  /// 비로그인 읽기 전용 피드의 AppBar 제목
  ///
  /// In ko, this message translates to:
  /// **'둘러보기'**
  String get guestFeedTitle;

  /// 게스트가 반응·댓글·게시물을 누를 때 뜨는 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'가입하면 반응과 댓글을 남길 수 있어요'**
  String get guestPromptTitle;

  /// 게스트 안내 시트의 한 줄 설명. 가입 버튼과 로그인 버튼이 아래에 온다
  ///
  /// In ko, this message translates to:
  /// **'이메일과 닉네임만 있으면 됩니다.'**
  String get guestPromptDescription;

  /// 게시물 편집 화면 AppBar 제목 (수정)
  ///
  /// In ko, this message translates to:
  /// **'게시물 수정'**
  String get postEditTitle;

  /// 게시물 편집 화면 AppBar 제목 (작성)
  ///
  /// In ko, this message translates to:
  /// **'새 게시물'**
  String get postCreateTitle;

  /// 게시물 본문 입력 라벨
  ///
  /// In ko, this message translates to:
  /// **'오늘의 기록'**
  String get postContentLabel;

  /// 게시물 본문 입력 힌트
  ///
  /// In ko, this message translates to:
  /// **'지금 떠오르는 생각을 남겨보세요.'**
  String get postContentHint;

  /// 작성 화면 — 판 결과 카드가 이 게시물에 붙는다는 안내
  ///
  /// In ko, this message translates to:
  /// **'판 결과가 함께 올라갑니다'**
  String get postTradeAttached;

  /// 본문이 비었을 때 폼 검증 문구
  ///
  /// In ko, this message translates to:
  /// **'게시물 내용을 입력하세요.'**
  String get postContentRequired;

  /// 게시물 편집 제출 버튼 (수정)
  ///
  /// In ko, this message translates to:
  /// **'저장'**
  String get postSaveButton;

  /// 게시물 편집 제출 버튼 (작성)
  ///
  /// In ko, this message translates to:
  /// **'올리기'**
  String get postSubmitButton;

  /// 게시물 작성 성공 스낵바
  ///
  /// In ko, this message translates to:
  /// **'게시물을 작성했습니다.'**
  String get postCreated;

  /// 게시물 수정 성공 스낵바
  ///
  /// In ko, this message translates to:
  /// **'게시물을 수정했습니다.'**
  String get postUpdated;

  /// 게시물 저장 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'게시물을 저장하지 못했습니다.'**
  String get postSaveFailed;

  /// 이미지 선택 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'이미지를 준비하지 못했습니다.'**
  String get postImagePrepareFailed;

  /// 수정 중 이탈 확인 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'수정을 취소할까요?'**
  String get postDiscardEditTitle;

  /// 작성 중 이탈 확인 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'작성 중인 내용을 버릴까요?'**
  String get postDiscardCreateTitle;

  /// 이탈 확인 다이얼로그 본문
  ///
  /// In ko, this message translates to:
  /// **'입력한 내용은 저장되지 않습니다.'**
  String get postDiscardMessage;

  /// 이탈 확인 다이얼로그 — 머무르기
  ///
  /// In ko, this message translates to:
  /// **'계속 쓰기'**
  String get postDiscardKeepWriting;

  /// 이탈 확인 다이얼로그 — 나가기
  ///
  /// In ko, this message translates to:
  /// **'나가기'**
  String get postDiscardLeave;

  /// 사진 첨부 최대 장수에 닿았을 때 버튼 라벨
  ///
  /// In ko, this message translates to:
  /// **'사진은 {count}장까지 올릴 수 있습니다'**
  String postImageLimitReached(int count);

  /// 사진 첨부 버튼 라벨
  ///
  /// In ko, this message translates to:
  /// **'사진 추가 ({count}/{max})'**
  String postAddImages(int count, int max);

  /// 첨부한 사진 제거 버튼 tooltip
  ///
  /// In ko, this message translates to:
  /// **'사진 삭제'**
  String get postRemoveImageTooltip;

  /// 게시물 타일의 댓글 수 버튼 tooltip
  ///
  /// In ko, this message translates to:
  /// **'댓글'**
  String get postCommentCountTooltip;

  /// 게시물 타일 overflow 메뉴 tooltip
  ///
  /// In ko, this message translates to:
  /// **'게시물 메뉴'**
  String get postMenuTooltip;

  /// 게시물 메뉴 — 수정
  ///
  /// In ko, this message translates to:
  /// **'수정'**
  String get postMenuEdit;

  /// 게시물 메뉴 — 신고
  ///
  /// In ko, this message translates to:
  /// **'신고'**
  String get postMenuReport;

  /// 게시물 메뉴 — 작성자 차단
  ///
  /// In ko, this message translates to:
  /// **'이 사용자 차단'**
  String get postMenuBlockUser;

  /// 게시물 삭제 확인 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'게시물을 삭제할까요?'**
  String get postDeleteConfirmTitle;

  /// 게시물 삭제 확인 다이얼로그 본문
  ///
  /// In ko, this message translates to:
  /// **'삭제한 게시물은 되돌릴 수 없습니다.'**
  String get postDeleteConfirmMessage;

  /// 게시물 삭제 성공 스낵바
  ///
  /// In ko, this message translates to:
  /// **'게시물을 삭제했습니다.'**
  String get postDeleteSucceeded;

  /// 게시물 삭제 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'게시물을 삭제하지 못했습니다.'**
  String get postDeleteFailed;

  /// 댓글 화면 AppBar 제목
  ///
  /// In ko, this message translates to:
  /// **'댓글'**
  String get commentTitle;

  /// 댓글 조회 실패 안내 (서버 문구가 없을 때)
  ///
  /// In ko, this message translates to:
  /// **'댓글을 불러오지 못했습니다'**
  String get commentLoadFailed;

  /// 댓글이 하나도 없을 때 안내
  ///
  /// In ko, this message translates to:
  /// **'첫 댓글을 남겨보세요.'**
  String get commentEmptyMessage;

  /// 답글 다음 페이지 버튼
  ///
  /// In ko, this message translates to:
  /// **'답글 더 보기'**
  String get commentLoadMoreReplies;

  /// 댓글 타일 overflow 메뉴 tooltip
  ///
  /// In ko, this message translates to:
  /// **'댓글 메뉴'**
  String get commentMenuTooltip;

  /// 댓글 메뉴 — 신고
  ///
  /// In ko, this message translates to:
  /// **'신고'**
  String get commentMenuReport;

  /// 삭제된 댓글 자리에 남는 문구
  ///
  /// In ko, this message translates to:
  /// **'삭제된 댓글입니다'**
  String get commentDeletedPlaceholder;

  /// 댓글에 답글을 달기 시작하는 버튼
  ///
  /// In ko, this message translates to:
  /// **'답글'**
  String get commentReply;

  /// 펼친 답글을 접는 버튼
  ///
  /// In ko, this message translates to:
  /// **'답글 숨기기'**
  String get commentHideReplies;

  /// 답글을 펼치는 버튼
  ///
  /// In ko, this message translates to:
  /// **'답글 {count}개 보기'**
  String commentShowReplies(int count);

  /// 댓글 삭제 확인 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'댓글을 삭제할까요?'**
  String get commentDeleteConfirmTitle;

  /// 댓글 삭제 확인 다이얼로그 본문
  ///
  /// In ko, this message translates to:
  /// **'삭제한 댓글은 되돌릴 수 없습니다.'**
  String get commentDeleteConfirmMessage;

  /// 댓글 삭제 성공 스낵바
  ///
  /// In ko, this message translates to:
  /// **'댓글을 삭제했습니다.'**
  String get commentDeleteSucceeded;

  /// 삭제 대상이 아닌 댓글에 대한 스낵바
  ///
  /// In ko, this message translates to:
  /// **'삭제할 수 있는 댓글이 아닙니다.'**
  String get commentDeleteNotAllowed;

  /// 댓글 삭제 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'댓글을 삭제하지 못했습니다.'**
  String get commentDeleteFailed;

  /// 입력 줄 위에 뜨는 답글 대상 표시
  ///
  /// In ko, this message translates to:
  /// **'{nickname} 님에게 답글'**
  String commentReplyingTo(String nickname);

  /// 답글 대상 해제 버튼 tooltip
  ///
  /// In ko, this message translates to:
  /// **'답글 취소'**
  String get commentReplyCancelTooltip;

  /// 댓글 입력 힌트
  ///
  /// In ko, this message translates to:
  /// **'댓글 달기'**
  String get commentInputHint;

  /// 답글 입력 힌트
  ///
  /// In ko, this message translates to:
  /// **'답글 달기'**
  String get commentReplyInputHint;

  /// 댓글 전송 버튼 tooltip
  ///
  /// In ko, this message translates to:
  /// **'등록'**
  String get commentSubmitTooltip;

  /// 세션 없이 댓글을 쓰려 할 때 스낵바
  ///
  /// In ko, this message translates to:
  /// **'로그인이 필요합니다.'**
  String get commentSignInRequired;

  /// 댓글 작성 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'댓글을 남기지 못했습니다.'**
  String get commentCreateFailed;

  /// 감정 토글 실패 스낵바 (피드·댓글 공용)
  ///
  /// In ko, this message translates to:
  /// **'감정표현을 남기지 못했습니다.'**
  String get reactionSaveFailed;

  /// 신고 접수 성공 스낵바
  ///
  /// In ko, this message translates to:
  /// **'신고가 접수되었습니다'**
  String get safetyReportSubmitted;

  /// 차단 확인 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'이 사용자를 차단할까요?'**
  String get safetyBlockConfirmTitle;

  /// 차단 확인 다이얼로그 본문
  ///
  /// In ko, this message translates to:
  /// **'차단하면 이 사용자의 게시물과 댓글이 더 이상 보이지 않습니다.'**
  String get safetyBlockConfirmMessage;

  /// 차단 확인 다이얼로그 실행 버튼
  ///
  /// In ko, this message translates to:
  /// **'차단'**
  String get safetyBlockConfirmAction;

  /// 차단 성공 스낵바
  ///
  /// In ko, this message translates to:
  /// **'차단했습니다.'**
  String get safetyBlockSucceeded;

  /// 차단 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'차단하지 못했습니다.'**
  String get safetyBlockFailed;

  /// 설정 화면 AppBar 제목
  ///
  /// In ko, this message translates to:
  /// **'설정'**
  String get settingsTitle;

  /// 설정 목록 — 프로필 편집 화면으로 가는 행
  ///
  /// In ko, this message translates to:
  /// **'프로필 편집'**
  String get settingsProfileEdit;

  /// 설정 목록 — 계정 설정 화면으로 가는 행
  ///
  /// In ko, this message translates to:
  /// **'계정 설정'**
  String get settingsAccount;

  /// 설정 목록의 화면 테마 행이자 선택 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'화면 테마'**
  String get settingsTheme;

  /// 설정 목록의 언어 행이자 선택 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'언어'**
  String get settingsLanguage;

  /// 설정 목록 — 차단 목록 화면으로 가는 행
  ///
  /// In ko, this message translates to:
  /// **'차단한 사용자'**
  String get settingsBlockedUsers;

  /// 설정 목록의 로그아웃 행이자 확인 다이얼로그의 실행 버튼
  ///
  /// In ko, this message translates to:
  /// **'로그아웃'**
  String get settingsSignOut;

  /// 로그아웃 확인 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'로그아웃할까요?'**
  String get settingsSignOutConfirmTitle;

  /// 로그아웃 확인 다이얼로그 본문
  ///
  /// In ko, this message translates to:
  /// **'다시 사용하려면 로그인해야 합니다.'**
  String get settingsSignOutConfirmMessage;

  /// 화면 테마 — 기기 설정을 따른다
  ///
  /// In ko, this message translates to:
  /// **'시스템 설정'**
  String get themeModeSystem;

  /// 화면 테마 — 밝은 테마
  ///
  /// In ko, this message translates to:
  /// **'라이트'**
  String get themeModeLight;

  /// 화면 테마 — 어두운 테마
  ///
  /// In ko, this message translates to:
  /// **'다크'**
  String get themeModeDark;

  /// 앱 언어 — 기기 언어를 따른다. 다른 언어 이름은 자기 표기로 고정이라 번역하지 않는다
  ///
  /// In ko, this message translates to:
  /// **'시스템 설정'**
  String get languageSystem;

  /// 홈 하단 탭 라벨 — 모의투자 탭
  ///
  /// In ko, this message translates to:
  /// **'투자'**
  String get homeTabTrade;

  /// 하단 탭 — 피드
  ///
  /// In ko, this message translates to:
  /// **'홈'**
  String get homeTabFeed;

  /// 하단 탭 — 채팅
  ///
  /// In ko, this message translates to:
  /// **'채팅'**
  String get homeTabChat;

  /// 하단 탭 — 프로필
  ///
  /// In ko, this message translates to:
  /// **'프로필'**
  String get homeTabProfile;

  /// 하단 탭 — 설정
  ///
  /// In ko, this message translates to:
  /// **'설정'**
  String get homeTabSettings;

  /// 채팅 탭 제목
  ///
  /// In ko, this message translates to:
  /// **'채팅'**
  String get chatTitle;

  /// 내 방 목록 조회 실패
  ///
  /// In ko, this message translates to:
  /// **'채팅 목록을 불러오지 못했습니다'**
  String get chatLoadFailed;

  /// 내 방 목록 빈 상태
  ///
  /// In ko, this message translates to:
  /// **'참여 중인 방이 없습니다'**
  String get chatEmptyMessage;

  /// 내 방 목록 빈 상태 보조 설명
  ///
  /// In ko, this message translates to:
  /// **'공개방을 찾아 들어가 보세요.'**
  String get chatEmptyDescription;

  /// 내 방 목록 빈 상태의 행동 버튼
  ///
  /// In ko, this message translates to:
  /// **'방 탐색하기'**
  String get chatEmptyAction;

  /// 채팅 탭 AppBar 의 탐색 버튼
  ///
  /// In ko, this message translates to:
  /// **'방 탐색'**
  String get chatExploreTooltip;

  /// 채팅 탭의 FAB
  ///
  /// In ko, this message translates to:
  /// **'방 만들기'**
  String get chatCreateRoomLabel;

  /// 목록 미리보기 — 메시지가 하나도 없는 방
  ///
  /// In ko, this message translates to:
  /// **'아직 대화가 없습니다'**
  String get chatNoMessagesYet;

  /// 목록 미리보기 — 마지막 메시지가 사진일 때
  ///
  /// In ko, this message translates to:
  /// **'사진'**
  String get chatLastMessageImage;

  /// 공개방 탐색 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'방 탐색'**
  String get chatExploreTitle;

  /// 탐색 화면 검색 입력 힌트
  ///
  /// In ko, this message translates to:
  /// **'방 이름 검색'**
  String get chatSearchHint;

  /// 탐색 빈 상태
  ///
  /// In ko, this message translates to:
  /// **'공개방이 없습니다'**
  String get chatExploreEmptyMessage;

  /// 탐색 빈 상태 보조 설명
  ///
  /// In ko, this message translates to:
  /// **'첫 방을 만들어 보세요.'**
  String get chatExploreEmptyDescription;

  /// 탐색 검색 결과 없음
  ///
  /// In ko, this message translates to:
  /// **'검색 결과가 없습니다'**
  String get chatExploreNoResult;

  /// 탐색 조회 실패
  ///
  /// In ko, this message translates to:
  /// **'방 목록을 불러오지 못했습니다'**
  String get chatExploreLoadFailed;

  /// 입장 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'이 방에서 쓸 이름'**
  String get chatJoinTitle;

  /// 입장 시트 설명
  ///
  /// In ko, this message translates to:
  /// **'방마다 다른 이름을 쓸 수 있습니다.'**
  String get chatJoinDescription;

  /// 입장 시트 입력 라벨
  ///
  /// In ko, this message translates to:
  /// **'방에서 쓸 이름'**
  String get chatJoinNicknameLabel;

  /// 입장 시트 제출 버튼
  ///
  /// In ko, this message translates to:
  /// **'입장'**
  String get chatJoinAction;

  /// 입장 실패
  ///
  /// In ko, this message translates to:
  /// **'입장하지 못했습니다'**
  String get chatJoinFailed;

  /// 방 만들기 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'방 만들기'**
  String get chatCreateTitle;

  /// 방 만들기 — 제목 입력
  ///
  /// In ko, this message translates to:
  /// **'방 이름'**
  String get chatRoomTitleLabel;

  /// 방 만들기 — 소개 입력
  ///
  /// In ko, this message translates to:
  /// **'소개 (선택)'**
  String get chatRoomDescriptionLabel;

  /// 방 만들기 — 개설자 닉네임 입력
  ///
  /// In ko, this message translates to:
  /// **'방에서 쓸 이름'**
  String get chatNicknameLabel;

  /// 방 만들기 제출 버튼
  ///
  /// In ko, this message translates to:
  /// **'만들기'**
  String get chatCreateAction;

  /// 방 생성 실패
  ///
  /// In ko, this message translates to:
  /// **'방을 만들지 못했습니다'**
  String get chatCreateFailed;

  /// 방 안 빈 상태
  ///
  /// In ko, this message translates to:
  /// **'첫 메시지를 남겨보세요'**
  String get chatRoomEmptyMessage;

  /// 방 조회 실패
  ///
  /// In ko, this message translates to:
  /// **'대화를 불러오지 못했습니다'**
  String get chatRoomLoadFailed;

  /// 입력창 힌트
  ///
  /// In ko, this message translates to:
  /// **'메시지 입력'**
  String get chatComposerHint;

  /// 전송 버튼
  ///
  /// In ko, this message translates to:
  /// **'보내기'**
  String get chatSendTooltip;

  /// 사진 첨부 버튼
  ///
  /// In ko, this message translates to:
  /// **'사진 보내기'**
  String get chatAttachTooltip;

  /// 방 AppBar 더보기
  ///
  /// In ko, this message translates to:
  /// **'방 메뉴'**
  String get chatRoomMenuTooltip;

  /// 방 메뉴 — 참여자 목록
  ///
  /// In ko, this message translates to:
  /// **'참여자'**
  String get chatMenuParticipants;

  /// 방 메뉴 — 나가기
  ///
  /// In ko, this message translates to:
  /// **'방 나가기'**
  String get chatMenuLeave;

  /// 참여자 목록 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'참여자'**
  String get chatParticipantsTitle;

  /// 나가기 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'방에서 나갈까요?'**
  String get chatLeaveConfirmTitle;

  /// 나가기 확인 본문
  ///
  /// In ko, this message translates to:
  /// **'나가면 목록에서 사라집니다. 남긴 메시지는 방에 그대로 남습니다.'**
  String get chatLeaveConfirmMessage;

  /// 나가기 확인 버튼
  ///
  /// In ko, this message translates to:
  /// **'나가기'**
  String get chatLeaveConfirmAction;

  /// 나가기 실패
  ///
  /// In ko, this message translates to:
  /// **'방에서 나가지 못했습니다'**
  String get chatLeaveFailed;

  /// 말풍선 길게 누르기 — 삭제
  ///
  /// In ko, this message translates to:
  /// **'삭제'**
  String get chatMessageDelete;

  /// 말풍선 길게 누르기 — 신고
  ///
  /// In ko, this message translates to:
  /// **'신고'**
  String get chatMessageReport;

  /// 메시지 삭제 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'메시지를 삭제할까요?'**
  String get chatDeleteConfirmTitle;

  /// 메시지 삭제 확인 본문
  ///
  /// In ko, this message translates to:
  /// **'삭제한 메시지는 되돌릴 수 없습니다.'**
  String get chatDeleteConfirmMessage;

  /// 전송 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'메시지를 보내지 못했습니다'**
  String get chatSendFailed;

  /// 말풍선 옆의 짧은 실패 표시
  ///
  /// In ko, this message translates to:
  /// **'전송 실패'**
  String get chatSendFailedShort;

  /// 말풍선 옆의 전송 중 표시
  ///
  /// In ko, this message translates to:
  /// **'보내는 중'**
  String get chatSending;

  /// 실패한 말풍선의 재전송 버튼
  ///
  /// In ko, this message translates to:
  /// **'다시 보내기'**
  String get chatRetry;

  /// 말풍선 사진 로딩 실패
  ///
  /// In ko, this message translates to:
  /// **'사진을 불러오지 못했습니다'**
  String get chatImageLoadFailed;

  /// 사진 압축·선택 실패
  ///
  /// In ko, this message translates to:
  /// **'사진을 준비하지 못했습니다.'**
  String get chatImagePrepareFailed;

  /// 입장 시스템 메시지. DB 는 키만 저장하고 문장은 앱이 만든다
  ///
  /// In ko, this message translates to:
  /// **'{nickname} 님이 들어왔습니다'**
  String chatSystemJoined(String nickname);

  /// 퇴장 시스템 메시지. DB 는 키만 저장하고 문장은 앱이 만든다
  ///
  /// In ko, this message translates to:
  /// **'{nickname} 님이 나갔습니다'**
  String chatSystemLeft(String nickname);

  /// 참여자 수 표시
  ///
  /// In ko, this message translates to:
  /// **'{count}명'**
  String chatMemberCount(int count);

  /// 방 만들기 슬라이더의 현재 정원
  ///
  /// In ko, this message translates to:
  /// **'정원 {count}명'**
  String chatMemberLimitValue(int count);

  /// 저장 버튼 (프로필·게시물이 함께 쓴다)
  ///
  /// In ko, this message translates to:
  /// **'저장'**
  String get commonSave;

  /// 내 프로필 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'프로필'**
  String get profileTitle;

  /// 타인 프로필 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'사용자 프로필'**
  String get profileUserTitle;

  /// 프로필 AppBar 더보기 메뉴 툴팁
  ///
  /// In ko, this message translates to:
  /// **'프로필 메뉴'**
  String get profileMenuTooltip;

  /// 프로필 메뉴의 차단 해제 항목
  ///
  /// In ko, this message translates to:
  /// **'차단 해제'**
  String get profileMenuUnblock;

  /// 프로필 조회 실패
  ///
  /// In ko, this message translates to:
  /// **'프로필을 불러오지 못했습니다'**
  String get profileLoadFailed;

  /// 자기소개가 비었을 때 자리 문구
  ///
  /// In ko, this message translates to:
  /// **'자기소개를 작성해보세요'**
  String get profileBioEmpty;

  /// 내 프로필의 완성도 카드 제목. percent 는 0~100 정수
  ///
  /// In ko, this message translates to:
  /// **'프로필 완성 {percent}%'**
  String profileCompletionTitle(int percent);

  /// 완성도 카드 항목. 가입 때 이미 끝났으므로 항상 완료로 표시된다
  ///
  /// In ko, this message translates to:
  /// **'닉네임 정하기'**
  String get profileCompletionNickname;

  /// 완성도 카드 항목. 누르면 프로필 편집으로 간다
  ///
  /// In ko, this message translates to:
  /// **'프로필 사진 올리기'**
  String get profileCompletionAvatar;

  /// 완성도 카드 항목. 누르면 프로필 편집으로 간다
  ///
  /// In ko, this message translates to:
  /// **'자기소개 쓰기'**
  String get profileCompletionBio;

  /// 완성도 카드 항목. 누르면 게시물 작성으로 간다
  ///
  /// In ko, this message translates to:
  /// **'첫 게시물 남기기'**
  String get profileCompletionFirstPost;

  /// 완성도 카드 항목. 홈 피드에서 하는 일이라 누를 수 없다
  ///
  /// In ko, this message translates to:
  /// **'마음에 드는 사람 팔로우하기'**
  String get profileCompletionFirstFollow;

  /// 내 프로필의 편집 진입 버튼
  ///
  /// In ko, this message translates to:
  /// **'프로필 편집'**
  String get profileEditAction;

  /// 남의 프로필에서 1:1 대화를 여는 버튼
  ///
  /// In ko, this message translates to:
  /// **'메시지'**
  String get profileMessageButton;

  /// 프로필 안 게시물 목록 제목
  ///
  /// In ko, this message translates to:
  /// **'게시물'**
  String get profilePostsTitle;

  /// 프로필 게시물 목록 다시 읽기
  ///
  /// In ko, this message translates to:
  /// **'게시물을 다시 불러오기'**
  String get profilePostsReload;

  /// 프로필에 게시물이 없을 때
  ///
  /// In ko, this message translates to:
  /// **'아직 게시물이 없습니다'**
  String get profilePostsEmpty;

  /// 닉네임 중복을 확인하는 중
  ///
  /// In ko, this message translates to:
  /// **'확인 중…'**
  String get profileNicknameChecking;

  /// 닉네임 사전 확인 — 쓸 수 있다
  ///
  /// In ko, this message translates to:
  /// **'사용할 수 있는 닉네임입니다'**
  String get profileNicknameAvailable;

  /// 닉네임 사전 확인 — 이미 쓰이고 있다
  ///
  /// In ko, this message translates to:
  /// **'이미 사용 중인 닉네임입니다'**
  String get profileNicknameTaken;

  /// 프로필 편집의 닉네임 입력 라벨
  ///
  /// In ko, this message translates to:
  /// **'닉네임'**
  String get profileNicknameLabel;

  /// 프로필 사진 선택 실패
  ///
  /// In ko, this message translates to:
  /// **'프로필 사진을 불러오지 못했습니다.'**
  String get profileAvatarPickFailed;

  /// 프로필 편집 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'프로필 편집'**
  String get profileEditTitle;

  /// 가입 직후 한 번 보이는 프로필 편집 화면의 제목
  ///
  /// In ko, this message translates to:
  /// **'프로필 꾸미기'**
  String get profileSetupTitle;

  /// 프로필 꾸미기 화면 상단의 안내 한 문장
  ///
  /// In ko, this message translates to:
  /// **'사진과 한 줄 소개로 이웃에게 나를 알려보세요. 나중에 설정에서 바꿀 수 있습니다.'**
  String get profileSetupDescription;

  /// 프로필 꾸미기를 건너뛰고 홈으로 가는 버튼. 저장 버튼 아래에 둔다
  ///
  /// In ko, this message translates to:
  /// **'나중에'**
  String get profileSetupSkip;

  /// 프로필 꾸미기 화면의 저장 버튼. '가입'이 아니라 '계속' — 내가 만든 것을 들고 넘어간다는 뜻
  ///
  /// In ko, this message translates to:
  /// **'계속'**
  String get profileSetupContinue;

  /// 프로필 저장 실패
  ///
  /// In ko, this message translates to:
  /// **'프로필을 저장하지 못했습니다'**
  String get profileSaveFailed;

  /// 프로필 저장 성공
  ///
  /// In ko, this message translates to:
  /// **'프로필을 저장했습니다'**
  String get profileSaveSucceeded;

  /// 프로필 사진 고르기 버튼
  ///
  /// In ko, this message translates to:
  /// **'사진 선택'**
  String get profileChoosePhoto;

  /// 프로필 편집의 자기소개 입력 라벨
  ///
  /// In ko, this message translates to:
  /// **'자기소개'**
  String get profileBioLabel;

  /// 차단 해제 버튼
  ///
  /// In ko, this message translates to:
  /// **'차단 해제'**
  String get safetyUnblockAction;

  /// 차단 해제 성공
  ///
  /// In ko, this message translates to:
  /// **'차단을 해제했습니다.'**
  String get safetyUnblockSucceeded;

  /// 차단 해제 실패
  ///
  /// In ko, this message translates to:
  /// **'차단을 해제하지 못했습니다.'**
  String get safetyUnblockFailed;

  /// 신고 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'신고'**
  String get safetyReportTitle;

  /// 신고 전송 실패
  ///
  /// In ko, this message translates to:
  /// **'신고를 접수하지 못했습니다'**
  String get safetyReportFailed;

  /// 신고 상세 설명 입력 라벨
  ///
  /// In ko, this message translates to:
  /// **'상세 설명 (선택)'**
  String get safetyReportDetailLabel;

  /// 신고 상세 설명 입력 힌트
  ///
  /// In ko, this message translates to:
  /// **'무엇이 문제인지 적어주세요'**
  String get safetyReportDetailHint;

  /// 신고 시트의 제출 버튼
  ///
  /// In ko, this message translates to:
  /// **'신고하기'**
  String get safetyReportAction;

  /// 신고 사유 — 스팸
  ///
  /// In ko, this message translates to:
  /// **'스팸 또는 광고'**
  String get safetyReportReasonSpam;

  /// 신고 사유 — 욕설·괴롭힘
  ///
  /// In ko, this message translates to:
  /// **'욕설 또는 혐오 표현'**
  String get safetyReportReasonAbuse;

  /// 신고 사유 — 성적 콘텐츠
  ///
  /// In ko, this message translates to:
  /// **'음란물 또는 선정적인 내용'**
  String get safetyReportReasonSexual;

  /// 신고 사유 — 폭력
  ///
  /// In ko, this message translates to:
  /// **'폭력 또는 위협'**
  String get safetyReportReasonViolence;

  /// 신고 사유 — 기타
  ///
  /// In ko, this message translates to:
  /// **'기타'**
  String get safetyReportReasonOther;

  /// 차단 목록 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'차단한 사용자'**
  String get safetyBlockedUsersTitle;

  /// 차단 목록 조회 실패
  ///
  /// In ko, this message translates to:
  /// **'차단 목록을 불러오지 못했습니다'**
  String get safetyBlockedUsersLoadFailed;

  /// 차단한 사용자가 없을 때
  ///
  /// In ko, this message translates to:
  /// **'차단한 사용자가 없습니다'**
  String get safetyBlockedUsersEmpty;

  /// 계정 설정 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'계정 설정'**
  String get accountSettingsTitle;

  /// 계정 설정의 비밀번호 변경 행
  ///
  /// In ko, this message translates to:
  /// **'비밀번호 변경'**
  String get accountPasswordChange;

  /// 계정 설정의 회원 탈퇴 행
  ///
  /// In ko, this message translates to:
  /// **'회원 탈퇴'**
  String get accountDelete;

  /// 회원 탈퇴 행의 보조 설명
  ///
  /// In ko, this message translates to:
  /// **'계정과 모든 기록이 즉시 삭제됩니다'**
  String get accountDeleteSubtitle;

  /// 회원 탈퇴 실패
  ///
  /// In ko, this message translates to:
  /// **'탈퇴하지 못했습니다. 다시 시도해 주세요.'**
  String get accountDeleteFailed;

  /// 회원 탈퇴 확인 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'정말 탈퇴할까요?'**
  String get accountDeleteConfirmTitle;

  /// 회원 탈퇴 확인 다이얼로그 본문 — 사라지는 것을 알린다
  ///
  /// In ko, this message translates to:
  /// **'계정과 함께 아래가 모두 삭제되며 되돌릴 수 없습니다.\n\n· 프로필과 프로필 사진\n· 작성한 게시물과 사진\n· 남긴 댓글과 감정표현'**
  String get accountDeleteConfirmMessage;

  /// 탈퇴 확인 본문. 실제 게시물·댓글 개수를 넣은 판. 개수 조회에 실패하면 accountDeleteConfirmMessage 를 쓴다
  ///
  /// In ko, this message translates to:
  /// **'계정과 함께 아래가 모두 삭제되며 되돌릴 수 없습니다.\n\n· 프로필과 프로필 사진\n· 작성한 게시물 {postCount}개와 사진\n· 남긴 댓글 {commentCount}개와 감정표현'**
  String accountDeleteConfirmMessageCounted(int postCount, int commentCount);

  /// 회원 탈퇴 확인 버튼 (되돌릴 수 없다)
  ///
  /// In ko, this message translates to:
  /// **'탈퇴'**
  String get accountDeleteConfirmAction;

  /// 비밀번호 변경 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'비밀번호 변경'**
  String get passwordChangeTitle;

  /// 비밀번호 변경 성공
  ///
  /// In ko, this message translates to:
  /// **'비밀번호를 변경했습니다'**
  String get passwordChangeSucceeded;

  /// 비밀번호 변경 실패
  ///
  /// In ko, this message translates to:
  /// **'비밀번호를 변경하지 못했습니다'**
  String get passwordChangeFailed;

  /// 새 비밀번호 입력 라벨
  ///
  /// In ko, this message translates to:
  /// **'새 비밀번호'**
  String get passwordChangeNewLabel;

  /// 새 비밀번호 확인 입력 라벨
  ///
  /// In ko, this message translates to:
  /// **'새 비밀번호 확인'**
  String get passwordChangeConfirmLabel;

  /// 비밀번호 변경 제출 버튼
  ///
  /// In ko, this message translates to:
  /// **'변경'**
  String get passwordChangeAction;

  /// 입력 검증 — 이메일이 비었다
  ///
  /// In ko, this message translates to:
  /// **'이메일을 입력하세요'**
  String get validationEmailRequired;

  /// 입력 검증 — 이메일 형식이 아니다
  ///
  /// In ko, this message translates to:
  /// **'이메일 형식이 올바르지 않습니다'**
  String get validationEmailInvalid;

  /// 입력 검증 — 비밀번호가 비었다
  ///
  /// In ko, this message translates to:
  /// **'비밀번호를 입력하세요'**
  String get validationPasswordRequired;

  /// 입력 검증 — 비밀번호가 8자 미만이다
  ///
  /// In ko, this message translates to:
  /// **'비밀번호는 8자 이상이어야 합니다'**
  String get validationPasswordTooShort;

  /// 입력 검증 — 비밀번호 확인이 비었다
  ///
  /// In ko, this message translates to:
  /// **'비밀번호를 한 번 더 입력하세요'**
  String get validationPasswordConfirmationRequired;

  /// 입력 검증 — 비밀번호와 확인이 다르다
  ///
  /// In ko, this message translates to:
  /// **'비밀번호가 일치하지 않습니다'**
  String get validationPasswordMismatch;

  /// 입력 검증 — 닉네임이 비었다
  ///
  /// In ko, this message translates to:
  /// **'닉네임을 입력하세요'**
  String get validationNicknameRequired;

  /// 입력 검증 — 닉네임이 2자 미만이다
  ///
  /// In ko, this message translates to:
  /// **'닉네임은 2자 이상이어야 합니다'**
  String get validationNicknameTooShort;

  /// 입력 검증 — 닉네임이 20자를 넘는다
  ///
  /// In ko, this message translates to:
  /// **'닉네임은 20자 이하여야 합니다'**
  String get validationNicknameTooLong;

  /// 입력 검증 — 인증 코드가 비었다
  ///
  /// In ko, this message translates to:
  /// **'코드를 입력하세요'**
  String get validationOtpRequired;

  /// 입력 검증 — 인증 코드가 6자리 숫자가 아니다
  ///
  /// In ko, this message translates to:
  /// **'6자리 숫자를 입력하세요'**
  String get validationOtpInvalid;

  /// 실패 기본 문구 — 네트워크 (FailureCode 없는 NetworkFailure 포함)
  ///
  /// In ko, this message translates to:
  /// **'네트워크에 연결할 수 없습니다'**
  String get failureNetwork;

  /// 실패 기본 문구 — 인증
  ///
  /// In ko, this message translates to:
  /// **'인증에 실패했습니다'**
  String get failureAuth;

  /// 실패 기본 문구 — 권한 없음
  ///
  /// In ko, this message translates to:
  /// **'권한이 없습니다'**
  String get failureForbidden;

  /// 실패 기본 문구 — 대상 없음
  ///
  /// In ko, this message translates to:
  /// **'대상을 찾을 수 없습니다'**
  String get failureNotFound;

  /// 실패 기본 문구 — 입력값
  ///
  /// In ko, this message translates to:
  /// **'입력값을 확인하세요'**
  String get failureValidation;

  /// 실패 기본 문구 — 서버
  ///
  /// In ko, this message translates to:
  /// **'서버 오류가 발생했습니다'**
  String get failureServer;

  /// 실패 기본 문구 — 분류되지 않음
  ///
  /// In ko, this message translates to:
  /// **'알 수 없는 오류가 발생했습니다'**
  String get failureUnknown;

  /// 로그인 — 이메일 또는 비밀번호가 틀렸다
  ///
  /// In ko, this message translates to:
  /// **'이메일 또는 비밀번호가 올바르지 않습니다'**
  String get failureInvalidCredentials;

  /// 로그인 — 응답에 사용자가 없다
  ///
  /// In ko, this message translates to:
  /// **'로그인에 실패했습니다'**
  String get failureSignInFailed;

  /// 가입 — 응답에 사용자가 없다
  ///
  /// In ko, this message translates to:
  /// **'가입에 실패했습니다'**
  String get failureSignUpFailed;

  /// 가입 — 이미 가입된 이메일이다
  ///
  /// In ko, this message translates to:
  /// **'이미 가입된 이메일입니다'**
  String get failureEmailAlreadyRegistered;

  /// 가입·변경 — 비밀번호가 너무 단순하다
  ///
  /// In ko, this message translates to:
  /// **'비밀번호가 너무 단순합니다'**
  String get failureWeakPassword;

  /// 비밀번호 변경 — 이전과 같은 비밀번호다
  ///
  /// In ko, this message translates to:
  /// **'이전과 다른 비밀번호를 입력하세요'**
  String get failureSamePassword;

  /// 재설정 — 인증 코드가 만료됐다
  ///
  /// In ko, this message translates to:
  /// **'코드가 만료되었습니다. 다시 요청하세요'**
  String get failureOtpExpired;

  /// 요청이 너무 잦다 (Supabase 429)
  ///
  /// In ko, this message translates to:
  /// **'요청이 너무 잦습니다. 잠시 후 다시 시도하세요'**
  String get failureRateLimited;

  /// DB 유니크 제약 위반 (23505)
  ///
  /// In ko, this message translates to:
  /// **'이미 사용 중인 값입니다'**
  String get failureDuplicateValue;

  /// DB CHECK 제약 위반 (23514)
  ///
  /// In ko, this message translates to:
  /// **'입력값이 조건을 만족하지 않습니다'**
  String get failureConstraintViolation;

  /// DB 외래키 위반 — 참조 대상이 없다 (23503)
  ///
  /// In ko, this message translates to:
  /// **'참조 대상이 존재하지 않습니다'**
  String get failureReferencedTargetMissing;

  /// RLS 거부 또는 삭제된 대상 (42501)
  ///
  /// In ko, this message translates to:
  /// **'권한이 없거나 삭제된 대상입니다'**
  String get failureForbiddenOrDeleted;

  /// DB — 닉네임 길이 제약
  ///
  /// In ko, this message translates to:
  /// **'닉네임은 2자 이상 20자 이하여야 합니다'**
  String get failureNicknameLength;

  /// DB — 자기소개 길이 제약
  ///
  /// In ko, this message translates to:
  /// **'자기소개는 200자 이하여야 합니다'**
  String get failureBioTooLong;

  /// DB — 게시물 길이 제약
  ///
  /// In ko, this message translates to:
  /// **'게시물은 1자 이상 500자 이하여야 합니다'**
  String get failurePostContentLength;

  /// DB — 댓글 길이 제약
  ///
  /// In ko, this message translates to:
  /// **'댓글은 1자 이상 300자 이하여야 합니다'**
  String get failureCommentContentLength;

  /// DB — 지원하지 않는 감정표현 종류
  ///
  /// In ko, this message translates to:
  /// **'지원하지 않는 감정표현입니다'**
  String get failureUnsupportedReaction;

  /// DB — 같은 대상을 이미 신고했다
  ///
  /// In ko, this message translates to:
  /// **'이미 신고한 항목입니다'**
  String get failureReportAlreadySubmitted;

  /// DB — 신고 상세 설명 길이 제약
  ///
  /// In ko, this message translates to:
  /// **'상세 설명은 500자 이하여야 합니다'**
  String get failureReportDetailTooLong;

  /// DB — 자기 자신은 신고할 수 없다
  ///
  /// In ko, this message translates to:
  /// **'자기 자신은 신고할 수 없습니다'**
  String get failureReportSelfNotAllowed;

  /// DB — 자기 자신은 차단할 수 없다
  ///
  /// In ko, this message translates to:
  /// **'자기 자신은 차단할 수 없습니다'**
  String get failureBlockSelfNotAllowed;

  /// DB — 이미 차단한 사용자다
  ///
  /// In ko, this message translates to:
  /// **'이미 차단한 사용자입니다'**
  String get failureBlockAlreadyExists;

  /// DB 트리거 — 답글에는 답글을 달 수 없다 (2단 제한)
  ///
  /// In ko, this message translates to:
  /// **'답글에는 답글을 달 수 없습니다'**
  String get failureNestedReplyNotAllowed;

  /// DB 트리거 — 삭제된 댓글에는 답글을 달 수 없다
  ///
  /// In ko, this message translates to:
  /// **'삭제된 댓글에는 답글을 달 수 없습니다'**
  String get failureReplyToDeletedCommentNotAllowed;

  /// DB 트리거 — 부모 댓글이 다른 게시물의 것이다
  ///
  /// In ko, this message translates to:
  /// **'부모 댓글이 다른 게시물의 댓글입니다'**
  String get failureReplyParentPostMismatch;

  /// DB 트리거 — 부모 댓글이 없다
  ///
  /// In ko, this message translates to:
  /// **'부모 댓글이 없습니다'**
  String get failureReplyParentMissing;

  /// DB 트리거 — 신고 대상이 존재하지 않는다
  ///
  /// In ko, this message translates to:
  /// **'신고할 대상이 없습니다'**
  String get failureReportTargetMissing;

  /// DB 트리거 — 내 게시물은 신고할 수 없다
  ///
  /// In ko, this message translates to:
  /// **'내 게시물은 신고할 수 없습니다'**
  String get failureReportOwnPostNotAllowed;

  /// DB 트리거 — 내 댓글은 신고할 수 없다
  ///
  /// In ko, this message translates to:
  /// **'내 댓글은 신고할 수 없습니다'**
  String get failureReportOwnCommentNotAllowed;

  /// DB 트리거 — 이 게시물에는 댓글을 달 수 없다. 차단 사실을 밝히지 않으려고 방향 중립이다
  ///
  /// In ko, this message translates to:
  /// **'이 게시물에는 댓글을 달 수 없습니다'**
  String get failureCommentNotAllowed;

  /// 로그인이 필요한 동작을 비로그인으로 시도했다
  ///
  /// In ko, this message translates to:
  /// **'로그인이 필요합니다'**
  String get failureAuthenticationRequired;

  /// 같은 동작이 이미 진행 중이다 (연타 방어)
  ///
  /// In ko, this message translates to:
  /// **'이미 처리 중입니다'**
  String get failureOperationInProgress;

  /// 댓글 조회 개수가 허용 범위 밖이다
  ///
  /// In ko, this message translates to:
  /// **'올바른 댓글 조회 범위가 아닙니다'**
  String get failureCommentsRangeInvalid;

  /// 댓글 커서를 해석할 수 없다
  ///
  /// In ko, this message translates to:
  /// **'잘못된 댓글 커서입니다'**
  String get failureCommentCursorInvalid;

  /// 댓글 내용이 비었다
  ///
  /// In ko, this message translates to:
  /// **'댓글 내용을 입력해 주세요'**
  String get failureCommentContentRequired;

  /// 댓글이 최대 길이를 넘는다
  ///
  /// In ko, this message translates to:
  /// **'댓글은 300자까지 쓸 수 있습니다'**
  String get failureCommentTooLong;

  /// 삭제할 댓글을 찾을 수 없다
  ///
  /// In ko, this message translates to:
  /// **'삭제할 댓글을 찾을 수 없습니다'**
  String get failureCommentDeleteTargetMissing;

  /// 채팅방 이름이 비었다
  ///
  /// In ko, this message translates to:
  /// **'방 이름을 입력하세요'**
  String get failureRoomTitleRequired;

  /// 채팅방 이름이 최대 길이를 넘는다
  ///
  /// In ko, this message translates to:
  /// **'방 이름은 30자 이하여야 합니다'**
  String get failureRoomTitleTooLong;

  /// 채팅방 설명이 최대 길이를 넘는다
  ///
  /// In ko, this message translates to:
  /// **'소개는 200자 이하여야 합니다'**
  String get failureRoomDescriptionTooLong;

  /// 채팅방 정원이 허용 범위 밖이다
  ///
  /// In ko, this message translates to:
  /// **'정원은 2명 이상 500명 이하여야 합니다'**
  String get failureRoomMemberLimitInvalid;

  /// 방에서 쓸 이름이 너무 짧다
  ///
  /// In ko, this message translates to:
  /// **'방에서 쓸 이름은 2자 이상이어야 합니다'**
  String get failureRoomNicknameTooShort;

  /// 방에서 쓸 이름이 너무 길다
  ///
  /// In ko, this message translates to:
  /// **'방에서 쓸 이름은 20자 이하여야 합니다'**
  String get failureRoomNicknameTooLong;

  /// 보낼 메시지가 비었다
  ///
  /// In ko, this message translates to:
  /// **'보낼 내용을 입력하세요'**
  String get failureMessageContentRequired;

  /// 메시지가 최대 길이를 넘는다
  ///
  /// In ko, this message translates to:
  /// **'메시지는 1000자 이하여야 합니다'**
  String get failureMessageTooLong;

  /// 피드 조회 개수가 허용 범위 밖이다
  ///
  /// In ko, this message translates to:
  /// **'올바른 피드 조회 범위가 아닙니다'**
  String get failureFeedRangeInvalid;

  /// 피드 커서를 해석할 수 없다
  ///
  /// In ko, this message translates to:
  /// **'잘못된 피드 커서입니다'**
  String get failureFeedCursorInvalid;

  /// 목록을 읽기 전에 목록 동작을 시도했다
  ///
  /// In ko, this message translates to:
  /// **'목록을 먼저 읽어야 합니다'**
  String get failureFeedNotLoaded;

  /// 목록에서 그 게시물을 찾을 수 없다
  ///
  /// In ko, this message translates to:
  /// **'게시물을 찾을 수 없습니다'**
  String get failurePostNotFound;

  /// 메시지 커서를 해석할 수 없다
  ///
  /// In ko, this message translates to:
  /// **'잘못된 메시지 커서입니다'**
  String get failureMessageCursorInvalid;

  /// 채팅방 커서를 해석할 수 없다
  ///
  /// In ko, this message translates to:
  /// **'잘못된 방 커서입니다'**
  String get failureRoomCursorInvalid;

  /// 게시물 식별자가 필요하다
  ///
  /// In ko, this message translates to:
  /// **'게시물 식별자가 필요합니다'**
  String get failurePostIdRequired;

  /// 게시물 내용이 비었다
  ///
  /// In ko, this message translates to:
  /// **'게시물 내용을 입력하세요'**
  String get failurePostContentRequired;

  /// 게시물이 최대 길이를 넘는다
  ///
  /// In ko, this message translates to:
  /// **'게시물은 500자 이하여야 합니다'**
  String get failurePostTooLong;

  /// 사진 첨부 최대 장수를 넘었다
  ///
  /// In ko, this message translates to:
  /// **'사진은 5장까지 첨부할 수 있습니다'**
  String get failurePostImageLimit;

  /// 프로필 사진 업로드에 실패했다
  ///
  /// In ko, this message translates to:
  /// **'프로필 사진을 업로드하지 못했습니다.'**
  String get failureAvatarUploadFailed;

  /// 응답을 해석할 수 없다
  ///
  /// In ko, this message translates to:
  /// **'올바르지 않은 데이터를 받았습니다'**
  String get failureInvalidData;

  /// 감정표현 — 좋아요
  ///
  /// In ko, this message translates to:
  /// **'좋아요'**
  String get reactionLike;

  /// 감정표현 — 싫어요
  ///
  /// In ko, this message translates to:
  /// **'싫어요'**
  String get reactionDislike;

  /// 아바타의 스크린리더 라벨
  ///
  /// In ko, this message translates to:
  /// **'{nickname} 프로필 사진'**
  String avatarSemanticsLabel(String nickname);

  /// 피드 전체 탭
  ///
  /// In ko, this message translates to:
  /// **'전체'**
  String get feedTabAll;

  /// 피드 팔로잉 탭
  ///
  /// In ko, this message translates to:
  /// **'팔로잉'**
  String get feedTabFollowing;

  /// 팔로잉 피드가 비었을 때 안내
  ///
  /// In ko, this message translates to:
  /// **'팔로우한 사람이 없습니다'**
  String get feedFollowingEmptyMessage;

  /// 팔로잉 피드가 비었을 때 보조 설명
  ///
  /// In ko, this message translates to:
  /// **'마음에 드는 사람을 팔로우하면 여기에 글이 모입니다.'**
  String get feedFollowingEmptyDescription;

  /// 팔로잉 탭이 비어 있을 때의 행동 버튼. 누르면 전체 탭으로 옮긴다
  ///
  /// In ko, this message translates to:
  /// **'사람 둘러보기'**
  String get feedFollowingEmptyAction;

  /// 팔로우 버튼
  ///
  /// In ko, this message translates to:
  /// **'팔로우'**
  String get followAction;

  /// 이미 팔로우한 상태의 버튼
  ///
  /// In ko, this message translates to:
  /// **'팔로잉'**
  String get followFollowingAction;

  /// 서로 팔로우 중인 상태의 버튼
  ///
  /// In ko, this message translates to:
  /// **'맞팔로우'**
  String get followMutualAction;

  /// 팔로우 실패
  ///
  /// In ko, this message translates to:
  /// **'팔로우하지 못했습니다'**
  String get followFailed;

  /// 팔로우 해제 실패
  ///
  /// In ko, this message translates to:
  /// **'팔로우를 해제하지 못했습니다'**
  String get followUnfollowFailed;

  /// 프로필의 팔로워 수 라벨
  ///
  /// In ko, this message translates to:
  /// **'팔로워'**
  String get followFollowersLabel;

  /// 프로필의 팔로잉 수 라벨
  ///
  /// In ko, this message translates to:
  /// **'팔로잉'**
  String get followFollowingsLabel;

  /// 팔로워 목록 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'팔로워'**
  String get followFollowersTitle;

  /// 팔로잉 목록 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'팔로잉'**
  String get followFollowingsTitle;

  /// 팔로워 목록이 비었을 때
  ///
  /// In ko, this message translates to:
  /// **'아직 팔로워가 없습니다'**
  String get followFollowersEmpty;

  /// 팔로잉 목록이 비었을 때
  ///
  /// In ko, this message translates to:
  /// **'아직 팔로우한 사람이 없습니다'**
  String get followFollowingsEmpty;

  /// 팔로우 목록 조회 실패
  ///
  /// In ko, this message translates to:
  /// **'목록을 불러오지 못했습니다'**
  String get followListLoadFailed;

  /// 팔로우 조회에 사용자 id 가 없다
  ///
  /// In ko, this message translates to:
  /// **'사용자 식별자가 필요합니다'**
  String get failureFollowUserIdRequired;

  /// 팔로우 목록 조회 범위 오류
  ///
  /// In ko, this message translates to:
  /// **'올바른 팔로우 조회 범위가 아닙니다'**
  String get failureFollowRangeInvalid;

  /// 팔로우 목록 커서 오류
  ///
  /// In ko, this message translates to:
  /// **'잘못된 팔로우 커서입니다'**
  String get failureFollowCursorInvalid;

  /// 차단 관계라 팔로우가 거부됐다. 방향을 밝히지 않는다
  ///
  /// In ko, this message translates to:
  /// **'지금은 팔로우할 수 없습니다'**
  String get failureFollowBlocked;

  /// DB 트리거 — 채팅방 정원이 찼다
  ///
  /// In ko, this message translates to:
  /// **'정원이 가득 찬 방입니다'**
  String get failureRoomFull;

  /// DB 트리거 — 입장하려는 방이 없다
  ///
  /// In ko, this message translates to:
  /// **'없는 방입니다'**
  String get failureRoomNotFound;

  /// DB 트리거 — 차단 관계 등으로 DM 방 개설이 거부됐다
  ///
  /// In ko, this message translates to:
  /// **'대화를 시작할 수 없습니다'**
  String get failureDirectChatNotAllowed;

  /// DB 트리거 — open_direct_room 의 partner_id 가 본인이다
  ///
  /// In ko, this message translates to:
  /// **'자기 자신과는 대화할 수 없습니다'**
  String get failureDirectChatSelfNotAllowed;

  /// DB 트리거 — 차단 관계 등으로 메시지 전송이 거부됐다
  ///
  /// In ko, this message translates to:
  /// **'메시지를 보낼 수 없습니다'**
  String get failureChatSendNotAllowed;

  /// DB 트리거 — 내 채팅 메시지는 신고할 수 없다
  ///
  /// In ko, this message translates to:
  /// **'내 메시지는 신고할 수 없습니다'**
  String get failureReportOwnMessageNotAllowed;

  /// trade RPC — 사용자당 진행 중인 판은 1개만 허용된다
  ///
  /// In ko, this message translates to:
  /// **'진행 중인 판이 있습니다'**
  String get failureTradeSessionAlreadyActive;

  /// trade RPC — 남의 진행 중 판이거나 없는 id. 존재 여부를 밝히지 않는다
  ///
  /// In ko, this message translates to:
  /// **'판을 찾을 수 없습니다'**
  String get failureTradeSessionNotFound;

  /// trade RPC — 이미 종료된 판에 매매·advance 를 시도했다
  ///
  /// In ko, this message translates to:
  /// **'이미 끝난 판입니다'**
  String get failureTradeSessionFinished;

  /// trade RPC — 매수에 필요한 현금이 부족하다
  ///
  /// In ko, this message translates to:
  /// **'잔고가 부족합니다'**
  String get failureTradeInsufficientCash;

  /// trade RPC — 매도하려는 수량이 보유량을 초과한다
  ///
  /// In ko, this message translates to:
  /// **'보유 수량이 부족합니다'**
  String get failureTradeInsufficientQuantity;

  /// trade RPC — 주문 수량이 0 이하다
  ///
  /// In ko, this message translates to:
  /// **'수량은 0보다 커야 합니다'**
  String get failureTradeQuantityInvalid;

  /// trade RPC — 진행 중인 판은 피드에 공유할 수 없다
  ///
  /// In ko, this message translates to:
  /// **'끝난 판만 공유할 수 있습니다'**
  String get failureTradeSessionNotShareable;

  /// 통근 경로 검색 — 집 또는 회사 역이 아직 설정되지 않았을 때
  ///
  /// In ko, this message translates to:
  /// **'집과 회사 역을 먼저 설정해 주세요'**
  String get failureCommuteNotConfigured;

  /// 통근 출발지 확인 — 위치 권한이 거부됐거나 영구 거부됐을 때
  ///
  /// In ko, this message translates to:
  /// **'위치 권한을 사용할 수 없습니다'**
  String get failureLocationPermissionDenied;

  /// 통근 출발지 확인 — 기기의 위치 서비스가 꺼져 있을 때
  ///
  /// In ko, this message translates to:
  /// **'위치 서비스가 꺼져 있습니다'**
  String get failureLocationServiceDisabled;

  /// 위치 추적 중 위치 스트림이 오류를 냈을 때
  ///
  /// In ko, this message translates to:
  /// **'위치를 받아 오지 못하고 있습니다'**
  String get failureLocationStreamFailed;

  /// 통근 출발지 확인 — 제한 시간 안에 위치를 받지 못했을 때
  ///
  /// In ko, this message translates to:
  /// **'현재 위치를 가져오지 못했습니다'**
  String get failureLocationTimeout;

  /// 통근 경로 검색 구현이 결과를 만들지 못했을 때
  ///
  /// In ko, this message translates to:
  /// **'통근 경로를 찾지 못했습니다'**
  String get failureRouteSearchFailed;

  /// 모의투자 홈(투자 탭) AppBar 제목
  ///
  /// In ko, this message translates to:
  /// **'모의투자'**
  String get tradeHomeTitle;

  /// 모의투자 홈에서 새 판을 시작하는 버튼
  ///
  /// In ko, this message translates to:
  /// **'새 판 시작'**
  String get tradeStart;

  /// 진행 중인 판으로 돌아가는 카드의 제목
  ///
  /// In ko, this message translates to:
  /// **'이어하기'**
  String get tradeResume;

  /// 진행 중인 판의 진행도 — 현재 step 과 전체 step 수
  ///
  /// In ko, this message translates to:
  /// **'{step} / {total}'**
  String tradeStepOf(int step, int total);

  /// 현금과 보유 수량을 현재가로 평가한 총 자산의 라벨
  ///
  /// In ko, this message translates to:
  /// **'평가액'**
  String get tradeEquity;

  /// 모의투자 홈에서 끝난 판 목록의 섹션 제목
  ///
  /// In ko, this message translates to:
  /// **'지난 판'**
  String get tradePastSessions;

  /// 진행 중인 판도 지난 판도 없을 때의 빈 상태 제목
  ///
  /// In ko, this message translates to:
  /// **'아직 해본 판이 없습니다'**
  String get tradeEmptyTitle;

  /// 모의투자 빈 상태에서 무엇을 하는 기능인지 알려주는 설명
  ///
  /// In ko, this message translates to:
  /// **'과거 시세를 하루씩 넘기며 매매해 보세요'**
  String get tradeEmptyDescription;

  /// 끝난 판의 결과 화면 AppBar 제목
  ///
  /// In ko, this message translates to:
  /// **'결과'**
  String get tradeResultTitle;

  /// 결과 화면 지표 — 초기 자본 대비 수익률
  ///
  /// In ko, this message translates to:
  /// **'수익률'**
  String get tradeReturn;

  /// 결과 화면 지표 — 매매하지 않고 계속 들고만 있었을 때의 수익률
  ///
  /// In ko, this message translates to:
  /// **'보유만 했을 때'**
  String get tradeBuyHold;

  /// 결과 화면 지표 — 평가액 고점 대비 가장 크게 내려간 폭
  ///
  /// In ko, this message translates to:
  /// **'최대낙폭'**
  String get tradeMaxDrawdown;

  /// 결과 화면 지표 — 체결한 주문 수
  ///
  /// In ko, this message translates to:
  /// **'매매 횟수'**
  String get tradeCount;

  /// 매매 횟수 지표의 값 표기
  ///
  /// In ko, this message translates to:
  /// **'{count}회'**
  String tradeCountValue(int count);

  /// 결과 판정 한 줄 — 보유만 했을 때보다 나은 경우. diff 는 부호 없는 퍼센트
  ///
  /// In ko, this message translates to:
  /// **'보유보다 {diff} 나았습니다'**
  String tradeBeatBuyHold(String diff);

  /// 결과 판정 한 줄 — 보유만 했을 때보다 못한 경우. diff 는 부호 없는 퍼센트
  ///
  /// In ko, this message translates to:
  /// **'보유보다 {diff} 못했습니다'**
  String tradeLostToBuyHold(String diff);

  /// 결과 화면을 열었는데 그 판이 아직 진행 중일 때의 안내
  ///
  /// In ko, this message translates to:
  /// **'아직 끝나지 않은 판입니다'**
  String get tradeResultNotReady;

  /// 결과 화면 — 내 판의 결과를 게시물로 올리러 가는 버튼
  ///
  /// In ko, this message translates to:
  /// **'공유하기'**
  String get tradeShare;

  /// 피드의 판 결과 카드 — 매매하지 않고 들고만 있었을 때의 수익률. pct 는 부호 포함 퍼센트
  ///
  /// In ko, this message translates to:
  /// **'보유만 했을 때 {pct}'**
  String tradeCardBuyHold(String pct);

  /// 피드의 판 결과 카드 — 평가액 고점 대비 가장 크게 내려간 폭. pct 는 부호 포함 퍼센트
  ///
  /// In ko, this message translates to:
  /// **'최대낙폭 {pct}'**
  String tradeCardMaxDrawdown(String pct);

  /// 피드의 판 결과 카드 — 그 판에서 체결한 주문 수
  ///
  /// In ko, this message translates to:
  /// **'매매 {count}회'**
  String tradeCardCount(int count);

  /// 판 진행 화면 AppBar 제목
  ///
  /// In ko, this message translates to:
  /// **'모의투자'**
  String get tradeSessionTitle;

  /// 판 진행 화면 더보기 메뉴 — 보유분을 현재가로 팔고 판을 끝낸다
  ///
  /// In ko, this message translates to:
  /// **'청산하고 끝내기'**
  String get tradeFinishNow;

  /// 청산하고 끝내기 확인 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'지금 끝낼까요?'**
  String get tradeFinishConfirmTitle;

  /// 청산하고 끝내기 확인 다이얼로그 본문 — 되돌릴 수 없음을 알린다
  ///
  /// In ko, this message translates to:
  /// **'보유 수량을 현재가로 모두 팔고 결과를 봅니다. 되돌릴 수 없습니다.'**
  String get tradeFinishConfirmMessage;

  /// 판 진행 화면 지표 — 아직 쓰지 않은 현금
  ///
  /// In ko, this message translates to:
  /// **'현금'**
  String get tradeCash;

  /// 판 진행 화면 지표 — 지금 들고 있는 수량
  ///
  /// In ko, this message translates to:
  /// **'보유 수량'**
  String get tradeQuantity;

  /// 판 진행 화면 지표 — 초기 자본 대비 지금까지의 수익률
  ///
  /// In ko, this message translates to:
  /// **'현재 수익률'**
  String get tradeCurrentReturn;

  /// 판 진행 화면 — 현재 봉의 정규화 종가. 단위 없는 지수다
  ///
  /// In ko, this message translates to:
  /// **'현재가'**
  String get tradeCurrentPrice;

  /// 캔들 차트 스크린 리더 설명 — 공개 진행도와 마지막 봉의 현재가
  ///
  /// In ko, this message translates to:
  /// **'총 {totalCount}개 봉 중 {visibleCount}개 공개, 현재가 {currentPrice}'**
  String tradeChartSemantics(
    int visibleCount,
    int totalCount,
    String currentPrice,
  );

  /// 캔들 차트 스크린 리더 설명 — 공개된 봉이 없을 때
  ///
  /// In ko, this message translates to:
  /// **'아직 공개된 봉이 없습니다. 전체 {totalCount}개'**
  String tradeChartEmptySemantics(int totalCount);

  /// 판 진행 화면의 매수 버튼과 매수 주문 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'매수'**
  String get tradeBuy;

  /// 판 진행 화면의 매도 버튼과 매도 주문 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'매도'**
  String get tradeSell;

  /// 판 진행 화면 — 다음 봉으로 넘어가는 버튼
  ///
  /// In ko, this message translates to:
  /// **'다음 날'**
  String get tradeNextDay;

  /// 매수 주문 시트 — 금액을 입력해 수량을 계산하는 방식
  ///
  /// In ko, this message translates to:
  /// **'금액'**
  String get tradeByAmount;

  /// 매수 주문 시트 — 수량을 직접 입력하는 방식
  ///
  /// In ko, this message translates to:
  /// **'수량'**
  String get tradeByQuantity;

  /// 매수 주문 시트 미리보기 — 이 주문으로 사게 될 수량
  ///
  /// In ko, this message translates to:
  /// **'예상 수량'**
  String get tradeExpectedQuantity;

  /// 매도 주문 시트 미리보기 — 수수료를 뺀 뒤 받게 될 금액
  ///
  /// In ko, this message translates to:
  /// **'예상 수령액'**
  String get tradeExpectedProceeds;

  /// 주문 시트 미리보기 — 이 주문에 붙는 수수료
  ///
  /// In ko, this message translates to:
  /// **'수수료'**
  String get tradeFee;

  /// 매수 주문 시트 미리보기 — 주문이 체결된 뒤 남는 현금
  ///
  /// In ko, this message translates to:
  /// **'주문 후 현금'**
  String get tradeRemainingCash;

  /// 매도 주문 시트 미리보기 — 주문이 체결된 뒤 남는 보유 수량
  ///
  /// In ko, this message translates to:
  /// **'주문 후 보유 수량'**
  String get tradeRemainingQuantity;

  /// 주문 시트의 확인 버튼
  ///
  /// In ko, this message translates to:
  /// **'주문하기'**
  String get tradeConfirmOrder;

  /// 주문 시트 — 입력값을 하나의 유한한 숫자로 해석할 수 없을 때 안내
  ///
  /// In ko, this message translates to:
  /// **'올바른 숫자를 입력해 주세요'**
  String get tradeInvalidNumber;

  /// 주문 시트 — 입력값이나 소수 6자리 내림 뒤 수량이 0 이하일 때 안내
  ///
  /// In ko, this message translates to:
  /// **'0보다 큰 값을 입력해 주세요'**
  String get tradeQuantityMustBePositive;

  /// 주문이 성공했을 때의 스낵바
  ///
  /// In ko, this message translates to:
  /// **'주문이 체결됐습니다'**
  String get tradeOrderPlaced;

  /// 주문 시트의 비율 프리셋 버튼 라벨 — 현금 또는 보유 수량의 몇 %인지
  ///
  /// In ko, this message translates to:
  /// **'{pct}%'**
  String tradeFractionLabel(int pct);

  /// 통근 앱 설정 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'통근 설정'**
  String get commuteSettingsTitle;

  /// 통근 앱 설정 화면에서 역 선택을 안내하는 문구
  ///
  /// In ko, this message translates to:
  /// **'집과 회사에서 가까운 역을 선택하세요'**
  String get commuteSettingsDescription;

  /// 통근 앱 설정 화면의 집 기준 역 항목
  ///
  /// In ko, this message translates to:
  /// **'집 역'**
  String get commuteHomeStation;

  /// 통근 앱 설정 화면의 회사 기준 역 항목
  ///
  /// In ko, this message translates to:
  /// **'회사 역'**
  String get commuteWorkStation;

  /// 통근 역이 아직 선택되지 않았을 때의 안내
  ///
  /// In ko, this message translates to:
  /// **'역을 선택해 주세요'**
  String get commuteStationNotSet;

  /// 통근 앱 역 검색 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'역 검색'**
  String get commuteStationSearchTitle;

  /// 통근 앱 역 검색 입력 필드의 힌트
  ///
  /// In ko, this message translates to:
  /// **'역 이름을 입력하세요'**
  String get commuteStationSearchHint;

  /// 통근 앱 역 검색 전의 빈 상태 안내
  ///
  /// In ko, this message translates to:
  /// **'역 이름을 검색해 주세요'**
  String get commuteStationSearchPrompt;

  /// 통근 앱 역 검색 결과가 비었을 때의 안내
  ///
  /// In ko, this message translates to:
  /// **'검색 결과가 없습니다'**
  String get commuteStationSearchEmpty;

  /// 통근 앱 이름과 홈 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'통근 시간'**
  String get commuteAppTitle;

  /// 통근 앱에서 집에서 회사로 가는 방향
  ///
  /// In ko, this message translates to:
  /// **'출근'**
  String get commuteDirectionToWork;

  /// 통근 앱에서 회사에서 집으로 가는 방향
  ///
  /// In ko, this message translates to:
  /// **'퇴근'**
  String get commuteDirectionToHome;

  /// 현재 GPS 위치를 경로 출발지로 썼다는 안내
  ///
  /// In ko, this message translates to:
  /// **'현 위치 기준'**
  String get commuteCurrentLocationOrigin;

  /// 출근 경로에서 GPS 대신 집 역을 썼다는 안내
  ///
  /// In ko, this message translates to:
  /// **'집 기준 · 위치를 못 가져왔어요'**
  String get commuteHomeFallbackOrigin;

  /// 퇴근 경로에서 GPS 대신 회사 역을 썼다는 안내
  ///
  /// In ko, this message translates to:
  /// **'회사 기준 · 위치를 못 가져왔어요'**
  String get commuteWorkFallbackOrigin;

  /// 통근 경로 카드의 지하철 모드 이름
  ///
  /// In ko, this message translates to:
  /// **'지하철'**
  String get commuteModeSubway;

  /// 통근 경로 카드의 버스 모드 이름
  ///
  /// In ko, this message translates to:
  /// **'버스'**
  String get commuteModeBus;

  /// 통근 경로 카드의 최적 조합 모드 이름
  ///
  /// In ko, this message translates to:
  /// **'최적'**
  String get commuteModeBest;

  /// 통근 경로의 총 소요 시간을 분 단위로 표시
  ///
  /// In ko, this message translates to:
  /// **'{minutes}분'**
  String commuteDurationMinutes(int minutes);

  /// 통근 경로의 환승 횟수
  ///
  /// In ko, this message translates to:
  /// **'환승 {count}회'**
  String commuteTransferCount(int count);

  /// 홈에서 집이나 회사 역이 비었을 때의 안내 제목
  ///
  /// In ko, this message translates to:
  /// **'통근 역 설정이 필요해요'**
  String get commuteSettingsRequiredTitle;

  /// 홈에서 통근 설정을 먼저 마치도록 안내하는 설명
  ///
  /// In ko, this message translates to:
  /// **'집과 회사 역을 먼저 선택해 주세요'**
  String get commuteSettingsRequiredDescription;

  /// 통근 설정 화면을 여는 행동 버튼 라벨
  ///
  /// In ko, this message translates to:
  /// **'설정하기'**
  String get commuteOpenSettings;

  /// 통근 홈의 설정 아이콘 접근성 문구
  ///
  /// In ko, this message translates to:
  /// **'통근 설정'**
  String get commuteOpenSettingsTooltip;

  /// 앱 표시 이름 (걷기 외 생활 기능도 담을 예정이라 특정 기능명을 쓰지 않는다)
  ///
  /// In ko, this message translates to:
  /// **'Life Log'**
  String get walkAppTitle;

  /// 오늘 걸음 수 섹션 라벨
  ///
  /// In ko, this message translates to:
  /// **'오늘'**
  String get walkToday;

  /// 걸음 수를 단위와 함께 표시
  ///
  /// In ko, this message translates to:
  /// **'{steps} 걸음'**
  String walkStepsCount(String steps);

  /// 하루 걸음 목표 표시
  ///
  /// In ko, this message translates to:
  /// **'목표 {goal}'**
  String walkGoalOf(String goal);

  /// 목표까지 남은 걸음 수. steps 는 walkStepsCount 로 포맷한 값
  ///
  /// In ko, this message translates to:
  /// **'목표까지 {steps}'**
  String walkGoalRemaining(String steps);

  /// 목표를 넘긴 걸음 수
  ///
  /// In ko, this message translates to:
  /// **'목표보다 {steps} 더 걸었어요'**
  String walkGoalExceeded(String steps);

  /// 목표 달성 라벨
  ///
  /// In ko, this message translates to:
  /// **'달성'**
  String get walkGoalReached;

  /// 기간 중 목표를 달성한 일수
  ///
  /// In ko, this message translates to:
  /// **'달성 {reached}/{total}일'**
  String walkGoalDaysReached(int reached, int total);

  /// 목표 대비 백분율
  ///
  /// In ko, this message translates to:
  /// **'목표 {percent}%'**
  String walkGoalOfPercent(int percent);

  /// 목표 링의 접근성 설명
  ///
  /// In ko, this message translates to:
  /// **'오늘 {steps}, 목표 {goal}의 {percent}%'**
  String walkGoalRingSemantics(String steps, String goal, int percent);

  /// 스크롤로 접힌 오늘 막대의 둘째 줄 — 목표 걸음과 달성 백분율. goal 은 walkStepsCount 로 포맷한 값
  ///
  /// In ko, this message translates to:
  /// **'목표 {goal} · {percent}%'**
  String walkTodayCompactGoal(String goal, int percent);

  /// 접힌 오늘 막대를 눌렀을 때 하는 일(접근성 동작 이름) — 목표 링 카드를 다시 펼친다
  ///
  /// In ko, this message translates to:
  /// **'펼치기'**
  String get walkTodayExpand;

  /// 차트의 목표선 라벨
  ///
  /// In ko, this message translates to:
  /// **'목표'**
  String get walkGoalLine;

  /// 하루 걸음 목표 설정 항목
  ///
  /// In ko, this message translates to:
  /// **'하루 목표'**
  String get walkSettingsStepGoal;

  /// 걷기 설정 — 하루 걸음 목표 묶음의 섹션 머리
  ///
  /// In ko, this message translates to:
  /// **'목표'**
  String get walkSettingsStepGoalSection;

  /// 하루 목표 저장 버튼
  ///
  /// In ko, this message translates to:
  /// **'저장'**
  String get walkSettingsStepGoalSave;

  /// 주간 탭 라벨
  ///
  /// In ko, this message translates to:
  /// **'주간'**
  String get walkTabWeek;

  /// 월간 탭 라벨
  ///
  /// In ko, this message translates to:
  /// **'월간'**
  String get walkTabMonth;

  /// 걷기 탭 안의 둘째 탭 — 주간 · 월간 그래프. 첫 탭은 walkToday
  ///
  /// In ko, this message translates to:
  /// **'기록'**
  String get walkTabHistory;

  /// 기간 합계 걸음 수 라벨
  ///
  /// In ko, this message translates to:
  /// **'합계'**
  String get walkTotalSteps;

  /// 기간 일평균 걸음 수 라벨
  ///
  /// In ko, this message translates to:
  /// **'일평균'**
  String get walkAverageSteps;

  /// 이전 기간으로 이동하는 버튼 라벨
  ///
  /// In ko, this message translates to:
  /// **'이전'**
  String get walkPreviousPeriod;

  /// 다음 기간으로 이동하는 버튼 라벨
  ///
  /// In ko, this message translates to:
  /// **'다음'**
  String get walkNextPeriod;

  /// Health Connect 미설치 안내 제목
  ///
  /// In ko, this message translates to:
  /// **'Health Connect 가 필요해요'**
  String get walkHealthConnectMissing;

  /// Health Connect 미설치 안내 설명
  ///
  /// In ko, this message translates to:
  /// **'폰의 헬스 앱이 기록한 걸음을 Health Connect 에서 읽어요'**
  String get walkHealthConnectMissingDescription;

  /// Health Connect 설치 버튼 라벨
  ///
  /// In ko, this message translates to:
  /// **'설치하기'**
  String get walkInstall;

  /// Health Connect 업데이트 필요 안내 제목
  ///
  /// In ko, this message translates to:
  /// **'Health Connect 를 업데이트해 주세요'**
  String get walkHealthConnectUpdate;

  /// Health Connect 업데이트 버튼 라벨
  ///
  /// In ko, this message translates to:
  /// **'업데이트하기'**
  String get walkUpdate;

  /// 권한 요청 안내 제목
  ///
  /// In ko, this message translates to:
  /// **'걸음 기록을 읽을 권한이 필요해요'**
  String get walkPermissionNeeded;

  /// 권한 요청 안내 설명
  ///
  /// In ko, this message translates to:
  /// **'걸음 수를 읽기만 하고 저장하거나 보내지 않아요'**
  String get walkPermissionDescription;

  /// 권한 요청 버튼 라벨
  ///
  /// In ko, this message translates to:
  /// **'권한 허용'**
  String get walkGrantPermission;

  /// 설정 화면을 여는 버튼 라벨
  ///
  /// In ko, this message translates to:
  /// **'설정 열기'**
  String get walkOpenSettings;

  /// 기록 불러오기 실패 안내 문구
  ///
  /// In ko, this message translates to:
  /// **'기록을 불러오지 못했어요'**
  String get walkLoadFailed;

  /// 라벨 없는 알람의 알림 제목
  ///
  /// In ko, this message translates to:
  /// **'알람'**
  String get walkAlarmDefaultTitle;

  /// 울리는 알람을 끄는 버튼 라벨(알림 · 울림 화면)
  ///
  /// In ko, this message translates to:
  /// **'알람 끄기'**
  String get walkAlarmStop;

  /// 울리는 알람을 스누즈 간격만큼 미루는 버튼 라벨(알림 · 울림 화면). minutes 는 알람별 스누즈 간격(5 · 10 · 15)
  ///
  /// In ko, this message translates to:
  /// **'{minutes}분 뒤 다시 울림'**
  String walkAlarmSnooze(int minutes);

  /// 울리기 30분 전 미리 알림의 제목
  ///
  /// In ko, this message translates to:
  /// **'곧 알람이 울려요'**
  String get walkReminderSoonTitle;

  /// 울리기 30분 전 미리 알림의 본문. time 은 기기 언어의 울릴 시각(오전 7:00), label 은 알람 라벨(없으면 '알람')
  ///
  /// In ko, this message translates to:
  /// **'{time} {label}'**
  String walkReminderSoonBody(String time, String label);

  /// 미리 알림의 액션 — 곧 울릴 회차 하나만 쉰다
  ///
  /// In ko, this message translates to:
  /// **'이번만 끄기'**
  String get walkReminderTurnOffOnce;

  /// 반복 알람이 공휴일에 울릴 때 24시간 전에 띄우는 알림의 제목
  ///
  /// In ko, this message translates to:
  /// **'공휴일에 울리는 알람'**
  String get walkReminderHolidayTitle;

  /// 공휴일 미리 알림의 본문. date 는 기기 언어의 날짜(10월 9일), name 은 공휴일 이름(한글날), time 은 울릴 시각(오전 7:00). 영어 · 일본어는 이름을 쓰지 않는다
  ///
  /// In ko, this message translates to:
  /// **'{date}({name}) {time} 알람이 공휴일에 울려요'**
  String walkReminderHolidayBody(String date, String name, String time);

  /// 공휴일 이름을 모를 때의 공휴일 미리 알림 본문. date 는 날짜, time 은 울릴 시각
  ///
  /// In ko, this message translates to:
  /// **'{date} {time} 알람이 공휴일에 울려요'**
  String walkReminderHolidayBodyNoName(String date, String time);

  /// 공휴일 미리 알림의 액션 — 공휴일 회차 하나를 건너뛴다
  ///
  /// In ko, this message translates to:
  /// **'다음 알람 건너뛰기'**
  String get walkReminderSkip;

  /// 공휴일 미리 알림의 액션 — 그대로 울리도록 알림만 닫는다
  ///
  /// In ko, this message translates to:
  /// **'울리기'**
  String get walkReminderRing;

  /// 알람 편집 화면의 섹션 머리 — 스누즈 · 자동 멈춤 · 미리 알림 묶음
  ///
  /// In ko, this message translates to:
  /// **'울림 설정'**
  String get walkAlarmRingSettings;

  /// 알람 편집 화면의 섹션 머리 — 알람음 · 볼륨 · 점점 커지기 · 무음 모드 묶음
  ///
  /// In ko, this message translates to:
  /// **'소리'**
  String get walkAlarmSoundSettings;

  /// 알람 편집 화면의 켜고 끄는 설정 값(행 보조 글 · 고르기 시트 보기)
  ///
  /// In ko, this message translates to:
  /// **'켬'**
  String get walkAlarmSettingOn;

  /// 알람 편집 화면의 켜고 끄는 설정 값(행 보조 글 · 고르기 시트 보기)
  ///
  /// In ko, this message translates to:
  /// **'끔'**
  String get walkAlarmSettingOff;

  /// 울림 설정 — 볼륨 슬라이더 제목
  ///
  /// In ko, this message translates to:
  /// **'볼륨'**
  String get walkAlarmVolume;

  /// 볼륨 값 표시
  ///
  /// In ko, this message translates to:
  /// **'{percent}%'**
  String walkAlarmPercent(int percent);

  /// 울림 설정 — 소리가 처음엔 작다가 점점 커지는 시간 선택 제목
  ///
  /// In ko, this message translates to:
  /// **'점점 커지기'**
  String get walkAlarmFade;

  /// 점점 커지기 선택지 — 쓰지 않음
  ///
  /// In ko, this message translates to:
  /// **'끔'**
  String get walkAlarmFadeOff;

  /// 초 단위 선택지(점점 커지기)
  ///
  /// In ko, this message translates to:
  /// **'{seconds}초'**
  String walkAlarmSeconds(int seconds);

  /// 울림 설정 — 스누즈 간격 선택 제목
  ///
  /// In ko, this message translates to:
  /// **'스누즈 간격'**
  String get walkAlarmSnoozeInterval;

  /// 울림 설정 — 스누즈 최대 횟수 선택 제목
  ///
  /// In ko, this message translates to:
  /// **'스누즈 횟수'**
  String get walkAlarmSnoozeLimit;

  /// 스누즈 횟수 선택지 — 제한 없음
  ///
  /// In ko, this message translates to:
  /// **'무제한'**
  String get walkAlarmSnoozeUnlimited;

  /// 횟수 선택지(스누즈 횟수)
  ///
  /// In ko, this message translates to:
  /// **'{count}회'**
  String walkAlarmTimes(int count);

  /// 울림 설정 — 울리기 시작해 정한 시간이 지나면 스스로 멈추는 선택 제목
  ///
  /// In ko, this message translates to:
  /// **'자동 멈춤'**
  String get walkAlarmAutoStop;

  /// 자동 멈춤 선택지 — 쓰지 않음
  ///
  /// In ko, this message translates to:
  /// **'안 함'**
  String get walkAlarmAutoStopNever;

  /// 분 단위 선택지(스누즈 간격 · 자동 멈춤)
  ///
  /// In ko, this message translates to:
  /// **'{minutes}분'**
  String walkAlarmMinutes(int minutes);

  /// 울림 설정 — 울리기 30분 전 미리 알림 스위치
  ///
  /// In ko, this message translates to:
  /// **'30분 전에 알려 주기'**
  String get walkAlarmRemindBefore;

  /// 30분 전 미리 알림 스위치 설명
  ///
  /// In ko, this message translates to:
  /// **'알림에서 이번만 끌 수 있어요'**
  String get walkAlarmRemindBeforeHint;

  /// 반복 알람 행을 길게 누르면 뜨는 시트 — 다음 회차 하나를 건너뛴다
  ///
  /// In ko, this message translates to:
  /// **'다음 알람 건너뛰기'**
  String get walkAlarmSkipNext;

  /// 건너뛰기 시트 — 건너뛴 회차를 다시 울리게 한다
  ///
  /// In ko, this message translates to:
  /// **'건너뛰기 취소'**
  String get walkAlarmUnskip;

  /// 다음 회차를 건너뛴 반복 알람 행의 칩
  ///
  /// In ko, this message translates to:
  /// **'건너뜀'**
  String get walkAlarmSkipped;

  /// 다음 울림이 24시간 안 공휴일인 반복 알람 행의 칩(누르면 건너뛰기 시트)
  ///
  /// In ko, this message translates to:
  /// **'공휴일'**
  String get walkAlarmHolidayChip;

  /// 알람 설정(도구 › 알람 ⋮) — 반복 알람이 공휴일에 울리면 하루 전에 알리는 스위치
  ///
  /// In ko, this message translates to:
  /// **'공휴일 미리 알림'**
  String get walkSettingsHolidayReminder;

  /// 알람 설정 — 공휴일 미리 알림 · 공휴일 출처 묶음의 섹션 머리
  ///
  /// In ko, this message translates to:
  /// **'공휴일'**
  String get walkSettingsHolidaySection;

  /// 공휴일 미리 알림 스위치 설명
  ///
  /// In ko, this message translates to:
  /// **'반복 알람이 공휴일에 울리면 하루 전에 알려요'**
  String get walkSettingsHolidayReminderDescription;

  /// 알람 설정(도구 › 알람 ⋮) — 공휴일을 어디서 읽는지 보이는 행 제목
  ///
  /// In ko, this message translates to:
  /// **'공휴일 출처'**
  String get walkSettingsHolidaySource;

  /// 공휴일 출처 — 폰 캘린더의 휴일 캘린더. name 은 캘린더 표시 이름
  ///
  /// In ko, this message translates to:
  /// **'폰 캘린더: {name}'**
  String walkSettingsHolidaySourceDevice(String name);

  /// 공휴일 출처 — 이름을 모르는 폰 캘린더
  ///
  /// In ko, this message translates to:
  /// **'폰 캘린더'**
  String get walkSettingsHolidaySourceDeviceUnnamed;

  /// 공휴일 출처 — 앱에 들어 있는 표. 연도는 그대로(쉼표 없이) 넣는다
  ///
  /// In ko, this message translates to:
  /// **'내장 표 {firstYear}–{lastYear}'**
  String walkSettingsHolidaySourceBundled(String firstYear, String lastYear);

  /// 공휴일 출처 행 — 캘린더 읽기 권한이 허용됨
  ///
  /// In ko, this message translates to:
  /// **'캘린더 허용됨'**
  String get walkSettingsCalendarGranted;

  /// 공휴일 출처 행 — 캘린더 읽기 권한이 없어 내장 표를 쓴다. 누르면 권한을 묻는다
  ///
  /// In ko, this message translates to:
  /// **'캘린더 허용 필요 ›'**
  String get walkSettingsCalendarNeedsPermission;

  /// 기록 탭 상단 탭 — 일기
  ///
  /// In ko, this message translates to:
  /// **'일기'**
  String get walkShellTabDiary;

  /// 기본 스토리의 표시 이름 — 사용자가 이름을 바꾸지 않았을 때
  ///
  /// In ko, this message translates to:
  /// **'일상'**
  String get walkDiaryDailyStoryTitle;

  /// 일기 스토리 동그라미 줄 끝 — 스토리 전체 목록으로 가는 항목
  ///
  /// In ko, this message translates to:
  /// **'모두 보기'**
  String get walkDiarySeeAll;

  /// 모든 스토리 화면 제목 · 일기 탭 ⋮ 메뉴 항목
  ///
  /// In ko, this message translates to:
  /// **'모든 스토리'**
  String get walkDiaryAllStories;

  /// 모든 스토리 화면의 닫힌 스토리 구역 제목
  ///
  /// In ko, this message translates to:
  /// **'지난 스토리'**
  String get walkDiaryPastStories;

  /// 스토리 페이지 머리 — 첫날 첫 조각부터 스토리 뷰어를 연다
  ///
  /// In ko, this message translates to:
  /// **'처음부터 보기'**
  String get walkDiaryPlayFromStart;

  /// 태그 · 장소 모아보기 머리 — 모아보기 소스로 스토리 뷰어를 연다
  ///
  /// In ko, this message translates to:
  /// **'▶ 보기'**
  String get walkDiaryPlay;

  /// 스토리 페이지 머리의 기록 수 · 사진 수
  ///
  /// In ko, this message translates to:
  /// **'기록 {entries} · 사진 {photos}'**
  String walkDiaryStoryStats(int entries, int photos);

  /// 일기 타임라인에 보일 기록이 없을 때 안내
  ///
  /// In ko, this message translates to:
  /// **'아직 기록이 없어요'**
  String get walkDiaryEmpty;

  /// 일기 탭 빈 상태 보조 안내 — 오른쪽 아래 ＋ 버튼
  ///
  /// In ko, this message translates to:
  /// **'＋ 를 눌러 첫 기록을 남겨 보세요'**
  String get walkDiaryEmptyHint;

  /// 일기 날짜 머리 — 오늘
  ///
  /// In ko, this message translates to:
  /// **'오늘'**
  String get walkDiaryToday;

  /// 일기 날짜 머리 — 어제
  ///
  /// In ko, this message translates to:
  /// **'어제'**
  String get walkDiaryYesterday;

  /// 일기 기록 시각 — 1분 안에 올린 기록
  ///
  /// In ko, this message translates to:
  /// **'지금'**
  String get walkDiaryNow;

  /// 일기 스토리 기간 — 아직 닫지 않은 스토리의 끝 자리
  ///
  /// In ko, this message translates to:
  /// **'진행 중'**
  String get walkDiaryOngoing;

  /// 일기 스토리 머리의 기간 — 시작일 ~ 끝난 날(또는 진행 중)
  ///
  /// In ko, this message translates to:
  /// **'{start} ~ {end}'**
  String walkDiaryStoryPeriod(String start, String end);

  /// 일기 피드 카드의 접힌 긴 본문 · 일기 검색의 접힌 결과 묶음을 펼치는 버튼
  ///
  /// In ko, this message translates to:
  /// **'더 보기'**
  String get walkDiaryShowMore;

  /// 일기 기록의 장소 이름 표시
  ///
  /// In ko, this message translates to:
  /// **'📍 {name}'**
  String walkDiaryPlace(String name);

  /// 일기 기록의 해시태그 칩
  ///
  /// In ko, this message translates to:
  /// **'#{name}'**
  String walkDiaryTag(String name);

  /// 일기 기록의 사진 · 영상 중 지금 보이는 순번 / 전체 개수
  ///
  /// In ko, this message translates to:
  /// **'{index}/{count}'**
  String walkDiaryMediaPosition(int index, int count);

  /// 일기 타임라인을 읽지 못했을 때 안내
  ///
  /// In ko, this message translates to:
  /// **'기록을 불러오지 못했어요'**
  String get walkDiaryLoadError;

  /// 알람 목록이 비었을 때 안내
  ///
  /// In ko, this message translates to:
  /// **'알람이 없어요'**
  String get walkAlarmEmpty;

  /// 알람 목록이 비었을 때 보조 설명
  ///
  /// In ko, this message translates to:
  /// **'+ 를 눌러 기상 알람을 추가하세요'**
  String get walkAlarmEmptyDescription;

  /// 알람 목록 아래 보조 설명 — 행 길게 누르기 메뉴 안내
  ///
  /// In ko, this message translates to:
  /// **'알람을 길게 누르면 복제 · 건너뛰기 · 삭제할 수 있어요'**
  String get walkAlarmLongPressHint;

  /// 알람음 선택 화면 — 시스템 기본음 구역 제목
  ///
  /// In ko, this message translates to:
  /// **'기본'**
  String get walkAlarmSoundDefaultSection;

  /// 새 알람 버튼(FAB) 툴팁
  ///
  /// In ko, this message translates to:
  /// **'알람 추가'**
  String get walkAlarmAdd;

  /// 알람 목록 맨 위 요약 카드 머리
  ///
  /// In ko, this message translates to:
  /// **'다음 알람'**
  String get walkAlarmNextTitle;

  /// 요약 카드 · 알람 행 — 다음 울림까지 남은 시간
  ///
  /// In ko, this message translates to:
  /// **'{duration} 뒤'**
  String walkAlarmIn(String duration);

  /// 요약 카드 — 알람은 있지만 모두 꺼졌을 때
  ///
  /// In ko, this message translates to:
  /// **'켜진 알람이 없어요'**
  String get walkAlarmNoneEnabled;

  /// 요약 카드 — 켜진 알람은 있는데 실제로 걸린 예약이 없을 때(권한 거부 등)
  ///
  /// In ko, this message translates to:
  /// **'예약된 알람이 없어요'**
  String get walkAlarmNoneScheduled;

  /// 요약 카드 둘째 줄 — 예약이 없는 이유가 대개 권한임을 알린다
  ///
  /// In ko, this message translates to:
  /// **'권한을 확인하세요'**
  String get walkAlarmNoneScheduledHint;

  /// 알람 탭 — 저장된 알람 목록을 읽지 못했을 때
  ///
  /// In ko, this message translates to:
  /// **'알람을 불러오지 못했어요'**
  String get walkAlarmLoadFailed;

  /// 요약 카드 날짜 — 오늘 울릴 때
  ///
  /// In ko, this message translates to:
  /// **'오늘'**
  String get walkAlarmDayToday;

  /// 요약 카드 날짜 — 내일 울릴 때
  ///
  /// In ko, this message translates to:
  /// **'내일'**
  String get walkAlarmDayTomorrow;

  /// 알람 저장 · 켜기 뒤 스낵바 — 울릴 때까지 남은 시간
  ///
  /// In ko, this message translates to:
  /// **'{duration} 뒤에 울려요'**
  String walkAlarmRingsIn(String duration);

  /// 알람 저장 · 켜기 뒤 스낵바 — 쉬는 기간 안의 회차뿐이라 울리지 않을 때
  ///
  /// In ko, this message translates to:
  /// **'쉬는 기간이라 울리지 않아요'**
  String get walkAlarmSavedPausedOut;

  /// 알람 목록 — 쉬는 기간 때문에 예약이 없는 알람 행의 표시(한 번 알람은 `한 번 · 쉬는 중`)
  ///
  /// In ko, this message translates to:
  /// **'쉬는 중'**
  String get walkAlarmPausedOutRow;

  /// 남은 시간 — 분만
  ///
  /// In ko, this message translates to:
  /// **'{minutes}분'**
  String walkAlarmDurationMinutes(int minutes);

  /// 남은 시간 — 시간만(분이 0)
  ///
  /// In ko, this message translates to:
  /// **'{hours}시간'**
  String walkAlarmDurationHours(int hours);

  /// 남은 시간 — 시간과 분
  ///
  /// In ko, this message translates to:
  /// **'{hours}시간 {minutes}분'**
  String walkAlarmDurationHoursMinutes(int hours, int minutes);

  /// 남은 시간 — 하루 이상, 시간이 0
  ///
  /// In ko, this message translates to:
  /// **'{days}일'**
  String walkAlarmDurationDays(int days);

  /// 남은 시간 — 하루 이상(분은 생략)
  ///
  /// In ko, this message translates to:
  /// **'{days}일 {hours}시간'**
  String walkAlarmDurationDaysHours(int days, int hours);

  /// 알림 · 정확한 알람 권한이 없을 때 목록 위 경고
  ///
  /// In ko, this message translates to:
  /// **'알람이 울리지 않을 수 있어요'**
  String get walkAlarmPermissionWarning;

  /// 권한 경고의 보조 설명 — 누르면 알람 설정 화면이 열린다
  ///
  /// In ko, this message translates to:
  /// **'알람 설정에서 권한을 확인하세요'**
  String get walkAlarmPermissionWarningAction;

  /// 반복 요약 — 7일 모두
  ///
  /// In ko, this message translates to:
  /// **'매일'**
  String get walkAlarmRepeatDaily;

  /// 반복 요약 — 월~금
  ///
  /// In ko, this message translates to:
  /// **'평일'**
  String get walkAlarmRepeatWeekdays;

  /// 반복 요약 — 토 · 일
  ///
  /// In ko, this message translates to:
  /// **'주말'**
  String get walkAlarmRepeatWeekends;

  /// 반복 요약 — 반복 없음(한 번 울리고 꺼짐)
  ///
  /// In ko, this message translates to:
  /// **'1회'**
  String get walkAlarmRepeatOnce;

  /// 기존 알람 편집 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'알람 수정'**
  String get walkAlarmEdit;

  /// 편집 화면 알람음 줄 · 알람음 선택 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'알람음'**
  String get walkAlarmSound;

  /// 기기의 기본 알람음 이름
  ///
  /// In ko, this message translates to:
  /// **'시스템 기본'**
  String get walkAlarmSoundSystem;

  /// 알람음 선택 화면 — 앱 내장음 구역 제목
  ///
  /// In ko, this message translates to:
  /// **'앱 소리'**
  String get walkAlarmSoundBundledSection;

  /// 알람음 선택 화면 — 기기 알람음 구역 제목
  ///
  /// In ko, this message translates to:
  /// **'기기 알람음'**
  String get walkAlarmSoundDeviceSection;

  /// 앱 내장음 — 기존 비프음 이름
  ///
  /// In ko, this message translates to:
  /// **'비프'**
  String get walkAlarmSoundBeep;

  /// 앱 내장음 — 아침 차임(새 알람 기본) 이름
  ///
  /// In ko, this message translates to:
  /// **'아침 차임'**
  String get walkAlarmSoundMorning;

  /// 앱 내장음 — 마림바 이름
  ///
  /// In ko, this message translates to:
  /// **'마림바'**
  String get walkAlarmSoundMarimba;

  /// 앱 내장음 — 클래식 벨 이름
  ///
  /// In ko, this message translates to:
  /// **'클래식 벨'**
  String get walkAlarmSoundClassic;

  /// 앱 내장음 — 새소리 이름
  ///
  /// In ko, this message translates to:
  /// **'새소리'**
  String get walkAlarmSoundBirds;

  /// 알람음 선택 화면 아래 확인 버튼
  ///
  /// In ko, this message translates to:
  /// **'선택'**
  String get walkAlarmSoundSelect;

  /// 기기 알람음 목록을 읽지 못했거나 비었을 때 구역 안내
  ///
  /// In ko, this message translates to:
  /// **'기기 알람음을 불러오지 못했어요'**
  String get walkAlarmSoundDeviceUnavailable;

  /// 기기 알람음 복사 · 검증 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'이 알람음을 쓸 수 없어요'**
  String get walkAlarmSoundImportFailed;

  /// 알람음 선택 화면의 내 파일 구역 제목
  ///
  /// In ko, this message translates to:
  /// **'내 파일'**
  String get walkAlarmSoundFileSection;

  /// 기기의 오디오 파일을 골라 알람음으로 쓰는 줄
  ///
  /// In ko, this message translates to:
  /// **'파일에서 고르기'**
  String get walkAlarmSoundPickFile;

  /// 고른 파일 이름이 비었을 때의 표시 이름
  ///
  /// In ko, this message translates to:
  /// **'내 파일'**
  String get walkAlarmSoundFileDefaultTitle;

  /// 고른 파일이 너무 크거나 재생할 수 없을 때 스낵바
  ///
  /// In ko, this message translates to:
  /// **'이 파일은 알람음으로 쓸 수 없어요'**
  String get walkAlarmSoundFileFailed;

  /// 알람 메뉴에서 확인 없이 지운 뒤 스낵바. 연달아 지우면 개수를 센다
  ///
  /// In ko, this message translates to:
  /// **'{count, plural, =1{알람을 삭제했어요} other{알람 {count}개를 삭제했어요}}'**
  String walkAlarmDeleted(int count);

  /// 알람 삭제 스낵바의 되돌리기 버튼
  ///
  /// In ko, this message translates to:
  /// **'되돌리기'**
  String get walkAlarmUndo;

  /// 지운 알람을 되돌린 뒤 스낵바
  ///
  /// In ko, this message translates to:
  /// **'{count, plural, =1{알람을 되돌렸어요} other{알람 {count}개를 되돌렸어요}}'**
  String walkAlarmRestored(int count);

  /// 되돌리는 사이 한 번 알람의 시각이 지났을 때 경고 스낵바
  ///
  /// In ko, this message translates to:
  /// **'울릴 시각이 지난 알람은 꺼진 채로 되돌렸어요'**
  String get walkAlarmRestoredExpired;

  /// 알람은 목록에 돌아왔지만 울림 예약이 실패했을 때 오류 스낵바
  ///
  /// In ko, this message translates to:
  /// **'알람은 되돌렸지만 예약하지 못했어요. 앱을 다시 열면 다시 예약해요'**
  String get walkAlarmRestoredUnscheduled;

  /// 지운 알람을 되돌리지 못했을 때 오류 스낵바(다시 시도 버튼)
  ///
  /// In ko, this message translates to:
  /// **'알람을 되돌리지 못했어요'**
  String get walkAlarmRestoreFailed;

  /// 알람 메뉴 시트 · 편집 화면 앱바 메뉴의 알람 복제 항목
  ///
  /// In ko, this message translates to:
  /// **'복제'**
  String get walkAlarmDuplicate;

  /// 알람 탭 앱바 쉬기 아이콘 툴팁 · 쉬기 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'알람 쉬기'**
  String get walkAlarmPause;

  /// 쉬기 시트 안내 — 기간 동안 모든 알람이 빠지고 스위치는 그대로
  ///
  /// In ko, this message translates to:
  /// **'고른 기간에는 모든 알람이 울리지 않아요. 스위치는 그대로예요.'**
  String get walkAlarmPauseDescription;

  /// 쉬기 시트 빠른 기간 — 오늘 하루
  ///
  /// In ko, this message translates to:
  /// **'오늘만'**
  String get walkAlarmPauseToday;

  /// 쉬기 시트 빠른 기간 — 오늘부터 내일까지
  ///
  /// In ko, this message translates to:
  /// **'내일까지'**
  String get walkAlarmPauseUntilTomorrow;

  /// 쉬기 시트 빠른 기간 — 이번 토 · 일
  ///
  /// In ko, this message translates to:
  /// **'이번 주말'**
  String get walkAlarmPauseWeekend;

  /// 쉬기 시트 — 기간 달력을 여는 항목
  ///
  /// In ko, this message translates to:
  /// **'날짜 고르기'**
  String get walkAlarmPausePickDates;

  /// 알람 탭 쉬는 중 배너 — 이미 쉬기 시작했을 때. until 은 '10월 12일 (월)' 같은 날
  ///
  /// In ko, this message translates to:
  /// **'{until}까지 알람을 쉬어요'**
  String walkAlarmPausedUntil(String until);

  /// 알람 탭 쉬는 중 배너 — 시작 날이 아직 오지 않았을 때
  ///
  /// In ko, this message translates to:
  /// **'{from}부터 {until}까지 알람을 쉬어요'**
  String walkAlarmPausedRange(String from, String until);

  /// 쉬는 중 배너 버튼 — 쉬는 기간을 지운다
  ///
  /// In ko, this message translates to:
  /// **'그만 쉬기'**
  String get walkAlarmPauseStop;

  /// 알람 탭 앱바 기록 아이콘 툴팁 · 울림 기록 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'울림 기록'**
  String get walkAlarmHistory;

  /// 울림 기록 화면 — 최근 30일 기록이 없을 때 제목
  ///
  /// In ko, this message translates to:
  /// **'아직 기록이 없어요'**
  String get walkAlarmHistoryEmpty;

  /// 울림 기록 화면 — 빈 상태 설명
  ///
  /// In ko, this message translates to:
  /// **'알람이 울리고 꺼지면 여기에 30일 동안 남아요'**
  String get walkAlarmHistoryEmptyHint;

  /// 울림 기록 화면 — 읽기 실패
  ///
  /// In ko, this message translates to:
  /// **'기록을 불러오지 못했어요'**
  String get walkAlarmHistoryLoadFailed;

  /// 울림 기록 한 줄 — 처음 울린 시각. time 은 '오전 7:00'
  ///
  /// In ko, this message translates to:
  /// **'{time} 울림'**
  String walkAlarmHistoryRang(String time);

  /// 울림 기록 한 줄 — 그 회차에서 스누즈한 횟수
  ///
  /// In ko, this message translates to:
  /// **'스누즈 {count}번'**
  String walkAlarmHistorySnoozes(int count);

  /// 울림 기록 한 줄 — 사용자가 끈 시각
  ///
  /// In ko, this message translates to:
  /// **'{time} 끔'**
  String walkAlarmHistoryStopped(String time);

  /// 울림 기록 한 줄 — 자동 멈춤 설정으로 스스로 멈춘 시각
  ///
  /// In ko, this message translates to:
  /// **'{time} 자동 멈춤'**
  String walkAlarmHistoryAutoStopped(String time);

  /// 울림 기록 — 지금은 지운 알람의 회차 제목
  ///
  /// In ko, this message translates to:
  /// **'지운 알람'**
  String get walkAlarmHistoryDeleted;

  /// 알람 저장 · 삭제 · 켜기 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'알람을 저장하지 못했어요'**
  String get walkAlarmSaveFailed;

  /// 알람 종류 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'어떤 알람을 만들까요'**
  String get walkAlarmKindTitle;

  /// 알람 종류 시트 — 한 번 울리는 알람
  ///
  /// In ko, this message translates to:
  /// **'한 번'**
  String get walkAlarmKindOneShot;

  /// 알람 종류 시트 — 한 번 알람 설명
  ///
  /// In ko, this message translates to:
  /// **'지금부터 얼마 뒤에 울려요'**
  String get walkAlarmKindOneShotHint;

  /// 알람 종류 시트 — 요일마다 울리는 알람
  ///
  /// In ko, this message translates to:
  /// **'반복'**
  String get walkAlarmKindRepeat;

  /// 알람 종류 시트 — 반복 알람 설명
  ///
  /// In ko, this message translates to:
  /// **'정한 요일마다 울려요'**
  String get walkAlarmKindRepeatHint;

  /// 새 한 번 알람 편집 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'한 번 알람'**
  String get walkAlarmNewOneShot;

  /// 새 반복 알람 편집 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'반복 알람'**
  String get walkAlarmNewRepeat;

  /// 한 번 알람 편집 — 울릴 때까지 남은 시간(큰 글자)
  ///
  /// In ko, this message translates to:
  /// **'{duration} 뒤'**
  String walkAlarmAfter(String duration);

  /// 한 번 알람 편집 — 울릴 시각 칩. 누르면 시각을 직접 고른다
  ///
  /// In ko, this message translates to:
  /// **'{time}에 울림'**
  String walkAlarmRingsAtChip(String time);

  /// 시각 휠 — 시 열 한 칸의 화면 읽기 라벨. 분과 어긋나지 않게 '정각'을 붙이지 않는다
  ///
  /// In ko, this message translates to:
  /// **'{hour}시'**
  String walkAlarmWheelHourSemantics(int hour);

  /// 한 번 알람 편집 — 시간 더하기 버튼
  ///
  /// In ko, this message translates to:
  /// **'+{hours}시간'**
  String walkAlarmAddHour(int hours);

  /// 한 번 알람 편집 — 분 더하기 버튼
  ///
  /// In ko, this message translates to:
  /// **'+{minutes}분'**
  String walkAlarmAddMinutes(int minutes);

  /// 한 번 알람 편집 — 남은 시간을 0 으로
  ///
  /// In ko, this message translates to:
  /// **'초기화'**
  String get walkAlarmReset;

  /// 한 번 알람 편집 — 1분 미만이라 저장할 수 없을 때 안내
  ///
  /// In ko, this message translates to:
  /// **'시간을 더해 주세요'**
  String get walkAlarmNeedTime;

  /// 반복 알람 편집 — 요일이 없어 저장할 수 없을 때 안내
  ///
  /// In ko, this message translates to:
  /// **'요일을 골라 주세요'**
  String get walkAlarmNeedDays;

  /// 한 번 알람 편집 — 시각 휠 시트의 확인 버튼
  ///
  /// In ko, this message translates to:
  /// **'이 시각으로'**
  String get walkAlarmPickTimeConfirm;

  /// 반복 알람 편집 — 빠른 버튼(월~일)
  ///
  /// In ko, this message translates to:
  /// **'매일'**
  String get walkAlarmPresetEveryday;

  /// 반복 알람 편집 — 빠른 버튼(월~금)
  ///
  /// In ko, this message translates to:
  /// **'평일'**
  String get walkAlarmPresetWeekdays;

  /// 반복 알람 편집 — 빠른 버튼(토 · 일)
  ///
  /// In ko, this message translates to:
  /// **'주말'**
  String get walkAlarmPresetWeekend;

  /// 알람 편집 — 제목 입력
  ///
  /// In ko, this message translates to:
  /// **'제목'**
  String get walkAlarmTitle;

  /// 알람 편집 — 제목 입력 힌트
  ///
  /// In ko, this message translates to:
  /// **'예: 출근'**
  String get walkAlarmTitleHint;

  /// 알람 작성 화면 AI로 채우기 입력 칸 안내
  ///
  /// In ko, this message translates to:
  /// **'예: 평일 아침 7시 출근'**
  String get walkAlarmAiFillHint;

  /// 답 말풍선 아래 칩: 채운 새 알람 작성 화면을 연다 — summary 는 라벨 · 시각 · 반복
  ///
  /// In ko, this message translates to:
  /// **'알람 만들기 열기 — {summary}'**
  String walkChatAlarmFormOpen(String summary);

  /// 답 말풍선 아래 칩: 채운 알람을 저장했다(누를 수 없음)
  ///
  /// In ko, this message translates to:
  /// **'저장함 — {summary}'**
  String walkChatAlarmFormSaved(String summary);

  /// 알람 편집 — 무음 모드 체크 줄
  ///
  /// In ko, this message translates to:
  /// **'무음 · 진동 모드에선 진동만'**
  String get walkAlarmSilentWhenMuted;

  /// 알람 편집 — 무음 모드 체크 줄 보조 설명
  ///
  /// In ko, this message translates to:
  /// **'폰이 무음이나 진동 모드면 소리 없이 진동으로 울려요'**
  String get walkAlarmSilentWhenMutedHint;

  /// 알람 목록 — 한 번 알람 행의 남은 시간 줄
  ///
  /// In ko, this message translates to:
  /// **'한 번 · {remaining}'**
  String walkAlarmOneShotRow(String remaining);

  /// 설정 — 권한 섹션 제목
  ///
  /// In ko, this message translates to:
  /// **'권한'**
  String get walkSettingsPermissions;

  /// 설정 — 알림 권한 행
  ///
  /// In ko, this message translates to:
  /// **'알림'**
  String get walkSettingsNotification;

  /// 설정 — 알림 권한 설명
  ///
  /// In ko, this message translates to:
  /// **'알람 알림과 끄기 버튼을 보여줘요'**
  String get walkSettingsNotificationDescription;

  /// 설정 — 정확한 알람(SCHEDULE_EXACT_ALARM) 권한 행
  ///
  /// In ko, this message translates to:
  /// **'정확한 알람'**
  String get walkSettingsExactAlarm;

  /// 설정 — 정확한 알람 권한 설명
  ///
  /// In ko, this message translates to:
  /// **'정한 시각에 정확히 울려요'**
  String get walkSettingsExactAlarmDescription;

  /// 설정 — 전체 화면 알림(USE_FULL_SCREEN_INTENT) 권한 행
  ///
  /// In ko, this message translates to:
  /// **'전체 화면 알림'**
  String get walkSettingsFullScreen;

  /// 설정 — 전체 화면 알림 권한 설명
  ///
  /// In ko, this message translates to:
  /// **'잠금 화면에서 알람 화면을 띄워요'**
  String get walkSettingsFullScreenDescription;

  /// 설정 — Health Connect 권한 행
  ///
  /// In ko, this message translates to:
  /// **'Health Connect'**
  String get walkSettingsHealthConnect;

  /// 설정 — Health Connect 권한 설명
  ///
  /// In ko, this message translates to:
  /// **'걸음 기록을 읽어요'**
  String get walkSettingsHealthConnectDescription;

  /// 권한 상태 — 허용됨
  ///
  /// In ko, this message translates to:
  /// **'허용됨'**
  String get walkSettingsGranted;

  /// 권한 상태 — 거부됨(누르면 설정을 연다)
  ///
  /// In ko, this message translates to:
  /// **'허용 필요 ›'**
  String get walkSettingsNeedsPermission;

  /// Health Connect 상태 — 설치 안 됨
  ///
  /// In ko, this message translates to:
  /// **'설치 필요 ›'**
  String get walkSettingsNeedsInstall;

  /// Health Connect 상태 — 업데이트 필요
  ///
  /// In ko, this message translates to:
  /// **'업데이트 필요 ›'**
  String get walkSettingsNeedsUpdate;

  /// 테마 — 기기 설정을 따름
  ///
  /// In ko, this message translates to:
  /// **'시스템 설정'**
  String get walkSettingsThemeSystem;

  /// 테마 — 밝게
  ///
  /// In ko, this message translates to:
  /// **'라이트'**
  String get walkSettingsThemeLight;

  /// 테마 — 어둡게
  ///
  /// In ko, this message translates to:
  /// **'다크'**
  String get walkSettingsThemeDark;

  /// 산책을 시작하거나 저장할 때 반려견이 한 마리도 선택되지 않았을 때
  ///
  /// In ko, this message translates to:
  /// **'함께 산책한 반려견을 선택해 주세요'**
  String get failureWalkDogRequired;

  /// 산책 추적 중에 새 산책을 시작하려 할 때
  ///
  /// In ko, this message translates to:
  /// **'이미 진행 중인 산책이 있습니다'**
  String get failureWalkTrackingAlreadyActive;

  /// 수정하거나 삭제하려는 산책 기록이 이미 없을 때
  ///
  /// In ko, this message translates to:
  /// **'산책 기록을 찾을 수 없습니다'**
  String get failureWalkNotFound;

  /// 산책이나 반려견 사진을 앱 저장소에 복사하지 못했을 때
  ///
  /// In ko, this message translates to:
  /// **'사진을 저장하지 못했습니다'**
  String get failureWalkPhotoSaveFailed;

  /// 반려견 이름이 비어 있는 채로 저장하려 할 때
  ///
  /// In ko, this message translates to:
  /// **'반려견 이름을 입력해 주세요'**
  String get failureDogNameRequired;

  /// 모닥 쓰기 RPC 가 프로필 · 14세 확인이 없어 거부할 때(profile_required)
  ///
  /// In ko, this message translates to:
  /// **'모닥을 쓰려면 내 정보를 먼저 저장해 주세요'**
  String get failureModakProfileRequired;

  /// 가입할 때 만 14세 이상 확인란을 고르지 않았을 때
  ///
  /// In ko, this message translates to:
  /// **'만 14세 이상만 가입할 수 있어요'**
  String get failureAgeConfirmationRequired;

  /// 관심사 slug 가 modak_interests 에 없을 때(invalid_interest)
  ///
  /// In ko, this message translates to:
  /// **'없는 관심사예요'**
  String get failureInterestInvalid;

  /// 내 정보 관심사를 10개보다 많이 골랐을 때
  ///
  /// In ko, this message translates to:
  /// **'관심사는 10개까지 고를 수 있어요'**
  String get failureInterestLimitExceeded;

  /// 모닥 내 정보 소개가 150자를 넘을 때
  ///
  /// In ko, this message translates to:
  /// **'소개는 150자 이하여야 해요'**
  String get failureModakBioTooLong;

  /// 내 정보 동네가 30자를 넘을 때
  ///
  /// In ko, this message translates to:
  /// **'동네는 30자 이하여야 해요'**
  String get failureRegionTooLong;

  /// 모닥 이름 길이가 맞지 않을 때
  ///
  /// In ko, this message translates to:
  /// **'모닥 이름은 2자 이상 30자 이하여야 해요'**
  String get failureGroupNameLength;

  /// 모닥 소개가 500자를 넘을 때
  ///
  /// In ko, this message translates to:
  /// **'모닥 소개는 500자 이하여야 해요'**
  String get failureGroupDescriptionTooLong;

  /// 모닥 동네가 비었거나 30자를 넘을 때
  ///
  /// In ko, this message translates to:
  /// **'모닥 동네는 1자 이상 30자 이하여야 해요'**
  String get failureGroupRegionLength;

  /// 모닥 관심사를 고르지 않았을 때
  ///
  /// In ko, this message translates to:
  /// **'관심사를 골라 주세요'**
  String get failureGroupInterestRequired;

  /// 모닥 정원이 3~100 밖일 때
  ///
  /// In ko, this message translates to:
  /// **'정원은 3명에서 100명 사이여야 해요'**
  String get failureGroupMemberLimitInvalid;

  /// 모닥 정원을 현재 인원보다 작게 고치려 할 때(limit_below_members)
  ///
  /// In ko, this message translates to:
  /// **'정원을 지금 인원보다 적게 줄일 수 없어요'**
  String get failureGroupLimitBelowMembers;

  /// 정원이 찬 모닥에 들어가려 할 때(group_full)
  ///
  /// In ko, this message translates to:
  /// **'자리가 다 찼어요'**
  String get failureGroupFull;

  /// 닫힌 모닥에 들어가거나 쓰려 할 때(group_closed)
  ///
  /// In ko, this message translates to:
  /// **'닫힌 모닥이에요'**
  String get failureGroupClosed;

  /// 내보내진 모닥에 다시 들어가려 할 때(banned). 내보내졌다는 사실을 드러내지 않는다
  ///
  /// In ko, this message translates to:
  /// **'이 모닥에는 들어갈 수 없어요'**
  String get failureGroupBanned;

  /// 승인제 모닥에 들어가려 할 때(approval_required)
  ///
  /// In ko, this message translates to:
  /// **'승인이 필요한 모닥이에요'**
  String get failureGroupApprovalRequired;

  /// 모닥지기가 나가려 할 때(owner_cannot_leave)
  ///
  /// In ko, this message translates to:
  /// **'모닥지기는 나갈 수 없어요. 모닥을 닫아 주세요'**
  String get failureGroupOwnerCannotLeave;

  /// 멤버가 아닌 사람이 멤버 전용 동작을 할 때(not_member)
  ///
  /// In ko, this message translates to:
  /// **'모닥 멤버만 할 수 있어요'**
  String get failureGroupNotMember;

  /// 모닥지기가 자기 자신을 내보내려 할 때
  ///
  /// In ko, this message translates to:
  /// **'자기 자신은 내보낼 수 없어요'**
  String get failureKickSelfNotAllowed;

  /// 불 지피기 제목 길이가 맞지 않을 때
  ///
  /// In ko, this message translates to:
  /// **'제목은 2자 이상 40자 이하여야 해요'**
  String get failureEventTitleLength;

  /// 불 지피기 설명이 500자를 넘을 때
  ///
  /// In ko, this message translates to:
  /// **'설명은 500자 이하여야 해요'**
  String get failureEventDescriptionTooLong;

  /// 불 지피기 곳이 비었거나 60자를 넘을 때
  ///
  /// In ko, this message translates to:
  /// **'곳은 1자 이상 60자 이하여야 해요'**
  String get failureEventPlaceLength;

  /// 불 지피기 정원이 2~100 밖일 때
  ///
  /// In ko, this message translates to:
  /// **'정원은 2명에서 100명 사이여야 해요'**
  String get failureEventCapacityInvalid;

  /// 불 지피기 시각이 10분 이내이거나 지났을 때
  ///
  /// In ko, this message translates to:
  /// **'시작 시각은 지금부터 10분 뒤 이후여야 해요'**
  String get failureEventStartsTooSoon;

  /// 서버가 지난 시각의 불 지피기를 거부할 때(starts_in_past)
  ///
  /// In ko, this message translates to:
  /// **'이미 지난 시각이에요'**
  String get failureEventStartsInPast;

  /// 정원이 찬 불 지피기에 참여하려 할 때(event_full)
  ///
  /// In ko, this message translates to:
  /// **'자리가 다 찼어요'**
  String get failureEventFull;

  /// 시작한 불 지피기에 참여하거나 취소하려 할 때(event_started)
  ///
  /// In ko, this message translates to:
  /// **'이미 시작한 불이에요'**
  String get failureEventStarted;

  /// 취소된 불 지피기에 참여하려 할 때(event_canceled)
  ///
  /// In ko, this message translates to:
  /// **'꺼진 불이에요'**
  String get failureEventCanceled;

  /// 신고 사유가 기타인데 상세가 비었을 때
  ///
  /// In ko, this message translates to:
  /// **'기타 사유는 내용을 적어 주세요'**
  String get failureReportDetailRequired;

  /// 모닥 대표사진 업로드 실패
  ///
  /// In ko, this message translates to:
  /// **'대표사진을 올리지 못했어요'**
  String get failureGroupCoverUploadFailed;

  /// 고른 사진을 읽거나 줄이지 못했을 때
  ///
  /// In ko, this message translates to:
  /// **'사진을 준비하지 못했어요. 다른 사진을 골라 주세요'**
  String get failureImagePrepareFailed;

  /// 전화번호부 읽기 실패
  ///
  /// In ko, this message translates to:
  /// **'연락처를 읽지 못했어요'**
  String get failureContactsLoadFailed;

  /// 사람 이름이 비었거나 길 때
  ///
  /// In ko, this message translates to:
  /// **'이름을 1~30자로 적어 주세요'**
  String get failurePersonNameLength;

  /// 다른 사람이 쓰는 전화번호
  ///
  /// In ko, this message translates to:
  /// **'이미 등록된 번호예요'**
  String get failurePersonPhoneTaken;

  /// 번호로 볼 수 없는 입력
  ///
  /// In ko, this message translates to:
  /// **'전화번호를 확인해 주세요'**
  String get failurePersonPhoneInvalid;

  /// 기록에 사람이 없을 때
  ///
  /// In ko, this message translates to:
  /// **'누구와 주고받았는지 골라 주세요'**
  String get failureRecordPersonRequired;

  /// 물건 기록의 이름이 비었거나 길 때
  ///
  /// In ko, this message translates to:
  /// **'이름을 1~200자로 적어 주세요'**
  String get failureRecordTitleLength;

  /// 돈 기록에 금액이 없을 때
  ///
  /// In ko, this message translates to:
  /// **'금액을 적어 주세요'**
  String get failureRecordAmountRequired;

  /// 기록 유형 이름 길이
  ///
  /// In ko, this message translates to:
  /// **'유형 이름을 1~12자로 적어 주세요'**
  String get failureRecordTypeNameLength;

  /// 숨긴 유형까지 통틀어 이름이 겹칠 때
  ///
  /// In ko, this message translates to:
  /// **'이미 있는 유형이에요'**
  String get failureRecordTypeNameTaken;

  /// 쓰는 유형 삭제
  ///
  /// In ko, this message translates to:
  /// **'행사가 있는 유형은 지울 수 없어요'**
  String get failureRecordTypeInUse;

  /// 기본 유형 이름 바꾸기 · 삭제
  ///
  /// In ko, this message translates to:
  /// **'기본 유형은 바꾸거나 지울 수 없어요'**
  String get failureRecordTypeBuiltin;

  /// 마지막 보이는 유형 숨기기 · 삭제
  ///
  /// In ko, this message translates to:
  /// **'유형이 하나는 보여야 해요'**
  String get failureRecordTypeLastVisible;

  /// 취향 메모 길이
  ///
  /// In ko, this message translates to:
  /// **'메모를 1~200자로 적어 주세요'**
  String get failureNoteBodyLength;

  /// 아이디어를 두 번 기록할 때
  ///
  /// In ko, this message translates to:
  /// **'이미 기록한 아이디어예요'**
  String get failureIdeaAlreadyRecorded;

  /// 없는 날짜나 미래 연도의 기념일
  ///
  /// In ko, this message translates to:
  /// **'날짜를 확인해 주세요'**
  String get failureOccasionDateInvalid;

  /// 생일이 아닌 기념일의 이름
  ///
  /// In ko, this message translates to:
  /// **'기념일 이름을 1~30자로 적어 주세요'**
  String get failureOccasionTitleRequired;

  /// 생일 중복
  ///
  /// In ko, this message translates to:
  /// **'생일은 한 사람에 하나만 넣을 수 있어요'**
  String get failureOccasionBirthdayTaken;

  /// 주고받기 기록에 금액도 물건도 없을 때
  ///
  /// In ko, this message translates to:
  /// **'금액이나 물건 이름을 적어 주세요'**
  String get failureGiveEntryEmpty;

  /// 주고받기 행사 이름 길이
  ///
  /// In ko, this message translates to:
  /// **'행사 이름을 1~50자로 적어 주세요'**
  String get failureGiveEventTitleLength;

  /// pawlog 앱의 이름. 앱 바와 작업 전환 화면에 쓰인다
  ///
  /// In ko, this message translates to:
  /// **'pawlog'**
  String get pawlogAppTitle;

  /// 반려견 목록 화면 앱 바 제목
  ///
  /// In ko, this message translates to:
  /// **'반려견'**
  String get walkDogListTitle;

  /// 반려견이 한 마리도 없을 때 빈 상태 제목
  ///
  /// In ko, this message translates to:
  /// **'등록된 반려견이 없습니다'**
  String get walkDogListEmptyTitle;

  /// 반려견이 없을 때 등록을 권하는 안내 문구
  ///
  /// In ko, this message translates to:
  /// **'함께 산책할 반려견을 등록해 주세요'**
  String get walkDogListEmptyMessage;

  /// 반려견 등록 화면으로 가는 버튼 라벨
  ///
  /// In ko, this message translates to:
  /// **'반려견 추가'**
  String get walkDogAddAction;

  /// 반려견 등록 화면 앱 바 제목
  ///
  /// In ko, this message translates to:
  /// **'반려견 등록'**
  String get walkDogNewTitle;

  /// 반려견 수정 화면 앱 바 제목
  ///
  /// In ko, this message translates to:
  /// **'반려견 수정'**
  String get walkDogEditTitle;

  /// 반려견 이름 입력란 라벨
  ///
  /// In ko, this message translates to:
  /// **'이름'**
  String get walkDogNameLabel;

  /// 반려견 품종 입력란 라벨
  ///
  /// In ko, this message translates to:
  /// **'품종'**
  String get walkDogBreedLabel;

  /// 반려견 생일 행 라벨
  ///
  /// In ko, this message translates to:
  /// **'생일'**
  String get walkDogBirthdayLabel;

  /// 반려견 생일을 아직 정하지 않았을 때 행에 보이는 문구
  ///
  /// In ko, this message translates to:
  /// **'설정 안 함'**
  String get walkDogBirthdayUnset;

  /// 반려견 사진을 고르는 버튼 라벨
  ///
  /// In ko, this message translates to:
  /// **'사진 변경'**
  String get walkDogPhotoChange;

  /// 반려견 폼 저장 버튼 라벨
  ///
  /// In ko, this message translates to:
  /// **'저장'**
  String get walkDogSaveAction;

  /// 반려견 수정 화면 더보기 메뉴의 삭제 항목 라벨
  ///
  /// In ko, this message translates to:
  /// **'삭제'**
  String get walkDogDeleteAction;

  /// 반려견 삭제 확인 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'반려견을 삭제할까요?'**
  String get walkDogDeleteConfirmTitle;

  /// 반려견 삭제 확인 다이얼로그 본문. 산책 기록은 유지됨을 알린다
  ///
  /// In ko, this message translates to:
  /// **'산책 기록은 남고, 기록에서 이 반려견만 빠집니다.'**
  String get walkDogDeleteConfirmMessage;

  /// 진행 화면 앱바 제목
  ///
  /// In ko, this message translates to:
  /// **'산책 중'**
  String get walkActiveTitle;

  /// 진행 화면에서 반려견을 고르는(시작 전) 동안의 앱바 제목
  ///
  /// In ko, this message translates to:
  /// **'산책 준비'**
  String get walkReadyTitle;

  /// 진행 화면에서 산책에 데려갈 반려견을 고르는 칩 목록의 제목
  ///
  /// In ko, this message translates to:
  /// **'함께 걷는 반려견'**
  String get walkSelectDogs;

  /// 산책 시작 버튼 라벨
  ///
  /// In ko, this message translates to:
  /// **'산책 시작'**
  String get walkStart;

  /// 산책 종료 버튼 · 종료 확인 다이얼로그 확인 버튼 라벨
  ///
  /// In ko, this message translates to:
  /// **'산책 종료'**
  String get walkStop;

  /// 산책 종료 확인 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'산책을 끝낼까요?'**
  String get walkStopConfirmTitle;

  /// 산책 종료 확인 다이얼로그 본문
  ///
  /// In ko, this message translates to:
  /// **'기록을 멈추고 저장 화면으로 이동합니다.'**
  String get walkStopConfirmMessage;

  /// 진행 화면 경과 시간 칸의 라벨
  ///
  /// In ko, this message translates to:
  /// **'시간'**
  String get walkElapsedLabel;

  /// 진행 화면 이동 거리 칸의 라벨
  ///
  /// In ko, this message translates to:
  /// **'거리'**
  String get walkDistanceLabel;

  /// 1 km 미만 거리 표기. meters 는 반올림한 미터
  ///
  /// In ko, this message translates to:
  /// **'{meters} m'**
  String walkDistanceMeters(int meters);

  /// 1 km 이상 거리 표기. km 는 소수 1자리로 포맷한 문자열
  ///
  /// In ko, this message translates to:
  /// **'{km} km'**
  String walkDistanceKm(String km);

  /// 1시간 미만 산책 시간 표기
  ///
  /// In ko, this message translates to:
  /// **'{minutes}분'**
  String walkDurationMinutes(int minutes);

  /// 1분이 안 되는 산책 시간 표기(0분 대신)
  ///
  /// In ko, this message translates to:
  /// **'1분 미만'**
  String get walkDurationUnderMinute;

  /// 분이 0인 1시간 이상 산책 시간 표기
  ///
  /// In ko, this message translates to:
  /// **'{hours}시간'**
  String walkDurationHours(int hours);

  /// 1시간 이상 산책 시간 표기
  ///
  /// In ko, this message translates to:
  /// **'{hours}시간 {minutes}분'**
  String walkDurationHoursMinutes(int hours, int minutes);

  /// Android 포그라운드 서비스 알림 제목
  ///
  /// In ko, this message translates to:
  /// **'산책을 기록하고 있어요'**
  String get walkTrackingNotificationTitle;

  /// Android 포그라운드 서비스 알림 본문
  ///
  /// In ko, this message translates to:
  /// **'앱을 닫아도 경로가 계속 기록됩니다'**
  String get walkTrackingNotificationText;

  /// 산책 시작 화면에서 등록된 반려견이 없을 때 안내 제목
  ///
  /// In ko, this message translates to:
  /// **'먼저 반려견을 등록해 주세요'**
  String get walkActiveNoDogsTitle;

  /// 산책 시작 화면에서 등록된 반려견이 없을 때 안내 본문
  ///
  /// In ko, this message translates to:
  /// **'산책에는 반려견이 한 마리 이상 필요합니다'**
  String get walkActiveNoDogsMessage;

  /// 반려견 등록 화면으로 가는 버튼 라벨
  ///
  /// In ko, this message translates to:
  /// **'반려견 등록하기'**
  String get walkOpenDogsAction;

  /// 위치 권한 거부 실패 안내 아래에 붙는 보조 설명
  ///
  /// In ko, this message translates to:
  /// **'설정에서 위치 권한을 허용한 뒤 다시 시도해 주세요'**
  String get walkLocationDeniedHint;

  /// 추적 중 위치 오류 안내 아래에 붙는 보조 설명
  ///
  /// In ko, this message translates to:
  /// **'산책 기록은 이어집니다. 다시 시도하면 위치를 다시 받아요'**
  String get walkLocationLostHint;

  /// 위치 서비스 꺼짐 실패 안내 아래에 붙는 보조 설명
  ///
  /// In ko, this message translates to:
  /// **'위치 서비스를 켠 뒤 다시 시도해 주세요'**
  String get walkLocationServiceHint;

  /// 위치 서비스가 꺼져 있을 때 기기 위치 설정을 여는 버튼 라벨
  ///
  /// In ko, this message translates to:
  /// **'위치 설정 열기'**
  String get walkOpenLocationSettings;

  /// 추적은 시작했지만 아직 GPS 점이 없을 때 지도 자리에 보이는 문구
  ///
  /// In ko, this message translates to:
  /// **'위치를 찾는 중…'**
  String get walkLocating;

  /// 산책 저장 화면(방금 끝낸 산책) 앱 바 제목
  ///
  /// In ko, this message translates to:
  /// **'산책 저장'**
  String get walkEditNewTitle;

  /// 저장된 산책을 고치는 화면 앱 바 제목
  ///
  /// In ko, this message translates to:
  /// **'산책 수정'**
  String get walkEditTitle;

  /// 산책 메모 입력란 라벨
  ///
  /// In ko, this message translates to:
  /// **'메모'**
  String get walkMemoLabel;

  /// 산책 메모 입력란 힌트
  ///
  /// In ko, this message translates to:
  /// **'오늘 산책은 어땠나요?'**
  String get walkMemoHint;

  /// 산책 사진 절 제목
  ///
  /// In ko, this message translates to:
  /// **'사진'**
  String get walkPhotosLabel;

  /// 사진 띠 끝의 추가 칸 라벨
  ///
  /// In ko, this message translates to:
  /// **'사진 추가'**
  String get walkAddPhoto;

  /// 사진 띠 썸네일의 빼기 버튼 스크린 리더 라벨
  ///
  /// In ko, this message translates to:
  /// **'사진 삭제'**
  String get walkRemovePhoto;

  /// 사진 추가 시트의 앨범 선택 항목
  ///
  /// In ko, this message translates to:
  /// **'앨범에서 고르기'**
  String get walkAddPhotoFromGallery;

  /// 사진 추가 시트의 카메라 촬영 항목
  ///
  /// In ko, this message translates to:
  /// **'카메라로 찍기'**
  String get walkAddPhotoFromCamera;

  /// 사진이 최대 장수에 닿았을 때 추가 칸 대신 보이는 안내
  ///
  /// In ko, this message translates to:
  /// **'사진은 최대 10장까지 붙일 수 있어요'**
  String get walkPhotoLimitReached;

  /// 방금 끝낸 산책을 저장하지 않고 버리는 버튼과 확인 버튼 라벨
  ///
  /// In ko, this message translates to:
  /// **'버리기'**
  String get walkDiscard;

  /// 산책 버리기 확인 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'이 산책을 버릴까요?'**
  String get walkDiscardConfirmTitle;

  /// 산책 버리기 확인 다이얼로그 본문
  ///
  /// In ko, this message translates to:
  /// **'경로와 붙인 사진이 모두 지워집니다.'**
  String get walkDiscardConfirmMessage;

  /// 저장 화면에 들어왔지만 끝난 산책 세션이 없을 때 안내
  ///
  /// In ko, this message translates to:
  /// **'저장할 산책이 없습니다'**
  String get walkNoSessionToSave;

  /// 저장할 산책이 없을 때 피드로 가는 버튼 라벨
  ///
  /// In ko, this message translates to:
  /// **'피드로 돌아가기'**
  String get walkBackToFeed;

  /// 산책 상세 화면 앱 바 제목
  ///
  /// In ko, this message translates to:
  /// **'산책 기록'**
  String get walkDetailTitle;

  /// 산책 상세 더보기 메뉴의 수정 항목
  ///
  /// In ko, this message translates to:
  /// **'수정'**
  String get walkEdit;

  /// 산책 삭제 확인 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'산책 기록을 삭제할까요?'**
  String get walkDeleteConfirmTitle;

  /// 산책 삭제 확인 다이얼로그 본문
  ///
  /// In ko, this message translates to:
  /// **'경로와 사진이 함께 삭제됩니다.'**
  String get walkDeleteConfirmMessage;

  /// 산책 상세에서 경로 점이 하나도 없을 때 지도 자리 문구
  ///
  /// In ko, this message translates to:
  /// **'기록된 경로가 없습니다'**
  String get walkNoTrack;

  /// 산책 상세의 반려견 절 제목
  ///
  /// In ko, this message translates to:
  /// **'함께한 반려견'**
  String get walkDogsLabel;

  /// 산책 날짜 라벨
  ///
  /// In ko, this message translates to:
  /// **'날짜'**
  String get walkDateLabel;

  /// 피드가 비어 있을 때 안내 제목
  ///
  /// In ko, this message translates to:
  /// **'첫 산책을 시작해 보세요'**
  String get walkFeedEmptyTitle;

  /// 피드가 비어 있을 때 안내 본문
  ///
  /// In ko, this message translates to:
  /// **'산책을 마치면 여기에 기록이 쌓입니다'**
  String get walkFeedEmptyMessage;

  /// 피드가 비어 있지만 산책을 기록 중이거나 저장 전일 때 안내 제목
  ///
  /// In ko, this message translates to:
  /// **'첫 산책이 곧 여기에 보여요'**
  String get walkFeedEmptyActiveTitle;

  /// 피드가 비어 있지만 산책을 기록 중이거나 저장 전일 때 안내 본문
  ///
  /// In ko, this message translates to:
  /// **'위 배너에서 산책을 마치고 저장해 주세요'**
  String get walkFeedEmptyActiveMessage;

  /// 진행 중인 산책으로 돌아가는 피드의 버튼 라벨
  ///
  /// In ko, this message translates to:
  /// **'산책 계속'**
  String get walkContinue;

  /// 피드 상단의 산책 중 배너 문구
  ///
  /// In ko, this message translates to:
  /// **'산책 중이에요 · 눌러서 돌아가기'**
  String get walkInProgressBanner;

  /// 피드 상단의 저장하지 않은 산책 배너 문구
  ///
  /// In ko, this message translates to:
  /// **'저장하지 않은 산책이 있어요 · 눌러서 저장하기'**
  String get walkUnsavedBanner;

  /// 피드 앱 바의 반려견 목록 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'반려견'**
  String get walkOpenDogsTooltip;

  /// 일기 잠금 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'일기가 잠겨 있어요'**
  String get walkLockTitle;

  /// 일기 잠금 화면에서 PIN 입력 안내
  ///
  /// In ko, this message translates to:
  /// **'PIN 4자리를 입력하세요'**
  String get walkLockEnterPin;

  /// 일기 잠금 화면에서 패턴 입력 안내
  ///
  /// In ko, this message translates to:
  /// **'패턴을 그리세요'**
  String get walkLockEnterPattern;

  /// 일기 잠금 해제 시 PIN · 패턴이 틀렸을 때 안내
  ///
  /// In ko, this message translates to:
  /// **'맞지 않아요. 다시 해 보세요'**
  String get walkLockWrong;

  /// 일기 잠금 해제를 5회 틀려 잠시 막혔을 때 남은 초 안내
  ///
  /// In ko, this message translates to:
  /// **'{seconds}초 뒤에 다시 시도할 수 있어요'**
  String walkLockBlocked(int seconds);

  /// 폰 인증 실패로 일기 잠금 해제가 24시간 막혔을 때 남은 시간 안내
  ///
  /// In ko, this message translates to:
  /// **'폰 인증에 실패했어요. {hours}시간 {minutes}분 뒤에 다시 시도할 수 있어요'**
  String walkLockBlockedLong(int hours, int minutes);

  /// 일기 잠금 화면에서 폰 인증으로 PIN · 패턴을 재설정하는 버튼
  ///
  /// In ko, this message translates to:
  /// **'잊어버렸어요'**
  String get walkLockForgot;

  /// 일기 잠금 재설정 시 폰 인증 창에 보이는 이유 문구
  ///
  /// In ko, this message translates to:
  /// **'일기 잠금을 다시 설정하려면 본인 확인이 필요해요'**
  String get walkLockDeviceReason;

  /// 일기 잠금 재설정 시 폰 인증 창을 띄울 수 없을 때 안내
  ///
  /// In ko, this message translates to:
  /// **'지금은 폰 인증을 쓸 수 없어요. 폰 화면 잠금 설정을 확인해 주세요'**
  String get walkLockDeviceUnavailable;

  /// PIN 입력 키패드의 마지막 숫자 지우기 버튼
  ///
  /// In ko, this message translates to:
  /// **'지우기'**
  String get walkLockPinDelete;

  /// 일기 잠금 설정 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'일기 잠금'**
  String get walkLockSetupTitle;

  /// 일기 잠금 설정에서 방식 고르기 안내
  ///
  /// In ko, this message translates to:
  /// **'잠금 방식을 고르세요'**
  String get walkLockSetupChoose;

  /// 일기 잠금 방식 PIN 버튼 라벨
  ///
  /// In ko, this message translates to:
  /// **'PIN 4자리'**
  String get walkLockSetupPin;

  /// 일기 잠금 방식 패턴 버튼 라벨
  ///
  /// In ko, this message translates to:
  /// **'패턴'**
  String get walkLockSetupPattern;

  /// 일기 잠금 설정에서 지금 쓰는 방식 버튼 라벨
  ///
  /// In ko, this message translates to:
  /// **'{method} (사용 중)'**
  String walkLockSetupInUse(String method);

  /// 일기 잠금을 끄는 버튼 라벨
  ///
  /// In ko, this message translates to:
  /// **'잠금 끄기'**
  String get walkLockSetupOff;

  /// 일기 잠금을 끄거나 방식을 바꾸기 전 현재 비밀 확인 안내
  ///
  /// In ko, this message translates to:
  /// **'지금 쓰는 PIN · 패턴을 입력하세요'**
  String get walkLockSetupVerify;

  /// 일기 잠금 새 PIN 첫 입력 안내
  ///
  /// In ko, this message translates to:
  /// **'새 PIN 4자리를 입력하세요'**
  String get walkLockSetupNewPin;

  /// 일기 잠금 새 패턴 첫 입력 안내
  ///
  /// In ko, this message translates to:
  /// **'점 4개 이상을 이어 새 패턴을 그리세요'**
  String get walkLockSetupNewPattern;

  /// 일기 잠금 새 PIN · 패턴 확인 입력 안내
  ///
  /// In ko, this message translates to:
  /// **'확인을 위해 한 번 더 입력하세요'**
  String get walkLockSetupConfirm;

  /// 일기 잠금 확인 입력이 첫 입력과 다를 때 오류
  ///
  /// In ko, this message translates to:
  /// **'처음 입력과 달라요. 처음부터 다시 입력하세요'**
  String get walkLockSetupMismatch;

  /// 일기 잠금 패턴 점이 4개보다 적을 때 오류
  ///
  /// In ko, this message translates to:
  /// **'점을 4개 이상 이어 주세요'**
  String get walkLockSetupTooShort;

  /// 일기 잠금 새 PIN 이 숫자 4자리가 아닐 때 오류
  ///
  /// In ko, this message translates to:
  /// **'숫자 4자리를 입력해 주세요'**
  String get walkLockSetupPinInvalid;

  /// 일기 잠금 켜기 · 끄기 · 방식 변경을 마쳤을 때 알림
  ///
  /// In ko, this message translates to:
  /// **'일기 잠금 설정을 저장했어요'**
  String get walkLockSetupSaved;

  /// 폰에 화면 잠금이 없어 일기 잠금을 켤 수 없을 때 안내
  ///
  /// In ko, this message translates to:
  /// **'폰 화면 잠금을 먼저 설정해야 일기 잠금을 켤 수 있어요'**
  String get walkLockNeedsScreenLock;

  /// 화면 잠금이 없을 때 폰의 화면 잠금 설정 화면을 여는 버튼
  ///
  /// In ko, this message translates to:
  /// **'화면 잠금 설정 열기'**
  String get walkLockOpenScreenLockSettings;

  /// 일기 작성 화면 제목 · 일기 탭의 새 기록 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'새 기록'**
  String get walkDiaryEditorNewTitle;

  /// 일기 기록 수정 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'기록 고치기'**
  String get walkDiaryEditorEditTitle;

  /// 새 일기 기록을 저장하는 버튼
  ///
  /// In ko, this message translates to:
  /// **'올리기'**
  String get walkDiaryEditorPost;

  /// 고친 일기 기록을 저장하는 버튼
  ///
  /// In ko, this message translates to:
  /// **'저장'**
  String get walkDiaryEditorSave;

  /// 일기 작성 화면을 닫는 ✕ 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'닫기'**
  String get walkDiaryEditorClose;

  /// 일기 작성 시각 행 — 시각을 바꾸지 않았을 때. when 은 '10월 10일 (토) 오후 3:24'
  ///
  /// In ko, this message translates to:
  /// **'지금 · {when}'**
  String walkDiaryEditorTimeNow(String when);

  /// 일기 작성 시각 행의 날짜와 시각
  ///
  /// In ko, this message translates to:
  /// **'{date} {time}'**
  String walkDiaryEditorDateTime(String date, String time);

  /// 일기 기록 시각을 바꿨을 때 처음 시각으로 되돌리는 버튼
  ///
  /// In ko, this message translates to:
  /// **'올린 시각으로 되돌리기'**
  String get walkDiaryEditorRevertTime;

  /// 일기 기록 시각 휠 시트의 확인 버튼
  ///
  /// In ko, this message translates to:
  /// **'확인'**
  String get walkDiaryEditorPickTimeConfirm;

  /// 일기 작성 화면에서 지금 위치를 찾는 동안 안내
  ///
  /// In ko, this message translates to:
  /// **'위치를 찾는 중…'**
  String get walkDiaryEditorLocating;

  /// 좌표만 있고 장소 이름을 못 찾았을 때 위치 행 문구
  ///
  /// In ko, this message translates to:
  /// **'이름 없는 위치'**
  String get walkDiaryEditorUnnamedPlace;

  /// 작성 화면: 위치를 첫 사진의 촬영 위치로 잡았을 때 위치 행 보조 글
  ///
  /// In ko, this message translates to:
  /// **'사진을 찍은 곳'**
  String get walkDiaryEditorPhotoPlace;

  /// 일기 작성 화면 위치 행의 ✕ 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'위치 빼기'**
  String get walkDiaryEditorRemoveLocation;

  /// 일기 작성 화면 장소 직접 입력칸 힌트
  ///
  /// In ko, this message translates to:
  /// **'장소 이름'**
  String get walkDiaryEditorPlaceHint;

  /// 일기 작성 화면 스토리 선택 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'스토리 고르기'**
  String get walkDiaryEditorPickStory;

  /// 일기 작성 화면 미디어 썸네일의 ✕ 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'빼기'**
  String get walkDiaryEditorRemoveMedia;

  /// 일기 미디어 추가 시트 — 앨범에서 사진 · 영상 고르기
  ///
  /// In ko, this message translates to:
  /// **'앨범에서 고르기'**
  String get walkDiaryEditorPickGallery;

  /// 일기 미디어 추가 시트 — 카메라로 사진 찍기
  ///
  /// In ko, this message translates to:
  /// **'사진 찍기'**
  String get walkDiaryEditorTakePhoto;

  /// 일기 미디어 추가 시트 — 카메라로 영상 찍기
  ///
  /// In ko, this message translates to:
  /// **'영상 찍기'**
  String get walkDiaryEditorTakeVideo;

  /// 일기 작성 화면 본문 입력칸 힌트
  ///
  /// In ko, this message translates to:
  /// **'오늘 있었던 일을 적어 보세요'**
  String get walkDiaryEditorBodyHint;

  /// 일기 작성 화면 태그 입력칸 힌트
  ///
  /// In ko, this message translates to:
  /// **'태그 추가'**
  String get walkDiaryEditorTagHint;

  /// 일기 작성 중 닫을 때 확인 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'작성을 그만둘까요?'**
  String get walkDiaryEditorDiscardTitle;

  /// 일기 작성 중 닫을 때 확인 다이얼로그 본문
  ///
  /// In ko, this message translates to:
  /// **'쓴 내용은 저장되지 않아요.'**
  String get walkDiaryEditorDiscardContent;

  /// 일기 작성 중 닫을 때 확인 다이얼로그의 버리기 버튼
  ///
  /// In ko, this message translates to:
  /// **'그만두기'**
  String get walkDiaryEditorDiscardConfirm;

  /// 빈 일기 기록을 저장하려 할 때 오류
  ///
  /// In ko, this message translates to:
  /// **'글이나 사진·영상을 넣어 주세요'**
  String get walkDiaryErrorEmptyEntry;

  /// 일기 기록 시각이 미래일 때 오류
  ///
  /// In ko, this message translates to:
  /// **'앞으로의 시각으로는 쓸 수 없어요'**
  String get walkDiaryErrorFutureTime;

  /// 일기 기록 하나에 미디어 개수 제한을 넘었을 때 오류
  ///
  /// In ko, this message translates to:
  /// **'사진·영상은 {max}개까지 넣을 수 있어요'**
  String walkDiaryErrorTooManyMedia(int max);

  /// 일기에 넣으려는 영상이 길이 제한을 넘었을 때 오류
  ///
  /// In ko, this message translates to:
  /// **'{seconds}초 이하 영상만 넣을 수 있어요'**
  String walkDiaryErrorVideoTooLong(int seconds);

  /// 닫힌 스토리로 일기 기록을 저장하려 할 때 오류
  ///
  /// In ko, this message translates to:
  /// **'닫힌 스토리에는 쓸 수 없어요'**
  String get walkDiaryErrorStoryClosed;

  /// 고치려는 일기 기록이 없거나 휴지통에 있을 때 오류
  ///
  /// In ko, this message translates to:
  /// **'기록을 찾을 수 없어요'**
  String get walkDiaryErrorNotFound;

  /// 일기에 고른 사진 · 영상을 열거나 줄이지 못했을 때 오류
  ///
  /// In ko, this message translates to:
  /// **'사진·영상을 불러오지 못했어요'**
  String get walkDiaryErrorMediaProcessing;

  /// 일기: 장소 묶음 이름이 비었을 때
  ///
  /// In ko, this message translates to:
  /// **'장소 이름을 적어 주세요'**
  String get walkDiaryErrorEmptySpotName;

  /// 일기 기록을 저장 · 읽기 중 규칙 밖의 오류가 났을 때
  ///
  /// In ko, this message translates to:
  /// **'저장하지 못했어요. 다시 시도해 주세요'**
  String get walkDiaryErrorSave;

  /// 새 기록을 쓰다 만든 스토리의 기간이 이미 끝나 고를 수 없을 때
  ///
  /// In ko, this message translates to:
  /// **'끝난 스토리라 새 기록을 올릴 수 없어요'**
  String get walkDiaryStoryEndedNotSelectable;

  /// 일기 작성 화면 태그 추천 — 태그 이름과 쓴 기록 수
  ///
  /// In ko, this message translates to:
  /// **'#{name} {count}'**
  String walkDiaryEditorTagSuggestion(String name, int count);

  /// 일기 작성 화면 장소 추천 — 장소 이름과 쓴 기록 수
  ///
  /// In ko, this message translates to:
  /// **'{name} {count}'**
  String walkDiaryEditorPlaceSuggestion(String name, int count);

  /// 스토리 관리 화면의 새 스토리 만들기 버튼 · 만들기 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'새 스토리'**
  String get walkDiaryStoryNew;

  /// 스토리 메뉴의 이름 바꾸기 · 이름 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'이름 바꾸기'**
  String get walkDiaryStoryRename;

  /// 스토리 메뉴의 표지 바꾸기 · 표지 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'표지 바꾸기'**
  String get walkDiaryStoryCover;

  /// 스토리 메뉴의 닫기(보관함으로) 항목
  ///
  /// In ko, this message translates to:
  /// **'닫기'**
  String get walkDiaryStoryClose;

  /// 닫힌 스토리 메뉴의 다시 열기 항목
  ///
  /// In ko, this message translates to:
  /// **'다시 열기'**
  String get walkDiaryStoryReopen;

  /// 스토리 메뉴의 삭제 항목 · 삭제 확인 버튼
  ///
  /// In ko, this message translates to:
  /// **'삭제'**
  String get walkDiaryStoryDelete;

  /// 스토리 삭제 확인 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'\'{title}\' 스토리를 삭제할까요?'**
  String walkDiaryStoryDeleteTitle(String title);

  /// 스토리 삭제 확인 다이얼로그 본문 — 기록은 휴지통, 복원하면 기본 스토리
  ///
  /// In ko, this message translates to:
  /// **'이 스토리의 기록은 휴지통으로 가요. 복원하면 \'일상\'으로 돌아와요.'**
  String get walkDiaryStoryDeleteContent;

  /// 스토리 만들기 · 이름 바꾸기 시트의 제목 입력칸
  ///
  /// In ko, this message translates to:
  /// **'제목'**
  String get walkDiaryStoryTitleLabel;

  /// 스토리 만들기 시트의 시작일 행
  ///
  /// In ko, this message translates to:
  /// **'시작일 {date}'**
  String walkDiaryStoryStart(String date);

  /// 스토리 만들기 시트의 종료일 행(넣었을 때)
  ///
  /// In ko, this message translates to:
  /// **'종료일 {date}'**
  String walkDiaryStoryEnd(String date);

  /// 스토리 만들기 시트의 종료일 행(비었을 때) — 누르면 날짜를 고른다
  ///
  /// In ko, this message translates to:
  /// **'종료일 없음 (진행 중)'**
  String get walkDiaryStoryNoEnd;

  /// 스토리 만들기 시트에서 넣은 종료일을 지우는 버튼
  ///
  /// In ko, this message translates to:
  /// **'종료일 지우기'**
  String get walkDiaryStoryClearEnd;

  /// 스토리 만들기 시트의 확인 버튼
  ///
  /// In ko, this message translates to:
  /// **'만들기'**
  String get walkDiaryStoryCreate;

  /// 스토리 이름 바꾸기 시트의 저장 버튼
  ///
  /// In ko, this message translates to:
  /// **'저장'**
  String get walkDiaryStorySave;

  /// 스토리 닫기 시트 — 지금 시각으로 닫기
  ///
  /// In ko, this message translates to:
  /// **'지금 닫기'**
  String get walkDiaryStoryCloseNow;

  /// 스토리 닫기 시트 — 종료일을 골라 닫기
  ///
  /// In ko, this message translates to:
  /// **'날짜를 골라 닫기'**
  String get walkDiaryStoryCloseOnDate;

  /// 스토리 표지 시트의 자동 표지 항목
  ///
  /// In ko, this message translates to:
  /// **'자동 (가장 최근 사진)'**
  String get walkDiaryStoryCoverAuto;

  /// 스토리 표지 시트 — 고를 사진 · 영상이 없을 때
  ///
  /// In ko, this message translates to:
  /// **'이 스토리에는 아직 사진이 없어요'**
  String get walkDiaryStoryCoverEmpty;

  /// 지난 기간 스토리를 만든 뒤 그 기간의 기본 스토리 기록을 옮기자는 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'이 기간의 \'일상\' 기록을 옮길까요?'**
  String get walkDiaryStoryMoveTitle;

  /// 일상 기록 옮기기 시트의 확인 버튼 — 고른 기록 수
  ///
  /// In ko, this message translates to:
  /// **'{count}개 옮기기'**
  String walkDiaryStoryMoveConfirm(int count);

  /// 일상 기록 옮기기 시트의 건너뛰기 버튼
  ///
  /// In ko, this message translates to:
  /// **'건너뛰기'**
  String get walkDiaryStoryMoveSkip;

  /// 일상 기록을 새 스토리로 옮긴 뒤 알림
  ///
  /// In ko, this message translates to:
  /// **'기록 {count}개를 옮겼어요'**
  String walkDiaryStoryMoved(int count);

  /// 스토리 종료일이 시작일보다 이를 때 오류
  ///
  /// In ko, this message translates to:
  /// **'종료일이 시작일보다 빠를 수 없어요'**
  String get walkDiaryErrorEndBeforeStart;

  /// 기본 스토리(일상)를 닫거나 지우려 할 때 오류
  ///
  /// In ko, this message translates to:
  /// **'기본 스토리는 닫거나 지울 수 없어요'**
  String get walkDiaryErrorDefaultStoryLocked;

  /// 일기 기록 상세 ⋮ 메뉴의 수정 항목
  ///
  /// In ko, this message translates to:
  /// **'수정'**
  String get walkDiaryEntryEdit;

  /// 일기 기록 상세 ⋮ 메뉴의 삭제 항목 · 삭제 확인 버튼
  ///
  /// In ko, this message translates to:
  /// **'삭제'**
  String get walkDiaryEntryDelete;

  /// 일기 기록 삭제 확인 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'기록을 삭제할까요?'**
  String get walkDiaryEntryDeleteTitle;

  /// 일기 기록 삭제 확인 다이얼로그 본문
  ///
  /// In ko, this message translates to:
  /// **'휴지통으로 옮겨요. 휴지통에서 복원할 수 있어요.'**
  String get walkDiaryEntryDeleteContent;

  /// 일기 기록을 휴지통으로 보낸 뒤 알림
  ///
  /// In ko, this message translates to:
  /// **'기록을 휴지통으로 옮겼어요'**
  String get walkDiaryEntryTrashed;

  /// 일기 기록을 휴지통으로 보내지 못했을 때 오류
  ///
  /// In ko, this message translates to:
  /// **'휴지통으로 옮기지 못했어요. 다시 시도해 주세요'**
  String get walkDiaryEntryTrashFailed;

  /// 스토리 뷰어 ⋮ 메뉴의 휴지통으로 보내기 항목(확인 없이, 되돌리기 스낵바)
  ///
  /// In ko, this message translates to:
  /// **'휴지통으로'**
  String get walkDiaryEntryTrash;

  /// 일기 기록 ⋮ 메뉴의 다른 스토리로 옮기기 항목
  ///
  /// In ko, this message translates to:
  /// **'스토리 옮기기'**
  String get walkDiaryEntryMove;

  /// 일기 기록 동작: 장소 묶음 옮기기 · 따로 두기 시트 열기(시트 제목도 같다)
  ///
  /// In ko, this message translates to:
  /// **'장소 정리'**
  String get walkDiaryEntryPlace;

  /// 장소 정리 시트 설명
  ///
  /// In ko, this message translates to:
  /// **'가까운 곳에서 쓴 기록은 한 장소로 묶여요. 다른 장소로 옮기거나 따로 둘 수 있어요.'**
  String get walkDiarySpotSheetDescription;

  /// 장소 정리 시트 · 장소 시트: 기록의 자세한 주소
  ///
  /// In ko, this message translates to:
  /// **'자세한 주소: {address}'**
  String walkDiarySpotAddress(String address);

  /// 장소 정리 시트: 장소 묶음에서 빼기
  ///
  /// In ko, this message translates to:
  /// **'따로 두기'**
  String get walkDiarySpotDetach;

  /// 장소 정리 시트: 따로 두기 설명
  ///
  /// In ko, this message translates to:
  /// **'이 기록만 어느 장소에도 묶지 않아요'**
  String get walkDiarySpotDetachDescription;

  /// 장소 정리 시트: 그 장소까지 거리
  ///
  /// In ko, this message translates to:
  /// **'{meters}m 떨어진 곳'**
  String walkDiarySpotDistance(int meters);

  /// 이름이 아직 없는 장소 묶음
  ///
  /// In ko, this message translates to:
  /// **'이름 없는 곳'**
  String get walkDiarySpotUnnamed;

  /// 장소 정리 성공 스낵바
  ///
  /// In ko, this message translates to:
  /// **'장소를 바꿨어요'**
  String get walkDiarySpotMoved;

  /// 장소 정리 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'장소를 바꾸지 못했어요'**
  String get walkDiarySpotMoveFailed;

  /// 장소 시트: 장소 이름 바꾸기 버튼 · 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'이름 바꾸기'**
  String get walkDiarySpotRename;

  /// 장소 이름 바꾸기 입력 힌트
  ///
  /// In ko, this message translates to:
  /// **'장소 이름'**
  String get walkDiarySpotRenameHint;

  /// 장소 이름 바꾸기 성공 스낵바
  ///
  /// In ko, this message translates to:
  /// **'장소 이름을 바꿨어요. 이 장소의 기록에 모두 보여요'**
  String get walkDiarySpotRenamed;

  /// 장소 이름 바꾸기 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'이름을 바꾸지 못했어요'**
  String get walkDiarySpotRenameFailed;

  /// 장소 정리 시트: 옮길 장소 후보가 없을 때
  ///
  /// In ko, this message translates to:
  /// **'가까운 장소가 없어요'**
  String get walkDiarySpotNoneNearby;

  /// 일기 피드 카드 길게 누르기의 스크린 리더 설명
  ///
  /// In ko, this message translates to:
  /// **'길게 누르면 수정 · 스토리 옮기기 · 휴지통'**
  String get walkDiaryEntryActionsHint;

  /// 일기 기록을 다른 스토리로 옮긴 뒤 알림
  ///
  /// In ko, this message translates to:
  /// **'{story} 스토리로 옮겼어요'**
  String walkDiaryEntryMoved(String story);

  /// 일기 기록을 다른 스토리로 옮기지 못했을 때 오류
  ///
  /// In ko, this message translates to:
  /// **'옮기지 못했어요. 다시 시도해 주세요'**
  String get walkDiaryEntryMoveFailed;

  /// 일기 기록 휴지통 · 옮기기 스낵바의 되돌리기 버튼
  ///
  /// In ko, this message translates to:
  /// **'되돌리기'**
  String get walkDiaryUndo;

  /// 스토리 뷰어 머리 — 스토리 시작일 기준 며칠째
  ///
  /// In ko, this message translates to:
  /// **'{n}일차'**
  String walkDiaryDayNumber(int n);

  /// 스토리 뷰어의 ✕ 닫기 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'닫기'**
  String get walkDiaryViewerClose;

  /// 일기 기록 상세의 날짜와 시각
  ///
  /// In ko, this message translates to:
  /// **'{date} {time}'**
  String walkDiaryEntryDateTime(String date, String time);

  /// 일기 탭 앱바의 검색 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'검색'**
  String get walkDiarySearch;

  /// 일기 검색 화면 입력칸 안내 문구
  ///
  /// In ko, this message translates to:
  /// **'일기 검색'**
  String get walkDiarySearchHint;

  /// 일기 검색 결과 묶음 — 기록 본문에서 찾은 것
  ///
  /// In ko, this message translates to:
  /// **'글'**
  String get walkDiarySearchTabBody;

  /// 일기 검색 결과 묶음 — 이름이 맞는 스토리
  ///
  /// In ko, this message translates to:
  /// **'스토리'**
  String get walkDiarySearchTabStory;

  /// 일기 검색 결과 묶음 — 해시태그
  ///
  /// In ko, this message translates to:
  /// **'해시태그'**
  String get walkDiarySearchTabTag;

  /// 일기 검색 결과 묶음 — 장소
  ///
  /// In ko, this message translates to:
  /// **'장소'**
  String get walkDiarySearchTabPlace;

  /// 일기 검색 화면에서 아직 아무것도 입력하지 않았을 때 안내
  ///
  /// In ko, this message translates to:
  /// **'글 · 스토리 · 해시태그 · 장소에서 찾아요'**
  String get walkDiarySearchPrompt;

  /// 일기 검색 결과 묶음 머리 — 묶음 이름과 결과 개수
  ///
  /// In ko, this message translates to:
  /// **'{name} {count}'**
  String walkDiarySearchSection(String name, int count);

  /// 일기 검색 결과가 없을 때 안내
  ///
  /// In ko, this message translates to:
  /// **'찾는 결과가 없어요'**
  String get walkDiarySearchNoResults;

  /// 일기 검색 결과 · 모아보기의 기록 수
  ///
  /// In ko, this message translates to:
  /// **'기록 {count}개'**
  String walkDiaryEntryCount(int count);

  /// 태그 · 장소 모아보기에 남은 기록이 없을 때(모두 휴지통으로 갔을 때 등) 안내
  ///
  /// In ko, this message translates to:
  /// **'모아 볼 기록이 없어요'**
  String get walkDiaryCollectionEmpty;

  /// 일기 탭 ⋮ 메뉴의 휴지통 항목 · 휴지통 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'휴지통'**
  String get walkDiaryMenuTrash;

  /// 휴지통에 기록이 없을 때 빈 상태 안내
  ///
  /// In ko, this message translates to:
  /// **'휴지통이 비어 있어요'**
  String get walkDiaryTrashEmpty;

  /// 휴지통 기록이 영구 삭제되기까지 남은 일수(1일 이상)
  ///
  /// In ko, this message translates to:
  /// **'{days}일 남음'**
  String walkDiaryTrashDaysLeft(int days);

  /// 휴지통 기록이 오늘 영구 삭제될 때의 표시
  ///
  /// In ko, this message translates to:
  /// **'오늘 삭제돼요'**
  String get walkDiaryTrashDueToday;

  /// 본문이 없는 휴지통 기록의 제목 자리 표시
  ///
  /// In ko, this message translates to:
  /// **'(글 없는 기록)'**
  String get walkDiaryTrashNoBody;

  /// 휴지통 기록 복원 메뉴 항목
  ///
  /// In ko, this message translates to:
  /// **'복원'**
  String get walkDiaryTrashRestore;

  /// 휴지통 기록 영구 삭제 메뉴 항목 · 확인 버튼
  ///
  /// In ko, this message translates to:
  /// **'영구 삭제'**
  String get walkDiaryTrashDeleteForever;

  /// 휴지통 화면 앱바의 비우기 버튼 · 확인 버튼
  ///
  /// In ko, this message translates to:
  /// **'휴지통 비우기'**
  String get walkDiaryTrashEmptyAll;

  /// 휴지통 기록 영구 삭제 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'영구 삭제할까요?'**
  String get walkDiaryTrashPurgeTitle;

  /// 휴지통 기록 영구 삭제 확인 본문
  ///
  /// In ko, this message translates to:
  /// **'되돌릴 수 없어요. 사진과 영상도 함께 지워져요.'**
  String get walkDiaryTrashPurgeContent;

  /// 휴지통 비우기 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'휴지통을 비울까요?'**
  String get walkDiaryTrashEmptyAllTitle;

  /// 휴지통 비우기 확인 본문
  ///
  /// In ko, this message translates to:
  /// **'기록 {count}개가 영구 삭제돼요. 되돌릴 수 없어요.'**
  String walkDiaryTrashEmptyAllContent(int count);

  /// 휴지통 기록을 복원한 뒤 알림
  ///
  /// In ko, this message translates to:
  /// **'기록을 복원했어요'**
  String get walkDiaryTrashRestored;

  /// 휴지통 기록을 영구 삭제한 뒤 알림
  ///
  /// In ko, this message translates to:
  /// **'기록을 영구 삭제했어요'**
  String get walkDiaryTrashPurged;

  /// 휴지통을 비운 뒤 알림
  ///
  /// In ko, this message translates to:
  /// **'휴지통을 비웠어요'**
  String get walkDiaryTrashEmptied;

  /// 휴지통 기록을 복원하지 못했을 때 오류
  ///
  /// In ko, this message translates to:
  /// **'복원하지 못했어요. 다시 시도해 주세요'**
  String get walkDiaryTrashRestoreFailed;

  /// 휴지통 기록을 영구 삭제하거나 휴지통을 비우지 못했을 때 오류
  ///
  /// In ko, this message translates to:
  /// **'삭제하지 못했어요. 다시 시도해 주세요'**
  String get walkDiaryTrashDeleteFailed;

  /// 앱 설정 잠금 행 제목(일기와 물어보기를 함께 잠근다)
  ///
  /// In ko, this message translates to:
  /// **'잠금'**
  String get walkDiarySettingsLock;

  /// 일기 잠금이 꺼져 있을 때 행 오른쪽 문구
  ///
  /// In ko, this message translates to:
  /// **'꺼짐'**
  String get walkDiarySettingsLockOff;

  /// 앱을 떠난 뒤 일기가 다시 잠기기까지의 시간 행 제목
  ///
  /// In ko, this message translates to:
  /// **'다시 잠기는 시간'**
  String get walkDiarySettingsRelock;

  /// 다시 잠기는 시간 선택지: 즉시
  ///
  /// In ko, this message translates to:
  /// **'바로'**
  String get walkDiarySettingsRelockImmediate;

  /// 다시 잠기는 시간 선택지: 30초
  ///
  /// In ko, this message translates to:
  /// **'30초 뒤'**
  String get walkDiarySettingsRelock30s;

  /// 다시 잠기는 시간 선택지: 1분
  ///
  /// In ko, this message translates to:
  /// **'1분 뒤'**
  String get walkDiarySettingsRelock1m;

  /// 다시 잠기는 시간 선택지: 5분
  ///
  /// In ko, this message translates to:
  /// **'5분 뒤'**
  String get walkDiarySettingsRelock5m;

  /// 휴지통 자동 삭제 기간 행 제목
  ///
  /// In ko, this message translates to:
  /// **'휴지통 보관 기간'**
  String get walkDiarySettingsRetention;

  /// 휴지통 보관 기간 선택지: 1일
  ///
  /// In ko, this message translates to:
  /// **'1일'**
  String get walkDiarySettingsRetention1d;

  /// 휴지통 보관 기간 선택지: 7일
  ///
  /// In ko, this message translates to:
  /// **'7일'**
  String get walkDiarySettingsRetention7d;

  /// 휴지통 보관 기간 선택지: 30일
  ///
  /// In ko, this message translates to:
  /// **'30일'**
  String get walkDiarySettingsRetention30d;

  /// 휴지통 보관 기간 선택지: 자동으로 지우지 않음
  ///
  /// In ko, this message translates to:
  /// **'지우지 않음'**
  String get walkDiarySettingsRetentionNever;

  /// 일기가 차지하는 저장 공간 행 제목
  ///
  /// In ko, this message translates to:
  /// **'저장 공간'**
  String get walkDiarySettingsStorage;

  /// 일기 설정 — 휴지통 보관 기간 · 저장 공간 묶음의 섹션 머리
  ///
  /// In ko, this message translates to:
  /// **'보관'**
  String get walkDiarySettingsStorageSection;

  /// 저장 공간 행 본문. size 는 1.2GB 같은 크기
  ///
  /// In ko, this message translates to:
  /// **'사용 중 {size}'**
  String walkDiarySettingsStorageUsage(String size);

  /// 저장 공간 행 부가 설명. trash 는 휴지통이 차지하는 크기
  ///
  /// In ko, this message translates to:
  /// **'사진 {photos}장 · 영상 {videos}개, 휴지통 {trash} 포함'**
  String walkDiarySettingsStorageDetail(int photos, int videos, String trash);

  /// 일기 섹션 맨 아래 안내
  ///
  /// In ko, this message translates to:
  /// **'기록은 이 폰에만 저장돼요. 앱을 지우면 함께 사라져요.'**
  String get walkDiarySettingsLocalOnly;

  /// 통계 화면 앱바 제목
  ///
  /// In ko, this message translates to:
  /// **'산책 통계'**
  String get walkStatsTitle;

  /// 통계 기간 토글 — 주
  ///
  /// In ko, this message translates to:
  /// **'주'**
  String get walkStatsWeek;

  /// 통계 기간 토글 — 월
  ///
  /// In ko, this message translates to:
  /// **'월'**
  String get walkStatsMonth;

  /// 통계 이전 기간 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'이전 기간'**
  String get walkStatsPreviousTooltip;

  /// 통계 다음 기간 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'다음 기간'**
  String get walkStatsNextTooltip;

  /// 통계 요약 — 총 거리 라벨
  ///
  /// In ko, this message translates to:
  /// **'걸은 거리'**
  String get walkStatsDistanceLabel;

  /// 통계 요약 — 총 시간 라벨
  ///
  /// In ko, this message translates to:
  /// **'걸은 시간'**
  String get walkStatsDurationLabel;

  /// 통계 요약 — 산책 횟수 라벨
  ///
  /// In ko, this message translates to:
  /// **'산책'**
  String get walkStatsCountLabel;

  /// 통계 요약 — 산책 횟수 값
  ///
  /// In ko, this message translates to:
  /// **'{count}번'**
  String walkStatsCountValue(int count);

  /// 이번 기간이 지난주보다 길 때. distance 는 차이(WalkFormat.distance)
  ///
  /// In ko, this message translates to:
  /// **'지난주보다 {distance} 더 걸었어요'**
  String walkStatsMoreThanLastWeek(String distance);

  /// 이번 기간이 지난주보다 길지 않을 때 중립 비교. distance 는 지난주 합
  ///
  /// In ko, this message translates to:
  /// **'지난주 {distance}'**
  String walkStatsLastWeek(String distance);

  /// 이번 기간이 지난달보다 길 때. distance 는 차이
  ///
  /// In ko, this message translates to:
  /// **'지난달보다 {distance} 더 걸었어요'**
  String walkStatsMoreThanLastMonth(String distance);

  /// 이번 기간이 지난달보다 길지 않을 때 중립 비교. distance 는 지난달 합
  ///
  /// In ko, this message translates to:
  /// **'지난달 {distance}'**
  String walkStatsLastMonth(String distance);

  /// 막대 한 칸의 접근성 라벨. label 은 요일 또는 일 범위
  ///
  /// In ko, this message translates to:
  /// **'{label} {distance}'**
  String walkStatsBarSemantics(String label, String distance);

  /// 통계 화면 기록 절 제목
  ///
  /// In ko, this message translates to:
  /// **'기록'**
  String get walkStatsRecordsTitle;

  /// 지금 이어지고 있는 연속 산책 일수 라벨
  ///
  /// In ko, this message translates to:
  /// **'연속 산책'**
  String get walkStatsCurrentStreak;

  /// 가장 길게 이어진 연속 산책 일수 라벨
  ///
  /// In ko, this message translates to:
  /// **'최장 연속'**
  String get walkStatsLongestStreak;

  /// 연속 일수 값
  ///
  /// In ko, this message translates to:
  /// **'{count}일'**
  String walkStatsDays(int count);

  /// 거리가 가장 긴 산책 라벨
  ///
  /// In ko, this message translates to:
  /// **'가장 먼 산책'**
  String get walkStatsFarthestWalk;

  /// 시간이 가장 긴 산책 라벨
  ///
  /// In ko, this message translates to:
  /// **'가장 오래 걸은 산책'**
  String get walkStatsLongestWalk;

  /// 산책이 하나도 없을 때 통계 화면 안내 제목
  ///
  /// In ko, this message translates to:
  /// **'아직 통계가 없어요'**
  String get walkStatsEmptyTitle;

  /// 산책이 하나도 없을 때 통계 화면 안내 본문
  ///
  /// In ko, this message translates to:
  /// **'산책을 기록하면 여기에 쌓여요'**
  String get walkStatsEmptyMessage;

  /// 피드 맨 위 이번 주 요약 줄. 탭하면 통계
  ///
  /// In ko, this message translates to:
  /// **'이번 주 {distance} · {count}번'**
  String walkFeedWeekSummary(String distance, int count);

  /// 이번 주 산책이 0건일 때 피드 요약 줄
  ///
  /// In ko, this message translates to:
  /// **'이번 주는 아직 산책 전이에요'**
  String get walkFeedWeekSummaryEmpty;

  /// 산책 진행 화면의 일시정지 보조 버튼
  ///
  /// In ko, this message translates to:
  /// **'일시정지'**
  String get walkPause;

  /// 일시정지 중 산책을 이어 가는 보조 버튼
  ///
  /// In ko, this message translates to:
  /// **'계속 걷기'**
  String get walkUnpause;

  /// 산책 진행 시트에서 멈춘 상태를 알리는 라벨
  ///
  /// In ko, this message translates to:
  /// **'일시정지 중'**
  String get walkPausedLabel;

  /// 피드 맨 위 배너. 산책이 일시정지 중일 때
  ///
  /// In ko, this message translates to:
  /// **'산책을 잠시 멈췄어요'**
  String get walkPausedBanner;

  /// 산책 상세 더보기 메뉴에서 산책 한 건을 GPX 파일로 공유하는 항목
  ///
  /// In ko, this message translates to:
  /// **'GPX로 내보내기'**
  String get walkExportGpx;

  /// 경로 점이 없는 산책을 GPX 로 내보내려 할 때 스낵바
  ///
  /// In ko, this message translates to:
  /// **'경로가 없어 내보낼 수 없어요'**
  String get walkExportNoRoute;

  /// GPX 파일 쓰기 · 공유가 실패했을 때 스낵바
  ///
  /// In ko, this message translates to:
  /// **'내보내지 못했어요'**
  String get walkExportFailed;

  /// 피드 더보기 메뉴에서 모든 기록을 백업 파일로 공유하는 항목
  ///
  /// In ko, this message translates to:
  /// **'백업 내보내기'**
  String get walkBackupExport;

  /// 피드 더보기 메뉴에서 백업 파일을 골라 기록을 합쳐 넣는 항목
  ///
  /// In ko, this message translates to:
  /// **'백업 가져오기'**
  String get walkBackupImport;

  /// 첫 실행 반려견 등록 화면 아래의 백업 가져오기 텍스트 버튼
  ///
  /// In ko, this message translates to:
  /// **'백업에서 가져오기'**
  String get walkBackupImportFromFirstRun;

  /// 백업 파일 만들기 · 공유가 실패했을 때 스낵바
  ///
  /// In ko, this message translates to:
  /// **'백업을 만들지 못했어요'**
  String get walkBackupExportFailed;

  /// 백업에서 새 항목을 가져왔을 때 스낵바
  ///
  /// In ko, this message translates to:
  /// **'반려견 {dogs}마리 · 산책 {walks}개를 가져왔어요'**
  String walkBackupImported(int dogs, int walks);

  /// 백업의 항목이 모두 이미 있을 때 스낵바
  ///
  /// In ko, this message translates to:
  /// **'새로 가져올 기록이 없어요'**
  String get walkBackupNothingNew;

  /// 고른 파일이 읽을 수 있는 pawlog 백업이 아닐 때 스낵바
  ///
  /// In ko, this message translates to:
  /// **'백업 파일을 읽지 못했어요'**
  String get walkBackupInvalid;

  /// 백업을 읽었지만 저장에 실패했을 때 스낵바
  ///
  /// In ko, this message translates to:
  /// **'가져오지 못했어요'**
  String get walkBackupImportFailed;

  /// 피드 앱바 더보기 메뉴 버튼의 툴팁
  ///
  /// In ko, this message translates to:
  /// **'더보기'**
  String get walkFeedMoreTooltip;

  /// 산책 상세 앱바의 빈 별 버튼 툴팁 — 누르면 즐겨찾기에 넣는다
  ///
  /// In ko, this message translates to:
  /// **'즐겨찾기에 추가'**
  String get walkFavoriteAdd;

  /// 산책 상세 앱바의 꽉 찬 별 버튼 툴팁 — 누르면 즐겨찾기에서 뺀다
  ///
  /// In ko, this message translates to:
  /// **'즐겨찾기에서 빼기'**
  String get walkFavoriteRemove;

  /// 피드 더보기 메뉴에서 즐겨찾기한 산책만 보게 거르는 항목
  ///
  /// In ko, this message translates to:
  /// **'즐겨찾기만 보기'**
  String get walkFeedShowFavorites;

  /// 즐겨찾기 필터 중 피드 더보기 메뉴에서 필터를 끄는 항목
  ///
  /// In ko, this message translates to:
  /// **'모든 산책 보기'**
  String get walkFeedShowAll;

  /// 즐겨찾기만 보기 중 결과가 없을 때 안내 제목
  ///
  /// In ko, this message translates to:
  /// **'즐겨찾기한 산책이 없어요'**
  String get walkFeedFavoritesEmptyTitle;

  /// 즐겨찾기만 보기 중 결과가 없을 때 안내 설명
  ///
  /// In ko, this message translates to:
  /// **'산책 상세에서 별을 눌러 보세요'**
  String get walkFeedFavoritesEmptyMessage;

  /// 피드 항목의 즐겨찾기 별 아이콘의 스크린리더 라벨
  ///
  /// In ko, this message translates to:
  /// **'즐겨찾기'**
  String get walkFavoriteLabel;

  /// 모두의 산책 화면 앱바 제목
  ///
  /// In ko, this message translates to:
  /// **'모두의 산책'**
  String get walkSocialTitle;

  /// pawlog 로그인 화면 제목 · 로그인 버튼
  ///
  /// In ko, this message translates to:
  /// **'로그인'**
  String get walkSocialSignIn;

  /// pawlog 가입 모드의 제목 · 가입 버튼
  ///
  /// In ko, this message translates to:
  /// **'가입하기'**
  String get walkSocialSignUp;

  /// 모두의 산책 앱바 더보기의 로그아웃 항목
  ///
  /// In ko, this message translates to:
  /// **'로그아웃'**
  String get walkSocialSignOut;

  /// pawlog 로그인 화면 이메일 입력칸 라벨
  ///
  /// In ko, this message translates to:
  /// **'이메일'**
  String get walkSocialEmail;

  /// pawlog 로그인 화면 비밀번호 입력칸 라벨
  ///
  /// In ko, this message translates to:
  /// **'비밀번호'**
  String get walkSocialPassword;

  /// pawlog 가입 모드의 닉네임 입력칸 라벨
  ///
  /// In ko, this message translates to:
  /// **'닉네임'**
  String get walkSocialNickname;

  /// 로그인 모드에서 가입 모드로 바꾸는 글자 버튼
  ///
  /// In ko, this message translates to:
  /// **'처음이면 가입하기'**
  String get walkSocialSwitchToSignUp;

  /// 가입 모드에서 로그인 모드로 바꾸는 글자 버튼
  ///
  /// In ko, this message translates to:
  /// **'이미 계정이 있으면 로그인'**
  String get walkSocialSwitchToSignIn;

  /// 로그인 화면 위 안내 — 왜 로그인이 필요한지
  ///
  /// In ko, this message translates to:
  /// **'로그인하면 공유하고 좋아요를 누를 수 있어요'**
  String get walkSocialSignInRequired;

  /// 이메일 · 비밀번호가 틀렸을 때 스낵바
  ///
  /// In ko, this message translates to:
  /// **'로그인하지 못했어요. 이메일과 비밀번호를 확인해 주세요'**
  String get walkSocialAuthFailed;

  /// 가입 때 닉네임이 이미 있을 때 닉네임 입력칸 아래 오류
  ///
  /// In ko, this message translates to:
  /// **'이미 쓰는 닉네임이에요'**
  String get walkSocialNicknameTaken;

  /// 모두의 산책에 공유된 산책이 하나도 없을 때 안내
  ///
  /// In ko, this message translates to:
  /// **'아직 공유된 산책이 없어요'**
  String get walkSocialEmpty;

  /// 피드 앱바에서 모두의 산책을 여는 아이콘 툴팁
  ///
  /// In ko, this message translates to:
  /// **'모두의 산책'**
  String get walkSocialOpenTooltip;

  /// 모두의 산책 목록을 못 읽었거나 서버를 쓸 수 없을 때 안내
  ///
  /// In ko, this message translates to:
  /// **'모두의 산책을 불러오지 못했어요'**
  String get walkSocialLoadFailed;

  /// 산책 상세 더보기 — 이 산책을 모두의 산책에 공유
  ///
  /// In ko, this message translates to:
  /// **'모두에게 공유'**
  String get walkSocialShare;

  /// 산책 상세 더보기 — 공유한 산책을 내림
  ///
  /// In ko, this message translates to:
  /// **'공유 취소'**
  String get walkSocialUnshare;

  /// 공유 성공 스낵바
  ///
  /// In ko, this message translates to:
  /// **'공유했어요'**
  String get walkSocialShared;

  /// 공유 취소 성공 스낵바
  ///
  /// In ko, this message translates to:
  /// **'공유를 취소했어요'**
  String get walkSocialUnshared;

  /// 공유 · 공유 취소 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'공유하지 못했어요'**
  String get walkSocialShareFailed;

  /// 모두의 산책 하트 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'좋아요'**
  String get walkSocialLikeTooltip;

  /// 공유한 산책을 지울 때 공유 취소가 실패한 스낵바(산책은 지워졌다)
  ///
  /// In ko, this message translates to:
  /// **'산책은 지웠지만 공유를 취소하지 못했어요'**
  String get walkSocialUnshareOnDeleteFailed;

  /// 산책을 고친 뒤 공유한 글 고치기가 실패한 스낵바(기록은 저장됐다)
  ///
  /// In ko, this message translates to:
  /// **'기록은 고쳤지만 공유한 글은 바꾸지 못했어요'**
  String get walkSocialUpdateFailed;

  /// 하단 탭 — 통근
  ///
  /// In ko, this message translates to:
  /// **'통근'**
  String get walkShellTabCommute;

  /// 통근 탭 방향 토글 — 집에서 회사로
  ///
  /// In ko, this message translates to:
  /// **'출근'**
  String get walkCommuteToWork;

  /// 통근 탭 방향 토글 — 회사에서 집으로
  ///
  /// In ko, this message translates to:
  /// **'퇴근'**
  String get walkCommuteToHome;

  /// 통근 탭 조회 버튼 — 누를 때만 경로 · 실시간 도착을 불러온다
  ///
  /// In ko, this message translates to:
  /// **'조회'**
  String get walkCommuteQuery;

  /// 판단 배너 — 걸어서 첫 열차를 탈 수 있다
  ///
  /// In ko, this message translates to:
  /// **'걸어가면 탈 수 있어요'**
  String get walkCommuteVerdictCatchFirst;

  /// 판단 배너 — 첫 열차는 놓치고 둘째 열차 기준으로 계산했다
  ///
  /// In ko, this message translates to:
  /// **'걸어서는 이번 열차를 놓쳐요 — 다음 열차 기준'**
  String get walkCommuteVerdictCatchSecond;

  /// 판단 배너 — 걸어서는 앞 두 열차 모두 놓친다
  ///
  /// In ko, this message translates to:
  /// **'걸어서는 두 열차 모두 어려워요'**
  String get walkCommuteVerdictMissBoth;

  /// 열차 도착까지 남은 분(실시간)
  ///
  /// In ko, this message translates to:
  /// **'{minutes}분 후'**
  String walkCommuteTrainMinutes(int minutes);

  /// 열차 도착까지 남은 분 — 정거장 수로 추정한 값
  ///
  /// In ko, this message translates to:
  /// **'약 {minutes}분 후'**
  String walkCommuteTrainMinutesEstimated(int minutes);

  /// 열차가 승차역에서 몇 정거장 앞에 있는지
  ///
  /// In ko, this message translates to:
  /// **'{count}번째 전역'**
  String walkCommuteTrainStationsAway(int count);

  /// 열차가 0분 뒤 — 곧 도착
  ///
  /// In ko, this message translates to:
  /// **'곧 도착'**
  String get walkCommuteTrainArriving;

  /// 첫 승차역까지 걷는 시간
  ///
  /// In ko, this message translates to:
  /// **'역까지 도보 {minutes}분'**
  String walkCommuteWalkToStation(int minutes);

  /// 첫 승차역 카드 제목 — 역 이름 · 노선 · 방면(예: 장승배기 · 7호선 장암 방면). way 는 방면 역 이름만(예: 장암)
  ///
  /// In ko, this message translates to:
  /// **'{station} · {line} {way} 방면'**
  String walkCommuteStationHeader(String station, String line, String way);

  /// 목적지 도착 예상 시각
  ///
  /// In ko, this message translates to:
  /// **'도착 예상 {time}'**
  String walkCommuteEta(String time);

  /// 도착 예상이 실시간 열차가 아니라 시간표 · 추정으로 계산됐다는 표시
  ///
  /// In ko, this message translates to:
  /// **'(예상)'**
  String get walkCommuteEtaEstimated;

  /// 경로 총 시간과 환승 횟수
  ///
  /// In ko, this message translates to:
  /// **'총 {minutes}분 · 환승 {count}회'**
  String walkCommuteSummary(int minutes, int count);

  /// 구간 줄 — 도보 구간(분)
  ///
  /// In ko, this message translates to:
  /// **'도보 {minutes}'**
  String walkCommuteLegWalk(int minutes);

  /// 구간 줄 — 지하철 구간(노선 승차역→하차역 분)
  ///
  /// In ko, this message translates to:
  /// **'{line} {from}→{to} {minutes}'**
  String walkCommuteLegSubway(String line, String from, String to, int minutes);

  /// 다른 경로 후보 개수 — 누르면 경로 후보 시트
  ///
  /// In ko, this message translates to:
  /// **'다른 경로 {count}개'**
  String walkCommuteAlternatives(int count);

  /// 결과를 조회한 시각
  ///
  /// In ko, this message translates to:
  /// **'{time} 조회'**
  String walkCommuteQueriedAt(String time);

  /// 조회 후 2분이 지나 결과가 오래됐다
  ///
  /// In ko, this message translates to:
  /// **'다시 조회하세요'**
  String get walkCommuteStale;

  /// 이 역 · 노선은 실시간 도착 정보를 지원하지 않는다
  ///
  /// In ko, this message translates to:
  /// **'실시간 정보 없음'**
  String get walkCommuteRealtimeUnavailable;

  /// 실시간 도착 정보 요청이 실패했다
  ///
  /// In ko, this message translates to:
  /// **'실시간을 불러오지 못했어요'**
  String get walkCommuteRealtimeFailed;

  /// 통근 탭 — 집 또는 회사가 정해지지 않았다
  ///
  /// In ko, this message translates to:
  /// **'집과 회사를 먼저 정해 주세요'**
  String get walkCommuteMissingPlaces;

  /// 통근 탭 — 빌드에 API 키가 없다
  ///
  /// In ko, this message translates to:
  /// **'API 키가 없어요 — config/commute_keys.json'**
  String get walkCommuteMissingKey;

  /// 통근 탭 — 네트워크 오류
  ///
  /// In ko, this message translates to:
  /// **'네트워크에 연결할 수 없어요'**
  String get walkCommuteNetwork;

  /// 통근 탭 — 경로 찾기 결과가 없다
  ///
  /// In ko, this message translates to:
  /// **'이 구간의 지하철 경로가 없어요'**
  String get walkCommuteNoRoute;

  /// 통근 탭 — 경로 · 실시간 서버가 오류를 돌려줬다
  ///
  /// In ko, this message translates to:
  /// **'서버 오류: {message}'**
  String walkCommuteServer(String message);

  /// 장소 줄 — 집
  ///
  /// In ko, this message translates to:
  /// **'집'**
  String get walkCommutePlaceHome;

  /// 장소 줄 — 회사
  ///
  /// In ko, this message translates to:
  /// **'회사'**
  String get walkCommutePlaceWork;

  /// 장소 줄 — 아직 정하지 않은 장소 자리. 누르면 장소 설정
  ///
  /// In ko, this message translates to:
  /// **'정하기'**
  String get walkCommutePlaceUnset;

  /// 장소 시트 — 현재 위치를 이 장소로 저장하는 버튼
  ///
  /// In ko, this message translates to:
  /// **'현재 위치로'**
  String get walkCommutePlaceCurrent;

  /// 장소 시트 — 주소 검색 입력칸 힌트
  ///
  /// In ko, this message translates to:
  /// **'주소 검색'**
  String get walkCommutePlaceSearchHint;

  /// 장소 시트 — 주소 검색 결과가 0건
  ///
  /// In ko, this message translates to:
  /// **'검색 결과가 없어요'**
  String get walkCommutePlaceNoResults;

  /// 장소 시트 — 현재 위치를 얻지 못했다(스낵바)
  ///
  /// In ko, this message translates to:
  /// **'위치를 가져오지 못했어요'**
  String get walkCommutePlaceLocateFailed;

  /// 경로 후보 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'경로 선택'**
  String get walkCommuteRoutesTitle;

  /// 일기 피드 카드의 상대 시각(1시간 안)
  ///
  /// In ko, this message translates to:
  /// **'{minutes}분 전'**
  String walkDiaryMinutesAgo(int minutes);

  /// 일기 피드 카드의 상대 시각(하루 안)
  ///
  /// In ko, this message translates to:
  /// **'{hours}시간 전'**
  String walkDiaryHoursAgo(int hours);

  /// 연결됨일 때 키 바꾸기 행
  ///
  /// In ko, this message translates to:
  /// **'키 바꾸기'**
  String get walkChatSettingsChange;

  /// 연결 끊기 행 · 확인 버튼
  ///
  /// In ko, this message translates to:
  /// **'연결 끊기'**
  String get walkChatSettingsDelete;

  /// 연결 끊기 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'연결을 끊을까요?'**
  String get walkChatSettingsDeleteTitle;

  /// 연결 끊기 확인 본문
  ///
  /// In ko, this message translates to:
  /// **'이 폰에 저장된 키가 지워져요. 다시 쓰려면 키를 새로 넣어야 해요.'**
  String get walkChatSettingsDeleteBody;

  /// 키 입력 대화상자 제목 — 벤더 이름(Claude 등)
  ///
  /// In ko, this message translates to:
  /// **'{vendor} API 키 넣기'**
  String walkChatSettingsKeyDialogTitle(String vendor);

  /// 키 입력 다이얼로그 저장 버튼
  ///
  /// In ko, this message translates to:
  /// **'저장'**
  String get walkChatSettingsSave;

  /// 보안 저장소에 키를 저장 · 삭제하지 못했을 때 스낵바
  ///
  /// In ko, this message translates to:
  /// **'키를 저장하지 못했어요'**
  String get walkChatSettingsSaveFailed;

  /// 물어보기 설정 맨 아래 데이터 전송 안내 — 연결한 벤더 이름
  ///
  /// In ko, this message translates to:
  /// **'질문과, 답에 필요한 일기 · 사진 · 위치 기록(머문 곳 이름 · 시간) · 걸음 · 알람 · 기상 기록이 연결한 AI({vendor})로 전송돼요. 키는 이 폰의 보안 저장소에만 있어요.'**
  String walkChatSettingsNotice(String vendor);

  /// 하단 탭: 내 기록에 묻는 채팅
  ///
  /// In ko, this message translates to:
  /// **'물어보기'**
  String get walkShellTabChat;

  /// 채팅 탭: 키가 없을 때 안내
  ///
  /// In ko, this message translates to:
  /// **'설정에서 키를 넣어 주세요'**
  String get walkChatNoKey;

  /// 채팅 탭: 키가 없을 때 설정으로 가는 버튼
  ///
  /// In ko, this message translates to:
  /// **'설정 열기'**
  String get walkChatOpenSettings;

  /// 채팅 탭: 전송 동의 안내 — 연결한 벤더 이름
  ///
  /// In ko, this message translates to:
  /// **'질문과, 답에 필요한 일기 · 사진 · 위치 기록(머문 곳 이름 · 시간) · 걸음 · 알람 · 기상 기록이 연결한 AI({vendor})로 전송돼요. 키는 이 폰의 보안 저장소에만 있어요. 정리해 둔 위키의 제목 · 요약도 질문마다 함께 보내져요. 시키면 AI 가 일정 · 할 일 · 알람 · 일기 등을 바로 만들고 바꿔요 — 한 일은 카드로 보이고 되돌릴 수 있으며, 지우기는 확인한 뒤에만 해요.'**
  String walkChatConsentNotice(String vendor);

  /// 채팅 탭: 전송 안내 동의 버튼
  ///
  /// In ko, this message translates to:
  /// **'동의하고 시작'**
  String get walkChatConsentAccept;

  /// 채팅 탭: 예시 질문 칩 1
  ///
  /// In ko, this message translates to:
  /// **'어제 뭐 했어?'**
  String get walkChatExampleYesterday;

  /// 채팅 탭: 예시 질문 칩 2
  ///
  /// In ko, this message translates to:
  /// **'지난주에 뭐 먹었지?'**
  String get walkChatExampleAte;

  /// 채팅 탭: 예시 질문 칩 3
  ///
  /// In ko, this message translates to:
  /// **'요즘 몇 시에 일어나?'**
  String get walkChatExampleWake;

  /// 채팅 탭: 대화가 비었을 때 안내
  ///
  /// In ko, this message translates to:
  /// **'내 기록에 대해 물어보세요'**
  String get walkChatEmptyPrompt;

  /// 채팅 탭: 입력칸 힌트
  ///
  /// In ko, this message translates to:
  /// **'질문 입력'**
  String get walkChatInputHint;

  /// 채팅 탭: 전송 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'보내기'**
  String get walkChatSend;

  /// 채팅 탭: 답하는 중 전송 자리의 멈춤 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'답 멈추기'**
  String get walkChatStop;

  /// 채팅 탭: 멈춘 답 말풍선 끝 표시
  ///
  /// In ko, this message translates to:
  /// **'멈춤'**
  String get walkChatStopped;

  /// 채팅 탭: 글 없이 멈춰 질문을 입력칸에 되돌렸을 때 스낵바
  ///
  /// In ko, this message translates to:
  /// **'멈췄어요'**
  String get walkChatStoppedSnack;

  /// 채팅 탭: 입력칸 왼쪽 첨부 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'파일 첨부'**
  String get walkChatAttach;

  /// 채팅 탭: 첨부 칩의 ✕ 툴팁
  ///
  /// In ko, this message translates to:
  /// **'첨부 빼기'**
  String get walkChatAttachRemove;

  /// 채팅 탭: 받지 않는 형식을 골랐을 때 스낵바
  ///
  /// In ko, this message translates to:
  /// **'이 형식은 첨부할 수 없어요(사진 · PDF · 텍스트만)'**
  String get walkChatAttachUnsupported;

  /// 채팅 탭: 첨부 크기 한도를 넘었을 때 스낵바
  ///
  /// In ko, this message translates to:
  /// **'{name} 이(가) 너무 커요(사진 30MB · PDF 10MB · 텍스트 200KB까지)'**
  String walkChatAttachTooLarge(String name);

  /// 채팅 탭: 텍스트 첨부가 UTF-8 이 아닐 때 스낵바
  ///
  /// In ko, this message translates to:
  /// **'{name} 을(를) 글자로 읽지 못했어요(UTF-8만)'**
  String walkChatAttachNotUtf8(String name);

  /// 채팅 탭: 한 질문 첨부 개수 한도 스낵바 · 📎 툴팁
  ///
  /// In ko, this message translates to:
  /// **'한 번에 3개까지 첨부할 수 있어요'**
  String get walkChatAttachPerQuestionLimit;

  /// 채팅 탭: 한 대화 PDF · 텍스트 한도 스낵바
  ///
  /// In ko, this message translates to:
  /// **'이 대화에서는 PDF · 텍스트를 더 보낼 수 없어요. [새 대화]에서 다시 보내 주세요'**
  String get walkChatAttachDocLimit;

  /// 채팅 탭: 한 대화 PDF · 텍스트 바이트 합계 한도 스낵바
  ///
  /// In ko, this message translates to:
  /// **'이 대화에서 보낸 파일이 너무 커요(PDF · 텍스트 합계 18MB까지). [새 대화]에서 다시 보내 주세요'**
  String get walkChatAttachSizeLimit;

  /// 채팅 탭: 한 대화 사진 한도 스낵바
  ///
  /// In ko, this message translates to:
  /// **'이 대화에서는 사진을 더 보낼 수 없어요. [새 대화]에서 다시 보내 주세요'**
  String get walkChatAttachImageLimit;

  /// 채팅 탭: 사진 · 문서 자리가 모두 없을 때 📎 툴팁
  ///
  /// In ko, this message translates to:
  /// **'이 대화에서는 파일을 더 보낼 수 없어요. [새 대화]에서 다시 보내 주세요'**
  String get walkChatAttachConversationFull;

  /// 채팅 탭: 앱바 새 대화 버튼
  ///
  /// In ko, this message translates to:
  /// **'새 대화'**
  String get walkChatNewConversation;

  /// 채팅 탭: 위로 올려 둔 채 답이 자랄 때 맨 아래로 가는 버튼
  ///
  /// In ko, this message translates to:
  /// **'새 답'**
  String get walkChatJumpToLatest;

  /// 채팅 탭 진행 줄: 보낸 직후 단계
  ///
  /// In ko, this message translates to:
  /// **'보내는 중'**
  String get walkChatPhaseSending;

  /// 채팅 탭 진행 줄: 모델이 생각하는 단계
  ///
  /// In ko, this message translates to:
  /// **'생각하는 중'**
  String get walkChatPhaseThinking;

  /// 채팅 탭 진행 줄: 답 글이 흐르는 단계
  ///
  /// In ko, this message translates to:
  /// **'답 쓰는 중'**
  String get walkChatPhaseWriting;

  /// 채팅 탭 진행 줄: 펼친 단계 목록 끝의 답 쓰기 항목
  ///
  /// In ko, this message translates to:
  /// **'답 쓰기'**
  String get walkChatPhaseWritingDone;

  /// 채팅 탭 진행 줄: search_diary 도구 라벨
  ///
  /// In ko, this message translates to:
  /// **'일기 찾는 중'**
  String get walkChatToolSearchDiary;

  /// 채팅 탭 진행 줄: view_entry_photos 도구 라벨
  ///
  /// In ko, this message translates to:
  /// **'사진 보는 중'**
  String get walkChatToolViewPhotos;

  /// 채팅 탭 진행 줄: list_diary_index 도구 라벨
  ///
  /// In ko, this message translates to:
  /// **'일기 목록 보는 중'**
  String get walkChatToolDiaryIndex;

  /// 채팅 탭 진행 줄: daily_steps 도구 라벨
  ///
  /// In ko, this message translates to:
  /// **'걸음 수 보는 중'**
  String get walkChatToolDailySteps;

  /// 채팅 탭 진행 줄: wake_records 도구 라벨
  ///
  /// In ko, this message translates to:
  /// **'알람 기록 보는 중'**
  String get walkChatToolWakeRecords;

  /// 채팅 탭 진행 줄: visited_places 도구 라벨
  ///
  /// In ko, this message translates to:
  /// **'머문 곳 보는 중'**
  String get walkChatToolVisitedPlaces;

  /// 채팅 탭 진행 줄: frequent_places 도구 라벨
  ///
  /// In ko, this message translates to:
  /// **'자주 간 곳 보는 중'**
  String get walkChatToolFrequentPlaces;

  /// 채팅 탭 진행 줄: list_alarms 도구 라벨
  ///
  /// In ko, this message translates to:
  /// **'알람 설정 보는 중'**
  String get walkChatToolAlarms;

  /// 채팅 탭 진행 줄: weather_forecast 도구 라벨
  ///
  /// In ko, this message translates to:
  /// **'날씨 보는 중'**
  String get walkChatToolWeather;

  /// 채팅 탭 진행 줄: read_wiki 도구 라벨
  ///
  /// In ko, this message translates to:
  /// **'위키 읽는 중'**
  String get walkChatToolReadWiki;

  /// 채팅 탭 진행 줄: 알 수 없는 도구 라벨
  ///
  /// In ko, this message translates to:
  /// **'기록 보는 중'**
  String get walkChatToolOther;

  /// 채팅 탭 진행 줄: 벤더 서버 웹 검색 라벨
  ///
  /// In ko, this message translates to:
  /// **'웹 검색 중'**
  String get walkChatToolWebSearch;

  /// 채팅 탭 진행 줄: list_files 도구 라벨
  ///
  /// In ko, this message translates to:
  /// **'작업 폴더 보는 중'**
  String get walkChatToolListFiles;

  /// 채팅 탭 진행 줄: read_file 도구 라벨(파일 이름 없을 때)
  ///
  /// In ko, this message translates to:
  /// **'파일 읽는 중'**
  String get walkChatToolReadFile;

  /// 채팅 탭 진행 줄: read_file 도구 라벨. name 은 path 마지막 부분(20자 넘으면 줄임)
  ///
  /// In ko, this message translates to:
  /// **'파일 읽는 중 · {name}'**
  String walkChatToolReadFileNamed(String name);

  /// 채팅 탭 진행 줄: 작업 폴더 목록 결과 개수
  ///
  /// In ko, this message translates to:
  /// **'파일 {count}개'**
  String walkChatToolFoundFiles(int count);

  /// 채팅 탭 진행 줄: 도구 라벨 + 자세히(기간 · 검색어 · 날 수)
  ///
  /// In ko, this message translates to:
  /// **'{label}({detail})'**
  String walkChatToolDetail(String label, String detail);

  /// 채팅 탭 진행 줄: 도구 입력 기간. from · to 는 월일 날짜
  ///
  /// In ko, this message translates to:
  /// **'{from}~{to}'**
  String walkChatToolRange(String from, String to);

  /// 채팅 탭 진행 줄: 도구 입력 검색어
  ///
  /// In ko, this message translates to:
  /// **'\'{query}\''**
  String walkChatToolQuery(String query);

  /// 채팅 탭 진행 줄: 걸음 수 도구의 날 수
  ///
  /// In ko, this message translates to:
  /// **'{count}일'**
  String walkChatToolDays(int count);

  /// 채팅 탭 진행 줄: 일기 찾기 결과 개수
  ///
  /// In ko, this message translates to:
  /// **'일기 {count}개 찾음'**
  String walkChatToolFoundEntries(int count);

  /// 채팅 탭 진행 줄: 걸음 수 결과 날 수
  ///
  /// In ko, this message translates to:
  /// **'걸음 {count}일치'**
  String walkChatToolFoundSteps(int count);

  /// 채팅 탭 진행 줄: 알람 기록 결과 개수
  ///
  /// In ko, this message translates to:
  /// **'기상 기록 {count}회'**
  String walkChatToolFoundWake(int count);

  /// 채팅 탭 진행 줄: 머문 곳 결과 개수
  ///
  /// In ko, this message translates to:
  /// **'머문 곳 {count}곳'**
  String walkChatToolFoundPlaces(int count);

  /// 채팅 탭 진행 줄: 자주 간 곳 결과 개수
  ///
  /// In ko, this message translates to:
  /// **'자주 간 곳 {count}곳'**
  String walkChatToolFoundFrequent(int count);

  /// 채팅 탭 진행 줄: 알람 설정 결과 개수
  ///
  /// In ko, this message translates to:
  /// **'알람 {count}개'**
  String walkChatToolFoundAlarms(int count);

  /// 채팅 탭 진행 줄: 사진 결과 장 수
  ///
  /// In ko, this message translates to:
  /// **'사진 {count}장'**
  String walkChatToolFoundPhotos(int count);

  /// 채팅 탭 진행 줄: 일기 목록 결과 개수
  ///
  /// In ko, this message translates to:
  /// **'스토리 {count}개'**
  String walkChatToolFoundIndex(int count);

  /// 채팅 탭 진행 줄: 위키 읽기 결과 개수
  ///
  /// In ko, this message translates to:
  /// **'위키 {count}개'**
  String walkChatToolFoundWiki(int count);

  /// 채팅 탭 진행 줄: 도구 결과 0개
  ///
  /// In ko, this message translates to:
  /// **'찾은 기록 없음'**
  String get walkChatToolFoundNone;

  /// 채팅 탭 진행 줄: 작업 폴더 목록 결과 0개
  ///
  /// In ko, this message translates to:
  /// **'작업 폴더에 파일 없음'**
  String get walkChatToolNoFiles;

  /// 채팅 탭 진행 줄: 쓰기 도구가 승인을 기다림(파일 이름 없을 때)
  ///
  /// In ko, this message translates to:
  /// **'승인 기다리는 중'**
  String get walkChatToolAwaitingApproval;

  /// 채팅 탭 진행 줄: 쓰기 도구가 승인을 기다림. name 은 path 마지막 부분(20자 넘으면 줄임)
  ///
  /// In ko, this message translates to:
  /// **'승인 기다리는 중 · {name}'**
  String walkChatToolAwaitingApprovalNamed(String name);

  /// 채팅 탭 진행 줄: write_file 실행 라벨(파일 이름 없을 때)
  ///
  /// In ko, this message translates to:
  /// **'파일 저장 중'**
  String get walkChatToolWriteFile;

  /// 채팅 탭 진행 줄: write_file 실행 라벨
  ///
  /// In ko, this message translates to:
  /// **'파일 저장 중 · {name}'**
  String walkChatToolWriteFileNamed(String name);

  /// 채팅 탭 진행 줄: edit_file 실행 라벨(파일 이름 없을 때)
  ///
  /// In ko, this message translates to:
  /// **'파일 고치는 중'**
  String get walkChatToolEditFile;

  /// 채팅 탭 진행 줄: edit_file 실행 라벨
  ///
  /// In ko, this message translates to:
  /// **'파일 고치는 중 · {name}'**
  String walkChatToolEditFileNamed(String name);

  /// 채팅 탭 진행 줄: delete_file 실행 라벨(파일 이름 없을 때)
  ///
  /// In ko, this message translates to:
  /// **'파일 지우는 중'**
  String get walkChatToolDeleteFile;

  /// 채팅 탭 진행 줄: delete_file 실행 라벨
  ///
  /// In ko, this message translates to:
  /// **'파일 지우는 중 · {name}'**
  String walkChatToolDeleteFileNamed(String name);

  /// 채팅 탭 진행 줄: 사용자가 쓰기를 거절함
  ///
  /// In ko, this message translates to:
  /// **'거절함'**
  String get walkChatToolDeclined;

  /// 채팅 탭 진행 줄: 쓰기 도구가 오류로 끝남(이름 모름)
  ///
  /// In ko, this message translates to:
  /// **'저장 못 함'**
  String get walkChatToolWriteFailed;

  /// 채팅 탭 진행 줄: 쓰기 도구가 오류로 끝남(이미 있음 · 이름 규칙 · 바뀜 · 실패)
  ///
  /// In ko, this message translates to:
  /// **'저장 못 함 · {name}'**
  String walkChatToolWriteFailedNamed(String name);

  /// 채팅 탭 진행 줄: write_file 성공
  ///
  /// In ko, this message translates to:
  /// **'저장함 · {name}'**
  String walkChatToolWrote(String name);

  /// 채팅 탭 진행 줄: edit_file 성공
  ///
  /// In ko, this message translates to:
  /// **'고침 · {name}'**
  String walkChatToolEdited(String name);

  /// 채팅 탭 진행 줄: delete_file 성공
  ///
  /// In ko, this message translates to:
  /// **'지움 · {name}'**
  String walkChatToolDeleted(String name);

  /// 채팅 탭 진행 줄: 경과 초
  ///
  /// In ko, this message translates to:
  /// **'{seconds}초'**
  String walkChatProgressElapsed(int seconds);

  /// 채팅 탭 진행 줄: 접힌 요약의 도구 호출 수
  ///
  /// In ko, this message translates to:
  /// **'기록 {count}번 찾아봄'**
  String walkChatProgressLookups(int count);

  /// 채팅 탭 진행 줄: 두 조각 잇기(요약 · 경과 초)
  ///
  /// In ko, this message translates to:
  /// **'{a} · {b}'**
  String walkChatProgressJoin(String a, String b);

  /// 채팅 탭 진행 줄: 접힌 요약을 눌러 펼치는 동작 안내
  ///
  /// In ko, this message translates to:
  /// **'진행 과정 펼치기'**
  String get walkChatProgressExpand;

  /// 인용 칩으로 연 스토리 뷰어 머리 제목
  ///
  /// In ko, this message translates to:
  /// **'대화 속 기록'**
  String get walkChatCitedTitle;

  /// 채팅 실패: 키 없음
  ///
  /// In ko, this message translates to:
  /// **'설정에서 키를 넣어 주세요'**
  String get walkChatFailureNoKey;

  /// 채팅 실패: 키가 잘못됨
  ///
  /// In ko, this message translates to:
  /// **'키를 확인해 주세요'**
  String get walkChatFailureInvalidKey;

  /// 채팅 실패 말풍선: 결제 · 크레딧 부족 또는 벤더 사용 한도(키는 맞음). Anthropic 월 사용 한도는 walkChatFailureSpendLimit
  ///
  /// In ko, this message translates to:
  /// **'크레딧이나 사용 한도가 다 됐어요. 결제 · 한도 설정을 확인해 주세요'**
  String get walkChatFailureQuotaExceeded;

  /// 채팅 실패: 조직의 월 사용 한도(Anthropic 콘솔 Limits) 초과 — 크레딧이 남아 있어도 막힘. when 은 다시 쓸 수 있는 때(예: 12월 1일 오전 9:00)
  ///
  /// In ko, this message translates to:
  /// **'이번 달 API 사용 한도에 닿았어요. Anthropic 콘솔의 Limits 에서 한도를 올리거나 {when} 뒤에 다시 써 주세요'**
  String walkChatFailureSpendLimit(String when);

  /// 채팅 실패: 월 사용 한도 초과(다시 쓸 수 있는 때를 모름)
  ///
  /// In ko, this message translates to:
  /// **'이번 달 API 사용 한도에 닿았어요. Anthropic 콘솔의 Limits 에서 한도를 올려 주세요'**
  String get walkChatFailureSpendLimitNoDate;

  /// 채팅 실패 말풍선: 모델 없음 · 권한 없음(목록을 다시 받아도 바꿀 모델이 없음). 바꿨으면 walkChatFailureModelReplaced
  ///
  /// In ko, this message translates to:
  /// **'지금 모델을 쓸 수 없어요. 잠시 뒤 다시 물어봐 주세요'**
  String get walkChatFailureModelUnavailable;

  /// 채팅 실패 말풍선: 연결은 됐지만 모델 목록이 없어 보낼 모델이 없음
  ///
  /// In ko, this message translates to:
  /// **'모델 목록을 받지 못했어요. 연결을 확인해 주세요'**
  String get walkChatFailureNoModels;

  /// 채팅 실패 말풍선: 쓰던 모델이 없어져 목록을 다시 받아 다른 모델로 바꿈(질문은 입력칸으로 돌아감)
  ///
  /// In ko, this message translates to:
  /// **'모델을 바꿨어요. 다시 물어봐 주세요'**
  String get walkChatFailureModelReplaced;

  /// 채팅 실패: 요청 한도
  ///
  /// In ko, this message translates to:
  /// **'요청이 많아요. 잠시 뒤 다시 물어봐 주세요'**
  String get walkChatFailureRateLimited;

  /// 채팅 실패: 과부하
  ///
  /// In ko, this message translates to:
  /// **'Claude 가 바빠요. 잠시 뒤 다시 물어봐 주세요'**
  String get walkChatFailureOverloaded;

  /// 채팅 실패: 네트워크
  ///
  /// In ko, this message translates to:
  /// **'연결이 끊겼어요. 다시 물어봐 주세요'**
  String get walkChatFailureNetwork;

  /// 채팅 실패: 답변 거절
  ///
  /// In ko, this message translates to:
  /// **'이 질문에는 답할 수 없어요'**
  String get walkChatFailureRefused;

  /// 채팅 실패: 도구 단계 초과
  ///
  /// In ko, this message translates to:
  /// **'기록을 찾다가 멈췄어요. 질문을 좁혀 주세요'**
  String get walkChatFailureTooManySteps;

  /// 채팅 실패: 그 밖
  ///
  /// In ko, this message translates to:
  /// **'답을 받지 못했어요'**
  String get walkChatFailureUnknown;

  /// 앱 설정 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'앱 설정'**
  String get walkAppSettingsTitle;

  /// 알람 설정 화면 제목 · 앱 설정 바로가기
  ///
  /// In ko, this message translates to:
  /// **'알람 설정'**
  String get walkAlarmSettingsTitle;

  /// 걷기 설정 화면 제목 · 앱 설정 바로가기
  ///
  /// In ko, this message translates to:
  /// **'걷기 설정'**
  String get walkWalkSettingsTitle;

  /// 일기 설정 화면 제목 · 앱 설정 바로가기
  ///
  /// In ko, this message translates to:
  /// **'일기 설정'**
  String get walkDiarySettingsTitle;

  /// 물어보기 설정 화면 제목 · 앱 설정 바로가기
  ///
  /// In ko, this message translates to:
  /// **'물어보기 설정'**
  String get walkChatSettingsTitle;

  /// 앱 설정 잠금 섹션 제목
  ///
  /// In ko, this message translates to:
  /// **'잠금'**
  String get walkAppSettingsLock;

  /// 앱 설정 잠금 섹션 설명
  ///
  /// In ko, this message translates to:
  /// **'일기와 물어보기를 함께 잠급니다'**
  String get walkAppSettingsLockDescription;

  /// 앱 설정 화면(테마) 섹션 제목
  ///
  /// In ko, this message translates to:
  /// **'화면'**
  String get walkAppSettingsDisplay;

  /// 앱 설정 기능별 설정 바로가기 섹션 제목
  ///
  /// In ko, this message translates to:
  /// **'기능별 설정'**
  String get walkAppSettingsFeatures;

  /// 하단 탭 — 설정. 설정 탭 앱바 제목
  ///
  /// In ko, this message translates to:
  /// **'설정'**
  String get walkShellTabSettings;

  /// 기본 탭에서 뒤로가기 — 2초 안에 다시 누르면 앱을 닫는다는 안내(스낵바)
  ///
  /// In ko, this message translates to:
  /// **'한 번 더 누르면 종료돼요'**
  String get walkShellExitHint;

  /// 설정 탭 — 외부 서비스 키 · 연결 섹션 제목
  ///
  /// In ko, this message translates to:
  /// **'API 키 · 연결'**
  String get walkSettingsConnections;

  /// 설정 탭 — 물어보기 설정(AI 연결 · 대화 기록) 바로가기 행
  ///
  /// In ko, this message translates to:
  /// **'AI 연결'**
  String get walkSettingsAiConnection;

  /// 설정 탭 — AI 연결 행 부제: 키 없음
  ///
  /// In ko, this message translates to:
  /// **'연결 안 됨'**
  String get walkSettingsAiNotConnected;

  /// 설정 탭 — 백업 · 복원 섹션 제목
  ///
  /// In ko, this message translates to:
  /// **'데이터'**
  String get walkSettingsData;

  /// 설정 탭 — 위치 기록 섹션 제목
  ///
  /// In ko, this message translates to:
  /// **'위치'**
  String get walkSettingsLocation;

  /// 설정 탭 — 위치 기록 행 부제: 꺼짐
  ///
  /// In ko, this message translates to:
  /// **'꺼짐'**
  String get walkSettingsLocationOff;

  /// 설정 탭 — 위치 기록 행 부제: 켜짐
  ///
  /// In ko, this message translates to:
  /// **'켜짐'**
  String get walkSettingsLocationOn;

  /// 설정 탭 — 위치 기록 행 부제: 권한을 잃어 멈춤
  ///
  /// In ko, this message translates to:
  /// **'멈춤 · 권한 필요'**
  String get walkSettingsLocationBlocked;

  /// 설정 탭 — 앱 정보 섹션 제목
  ///
  /// In ko, this message translates to:
  /// **'앱 정보'**
  String get walkSettingsAbout;

  /// 설정 탭 — 오픈소스 라이선스 행
  ///
  /// In ko, this message translates to:
  /// **'오픈소스 라이선스'**
  String get walkSettingsLicenses;

  /// 프로필 편집 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'프로필'**
  String get walkProfileTitle;

  /// 설정 탭 머리 — 이름이 없을 때
  ///
  /// In ko, this message translates to:
  /// **'프로필 만들기'**
  String get walkProfileCreate;

  /// 설정 탭 머리 — 이름이 없을 때 부제
  ///
  /// In ko, this message translates to:
  /// **'사진 · 이름 · 한 줄 소개'**
  String get walkProfileCreateHint;

  /// 프로필 편집 — 이름 입력 라벨
  ///
  /// In ko, this message translates to:
  /// **'이름'**
  String get walkProfileName;

  /// 프로필 편집 — 소개 입력 라벨
  ///
  /// In ko, this message translates to:
  /// **'한 줄 소개'**
  String get walkProfileBio;

  /// 프로필 편집 — 아바타를 누르면 여는 사진 시트의 툴팁 · 접근성 라벨
  ///
  /// In ko, this message translates to:
  /// **'사진 바꾸기'**
  String get walkProfilePhotoChange;

  /// 프로필 사진 시트 — 앨범
  ///
  /// In ko, this message translates to:
  /// **'앨범에서 고르기'**
  String get walkProfilePhotoGallery;

  /// 프로필 사진 시트 — 카메라
  ///
  /// In ko, this message translates to:
  /// **'사진 찍기'**
  String get walkProfilePhotoCamera;

  /// 프로필 사진 시트 — 지우기
  ///
  /// In ko, this message translates to:
  /// **'사진 지우기'**
  String get walkProfilePhotoRemove;

  /// 프로필 사진 고르기 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'사진을 가져오지 못했어요'**
  String get walkProfilePhotoFailed;

  /// 프로필 편집 — 이름을 AI 에 보내는 스위치
  ///
  /// In ko, this message translates to:
  /// **'물어보기에 내 이름 알려주기'**
  String get walkProfileShareName;

  /// 프로필 편집 — 이름 알려주기 설명
  ///
  /// In ko, this message translates to:
  /// **'켜면 대화할 때 이름이 Claude · GPT 로 전송됩니다. 한 줄 소개는 보내지 않습니다.'**
  String get walkProfileShareNameDescription;

  /// 프로필 저장 성공 스낵바
  ///
  /// In ko, this message translates to:
  /// **'프로필을 저장했어요'**
  String get walkProfileSaved;

  /// 프로필 저장 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'프로필을 저장하지 못했어요'**
  String get walkProfileSaveFailed;

  /// 프로필 편집 — 저장 안 하고 나갈 때 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'바꾼 내용을 버릴까요?'**
  String get walkProfileDiscardTitle;

  /// 프로필 편집 — 버리기 확인 본문
  ///
  /// In ko, this message translates to:
  /// **'저장하지 않은 변경이 사라집니다.'**
  String get walkProfileDiscardBody;

  /// 프로필 편집 — 버리기 확인 버튼
  ///
  /// In ko, this message translates to:
  /// **'버리기'**
  String get walkProfileDiscard;

  /// 하단 탭 — 기록(일기 · 지도 · 걷기를 묶는다). 기록 탭 앱바 제목
  ///
  /// In ko, this message translates to:
  /// **'기록'**
  String get walkShellTabLog;

  /// 하단 탭 — 도구(알람 · 일정 · 날씨 · 길찾기를 묶는다). 도구 탭 앱바 제목
  ///
  /// In ko, this message translates to:
  /// **'도구'**
  String get walkShellTabTools;

  /// 도구 탭 상단 탭 — 알람
  ///
  /// In ko, this message translates to:
  /// **'알람'**
  String get walkToolsTabAlarm;

  /// 도구 탭 상단 탭 — 일정
  ///
  /// In ko, this message translates to:
  /// **'일정'**
  String get walkToolsTabSchedule;

  /// 기록 탭 상단 탭 — 걷기
  ///
  /// In ko, this message translates to:
  /// **'걷기'**
  String get walkLogTabWalk;

  /// 물어보기 벤더 — Anthropic 의 제품 이름(번역하지 않음)
  ///
  /// In ko, this message translates to:
  /// **'Claude'**
  String get walkChatVendorClaude;

  /// 물어보기 벤더 — Claude 를 만든 회사 이름(번역하지 않음)
  ///
  /// In ko, this message translates to:
  /// **'Anthropic'**
  String get walkChatVendorAnthropic;

  /// 물어보기 벤더 — OpenAI 의 제품 이름(번역하지 않음)
  ///
  /// In ko, this message translates to:
  /// **'GPT'**
  String get walkChatVendorGpt;

  /// 물어보기 벤더 — GPT 를 만든 회사 이름(번역하지 않음)
  ///
  /// In ko, this message translates to:
  /// **'OpenAI'**
  String get walkChatVendorOpenAi;

  /// 물어보기 설정 — 미연결일 때 연결 행 제목
  ///
  /// In ko, this message translates to:
  /// **'AI 연결'**
  String get walkChatConnectTitle;

  /// 미연결일 때 연결 행 부제
  ///
  /// In ko, this message translates to:
  /// **'Claude · GPT 중 하나의 키를 넣으면 물어보기를 쓸 수 있어요'**
  String get walkChatConnectDescription;

  /// 미연결일 때 연결 행 오른쪽 동작 문구(primary)
  ///
  /// In ko, this message translates to:
  /// **'연결하기'**
  String get walkChatConnectAction;

  /// 연결 행 오른쪽 — 키 확인됨
  ///
  /// In ko, this message translates to:
  /// **'연결됨'**
  String get walkChatKeyStatusValid;

  /// 연결 행 오른쪽 — 저장만 하고 아직 확인 못 함
  ///
  /// In ko, this message translates to:
  /// **'확인 전'**
  String get walkChatKeyStatusUnverified;

  /// 연결 행 오른쪽 — 키가 거절됨(오류 색)
  ///
  /// In ko, this message translates to:
  /// **'키를 확인해 주세요'**
  String get walkChatKeyStatusInvalid;

  /// 키 입력칸 보기 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'키 보기'**
  String get walkChatKeyShow;

  /// 키 입력칸 숨기기 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'키 숨기기'**
  String get walkChatKeyHide;

  /// 키 입력칸 — 이 벤더의 접두사가 아닐 때
  ///
  /// In ko, this message translates to:
  /// **'{vendor} 키는 {prefix} 로 시작해요'**
  String walkChatKeyWrongPrefix(String vendor, String prefix);

  /// 키 입력칸 — 다른 벤더의 키 모양일 때
  ///
  /// In ko, this message translates to:
  /// **'{vendor} 키 같아요'**
  String walkChatKeyOtherVendor(String vendor);

  /// 키 입력칸 — 확인 호출이 키를 거절했을 때
  ///
  /// In ko, this message translates to:
  /// **'이 키로는 연결되지 않아요'**
  String get walkChatKeyInvalid;

  /// 키 등록 전 요금 경고 제목
  ///
  /// In ko, this message translates to:
  /// **'{vendor} 키를 등록할까요?'**
  String walkChatCostWarningTitle(String vendor);

  /// 키 등록 전 요금 경고 본문 — 회사 이름(Anthropic 등)
  ///
  /// In ko, this message translates to:
  /// **'이 API 를 쓰면 {company} 에 요금이 청구될 수 있어요.'**
  String walkChatCostWarningBody(String company);

  /// 요금 경고 확인 버튼
  ///
  /// In ko, this message translates to:
  /// **'확인'**
  String get walkChatCostWarningConfirm;

  /// 키 확인 · 등록 성공 스낵바
  ///
  /// In ko, this message translates to:
  /// **'{vendor} 에 연결했어요'**
  String walkChatConnected(String vendor);

  /// 확인 호출이 닿지 않아 확인 없이 저장했을 때 스낵바
  ///
  /// In ko, this message translates to:
  /// **'키를 저장했어요. 연결되면 확인할게요'**
  String get walkChatSavedUnverified;

  /// 벤더 고르기 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'AI 고르기'**
  String get walkChatVendorSheetTitle;

  /// 물어보기 설정: 연결됨일 때 벤더 바꾸기 행
  ///
  /// In ko, this message translates to:
  /// **'다른 AI 로 바꾸기'**
  String get walkChatSettingsSwitchVendor;

  /// 벤더 바꾸기 확인 창 제목 — 새 벤더
  ///
  /// In ko, this message translates to:
  /// **'{vendor} 로 바꿀까요?'**
  String walkChatSwitchVendorTitle(String vendor);

  /// 벤더 바꾸기 확인 창 본문 — 새 벤더 회사 · 지금 벤더 · 새 벤더
  ///
  /// In ko, this message translates to:
  /// **'이 API 를 쓰면 {company} 에 요금이 청구될 수 있어요. 지금 연결된 {oldVendor} 키는 이 폰에서 지워지고, 다음 질문 때 전송 동의를 다시 받아요. 지금 대화는 {vendor} 로 이어져요.'**
  String walkChatSwitchVendorBody(
    String company,
    String oldVendor,
    String vendor,
  );

  /// 벤더 바꾸기 확인 버튼
  ///
  /// In ko, this message translates to:
  /// **'바꾸기'**
  String get walkChatSwitchVendorAction;

  /// 벤더 바꾸기 성공 스낵바
  ///
  /// In ko, this message translates to:
  /// **'{vendor} 로 바꿨어요'**
  String walkChatSwitchedVendor(String vendor);

  /// 벤더 바꾸기 — 확인 호출이 닿지 않아 확인 없이 바꿨을 때 스낵바
  ///
  /// In ko, this message translates to:
  /// **'{vendor}(으)로 바꿨어요. 키는 아직 확인하지 못했어요'**
  String walkChatSwitchedUnverified(String vendor);

  /// 채팅 탭 전송 동의: 벤더를 바꿔 대화를 이어 갈 때 더하는 한 줄
  ///
  /// In ko, this message translates to:
  /// **'지금 대화의 이전 내용도 {vendor} 로 보내져요.'**
  String walkChatConsentContinues(String vendor);

  /// 연결 끊기 성공 스낵바
  ///
  /// In ko, this message translates to:
  /// **'연결을 끊었어요'**
  String get walkChatDisconnected;

  /// 키 입력칸 — sk-ant- 로 시작하지만 API 키가 아닐 때(관리 키 등)
  ///
  /// In ko, this message translates to:
  /// **'API 키가 아니에요. Console 의 API Keys 에서 만든 키를 넣어 주세요'**
  String get walkChatKeyNotApiKey;

  /// 보안 저장소에서 키를 지우지 못해 연결을 끊지 못했을 때 스낵바
  ///
  /// In ko, this message translates to:
  /// **'연결을 끊지 못했어요'**
  String get walkChatSettingsDisconnectFailed;

  /// 대화 목록: 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'대화 목록'**
  String get walkChatHistoryTitle;

  /// 대화 목록: 저장된 대화가 없을 때 빈 상태
  ///
  /// In ko, this message translates to:
  /// **'저장된 대화가 없어요'**
  String get walkChatHistoryEmpty;

  /// 대화 목록: 행 부제의 질문 수
  ///
  /// In ko, this message translates to:
  /// **'질문 {count}개'**
  String walkChatHistoryTurns(int count);

  /// 대화 목록: 행 메뉴 — 대화 이름 바꾸기
  ///
  /// In ko, this message translates to:
  /// **'이름 바꾸기'**
  String get walkChatHistoryRename;

  /// 대화 목록: 목록 아래 안내 한 줄 · 행 길게 누르기 스크린 리더 설명
  ///
  /// In ko, this message translates to:
  /// **'대화를 길게 누르면 이름 바꾸기 · 지우기'**
  String get walkChatHistoryLongPressHint;

  /// 대화 목록: 이름 바꾸기 입력칸 힌트
  ///
  /// In ko, this message translates to:
  /// **'대화 이름'**
  String get walkChatHistoryRenameHint;

  /// 대화 목록: 대화 하나 삭제 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'이 대화를 지울까요?'**
  String get walkChatHistoryDeleteTitle;

  /// 대화 목록: 대화 하나 삭제 확인 본문
  ///
  /// In ko, this message translates to:
  /// **'질문과 답이 이 폰에서 지워져요.'**
  String get walkChatHistoryDeleteBody;

  /// 대화 목록: 앱바 메뉴 — 모든 대화 삭제
  ///
  /// In ko, this message translates to:
  /// **'대화 모두 지우기'**
  String get walkChatHistoryDeleteAll;

  /// 대화 목록: 모두 지우기 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'대화를 모두 지울까요?'**
  String get walkChatHistoryDeleteAllTitle;

  /// 대화 목록: 모두 지우기 확인 본문 — 지울 대화 수
  ///
  /// In ko, this message translates to:
  /// **'대화 {count}개를 지워요. 위키와 사용량 기록은 남아요.'**
  String walkChatHistoryDeleteAllBody(int count);

  /// 대화 목록: 모두 지우기 확인 버튼
  ///
  /// In ko, this message translates to:
  /// **'모두 지우기'**
  String get walkChatHistoryDeleteAllConfirm;

  /// 물어보기 설정: 대화 기록 섹션 머리글
  ///
  /// In ko, this message translates to:
  /// **'대화 기록'**
  String get walkChatHistorySettingsHeader;

  /// 물어보기 설정: 대화 보관 기간 행 · 고르기 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'대화 보관 기간'**
  String get walkChatHistoryRetention;

  /// 물어보기 설정: 대화 보관 기간 — 지우지 않음
  ///
  /// In ko, this message translates to:
  /// **'지우지 않음'**
  String get walkChatHistoryRetentionNever;

  /// 물어보기 설정: 대화 보관 기간 — 30일
  ///
  /// In ko, this message translates to:
  /// **'30일'**
  String get walkChatHistoryRetention30d;

  /// 물어보기 설정: 대화 보관 기간 — 90일
  ///
  /// In ko, this message translates to:
  /// **'90일'**
  String get walkChatHistoryRetention90d;

  /// 물어보기 설정: 대화 보관 기간 아래 안내
  ///
  /// In ko, this message translates to:
  /// **'보관 기간이 지난 대화는 다음에 앱을 열 때 지워져요. 사용량 기록은 13개월 동안 남아요.'**
  String get walkChatHistoryRetentionNote;

  /// 물어보기 설정: 사용량 행 · 사용량 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'사용량'**
  String get walkChatUsageTitle;

  /// 사용량 화면: 이전 달 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'지난 달'**
  String get walkChatUsagePrevMonth;

  /// 사용량 화면: 다음 달 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'다음 달'**
  String get walkChatUsageNextMonth;

  /// 사용량 화면: 합계 — 질문 수
  ///
  /// In ko, this message translates to:
  /// **'질문'**
  String get walkChatUsageQuestions;

  /// 사용량 화면: 합계 — 입력 토큰
  ///
  /// In ko, this message translates to:
  /// **'입력 토큰'**
  String get walkChatUsageInput;

  /// 사용량 화면: 합계 — 출력 토큰
  ///
  /// In ko, this message translates to:
  /// **'출력 토큰'**
  String get walkChatUsageOutput;

  /// 사용량 화면: 합계 — 캐시 읽기 토큰
  ///
  /// In ko, this message translates to:
  /// **'캐시 읽기 토큰'**
  String get walkChatUsageCacheRead;

  /// 사용량 화면 — 달 합계(질문 · 토큰) 묶음의 섹션 머리
  ///
  /// In ko, this message translates to:
  /// **'합계'**
  String get walkChatUsageTotals;

  /// 사용량 화면: 모델별 섹션 머리글
  ///
  /// In ko, this message translates to:
  /// **'모델별'**
  String get walkChatUsageByModel;

  /// 사용량 화면: 위키 정리 쓰임 줄 꼬리표
  ///
  /// In ko, this message translates to:
  /// **'위키 정리'**
  String get walkChatUsageWikiDistill;

  /// 사용량 화면: 모델 한 줄 부제 — 자리 구분한 숫자 글
  ///
  /// In ko, this message translates to:
  /// **'질문 {questions} · 입력 {input} · 출력 {output}'**
  String walkChatUsageModelLine(String questions, String input, String output);

  /// 사용량 화면: 빈 달 안내
  ///
  /// In ko, this message translates to:
  /// **'이 달에는 사용 기록이 없어요'**
  String get walkChatUsageEmpty;

  /// 사용량 화면: 맨 아래 요금 안내
  ///
  /// In ko, this message translates to:
  /// **'요금은 각 벤더 콘솔에서 확인하세요. 임시 대화도 숫자만 함께 세요.'**
  String get walkChatUsageCostNote;

  /// 사용량 화면 ⋮: 사용량 기록 지우기
  ///
  /// In ko, this message translates to:
  /// **'사용량 기록 지우기'**
  String get walkChatUsageClear;

  /// 사용량 화면: 지우기 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'사용량 기록을 모두 지울까요?'**
  String get walkChatUsageClearTitle;

  /// 사용량 화면: 지우기 확인 본문
  ///
  /// In ko, this message translates to:
  /// **'토큰 숫자 기록만 지워지고 대화는 남아요.'**
  String get walkChatUsageClearBody;

  /// 물어보기 설정: 대화 모두 지우기 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'대화를 지우지 못했어요'**
  String get walkChatHistoryDeleteAllFailed;

  /// 대화 목록: 목록 읽기 실패 안내
  ///
  /// In ko, this message translates to:
  /// **'대화 목록을 불러오지 못했어요'**
  String get walkChatHistoryLoadFailed;

  /// 대화 목록: 대화 하나 삭제 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'대화를 지우지 못했어요'**
  String get walkChatHistoryDeleteFailed;

  /// 대화 목록: 이름 바꾸기 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'이름을 바꾸지 못했어요'**
  String get walkChatHistoryRenameFailed;

  /// 물어보기 설정: 대화 보관 기간 저장 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'보관 기간을 바꾸지 못했어요'**
  String get walkChatHistoryRetentionFailed;

  /// 채팅 탭: 뒤로가기 · 새 대화로 저장된 대화를 닫았을 때 스낵바(다시 열기 동작과 함께)
  ///
  /// In ko, this message translates to:
  /// **'대화를 닫았어요'**
  String get walkChatClosedSnack;

  /// 채팅 탭: 닫은 대화를 되돌리는 스낵바 동작
  ///
  /// In ko, this message translates to:
  /// **'다시 열기'**
  String get walkChatReopen;

  /// 채팅 탭 첫 화면: 1시간 안에 나눈 대화를 이어가는 카드의 보조 줄. when 은 상대 시각(방금 · n분 전)
  ///
  /// In ko, this message translates to:
  /// **'이어서 대화하기 · {when}'**
  String walkChatResumeSubtitle(String when);

  /// 채팅 탭 이어가기 카드의 상대 시각 — 1분 안
  ///
  /// In ko, this message translates to:
  /// **'방금'**
  String get walkChatResumeJustNow;

  /// 채팅 탭 이어가기 카드의 상대 시각 — 1시간 안
  ///
  /// In ko, this message translates to:
  /// **'{minutes}분 전'**
  String walkChatResumeMinutesAgo(int minutes);

  /// 사용량 화면: 읽기 실패 안내
  ///
  /// In ko, this message translates to:
  /// **'사용량을 불러오지 못했어요'**
  String get walkChatUsageLoadFailed;

  /// 사용량 화면: 지우기 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'사용량 기록을 지우지 못했어요'**
  String get walkChatUsageClearFailed;

  /// 비용 화면: 단위 고르기 — 일
  ///
  /// In ko, this message translates to:
  /// **'일'**
  String get walkChatCostPeriodDay;

  /// 비용 화면: 단위 고르기 — 주
  ///
  /// In ko, this message translates to:
  /// **'주'**
  String get walkChatCostPeriodWeek;

  /// 비용 화면: 단위 고르기 — 월
  ///
  /// In ko, this message translates to:
  /// **'월'**
  String get walkChatCostPeriodMonth;

  /// 비용 화면: 이번 기간 이름(일)
  ///
  /// In ko, this message translates to:
  /// **'오늘'**
  String get walkChatCostCurrentDay;

  /// 비용 화면: 이번 기간 이름(주)
  ///
  /// In ko, this message translates to:
  /// **'이번 주'**
  String get walkChatCostCurrentWeek;

  /// 비용 화면: 이번 기간 이름(월)
  ///
  /// In ko, this message translates to:
  /// **'이번 달'**
  String get walkChatCostCurrentMonth;

  /// 비용 화면: 지난 기간 이름(일)
  ///
  /// In ko, this message translates to:
  /// **'어제'**
  String get walkChatCostPreviousDay;

  /// 비용 화면: 지난 기간 이름(주)
  ///
  /// In ko, this message translates to:
  /// **'지난주'**
  String get walkChatCostPreviousWeek;

  /// 비용 화면: 지난 기간 이름(월)
  ///
  /// In ko, this message translates to:
  /// **'지난달'**
  String get walkChatCostPreviousMonth;

  /// 비용 화면: 맨 위 합계 제목 — label 은 '이번 달' 같은 이번 기간 이름
  ///
  /// In ko, this message translates to:
  /// **'{label} 추정 비용'**
  String walkChatCostHeadline(String label);

  /// 비용 화면: 지난 기간 금액 — label 은 '지난달' 같은 이름, amount 는 '$0.12' 같은 금액 글
  ///
  /// In ko, this message translates to:
  /// **'{label} {amount}'**
  String walkChatCostPrevious(String label, String amount);

  /// 비용 화면: 주 기간 표시 — 시작 · 끝 날짜 글
  ///
  /// In ko, this message translates to:
  /// **'{start} – {end}'**
  String walkChatCostRange(String start, String end);

  /// 비용 화면: 벤더별 섹션 머리글
  ///
  /// In ko, this message translates to:
  /// **'벤더별'**
  String get walkChatCostByVendor;

  /// 비용 화면: 기능별 섹션 머리글
  ///
  /// In ko, this message translates to:
  /// **'기능별'**
  String get walkChatCostByFeature;

  /// 비용 화면: 기능 — 물어보기(대화 · 추천 질문)
  ///
  /// In ko, this message translates to:
  /// **'물어보기'**
  String get walkChatCostFeatureChat;

  /// 비용 화면: 기능 — 일기 초안 · 스토리 고르기 · AI로 채우기
  ///
  /// In ko, this message translates to:
  /// **'일기 자동 생성'**
  String get walkChatCostFeatureDiary;

  /// 비용 화면: 기능 — 위키 정리 · 대화 자동 기억
  ///
  /// In ko, this message translates to:
  /// **'자동 기억 · 위키'**
  String get walkChatCostFeatureMemory;

  /// 비용 화면: 기능 — 그림 만들기
  ///
  /// In ko, this message translates to:
  /// **'그림 만들기'**
  String get walkChatCostFeatureImage;

  /// 비용 화면: 기능 — 그 밖
  ///
  /// In ko, this message translates to:
  /// **'기타'**
  String get walkChatCostFeatureOther;

  /// 비용 화면: 한 줄 부제 — 자리 구분한 숫자 글
  ///
  /// In ko, this message translates to:
  /// **'요청 {requests} · 입력 {input} · 출력 {output}'**
  String walkChatCostLine(String requests, String input, String output);

  /// 비용 화면: 맨 아래 추정치 안내 — date 는 가격 기준일 글
  ///
  /// In ko, this message translates to:
  /// **'추정치예요. 실제 청구 금액은 각 벤더 콘솔에서 확인하세요. 가격 기준일 {date}. 임시 대화도 함께 세요.'**
  String walkChatCostEstimateNote(String date);

  /// 비용 화면: 고른 기간에 단가를 모르는 요청이 있을 때 — count 는 자리 구분한 숫자 글
  ///
  /// In ko, this message translates to:
  /// **'가격을 모르는 모델의 요청 {count}건은 금액에 넣지 않았어요(—로 표시).'**
  String walkChatCostUnpricedNote(String count);

  /// 비용 화면: 고른 기간이 비었을 때
  ///
  /// In ko, this message translates to:
  /// **'이 기간에는 사용 기록이 없어요'**
  String get walkChatCostEmptyBucket;

  /// 비용 화면: 그래프 전체가 비었을 때
  ///
  /// In ko, this message translates to:
  /// **'아직 사용 기록이 없어요'**
  String get walkChatCostEmpty;

  /// 비용 화면: 그래프 전체 스크린 리더 요약
  ///
  /// In ko, this message translates to:
  /// **'추정 비용 막대그래프, 기간 {count}개, 합계 {total}, 가장 큰 기간 {maxLabel} {maxAmount}'**
  String walkChatCostChartSemantics(
    String count,
    String total,
    String maxLabel,
    String maxAmount,
  );

  /// 비용 화면: 막대 하나 스크린 리더 글
  ///
  /// In ko, this message translates to:
  /// **'{label}, {amount}'**
  String walkChatCostBarSemantics(String label, String amount);

  /// 물어보기 ⋮: 임시 대화로 시작
  ///
  /// In ko, this message translates to:
  /// **'임시 대화로 시작'**
  String get walkChatTemporaryStart;

  /// 물어보기: 임시 대화 배너 — 벤더(회사) 이름
  ///
  /// In ko, this message translates to:
  /// **'임시 대화 · 이 폰에 저장되지 않아요. 질문과 찾은 기록은 {vendor}에 전송되고, 그곳의 보관 정책은 앱이 정할 수 없어요.'**
  String walkChatTemporaryBanner(String vendor);

  /// 물어보기: 말풍선 길게 누르기 시트 — 턴 지우기
  ///
  /// In ko, this message translates to:
  /// **'이 질문과 답 지우기'**
  String get walkChatTurnDelete;

  /// 물어보기: 말풍선 길게 누르기 시트 — 답을 작업 폴더에 파일로 저장
  ///
  /// In ko, this message translates to:
  /// **'파일로 저장'**
  String get walkChatSaveToFile;

  /// 물어보기: 답을 작업 폴더에 저장한 뒤 스낵바
  ///
  /// In ko, this message translates to:
  /// **'작업 폴더에 저장했어요'**
  String get walkChatSavedToWorkspace;

  /// 물어보기: 답 파일 저장 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'저장하지 못했어요'**
  String get walkChatSaveFailed;

  /// 물어보기: 턴 지우기 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'이 질문과 답을 지울까요?'**
  String get walkChatTurnDeleteTitle;

  /// 물어보기: 턴 지우기 확인 본문
  ///
  /// In ko, this message translates to:
  /// **'이 대화에서 빠지고, 다음 질문의 문맥에도 들어가지 않아요.'**
  String get walkChatTurnDeleteBody;

  /// 물어보기 모델 고르기 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'모델 고르기'**
  String get walkChatModelPickerTitle;

  /// 물어보기 앱바 설정 버튼 툴팁 · 대화 설정 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'대화 설정'**
  String get walkChatQuickSettings;

  /// 대화 설정 시트 — 모델 행 제목(아래에 지금 모델 이름)
  ///
  /// In ko, this message translates to:
  /// **'모델'**
  String get walkChatModelRowTitle;

  /// 대화 설정 시트 — 내 기록 참고 스위치 제목
  ///
  /// In ko, this message translates to:
  /// **'내 기록 참고'**
  String get walkChatUseRecordsTitle;

  /// 내 기록 참고가 켜졌을 때 스위치 설명 — 찾아보는 기록 종류
  ///
  /// In ko, this message translates to:
  /// **'일기 · 걸음 · 위치 · 알람 · 날씨 · 위키를 찾아보고 답해요'**
  String get walkChatUseRecordsOnHint;

  /// 내 기록 참고가 꺼졌을 때 스위치 설명
  ///
  /// In ko, this message translates to:
  /// **'내 기록 없이 답해요'**
  String get walkChatUseRecordsOffHint;

  /// 모델 고르기 시트 — 추천 모델 배지
  ///
  /// In ko, this message translates to:
  /// **'추천'**
  String get walkChatModelRecommended;

  /// 모델 고르기 시트 — 처음 보는 모델 배지(번역하지 않음)
  ///
  /// In ko, this message translates to:
  /// **'NEW'**
  String get walkChatModelNew;

  /// 모델 고르기 시트 — 지금 쓰는 모델 체크 표시의 접근성 라벨
  ///
  /// In ko, this message translates to:
  /// **'사용 중'**
  String get walkChatModelInUse;

  /// 모델 고르기 시트 — 사진 입력을 못 받는 모델 행 부제 덧붙임
  ///
  /// In ko, this message translates to:
  /// **'사진은 못 봐요'**
  String get walkChatModelNoImages;

  /// 모델 칩 오른쪽 위 점의 접근성 라벨
  ///
  /// In ko, this message translates to:
  /// **'새 모델이 있어요'**
  String get walkChatModelNewerAvailable;

  /// 모델 고르기 시트 — 빠른 출력 스위치 제목
  ///
  /// In ko, this message translates to:
  /// **'빠르게 답하기'**
  String get walkChatFastMode;

  /// 빠른 출력 스위치 부제 — 요금 배수(정수면 '2', 아니면 소수 한 자리)
  ///
  /// In ko, this message translates to:
  /// **'답이 더 빨리 나오지만 요금이 더 들어요(약 {factor}배)'**
  String walkChatFastModeSubtitle(String factor);

  /// 빠른 출력을 처음 켤 때 요금 확인 창 제목
  ///
  /// In ko, this message translates to:
  /// **'빠르게 답하기를 켤까요?'**
  String get walkChatFastModeConfirmTitle;

  /// 빠른 출력 요금 확인 창 본문 — 벤더 회사 이름 · 요금 배수
  ///
  /// In ko, this message translates to:
  /// **'이 모드로 답할 때마다 {company} 요금이 약 {factor}배 들어요.'**
  String walkChatFastModeConfirmBody(String company, String factor);

  /// 빠른 출력 요금 확인 창 확인 버튼
  ///
  /// In ko, this message translates to:
  /// **'켜기'**
  String get walkChatFastModeConfirmAction;

  /// 물어보기 탭 — 모델 목록이 없어 물을 수 없을 때(noModels) 안내
  ///
  /// In ko, this message translates to:
  /// **'모델 목록을 받지 못했어요'**
  String get walkChatNoModelsTitle;

  /// 물어보기 탭 스낵바 — 고른 모델이 목록에서 사라져 추천으로 되돌림(한 번)
  ///
  /// In ko, this message translates to:
  /// **'고른 모델이 없어져 추천 모델로 바꿨어요'**
  String get walkChatModelReplacedNotice;

  /// 물어보기 설정 — 모델 행 제목
  ///
  /// In ko, this message translates to:
  /// **'모델'**
  String get walkChatSettingsModel;

  /// 물어보기 설정 모델 행 부제 — 빠른 출력이 켜져 있을 때
  ///
  /// In ko, this message translates to:
  /// **'{model} · 빠르게'**
  String walkChatSettingsModelFast(String model);

  /// 물어보기 설정 모델 행 부제 — 모델 목록이 없을 때(누르면 다시 받음)
  ///
  /// In ko, this message translates to:
  /// **'목록을 받지 못했어요 · 다시 시도'**
  String get walkChatSettingsModelsUnavailable;

  /// 위키 화면 앱바 제목
  ///
  /// In ko, this message translates to:
  /// **'위키'**
  String get walkChatWikiTitle;

  /// 위키 화면: 메모가 없을 때 안내
  ///
  /// In ko, this message translates to:
  /// **'대화에서 [위키로 정리]를 누르면 남길 내용을 골라 저장할 수 있어요'**
  String get walkChatWikiEmpty;

  /// 위키 화면 맨 위 안내 — 색인 · 본문이 가는 벤더 이름
  ///
  /// In ko, this message translates to:
  /// **'위키 색인(제목 · 요약)은 질문할 때마다, 본문은 모델이 필요할 때 {vendor}로 보내져요. 임시 대화에는 보내지 않아요.'**
  String walkChatWikiNotice(String vendor);

  /// 위키 화면: 색인 상한에 걸려 빠진 메모 수 행(누르면 색인 크기 시트)
  ///
  /// In ko, this message translates to:
  /// **'색인에 안 실린 메모 {count}개 · 색인 크기 바꾸기'**
  String walkChatWikiNotIndexed(int count);

  /// 위키 화면: 색인 밖 메모 행 아이콘의 읽기 이름
  ///
  /// In ko, this message translates to:
  /// **'색인에 안 실림'**
  String get walkChatWikiNotIndexedRow;

  /// 위키 화면 앱바: 메모 직접 추가
  ///
  /// In ko, this message translates to:
  /// **'메모 추가'**
  String get walkChatWikiAdd;

  /// 메모 편집 화면 앱바: 새 메모
  ///
  /// In ko, this message translates to:
  /// **'새 메모'**
  String get walkChatWikiNewTitle;

  /// 메모 편집 화면 앱바 · 메모 화면 [편집] 버튼
  ///
  /// In ko, this message translates to:
  /// **'메모 편집'**
  String get walkChatWikiEditTitle;

  /// 메모 편집: 제목 칸
  ///
  /// In ko, this message translates to:
  /// **'제목'**
  String get walkChatWikiFieldTitle;

  /// 메모 편집: 한 줄 요약 칸
  ///
  /// In ko, this message translates to:
  /// **'한 줄 요약'**
  String get walkChatWikiFieldSummary;

  /// 메모 편집: 한 줄 요약 칸 아래 도움말
  ///
  /// In ko, this message translates to:
  /// **'질문할 때마다 모델에게 보여요'**
  String get walkChatWikiFieldSummaryHelp;

  /// 메모 편집: 본문 칸
  ///
  /// In ko, this message translates to:
  /// **'본문'**
  String get walkChatWikiFieldBody;

  /// 메모 편집: 제목이 비었을 때 칸 아래 오류
  ///
  /// In ko, this message translates to:
  /// **'제목을 적어 주세요'**
  String get walkChatWikiErrorEmptyTitle;

  /// 메모 편집: 요약이 비었을 때 칸 아래 오류
  ///
  /// In ko, this message translates to:
  /// **'한 줄 요약을 적어 주세요'**
  String get walkChatWikiErrorEmptySummary;

  /// 메모 편집: 저장 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'저장하지 못했어요'**
  String get walkChatWikiErrorSave;

  /// 메모 편집: 링크를 넣으면 본문 상한을 넘을 때 스낵바
  ///
  /// In ko, this message translates to:
  /// **'본문이 길어 링크를 넣지 못했어요'**
  String get walkChatWikiLinkTooLong;

  /// 메모 편집: 본문에 메모 링크 넣기 버튼
  ///
  /// In ko, this message translates to:
  /// **'메모 링크'**
  String get walkChatWikiLinkNote;

  /// 메모 편집: 본문에 일기 링크 넣기 버튼
  ///
  /// In ko, this message translates to:
  /// **'일기 링크'**
  String get walkChatWikiLinkEntry;

  /// 메모 고르기 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'메모 고르기'**
  String get walkChatWikiPickNoteTitle;

  /// 메모 고르기 시트: 검색 칸 힌트
  ///
  /// In ko, this message translates to:
  /// **'제목으로 찾기'**
  String get walkChatWikiPickNoteSearch;

  /// 일기 고르기 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'일기 고르기'**
  String get walkChatWikiPickEntryTitle;

  /// 일기 고르기 시트: 출처 대화가 인용한 일기 머리
  ///
  /// In ko, this message translates to:
  /// **'이 대화의 근거 일기'**
  String get walkChatWikiPickEntrySuggested;

  /// 일기 고르기 시트: 날짜 고르기 버튼
  ///
  /// In ko, this message translates to:
  /// **'날짜로 찾기'**
  String get walkChatWikiPickEntryByDate;

  /// 일기 고르기 시트: 고른 날에 기록이 없을 때
  ///
  /// In ko, this message translates to:
  /// **'그날 기록이 없어요'**
  String get walkChatWikiPickEntryNone;

  /// 메모 편집: 저장 성공 스낵바
  ///
  /// In ko, this message translates to:
  /// **'위키에 저장했어요'**
  String get walkChatWikiSaved;

  /// 위키 화면 앱바: 검색 열기 버튼
  ///
  /// In ko, this message translates to:
  /// **'메모 찾기'**
  String get walkChatWikiSearch;

  /// 위키 화면: 검색칸 힌트
  ///
  /// In ko, this message translates to:
  /// **'제목 · 요약 · 본문에서 찾기'**
  String get walkChatWikiSearchHint;

  /// 위키 화면: 검색 닫기 버튼
  ///
  /// In ko, this message translates to:
  /// **'검색 닫기'**
  String get walkChatWikiSearchClose;

  /// 위키 화면: 검색 결과 없음
  ///
  /// In ko, this message translates to:
  /// **'\'{query}\'에 맞는 메모가 없어요'**
  String walkChatWikiSearchNoResults(String query);

  /// 메모 화면 앱바: 본문을 클립보드로 복사
  ///
  /// In ko, this message translates to:
  /// **'본문 복사'**
  String get walkChatWikiCopy;

  /// 메모 화면: 복사 성공 스낵바
  ///
  /// In ko, this message translates to:
  /// **'본문을 복사했어요'**
  String get walkChatWikiCopied;

  /// 말풍선 길게 누르기 시트: 이 말풍선으로 위키 메모 만들기
  ///
  /// In ko, this message translates to:
  /// **'위키에 추가'**
  String get walkChatWikiAddFromBubble;

  /// 위키 화면 ⋮: 모두 지우기 항목
  ///
  /// In ko, this message translates to:
  /// **'위키 모두 지우기'**
  String get walkChatWikiDeleteAll;

  /// 위키 모두 지우기 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'위키를 모두 지울까요?'**
  String get walkChatWikiDeleteAllTitle;

  /// 위키 모두 지우기 확인 본문 — 지울 메모 수
  ///
  /// In ko, this message translates to:
  /// **'메모 {count}개를 지워요. 대화와 사용량 기록은 남아요.'**
  String walkChatWikiDeleteAllBody(int count);

  /// 위키 모두 지우기 확인 버튼
  ///
  /// In ko, this message translates to:
  /// **'모두 지우기'**
  String get walkChatWikiDeleteAllConfirm;

  /// 메모 화면: 삭제 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'이 메모를 지울까요?'**
  String get walkChatWikiNoteDeleteTitle;

  /// 메모 화면: 삭제 확인 본문
  ///
  /// In ko, this message translates to:
  /// **'다른 메모의 링크는 \'지워진 메모\'로 남아요.'**
  String get walkChatWikiNoteDeleteBody;

  /// 메모 화면: 역링크 목록 머리
  ///
  /// In ko, this message translates to:
  /// **'이 메모를 가리키는 메모'**
  String get walkChatWikiBacklinks;

  /// 메모 화면: 출처 대화 열기 버튼
  ///
  /// In ko, this message translates to:
  /// **'대화 보기'**
  String get walkChatWikiOpenConversation;

  /// 메모 본문: 없는 메모를 가리키는 흐린 링크 칩
  ///
  /// In ko, this message translates to:
  /// **'지워진 메모'**
  String get walkChatWikiDeletedNote;

  /// 메모 본문: 휴지통 · 삭제된 일기를 가리키는 흐린 링크 칩
  ///
  /// In ko, this message translates to:
  /// **'지워진 일기'**
  String get walkChatWikiDeletedEntry;

  /// 메모 본문의 일기 칩으로 연 스토리 뷰어 머리
  ///
  /// In ko, this message translates to:
  /// **'위키의 일기'**
  String get walkChatWikiDiaryTitle;

  /// 위키 메모 수정일 — 날짜
  ///
  /// In ko, this message translates to:
  /// **'{date} 수정'**
  String walkChatWikiUpdated(String date);

  /// 위키 화면 · 메모 화면: 읽기 실패 안내
  ///
  /// In ko, this message translates to:
  /// **'위키를 불러오지 못했어요'**
  String get walkChatWikiLoadFailed;

  /// 위키 화면 · 메모 화면: 삭제 · 모두 지우기 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'메모를 지우지 못했어요'**
  String get walkChatWikiDeleteFailed;

  /// 물어보기 설정 · 색인 크기 시트: 위키 색인 크기 행 · 제목
  ///
  /// In ko, this message translates to:
  /// **'위키 색인 크기'**
  String get walkChatWikiIndexSize;

  /// 위키 색인 크기: 작게 단계
  ///
  /// In ko, this message translates to:
  /// **'작게'**
  String get walkChatWikiIndexSizeSmall;

  /// 위키 색인 크기: 기본 단계
  ///
  /// In ko, this message translates to:
  /// **'기본'**
  String get walkChatWikiIndexSizeStandard;

  /// 위키 색인 크기: 크게 단계
  ///
  /// In ko, this message translates to:
  /// **'크게'**
  String get walkChatWikiIndexSizeLarge;

  /// 위키 색인 크기: 모두 단계
  ///
  /// In ko, this message translates to:
  /// **'모두'**
  String get walkChatWikiIndexSizeAll;

  /// 색인 크기 시트: 단계 상한 — 자리 구분한 숫자 글
  ///
  /// In ko, this message translates to:
  /// **'최근 {notes}개 · {chars}자까지'**
  String walkChatWikiIndexSizeDetail(String notes, String chars);

  /// 색인 크기 시트: 모두 단계 상한 — 자리 구분한 숫자 글
  ///
  /// In ko, this message translates to:
  /// **'개수 제한 없음 · {chars}자까지'**
  String walkChatWikiIndexSizeAllDetail(String chars);

  /// 색인 크기 시트: 작게 안내
  ///
  /// In ko, this message translates to:
  /// **'질문마다 보내는 양이 가장 적어요'**
  String get walkChatWikiIndexSizeSmallNote;

  /// 색인 크기 시트: 크게 안내
  ///
  /// In ko, this message translates to:
  /// **'메모가 많을 때. 질문마다 토큰이 늘어요'**
  String get walkChatWikiIndexSizeLargeNote;

  /// 색인 크기 시트: 모두 안내
  ///
  /// In ko, this message translates to:
  /// **'안전 상한을 넘는 부분은 잘려요'**
  String get walkChatWikiIndexSizeAllNote;

  /// 색인 크기 시트 위쪽: 지금 위키 수 · 지금 크기 색인 글자 수
  ///
  /// In ko, this message translates to:
  /// **'지금 위키 {count}개 · 색인 약 {chars}자'**
  String walkChatWikiIndexSizeCurrent(int count, String chars);

  /// 물어보기 설정 · 위키 화면: 색인 크기 저장 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'색인 크기를 바꾸지 못했어요'**
  String get walkChatWikiIndexSizeFailed;

  /// 사용량 화면: 위키 절 헤더
  ///
  /// In ko, this message translates to:
  /// **'위키'**
  String get walkChatUsageWiki;

  /// 사용량 화면: 질문당 평균 색인 줄
  ///
  /// In ko, this message translates to:
  /// **'질문당 평균 색인'**
  String get walkChatUsageWikiIndexAvg;

  /// 사용량 화면: 평균 색인 값 — 자리 구분한 숫자 글
  ///
  /// In ko, this message translates to:
  /// **'{notes}개 · {chars}자'**
  String walkChatUsageWikiIndexAvgValue(String notes, String chars);

  /// 사용량 화면: read_wiki 를 부른 질문 줄
  ///
  /// In ko, this message translates to:
  /// **'read_wiki 를 부른 질문'**
  String get walkChatUsageWikiReadRatio;

  /// 사용량 화면: read_wiki 질문 수 / 전체 질문 수 — 자리 구분한 숫자 글
  ///
  /// In ko, this message translates to:
  /// **'{count} / {questions}'**
  String walkChatUsageWikiReadRatioValue(String count, String questions);

  /// 물어보기 ⋮: 지금 대화에서 위키 후보를 뽑는 항목
  ///
  /// In ko, this message translates to:
  /// **'위키로 정리'**
  String get walkChatWikiDistill;

  /// 위키로 정리 시트: 후보를 뽑는 동안
  ///
  /// In ko, this message translates to:
  /// **'이 대화에서 남길 내용을 고르는 중…'**
  String get walkChatWikiDistilling;

  /// 위키로 정리 시트: 후보가 없을 때
  ///
  /// In ko, this message translates to:
  /// **'남길 만한 내용을 찾지 못했어요'**
  String get walkChatWikiDistillNone;

  /// 위키로 정리 시트: 응답을 후보로 읽지 못했을 때
  ///
  /// In ko, this message translates to:
  /// **'정리하지 못했어요. 다시 해 보세요'**
  String get walkChatWikiDistillUnparsable;

  /// 위키로 정리 시트: 후보를 모두 처리하고 닫을 때 스낵바 — 저장한 수
  ///
  /// In ko, this message translates to:
  /// **'메모 {count}개를 저장했어요'**
  String walkChatWikiDistillDone(int count);

  /// 위키로 정리 시트: 실패 · 빈 결과 안내의 닫기 버튼
  ///
  /// In ko, this message translates to:
  /// **'닫기'**
  String get walkChatWikiDistillClose;

  /// 위키 후보 카드 라벨: 새 메모
  ///
  /// In ko, this message translates to:
  /// **'새 메모'**
  String get walkChatWikiCandidateNew;

  /// 위키 후보 카드 라벨: 기존 메모 고치기 — 메모 id
  ///
  /// In ko, this message translates to:
  /// **'[[{id}]] 고치기'**
  String walkChatWikiCandidateUpdate(int id);

  /// 위키 후보 카드(고치기): 지금 본문 머리
  ///
  /// In ko, this message translates to:
  /// **'지금'**
  String get walkChatWikiCandidateCurrent;

  /// 위키 후보 카드(고치기): 바뀔 본문 머리
  ///
  /// In ko, this message translates to:
  /// **'바뀔 내용'**
  String get walkChatWikiCandidateProposed;

  /// 위키 후보 카드 버튼: 편집 화면으로 열어 저장
  ///
  /// In ko, this message translates to:
  /// **'고쳐서 저장'**
  String get walkChatWikiCandidateEdit;

  /// 위키 후보 카드 버튼: 저장하지 않음
  ///
  /// In ko, this message translates to:
  /// **'버림'**
  String get walkChatWikiCandidateDiscard;

  /// 위키 후보 카드: 저장한 뒤 접힌 줄
  ///
  /// In ko, this message translates to:
  /// **'저장함'**
  String get walkChatWikiCandidateSavedLabel;

  /// 위키 후보 카드: 버린 뒤 접힌 줄
  ///
  /// In ko, this message translates to:
  /// **'버렸어요'**
  String get walkChatWikiCandidateDiscardedLabel;

  /// 지도 설정 화면 제목 · 앱 설정 바로가기
  ///
  /// In ko, this message translates to:
  /// **'지도 설정'**
  String get walkMapSettingsTitle;

  /// 지도 설정 — 위치 기록 스위치 행 제목
  ///
  /// In ko, this message translates to:
  /// **'위치 기록'**
  String get walkMapSettingsRecord;

  /// 지도 설정 — 위치 기록 스위치 설명
  ///
  /// In ko, this message translates to:
  /// **'이 폰에만 쌓이고 서버로 보내지 않아요'**
  String get walkMapSettingsRecordDescription;

  /// 지도 설정 — 보관 기간 행 제목 · 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'보관 기간'**
  String get walkMapSettingsRetention;

  /// 지도 설정 — 보관 기간 선택지
  ///
  /// In ko, this message translates to:
  /// **'3개월'**
  String get walkMapSettingsRetentionThreeMonths;

  /// 지도 설정 — 보관 기간 선택지
  ///
  /// In ko, this message translates to:
  /// **'1년'**
  String get walkMapSettingsRetentionOneYear;

  /// 지도 설정 — 보관 기간 선택지(기본)
  ///
  /// In ko, this message translates to:
  /// **'지우지 않음'**
  String get walkMapSettingsRetentionNever;

  /// 지도 설정 — 배터리 최적화 안내 행 제목
  ///
  /// In ko, this message translates to:
  /// **'배터리 최적화 제외'**
  String get walkMapSettingsBattery;

  /// 지도 설정 — 배터리 최적화 안내 행 설명
  ///
  /// In ko, this message translates to:
  /// **'제외하면 기록이 끊기지 않아요'**
  String get walkMapSettingsBatteryDescription;

  /// 지도 설정 — 권한 섹션 제목
  ///
  /// In ko, this message translates to:
  /// **'권한'**
  String get walkMapSettingsPermissions;

  /// 지도 설정 — 위치 항상 허용 권한 행 제목
  ///
  /// In ko, this message translates to:
  /// **'위치 항상 허용'**
  String get walkMapSettingsLocationAlways;

  /// 지도 설정 — 위치 항상 허용 권한 행 설명
  ///
  /// In ko, this message translates to:
  /// **'앱을 닫아도 기록하려면 필요해요'**
  String get walkMapSettingsLocationAlwaysDescription;

  /// 지도 설정 — 신체 활동 권한 행 제목
  ///
  /// In ko, this message translates to:
  /// **'신체 활동'**
  String get walkMapSettingsActivity;

  /// 지도 설정 — 신체 활동 권한 행 설명
  ///
  /// In ko, this message translates to:
  /// **'멈춰 있는 걸 알아채 배터리를 아껴요'**
  String get walkMapSettingsActivityDescription;

  /// 지도 설정 — 신체 활동 권한이 없어 정지 감지가 꺼진 상태(누르면 설정을 연다)
  ///
  /// In ko, this message translates to:
  /// **'정지 감지 꺼짐 ›'**
  String get walkMapSettingsStillOff;

  /// 지도 설정 — 알림 권한 행 제목
  ///
  /// In ko, this message translates to:
  /// **'알림'**
  String get walkMapSettingsNotification;

  /// 지도 설정 — 알림 권한 행 설명
  ///
  /// In ko, this message translates to:
  /// **'기록 중임을 알려요'**
  String get walkMapSettingsNotificationDescription;

  /// 지도 설정 — 모두 지우기 행 제목
  ///
  /// In ko, this message translates to:
  /// **'기록 모두 지우기'**
  String get walkMapSettingsDeleteAll;

  /// 지도 설정 — 모두 지우기 행 설명
  ///
  /// In ko, this message translates to:
  /// **'이 폰에 쌓인 위치 기록을 지워요'**
  String get walkMapSettingsDeleteAllDescription;

  /// 지도 설정 — 모두 지우기 확인 대화상자 제목
  ///
  /// In ko, this message translates to:
  /// **'위치 기록을 모두 지울까요?'**
  String get walkMapSettingsDeleteTitle;

  /// 지도 설정 — 모두 지우기 확인 대화상자 본문
  ///
  /// In ko, this message translates to:
  /// **'지운 기록은 되돌릴 수 없어요.'**
  String get walkMapSettingsDeleteBody;

  /// 지도 설정 — 모두 지운 뒤 스낵바
  ///
  /// In ko, this message translates to:
  /// **'위치 기록을 지웠어요'**
  String get walkMapSettingsDeleted;

  /// 지도 설정 — 항상 허용을 대화상자로 못 받았을 때 안내 스낵바
  ///
  /// In ko, this message translates to:
  /// **'위치를 \"항상 허용\"으로 바꿔야 기록할 수 있어요. 설정에서 바꿔 주세요'**
  String get walkMapSettingsNeedsAlways;

  /// 지도 설정 — 켜 두었지만 권한을 잃어 기록하지 못할 때 행 설명
  ///
  /// In ko, this message translates to:
  /// **'권한이 필요해 기록이 꺼져 있어요'**
  String get walkMapSettingsBlocked;

  /// 지도 — 항상 허용 · 위치 거부 안내 스낵바의 설정 열기 버튼
  ///
  /// In ko, this message translates to:
  /// **'설정 열기'**
  String get walkMapSettingsOpenSettings;

  /// 지도 — 권한을 묻기 전 이유 설명 제목
  ///
  /// In ko, this message translates to:
  /// **'위치를 항상 허용해 주세요'**
  String get walkMapRationaleTitle;

  /// 지도 — 권한을 묻기 전 이유 설명 본문
  ///
  /// In ko, this message translates to:
  /// **'앱을 닫아도 다닌 길을 남기려면 위치를 \"항상 허용\"해야 해요. 다음에 설정 화면이 열리면 \"항상 허용\"을 골라 주세요.\n\n신체 활동은 가만히 있을 때 기록을 쉬어 배터리를 아끼는 데, 알림은 기록 중임을 보여 주는 데 써요. 거부해도 기록은 돼요.\n\n위치 기록은 이 폰에만 남아요.'**
  String get walkMapRationaleBody;

  /// 지도 — 이유 설명의 계속 버튼
  ///
  /// In ko, this message translates to:
  /// **'계속'**
  String get walkMapRationaleContinue;

  /// 지도 설정 — 위치 권한이 거부돼 기록을 켜지 못했을 때 스낵바
  ///
  /// In ko, this message translates to:
  /// **'위치 권한이 없어 기록을 켜지 못했어요'**
  String get walkMapSettingsDenied;

  /// 지도 — 권한 흐름 · 서비스 시작이 오류로 실패했을 때 스낵바
  ///
  /// In ko, this message translates to:
  /// **'위치 기록을 켜지 못했어요. 잠시 뒤 다시 시도해 주세요'**
  String get walkMapEnableFailed;

  /// 설정 — 위치 기록 서비스를 멈추다 오류로 실패했을 때 스낵바
  ///
  /// In ko, this message translates to:
  /// **'위치 기록을 끄지 못했어요. 잠시 뒤 다시 시도해 주세요'**
  String get walkMapDisableFailed;

  /// 기록 탭 상단 탭 — 지도
  ///
  /// In ko, this message translates to:
  /// **'지도'**
  String get walkLogTabMap;

  /// 지도 — 기간 세그먼트: 하루 보기
  ///
  /// In ko, this message translates to:
  /// **'오늘'**
  String get walkMapSegmentDay;

  /// 지도 — 기간 세그먼트: 한 달 보기
  ///
  /// In ko, this message translates to:
  /// **'한 달'**
  String get walkMapSegmentMonth;

  /// 지도 — 기간 세그먼트: 스토리 기간 보기
  ///
  /// In ko, this message translates to:
  /// **'스토리'**
  String get walkMapSegmentStory;

  /// 지도 — 기간 머리 ‹ 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'이전'**
  String get walkMapPrevious;

  /// 지도 — 기간 머리 › 버튼 툴팁(미래로는 못 감)
  ///
  /// In ko, this message translates to:
  /// **'다음'**
  String get walkMapNext;

  /// 지도 — 기간 고르기 시트 제목(오늘 · 한 달 · 스토리)
  ///
  /// In ko, this message translates to:
  /// **'기간 보기'**
  String get walkMapPeriodTitle;

  /// 지도 — 지도 위 기간 알약의 라벨 툴팁. 누르면 기간 고르기 시트
  ///
  /// In ko, this message translates to:
  /// **'기간 바꾸기'**
  String get walkMapPeriodChange;

  /// 지도 — 기록을 켠 적 없을 때 안내 제목
  ///
  /// In ko, this message translates to:
  /// **'다닌 길을 지도에 남겨요'**
  String get walkMapFirstRunTitle;

  /// 지도 — 기록을 켠 적 없을 때 안내 설명
  ///
  /// In ko, this message translates to:
  /// **'켜 두면 위치가 이 폰에만 쌓이고, 하루 · 한 달 · 스토리별로 다시 볼 수 있어요'**
  String get walkMapFirstRunBody;

  /// 지도 — 처음 안내의 켜기 버튼
  ///
  /// In ko, this message translates to:
  /// **'위치 기록 켜기'**
  String get walkMapEnable;

  /// 지도 — 하루 보기에 점 · 일기가 없을 때
  ///
  /// In ko, this message translates to:
  /// **'이 날은 기록이 없어요'**
  String get walkMapEmptyDay;

  /// 지도 — 한 달 보기에 점 · 일기가 없을 때
  ///
  /// In ko, this message translates to:
  /// **'이 달은 기록이 없어요'**
  String get walkMapEmptyMonth;

  /// 지도 — 스토리 보기에 점 · 일기가 없을 때
  ///
  /// In ko, this message translates to:
  /// **'이 스토리 기간엔 기록이 없어요'**
  String get walkMapEmptyStory;

  /// 지도 — 읽기 실패 안내
  ///
  /// In ko, this message translates to:
  /// **'지도 기록을 불러오지 못했어요'**
  String get walkMapLoadFailed;

  /// 지도 — 읽기 실패 안내의 다시 시도 버튼
  ///
  /// In ko, this message translates to:
  /// **'다시 시도'**
  String get walkMapRetry;

  /// 스토리 뷰어 ⋮ 메뉴 — 이 스토리를 도구 › 지도로 열기
  ///
  /// In ko, this message translates to:
  /// **'지도로 보기'**
  String get walkMapViewStoryOnMap;

  /// 위치 기록 주기 — 지도 기록 시트 제목 · 지도 설정 행 제목
  ///
  /// In ko, this message translates to:
  /// **'기록 주기'**
  String get walkRecordInterval;

  /// 기록 주기 시트 — 설명(짧을수록 배터리 · 거리 기준)
  ///
  /// In ko, this message translates to:
  /// **'짧을수록 다닌 길을 자세히 따라가지만 배터리를 더 써요. 10m 넘게 움직일 때만 점을 남겨요'**
  String get walkRecordIntervalHint;

  /// 기록 주기 — 평소(배터리 아낌) 이름
  ///
  /// In ko, this message translates to:
  /// **'평소'**
  String get walkRecordIntervalNormal;

  /// 기록 주기 — 평소 설명
  ///
  /// In ko, this message translates to:
  /// **'몇 분마다 · 멈춰 있으면 쉬어요. 배터리를 가장 적게 써요'**
  String get walkRecordIntervalNormalDetail;

  /// 기록 주기 — N초마다
  ///
  /// In ko, this message translates to:
  /// **'{seconds}초마다'**
  String walkRecordIntervalSeconds(int seconds);

  /// 기록 주기 — N분마다
  ///
  /// In ko, this message translates to:
  /// **'{minutes}분마다'**
  String walkRecordIntervalMinutes(int minutes);

  /// 기록 주기 — N분 M초마다
  ///
  /// In ko, this message translates to:
  /// **'{minutes}분 {seconds}초마다'**
  String walkRecordIntervalMinutesSeconds(int minutes, int seconds);

  /// 기록 주기 시트 — 주기를 직접 적는 행 · 입력 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'직접 정하기'**
  String get walkRecordIntervalCustom;

  /// 기록 주기 시트 — 직접 정하기 행 설명(범위)
  ///
  /// In ko, this message translates to:
  /// **'5초에서 10분 사이로 정해요'**
  String get walkRecordIntervalCustomDetail;

  /// 기록 주기 시트 — 위치 기록을 멈추는 행(기록 중일 때만)
  ///
  /// In ko, this message translates to:
  /// **'기록 끄기'**
  String get walkRecordOff;

  /// 기록 주기 시트 — 기록 끄기 행 설명
  ///
  /// In ko, this message translates to:
  /// **'다시 켜려면 지도의 기록 꺼짐을 눌러요'**
  String get walkRecordOffDetail;

  /// 기록 주기 직접 정하기 — 초 입력 칸 이름
  ///
  /// In ko, this message translates to:
  /// **'기록 주기(초)'**
  String get walkRecordIntervalCustomField;

  /// 기록 주기 직접 정하기 — 입력 칸 뒤 단위
  ///
  /// In ko, this message translates to:
  /// **'초'**
  String get walkRecordIntervalCustomUnit;

  /// 기록 주기 직접 정하기 — 범위 밖 · 빈 값 오류
  ///
  /// In ko, this message translates to:
  /// **'{min}초에서 {max}초 사이로 적어 주세요'**
  String walkRecordIntervalCustomRange(int min, int max);

  /// 기록 주기 — 30초 이하 설명
  ///
  /// In ko, this message translates to:
  /// **'길을 자세히 따라가요 · 배터리를 많이 써요'**
  String get walkRecordIntervalShortDetail;

  /// 기록 주기 — 30초 넘는 고정 주기 설명
  ///
  /// In ko, this message translates to:
  /// **'가끔 찍어요 · 배터리를 조금 더 써요'**
  String get walkRecordIntervalLongDetail;

  /// 지도 — 기록 중 원형 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'위치 기록 중 · {interval}'**
  String walkMapRecordOnInterval(String interval);

  /// 설정 탭 — 위치 기록 행 상태(고정 주기)
  ///
  /// In ko, this message translates to:
  /// **'켜짐 · {interval}'**
  String walkSettingsLocationInterval(String interval);

  /// 지도 — 기록 중(평소) 원형 버튼 툴팁 · 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'위치 기록 중'**
  String get walkMapRecordOn;

  /// 지도 — 기록이 꺼져 있을 때 칩(누르면 켜기)
  ///
  /// In ko, this message translates to:
  /// **'기록 꺼짐'**
  String get walkMapChipOff;

  /// 지도 — 권한을 잃어 기록하지 못할 때 칩(누르면 켜기). 아이콘이 꺼짐을 보이니 짧게
  ///
  /// In ko, this message translates to:
  /// **'권한 필요'**
  String get walkMapChipBlocked;

  /// 지도 — 권한 필요 칩 툴팁
  ///
  /// In ko, this message translates to:
  /// **'기록 꺼짐 · 위치 권한 필요'**
  String get walkMapChipBlockedTooltip;

  /// 지도 — 지도 종류 버튼 툴팁 · 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'지도 종류'**
  String get walkMapStyle;

  /// 지도 — 전체화면 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'전체화면으로 보기'**
  String get walkMapFullscreen;

  /// 지도 전체화면 — 나가기 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'전체화면 나가기'**
  String get walkMapFullscreenExit;

  /// 지도 모양 — OSM 기본
  ///
  /// In ko, this message translates to:
  /// **'기본'**
  String get walkMapStyleStandard;

  /// 지도 모양 — 기본 설명
  ///
  /// In ko, this message translates to:
  /// **'길 · 건물 · 가게까지 자세히'**
  String get walkMapStyleStandardDetail;

  /// 지도 모양 — OSM 기본에 색을 빼고 옅게 씌운 지도
  ///
  /// In ko, this message translates to:
  /// **'단순'**
  String get walkMapStyleSimple;

  /// 지도 모양 — 단순 설명
  ///
  /// In ko, this message translates to:
  /// **'색을 빼고 옅게 — 동선이 잘 보여요'**
  String get walkMapStyleSimpleDetail;

  /// 지도 종류 — OpenTopoMap 지형도
  ///
  /// In ko, this message translates to:
  /// **'지형'**
  String get walkMapStyleTerrain;

  /// 지도 종류 — 지형 설명
  ///
  /// In ko, this message translates to:
  /// **'등고선 · 산 높이까지'**
  String get walkMapStyleTerrainDetail;

  /// 지도 종류 — Esri 위성 사진
  ///
  /// In ko, this message translates to:
  /// **'위성'**
  String get walkMapStyleSatellite;

  /// 지도 종류 — 위성 설명
  ///
  /// In ko, this message translates to:
  /// **'위성 사진'**
  String get walkMapStyleSatelliteDetail;

  /// 지도 모양 — 어두운 지도
  ///
  /// In ko, this message translates to:
  /// **'어둡게'**
  String get walkMapStyleDark;

  /// 지도 모양 — 어둡게 설명
  ///
  /// In ko, this message translates to:
  /// **'기본 지도를 어둡게'**
  String get walkMapStyleDarkDetail;

  /// 지도 — 하루 · 스토리 보기 시트 제목(머문 곳 시간순)
  ///
  /// In ko, this message translates to:
  /// **'타임라인'**
  String get walkMapTimelineTitle;

  /// 지도 — 타임라인 시트에 머문 곳이 없을 때
  ///
  /// In ko, this message translates to:
  /// **'머문 곳이 없어요'**
  String get walkMapTimelineEmpty;

  /// 지도 — 한 달 보기 시트 제목(방문 순위)
  ///
  /// In ko, this message translates to:
  /// **'자주 간 곳'**
  String get walkMapFrequentTitle;

  /// 지도: 장소별 일기 기록 수 순위(메뉴 · 시트 제목)
  ///
  /// In ko, this message translates to:
  /// **'기록 많은 곳'**
  String get walkMapSpotRanking;

  /// 지도: 기록 많은 곳 시트 설명
  ///
  /// In ko, this message translates to:
  /// **'{period} · 일기 기록 수 순'**
  String walkMapSpotRankingDescription(String period);

  /// 지도: 기록 많은 곳 빈 상태
  ///
  /// In ko, this message translates to:
  /// **'이 기간에 장소가 붙은 기록이 없어요'**
  String get walkMapSpotRankingEmpty;

  /// 지도: 장소 시트 · 순위 행의 기록 수와 기간
  ///
  /// In ko, this message translates to:
  /// **'기록 {count}개 · {range}'**
  String walkMapSpotSummary(int count, String range);

  /// 지도: 장소 핀 접근성 라벨
  ///
  /// In ko, this message translates to:
  /// **'{name}, 기록 {count}개'**
  String walkMapSpotPin(String name, int count);

  /// 지도: 장소 시트의 기록이 비었을 때
  ///
  /// In ko, this message translates to:
  /// **'이 장소에 남은 기록이 없어요'**
  String get walkMapSpotEntriesEmpty;

  /// 지도 — 이름을 얻지 못한 머문 곳
  ///
  /// In ko, this message translates to:
  /// **'이름 없는 곳'**
  String get walkMapUnnamedPlace;

  /// 지도 — 이름 없는 자주 간 곳의 순위 표기
  ///
  /// In ko, this message translates to:
  /// **'{rank}위 장소'**
  String walkMapFrequentRank(int rank);

  /// 지도 — 자주 간 곳 행 설명(방문 횟수 · 머문 시간 합)
  ///
  /// In ko, this message translates to:
  /// **'{count}번 · {duration}'**
  String walkMapFrequentVisits(int count, String duration);

  /// 지도 — 1시간 미만 머문 시간
  ///
  /// In ko, this message translates to:
  /// **'{minutes}분'**
  String walkMapDurationMinutes(int minutes);

  /// 지도 — 분이 0인 머문 시간
  ///
  /// In ko, this message translates to:
  /// **'{hours}시간'**
  String walkMapDurationHours(int hours);

  /// 지도 — 1시간 이상 머문 시간
  ///
  /// In ko, this message translates to:
  /// **'{hours}시간 {minutes}분'**
  String walkMapDurationHoursMinutes(int hours, int minutes);

  /// 지도 — 스토리 고르기 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'스토리 고르기'**
  String get walkMapStoryPickerTitle;

  /// 지도 — 고를 스토리(기본 스토리 제외)가 없을 때
  ///
  /// In ko, this message translates to:
  /// **'고를 스토리가 없어요'**
  String get walkMapStoryPickerEmpty;

  /// 지도 — 스토리 고르기에서 진행 중인 스토리 표시
  ///
  /// In ko, this message translates to:
  /// **'진행 중'**
  String get walkMapStoryOpen;

  /// 지도 — 일기 핀 접근성 라벨(같은 자리 묶음 수)
  ///
  /// In ko, this message translates to:
  /// **'기록 {count}개'**
  String walkMapPinCount(int count);

  /// 지도 — 핀 미리보기의 사진 · 글 칸 접근성 라벨(누르면 그 기록부터 뷰어)
  ///
  /// In ko, this message translates to:
  /// **'기록 보기'**
  String get walkMapPinPreviewOpen;

  /// 지도 — 시각 · 날짜 범위(머문 시간, 이동, 지울 기간)
  ///
  /// In ko, this message translates to:
  /// **'{start} ~ {end}'**
  String walkMapTimeRange(String start, String end);

  /// 지도 — 아직 이어지는 머문 곳의 끝 시각 · 지금 있는 자리 마커
  ///
  /// In ko, this message translates to:
  /// **'지금'**
  String get walkMapNow;

  /// 지도 — 그 기간의 첫 자리 마커
  ///
  /// In ko, this message translates to:
  /// **'출발'**
  String get walkMapStart;

  /// 지도 — 그 기간의 마지막 자리 마커
  ///
  /// In ko, this message translates to:
  /// **'도착'**
  String get walkMapEnd;

  /// 지도 — 이름을 모르는 머문 곳을 번호로 부름(이동 행 · 마커)
  ///
  /// In ko, this message translates to:
  /// **'{number}번 장소'**
  String walkMapStopNumber(int number);

  /// 타임라인 이동 행 제목
  ///
  /// In ko, this message translates to:
  /// **'{from} → {to}'**
  String walkMapMoveBetween(String from, String to);

  /// 타임라인 이동 행 제목 — 어디로 갔는지 모를 때
  ///
  /// In ko, this message translates to:
  /// **'{from} 출발'**
  String walkMapMoveFrom(String from);

  /// 타임라인 이동 행 제목 — 어디서 왔는지 모를 때
  ///
  /// In ko, this message translates to:
  /// **'{to} 도착'**
  String walkMapMoveTo(String to);

  /// 타임라인 이동 행 제목 — 출발 · 도착을 모두 모를 때
  ///
  /// In ko, this message translates to:
  /// **'이동'**
  String get walkMapMoveUnknown;

  /// 타임라인 이동 행 설명(시각 · 거리 · 시간)
  ///
  /// In ko, this message translates to:
  /// **'{range} · {distance} · {duration}'**
  String walkMapMoveDetail(String range, String distance, String duration);

  /// 타임라인 머문 곳 행 설명(시각 · 머문 시간)
  ///
  /// In ko, this message translates to:
  /// **'{range} · {duration}'**
  String walkMapStayDetail(String range, String duration);

  /// 타임라인 — 기록이 끊긴 사이 행 제목
  ///
  /// In ko, this message translates to:
  /// **'기록 없음'**
  String get walkMapGap;

  /// 타임라인 이동 행의 도착 — 지금 이동 중
  ///
  /// In ko, this message translates to:
  /// **'지금 위치'**
  String get walkMapCurrentPlace;

  /// 지도 하루 보기 ⋮ 항목
  ///
  /// In ko, this message translates to:
  /// **'이 날의 위치 기록 지우기'**
  String get walkMapEraseDay;

  /// 날짜 골라 지우기 확인 대화상자 제목
  ///
  /// In ko, this message translates to:
  /// **'{date} 위치 기록을 지울까요?'**
  String walkMapEraseTitle(String date);

  /// 날짜 골라 지우기 확인 대화상자 본문
  ///
  /// In ko, this message translates to:
  /// **'지운 기록은 되돌릴 수 없어요. 일기 글과 사진의 위치는 그대로 남아요.'**
  String get walkMapEraseBody;

  /// 날짜 골라 지운 뒤 스낵바
  ///
  /// In ko, this message translates to:
  /// **'{date} 위치 기록을 지웠어요'**
  String walkMapErased(String date);

  /// 날짜 골라 지우기 — 지울 점이 없을 때 스낵바
  ///
  /// In ko, this message translates to:
  /// **'그 기간에는 위치 기록이 없어요'**
  String get walkMapEraseNone;

  /// 날짜 골라 지우기 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'위치 기록을 지우지 못했어요. 잠시 뒤 다시 시도해 주세요'**
  String get walkMapEraseFailed;

  /// 지도 설정 — 날짜 골라 지우기 행 제목
  ///
  /// In ko, this message translates to:
  /// **'날짜 골라 지우기'**
  String get walkMapSettingsErasePick;

  /// 지도 설정 — 날짜 골라 지우기 행 설명
  ///
  /// In ko, this message translates to:
  /// **'고른 날의 위치 기록만 지워요'**
  String get walkMapSettingsErasePickDescription;

  /// 물어보기: ⋮ 메뉴 · 작업 폴더 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'작업 폴더'**
  String get walkWorkspaceTitle;

  /// 작업 폴더: out 구역 제목
  ///
  /// In ko, this message translates to:
  /// **'저장한 결과'**
  String get walkWorkspaceOutSection;

  /// 작업 폴더: inbox 구역 제목
  ///
  /// In ko, this message translates to:
  /// **'첨부한 파일'**
  String get walkWorkspaceInboxSection;

  /// 작업 폴더: 목록 위 전체 사용량
  ///
  /// In ko, this message translates to:
  /// **'{count}개 · {size}'**
  String walkWorkspaceUsage(int count, String size);

  /// 작업 폴더: 빈 상태
  ///
  /// In ko, this message translates to:
  /// **'아직 파일이 없어요'**
  String get walkWorkspaceEmpty;

  /// 작업 폴더: 빈 상태 보조 설명
  ///
  /// In ko, this message translates to:
  /// **'물어보기에서 📎 로 첨부하거나 답을 파일로 저장해 보세요.'**
  String get walkWorkspaceEmptyHint;

  /// 작업 폴더: 목록 읽기 실패
  ///
  /// In ko, this message translates to:
  /// **'작업 폴더를 읽지 못했어요'**
  String get walkWorkspaceLoadFailed;

  /// 작업 폴더: 행 메뉴 — 입력칸에 첨부
  ///
  /// In ko, this message translates to:
  /// **'물어보기에 첨부'**
  String get walkWorkspaceAttach;

  /// 작업 폴더: 목록 아래 안내 한 줄 · 행 길게 누르기 스크린 리더 설명
  ///
  /// In ko, this message translates to:
  /// **'파일을 길게 누르면 첨부 · 공유 · 지우기'**
  String get walkWorkspaceLongPressHint;

  /// 작업 폴더: 행 메뉴 · 보기 화면 — 공유 시트
  ///
  /// In ko, this message translates to:
  /// **'공유'**
  String get walkWorkspaceShare;

  /// 작업 폴더: 행 메뉴 · 확인 버튼 — 파일 지우기
  ///
  /// In ko, this message translates to:
  /// **'지우기'**
  String get walkWorkspaceDelete;

  /// 작업 폴더: 지우기 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'파일 지우기'**
  String get walkWorkspaceDeleteTitle;

  /// 작업 폴더: 지우기 확인 본문
  ///
  /// In ko, this message translates to:
  /// **'{name} 을(를) 지울까요? 되돌릴 수 없어요.'**
  String walkWorkspaceDeleteBody(String name);

  /// 작업 폴더: 지우기 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'지우지 못했어요'**
  String get walkWorkspaceDeleteFailed;

  /// 작업 폴더: 공유 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'공유하지 못했어요'**
  String get walkWorkspaceShareFailed;

  /// 작업 폴더: 열려는 파일이 없을 때 스낵바
  ///
  /// In ko, this message translates to:
  /// **'지운 파일이에요'**
  String get walkWorkspaceFileMissing;

  /// 물어보기: 작업 폴더에 없는 첨부 칩 표시
  ///
  /// In ko, this message translates to:
  /// **'지운 파일'**
  String get walkWorkspaceDeletedChip;

  /// 물어보기: 저장 스낵바의 [보기] — 저장한 파일을 연다
  ///
  /// In ko, this message translates to:
  /// **'보기'**
  String get walkWorkspaceView;

  /// 작업 폴더: 사진을 그리지 못했을 때 보기 화면 안내
  ///
  /// In ko, this message translates to:
  /// **'이 사진은 앱에서 열 수 없어요'**
  String get walkWorkspaceImageUnreadable;

  /// 승인 시트 제목: write_file 새 파일
  ///
  /// In ko, this message translates to:
  /// **'파일 만들기'**
  String get walkChatWriteTitleCreate;

  /// 승인 시트 제목: write_file 덮어쓰기
  ///
  /// In ko, this message translates to:
  /// **'파일 덮어쓰기'**
  String get walkChatWriteTitleOverwrite;

  /// 승인 시트 제목: edit_file
  ///
  /// In ko, this message translates to:
  /// **'파일 고치기'**
  String get walkChatWriteTitleEdit;

  /// 승인 시트 제목: delete_file
  ///
  /// In ko, this message translates to:
  /// **'파일 지우기'**
  String get walkChatWriteTitleDelete;

  /// 승인 시트: 누가 무엇을 하려는지 — assistant 는 벤더 이름(Claude · GPT)
  ///
  /// In ko, this message translates to:
  /// **'{assistant} 가 이 파일을 만들려고 해요'**
  String walkChatWriteIntentCreate(String assistant);

  /// 승인 시트: 덮어쓰기
  ///
  /// In ko, this message translates to:
  /// **'{assistant} 가 이 파일을 덮어쓰려고 해요'**
  String walkChatWriteIntentOverwrite(String assistant);

  /// 승인 시트: 고치기
  ///
  /// In ko, this message translates to:
  /// **'{assistant} 가 이 파일을 고치려고 해요'**
  String walkChatWriteIntentEdit(String assistant);

  /// 승인 시트: 지우기
  ///
  /// In ko, this message translates to:
  /// **'{assistant} 가 이 파일을 지우려고 해요'**
  String walkChatWriteIntentDelete(String assistant);

  /// 승인 시트: 덮어쓰기 — 지금 파일의 글자 수
  ///
  /// In ko, this message translates to:
  /// **'지금 내용 {count}자를 바꿔요'**
  String walkChatWriteReplaces(int count);

  /// 승인 시트: 고치기 — 바뀌는 곳 앞뒤 한 줄 맥락 상자 이름
  ///
  /// In ko, this message translates to:
  /// **'바뀌는 곳'**
  String get walkChatWriteContext;

  /// 승인 시트: 고치기 — 바뀌기 전 글 상자 이름
  ///
  /// In ko, this message translates to:
  /// **'지울 부분'**
  String get walkChatWriteOldText;

  /// 승인 시트: 고치기 — 새 글 상자 이름
  ///
  /// In ko, this message translates to:
  /// **'넣을 부분'**
  String get walkChatWriteNewText;

  /// 승인 시트: 지우기 미리 보기(앞 20줄) 뒤에 남은 줄 수
  ///
  /// In ko, this message translates to:
  /// **'… {count}줄 더'**
  String walkChatWriteMoreLines(int count);

  /// 승인 시트 버튼: 쓰지 않는다
  ///
  /// In ko, this message translates to:
  /// **'거절'**
  String get walkChatWriteDecline;

  /// 승인 시트 버튼: 만들기 · 덮어쓰기 승인
  ///
  /// In ko, this message translates to:
  /// **'저장'**
  String get walkChatWriteSave;

  /// 승인 시트 버튼: 고치기 승인
  ///
  /// In ko, this message translates to:
  /// **'고치기'**
  String get walkChatWriteEdit;

  /// 승인 시트 버튼: 지우기 승인(파괴적)
  ///
  /// In ko, this message translates to:
  /// **'지우기'**
  String get walkChatWriteDelete;

  /// 쓰기 승인 뒤 저장 · 고치기 성공 스낵바 — name 은 파일 이름
  ///
  /// In ko, this message translates to:
  /// **'{name} 에 저장했어요'**
  String walkChatWriteSaved(String name);

  /// 쓰기 승인 뒤 지우기 성공 스낵바
  ///
  /// In ko, this message translates to:
  /// **'지웠어요'**
  String get walkChatWriteDeleted;

  /// 저장 스낵바의 [열기] — 작업 폴더 보기 화면으로 연다
  ///
  /// In ko, this message translates to:
  /// **'열기'**
  String get walkChatWriteOpen;

  /// 도구 탭 상단 탭 — 날씨
  ///
  /// In ko, this message translates to:
  /// **'날씨'**
  String get walkToolsTabWeather;

  /// 도구 탭 상단 탭 — 길찾기
  ///
  /// In ko, this message translates to:
  /// **'길찾기'**
  String get walkToolsTabTransit;

  /// 날씨 — 장소 이름을 모를 때 머리글
  ///
  /// In ko, this message translates to:
  /// **'현재 위치'**
  String get walkWeatherCurrentPlace;

  /// 날씨 문제 줄 — 이름 없는 캐시 장소
  ///
  /// In ko, this message translates to:
  /// **'마지막 위치'**
  String get walkWeatherLastPlace;

  /// 날씨 상태 — 맑음
  ///
  /// In ko, this message translates to:
  /// **'맑음'**
  String get walkWeatherConditionClear;

  /// 날씨 상태 — 구름 조금
  ///
  /// In ko, this message translates to:
  /// **'구름 조금'**
  String get walkWeatherConditionPartlyCloudy;

  /// 날씨 상태 — 흐림
  ///
  /// In ko, this message translates to:
  /// **'흐림'**
  String get walkWeatherConditionCloudy;

  /// 날씨 상태 — 안개
  ///
  /// In ko, this message translates to:
  /// **'안개'**
  String get walkWeatherConditionFog;

  /// 날씨 상태 — 이슬비
  ///
  /// In ko, this message translates to:
  /// **'이슬비'**
  String get walkWeatherConditionDrizzle;

  /// 날씨 상태 — 비
  ///
  /// In ko, this message translates to:
  /// **'비'**
  String get walkWeatherConditionRain;

  /// 날씨 상태 — 소나기
  ///
  /// In ko, this message translates to:
  /// **'소나기'**
  String get walkWeatherConditionShowers;

  /// 날씨 상태 — 눈
  ///
  /// In ko, this message translates to:
  /// **'눈'**
  String get walkWeatherConditionSnow;

  /// 날씨 상태 — 뇌우
  ///
  /// In ko, this message translates to:
  /// **'뇌우'**
  String get walkWeatherConditionThunderstorm;

  /// 날씨 상태 — 모르는 코드
  ///
  /// In ko, this message translates to:
  /// **'알 수 없음'**
  String get walkWeatherConditionUnknown;

  /// 날씨 시각 — 예보 지역 기준 내일. time 은 "오전 5시"
  ///
  /// In ko, this message translates to:
  /// **'내일 {time}'**
  String walkWeatherTomorrowTime(String time);

  /// 비 요약 — 창 안에서 비가 시작
  ///
  /// In ko, this message translates to:
  /// **'{time}쯤부터 비가 와요'**
  String walkWeatherRainLater(String time);

  /// 비 요약 — 창 안에서 눈이 시작
  ///
  /// In ko, this message translates to:
  /// **'{time}쯤부터 눈이 와요'**
  String walkWeatherSnowLater(String time);

  /// 비 요약 — 지금 비, 창 안에서 그침
  ///
  /// In ko, this message translates to:
  /// **'지금 비가 와요 · {time}쯤 그쳐요'**
  String walkWeatherRainNowStops(String time);

  /// 비 요약 — 지금 눈, 창 안에서 그침
  ///
  /// In ko, this message translates to:
  /// **'지금 눈이 와요 · {time}쯤 그쳐요'**
  String walkWeatherSnowNowStops(String time);

  /// 비 요약 — 지금 비, 창 안에서 안 그침
  ///
  /// In ko, this message translates to:
  /// **'지금 비가 와요 · 오늘 밤 이후에 그쳐요'**
  String get walkWeatherRainNowLate;

  /// 비 요약 — 지금 눈, 창 안에서 안 그침
  ///
  /// In ko, this message translates to:
  /// **'지금 눈이 와요 · 오늘 밤 이후에 그쳐요'**
  String get walkWeatherSnowNowLate;

  /// 비 요약 — 창 안에 비 없음
  ///
  /// In ko, this message translates to:
  /// **'오늘은 비 소식이 없어요'**
  String get walkWeatherNoRain;

  /// 비 요약 부제 — 최대 강수확률과 합계 강수량
  ///
  /// In ko, this message translates to:
  /// **'최대 {probability}% · {amount}mm'**
  String walkWeatherRainAmount(int probability, String amount);

  /// 비 요약 부제 — 최대 강수확률만
  ///
  /// In ko, this message translates to:
  /// **'최대 강수확률 {probability}%'**
  String walkWeatherRainChance(int probability);

  /// 시간별 첫 칸
  ///
  /// In ko, this message translates to:
  /// **'지금'**
  String get walkWeatherNow;

  /// 일별 — 오늘
  ///
  /// In ko, this message translates to:
  /// **'오늘'**
  String get walkWeatherToday;

  /// 일별 — 내일
  ///
  /// In ko, this message translates to:
  /// **'내일'**
  String get walkWeatherTomorrow;

  /// 지금 날씨 — 체감 온도. temperature 는 "10°"
  ///
  /// In ko, this message translates to:
  /// **'체감 {temperature}'**
  String walkWeatherFeelsLike(String temperature);

  /// 지금 날씨 — 오늘 최고 · 최저
  ///
  /// In ko, this message translates to:
  /// **'최고 {high} 최저 {low}'**
  String walkWeatherHighLow(String high, String low);

  /// 날씨 — 시간별 제목
  ///
  /// In ko, this message translates to:
  /// **'시간별'**
  String get walkWeatherHourly;

  /// 날씨 — 일별(7일) 제목
  ///
  /// In ko, this message translates to:
  /// **'일별'**
  String get walkWeatherDaily;

  /// 날씨 세부 — 습도
  ///
  /// In ko, this message translates to:
  /// **'습도 {percent}%'**
  String walkWeatherHumidity(int percent);

  /// 날씨 세부 — 풍속
  ///
  /// In ko, this message translates to:
  /// **'바람 {speed}m/s'**
  String walkWeatherWind(String speed);

  /// 날씨 세부 — 일출
  ///
  /// In ko, this message translates to:
  /// **'일출 {time}'**
  String walkWeatherSunrise(String time);

  /// 날씨 세부 — 일몰
  ///
  /// In ko, this message translates to:
  /// **'일몰 {time}'**
  String walkWeatherSunset(String time);

  /// 날씨 꼬리 — 마지막 성공 시각과 출처(Open-Meteo 는 번역하지 않음)
  ///
  /// In ko, this message translates to:
  /// **'{time} 갱신 · Open-Meteo'**
  String walkWeatherUpdated(String time);

  /// 날씨 문제 줄 — 예보를 받은 지 n분
  ///
  /// In ko, this message translates to:
  /// **'{minutes}분 전'**
  String walkWeatherMinutesAgo(int minutes);

  /// 날씨 문제 줄 — 예보를 받은 지 n시간
  ///
  /// In ko, this message translates to:
  /// **'{hours}시간 전'**
  String walkWeatherHoursAgo(int hours);

  /// 날씨 문제 줄 — 실패해 캐시 예보를 보이는 중. reason 은 walkWeatherReason*
  ///
  /// In ko, this message translates to:
  /// **'{reason} {age} {place} 예보예요'**
  String walkWeatherProblemStale(String reason, String age, String place);

  /// 날씨 문제 줄 — 위치 실패, 마지막 좌표로 새 예보를 받음
  ///
  /// In ko, this message translates to:
  /// **'{reason} 마지막 위치({place})의 예보예요'**
  String walkWeatherProblemLastPlace(String reason, String place);

  /// 날씨 문제 줄 — 위치 실패, 이름 없는 마지막 좌표로 새 예보를 받음
  ///
  /// In ko, this message translates to:
  /// **'{reason} 마지막 위치의 예보예요'**
  String walkWeatherProblemLastPlaceUnnamed(String reason);

  /// 날씨 문제 줄 이유 — 위치 서비스 꺼짐(뒤에 문장이 이어짐)
  ///
  /// In ko, this message translates to:
  /// **'위치가 꺼져 있어'**
  String get walkWeatherReasonLocationOff;

  /// 날씨 문제 줄 이유 — 위치 권한 없음
  ///
  /// In ko, this message translates to:
  /// **'위치 권한이 없어'**
  String get walkWeatherReasonLocationDenied;

  /// 날씨 문제 줄 이유 — 위치 못 얻음
  ///
  /// In ko, this message translates to:
  /// **'위치를 못 읽어'**
  String get walkWeatherReasonLocationUnavailable;

  /// 날씨 문제 줄 이유 — 오프라인
  ///
  /// In ko, this message translates to:
  /// **'인터넷에 연결되지 않아'**
  String get walkWeatherReasonOffline;

  /// 날씨 문제 줄 이유 — 서버 오류
  ///
  /// In ko, this message translates to:
  /// **'날씨 서버에 닿지 않아'**
  String get walkWeatherReasonServer;

  /// 날씨 빈 상태 — 위치 서비스 꺼짐
  ///
  /// In ko, this message translates to:
  /// **'위치가 꺼져 있어요'**
  String get walkWeatherEmptyLocationOff;

  /// 날씨 빈 상태 — 위치 권한 없음
  ///
  /// In ko, this message translates to:
  /// **'위치 권한이 필요해요'**
  String get walkWeatherEmptyLocationDenied;

  /// 날씨 빈 상태 — 위치 꺼짐 · 권한 없음 보조 설명
  ///
  /// In ko, this message translates to:
  /// **'지금 위치의 날씨를 보려면 위치가 필요해요'**
  String get walkWeatherEmptyLocationDescription;

  /// 날씨 빈 상태 — 위치 못 얻음
  ///
  /// In ko, this message translates to:
  /// **'위치를 읽지 못했어요'**
  String get walkWeatherEmptyLocationUnavailable;

  /// 날씨 빈 상태 — 오프라인
  ///
  /// In ko, this message translates to:
  /// **'인터넷에 연결되지 않았어요'**
  String get walkWeatherEmptyOffline;

  /// 날씨 빈 상태 — 서버 오류
  ///
  /// In ko, this message translates to:
  /// **'날씨를 받아 오지 못했어요'**
  String get walkWeatherEmptyServer;

  /// 날씨 빈 상태 버튼 — 위치 권한 요청 · 설정 열기
  ///
  /// In ko, this message translates to:
  /// **'권한 허용'**
  String get walkWeatherGrantPermission;

  /// 날씨 빈 상태 버튼 — 위치 설정 열기
  ///
  /// In ko, this message translates to:
  /// **'위치 켜기'**
  String get walkWeatherTurnOnLocation;

  /// 작성 화면 도구줄 — 사진 · 메모로 초안 쓰기 버튼(툴팁)
  ///
  /// In ko, this message translates to:
  /// **'초안 쓰기'**
  String get walkDiaryComposerDraft;

  /// 새 기록을 올린 뒤 스낵바
  ///
  /// In ko, this message translates to:
  /// **'올렸어요'**
  String get walkDiaryComposerPosted;

  /// 일상이 아닌 스토리에 새 기록을 올린 뒤 스낵바
  ///
  /// In ko, this message translates to:
  /// **'\'{story}\'에 올렸어요'**
  String walkDiaryComposerPostedTo(String story);

  /// 작성 화면 맨 아래 스토리 행 이름
  ///
  /// In ko, this message translates to:
  /// **'스토리'**
  String get walkDiaryComposerStory;

  /// 사용량 화면: 일기 자동 초안 쓰임 줄 꼬리표
  ///
  /// In ko, this message translates to:
  /// **'일기 초안'**
  String get walkChatUsageDiaryDraft;

  /// 사용량 화면: 물어보기 추천 질문 생성 쓰임 줄 꼬리표
  ///
  /// In ko, this message translates to:
  /// **'추천 질문'**
  String get walkChatUsageChatSuggest;

  /// 채팅 탭: AI 추천 질문 칩 위 작은 안내
  ///
  /// In ko, this message translates to:
  /// **'최근 질문으로 만든 추천'**
  String get walkChatSuggestCaption;

  /// 채팅 탭: 추천 질문 새로 만들기 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'추천 질문 새로 만들기'**
  String get walkChatSuggestRefresh;

  /// 채팅 탭: 추천 질문 새로 만들기 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'추천 질문을 만들지 못했어요'**
  String get walkChatSuggestFailed;

  /// 일기 설정: 자동 초안 섹션 제목
  ///
  /// In ko, this message translates to:
  /// **'자동 초안'**
  String get walkDiaryDraftSettingsSection;

  /// 일기 설정: 위치 섹션 제목
  ///
  /// In ko, this message translates to:
  /// **'위치'**
  String get walkDiaryLocationSettingsSection;

  /// 일기 설정: 새 기록에 위치를 자동으로 붙이는 스위치
  ///
  /// In ko, this message translates to:
  /// **'위치 자동 기록'**
  String get walkDiaryAutoLocation;

  /// 일기 설정: 위치 자동 기록 설명
  ///
  /// In ko, this message translates to:
  /// **'새 기록에 지금 위치를 붙여요(위치 권한을 허용했을 때만). 사진에 찍은 곳이 있으면 그곳을 먼저 써요. 위치는 기기에만 저장돼요.'**
  String get walkDiaryAutoLocationDescription;

  /// 일기 설정: 자동 초안 기본 문체 행
  ///
  /// In ko, this message translates to:
  /// **'기본 문체'**
  String get walkDiaryDraftSettingsStyle;

  /// 일기 설정: 사진 보여 주기 기본값 설명(도구줄 토글과 같은 값)
  ///
  /// In ko, this message translates to:
  /// **'작성 화면 도구줄의 사진 보여 주기와 같은 값이에요. 켜 두면 사진(최대 4장)이 초안을 쓸 때 AI로 보내져요.'**
  String get walkDiaryDraftSettingsIncludePhotosDescription;

  /// 일기 설정: 해시태그 자동 달기 스위치
  ///
  /// In ko, this message translates to:
  /// **'해시태그 자동 달기'**
  String get walkDiaryDraftSettingsAutoTags;

  /// 일기 설정: 해시태그 자동 달기 설명
  ///
  /// In ko, this message translates to:
  /// **'초안을 쓸 때 글에 맞는 해시태그(최대 5개)를 함께 붙여요. 자주 쓴 태그를 먼저 골라요.'**
  String get walkDiaryDraftSettingsAutoTagsDescription;

  /// 작성 화면 도구줄 · 일기 설정: 사진을 초안 모델로 보낼지(같은 값)
  ///
  /// In ko, this message translates to:
  /// **'사진 보여 주기'**
  String get walkDiaryDraftIncludePhotos;

  /// 초안 문체: 반말 '~했다'
  ///
  /// In ko, this message translates to:
  /// **'일기체'**
  String get walkDiaryDraftStyleDiary;

  /// 초안 문체: '~했어요'
  ///
  /// In ko, this message translates to:
  /// **'존댓말'**
  String get walkDiaryDraftStylePolite;

  /// 초안 문체: 가벼운 말투, 이모지 1~2개
  ///
  /// In ko, this message translates to:
  /// **'SNS 포스트체'**
  String get walkDiaryDraftStyleSns;

  /// 초안 문체: 짧게 끊어 '~함'
  ///
  /// In ko, this message translates to:
  /// **'메모체'**
  String get walkDiaryDraftStyleMemo;

  /// 초안 문체 예문: 일기체
  ///
  /// In ko, this message translates to:
  /// **'성수동 카페에서 책을 읽었다. 창가 자리가 따뜻했다.'**
  String get walkDiaryDraftStyleDiaryExample;

  /// 초안 문체 예문: 존댓말
  ///
  /// In ko, this message translates to:
  /// **'성수동 카페에서 책을 읽었어요. 창가 자리가 따뜻했어요.'**
  String get walkDiaryDraftStylePoliteExample;

  /// 초안 문체 예문: SNS 포스트체
  ///
  /// In ko, this message translates to:
  /// **'성수동 카페에서 독서 타임 ☕ 창가 자리 최고였다'**
  String get walkDiaryDraftStyleSnsExample;

  /// 초안 문체 예문: 메모체
  ///
  /// In ko, this message translates to:
  /// **'성수동 카페, 독서. 창가 자리 따뜻함.'**
  String get walkDiaryDraftStyleMemoExample;

  /// 일기 설정 기본 문체 고르기: 이름 — 예문
  ///
  /// In ko, this message translates to:
  /// **'{name} — {example}'**
  String walkDiaryDraftStyleOption(String name, String example);

  /// 작성 화면: 키 없음 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'초안 쓰기'**
  String get walkDiaryDraftTitle;

  /// 작성 화면 도구줄: 초안을 쓰는 중 ✨ 자리의 멈추기(툴팁)
  ///
  /// In ko, this message translates to:
  /// **'멈추기'**
  String get walkDiaryDraftStop;

  /// 작성 화면: 키 없이 ✨ 를 눌렀을 때 안내 다이얼로그
  ///
  /// In ko, this message translates to:
  /// **'물어보기 설정에서 키를 넣으면 쓸 수 있어요.'**
  String get walkDiaryDraftNoKey;

  /// 작성 화면 키 없음 다이얼로그: 물어보기 설정 열기 버튼
  ///
  /// In ko, this message translates to:
  /// **'설정 열기'**
  String get walkDiaryDraftOpenSettings;

  /// 작성 화면 도구줄: 초안을 받은 뒤 ✨ 자리(툴팁) — 그대로면 원래 메모로 다시, 고쳤으면 다듬기
  ///
  /// In ko, this message translates to:
  /// **'다시 쓰기'**
  String get walkDiaryComposerDraftRewrite;

  /// 작성 화면 도구줄: 글 칸이 비고 사진 보여 주기가 꺼져 ✨ 가 꺼졌을 때의 툴팁
  ///
  /// In ko, this message translates to:
  /// **'한 줄 적거나 사진 보여 주기를 켜세요'**
  String get walkDiaryComposerDraftNeedsInput;

  /// 작성 화면 도구줄: 초안 모델이 이미지를 받지 않아 사진 보여 주기가 꺼졌을 때의 툴팁
  ///
  /// In ko, this message translates to:
  /// **'이 모델은 사진을 볼 수 없어요'**
  String get walkDiaryComposerPhotosUnsupported;

  /// 작성 화면: 사진 보여 주기를 켤 때 확인 — 보낼 사진 수(최대 4) · 연결 벤더
  ///
  /// In ko, this message translates to:
  /// **'사진 {count}장까지 {vendor}로 보내져요. 켜 두면 초안을 쓸 때마다 보내요.'**
  String walkDiaryDraftPhotosConfirm(int count, String vendor);

  /// 작성 화면: 사진 보여 주기를 켤 때 확인(연결한 벤더 없음)
  ///
  /// In ko, this message translates to:
  /// **'사진 {count}장까지 AI로 보내져요. 켜 두면 초안을 쓸 때마다 보내요.'**
  String walkDiaryDraftPhotosConfirmNoVendor(int count);

  /// 작성 화면: 사진 보여 주기 확인 버튼
  ///
  /// In ko, this message translates to:
  /// **'켜기'**
  String get walkDiaryDraftPhotosConfirmAccept;

  /// 작성 화면 시각 행: 사진 촬영 시각이 지금과 3시간 넘게 다를 때의 칩 — 예: 어제 오후 3:20
  ///
  /// In ko, this message translates to:
  /// **'찍은 시각으로({when})'**
  String walkDiaryEditorUseTakenTime(String when);

  /// 작성 화면: 첫 사용 전송 동의 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'AI로 보내기'**
  String get walkDiaryDraftConsentTitle;

  /// 작성 화면: 초안으로 글 칸을 바꾼 뒤 스낵바
  ///
  /// In ko, this message translates to:
  /// **'초안으로 바꿨어요'**
  String get walkDiaryComposerDraftApplied;

  /// 작성 화면: 초안 전 글로 되돌리기 스낵바 동작
  ///
  /// In ko, this message translates to:
  /// **'되돌리기'**
  String get walkDiaryComposerDraftUndo;

  /// 작성 화면: 일기 초안 첫 사용 동의 — 보내는 것(메모 · 시각 · 장소 이름 · 태그, 켰을 때만 사진)과 벤더
  ///
  /// In ko, this message translates to:
  /// **'초안을 쓸 때 글 칸의 메모와 기록 시각 · 장소 이름 · 태그가 {vendor}로 전송돼요. 사진은 사진 보여 주기를 켰을 때만 보내요. 키는 이 폰의 보안 저장소에만 있어요.'**
  String walkDiaryDraftConsentNotice(String vendor);

  /// 설정: 백업 화면 제목 · 앱 설정의 바로가기 행
  ///
  /// In ko, this message translates to:
  /// **'백업'**
  String get walkBackupSettingsTitle;

  /// 백업 화면: 내보내기 행
  ///
  /// In ko, this message translates to:
  /// **'백업 파일 만들기'**
  String get walkBackupSettingsCreate;

  /// 백업 화면: 복원 행
  ///
  /// In ko, this message translates to:
  /// **'백업에서 복원'**
  String get walkBackupSettingsRestore;

  /// 백업 화면: 되돌리기 지점이 있을 때만 보이는 행
  ///
  /// In ko, this message translates to:
  /// **'복원 전으로 되돌리기'**
  String get walkBackupSettingsUndo;

  /// 백업 화면: 내보내기 행 부제 — 마지막으로 백업 파일을 만든 날
  ///
  /// In ko, this message translates to:
  /// **'마지막 백업: {days, plural, =0{오늘} other{{days}일 전}}'**
  String walkBackupSettingsLastAt(int days);

  /// 백업 화면: 백업한 적이 없을 때 내보내기 행 부제
  ///
  /// In ko, this message translates to:
  /// **'아직 백업 파일이 없어요'**
  String get walkBackupSettingsNever;

  /// 백업 화면: 마지막 백업이 30일을 넘었다는 표시
  ///
  /// In ko, this message translates to:
  /// **'오래됨'**
  String get walkBackupSettingsStale;

  /// 백업 화면: 백업에 담지 않는 것 안내
  ///
  /// In ko, this message translates to:
  /// **'API 키와 잠금은 담지 않습니다. 복원 후 다시 입력하세요.'**
  String get walkBackupSettingsExcluded;

  /// 백업 화면: 안드로이드 자동 백업에서 큰 파일을 뺐다는 안내
  ///
  /// In ko, this message translates to:
  /// **'사진 · 동영상 · 첨부 파일은 구글 자동 백업에 들어가지 않아요. 백업 파일을 만들어 두세요.'**
  String get walkBackupSettingsCloudNote;

  /// 백업 화면: 일기가 잠겨 행을 막았을 때 안내
  ///
  /// In ko, this message translates to:
  /// **'일기 잠금을 풀면 백업 · 복원할 수 있어요'**
  String get walkBackupSettingsLocked;

  /// 백업 영역 이름: 일기
  ///
  /// In ko, this message translates to:
  /// **'일기'**
  String get walkBackupAreaDiary;

  /// 백업 영역 이름: 물어보기 대화
  ///
  /// In ko, this message translates to:
  /// **'물어보기 대화'**
  String get walkBackupAreaChat;

  /// 백업 영역 이름: LLM 위키
  ///
  /// In ko, this message translates to:
  /// **'LLM 위키'**
  String get walkBackupAreaWiki;

  /// 백업 영역 이름: 알람
  ///
  /// In ko, this message translates to:
  /// **'알람'**
  String get walkBackupAreaAlarm;

  /// 백업 영역 이름: 앱 설정
  ///
  /// In ko, this message translates to:
  /// **'앱 설정'**
  String get walkBackupAreaSettings;

  /// 백업 영역 이름: 위치 기록
  ///
  /// In ko, this message translates to:
  /// **'위치 기록'**
  String get walkBackupAreaLocation;

  /// 백업 영역 이름: 일정
  ///
  /// In ko, this message translates to:
  /// **'일정'**
  String get walkBackupAreaSchedule;

  /// 백업 영역 개수: 일기
  ///
  /// In ko, this message translates to:
  /// **'기록 {entries} · 사진·영상 {media}'**
  String walkBackupCountDiary(int entries, int media);

  /// 백업 영역 개수: 물어보기 대화
  ///
  /// In ko, this message translates to:
  /// **'{conversations}개 · 파일 {files}'**
  String walkBackupCountChat(int conversations, int files);

  /// 백업 영역 개수: LLM 위키 메모
  ///
  /// In ko, this message translates to:
  /// **'{count, plural, other{메모 {count}개}}'**
  String walkBackupCountNotes(int count);

  /// 백업 영역 개수: 알람
  ///
  /// In ko, this message translates to:
  /// **'{count, plural, other{알람 {count}개}}'**
  String walkBackupCountAlarms(int count);

  /// 백업 영역 개수: 위치 기록 점
  ///
  /// In ko, this message translates to:
  /// **'점 {points}'**
  String walkBackupCountPoints(int points);

  /// 백업 영역 개수: 일정
  ///
  /// In ko, this message translates to:
  /// **'{count, plural, other{일정 {count}개}}'**
  String walkBackupCountSchedule(int count);

  /// 백업 영역 개수 뒤에 붙이는 대략의 크기
  ///
  /// In ko, this message translates to:
  /// **'{counts} ({size})'**
  String walkBackupSizeSuffix(String counts, String size);

  /// 내보내기 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'담을 것'**
  String get walkBackupSheetTitle;

  /// 내보내기 시트: 암호화 토글
  ///
  /// In ko, this message translates to:
  /// **'비밀번호로 잠그기'**
  String get walkBackupSheetEncrypt;

  /// 내보내기 시트: 암호화를 껐을 때 안내
  ///
  /// In ko, this message translates to:
  /// **'이 파일은 누구나 열 수 있어요'**
  String get walkBackupSheetUnencrypted;

  /// 내보내기 시트: 위치 기록을 체크하고 암호화를 껐을 때 경고
  ///
  /// In ko, this message translates to:
  /// **'위치 기록이 암호화 없이 저장돼요'**
  String get walkBackupSheetLocationUnencrypted;

  /// 내보내기 시트: 비밀번호 칸
  ///
  /// In ko, this message translates to:
  /// **'비밀번호'**
  String get walkBackupSheetPassword;

  /// 내보내기 시트: 비밀번호 확인 칸
  ///
  /// In ko, this message translates to:
  /// **'다시 입력'**
  String get walkBackupSheetPasswordAgain;

  /// 내보내기 시트: 비밀번호 칸 도움말
  ///
  /// In ko, this message translates to:
  /// **'8자 이상'**
  String get walkBackupSheetPasswordHint;

  /// 내보내기 시트: 두 비밀번호가 다를 때
  ///
  /// In ko, this message translates to:
  /// **'비밀번호가 서로 달라요'**
  String get walkBackupSheetPasswordMismatch;

  /// 내보내기 시트: 체크해야 저장 버튼이 켜지는 확인란
  ///
  /// In ko, this message translates to:
  /// **'비밀번호를 잊으면 복원할 수 없어요'**
  String get walkBackupSheetForgetAck;

  /// 내보내기 시트: 저장 버튼
  ///
  /// In ko, this message translates to:
  /// **'저장 위치 고르기'**
  String get walkBackupSheetSave;

  /// 백업 파일 저장 성공 스낵바
  ///
  /// In ko, this message translates to:
  /// **'백업했어요 ({size})'**
  String walkBackupExported(String size);

  /// 복원: 암호화된 백업 파일의 비밀번호 대화상자 제목
  ///
  /// In ko, this message translates to:
  /// **'백업 비밀번호'**
  String get walkBackupPasswordTitle;

  /// 복원: 비밀번호 대화상자 확인 버튼
  ///
  /// In ko, this message translates to:
  /// **'열기'**
  String get walkBackupPasswordOpen;

  /// 비밀번호 칸 보기 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'비밀번호 보기'**
  String get walkBackupPasswordShow;

  /// 비밀번호 칸 숨기기 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'비밀번호 숨기기'**
  String get walkBackupPasswordHide;

  /// 복원 영역 고르기 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'복원할 것'**
  String get walkBackupRestoreSheetTitle;

  /// 복원 시트: 백업 만든 날짜
  ///
  /// In ko, this message translates to:
  /// **'{date} 백업'**
  String walkBackupRestoreSheetCreated(String date);

  /// 복원 시트: 영역마다 지금 데이터를 바꾼다는 안내
  ///
  /// In ko, this message translates to:
  /// **'지금 데이터를 바꿉니다'**
  String get walkBackupRestoreSheetReplaces;

  /// 복원 시트: 더 새 앱이 만든 영역이라 막혔을 때
  ///
  /// In ko, this message translates to:
  /// **'앱을 업데이트해야 복원할 수 있어요'**
  String get walkBackupRestoreSheetNewer;

  /// 복원 시트 · 실패 알림: 지금 앱이 읽지 못하는 옛 형식 영역
  ///
  /// In ko, this message translates to:
  /// **'예전 형식이라 복원할 수 없어요'**
  String get walkGiveBackupOlder;

  /// 사람 고르기: 저장된 사람 묶음 머리
  ///
  /// In ko, this message translates to:
  /// **'주고받은 사람'**
  String get walkGivePeopleSection;

  /// 사람 고르기: 연락처 묶음 머리
  ///
  /// In ko, this message translates to:
  /// **'전화번호부'**
  String get walkGiveContactsSection;

  /// 사람 고르기: 연락처 권한을 묻는 버튼
  ///
  /// In ko, this message translates to:
  /// **'전화번호부에서 찾기'**
  String get walkGiveFindInContacts;

  /// 사람 고르기: 적은 이름으로 새 사람
  ///
  /// In ko, this message translates to:
  /// **'\'{name}\' 새로 추가'**
  String walkGiveAddName(String name);

  /// 번호 있는 연락처를 골랐는데 번호 없는 같은 이름이 있을 때. josa 는 한국어 받침용
  ///
  /// In ko, this message translates to:
  /// **'이미 있는 {name}{josa, select, gwa{과} other{와}} 같은 사람인가요?'**
  String walkGiveSamePersonAsk(String name, String josa);

  /// 같은 사람 확인 창 버튼
  ///
  /// In ko, this message translates to:
  /// **'같은 사람'**
  String get walkGiveSamePerson;

  /// 같은 사람 확인 창 버튼
  ///
  /// In ko, this message translates to:
  /// **'다른 사람'**
  String get walkGiveOtherPerson;

  /// 기본 행사 유형
  ///
  /// In ko, this message translates to:
  /// **'결혼'**
  String get walkGiveTypeWedding;

  /// 기본 행사 유형
  ///
  /// In ko, this message translates to:
  /// **'장례'**
  String get walkGiveTypeFuneral;

  /// 기본 행사 유형
  ///
  /// In ko, this message translates to:
  /// **'생일'**
  String get walkGiveTypeBirthday;

  /// 기본 행사 유형
  ///
  /// In ko, this message translates to:
  /// **'돌잔치'**
  String get walkGiveTypeFirstBirthday;

  /// 기본 행사 유형: 설 · 추석
  ///
  /// In ko, this message translates to:
  /// **'명절'**
  String get walkGiveTypeHoliday;

  /// 기본 행사 유형
  ///
  /// In ko, this message translates to:
  /// **'기타'**
  String get walkGiveTypeOther;

  /// 이름 없는 남의 행사
  ///
  /// In ko, this message translates to:
  /// **'{name} {type}'**
  String walkGiveEventOf(String name, String type);

  /// 이름 없는 내 행사
  ///
  /// In ko, this message translates to:
  /// **'내 {type}'**
  String walkGiveEventMine(String type);

  /// 주인 없는 행사(명절) — month 는 연도와 달
  ///
  /// In ko, this message translates to:
  /// **'{month} {type}'**
  String walkGiveEventInMonth(String month, String type);

  /// 합계: 금액 없는 물건 수
  ///
  /// In ko, this message translates to:
  /// **'물건 {count}개'**
  String walkGiveItemCount(int count);

  /// 기록 적기: 물건 칸
  ///
  /// In ko, this message translates to:
  /// **'물건 (선택)'**
  String get walkGiveItem;

  /// 행사 줄: 저장할 때 새로 만든다. when 은 오늘 또는 날짜
  ///
  /// In ko, this message translates to:
  /// **'새 행사 · {when}'**
  String walkGiveNewEventOn(String when);

  /// 행사 줄: 기준 날짜가 오늘
  ///
  /// In ko, this message translates to:
  /// **'오늘'**
  String get walkGiveToday;

  /// 행사 줄: 적는 사이 고른 행사가 지워짐
  ///
  /// In ko, this message translates to:
  /// **'지워진 행사예요'**
  String get walkGiveEventGone;

  /// 행사 고르기 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'어느 행사인가요?'**
  String get walkGiveEventSheetTitle;

  /// 행사 고르기: 이 날짜로 행사를 찾는다
  ///
  /// In ko, this message translates to:
  /// **'기준 날짜 · {date}'**
  String walkGiveBaseDate(String date);

  /// 행사 고르기: 기준 날짜 설명
  ///
  /// In ko, this message translates to:
  /// **'이 날짜로 행사를 찾고, 없으면 새로 만들어요'**
  String get walkGiveBaseDateHint;

  /// 행사 고르기: 새 행사 줄 · 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'새 행사로 만들기'**
  String get walkGiveNewEvent;

  /// 행사 고르기: 새 행사 설명
  ///
  /// In ko, this message translates to:
  /// **'비슷한 행사가 있어도 따로 적어요'**
  String get walkGiveNewEventHint;

  /// 행사 고르기: 같은 유형의 행사 묶음 머리
  ///
  /// In ko, this message translates to:
  /// **'{type} 행사'**
  String walkGiveTypeEvents(String type);

  /// 행사 이름 칸
  ///
  /// In ko, this message translates to:
  /// **'행사 이름'**
  String get walkGiveEventTitle;

  /// 기록 적기: 지난 기록 띠 제목
  ///
  /// In ko, this message translates to:
  /// **'{name}에게 준 것 ({type})'**
  String walkGiveGivenTo(String name, String type);

  /// 기록 적기: 지난 기록 띠 제목
  ///
  /// In ko, this message translates to:
  /// **'{name}에게 받은 것 ({type})'**
  String walkGiveReceivedFrom(String name, String type);

  /// 지난 기록: 보이지 않은 건수
  ///
  /// In ko, this message translates to:
  /// **'외 {count}건'**
  String walkGiveMoreEntries(int count);

  /// 이어 적기: 사람 고르기 시트의 안내
  ///
  /// In ko, this message translates to:
  /// **'{name} 님을 적었어요 · 이번에 {count}명'**
  String walkGiveSavedNotice(String name, int count);

  /// 새 유형 이름 힌트
  ///
  /// In ko, this message translates to:
  /// **'예: 집들이, 병문안'**
  String get walkGiveTypeNameHint;

  /// 기록 적기: 저장하지 않고 닫을 때 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'적던 것을 버릴까요?'**
  String get walkGiveDiscardTitle;

  /// 기록 적기: 닫을 때 확인 본문
  ///
  /// In ko, this message translates to:
  /// **'적은 내용은 저장되지 않아요.'**
  String get walkGiveDiscardBody;

  /// 기록 적기: 닫기 확인 버튼
  ///
  /// In ko, this message translates to:
  /// **'버리기'**
  String get walkGiveDiscard;

  /// 복원 시트 · 확인 대화상자의 복원 버튼
  ///
  /// In ko, this message translates to:
  /// **'복원'**
  String get walkBackupRestoreAction;

  /// 복원 확인 대화상자 제목
  ///
  /// In ko, this message translates to:
  /// **'복원할까요?'**
  String get walkBackupRestoreConfirmTitle;

  /// 복원 확인 대화상자 본문
  ///
  /// In ko, this message translates to:
  /// **'고른 영역의 지금 데이터를 백업({date}) 것으로 바꿉니다. 지금 데이터는 되돌리기용으로 잠시 보관됩니다.'**
  String walkBackupRestoreConfirmBody(String date);

  /// 되돌리기 확인 대화상자 제목
  ///
  /// In ko, this message translates to:
  /// **'복원 전으로 되돌릴까요?'**
  String get walkBackupUndoConfirmTitle;

  /// 되돌리기 확인 대화상자 본문
  ///
  /// In ko, this message translates to:
  /// **'마지막 복원으로 바뀐 영역을 복원 전 데이터로 되돌립니다. 한 번만 할 수 있어요.'**
  String get walkBackupUndoConfirmBody;

  /// 되돌리기 확인 버튼
  ///
  /// In ko, this message translates to:
  /// **'되돌리기'**
  String get walkBackupUndoConfirmAction;

  /// 복원 · 되돌리기 결과 대화상자 제목
  ///
  /// In ko, this message translates to:
  /// **'복원을 마쳤어요'**
  String get walkBackupResultTitle;

  /// 복원 결과 대화상자: 다시 시작 안내
  ///
  /// In ko, this message translates to:
  /// **'앱을 다시 시작합니다.'**
  String get walkBackupResultRestart;

  /// 복원 결과 · 복구 안내의 다시 시작 버튼
  ///
  /// In ko, this message translates to:
  /// **'다시 시작'**
  String get walkBackupRestartAction;

  /// 복원 결과: 알람음 사본이 없어 기본음으로 바꿈
  ///
  /// In ko, this message translates to:
  /// **'백업에 없는 알람음은 기본 알람음으로 바꿨어요.'**
  String get walkBackupNoticeAlarmSound;

  /// 복원 결과: 알람 다시 예약 실패
  ///
  /// In ko, this message translates to:
  /// **'알람을 다시 걸지 못했어요. 알람 화면을 열면 다시 걸어요.'**
  String get walkBackupNoticeAlarmResync;

  /// 복원 결과: 일정 미리 알림 다시 예약 실패
  ///
  /// In ko, this message translates to:
  /// **'일정 알림을 다시 걸지 못했어요. 일정 화면을 열면 다시 걸어요.'**
  String get walkBackupNoticeScheduleResync;

  /// 복원 결과: 알림 · 정확한 알람 권한 꺼짐
  ///
  /// In ko, this message translates to:
  /// **'알람 권한을 켜 주세요.'**
  String get walkBackupNoticeAlarmPermission;

  /// 복원 결과: 위치 기록 서비스는 꺼진 채
  ///
  /// In ko, this message translates to:
  /// **'위치 기록은 꺼져 있어요. 지도 설정에서 켜세요.'**
  String get walkBackupNoticeLocationOff;

  /// 복원 결과: 위치 기록 보관 기간 안내(위치 기록 꺼짐 줄과 함께)
  ///
  /// In ko, this message translates to:
  /// **'보관 기간이 지난 위치 기록은 다음 정리 때 지워져요.'**
  String get walkBackupNoticeLocationRetention;

  /// 복원 결과: API 키는 백업에 없음
  ///
  /// In ko, this message translates to:
  /// **'물어보기 API 키를 다시 넣어 주세요.'**
  String get walkBackupNoticeApiKey;

  /// 복원 결과: 길찾기(ODsay) 키는 백업에 없음
  ///
  /// In ko, this message translates to:
  /// **'길찾기 ODsay 키를 다시 넣어 주세요.'**
  String get walkBackupNoticeTransitKey;

  /// 복원이 끝나지 못해 다시 시작이 필요할 때 제목
  ///
  /// In ko, this message translates to:
  /// **'앱을 다시 시작해 주세요'**
  String get walkBackupRecoveryTitle;

  /// 복원이 끝나지 못했을 때 본문
  ///
  /// In ko, this message translates to:
  /// **'복원을 끝내지 못했어요. 다시 시작하면 복원 전 데이터로 되돌립니다.'**
  String get walkBackupRecoveryBody;

  /// 진행 표시: 내보내기
  ///
  /// In ko, this message translates to:
  /// **'백업 파일을 만드는 중…'**
  String get walkBackupStepExporting;

  /// 진행 표시: 저장 위치로 복사
  ///
  /// In ko, this message translates to:
  /// **'저장하는 중…'**
  String get walkBackupStepSaving;

  /// 진행 표시: 검사
  ///
  /// In ko, this message translates to:
  /// **'백업 파일을 확인하는 중…'**
  String get walkBackupStepInspecting;

  /// 진행 표시: 복원
  ///
  /// In ko, this message translates to:
  /// **'복원하는 중…'**
  String get walkBackupStepRestoring;

  /// 진행 표시: 되돌리기
  ///
  /// In ko, this message translates to:
  /// **'되돌리는 중…'**
  String get walkBackupStepUndoing;

  /// 백업 실패: 형식 아님
  ///
  /// In ko, this message translates to:
  /// **'백업 파일이 아니에요'**
  String get walkBackupFailNotBackup;

  /// 백업 실패: 새 형식 · 새 영역 스키마
  ///
  /// In ko, this message translates to:
  /// **'더 새 버전의 앱에서 만든 백업이에요. 앱을 업데이트해 주세요'**
  String get walkBackupFailNewer;

  /// 백업 실패: 비밀번호 · 손상
  ///
  /// In ko, this message translates to:
  /// **'비밀번호가 틀렸거나 파일이 손상됐어요'**
  String get walkBackupFailPassword;

  /// 백업 실패: 무결성
  ///
  /// In ko, this message translates to:
  /// **'백업 파일이 손상됐어요'**
  String get walkBackupFailIntegrity;

  /// 백업 실패: 공간 부족
  ///
  /// In ko, this message translates to:
  /// **'저장 공간이 부족해요'**
  String get walkBackupFailNoSpace;

  /// 백업 실패: 취소
  ///
  /// In ko, this message translates to:
  /// **'취소했어요'**
  String get walkBackupFailCancelled;

  /// 백업 실패: 그 밖의 입출력
  ///
  /// In ko, this message translates to:
  /// **'백업 작업을 하지 못했어요'**
  String get walkBackupFailIo;

  /// 길찾기 설정 화면 제목 · 앱 설정 바로가기
  ///
  /// In ko, this message translates to:
  /// **'길찾기 설정'**
  String get walkTransitSettingsTitle;

  /// 길찾기 키 행 제목
  ///
  /// In ko, this message translates to:
  /// **'ODsay 키'**
  String get walkTransitKeyTitle;

  /// 키를 저장하지 않았을 때 행 부제
  ///
  /// In ko, this message translates to:
  /// **'키가 없어요'**
  String get walkTransitKeyEmpty;

  /// 키 확인됨
  ///
  /// In ko, this message translates to:
  /// **'연결됨'**
  String get walkTransitKeyStatusConnected;

  /// 키를 저장만 하고 확인하지 못함
  ///
  /// In ko, this message translates to:
  /// **'확인 전'**
  String get walkTransitKeyStatusUnverified;

  /// 키 입력칸 힌트
  ///
  /// In ko, this message translates to:
  /// **'키 붙여넣기'**
  String get walkTransitKeyInputHint;

  /// 키 저장 버튼
  ///
  /// In ko, this message translates to:
  /// **'저장'**
  String get walkTransitKeySave;

  /// 키 삭제 행
  ///
  /// In ko, this message translates to:
  /// **'키 삭제'**
  String get walkTransitKeyDelete;

  /// 키 삭제 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'길찾기 키를 지울까요?'**
  String get walkTransitKeyDeleteTitle;

  /// 키 삭제 확인 본문
  ///
  /// In ko, this message translates to:
  /// **'저장한 키가 이 기기에서 지워져요. 다시 쓰려면 키를 새로 넣어야 해요.'**
  String get walkTransitKeyDeleteBody;

  /// 키 확인 후 저장 스낵바
  ///
  /// In ko, this message translates to:
  /// **'길찾기 키를 연결했어요'**
  String get walkTransitKeySaved;

  /// 확인 못 한 채 저장 스낵바
  ///
  /// In ko, this message translates to:
  /// **'확인 없이 저장했어요'**
  String get walkTransitKeySavedUnverified;

  /// 키 저장 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'키를 저장하지 못했어요'**
  String get walkTransitKeySaveFailed;

  /// 키 삭제 스낵바
  ///
  /// In ko, this message translates to:
  /// **'키를 지웠어요'**
  String get walkTransitKeyDeleted;

  /// 키 삭제 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'키를 지우지 못했어요'**
  String get walkTransitKeyDeleteFailed;

  /// 네트워크로 키를 확인 못 했을 때 확인 창 제목
  ///
  /// In ko, this message translates to:
  /// **'확인 못 했어요'**
  String get walkTransitKeyUnverifiedTitle;

  /// 네트워크로 키를 확인 못 했을 때 확인 창 본문
  ///
  /// In ko, this message translates to:
  /// **'그래도 저장할까요?'**
  String get walkTransitKeyUnverifiedBody;

  /// 확인 못 한 채 저장 버튼
  ///
  /// In ko, this message translates to:
  /// **'그래도 저장'**
  String get walkTransitKeyUnverifiedConfirm;

  /// 실패 원인 원문 제목
  ///
  /// In ko, this message translates to:
  /// **'원인'**
  String get walkTransitFailureCause;

  /// 키 확인 중 네트워크 실패 요약
  ///
  /// In ko, this message translates to:
  /// **'ODsay 에 연결하지 못했어요'**
  String get walkTransitKeyNetworkFailed;

  /// 키 거절 시 콘솔 확인 안내
  ///
  /// In ko, this message translates to:
  /// **'ODsay 콘솔(lab.odsay.com)에서 이 키의 플랫폼과 등록값을 확인해 주세요. Android 키는 패키지 이름 com.karma.walk, 서버 키는 등록한 IP, 웹 키는 등록한 URI 에서 부를 때만 통해요.'**
  String get walkTransitKeyRejectedHint;

  /// 네트워크로 키를 확인 못 했을 때 확인 창 본문 — 원인 포함
  ///
  /// In ko, this message translates to:
  /// **'원인: {cause}\n\n그래도 저장할까요?'**
  String walkTransitKeyUnverifiedBodyWithCause(String cause);

  /// 길찾기 — 분류되지 않은 예외
  ///
  /// In ko, this message translates to:
  /// **'예상하지 못한 오류가 났어요'**
  String get walkTransitUnexpected;

  /// 키 발급 안내
  ///
  /// In ko, this message translates to:
  /// **'lab.odsay.com 에서 키를 발급받아요. 플랫폼은 Android, 패키지 이름은 com.karma.walk 로 등록해 주세요.'**
  String get walkTransitKeyGuide;

  /// 출발 칸 이름
  ///
  /// In ko, this message translates to:
  /// **'출발'**
  String get walkTransitFrom;

  /// 도착 칸 이름
  ///
  /// In ko, this message translates to:
  /// **'도착'**
  String get walkTransitTo;

  /// 바꾸기 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'출발 · 도착 바꾸기'**
  String get walkTransitSwap;

  /// 비어 있는 출발 · 도착 칸
  ///
  /// In ko, this message translates to:
  /// **'눌러서 고르기'**
  String get walkTransitPickHint;

  /// 출발 칸 — 현재 위치를 찾는 중
  ///
  /// In ko, this message translates to:
  /// **'현재 위치 찾는 중…'**
  String get walkTransitLocating;

  /// 출발 칸 — 현재 위치 실패
  ///
  /// In ko, this message translates to:
  /// **'현재 위치를 못 찾았어요 · 눌러서 고르기'**
  String get walkTransitLocationFailed;

  /// 현재 위치 지점 이름
  ///
  /// In ko, this message translates to:
  /// **'현재 위치'**
  String get walkTransitCurrentLocation;

  /// 집 지점 이름
  ///
  /// In ko, this message translates to:
  /// **'집'**
  String get walkTransitHome;

  /// 회사 지점 이름
  ///
  /// In ko, this message translates to:
  /// **'회사'**
  String get walkTransitWork;

  /// 장소 고르기 — 현재 위치 · 집 · 회사 묶음 머리
  ///
  /// In ko, this message translates to:
  /// **'내 장소'**
  String get walkTransitMyPlaces;

  /// 자주 간 곳 섹션 · 이름 없는 자주 간 곳
  ///
  /// In ko, this message translates to:
  /// **'자주 간 곳'**
  String get walkTransitFrequent;

  /// 최근 장소 섹션
  ///
  /// In ko, this message translates to:
  /// **'최근'**
  String get walkTransitRecent;

  /// 이름 없는 지점
  ///
  /// In ko, this message translates to:
  /// **'고른 곳'**
  String get walkTransitPlaceFallback;

  /// 출발 · 도착이 다 차지 않았을 때
  ///
  /// In ko, this message translates to:
  /// **'도착을 골라 주세요'**
  String get walkTransitIdle;

  /// 출발이 비었을 때
  ///
  /// In ko, this message translates to:
  /// **'출발을 골라 주세요'**
  String get walkTransitIdleFrom;

  /// 출발 · 도착이 다 차지 않았을 때 설명
  ///
  /// In ko, this message translates to:
  /// **'출발과 도착이 정해지면 바로 길을 찾아요'**
  String get walkTransitIdleBody;

  /// 결과 머리 — 받은 지 n분
  ///
  /// In ko, this message translates to:
  /// **'{minutes}분 전 결과'**
  String walkTransitFetchedAgo(int minutes);

  /// 결과 머리 — 1분 안
  ///
  /// In ko, this message translates to:
  /// **'방금 받은 결과'**
  String get walkTransitFetchedJustNow;

  /// 결과 다시 조회
  ///
  /// In ko, this message translates to:
  /// **'새로고침'**
  String get walkTransitRefresh;

  /// 결과 목록 위 안내
  ///
  /// In ko, this message translates to:
  /// **'환승 · 배차 대기 시간은 빠질 수 있어요'**
  String get walkTransitNote;

  /// 총 소요 시간(1시간 미만)
  ///
  /// In ko, this message translates to:
  /// **'{minutes}분'**
  String walkTransitTotal(int minutes);

  /// 총 소요 시간(1시간 이상)
  ///
  /// In ko, this message translates to:
  /// **'{hours}시간 {minutes}분'**
  String walkTransitTotalHours(int hours, int minutes);

  /// 총 소요 시간(딱 n시간)
  ///
  /// In ko, this message translates to:
  /// **'{hours}시간'**
  String walkTransitTotalHoursOnly(int hours);

  /// 경로 요약 — 환승 횟수
  ///
  /// In ko, this message translates to:
  /// **'환승 {count}'**
  String walkTransitTransfers(int count);

  /// 경로 요약 — 도보 시간 합
  ///
  /// In ko, this message translates to:
  /// **'도보 {minutes}분'**
  String walkTransitWalk(int minutes);

  /// 경로 요약 — 요금(천 단위 쉼표 포함)
  ///
  /// In ko, this message translates to:
  /// **'{fare}원'**
  String walkTransitFare(String fare);

  /// 키 없음 안내
  ///
  /// In ko, this message translates to:
  /// **'길찾기 키가 필요해요'**
  String get walkTransitMissingKey;

  /// 키 없음 안내 설명
  ///
  /// In ko, this message translates to:
  /// **'ODsay 키를 넣으면 대중교통 경로를 볼 수 있어요'**
  String get walkTransitMissingKeyBody;

  /// 키 설정 화면 열기 버튼
  ///
  /// In ko, this message translates to:
  /// **'키 설정'**
  String get walkTransitOpenKeySettings;

  /// 키 거부 안내
  ///
  /// In ko, this message translates to:
  /// **'ODsay 가 키를 받지 않았어요'**
  String get walkTransitKeyRejected;

  /// 한도 초과 안내
  ///
  /// In ko, this message translates to:
  /// **'오늘 무료 한도를 다 썼어요'**
  String get walkTransitQuota;

  /// 한도 초과 설명
  ///
  /// In ko, this message translates to:
  /// **'내일 다시 찾아볼 수 있어요'**
  String get walkTransitQuotaBody;

  /// 네트워크 오류
  ///
  /// In ko, this message translates to:
  /// **'인터넷 연결을 확인해 주세요'**
  String get walkTransitNetwork;

  /// 경로 없음
  ///
  /// In ko, this message translates to:
  /// **'대중교통 경로가 없어요'**
  String get walkTransitNoRoute;

  /// 너무 가까움
  ///
  /// In ko, this message translates to:
  /// **'걸어서 가는 거리예요'**
  String get walkTransitTooClose;

  /// 너무 가까움 설명
  ///
  /// In ko, this message translates to:
  /// **'출발과 도착이 가까워 대중교통 경로가 없어요'**
  String get walkTransitTooCloseBody;

  /// 서버 오류(설명은 원문)
  ///
  /// In ko, this message translates to:
  /// **'길을 찾지 못했어요'**
  String get walkTransitServer;

  /// 도구 앱바 ⋮ — 길찾기 키 설정
  ///
  /// In ko, this message translates to:
  /// **'길찾기 키 설정'**
  String get walkTransitMenuKeySettings;

  /// 장소 고르기 검색칸 힌트
  ///
  /// In ko, this message translates to:
  /// **'역 · 정류장 · 주소 검색'**
  String get walkTransitSearchHint;

  /// 집이 없을 때 행
  ///
  /// In ko, this message translates to:
  /// **'집 정하기'**
  String get walkTransitSetHome;

  /// 회사가 없을 때 행
  ///
  /// In ko, this message translates to:
  /// **'회사 정하기'**
  String get walkTransitSetWork;

  /// 집 · 회사 행 안내
  ///
  /// In ko, this message translates to:
  /// **'길게 눌러 지금 고른 곳으로 저장'**
  String get walkTransitSaveHint;

  /// 집 저장 스낵바
  ///
  /// In ko, this message translates to:
  /// **'지금 고른 곳을 집으로 저장했어요'**
  String get walkTransitSavedHome;

  /// 회사 저장 스낵바
  ///
  /// In ko, this message translates to:
  /// **'지금 고른 곳을 회사로 저장했어요'**
  String get walkTransitSavedWork;

  /// 저장할 지금 고른 곳이 없을 때
  ///
  /// In ko, this message translates to:
  /// **'먼저 장소를 골라 주세요'**
  String get walkTransitSaveNothing;

  /// 집 · 회사 저장 실패
  ///
  /// In ko, this message translates to:
  /// **'저장하지 못했어요'**
  String get walkTransitSaveFailed;

  /// 장소 고르기 검색 결과 섹션
  ///
  /// In ko, this message translates to:
  /// **'검색 결과'**
  String get walkTransitResults;

  /// 주소 검색 행
  ///
  /// In ko, this message translates to:
  /// **'주소로 찾기: \"{query}\"'**
  String walkTransitFindAddress(String query);

  /// 현재 위치 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'현재 위치를 찾지 못했어요'**
  String get walkTransitLocateFailed;

  /// 경로 상세 제목
  ///
  /// In ko, this message translates to:
  /// **'경로 상세'**
  String get walkTransitDetailTitle;

  /// 상세 — 도보 구간
  ///
  /// In ko, this message translates to:
  /// **'도보 {minutes}분({meters}m)'**
  String walkTransitLegWalk(int minutes, int meters);

  /// 상세 — 탈것 사이 도보 구간
  ///
  /// In ko, this message translates to:
  /// **'환승 도보 {minutes}분'**
  String walkTransitLegTransferWalk(int minutes);

  /// 상세 — 탄 곳 → 내린 곳
  ///
  /// In ko, this message translates to:
  /// **'{start} → {end}'**
  String walkTransitLegStops(String start, String end);

  /// 상세 — 지하철 정거장 수 · 시간
  ///
  /// In ko, this message translates to:
  /// **'{count}개 역 · {minutes}분'**
  String walkTransitLegSubwayInfo(int count, int minutes);

  /// 상세 — 지하철 방면
  ///
  /// In ko, this message translates to:
  /// **'{way} 방면'**
  String walkTransitLegWay(String way);

  /// 상세 — 버스 정거장 수 · 시간
  ///
  /// In ko, this message translates to:
  /// **'{count}개 정류장 · {minutes}분'**
  String walkTransitLegBusInfo(int count, int minutes);

  /// 사용량 화면: 일기 저장 시 AI 스토리 고르기 쓰임 줄 꼬리표
  ///
  /// In ko, this message translates to:
  /// **'스토리 고르기'**
  String get walkChatUsageStoryClassify;

  /// 작성 화면: 올리기를 누른 뒤 AI 가 고른 스토리를 보이는 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'이 스토리에 올릴까요?'**
  String get walkDiaryStoryAiTitle;

  /// AI 스토리 시트: 새 스토리를 제안할 때 이름 칸 위 작은 꼬리표
  ///
  /// In ko, this message translates to:
  /// **'새 스토리'**
  String get walkDiaryStoryAiNewLabel;

  /// AI 스토리 시트: 새 스토리 이름 칸 힌트
  ///
  /// In ko, this message translates to:
  /// **'스토리 이름'**
  String get walkDiaryStoryAiNewHint;

  /// AI 스토리 시트: 추천을 받아 바로 저장하는 버튼
  ///
  /// In ko, this message translates to:
  /// **'여기에 올리기'**
  String get walkDiaryStoryAiAccept;

  /// AI 스토리 시트: 제안한 새 스토리를 만들고 저장하는 버튼
  ///
  /// In ko, this message translates to:
  /// **'만들고 올리기'**
  String get walkDiaryStoryAiCreateAccept;

  /// AI 스토리 시트: 스토리 고르기 시트를 여는 버튼
  ///
  /// In ko, this message translates to:
  /// **'다른 스토리 고르기'**
  String get walkDiaryStoryAiOther;

  /// 작성 화면: AI 스토리 고르기 첫 사용 동의 제목
  ///
  /// In ko, this message translates to:
  /// **'AI가 스토리 고르기'**
  String get walkDiaryStoryAiConsentTitle;

  /// 작성 화면: AI 스토리 고르기 동의 — 보내는 것과 벤더
  ///
  /// In ko, this message translates to:
  /// **'올릴 때 글 · 시각 · 장소 이름 · 태그와 진행 중인 스토리 이름, 스토리마다 최근 기록 몇 개의 앞부분이 {vendor}로 전송돼 어울리는 스토리를 골라요. 일기 설정에서 끌 수 있어요.'**
  String walkDiaryStoryAiConsentNotice(String vendor);

  /// AI 스토리 동의: 수락 버튼
  ///
  /// In ko, this message translates to:
  /// **'켜기'**
  String get walkDiaryStoryAiConsentAccept;

  /// AI 스토리 동의: 거절 버튼 — 기능을 끄고 그대로 저장
  ///
  /// In ko, this message translates to:
  /// **'안 함'**
  String get walkDiaryStoryAiConsentDecline;

  /// 일기 설정: 저장할 때 AI 스토리 고르기 스위치
  ///
  /// In ko, this message translates to:
  /// **'AI가 스토리 고르기'**
  String get walkDiaryStoryAiSetting;

  /// 일기 설정: AI 스토리 고르기 설명
  ///
  /// In ko, this message translates to:
  /// **'올릴 때 어울리는 스토리를 추천하거나 새 스토리를 제안해요. 물어보기에 연결한 키를 써요.'**
  String get walkDiaryStoryAiSettingDescription;

  /// 작성 화면: 올릴 때 AI 가 같은 날 기록과 한 나들이로 묶어 자동 스토리를 만든 뒤 알림(되돌리기 동작이 붙는다). count 는 새 기록 포함
  ///
  /// In ko, this message translates to:
  /// **'기록 {count}개를 \'{title}\' 스토리로 묶었어요'**
  String walkDiaryStoryBundled(int count, String title);

  /// 스토리 목록 · 머리: AI 가 같은 날 기록을 묶어 만든 스토리 표시(기간 앞)
  ///
  /// In ko, this message translates to:
  /// **'자동'**
  String get walkDiaryStoryAutoBadge;

  /// 채팅 탭 진행 줄: generate_image 도구 라벨
  ///
  /// In ko, this message translates to:
  /// **'그림 그리는 중'**
  String get walkChatToolGenerateImage;

  /// 채팅 탭 진행 줄: 그림 만들기 성공 결과
  ///
  /// In ko, this message translates to:
  /// **'그림 만듦'**
  String get walkChatToolMadeImage;

  /// 채팅 탭 진행 줄: AI로 채우기 도구(fill_*_form) 라벨
  ///
  /// In ko, this message translates to:
  /// **'작성 화면 채우는 중'**
  String get walkChatToolFillForm;

  /// 채팅 탭 진행 줄: AI로 채우기 도구 성공 결과
  ///
  /// In ko, this message translates to:
  /// **'작성 화면 채움'**
  String get walkChatToolFilledForm;

  /// 답 말풍선 아래 칩: 채운 일정 작성 화면을 연다 — title 은 제목, when 은 날짜 시각
  ///
  /// In ko, this message translates to:
  /// **'일정 작성 열기 — {title} · {when}'**
  String walkChatEventFormOpen(String title, String when);

  /// 답 말풍선 아래 칩: 채운 일정을 저장했다(누를 수 없음)
  ///
  /// In ko, this message translates to:
  /// **'저장함 — {title} · {when}'**
  String walkChatEventFormSaved(String title, String when);

  /// 답 말풍선 아래 칩: 채운 일기 작성 화면을 연다 — first 는 글 첫 줄
  ///
  /// In ko, this message translates to:
  /// **'일기 쓰기 열기 — {first}'**
  String walkChatDiaryFormOpen(String first);

  /// 답 말풍선 아래 칩: 채운 일기를 올렸다(누를 수 없음)
  ///
  /// In ko, this message translates to:
  /// **'올림 — {first}'**
  String walkChatDiaryFormSaved(String first);

  /// 일기 작성 화면 AI로 채우기 입력 칸 안내
  ///
  /// In ko, this message translates to:
  /// **'예: 오늘 한강에서 친구랑 자전거 탔어'**
  String get walkDiaryAiFillHint;

  /// 채팅에서 연 일정 작성 화면에서 저장한 뒤 스낵바
  ///
  /// In ko, this message translates to:
  /// **'일정에 저장했어요'**
  String get walkChatEventSaved;

  /// 채팅 탭 진행 줄: 그림 만들기 실패 결과
  ///
  /// In ko, this message translates to:
  /// **'그림 못 만듦'**
  String get walkChatToolImageFailed;

  /// 사용량 화면: 그림 만들기 쓰임 줄 꼬리표
  ///
  /// In ko, this message translates to:
  /// **'그림 만들기'**
  String get walkChatUsageImageGenerate;

  /// 채팅 탭 진행 줄: search_chats 도구 라벨
  ///
  /// In ko, this message translates to:
  /// **'지난 대화 찾는 중'**
  String get walkChatToolSearchChats;

  /// 채팅 탭 진행 줄: search_chats 결과 개수
  ///
  /// In ko, this message translates to:
  /// **'지난 대화 {count}개'**
  String walkChatToolFoundChats(int count);

  /// 사용량 화면: 대화 자동 기억 쓰임 줄 꼬리표
  ///
  /// In ko, this message translates to:
  /// **'자동 기억'**
  String get walkChatUsageAutoMemory;

  /// 물어보기 설정 › 위키: 자동 기억 스위치
  ///
  /// In ko, this message translates to:
  /// **'대화 자동 기억'**
  String get walkChatAutoMemory;

  /// 물어보기 설정 › 위키: 자동 기억 설명
  ///
  /// In ko, this message translates to:
  /// **'대화를 떠나면(새 대화 · 다른 대화 · 탭 이동 · 앱 닫기) 그 대화에서 오래 쓸 내용(나에 대한 사실 · 선호 · 진행 중인 일 · 결정)을 위키에 저장하고, 다음 대화에서 지난 대화를 찾아 참고해요. 정리할 때 대화 글이 연결한 벤더의 저렴한 모델로 보내져요.'**
  String get walkChatAutoMemoryNote;

  /// 물어보기 설정: 자동 기억 저장 실패
  ///
  /// In ko, this message translates to:
  /// **'설정을 바꾸지 못했어요'**
  String get walkChatAutoMemoryFailed;

  /// 위키 목록 · 메모: 자동 기억이 만든 메모 표시
  ///
  /// In ko, this message translates to:
  /// **'자동'**
  String get walkChatWikiAutoBadge;

  /// 대화 설정 시트 · 물어보기 설정: 말투 행 제목 · 고르기 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'말투'**
  String get walkChatToneTitle;

  /// 말투 선택지: 기본
  ///
  /// In ko, this message translates to:
  /// **'기본'**
  String get walkChatToneStandard;

  /// 말투 선택지: 다정한 존댓말
  ///
  /// In ko, this message translates to:
  /// **'다정한 존댓말'**
  String get walkChatToneWarm;

  /// 말투 선택지: 친구처럼 반말
  ///
  /// In ko, this message translates to:
  /// **'친구처럼 반말'**
  String get walkChatToneCasual;

  /// 말투 선택지: 짧고 건조하게
  ///
  /// In ko, this message translates to:
  /// **'짧고 건조하게'**
  String get walkChatToneTerse;

  /// 말투 선택지: 직접 입력(한 줄)
  ///
  /// In ko, this message translates to:
  /// **'직접 입력'**
  String get walkChatToneCustom;

  /// 말투 직접 입력 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'말투 직접 입력'**
  String get walkChatToneCustomTitle;

  /// 말투 직접 입력 칸 힌트
  ///
  /// In ko, this message translates to:
  /// **'예: 존댓말로, 이모지는 조금만'**
  String get walkChatToneCustomHint;

  /// 말투 고르기 시트 설명
  ///
  /// In ko, this message translates to:
  /// **'다음 질문부터 이 말투로 답해요'**
  String get walkChatToneSheetHint;

  /// 물어보기 설정: 그림 만들기 스위치 제목
  ///
  /// In ko, this message translates to:
  /// **'그림 만들기'**
  String get walkChatImageGenTitle;

  /// 물어보기 설정: 그림 만들기 스위치 설명
  ///
  /// In ko, this message translates to:
  /// **'OpenAI 에 연결했을 때 요청하면 그림을 만들어 답에 붙여요. 한 장마다 요금이 들어요'**
  String get walkChatImageGenHint;

  /// 물어보기 설정: 말투 · 그림 만들기 섹션 머리
  ///
  /// In ko, this message translates to:
  /// **'답'**
  String get walkChatAnswerSection;

  /// 답 말풍선: 작업 폴더에서 지워진 그림 자리
  ///
  /// In ko, this message translates to:
  /// **'그림을 찾을 수 없어요'**
  String get walkChatImageMissing;

  /// 말풍선 길게 누르기 시트: 원문 그대로(마크다운 기호 포함) 복사
  ///
  /// In ko, this message translates to:
  /// **'글 복사'**
  String get walkChatCopyText;

  /// 말풍선 글을 복사한 뒤 스낵바
  ///
  /// In ko, this message translates to:
  /// **'복사했어요'**
  String get walkChatCopied;

  /// 일정 시각 칸 — 종일 일정
  ///
  /// In ko, this message translates to:
  /// **'종일'**
  String get walkScheduleAllDay;

  /// 일정 알림 · 상세의 날짜 머리 — 내일
  ///
  /// In ko, this message translates to:
  /// **'내일'**
  String get walkScheduleTomorrow;

  /// 며칠에 걸친 일정의 꼬리 — total 일 중 index 번째 날
  ///
  /// In ko, this message translates to:
  /// **'({index}/{total}일)'**
  String walkScheduleDayOf(int index, int total);

  /// 반복 말 — 매일 · n일마다
  ///
  /// In ko, this message translates to:
  /// **'{n, plural, =1{매일} other{{n}일마다}}'**
  String walkScheduleEveryDay(int n);

  /// 반복 말 — 매주 · n주마다(요일은 뒤에 붙는다)
  ///
  /// In ko, this message translates to:
  /// **'{n, plural, =1{매주} other{{n}주마다}}'**
  String walkScheduleEveryWeek(int n);

  /// 반복 말 — 매월 · n개월마다(날은 뒤에 붙는다)
  ///
  /// In ko, this message translates to:
  /// **'{n, plural, =1{매월} other{{n}개월마다}}'**
  String walkScheduleEveryMonth(int n);

  /// 반복 말 — 매년 · n년마다
  ///
  /// In ko, this message translates to:
  /// **'{n, plural, =1{매년} other{{n}년마다}}'**
  String walkScheduleEveryYear(int n);

  /// 반복 요일 여러 개를 잇는 구분자
  ///
  /// In ko, this message translates to:
  /// **', '**
  String get walkScheduleWeekdaySeparator;

  /// 매주 반복의 요일 덩어리 — days 는 '화, 목'
  ///
  /// In ko, this message translates to:
  /// **'{days}'**
  String walkScheduleOnWeekdays(String days);

  /// 매월 반복의 n일
  ///
  /// In ko, this message translates to:
  /// **'{day}일'**
  String walkScheduleOnMonthDay(int day);

  /// 매월 반복의 n번째 요일 — nth 는 '1'~'4', weekday 는 '화'
  ///
  /// In ko, this message translates to:
  /// **'{nth}번째 {weekday}'**
  String walkScheduleOnNthWeekday(String nth, String weekday);

  /// 매월 반복의 마지막 요일
  ///
  /// In ko, this message translates to:
  /// **'마지막 {weekday}'**
  String walkScheduleOnLastWeekday(String weekday);

  /// 매월 반복의 마지막 날
  ///
  /// In ko, this message translates to:
  /// **'마지막 날'**
  String get walkScheduleOnLastDay;

  /// 반복 끝 — 날짜까지
  ///
  /// In ko, this message translates to:
  /// **'{date}까지'**
  String walkScheduleUntil(String date);

  /// 반복 끝 — n회
  ///
  /// In ko, this message translates to:
  /// **'{n}회'**
  String walkScheduleCount(int n);

  /// 알림 — 시각 있는 일정의 정각
  ///
  /// In ko, this message translates to:
  /// **'정각'**
  String get walkScheduleReminderAtStart;

  /// 알림 — 종일 일정의 당일
  ///
  /// In ko, this message translates to:
  /// **'당일'**
  String get walkScheduleReminderSameDay;

  /// 알림 — 분 전
  ///
  /// In ko, this message translates to:
  /// **'{n}분 전'**
  String walkScheduleReminderMinutesBefore(int n);

  /// 알림 — 시간 전
  ///
  /// In ko, this message translates to:
  /// **'{n}시간 전'**
  String walkScheduleReminderHoursBefore(int n);

  /// 알림 — 일 전
  ///
  /// In ko, this message translates to:
  /// **'{n}일 전'**
  String walkScheduleReminderDaysBefore(int n);

  /// 알림 — 주 전
  ///
  /// In ko, this message translates to:
  /// **'{n}주 전'**
  String walkScheduleReminderWeeksBefore(int n);

  /// 일정 보기 전환 — 월
  ///
  /// In ko, this message translates to:
  /// **'월'**
  String get walkScheduleViewMonth;

  /// 일정 보기 전환 — 주
  ///
  /// In ko, this message translates to:
  /// **'주'**
  String get walkScheduleViewWeek;

  /// 일정 보기 전환 — 일
  ///
  /// In ko, this message translates to:
  /// **'일'**
  String get walkScheduleViewDay;

  /// 일정 보기 전환 — 목록
  ///
  /// In ko, this message translates to:
  /// **'목록'**
  String get walkScheduleViewList;

  /// 일정 머리 — 오늘로 가는 버튼
  ///
  /// In ko, this message translates to:
  /// **'오늘'**
  String get walkScheduleToday;

  /// 일정 머리 — 앞 달(주 · 일)로 가는 아이콘 버튼의 설명
  ///
  /// In ko, this message translates to:
  /// **'이전'**
  String get walkSchedulePrevious;

  /// 일정 머리 — 다음 달(주 · 일)로 가는 아이콘 버튼의 설명
  ///
  /// In ko, this message translates to:
  /// **'다음'**
  String get walkScheduleNext;

  /// 일정이 하나도 없을 때(첫 사용)의 빈 상태
  ///
  /// In ko, this message translates to:
  /// **'일정을 적어 두면 제때 알려 줘요'**
  String get walkScheduleEmptyFirst;

  /// 월 보기에서 고른 날에 일정이 없을 때
  ///
  /// In ko, this message translates to:
  /// **'이 날은 일정이 없어요'**
  String get walkScheduleEmptyDay;

  /// 목록 보기에 오늘부터의 일정이 없을 때
  ///
  /// In ko, this message translates to:
  /// **'다가오는 일정이 없어요'**
  String get walkScheduleEmptyUpcoming;

  /// 목록 보기 맨 위 — 지난 일정을 한 달 더 읽는 버튼. month 는 '2026년 10월'
  ///
  /// In ko, this message translates to:
  /// **'{month} 일정 보기'**
  String walkScheduleShowEarlier(String month);

  /// 목록 보기 맨 아래 — 어디까지 보이는지
  ///
  /// In ko, this message translates to:
  /// **'1년 뒤까지의 일정이에요'**
  String get walkScheduleListRange;

  /// 일정 화면 읽기 실패 안내
  ///
  /// In ko, this message translates to:
  /// **'일정을 불러오지 못했어요'**
  String get walkScheduleLoadFailed;

  /// 월 달력 칸 · 주 · 일 보기 날짜 머리의 화면 낭독 — date 는 '11월 25일 (수)'(공휴일이면 이름까지)
  ///
  /// In ko, this message translates to:
  /// **'{count, plural, =0{{date}, 일정 없음} other{{date}, 일정 {count}개}}'**
  String walkScheduleDayCell(String date, int count);

  /// 월 달력 칸에서 막대 두 줄에 못 담은 일정 수
  ///
  /// In ko, this message translates to:
  /// **'+{count}'**
  String walkScheduleMore(int count);

  /// 일정 행의 반복 아이콘 화면 낭독
  ///
  /// In ko, this message translates to:
  /// **'반복'**
  String get walkScheduleRepeats;

  /// 기본 분류의 이름(DB 에는 비어 있다)
  ///
  /// In ko, this message translates to:
  /// **'내 일정'**
  String get walkScheduleDefaultCategory;

  /// 일정 ＋ 버튼의 설명 · 새 일정 작성 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'새 일정'**
  String get walkScheduleNewEvent;

  /// 주 · 일 보기 날짜 머리의 화면 낭독 동작 — 그날 종일 일정 작성
  ///
  /// In ko, this message translates to:
  /// **'새 종일 일정'**
  String get walkScheduleNewAllDayEvent;

  /// 일정 고치기 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'일정 고치기'**
  String get walkScheduleEditEvent;

  /// 일정 상세 앱바 · 행 동작 — 고치기
  ///
  /// In ko, this message translates to:
  /// **'고치기'**
  String get walkScheduleEdit;

  /// 일정 상세 ⋮ · 행 동작 — 같은 내용으로 새 일정 작성
  ///
  /// In ko, this message translates to:
  /// **'복제'**
  String get walkScheduleDuplicate;

  /// 일정 상세 ⋮ · 행 동작 — 휴지통으로
  ///
  /// In ko, this message translates to:
  /// **'지우기'**
  String get walkScheduleDelete;

  /// 일정 작성 화면 닫기 아이콘 버튼의 설명
  ///
  /// In ko, this message translates to:
  /// **'닫기'**
  String get walkScheduleClose;

  /// 일정 작성 — 제목 칸
  ///
  /// In ko, this message translates to:
  /// **'제목'**
  String get walkScheduleTitle;

  /// 제목을 비우고 저장한 일정의 제목
  ///
  /// In ko, this message translates to:
  /// **'(제목 없음)'**
  String get walkScheduleUntitled;

  /// 일정 작성 — 시작 칸
  ///
  /// In ko, this message translates to:
  /// **'시작'**
  String get walkScheduleStart;

  /// 일정 작성 — 끝 칸
  ///
  /// In ko, this message translates to:
  /// **'끝'**
  String get walkScheduleEnd;

  /// 일정 작성 — 끝 칸 아래 오류(저장을 막는다)
  ///
  /// In ko, this message translates to:
  /// **'끝이 시작보다 앞이에요'**
  String get walkScheduleEndBeforeStart;

  /// 일정 작성 — 겹치는 일정 안내 띠. others 는 title 말고 더 겹치는 수
  ///
  /// In ko, this message translates to:
  /// **'{others, plural, =0{같은 시간에 다른 일정이 있어요: {title}} other{같은 시간에 다른 일정이 있어요: {title} 외 {others}개}}'**
  String walkScheduleOverlap(String title, int others);

  /// 일정 작성 — 분류 칸 · 분류 고르기 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'분류'**
  String get walkScheduleCategory;

  /// 일정 작성 · 상세 — 장소 칸
  ///
  /// In ko, this message translates to:
  /// **'장소'**
  String get walkSchedulePlace;

  /// 일정 작성 — 역 · 주소 검색으로 장소 고르기
  ///
  /// In ko, this message translates to:
  /// **'장소 찾기'**
  String get walkScheduleFindPlace;

  /// 일정 작성 · 상세 — 메모 칸
  ///
  /// In ko, this message translates to:
  /// **'메모'**
  String get walkScheduleNote;

  /// 일정 상세 — 알림 줄 아이콘의 화면 낭독
  ///
  /// In ko, this message translates to:
  /// **'알림'**
  String get walkScheduleReminder;

  /// 일정 상세 — 시각 줄 아이콘의 화면 낭독
  ///
  /// In ko, this message translates to:
  /// **'날짜와 시각'**
  String get walkScheduleWhen;

  /// 일정 작성 — 바꾼 것이 있는데 나갈 때 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'작성을 그만둘까요?'**
  String get walkScheduleDiscardTitle;

  /// 일정 작성 — 나갈 때 확인 글
  ///
  /// In ko, this message translates to:
  /// **'바꾼 내용은 저장되지 않아요.'**
  String get walkScheduleDiscardContent;

  /// 일정 작성 — 나갈 때 확인 버튼
  ///
  /// In ko, this message translates to:
  /// **'그만두기'**
  String get walkScheduleDiscardConfirm;

  /// 일정 저장 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'일정을 저장하지 못했어요'**
  String get walkScheduleSaveFailed;

  /// 없는 일정을 열었거나 고치는 사이 지워졌을 때
  ///
  /// In ko, this message translates to:
  /// **'지워진 일정이에요'**
  String get walkScheduleGone;

  /// 일정 상세 — 읽을 수 없는 반복 규칙 안내
  ///
  /// In ko, this message translates to:
  /// **'반복 규칙을 읽을 수 없어 첫 일정만 보여요'**
  String get walkScheduleRuleUnreadable;

  /// 일정 지우기 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'일정을 지울까요?'**
  String get walkScheduleDeleteTitle;

  /// 일정 지우기 확인 글
  ///
  /// In ko, this message translates to:
  /// **'휴지통으로 옮겨요. 30일 뒤에 완전히 지워져요.'**
  String get walkScheduleDeleteContent;

  /// 반복 일정 지우기 확인 글 — 시리즈 전체가 휴지통으로 간다
  ///
  /// In ko, this message translates to:
  /// **'이 일정의 반복 전체를 휴지통으로 옮겨요. 30일 뒤에 완전히 지워져요.'**
  String get walkScheduleDeleteSeriesContent;

  /// 일정을 지운 뒤 스낵바(되돌리기)
  ///
  /// In ko, this message translates to:
  /// **'일정을 휴지통으로 옮겼어요'**
  String get walkScheduleTrashed;

  /// 일정 지우기 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'휴지통으로 옮기지 못했어요. 다시 시도해 주세요'**
  String get walkScheduleTrashFailed;

  /// 일정을 지운 뒤 스낵바의 동작
  ///
  /// In ko, this message translates to:
  /// **'되돌리기'**
  String get walkScheduleUndo;

  /// 일정 지우기 되돌리기 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'되돌리지 못했어요'**
  String get walkScheduleRestoreFailed;

  /// 첫 사용 빈 상태의 보조 설명
  ///
  /// In ko, this message translates to:
  /// **'＋ 를 눌러 첫 일정을 적어 보세요'**
  String get walkScheduleEmptyFirstHint;

  /// 일정 목록 아래 안내 — 행 길게 누르기
  ///
  /// In ko, this message translates to:
  /// **'일정을 길게 누르면 고치기 · 복제 · 지우기'**
  String get walkScheduleLongPressHint;

  /// 주 · 일 보기 시간 눈금 아래의 안내 — 길게 누르기
  ///
  /// In ko, this message translates to:
  /// **'빈 시간을 길게 누르면 새 일정, 일정을 길게 누르면 고치기 · 복제 · 지우기'**
  String get walkScheduleGridHint;

  /// 반복 고르기 — 반복하지 않음 · 작성 화면 반복 칸의 값
  ///
  /// In ko, this message translates to:
  /// **'안 함'**
  String get walkScheduleRepeatNone;

  /// 반복 고르기 — 직접 정하기 · 그 시트의 제목
  ///
  /// In ko, this message translates to:
  /// **'직접'**
  String get walkScheduleRepeatCustom;

  /// 반복 직접 정하기 — 몇 일 · 주 · 월 · 년마다인지 적는 칸
  ///
  /// In ko, this message translates to:
  /// **'간격'**
  String get walkScheduleRepeatInterval;

  /// 반복 간격이 범위를 벗어났을 때
  ///
  /// In ko, this message translates to:
  /// **'1~99 사이로 적어 주세요'**
  String get walkScheduleRepeatIntervalRange;

  /// 반복 간격의 단위
  ///
  /// In ko, this message translates to:
  /// **'일'**
  String get walkScheduleRepeatUnitDay;

  /// 반복 간격의 단위
  ///
  /// In ko, this message translates to:
  /// **'주'**
  String get walkScheduleRepeatUnitWeek;

  /// 반복 간격의 단위
  ///
  /// In ko, this message translates to:
  /// **'월'**
  String get walkScheduleRepeatUnitMonth;

  /// 반복 간격의 단위
  ///
  /// In ko, this message translates to:
  /// **'년'**
  String get walkScheduleRepeatUnitYear;

  /// 반복 직접 정하기 — 매주의 요일 고르기
  ///
  /// In ko, this message translates to:
  /// **'요일'**
  String get walkScheduleRepeatWeekdays;

  /// 반복 직접 정하기 — 매월의 날 고르기
  ///
  /// In ko, this message translates to:
  /// **'날'**
  String get walkScheduleRepeatMonthDay;

  /// 반복 직접 정하기 — 언제까지 반복하는지
  ///
  /// In ko, this message translates to:
  /// **'반복 끝'**
  String get walkScheduleRepeatEnds;

  /// 반복 끝 — 끝없이
  ///
  /// In ko, this message translates to:
  /// **'없음'**
  String get walkScheduleRepeatEndNever;

  /// 반복 끝 — 날짜를 정함
  ///
  /// In ko, this message translates to:
  /// **'날짜까지'**
  String get walkScheduleRepeatEndUntil;

  /// 반복 끝 — 횟수를 정함 · 횟수 칸
  ///
  /// In ko, this message translates to:
  /// **'횟수'**
  String get walkScheduleRepeatEndCount;

  /// 반복 횟수가 범위를 벗어났을 때
  ///
  /// In ko, this message translates to:
  /// **'1~999 사이로 적어 주세요'**
  String get walkScheduleRepeatCountRange;

  /// 반복이 끝나는 날짜를 고르는 행
  ///
  /// In ko, this message translates to:
  /// **'마지막 날짜'**
  String get walkScheduleRepeatLastDay;

  /// 반복이 끝나는 날이 첫 회차보다 앞이라 저장할 수 없을 때
  ///
  /// In ko, this message translates to:
  /// **'반복이 끝나는 날이 첫 일정보다 앞이에요'**
  String get walkScheduleRepeatUntilBeforeStart;

  /// 반복 직접 정하기 시트의 확정 버튼
  ///
  /// In ko, this message translates to:
  /// **'완료'**
  String get walkScheduleRepeatDone;

  /// 일정 작성 — 시작이 반복 규칙에 맞지 않아 옮겨질 날
  ///
  /// In ko, this message translates to:
  /// **'반복에 맞춰 {date}로 옮겨 저장해요'**
  String walkScheduleRepeatMovedStart(String date);

  /// 반복 일정의 뒤 회차에서 반복을 바꿔 시작이 옮겨질 때 — 이후 모두의 첫 날
  ///
  /// In ko, this message translates to:
  /// **'‘이후 모두’로 고치면 {date}부터예요'**
  String walkScheduleRepeatMovedFollowing(String date);

  /// 뒤 회차에서 반복을 바꿔 모두에 저장할 때 확인 — 실제 첫 날과 반복 말
  ///
  /// In ko, this message translates to:
  /// **'반복 전체가 바뀌어요. {date}부터 {rule}.'**
  String walkScheduleAllBecomes(String date, String rule);

  /// 뒤 회차에서 반복을 안 함으로 바꿔 모두에 저장할 때 확인
  ///
  /// In ko, this message translates to:
  /// **'{date} 하루만 남아요.'**
  String walkScheduleAllSingle(String date);

  /// 모두에 저장하면 보던 날의 회차가 없어질 때 확인
  ///
  /// In ko, this message translates to:
  /// **'보고 있던 {date}에는 더 이상 없어요.'**
  String walkScheduleViewedGone(String date);

  /// 모두에 저장해도 보던 날의 회차가 남을 때 확인
  ///
  /// In ko, this message translates to:
  /// **'보고 있던 {date}에는 그대로 있어요.'**
  String walkScheduleViewedStays(String date);

  /// 반복 일정의 날짜를 옮겨 반복 칸이 옮긴 규칙을 보일 때
  ///
  /// In ko, this message translates to:
  /// **'옮긴 날짜에 맞춘 반복이에요. 이 일정만 고치면 반복은 그대로예요'**
  String get walkScheduleRepeatShifted;

  /// 따로 고친 회차에서 반복 칸을 잠근 까닭
  ///
  /// In ko, this message translates to:
  /// **'따로 고친 일정이라 반복은 여기서 바꿀 수 없어요'**
  String get walkScheduleRepeatOverridden;

  /// 반복 규칙을 읽을 수 없을 때 반복 칸의 값
  ///
  /// In ko, this message translates to:
  /// **'읽을 수 없는 반복'**
  String get walkScheduleRepeatUnreadable;

  /// 읽을 수 없는 규칙의 일정에서 날짜 · 시각 · 종일 · 반복 칸을 잠근 까닭
  ///
  /// In ko, this message translates to:
  /// **'반복 규칙을 읽을 수 없어 날짜와 시각, 반복은 바꿀 수 없어요. 다른 내용은 반복 전체에 저장해요'**
  String get walkScheduleRepeatUnreadableLocked;

  /// 반복 일정에서 고를 수 있는 범위가 모두뿐일 때 — 저장하기 전 안내
  ///
  /// In ko, this message translates to:
  /// **'바꾼 내용이 모든 반복에 저장돼요'**
  String get walkScheduleRepeatAllOnly;

  /// 반복 일정을 저장할 때 범위 고르기 제목
  ///
  /// In ko, this message translates to:
  /// **'어디까지 고칠까요?'**
  String get walkScheduleScopeEditTitle;

  /// 반복 일정을 지울 때 범위 고르기 제목
  ///
  /// In ko, this message translates to:
  /// **'어디까지 지울까요?'**
  String get walkScheduleScopeDeleteTitle;

  /// 반복 일정의 범위 — 이 회차만
  ///
  /// In ko, this message translates to:
  /// **'이 일정만'**
  String get walkScheduleScopeThis;

  /// 반복 일정의 범위 — 이 회차부터 뒤
  ///
  /// In ko, this message translates to:
  /// **'이후 모두'**
  String get walkScheduleScopeFollowing;

  /// 반복 일정의 범위 — 시리즈 전체
  ///
  /// In ko, this message translates to:
  /// **'모두'**
  String get walkScheduleScopeAll;

  /// 반복 일정을 고치면 따로 고친 날 · 지운 날이 사라질 때 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'이대로 저장할까요?'**
  String get walkScheduleDropTitle;

  /// 사라지는 것 — 따로 고친 회차의 수
  ///
  /// In ko, this message translates to:
  /// **'따로 고친 날 {n}개'**
  String walkScheduleDropOverrides(int n);

  /// 사라지는 것 — 지운 회차의 수
  ///
  /// In ko, this message translates to:
  /// **'지운 날 {n}개'**
  String walkScheduleDropCancelled(int n);

  /// 반복 일정을 고치면 사라지는 것. items 는 따로 고친 날 · 지운 날의 수
  ///
  /// In ko, this message translates to:
  /// **'{items}가 사라져요.'**
  String walkScheduleDropContent(String items);

  /// 고치는 사이 일정이 달라져 저장하지 않았을 때
  ///
  /// In ko, this message translates to:
  /// **'그사이 일정이 바뀌었어요. 확인하고 다시 저장해 주세요'**
  String get walkScheduleChangedMeanwhile;

  /// 범위를 고르는 사이 일정이 달라져 지우지 않았을 때
  ///
  /// In ko, this message translates to:
  /// **'그사이 일정이 바뀌어 지우지 않았어요'**
  String get walkScheduleChangedMeanwhileDelete;

  /// 반복 일정의 회차(부터)를 고친 뒤 되돌리기 스낵바
  ///
  /// In ko, this message translates to:
  /// **'일정을 고쳤어요'**
  String get walkScheduleEdited;

  /// 범위를 묻지 않고 시리즈 전체를 고친 뒤 스낵바
  ///
  /// In ko, this message translates to:
  /// **'모든 반복에 저장했어요'**
  String get walkScheduleEditedAll;

  /// 반복 일정의 회차(부터)를 지운 뒤 되돌리기 스낵바
  ///
  /// In ko, this message translates to:
  /// **'일정을 지웠어요'**
  String get walkScheduleDeleted;

  /// 반복 일정의 회차 지우기 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'일정을 지우지 못했어요. 다시 시도해 주세요'**
  String get walkScheduleDeleteFailed;

  /// 되돌리기를 눌렀지만 그사이 바뀌어 되돌리지 않았을 때
  ///
  /// In ko, this message translates to:
  /// **'그사이 일정이 바뀌어 되돌리지 않았어요'**
  String get walkScheduleUndoConflict;

  /// 일정 설정 화면 제목 · 일정 ⋮ · 설정 탭 바로가기
  ///
  /// In ko, this message translates to:
  /// **'일정 설정'**
  String get walkScheduleSettingsTitle;

  /// 일정 설정 — 한 주의 시작 묶음 제목
  ///
  /// In ko, this message translates to:
  /// **'한 주의 시작'**
  String get walkScheduleWeekStart;

  /// 일정 설정 — 한 주의 시작 아래 설명(걷기 주간은 그대로)
  ///
  /// In ko, this message translates to:
  /// **'일정 달력에만 적용돼요'**
  String get walkScheduleWeekStartHint;

  /// 일정 설정 — 기본 알림 묶음 제목
  ///
  /// In ko, this message translates to:
  /// **'기본 알림'**
  String get walkScheduleDefaultReminders;

  /// 일정 설정 — 기본 알림 아래 설명
  ///
  /// In ko, this message translates to:
  /// **'새 일정에 붙는 알림이에요'**
  String get walkScheduleDefaultRemindersHint;

  /// 일정 설정 — 시각 있는 일정의 기본 알림 행 · 고르기 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'시각 있는 일정'**
  String get walkScheduleTimedEvents;

  /// 일정 설정 — 종일 일정의 기본 알림 행 · 고르기 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'종일 일정'**
  String get walkScheduleAllDayEvents;

  /// 일정 설정 — 종일 일정 알림이 울리는 시각 행
  ///
  /// In ko, this message translates to:
  /// **'종일 일정 알림 시각'**
  String get walkScheduleAllDayReminderTime;

  /// 알림 없음
  ///
  /// In ko, this message translates to:
  /// **'없음'**
  String get walkScheduleReminderNone;

  /// 일정 설정 — 알림 권한 행 설명
  ///
  /// In ko, this message translates to:
  /// **'일정 알림을 보여줘요'**
  String get walkScheduleNotificationDescription;

  /// 일정 설정 — 정확한 알람 권한 행 설명
  ///
  /// In ko, this message translates to:
  /// **'일정 알림이 제시각에 와요'**
  String get walkScheduleExactAlarmDescription;

  /// 일정 설정 저장 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'설정을 저장하지 못했어요'**
  String get walkScheduleSettingsSaveFailed;

  /// 일정 ⋮ · 분류 관리 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'분류 관리'**
  String get walkScheduleCategories;

  /// 분류 관리 — 분류 만들기 행 · 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'새 분류'**
  String get walkScheduleCategoryNew;

  /// 분류 고치기 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'분류 고치기'**
  String get walkScheduleCategoryEdit;

  /// 분류 시트 — 이름 칸
  ///
  /// In ko, this message translates to:
  /// **'이름'**
  String get walkScheduleCategoryName;

  /// 분류 시트 — 색 고르기 머리
  ///
  /// In ko, this message translates to:
  /// **'색'**
  String get walkScheduleCategoryColor;

  /// 분류 색의 화면 낭독 — 8색
  ///
  /// In ko, this message translates to:
  /// **'{color, select, blue{파랑} red{빨강} green{초록} orange{주황} purple{보라} cyan{청록} pink{분홍} other{올리브}}'**
  String walkScheduleColorName(String color);

  /// 분류 시트 — 저장 버튼
  ///
  /// In ko, this message translates to:
  /// **'저장'**
  String get walkScheduleCategorySave;

  /// 분류 관리 목록 아래 안내
  ///
  /// In ko, this message translates to:
  /// **'끈 분류의 일정은 보이지 않지만 알림은 와요. 분류를 길게 누르면 고치기 · 지우기'**
  String get walkScheduleCategoryHint;

  /// 분류 지우기 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'분류를 지울까요?'**
  String get walkScheduleCategoryDeleteTitle;

  /// 분류 지우기 확인 글 — target 은 기본 분류 이름
  ///
  /// In ko, this message translates to:
  /// **'이 분류의 일정은 ‘{target}’ 분류로 옮겨요.'**
  String walkScheduleCategoryDeleteContent(String target);

  /// 분류를 지운 뒤 스낵바
  ///
  /// In ko, this message translates to:
  /// **'분류를 지웠어요'**
  String get walkScheduleCategoryDeleted;

  /// 분류 지우기 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'분류를 지우지 못했어요. 다시 시도해 주세요'**
  String get walkScheduleCategoryDeleteFailed;

  /// 분류 저장 실패 — 시트 이름 칸 아래 · 스낵바
  ///
  /// In ko, this message translates to:
  /// **'분류를 저장하지 못했어요. 다시 시도해 주세요'**
  String get walkScheduleCategorySaveFailed;

  /// 분류 관리 읽기 실패 안내
  ///
  /// In ko, this message translates to:
  /// **'분류를 불러오지 못했어요'**
  String get walkScheduleCategoriesLoadFailed;

  /// 일정 ⋮ · 일정 휴지통 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'휴지통'**
  String get walkScheduleTrash;

  /// 일정 휴지통 빈 상태
  ///
  /// In ko, this message translates to:
  /// **'휴지통이 비어 있어요'**
  String get walkScheduleTrashEmpty;

  /// 일정 휴지통 행 — 완전히 지워지기까지 남은 날
  ///
  /// In ko, this message translates to:
  /// **'{days}일 남음'**
  String walkScheduleTrashDaysLeft(int days);

  /// 일정 휴지통 행 — 30일이 다 됐을 때
  ///
  /// In ko, this message translates to:
  /// **'오늘 지워져요'**
  String get walkScheduleTrashDueToday;

  /// 일정 휴지통 목록 아래 안내
  ///
  /// In ko, this message translates to:
  /// **'일정을 누르면 되살리거나 완전히 지울 수 있어요. 30일이 지나면 저절로 지워져요.'**
  String get walkScheduleTrashHint;

  /// 일정 휴지통 행 동작 — 되살리기
  ///
  /// In ko, this message translates to:
  /// **'되살리기'**
  String get walkScheduleTrashRestore;

  /// 일정 휴지통 행 동작 · 확인 버튼 — 영구 삭제
  ///
  /// In ko, this message translates to:
  /// **'완전히 지우기'**
  String get walkScheduleTrashPurge;

  /// 일정 영구 삭제 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'완전히 지울까요?'**
  String get walkScheduleTrashPurgeTitle;

  /// 일정 영구 삭제 확인 글
  ///
  /// In ko, this message translates to:
  /// **'되돌릴 수 없어요.'**
  String get walkScheduleTrashPurgeContent;

  /// 반복 일정 영구 삭제 확인 글
  ///
  /// In ko, this message translates to:
  /// **'이 일정의 반복 전체가 지워져요. 되돌릴 수 없어요.'**
  String get walkScheduleTrashPurgeSeriesContent;

  /// 일정을 되살린 뒤 스낵바
  ///
  /// In ko, this message translates to:
  /// **'일정을 되살렸어요'**
  String get walkScheduleTrashRestored;

  /// 일정을 영구 삭제한 뒤 스낵바
  ///
  /// In ko, this message translates to:
  /// **'일정을 완전히 지웠어요'**
  String get walkScheduleTrashPurged;

  /// 일정 되살리기 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'되살리지 못했어요. 다시 시도해 주세요'**
  String get walkScheduleTrashRestoreFailed;

  /// 일정 영구 삭제 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'지우지 못했어요. 다시 시도해 주세요'**
  String get walkScheduleTrashPurgeFailed;

  /// 일정 작성 화면의 알림 더하기 행 · 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'알림 추가'**
  String get walkScheduleReminderAdd;

  /// 알림을 더 넣을 수 없을 때 알림 더하기 행의 설명
  ///
  /// In ko, this message translates to:
  /// **'{n}개까지 넣을 수 있어요'**
  String walkScheduleReminderMax(int n);

  /// 알림 하나를 빼는 버튼의 안내
  ///
  /// In ko, this message translates to:
  /// **'알림 빼기: {label}'**
  String walkScheduleReminderRemove(String label);

  /// 알림 시트의 직접 입력 행 · 직접 입력 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'직접 입력'**
  String get walkScheduleReminderCustom;

  /// 직접 입력 시트의 숫자 칸
  ///
  /// In ko, this message translates to:
  /// **'얼마나 전에'**
  String get walkScheduleReminderAmount;

  /// 직접 입력 시트의 단위
  ///
  /// In ko, this message translates to:
  /// **'분'**
  String get walkScheduleReminderUnitMinute;

  /// 직접 입력 시트의 단위
  ///
  /// In ko, this message translates to:
  /// **'시간'**
  String get walkScheduleReminderUnitHour;

  /// 직접 입력 시트의 단위
  ///
  /// In ko, this message translates to:
  /// **'일'**
  String get walkScheduleReminderUnitDay;

  /// 직접 입력이 한도를 넘었을 때
  ///
  /// In ko, this message translates to:
  /// **'{days}일 전까지 넣을 수 있어요'**
  String walkScheduleReminderTooFar(int days);

  /// 직접 입력이 있는 알림과 같을 때
  ///
  /// In ko, this message translates to:
  /// **'이미 있는 알림이에요'**
  String get walkScheduleReminderDuplicate;

  /// 직접 입력 시트의 확정 버튼
  ///
  /// In ko, this message translates to:
  /// **'추가'**
  String get walkScheduleReminderAddConfirm;

  /// 일정은 저장됐지만 알림 예약에 실패했을 때의 띠
  ///
  /// In ko, this message translates to:
  /// **'알림을 걸지 못했어요'**
  String get walkScheduleRemindersFailed;

  /// 알림 권한이 막혔을 때 일정 화면의 띠
  ///
  /// In ko, this message translates to:
  /// **'알림이 꺼져 있어 일정을 알려 드릴 수 없어요'**
  String get walkScheduleNotificationBlocked;

  /// 도구 › 일정 앱바 🔍 의 툴팁
  ///
  /// In ko, this message translates to:
  /// **'일정 검색'**
  String get walkScheduleSearch;

  /// 일정 검색 입력칸의 힌트
  ///
  /// In ko, this message translates to:
  /// **'제목 · 메모 · 장소로 찾기'**
  String get walkScheduleSearchHint;

  /// 일정 검색에서 아직 아무것도 입력하지 않았을 때 안내
  ///
  /// In ko, this message translates to:
  /// **'찾을 말을 입력해 보세요'**
  String get walkScheduleSearchPrompt;

  /// 일정 검색 결과가 없을 때 안내
  ///
  /// In ko, this message translates to:
  /// **'찾는 일정이 없어요'**
  String get walkScheduleSearchNoResults;

  /// 일정 화면 머리 아래 한 줄 — 일정이 든 숨긴 분류의 수
  ///
  /// In ko, this message translates to:
  /// **'숨긴 분류 {count}개'**
  String walkScheduleHiddenCategories(int count);

  /// 숨긴 분류 한 줄의 동작 — 분류 관리로
  ///
  /// In ko, this message translates to:
  /// **'분류 보기'**
  String get walkScheduleHiddenCategoriesShow;

  /// 일정 작성 — 분류 칸 · 분류 고르기에서 숨긴 분류 표시
  ///
  /// In ko, this message translates to:
  /// **'숨김'**
  String get walkScheduleCategoryHidden;

  /// 숨긴 분류에 저장한 뒤 스낵바
  ///
  /// In ko, this message translates to:
  /// **'숨긴 분류에 저장했어요. 일정 화면에는 보이지 않아요'**
  String get walkScheduleSavedHidden;

  /// 분류 지우기 확인 글 — 일정이 옮겨 갈 기본 분류가 숨겨져 있을 때 덧붙인다
  ///
  /// In ko, this message translates to:
  /// **'그 분류는 지금 숨겨져 있어 일정 화면에 보이지 않아요. 알림은 와요.'**
  String get walkScheduleCategoryDeleteHidden;

  /// 일정 화면의 할 일 묶음 머리(월 · 일 보기의 고른 날)
  ///
  /// In ko, this message translates to:
  /// **'할 일'**
  String get walkScheduleViewTodo;

  /// 일정 머리의 할 일 추가 버튼 툴팁 · 할 일 추가 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'할 일 추가'**
  String get walkTodoAddTitle;

  /// 월 달력 칸 · 일 보기의 남은 할 일 수 화면 낭독(일정 수 뒤에 붙는다)
  ///
  /// In ko, this message translates to:
  /// **'{count, plural, other{할 일 {count}개}}'**
  String walkScheduleDayTodos(int count);

  /// 할 일 묶음 머리: 마감이 지난 것
  ///
  /// In ko, this message translates to:
  /// **'지난 마감'**
  String get walkTodoGroupOverdue;

  /// 할 일 묶음 머리: 오늘 마감
  ///
  /// In ko, this message translates to:
  /// **'오늘'**
  String get walkTodoGroupToday;

  /// 할 일 묶음 머리: 마감이 뒤인 것
  ///
  /// In ko, this message translates to:
  /// **'앞으로'**
  String get walkTodoGroupUpcoming;

  /// 할 일 묶음 머리: 마감 없는 것
  ///
  /// In ko, this message translates to:
  /// **'날짜 없음'**
  String get walkTodoGroupSomeday;

  /// 할 일 묶음 머리: 끝낸 것(접힘)
  ///
  /// In ko, this message translates to:
  /// **'완료 {count}'**
  String walkTodoGroupDone(int count);

  /// 완료 묶음을 펼쳤을 때 버튼
  ///
  /// In ko, this message translates to:
  /// **'완료 비우기'**
  String get walkTodoClearDone;

  /// 완료 비우기 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'완료한 할 일 {count}개를 지울까요?'**
  String walkTodoClearDoneTitle(int count);

  /// 완료 비우기 확인 본문
  ///
  /// In ko, this message translates to:
  /// **'지우면 되돌릴 수 없어요.'**
  String get walkTodoClearDoneBody;

  /// 할 일 빈 상태
  ///
  /// In ko, this message translates to:
  /// **'할 일을 적어 두세요'**
  String get walkTodoEmpty;

  /// 할 일 입력창 힌트
  ///
  /// In ko, this message translates to:
  /// **'할 일을 짧게 적어 보세요'**
  String get walkTodoInputHint;

  /// 할 일 입력창 보내기 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'넣기'**
  String get walkTodoSend;

  /// 할 일 입력창: AI 정리 진행 중
  ///
  /// In ko, this message translates to:
  /// **'정리하는 중…'**
  String get walkTodoAiWorking;

  /// AI 정리 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'AI 정리를 못 해 적은 그대로 넣었어요'**
  String get walkTodoAiFailed;

  /// 할 일 삭제 스낵바
  ///
  /// In ko, this message translates to:
  /// **'할 일을 지웠어요'**
  String get walkTodoDeleted;

  /// 할 일 삭제 스낵바 동작
  ///
  /// In ko, this message translates to:
  /// **'되돌리기'**
  String get walkTodoUndo;

  /// 확인 시트에서 넣은 뒤 스낵바
  ///
  /// In ko, this message translates to:
  /// **'할 일 {count}개를 넣었어요'**
  String walkTodoAdded(int count);

  /// 할 일 저장 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'할 일을 저장하지 못했어요'**
  String get walkTodoSaveFailed;

  /// 할 일 읽기 실패
  ///
  /// In ko, this message translates to:
  /// **'할 일을 불러오지 못했어요'**
  String get walkTodoLoadFailed;

  /// 확인 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'할 일 확인'**
  String get walkTodoConfirmTitle;

  /// 확인 시트 넣기 버튼
  ///
  /// In ko, this message translates to:
  /// **'{count}개 넣기'**
  String walkTodoConfirmAdd(int count);

  /// 마감 칩: 없음
  ///
  /// In ko, this message translates to:
  /// **'마감 없음'**
  String get walkTodoDueNone;

  /// 편집 시트: 마감 지우기
  ///
  /// In ko, this message translates to:
  /// **'마감 지우기'**
  String get walkTodoDueClear;

  /// 편집 시트: 마감 행 라벨
  ///
  /// In ko, this message translates to:
  /// **'마감'**
  String get walkTodoDueLabel;

  /// 편집 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'할 일 고치기'**
  String get walkTodoEditTitle;

  /// 편집 시트: 제목 입력
  ///
  /// In ko, this message translates to:
  /// **'제목'**
  String get walkTodoTitleLabel;

  /// 편집 시트: 메모 입력
  ///
  /// In ko, this message translates to:
  /// **'메모'**
  String get walkTodoNoteLabel;

  /// 할 일 체크박스 의미(끝냄)
  ///
  /// In ko, this message translates to:
  /// **'끝냄'**
  String get walkTodoDone;

  /// 사용량 화면: 할 일 AI 정리 꼬리표
  ///
  /// In ko, this message translates to:
  /// **'할 일 정리'**
  String get walkChatUsageTodoParse;

  /// 작성 화면 안 AI로 채우기 입력 칸의 기본 안내
  ///
  /// In ko, this message translates to:
  /// **'AI로 채우기 — 짧게 적어 보세요'**
  String get walkAiFillHint;

  /// AI로 채우기 입력 칸의 보내기 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'AI로 채우기'**
  String get walkAiFillSend;

  /// AI로 채우기 입력 칸: 보내고 기다리는 동안 안내
  ///
  /// In ko, this message translates to:
  /// **'AI가 채우는 중…'**
  String get walkAiFillWorking;

  /// AI로 채우기 첫 사용 동의 제목
  ///
  /// In ko, this message translates to:
  /// **'AI로 채우기'**
  String get walkAiFillConsentTitle;

  /// AI로 채우기 동의: 수락
  ///
  /// In ko, this message translates to:
  /// **'켜기'**
  String get walkAiFillConsentAccept;

  /// AI로 채우기 동의: 거절 — 끄고 직접 입력
  ///
  /// In ko, this message translates to:
  /// **'안 함'**
  String get walkAiFillConsentDecline;

  /// 물어보기 설정: 작성 화면 안 AI로 채우기 스위치 제목
  ///
  /// In ko, this message translates to:
  /// **'AI로 채우기'**
  String get walkAiFillSettingTitle;

  /// 물어보기 설정: AI로 채우기 스위치 설명
  ///
  /// In ko, this message translates to:
  /// **'일정 같은 작성 화면에서 짧게 적으면 연결한 AI가 칸을 채워요. 저장은 직접 눌러요'**
  String get walkAiFillSettingHint;

  /// 사용량 화면: 작성 화면 안 AI로 채우기 꼬리표
  ///
  /// In ko, this message translates to:
  /// **'AI로 채우기'**
  String get walkChatUsageAiFill;

  /// 일정 작성 화면 AI로 채우기 입력 칸 안내
  ///
  /// In ko, this message translates to:
  /// **'예: 내일 저녁 7시 강남에서 저녁 약속'**
  String get walkScheduleAiFillHint;

  /// AI로 채우기 동의 — 보내는 것과 벤더
  ///
  /// In ko, this message translates to:
  /// **'채울 때 적은 글과 오늘 날짜가 {vendor}로 전송돼 작성 화면을 채워요. 저장은 직접 눌러요. 물어보기 설정에서 끌 수 있어요.'**
  String walkAiFillConsentNotice(String vendor);

  /// 답 말풍선 아래 칩: 채운 할 일 확인 시트를 연다
  ///
  /// In ko, this message translates to:
  /// **'할 일 {count}개 확인'**
  String walkChatTodoFormOpen(int count);

  /// 답 말풍선 아래 칩: 넣었다(누를 수 없음)
  ///
  /// In ko, this message translates to:
  /// **'넣음 — 할 일 {count}개'**
  String walkChatTodoFormSaved(int count);

  /// 하단 탭: 웃긴 글을 세로로 넘겨 보는 피드
  ///
  /// In ko, this message translates to:
  /// **'피드'**
  String get walkShellTabFeed;

  /// 피드 탭: 접속 주소 · 키 없이 빌드됐을 때
  ///
  /// In ko, this message translates to:
  /// **'피드 서버 설정이 없어요'**
  String get walkFunFeedNotConfigured;

  /// 피드 탭: 설정 없음 안내의 보조 설명
  ///
  /// In ko, this message translates to:
  /// **'config/feed.json 에 주소와 키를 넣고 --dart-define-from-file=config/feed.json 으로 빌드해 주세요'**
  String get walkFunFeedNotConfiguredHint;

  /// 피드 탭: 피드 서버에 닿지 못했을 때
  ///
  /// In ko, this message translates to:
  /// **'맥에서 Supabase 가 켜져 있나요?'**
  String get walkFunFeedUnreachable;

  /// 피드 탭: 서버에 닿지 못함 안내의 보조 설명
  ///
  /// In ko, this message translates to:
  /// **'피드 서버에 닿지 못했어요'**
  String get walkFunFeedUnreachableHint;

  /// 피드 탭: 서버가 오류 코드로 답했을 때
  ///
  /// In ko, this message translates to:
  /// **'피드를 불러오지 못했어요 ({status})'**
  String walkFunFeedServerError(int status);

  /// 피드 탭: 볼 글이 하나도 없을 때
  ///
  /// In ko, this message translates to:
  /// **'새 글이 없어요'**
  String get walkFunFeedEmpty;

  /// 피드 탭: 빈 상태 보조 설명
  ///
  /// In ko, this message translates to:
  /// **'새 글이 모이면 여기에 보여요'**
  String get walkFunFeedEmptyHint;

  /// 피드 탭 ⋮ 항목 · 북마크 목록 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'북마크'**
  String get walkFunFeedBookmarks;

  /// 피드 카드: 좋아요 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'좋아요'**
  String get walkFunFeedLike;

  /// 피드 카드: 북마크 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'북마크'**
  String get walkFunFeedBookmark;

  /// 피드 카드: 원문을 브라우저로 여는 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'원문 보기'**
  String get walkFunFeedOpenOriginal;

  /// 피드 카드: 베스트 댓글 묶음 머리
  ///
  /// In ko, this message translates to:
  /// **'베스트 댓글'**
  String get walkFunFeedBestComments;

  /// 피드 카드: 베스트 댓글 옆 답글 수
  ///
  /// In ko, this message translates to:
  /// **'답글 {count}'**
  String walkFunFeedReplies(int count);

  /// 피드: 좋아요 저장 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'좋아요를 저장하지 못했어요'**
  String get walkFunFeedLikeFailed;

  /// 피드: 북마크 저장 · 해제 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'북마크를 저장하지 못했어요'**
  String get walkFunFeedBookmarkFailed;

  /// 피드: 원문 링크를 열지 못했을 때 스낵바
  ///
  /// In ko, this message translates to:
  /// **'원문을 열지 못했어요'**
  String get walkFunFeedOpenFailed;

  /// 피드 카드: 이미지 오류 자리의 접근성 라벨
  ///
  /// In ko, this message translates to:
  /// **'이미지를 불러오지 못했어요'**
  String get walkFunFeedImageFailed;

  /// 북마크 목록: 빈 상태
  ///
  /// In ko, this message translates to:
  /// **'북마크한 글이 없어요'**
  String get walkFunFeedBookmarksEmpty;

  /// 북마크 목록: 읽기 실패
  ///
  /// In ko, this message translates to:
  /// **'북마크를 불러오지 못했어요'**
  String get walkFunFeedBookmarksLoadFailed;

  /// 북마크 목록: 길게 누르기 시트의 해제 동작
  ///
  /// In ko, this message translates to:
  /// **'북마크 해제'**
  String get walkFunFeedBookmarkRemove;

  /// 북마크 목록 아래 안내
  ///
  /// In ko, this message translates to:
  /// **'길게 누르면 북마크를 해제해요'**
  String get walkFunFeedBookmarksFootnote;

  /// 피드 탭: 마지막 글 다음의 끝 카드
  ///
  /// In ko, this message translates to:
  /// **'새 글을 다 봤어요'**
  String get walkFunFeedEnd;

  /// 피드 끝 카드: 보조 설명
  ///
  /// In ko, this message translates to:
  /// **'다시 불러오면 그 사이 모인 글을 보여 줘요'**
  String get walkFunFeedEndHint;

  /// 피드 끝 카드: 처음부터 다시 읽는 버튼
  ///
  /// In ko, this message translates to:
  /// **'다시 불러오기'**
  String get walkFunFeedReload;

  /// 사용량 화면: 일기 자동 기억 쓰임 줄 꼬리표
  ///
  /// In ko, this message translates to:
  /// **'일기 자동 기억'**
  String get walkChatUsageDiaryMemory;

  /// 사용량 화면: 취향 프로필 쓰임 줄 꼬리표
  ///
  /// In ko, this message translates to:
  /// **'취향 프로필'**
  String get walkChatUsageTasteProfile;

  /// 물어보기 설정 › 위키: 일기 자동 기억 스위치
  ///
  /// In ko, this message translates to:
  /// **'일기 자동 기억'**
  String get walkChatDiaryMemory;

  /// 물어보기 설정 › 위키: '내 취향' 프로필 스위치
  ///
  /// In ko, this message translates to:
  /// **'취향 프로필'**
  String get walkChatTasteProfile;

  /// 물어보기 설정 › 위키: 일기 자동 기억 · 취향 프로필 설명
  ///
  /// In ko, this message translates to:
  /// **'일기 자동 기억은 하루 한 번, 앱을 열 때(일기가 잠겨 있지 않을 때) 새로 쓰거나 고친 일기를 정리해 위키에 남겨요. 처음 켜면 최근 {days}일 일기부터 봐요. 취향 프로필은 일주일에 한 번 위키 · 일기 태그와 장소 · 알람을 끈 시각 · 피드 좋아요로 \'내 취향\' 메모를 고쳐 써요(위키 맨 위에 고정, 지우면 꺼져요). 이때 일기 글과 위키가 물어보기에 연결한 AI의 저렴한 모델로 자동으로 보내져요.'**
  String walkChatMemoryAutoNote(int days);

  /// 자동 기억(대화 · 일기 · 취향 프로필)이 위키에 쓴 뒤 조용한 스낵바 — 만들거나 고친 메모 수
  ///
  /// In ko, this message translates to:
  /// **'위키에 {count}개 기억했어요'**
  String walkChatMemorySaved(int count);

  /// 자동 기억 스낵바: 위키를 여는 동작
  ///
  /// In ko, this message translates to:
  /// **'보기'**
  String get walkChatMemoryView;

  /// 위키 화면 ⋮: 최근 대화 · 일기를 지금 위키에 정리
  ///
  /// In ko, this message translates to:
  /// **'지금 정리'**
  String get walkChatWikiMemorizeNow;

  /// 위키 화면: 지금 정리 진행 안내 띠
  ///
  /// In ko, this message translates to:
  /// **'최근 대화 · 일기에서 기억할 내용을 찾는 중…'**
  String get walkChatWikiMemorizing;

  /// 위키 화면: 지금 정리 뒤 남긴 것이 없을 때
  ///
  /// In ko, this message translates to:
  /// **'새로 기억할 내용이 없어요'**
  String get walkChatWikiMemorizeNone;

  /// 위키 화면: 지금 정리 — 키 · 동의 없음
  ///
  /// In ko, this message translates to:
  /// **'물어보기 설정에서 AI를 연결하고 보내기에 동의하면 정리할 수 있어요'**
  String get walkChatWikiMemorizeUnavailable;

  /// 위키 목록 · 메모: '내 취향' 프로필 메모 표시
  ///
  /// In ko, this message translates to:
  /// **'고정'**
  String get walkChatWikiPinnedBadge;

  /// 도구 탭 상단 탭 — 번역
  ///
  /// In ko, this message translates to:
  /// **'번역'**
  String get walkToolsTabTranslate;

  /// 비용 화면: 기능 — 사진 번역
  ///
  /// In ko, this message translates to:
  /// **'사진 번역'**
  String get walkChatCostFeatureTranslate;

  /// 번역 탭: 카메라로 찍기 버튼
  ///
  /// In ko, this message translates to:
  /// **'사진 찍기'**
  String get walkTranslateTakePhoto;

  /// 번역 탭: 앨범에서 고르기 버튼
  ///
  /// In ko, this message translates to:
  /// **'앨범에서'**
  String get walkTranslatePickPhoto;

  /// 번역 탭: 대상 언어 칩. 누르면 언어 고르기
  ///
  /// In ko, this message translates to:
  /// **'{language}로 번역'**
  String walkTranslateTarget(String language);

  /// 번역 탭: 기록이 없을 때
  ///
  /// In ko, this message translates to:
  /// **'메뉴판이나 안내문을 찍으면 번역하고 설명해 드려요'**
  String get walkTranslateEmpty;

  /// 번역 탭: 기록 섹션 머리
  ///
  /// In ko, this message translates to:
  /// **'최근 번역'**
  String get walkTranslateRecent;

  /// 번역 탭: 키 없음 안내
  ///
  /// In ko, this message translates to:
  /// **'번역하려면 물어보기에 AI 키를 연결해 주세요'**
  String get walkTranslateNoKey;

  /// 번역 탭: 키 없음 → 물어보기 설정 열기
  ///
  /// In ko, this message translates to:
  /// **'연결하러 가기'**
  String get walkTranslateOpenChatSettings;

  /// 번역 첫 사용 동의 제목
  ///
  /// In ko, this message translates to:
  /// **'사진을 보낼까요?'**
  String get walkTranslateConsentTitle;

  /// 번역 첫 사용 동의 본문
  ///
  /// In ko, this message translates to:
  /// **'번역하려면 고른 부분의 사진이 {vendor}로 보내져요. 사람 얼굴이나 카드 번호가 찍히지 않게 해 주세요.'**
  String walkTranslateConsentNotice(String vendor);

  /// 번역 동의 수락
  ///
  /// In ko, this message translates to:
  /// **'보내기'**
  String get walkTranslateConsentAccept;

  /// 번역 동의 거절
  ///
  /// In ko, this message translates to:
  /// **'취소'**
  String get walkTranslateConsentDecline;

  /// 사각형 조절 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'번역할 부분'**
  String get walkTranslateCropTitle;

  /// 사각형 조절 화면 안내
  ///
  /// In ko, this message translates to:
  /// **'모서리를 끌어 번역할 부분을 고르세요'**
  String get walkTranslateCropHint;

  /// 사각형 조절 화면: 번역 시작 버튼
  ///
  /// In ko, this message translates to:
  /// **'번역'**
  String get walkTranslateCropAction;

  /// 번역 화면 닫기 tooltip
  ///
  /// In ko, this message translates to:
  /// **'닫기'**
  String get walkTranslateClose;

  /// 번역 시작 실패 스낵바
  ///
  /// In ko, this message translates to:
  /// **'사진을 불러오지 못했어요'**
  String get walkTranslateStartFailed;

  /// 결과 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'번역'**
  String get walkTranslateResultTitle;

  /// 결과 화면: 받는 중
  ///
  /// In ko, this message translates to:
  /// **'번역하는 중…'**
  String get walkTranslateWorking;

  /// 결과 화면: 받기 멈추기
  ///
  /// In ko, this message translates to:
  /// **'멈추기'**
  String get walkTranslateStop;

  /// 결과 화면: 다시 번역
  ///
  /// In ko, this message translates to:
  /// **'다시'**
  String get walkTranslateRetry;

  /// 결과 화면 ⋮: 상위 모델로 다시
  ///
  /// In ko, this message translates to:
  /// **'더 정확하게 다시'**
  String get walkTranslateRetryAccurate;

  /// 결과 화면 ⋮: 지우기
  ///
  /// In ko, this message translates to:
  /// **'지우기'**
  String get walkTranslateDelete;

  /// 지운 뒤 스낵바
  ///
  /// In ko, this message translates to:
  /// **'번역을 지웠어요'**
  String get walkTranslateDeleted;

  /// 지우기 되돌리기
  ///
  /// In ko, this message translates to:
  /// **'되돌리기'**
  String get walkTranslateUndo;

  /// 결과 화면: 부분 완료 안내
  ///
  /// In ko, this message translates to:
  /// **'일부만 번역했어요'**
  String get walkTranslatePartial;

  /// 결과 화면: 실패
  ///
  /// In ko, this message translates to:
  /// **'번역하지 못했어요. 연결을 확인하고 다시 해 보세요'**
  String get walkTranslateFailed;

  /// 결과 화면: 글자 없음
  ///
  /// In ko, this message translates to:
  /// **'번역할 글자를 찾지 못했어요'**
  String get walkTranslateNone;

  /// 결과 화면: 이미 대상 언어
  ///
  /// In ko, this message translates to:
  /// **'이미 {language}예요'**
  String walkTranslateSame(String language);

  /// 결과 머리: 종류 — 메뉴
  ///
  /// In ko, this message translates to:
  /// **'메뉴판'**
  String get walkTranslateKindMenu;

  /// 결과 머리: 종류 — 글
  ///
  /// In ko, this message translates to:
  /// **'안내문'**
  String get walkTranslateKindText;

  /// 결과 머리: 종류 — 섞임
  ///
  /// In ko, this message translates to:
  /// **'메뉴 · 안내'**
  String get walkTranslateKindMixed;

  /// 결과 화면: 고른 항목 직원에게 보여주기
  ///
  /// In ko, this message translates to:
  /// **'보여주기 ({count})'**
  String walkTranslateShow(int count);

  /// 보여주기 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'직원에게 보여주기'**
  String get walkTranslateShowTitle;

  /// 결과 화면 아래 보조 설명
  ///
  /// In ko, this message translates to:
  /// **'항목을 누르면 골라서 직원에게 원문을 크게 보여줄 수 있어요. 길게 누르면 원문을 복사해요'**
  String get walkTranslateSelectHint;

  /// 원문 복사 스낵바
  ///
  /// In ko, this message translates to:
  /// **'원문을 복사했어요'**
  String get walkTranslateCopied;

  /// 수량 줄이기 tooltip
  ///
  /// In ko, this message translates to:
  /// **'하나 빼기'**
  String get walkTranslateLess;

  /// 수량 늘리기 tooltip
  ///
  /// In ko, this message translates to:
  /// **'하나 더'**
  String get walkTranslateMore;

  /// 번역 ⋮: 설정
  ///
  /// In ko, this message translates to:
  /// **'번역 설정'**
  String get walkTranslateSettings;

  /// 번역 설정: 대상 언어
  ///
  /// In ko, this message translates to:
  /// **'번역할 언어'**
  String get walkTranslateSettingTarget;

  /// 번역 설정: 상위 모델
  ///
  /// In ko, this message translates to:
  /// **'정확하게'**
  String get walkTranslateSettingAccurate;

  /// 번역 설정: 정확하게 설명
  ///
  /// In ko, this message translates to:
  /// **'느리고 비싸지만 손글씨 · 흐린 사진에 강해요'**
  String get walkTranslateSettingAccurateHint;

  /// 번역 설정: 읽는 법
  ///
  /// In ko, this message translates to:
  /// **'읽는 법 보이기'**
  String get walkTranslateSettingReading;

  /// 번역 설정: 작게 보내기
  ///
  /// In ko, this message translates to:
  /// **'데이터 절약'**
  String get walkTranslateSettingDataSaver;

  /// 번역 설정: 데이터 절약 설명
  ///
  /// In ko, this message translates to:
  /// **'사진을 작게 보내 빨라지지만 작은 글씨는 놓칠 수 있어요'**
  String get walkTranslateSettingDataSaverHint;

  /// 번역 설정: GPT 연결일 때 안내
  ///
  /// In ko, this message translates to:
  /// **'GPT 로 번역하는 것은 시험하지 않았어요'**
  String get walkTranslateGptUnverified;

  /// 결과 화면: 사진 크게
  ///
  /// In ko, this message translates to:
  /// **'사진 크게 보기'**
  String get walkTranslateShowPhoto;

  /// 결과 화면: 물어보기 대화로 이어 묻기
  ///
  /// In ko, this message translates to:
  /// **'이어서 묻기'**
  String get walkTranslateFollowUp;

  /// 결과 화면: 이어 묻던 물어보기 대화 열기
  ///
  /// In ko, this message translates to:
  /// **'대화 열기'**
  String get walkTranslateOpenConversation;

  /// 이어서 묻기에 붙이는 텍스트 파일 이름(확장자 제외)
  ///
  /// In ko, this message translates to:
  /// **'번역 결과'**
  String get walkTranslateFollowUpFile;

  /// 이어서 묻기 첫 화면: 번역한 사진을 한 번 붙이는 칩
  ///
  /// In ko, this message translates to:
  /// **'사진 붙이기'**
  String get walkTranslateAttachPhoto;

  /// 이어서 묻기 빠른 질문 — 메뉴
  ///
  /// In ko, this message translates to:
  /// **'안 매운 것만 골라 줘'**
  String get walkTranslateAskNotSpicy;

  /// 이어서 묻기 빠른 질문 — 메뉴
  ///
  /// In ko, this message translates to:
  /// **'고수 들어간 게 있어?'**
  String get walkTranslateAskCilantro;

  /// 이어서 묻기 빠른 질문 — 메뉴
  ///
  /// In ko, this message translates to:
  /// **'둘이 먹기 좋은 조합 추천해 줘'**
  String get walkTranslateAskCombo;

  /// 이어서 묻기 빠른 질문 — 안내문
  ///
  /// In ko, this message translates to:
  /// **'더 자세히 설명해 줘'**
  String get walkTranslateAskExplain;

  /// 물어보기: 다른 기능이 채워 연 새 대화의 첫 화면 안내
  ///
  /// In ko, this message translates to:
  /// **'붙인 내용에 대해 물어보세요'**
  String get walkChatSeedPrompt;

  /// 백업 영역 이름: 사진 번역
  ///
  /// In ko, this message translates to:
  /// **'사진 번역'**
  String get walkBackupAreaTranslate;

  /// 백업 영역 개수: 사진 번역
  ///
  /// In ko, this message translates to:
  /// **'{count, plural, other{번역 {count}개}}'**
  String walkBackupCountTranslations(int count);

  /// 도구 › 번역 앱바: 찾기 tooltip
  ///
  /// In ko, this message translates to:
  /// **'번역 찾기'**
  String get walkTranslateSearch;

  /// 번역 찾기 입력 칸 안내
  ///
  /// In ko, this message translates to:
  /// **'원문 · 번역 · 설명으로 찾기'**
  String get walkTranslateSearchHint;

  /// 번역 찾기: 결과 없음
  ///
  /// In ko, this message translates to:
  /// **'찾는 번역이 없어요'**
  String get walkTranslateSearchEmpty;

  /// 번역 기록 아래 보조 설명
  ///
  /// In ko, this message translates to:
  /// **'길게 누르면 지울 수 있어요'**
  String get walkTranslateHistoryHint;

  /// 번역 설정: 사진 용량
  ///
  /// In ko, this message translates to:
  /// **'번역 사진이 {size} 쓰고 있어요'**
  String walkTranslateStorage(String size);

  /// 번역 설정: 정확하게 · 읽는 법 · 데이터 절약 묶음 머리
  ///
  /// In ko, this message translates to:
  /// **'번역하는 방법'**
  String get walkTranslateSettingHow;

  /// 접힌 울림 설정 영역의 한 줄 요약. snooze 는 "5분", autoStop 은 "10분" 또는 "없음"
  ///
  /// In ko, this message translates to:
  /// **'볼륨 {volume}% · 스누즈 {snooze} · 자동 멈춤 {autoStop}'**
  String walkAlarmRingSummary(int volume, String snooze, String autoStop);

  /// 울림 설정 요약에서 자동 멈춤을 쓰지 않을 때
  ///
  /// In ko, this message translates to:
  /// **'없음'**
  String get walkAlarmAutoStopNone;

  /// 진행 줄: AI 모드 앱 조작 도구 라벨
  ///
  /// In ko, this message translates to:
  /// **'앱 조작 중'**
  String get walkChatToolAppAction;

  /// 셸 ✨ 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'AI 모드 켜기'**
  String get walkAiModeOpen;

  /// AI 모드 패널 머리
  ///
  /// In ko, this message translates to:
  /// **'AI 모드'**
  String get walkAiModeTitle;

  /// AI 모드 패널 닫기 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'AI 모드 닫기'**
  String get walkAiModeClose;

  /// AI 모드 패널 손잡이: 펼치기 툴팁
  ///
  /// In ko, this message translates to:
  /// **'대화 펼치기'**
  String get walkAiModeExpand;

  /// AI 모드 패널 손잡이: 접기 툴팁
  ///
  /// In ko, this message translates to:
  /// **'대화 접기'**
  String get walkAiModeCollapse;

  /// AI 모드 입력 칸 안내(처음)
  ///
  /// In ko, this message translates to:
  /// **'AI 에게 시킬 일'**
  String get walkAiModeHint;

  /// AI 모드 입력 칸 안내(답 뒤)
  ///
  /// In ko, this message translates to:
  /// **'이어서 시키기'**
  String get walkAiModeFollowUpHint;

  /// AI 모드 보내기 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'보내기'**
  String get walkAiModeSend;

  /// AI 모드 멈추기 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'멈추기'**
  String get walkAiModeStop;

  /// AI 모드: 답을 받는 중
  ///
  /// In ko, this message translates to:
  /// **'하는 중…'**
  String get walkAiModeWorking;

  /// AI 모드: 처음 보이는 예시 한 줄
  ///
  /// In ko, this message translates to:
  /// **'예: 금요일 회의 3시로 옮겨 줘 · 우유 사기 할 일 넣어 줘'**
  String get walkAiModeExamples;

  /// AI 모드: 키 없음 안내
  ///
  /// In ko, this message translates to:
  /// **'AI 모드를 쓰려면 Claude · GPT 키를 연결하세요'**
  String get walkAiModeNoKey;

  /// AI 모드: 키 연결 화면 열기 버튼
  ///
  /// In ko, this message translates to:
  /// **'연결하기'**
  String get walkAiModeConnect;

  /// AI 모드: 처음 켤 때 동의 안내
  ///
  /// In ko, this message translates to:
  /// **'AI 가 일정 · 할 일을 읽고, 시키는 대로 바로 넣고 고쳐요. 한 일은 카드로 보이고 되돌릴 수 있어요. 지우기는 확인한 뒤에만 해요. 내용은 {vendor} 로 보내져요.'**
  String walkAiModeConsent(String vendor);

  /// AI 모드: 동의 버튼
  ///
  /// In ko, this message translates to:
  /// **'켜기'**
  String get walkAiModeConsentAccept;

  /// AI 모드 결과 카드: 되돌리기 버튼
  ///
  /// In ko, this message translates to:
  /// **'되돌리기'**
  String get walkAiModeUndo;

  /// AI 모드 결과 카드: 되돌린 뒤 상태
  ///
  /// In ko, this message translates to:
  /// **'되돌림'**
  String get walkAiModeUndone;

  /// AI 모드 결과 카드: 되돌리기 실패
  ///
  /// In ko, this message translates to:
  /// **'그사이 바뀌어 되돌리지 못했어요'**
  String get walkAiModeUndoFailed;

  /// AI 모드 확인 카드: 취소 버튼
  ///
  /// In ko, this message translates to:
  /// **'취소'**
  String get walkAiModeCancel;

  /// AI 모드 확인 카드: 적용 버튼(고치기)
  ///
  /// In ko, this message translates to:
  /// **'적용'**
  String get walkAiModeApply;

  /// AI 모드 확인 카드: 지우기 버튼
  ///
  /// In ko, this message translates to:
  /// **'지우기'**
  String get walkAiModeDelete;

  /// AI 모드 확인 카드: 취소한 뒤 상태
  ///
  /// In ko, this message translates to:
  /// **'취소함'**
  String get walkAiModeDeclined;

  /// AI 모드 확인 카드: 확인했지만 실패
  ///
  /// In ko, this message translates to:
  /// **'하지 못했어요'**
  String get walkAiModeFailed;

  /// AI 모드 확인 카드: 반복 일정 여러 회차 안내
  ///
  /// In ko, this message translates to:
  /// **'반복 일정의 여러 회차가 바뀌어요'**
  String get walkAiModeSeries;

  /// AI 모드 확인 카드: 목록에 다 못 보인 수
  ///
  /// In ko, this message translates to:
  /// **'그 밖 {count}개'**
  String walkAiModeMoreTitles(int count);

  /// AI 모드 결과 카드: 기능_동사 라벨
  ///
  /// In ko, this message translates to:
  /// **'{action, select, event_created{일정 추가} event_updated{일정 고침} event_moved{일정 옮김} event_deleted{일정 지움} todo_created{할 일 추가} todo_updated{할 일 고침} todo_completed{할 일 끝냄} todo_reopened{할 일 되살림} todo_deleted{할 일 지움} alarm_created{알람 추가} alarm_updated{알람 고침} alarm_turnedOn{알람 켬} alarm_turnedOff{알람 끔} alarm_skipped{다음 알람 건너뜀} alarm_deleted{알람 지움} diary_created{일기 올림} diary_deleted{일기 휴지통으로} walk_updated{걸음 목표 바꿈} feed_turnedOn{북마크함} feed_turnedOff{북마크 뺌} settings_updated{화면 테마 바꿈} alarm_paused{알람 쉬기} alarm_resumed{알람 쉬기 끝} diary_updated{일기 고침} other{바꿈}}'**
  String walkAiModeAction(String action);

  /// AI 모드 확인 카드: 머리
  ///
  /// In ko, this message translates to:
  /// **'{action, select, event_deleted{일정 지우기} event_updated{반복 일정 고치기} event_moved{반복 일정 옮기기} todo_deleted{할 일 {count}개 지우기} alarm_deleted{알람 지우기} diary_deleted{일기 휴지통으로 보내기} diary_updated{일기 고치기} other{확인}}'**
  String walkAiModeConfirmTitle(String action, int count);

  /// AI 모드 결과 카드: 여러 개를 한 번에 넣었을 때
  ///
  /// In ko, this message translates to:
  /// **'{title} 외 {count}개'**
  String walkAiModeTitleMore(String title, int count);

  /// AI 모드: ＋ 로 열었을 때 작성 화면으로 가는 버튼
  ///
  /// In ko, this message translates to:
  /// **'직접 쓰기'**
  String get walkAiModeDirect;

  /// AI 모드: ＋ 로 열었을 때 기능별 예시 한 줄
  ///
  /// In ko, this message translates to:
  /// **'{entry, select, event{예: 내일 오후 3시 치과 · 금요일마다 저녁 7시 요가} alarm{예: 평일 7시 기상 · 30분 뒤 깨워 줘} diary{예: 오늘 한강에서 걸었는데 노을이 예뻤어} other{시킬 일을 적어 주세요}}'**
  String walkAiModeEntryExample(String entry);

  /// AI 모드: 마이크 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'말로 하기'**
  String get walkAiModeSpeak;

  /// AI 모드: 듣는 중 마이크 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'듣기 멈추기'**
  String get walkAiModeStopListening;

  /// AI 모드: 듣는 중 안내 한 줄
  ///
  /// In ko, this message translates to:
  /// **'듣는 중… 말을 멈추면 칸에 적혀요'**
  String get walkAiModeListening;

  /// AI 모드: 음성 인식을 시작하지 못했을 때
  ///
  /// In ko, this message translates to:
  /// **'음성 인식을 쓸 수 없어요 — 마이크 권한 · 폰의 음성 인식 앱을 확인해 주세요'**
  String get walkAiModeSpeechUnavailable;

  /// 사용량 화면: AI가 아는 나 배우기 꼬리표
  ///
  /// In ko, this message translates to:
  /// **'성향 배우기'**
  String get walkChatUsagePersonaLearn;

  /// 답 말풍선: 좋아요 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'좋아요'**
  String get walkChatFeedbackLike;

  /// 답 말풍선: 싫어요 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'싫어요'**
  String get walkChatFeedbackDislike;

  /// 싫어요 이유 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'어떤 점이 아쉬웠어요?'**
  String get walkChatDislikeTitle;

  /// 싫어요 이유 시트 보내기 버튼
  ///
  /// In ko, this message translates to:
  /// **'보내기'**
  String get walkChatDislikeSend;

  /// 싫어요 이유 시트: 한 줄 글 입력 안내
  ///
  /// In ko, this message translates to:
  /// **'한 줄 더 (선택)'**
  String get walkChatDislikeNoteHint;

  /// 싫어요 이유 칩
  ///
  /// In ko, this message translates to:
  /// **'너무 길어'**
  String get walkChatDislikeTooLong;

  /// 싫어요 이유 칩
  ///
  /// In ko, this message translates to:
  /// **'너무 짧아'**
  String get walkChatDislikeTooShort;

  /// 싫어요 이유 칩
  ///
  /// In ko, this message translates to:
  /// **'틀렸어'**
  String get walkChatDislikeWrong;

  /// 싫어요 이유 칩
  ///
  /// In ko, this message translates to:
  /// **'내 취향 아니야'**
  String get walkChatDislikeNotMyTaste;

  /// 싫어요 이유 칩
  ///
  /// In ko, this message translates to:
  /// **'뻔해'**
  String get walkChatDislikeGeneric;

  /// 싫어요 이유 칩
  ///
  /// In ko, this message translates to:
  /// **'말투가 별로'**
  String get walkChatDislikeTone;

  /// 싫어요 이유 칩
  ///
  /// In ko, this message translates to:
  /// **'기록을 잘못 봤어'**
  String get walkChatDislikeMisread;

  /// AI가 아는 나 화면 제목 · 설정 섹션 머리
  ///
  /// In ko, this message translates to:
  /// **'AI가 아는 나'**
  String get walkPersonaTitle;

  /// AI가 아는 나: 배우기 스위치
  ///
  /// In ko, this message translates to:
  /// **'대화에서 배우기'**
  String get walkPersonaLearn;

  /// AI가 아는 나: 스위치 아래 설명
  ///
  /// In ko, this message translates to:
  /// **'대화와 답에 남긴 👍 👎 로 배운 것이에요. 두 번 이상 확인된 것만 질문할 때 함께 보내요. 60일 동안 다시 확인되지 않으면 조금씩 약해져요.'**
  String get walkPersonaLearnNote;

  /// AI가 아는 나: 빈 상태
  ///
  /// In ko, this message translates to:
  /// **'대화하거나 답에 👍 👎 를 남기면 여기에 쌓여요.'**
  String get walkPersonaEmpty;

  /// AI가 아는 나: 저장 실패
  ///
  /// In ko, this message translates to:
  /// **'저장하지 못했어요. 다시 시도해 주세요.'**
  String get walkPersonaSaveFailed;

  /// AI가 아는 나: 항목 지움 스낵바
  ///
  /// In ko, this message translates to:
  /// **'지웠어요. 다시 배우지 않아요.'**
  String get walkPersonaDeleted;

  /// AI가 아는 나: 지움 되돌리기
  ///
  /// In ko, this message translates to:
  /// **'되돌리기'**
  String get walkPersonaUndo;

  /// AI가 아는 나: 모두 지우기 버튼
  ///
  /// In ko, this message translates to:
  /// **'모두 지우기'**
  String get walkPersonaDeleteAll;

  /// AI가 아는 나: 모두 지우기 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'배운 것을 모두 지울까요?'**
  String get walkPersonaDeleteAllTitle;

  /// AI가 아는 나: 모두 지우기 확인 본문
  ///
  /// In ko, this message translates to:
  /// **'대화와 평가는 남고, 앞으로 다시 배울 수 있어요.'**
  String get walkPersonaDeleteAllBody;

  /// AI가 아는 나: 아직 답에 안 실리는 항목 표시
  ///
  /// In ko, this message translates to:
  /// **'확인 중'**
  String get walkPersonaPending;

  /// AI가 아는 나: 분류 머리
  ///
  /// In ko, this message translates to:
  /// **'답 방식'**
  String get walkPersonaCategoryStyle;

  /// AI가 아는 나: 분류 머리
  ///
  /// In ko, this message translates to:
  /// **'취향'**
  String get walkPersonaCategoryTaste;

  /// AI가 아는 나: 분류 머리
  ///
  /// In ko, this message translates to:
  /// **'판단 기준'**
  String get walkPersonaCategoryDecision;

  /// AI가 아는 나: 분류 머리
  ///
  /// In ko, this message translates to:
  /// **'피하기'**
  String get walkPersonaCategoryAvoid;

  /// AI가 아는 나: 항목 보조 줄 — 근거 수 · 마지막 확인 날
  ///
  /// In ko, this message translates to:
  /// **'근거 {count}번 · {date}'**
  String walkPersonaTraitLine(int count, String date);

  /// 설정: AI가 아는 나 행 보조 줄 — 답에 싣는 항목 수
  ///
  /// In ko, this message translates to:
  /// **'답에 쓰는 성향 {count}개'**
  String walkPersonaSummary(int count);

  /// 사용량: 쓰임 — 글에서 가져오기
  ///
  /// In ko, this message translates to:
  /// **'글에서 가져오기'**
  String get walkChatUsagePersonaImport;

  /// AI가 아는 나: 글에서 가져오기 화면 여는 버튼
  ///
  /// In ko, this message translates to:
  /// **'글에서 가져오기'**
  String get walkPersonaImportOpen;

  /// 글에서 가져오기: 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'글에서 가져오기'**
  String get walkPersonaImportTitle;

  /// 글에서 가져오기: 입력 방식 — 링크
  ///
  /// In ko, this message translates to:
  /// **'링크'**
  String get walkPersonaImportModeLink;

  /// 글에서 가져오기: 입력 방식 — 붙여넣은 글
  ///
  /// In ko, this message translates to:
  /// **'글'**
  String get walkPersonaImportModeText;

  /// 글에서 가져오기: 링크 칸 힌트
  ///
  /// In ko, this message translates to:
  /// **'블로그나 글 주소'**
  String get walkPersonaImportLinkHint;

  /// 글에서 가져오기: 링크 안내
  ///
  /// In ko, this message translates to:
  /// **'네이버 블로그 주소를 넣으면 최근 글 15개를 읽어요. 그 밖의 주소는 그 페이지 하나를 읽어요.'**
  String get walkPersonaImportLinkNote;

  /// 글에서 가져오기: 글 칸 힌트
  ///
  /// In ko, this message translates to:
  /// **'내가 쓴 글을 붙여 넣어 주세요'**
  String get walkPersonaImportTextHint;

  /// 글에서 가져오기: 전송 안내
  ///
  /// In ko, this message translates to:
  /// **'가져온 글은 연결된 AI 로 보내 성향 후보를 뽑아요. 글은 저장하지 않고, 고른 성향만 저장해요.'**
  String get walkPersonaImportSendNote;

  /// 글에서 가져오기: 시작 버튼
  ///
  /// In ko, this message translates to:
  /// **'가져오기'**
  String get walkPersonaImportStart;

  /// 글에서 가져오기: 첫 전송 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'글을 AI 로 보낼까요?'**
  String get walkPersonaImportConsentTitle;

  /// 글에서 가져오기: 첫 전송 확인 본문
  ///
  /// In ko, this message translates to:
  /// **'내가 쓴 글만 가져와 주세요. 가져온 글은 연결된 AI 회사로 보내 성향 후보를 뽑고, 앱에는 저장하지 않아요.'**
  String get walkPersonaImportConsentBody;

  /// 글에서 가져오기: 키 · 동의 없음 안내
  ///
  /// In ko, this message translates to:
  /// **'물어보기 키와 전송 동의가 있어야 가져올 수 있어요.'**
  String get walkPersonaImportNotReady;

  /// 글에서 가져오기: 배우기 꺼짐 안내
  ///
  /// In ko, this message translates to:
  /// **'\'대화에서 배우기\'가 꺼져 있어 저장해도 답에는 쓰이지 않아요.'**
  String get walkPersonaImportLearnOff;

  /// 글에서 가져오기: 진행 — 글 받는 중
  ///
  /// In ko, this message translates to:
  /// **'글 가져오는 중'**
  String get walkPersonaImportFetching;

  /// 글에서 가져오기: 진행 — 후보 뽑는 중
  ///
  /// In ko, this message translates to:
  /// **'성향 찾는 중(글 {count}개)'**
  String walkPersonaImportAnalyzing(int count);

  /// 글에서 가져오기: 후보 머리 줄
  ///
  /// In ko, this message translates to:
  /// **'글 {count}개에서 찾았어요. 고른 것만 저장해요.'**
  String walkPersonaImportFound(int count);

  /// 글에서 가져오기: 후보 없음
  ///
  /// In ko, this message translates to:
  /// **'글에서 성향을 찾지 못했어요'**
  String get walkPersonaImportNone;

  /// 글에서 가져오기: 다시 버튼
  ///
  /// In ko, this message translates to:
  /// **'다시'**
  String get walkPersonaImportRetry;

  /// 글에서 가져오기: 이미 있는 항목 표시
  ///
  /// In ko, this message translates to:
  /// **'이미 있음'**
  String get walkPersonaImportExisting;

  /// 글에서 가져오기: 저장 버튼
  ///
  /// In ko, this message translates to:
  /// **'{count}개 저장'**
  String walkPersonaImportSave(int count);

  /// 글에서 가져오기: 빈 자리 넘침 안내
  ///
  /// In ko, this message translates to:
  /// **'자리가 없어 {count}개는 빠져요'**
  String walkPersonaImportNoRoom(int count);

  /// 글에서 가져오기: 저장 스낵바
  ///
  /// In ko, this message translates to:
  /// **'{count}개를 저장했어요'**
  String walkPersonaImportSaved(int count);

  /// 글에서 가져오기: 저장 스낵바 둘째 줄
  ///
  /// In ko, this message translates to:
  /// **'{count}개는 자리가 없어 빠졌어요'**
  String walkPersonaImportSkipped(int count);

  /// 글에서 가져오기: 오류 — 주소 형식
  ///
  /// In ko, this message translates to:
  /// **'주소를 확인해 주세요'**
  String get walkPersonaImportErrorInvalidUrl;

  /// 글에서 가져오기: 오류 — 네트워크
  ///
  /// In ko, this message translates to:
  /// **'글을 가져오지 못했어요. 네트워크를 확인하고 다시 해 주세요.'**
  String get walkPersonaImportErrorUnreachable;

  /// 글에서 가져오기: 오류 — 없음
  ///
  /// In ko, this message translates to:
  /// **'그 주소에서 글을 찾지 못했어요'**
  String get walkPersonaImportErrorNotFound;

  /// 글에서 가져오기: 오류 — 형식
  ///
  /// In ko, this message translates to:
  /// **'읽을 수 없는 형식이에요(그림 · 파일 · 너무 큼 · 글자 인코딩)'**
  String get walkPersonaImportErrorUnsupported;

  /// 글에서 가져오기: 오류 — 본문 없음
  ///
  /// In ko, this message translates to:
  /// **'읽을 글이 없어요. 공개 글인지 확인해 주세요.'**
  String get walkPersonaImportErrorEmpty;

  /// 글에서 가져오기: 오류 — 키
  ///
  /// In ko, this message translates to:
  /// **'키가 거절됐어요. 물어보기 설정에서 키를 확인해 주세요.'**
  String get walkPersonaImportErrorInvalidKey;

  /// 글에서 가져오기: 오류 — AI 실패
  ///
  /// In ko, this message translates to:
  /// **'성향을 찾지 못했어요. 잠시 뒤 다시 해 주세요.'**
  String get walkPersonaImportErrorAi;

  /// 글에서 가져오기: 오류 — 저장
  ///
  /// In ko, this message translates to:
  /// **'저장하지 못했어요'**
  String get walkPersonaImportErrorSave;

  /// 하단 탭바 가운데 ✨ 칸 라벨 — 누르면 AI 모드 입력 줄
  ///
  /// In ko, this message translates to:
  /// **'AI'**
  String get walkShellTabAi;

  /// AI 모드 머리: 물어보기 전체 화면(대화 기록 · 위키 · 작업 폴더)으로 가는 버튼 툴팁
  ///
  /// In ko, this message translates to:
  /// **'대화 기록 · 전체 화면'**
  String get walkAiModeOpenChat;

  /// 도구 상단 탭: 선물장부
  ///
  /// In ko, this message translates to:
  /// **'선물'**
  String get walkToolsTabGift;

  /// 선물 탭 안 전환: 기록
  ///
  /// In ko, this message translates to:
  /// **'기록'**
  String get walkGiftSegmentRecords;

  /// 선물 탭 안 전환: 사람
  ///
  /// In ko, this message translates to:
  /// **'사람'**
  String get walkGiftSegmentPeople;

  /// 새 기록 버튼 · 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'기록 적기'**
  String get walkGiftNewRecord;

  /// 기록 고치기 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'기록 고치기'**
  String get walkGiftEditRecord;

  /// 기록 방향: 줌
  ///
  /// In ko, this message translates to:
  /// **'줬어요'**
  String get walkGiftGiven;

  /// 기록 방향: 받음
  ///
  /// In ko, this message translates to:
  /// **'받았어요'**
  String get walkGiftReceived;

  /// 관계
  ///
  /// In ko, this message translates to:
  /// **'가족'**
  String get walkGiftRelationFamily;

  /// 관계
  ///
  /// In ko, this message translates to:
  /// **'연인'**
  String get walkGiftRelationPartner;

  /// 관계
  ///
  /// In ko, this message translates to:
  /// **'친구'**
  String get walkGiftRelationFriend;

  /// 관계
  ///
  /// In ko, this message translates to:
  /// **'직장'**
  String get walkGiftRelationWork;

  /// 관계
  ///
  /// In ko, this message translates to:
  /// **'기타'**
  String get walkGiftRelationOther;

  /// 기본 기록 유형: 물건
  ///
  /// In ko, this message translates to:
  /// **'선물'**
  String get walkGiftTypeGift;

  /// 기본 기록 유형: 결혼 · 돌잔치 등 축하하는 돈
  ///
  /// In ko, this message translates to:
  /// **'축의금'**
  String get walkGiftTypeCongratulation;

  /// 기본 기록 유형: 장례
  ///
  /// In ko, this message translates to:
  /// **'부의금'**
  String get walkGiftTypeCondolence;

  /// 기본 기록 유형: 세뱃돈 · 입학 등
  ///
  /// In ko, this message translates to:
  /// **'용돈'**
  String get walkGiftTypeAllowance;

  /// 필터: 방향 · 관계를 거르지 않음
  ///
  /// In ko, this message translates to:
  /// **'전체'**
  String get walkGiftAll;

  /// 필터: 유형을 거르지 않음
  ///
  /// In ko, this message translates to:
  /// **'모든 유형'**
  String get walkGiftAllTypes;

  /// 금액 — amount 는 자리 구분한 숫자 글
  ///
  /// In ko, this message translates to:
  /// **'{amount}원'**
  String walkGiftWon(String amount);

  /// 금액 칸 뒤 단위
  ///
  /// In ko, this message translates to:
  /// **'원'**
  String get walkGiftWonUnit;

  /// 빠른 금액 칩 — man 은 만 단위 수, amount 는 자리 구분한 원
  ///
  /// In ko, this message translates to:
  /// **'{man}만'**
  String walkGiftQuickAmount(int man, String amount);

  /// 기록 목록의 연도 머리
  ///
  /// In ko, this message translates to:
  /// **'{year}년'**
  String walkGiftYear(String year);

  /// 기록 목록: 비었음
  ///
  /// In ko, this message translates to:
  /// **'아직 기록이 없어요'**
  String get walkGiftRecordsEmpty;

  /// 기록 목록: 비었음 설명
  ///
  /// In ko, this message translates to:
  /// **'준 선물, 받은 축의금처럼 기억해 둘 것을 적어 보세요.'**
  String get walkGiftRecordsEmptyHint;

  /// 기록 목록: 필터 결과 없음
  ///
  /// In ko, this message translates to:
  /// **'맞는 기록이 없어요'**
  String get walkGiftRecordsNoMatch;

  /// 사람 상세: 기록 묶음 머리
  ///
  /// In ko, this message translates to:
  /// **'주고받은 기록'**
  String get walkGiftPersonRecords;

  /// 사람 상세: 기록 없음
  ///
  /// In ko, this message translates to:
  /// **'아직 기록이 없어요. 준 것이나 받은 것을 적어 보세요.'**
  String get walkGiftPersonRecordsEmpty;

  /// 사람 목록: 비었음
  ///
  /// In ko, this message translates to:
  /// **'아직 등록한 사람이 없어요'**
  String get walkGiftPeopleEmpty;

  /// 사람 목록: 비었음 설명
  ///
  /// In ko, this message translates to:
  /// **'선물이나 경조사비를 주고받은 사람부터 가져와 보세요.'**
  String get walkGiftPeopleEmptyHint;

  /// 사람 목록 · 고르기: 검색 결과 없음
  ///
  /// In ko, this message translates to:
  /// **'맞는 사람이 없어요'**
  String get walkGiftPeopleNoMatch;

  /// 연락처 가져오기 버튼 · 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'전화번호부에서 가져오기'**
  String get walkGiftImportContacts;

  /// 사람 직접 등록 버튼
  ///
  /// In ko, this message translates to:
  /// **'직접 등록하기'**
  String get walkGiftCreatePerson;

  /// 사람 등록 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'사람 등록'**
  String get walkGiftPersonNew;

  /// 사람 고치기 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'사람 고치기'**
  String get walkGiftPersonEdit;

  /// 사람 · 연락처 검색 칸
  ///
  /// In ko, this message translates to:
  /// **'이름 · 번호로 찾기'**
  String get walkGiftSearchPeople;

  /// 이름 칸(필수)
  ///
  /// In ko, this message translates to:
  /// **'이름'**
  String get walkGiftName;

  /// 돈 기록의 이름 칸
  ///
  /// In ko, this message translates to:
  /// **'이름 (선택)'**
  String get walkGiftNameOptional;

  /// 선물 이름 칸 힌트
  ///
  /// In ko, this message translates to:
  /// **'예: 핸드드립 세트'**
  String get walkGiftTitleHint;

  /// 전화번호 칸
  ///
  /// In ko, this message translates to:
  /// **'전화번호 (선택)'**
  String get walkGiftPhone;

  /// 관계 고르기 머리
  ///
  /// In ko, this message translates to:
  /// **'관계'**
  String get walkGiftRelation;

  /// 메모 칸
  ///
  /// In ko, this message translates to:
  /// **'메모 (선택)'**
  String get walkGiftMemo;

  /// 금액 칸(돈 유형, 필수)
  ///
  /// In ko, this message translates to:
  /// **'금액'**
  String get walkGiftAmount;

  /// 금액 칸(물건 유형)
  ///
  /// In ko, this message translates to:
  /// **'금액 (선택)'**
  String get walkGiftAmountOptional;

  /// 계기 칸
  ///
  /// In ko, this message translates to:
  /// **'계기 (선택)'**
  String get walkGiftReason;

  /// 계기 칸 힌트
  ///
  /// In ko, this message translates to:
  /// **'예: 결혼식, 생일, 집들이'**
  String get walkGiftReasonHint;

  /// 사람 편집: 번호가 겹침
  ///
  /// In ko, this message translates to:
  /// **'이미 등록된 번호예요 · {name}'**
  String walkGiftPhoneTaken(String name);

  /// 사람 편집: 번호가 겹친 사람으로 가기
  ///
  /// In ko, this message translates to:
  /// **'{name} 보기'**
  String walkGiftOpenPerson(String name);

  /// 사람 상세: 없는 사람
  ///
  /// In ko, this message translates to:
  /// **'지워진 사람이에요'**
  String get walkGiftPersonGone;

  /// 더보기: 고치기
  ///
  /// In ko, this message translates to:
  /// **'고치기'**
  String get walkGiftEdit;

  /// 더보기 · 확인: 지우기
  ///
  /// In ko, this message translates to:
  /// **'지우기'**
  String get walkGiftDelete;

  /// 지우기 확인 본문
  ///
  /// In ko, this message translates to:
  /// **'되돌릴 수 없어요.'**
  String get walkGiftIrreversible;

  /// 사람 지우기 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'{name} 님을 지울까요?'**
  String walkGiftPersonDeleteTitle(String name);

  /// 사람 지우기 확인 본문 — count 는 함께 지워질 기록 수
  ///
  /// In ko, this message translates to:
  /// **'주고받은 기록 {count}개도 함께 지워져요. 되돌릴 수 없어요.'**
  String walkGiftPersonDeleteBody(int count);

  /// 기록 지우기 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'기록을 지울까요?'**
  String get walkGiftRecordDeleteTitle;

  /// 기록 편집: 사람을 아직 안 고름
  ///
  /// In ko, this message translates to:
  /// **'사람 고르기'**
  String get walkGiftPickPerson;

  /// 기록 고치기 · 선물했어요: 사람 행 설명
  ///
  /// In ko, this message translates to:
  /// **'사람은 바꿀 수 없어요'**
  String get walkGiftPersonFixed;

  /// 기록 편집: 유형 머리
  ///
  /// In ko, this message translates to:
  /// **'유형'**
  String get walkGiftType;

  /// 새 유형 칩 · 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'새 유형'**
  String get walkGiftNewType;

  /// 기록 편집: 이어 적기 버튼
  ///
  /// In ko, this message translates to:
  /// **'저장하고 계속 추가'**
  String get walkGiftSaveAndAdd;

  /// 이어 적기: 사람 고르기 시트의 안내
  ///
  /// In ko, this message translates to:
  /// **'{name} 님을 적었어요 · 이번에 {count}건'**
  String walkGiftSavedNotice(String name, int count);

  /// 사람 고르기 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'누구와 주고받았나요?'**
  String get walkGiftPickerTitle;

  /// 새 유형 시트 설명
  ///
  /// In ko, this message translates to:
  /// **'물건인지 돈인지는 만든 뒤 바꿀 수 없어요.'**
  String get walkGiftTypeSheetHint;

  /// 새 유형 이름 칸
  ///
  /// In ko, this message translates to:
  /// **'유형 이름'**
  String get walkGiftTypeName;

  /// 새 유형 이름 힌트
  ///
  /// In ko, this message translates to:
  /// **'예: 돌반지, 병문안'**
  String get walkGiftTypeNameHint;

  /// 새 유형 시트 버튼
  ///
  /// In ko, this message translates to:
  /// **'만들기'**
  String get walkGiftCreate;

  /// 유형의 성격: 물건
  ///
  /// In ko, this message translates to:
  /// **'물건'**
  String get walkGiftThing;

  /// 유형의 성격 설명: 물건
  ///
  /// In ko, this message translates to:
  /// **'이름을 꼭 적고 금액은 선택이에요'**
  String get walkGiftThingHint;

  /// 유형의 성격: 돈
  ///
  /// In ko, this message translates to:
  /// **'돈'**
  String get walkGiftCash;

  /// 유형의 성격 설명: 돈
  ///
  /// In ko, this message translates to:
  /// **'금액을 꼭 적고 이름은 선택이에요'**
  String get walkGiftCashHint;

  /// 연락처 가져오기 결과
  ///
  /// In ko, this message translates to:
  /// **'{count}명을 가져왔어요'**
  String walkGiftImported(int count);

  /// 연락처 가져오기 결과 — 건너뛴 사람 있음
  ///
  /// In ko, this message translates to:
  /// **'{count}명을 가져왔어요. {skipped}명은 이미 있거나 번호가 겹쳐 건너뛰었어요'**
  String walkGiftImportedSkipped(int count, int skipped);

  /// 연락처 없음
  ///
  /// In ko, this message translates to:
  /// **'전화번호부가 비어 있어요'**
  String get walkGiftContactsEmpty;

  /// 연락처 검색 결과 없음
  ///
  /// In ko, this message translates to:
  /// **'맞는 연락처가 없어요'**
  String get walkGiftContactsNoMatch;

  /// 연락처 권한 없음
  ///
  /// In ko, this message translates to:
  /// **'연락처를 볼 수 없어요'**
  String get walkGiftContactsDenied;

  /// 연락처 권한 없음 설명
  ///
  /// In ko, this message translates to:
  /// **'고른 사람의 이름과 번호만 이 폰에 저장해요.'**
  String get walkGiftContactsDeniedHint;

  /// 연락처 영구 거부 버튼
  ///
  /// In ko, this message translates to:
  /// **'설정에서 허용하기'**
  String get walkGiftAllowInSettings;

  /// 연락처 거부 버튼
  ///
  /// In ko, this message translates to:
  /// **'다시 허용하기'**
  String get walkGiftAllowAgain;

  /// 가져오기 버튼 — 아직 안 고름
  ///
  /// In ko, this message translates to:
  /// **'가져올 사람을 골라 주세요'**
  String get walkGiftImportPick;

  /// 가져오기 버튼
  ///
  /// In ko, this message translates to:
  /// **'{count}명 가져오기'**
  String walkGiftImportCount(int count);

  /// 연락처 행: 번호 없음
  ///
  /// In ko, this message translates to:
  /// **'번호 없음'**
  String get walkGiftNoPhone;

  /// 연락처 행: 이미 등록
  ///
  /// In ko, this message translates to:
  /// **'등록됨'**
  String get walkGiftRegistered;

  /// 사람 상세: 아이디어 묶음 머리
  ///
  /// In ko, this message translates to:
  /// **'아이디어'**
  String get walkGiftIdeas;

  /// 사람 상세: 아이디어 없음
  ///
  /// In ko, this message translates to:
  /// **'떠오른 선물을 적어 두면 줄 때 바로 기록이 돼요.'**
  String get walkGiftIdeasEmpty;

  /// 아이디어 추가 버튼 툴팁 · 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'아이디어 추가'**
  String get walkGiftIdeaAdd;

  /// 아이디어 고치기 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'아이디어 고치기'**
  String get walkGiftIdeaEdit;

  /// 아이디어 행: 기록으로 바꾸는 버튼
  ///
  /// In ko, this message translates to:
  /// **'선물했어요'**
  String get walkGiftIdeaGave;

  /// 사람 상세: 취향 묶음 머리
  ///
  /// In ko, this message translates to:
  /// **'취향'**
  String get walkGiftTastes;

  /// 사람 상세: 취향 없음
  ///
  /// In ko, this message translates to:
  /// **'좋아하는 것, 싫어하는 것, 사이즈를 한 줄씩 적어 두세요.'**
  String get walkGiftTastesEmpty;

  /// 취향 추가 버튼 툴팁 · 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'취향 추가'**
  String get walkGiftTasteAdd;

  /// 취향 고치기 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'취향 고치기'**
  String get walkGiftTasteEdit;

  /// 취향 종류
  ///
  /// In ko, this message translates to:
  /// **'좋아함'**
  String get walkGiftNoteLike;

  /// 취향 종류
  ///
  /// In ko, this message translates to:
  /// **'싫어함'**
  String get walkGiftNoteDislike;

  /// 취향 종류
  ///
  /// In ko, this message translates to:
  /// **'사이즈'**
  String get walkGiftNoteSize;

  /// 메모 칸
  ///
  /// In ko, this message translates to:
  /// **'한 줄 메모'**
  String get walkGiftNoteBody;

  /// 메모 칸 힌트: 좋아함
  ///
  /// In ko, this message translates to:
  /// **'예: 산미 있는 원두'**
  String get walkGiftNoteLikeHint;

  /// 메모 칸 힌트: 싫어함
  ///
  /// In ko, this message translates to:
  /// **'예: 향이 센 것'**
  String get walkGiftNoteDislikeHint;

  /// 메모 칸 힌트: 사이즈
  ///
  /// In ko, this message translates to:
  /// **'예: 신발 240'**
  String get walkGiftNoteSizeHint;

  /// 메모 지우기 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'메모를 지울까요?'**
  String get walkGiftNoteDeleteTitle;

  /// 백업 영역 이름: 선물장부
  ///
  /// In ko, this message translates to:
  /// **'선물'**
  String get walkBackupAreaGift;

  /// 백업 영역 개수: 선물장부
  ///
  /// In ko, this message translates to:
  /// **'사람 {people}명 · 기록 {records}개'**
  String walkBackupCountGift(int people, int records);

  /// 주고받기 첫 화면: 안의 탭
  ///
  /// In ko, this message translates to:
  /// **'행사'**
  String get walkGiveSegmentEvents;

  /// 주고받기 첫 화면: 안의 탭
  ///
  /// In ko, this message translates to:
  /// **'사람'**
  String get walkGiveSegmentPeople;

  /// 주고받기 첫 화면: 안의 탭
  ///
  /// In ko, this message translates to:
  /// **'유형'**
  String get walkGiveSegmentTypes;

  /// 맨 위 합계: 준 것 전부
  ///
  /// In ko, this message translates to:
  /// **'나간 것 {value}'**
  String walkGiveTotalOut(String value);

  /// 맨 위 합계: 받은 것 전부
  ///
  /// In ko, this message translates to:
  /// **'들어온 것 {value}'**
  String walkGiveTotalIn(String value);

  /// 행사 · 유형 행: 준 것
  ///
  /// In ko, this message translates to:
  /// **'나감 {value}'**
  String walkGiveOut(String value);

  /// 행사 · 유형 행: 받은 것
  ///
  /// In ko, this message translates to:
  /// **'들어옴 {value}'**
  String walkGiveIn(String value);

  /// 사람 행: 내가 준 것
  ///
  /// In ko, this message translates to:
  /// **'준 것 {value}'**
  String walkGiveGiven(String value);

  /// 사람 행: 내가 받은 것
  ///
  /// In ko, this message translates to:
  /// **'받은 것 {value}'**
  String walkGiveReceived(String value);

  /// 행사 행: 주고받은 사람 수
  ///
  /// In ko, this message translates to:
  /// **'{count}명'**
  String walkGivePeopleCount(int count);

  /// 주고받기: 아직 아무것도 없을 때
  ///
  /// In ko, this message translates to:
  /// **'주고받은 것을 적어 보세요'**
  String get walkGiveEmpty;

  /// 유형의 행사 목록이 비었을 때
  ///
  /// In ko, this message translates to:
  /// **'아직 행사가 없어요'**
  String get walkGiveTypeEventsEmpty;

  /// 유형 목록 아래 안내
  ///
  /// In ko, this message translates to:
  /// **'직접 만든 유형은 길게 눌러 이름을 바꾸거나 지워요'**
  String get walkGiveTypeActionsHint;

  /// 유형 행 동작 · 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'이름 바꾸기'**
  String get walkGiveTypeRename;

  /// 유형 지우기 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'{name} 유형을 지울까요?'**
  String walkGiveTypeDeleteTitle(String name);

  /// 사람 비교 표의 왼쪽 칸 머리
  ///
  /// In ko, this message translates to:
  /// **'내가 준 것'**
  String get walkGiveColumnGiven;

  /// 사람 비교 표의 오른쪽 칸 머리
  ///
  /// In ko, this message translates to:
  /// **'내가 받은 것'**
  String get walkGiveColumnReceived;

  /// 행사 상세: 받은 기록 아래, 같은 유형으로 내가 준 것
  ///
  /// In ko, this message translates to:
  /// **'내가 준 것({type}) {value}'**
  String walkGiveCounterGiven(String type, String value);

  /// 행사 상세: 준 기록 아래, 같은 유형으로 내가 받은 것
  ///
  /// In ko, this message translates to:
  /// **'내가 받은 것({type}) {value}'**
  String walkGiveCounterReceived(String type, String value);

  /// 행사 상세 · 사람 비교 아래 안내
  ///
  /// In ko, this message translates to:
  /// **'기록을 누르면 고칠 수 있어요'**
  String get walkGiveEntryHint;

  /// 행사 상세: 이 행사에 기록 더하기
  ///
  /// In ko, this message translates to:
  /// **'사람 추가'**
  String get walkGiveAddPerson;

  /// 행사 상세: 기록이 없을 때
  ///
  /// In ko, this message translates to:
  /// **'아직 적은 사람이 없어요'**
  String get walkGiveEventEmpty;

  /// 사람 비교: 기록이 없을 때
  ///
  /// In ko, this message translates to:
  /// **'아직 주고받은 것이 없어요'**
  String get walkGivePersonEmpty;

  /// 행사 만들기 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'행사 만들기'**
  String get walkGiveEventNew;

  /// 행사 고치기 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'행사 고치기'**
  String get walkGiveEventEdit;

  /// 행사 지우기 확인 제목
  ///
  /// In ko, this message translates to:
  /// **'{name} 행사를 지울까요?'**
  String walkGiveEventDeleteTitle(String name);

  /// 행사 지우기 확인 내용
  ///
  /// In ko, this message translates to:
  /// **'기록 {count}개도 함께 지워져요. 되돌릴 수 없어요.'**
  String walkGiveEventDeleteBody(int count);

  /// 행사 폼: 주인 고르기 머리
  ///
  /// In ko, this message translates to:
  /// **'누구의 행사'**
  String get walkGiveOwner;

  /// 행사 폼: 주인이 나
  ///
  /// In ko, this message translates to:
  /// **'내 행사'**
  String get walkGiveOwnerMe;

  /// 행사 폼: 주인이 다른 사람
  ///
  /// In ko, this message translates to:
  /// **'다른 사람 행사'**
  String get walkGiveOwnerPerson;

  /// 행사 폼에서 연 사람 고르기 시트 제목
  ///
  /// In ko, this message translates to:
  /// **'누구의 행사인가요?'**
  String get walkGiveOwnerPick;

  /// 행사 폼: 주인을 고르지 않고 저장했을 때
  ///
  /// In ko, this message translates to:
  /// **'누구의 행사인지 골라 주세요'**
  String get walkGiveOwnerRequired;

  /// 행사 폼: 이름을 비웠을 때 보일 자동 이름
  ///
  /// In ko, this message translates to:
  /// **'비워 두면 이렇게 보여요 · {name}'**
  String walkGiveAutoTitleHint(String name);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
