# 진행 현황 — 모닥

> [모닥 허브](README.md) · [기획서](overview.md) · [전체 진행 현황](../../../docs/status.md)

**모닥 앱 진행 현황의 단일 기준은 이 문서다.** 다른 문서에는 진행 상태를 적지 않는다.

## 단계 요약

| 단계 | 범위 | 상태 |
|------|------|------|
| 0 | 기획 · 브랜드 · 허브 | **완료** 2026-11-22 |
| 1 | 기능 바닥 — 마이그레이션 · RLS 스크립트 · 앱 뼈대 · 도메인 · 데이터 계층(화면 없음) | **완료** 2026-11-22 |
| 2 | 화면 — 스플래시 · 로그인 · 찾기 · 모닥 상세 · 채팅 · 불 지피기 · 내 정보 · 테마 | **화면 완성** 2026-11-22 · 실기기 확인 전 |
| 3 | 완성 — 대표사진 · 프로필 사진 업로드 · 남은 것 정리 · 한국어만 · 앱 이름 · 아이콘 · 스플래시 · QA 네트워크 | **QA 빌드 준비** 2026-11-22 · 실기기 확인 전 |

## 0 — 기획 (완료, 2026-11-22)

대화로 정한 것: 소개팅 대신 취미 모임, 동호회형 + 모닥 안 번개, Flutter + Supabase(같은 프로젝트),
사진은 프로필 · 대표사진만, 이름 모닥 · 로고 B 4인 변형 · 스플래시(불 → 사람이 하나씩) · 라이트/다크 팔레트.
[기획서](overview.md) · [브랜드](brand.md) · feature 계획 M1~M5.

## 1 — 기능 바닥 (완료, 2026-11-22)

- [x] 마이그레이션 `20261122014618_modak_core` · [schema.md §19](../../trader/docs/schema.md) · `supabase/tests/modak_rls_check.py` —
      로컬 `supabase db reset` 뒤 **151/151**, 회귀 없음(walk_posts 67 · chat 84 · guest_read 6 · account_summary 3)
- [x] 앱 뼈대(`apps/modak`, workspace 등록) · Supabase 초기화(실패 시 "연결할 수 없어요 · 다시 시도") · DI · 브랜드 색 테마
- [x] 도메인(엔티티 · 저장소 인터페이스 · 입력 정책 5종 · UseCase 파사드) · 데이터(Supabase 저장소 6 · gateway · 오류 변환 · 커서 · 채팅 실시간)
- [x] `core` `FailureCode` 모닥 코드 29개 + `l10n` ko · en · ja 문구(en · ja 는 3단계 검토)
- [x] `flutter analyze` 0(모닥 · 다른 앱 넷 · core · l10n · design_system) · `flutter test` 모닥 141 · core 69 · l10n 12 · 트레이더 컨벤션 5
- [ ] 남은 것: gateway(실제 쿼리) 통합 테스트 · DI 조립 테스트 · 대표사진 업로드(2단계 화면과 함께)

## 2 — 화면 (화면 완성, 2026-11-22)

- [x] [디자인 · 화면 조립](design.md) — 화면 지도 · 인증 게이트 · 화면별 상태
- [x] 바닥: go_router 탭 3개(내 모닥 · 찾기 · 나) · 인증 게이트(`AuthGate`) · `SessionCubit` · 스플래시 애니메이션(첫 2.5초 · 이후 1초 · 애니메이션 줄이기) ·
      로그인 · 가입(14세 확인) · 시작하기/프로필 고치기 · 나 · 차단한 사람 · 신고 시트
- [x] 모닥: 내 모닥(다가오는 불 5개) · 찾기(관심사 칩 · 이름 · 동네 · 커서) · 상세(곁에 앉기 · 자리 뜨기 · 모닥 끄기) · 만들기/고치기 · 멤버(내보내기 · 신고 · 차단) · 사람
- [x] 채팅(실시간 · 이전 대화 · 지우기 · 신고 · 차단 · 다시 들어올 때 맞추기) · 불 지피기 · 불 상세(참여 · 취소 · 불 끄기). `EventRepository.fetch(id)` 추가
- [x] 독립 리뷰 반영: 불 줄 · 날짜 표시 하나로, 다시 보일 때 새로 읽기(`PathSignals`), 계정 바뀌면 내 모닥 초기화, 낡은 응답 버리기, 차단 확인 · 결과 스낵바 공용화
- [x] `flutter analyze` 0 · `flutter test` 모닥 **312** · 컨벤션(모닥 3 · 트레이더 5)
- [x] 남은 것은 3단계에서 정리(에뮬레이터 두 계정 시나리오만 남음)

## 3 — 완성 (QA 빌드 준비, 2026-11-22)

- [x] 대표사진(모닥지기, 만들기 · 고치기): 앨범에서 골라(core `ImagePickerService`) 짧은 변 1080px · 290KB 안으로 줄인다
      (`GalleryImagePicker`, Android WebP · 그 밖 JPEG, 넘으면 품질 → 크기 순으로 낮춘다). `modak-group-covers/{group_id}/{시각-임의}.{ext}` 에 올리고
      `modak_update_group` 의 `p_cover_path` 로 붙인다. 만들기는 만들기 → 올리기 → 고치기(사진만 실패하면 모닥은 남기고 경고),
      고치기는 올리기 → 고치기 → 이전 파일 지우기(실패하면 새 파일 지우기). 지우기 지원. `GroupRepository.uploadCover · removeCover` ·
      `SaveGroupScenario` · `CoverChange`(keep · remove · replace) · `CreatedGroup`
- [x] 프로필 사진(시작하기 · 프로필 고치기): 공용 `avatars` 버킷 `{uid}/{시각-임의}.{ext}` + `profiles.avatar_url`(트레이더와 같은 버킷 · 정책 · 보상 처리).
      고르면 바로 저장(저장 버튼과 따로), 지우기 지원. `ProfileRepository.uploadAvatar · setAvatar · removeAvatar` · `ChangeAvatarScenario` · `AuthUseCase.changeAvatar`
- [x] 채팅 상단 바에 모닥 이름(`ChatState.groupName`, 읽기 전 · 실패면 "채팅")
- [x] 멤버 목록 · 찾기도 다시 보일 때 목록을 둔 채 새로 읽기(`PathSignals` + `refresh()`, 실패하면 그대로)
- [x] 꺼진 불이어도 시작 전이고 참여 중이면 "참여 취소"(서버 `modak_leave_event` 가 허용)
- [x] 손님이 위로 올린 로그인 뒤 `from` 으로: 탭(내 모닥 · 나)은 `go`, 그 밖(모닥 만들기 · 불 상세 …)은 로그인을 닫고 `push`,
      아래 화면이 곧 `from`(모닥 상세에서 곁에 앉기)이면 닫기만
- [x] 한국어만: `supportedLocales` · `locale` 을 ko 하나로([디자인 결정 기록](design.md)). l10n 의 en · ja 실패 문구는 패키지에 그대로 둔다. 쓰지 않는 `intl` 의존성 제거
- [x] core `FailureCode.groupCoverUploadFailed` · `imagePrepareFailed` + l10n ko · en · ja
- [x] 앱 이름 "모닥"(Android 라벨 · iOS 표시 이름), 런처 아이콘(레거시 + 적응형 앞 겹 · 남색 뒤 겹), iOS 앱 아이콘,
      네이티브 스플래시(밤 배경 `#141A2A` + 불꽃 첫 프레임, Android 11 이하 `launch_background` · 12+ `values-v31`, iOS 실행 화면).
      SVG 도구가 없어 `tool/render_brand_assets.py`(PIL)가 [아이콘](brand/icon.svg) · [첫 프레임](brand/splash-first-frame.svg) 도형을 다시 그린다
- [x] QA 네트워크: 메인 매니페스트에 `INTERNET`, `network_security_config` 의 `base-config` 평문 허용(임의 LAN IP — 토이 프로젝트 QA 결정),
      release 는 템플릿 그대로 debug 서명(`flutter build apk --release` 가 된다)
- [x] `flutter analyze` 0 · `flutter test` 모닥 **359** · core 69 · l10n 12 · 컨벤션(모닥 3 · 트레이더 5) · `flutter build apk --debug` 성공
- [x] 에뮬레이터 스모크(2026-11-22, 로컬 Supabase · 한 에뮬레이터에서 계정 바꿔 가며 + 실시간은 REST 로 보낸 메시지로 확인):
      가입 · 시작하기 · 모닥 만들기(대표사진) · 채팅 · 불 지피기 · 곁에 앉기 · 참여 · 신고 · 차단/풀기 · 자리 뜨기 · 내보내기 통과.
      고친 것: Scaffold body 에 바로 둔 `AppPlaceholder` 가 왼쪽 위에 붙음(`Center`), `AppConfirmDialog` · 날짜/시간 고르기 버튼이 세로로 쌓임(compact · 고르기 테마). `flutter test` 모닥 **361**
- [ ] 남은 것: 모닥 끄기 때 대표사진 파일 지우기(지금은 남는다) ·
      iOS 에서 프로필 사진은 JPEG 라 `avatars`(webp 만) 가 거부한다(트레이더와 같은 한계, v1 은 Android QA) · gateway 통합 테스트

## QA 빌드

```bash
cd apps/modak
flutter build apk --release                                   # 에뮬레이터: 10.0.2.2:54321
flutter build apk --release --dart-define=SUPABASE_URL=http://<Mac LAN IP>:54321   # 실기기
```

로컬 Supabase 가 떠 있어야 한다(`supabase start`). 아이콘 · 스플래시 PNG 를 다시 만들려면 `python3 apps/modak/tool/render_brand_assets.py`.

2026-11-22 빌드: `apps/modak/build/qa/modak-emulator.apk`(에뮬레이터) · `modak-phone-172.30.1.10.apk`(같은 와이파이 실기기, Mac 주소가 바뀌면 다시 빌드). 에뮬레이터에서 release APK 실행 확인. 로컬 DB 에 스모크용 계정 `modaka@test.com`(alice, 모닥 Book Club 모닥지기) · `modakb@test.com`(bob, 내보내진 상태), 비밀번호는 둘 다 `password123`(로컬 전용 테스트 값).

## 다음

실기기 QA APK 로 두 기기 동시 시나리오(실시간 채팅을 앱끼리)를 확인한다.
