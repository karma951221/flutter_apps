# M1 auth · 내 정보 — 계획

> [모닥 허브](../../README.md) · [기획서 §3](../../overview.md#3-v1-범위) · [트레이더 스키마](../../../../trader/docs/schema.md)

> 상태: 착수 2026-11-22(1단계 — 기능만, 화면은 2단계) · 진행 상태의 단일 기준은 [진행 현황](../../status.md)

## 결정

| # | 결정 | 근거 |
|---|---|---|
| 1 | 트레이더 · pawlog 와 같은 계정(`auth.users` · `profiles`). 닉네임 규칙(2~20자 · 대소문자 무시 유일)도 그대로, 가입 시 `raw_user_meta_data.nickname` 으로 `handle_new_user()` 가 profiles 를 만든다 | pawlog 결정 1 |
| 2 | 로그인 · 가입은 모닥 앱 안에 직접(`feature_auth` 안 씀) | `feature_auth` 화면이 트레이더 경로를 부른다 |
| 3 | 모닥 전용 정보는 `modak_profiles`(1:1): `bio`(≤150) · `region`(≤30, "서울 마포구" 같은 글자) · `interests`(관심사 slug 배열, 0~10개) · `age_confirmed_at` | 공용 `profiles` 를 앱별 열로 넓히지 않는다 |
| 4 | **만 14세 이상 확인 없이는 모닥 쓰기 RPC 가 거부**한다(`modak_require_ready()` — `modak_profiles` 행과 `age_confirmed_at` 이 있어야 함). 가입 직후 앱이 `modak_upsert_profile(age_confirmed => true, …)` 를 부른다 | 다른 앱으로 가입한 계정도 모닥에 처음 오면 확인을 거친다 |
| 5 | 관심사 목록은 `modak_interests`(slug · label · sort, seed). 앱은 label 을 서버에서 읽는다(v1 은 한국어 label, 다국어는 3단계에 앱 쪽 매핑) | |

## 스키마 · RPC

```sql
modak_interests(slug text pk check (slug ~ '^[a-z][a-z0-9_]{1,29}$'), label text not null, sort int not null)
  -- seed 16개: running 러닝, hiking 등산, workout 운동, boardgame 보드게임, reading 독서, movie 영화,
  -- music 음악, cooking 요리, photo 사진, travel 여행, game 게임, craft 공예, pet 반려동물,
  -- language 언어교환, study 스터디, cafe 카페·맛집
modak_profiles(user_id uuid pk references profiles on delete cascade, bio text, region text,
  interests text[] not null default '{}', age_confirmed_at timestamptz, created_at, updated_at)
```

- RLS: `modak_interests` select anon · authenticated. `modak_profiles` select authenticated(로그인한 사람끼리 소개 · 동네 · 관심사는 보인다), 쓰기 정책 없음(RPC 만)
- `modak_upsert_profile(p_bio text, p_region text, p_interests text[], p_age_confirmed boolean) returns void` — definer. 관심사 slug 가 모두 `modak_interests` 에 있어야 한다(아니면 `22023 invalid_interest`). `p_age_confirmed` 가 true 면 `age_confirmed_at = coalesce(기존, now())`, false 는 기존 값을 지우지 않는다
- `modak_require_ready()` — 내부 헬퍼. 로그인 안 했으면 `42501`, 프로필 · 14세 확인이 없으면 `P0001 'profile_required'`

## 도메인 (Dart)

- `ModakProfile { userId, nickname, avatarUrl?, bio?, region?, interests: List<String>, ageConfirmed: bool }`
- `Interest { slug, label }`
- `AuthRepository`: `currentUserId`, `authStateChanges()`, `signIn(email, password)`, `signUp(email, password, nickname)`, `signOut()`
- `ProfileRepository`: `fetchMine()` → `ModakProfile?`(modak_profiles 가 없으면 `ageConfirmed=false`), `fetch(userId)`, `save({bio, region, interests, ageConfirmed})`, `interests()`
- 실패는 `core` 의 `Failure` 계열로 변환: 닉네임 중복(`23505` + profiles nickname) → `NicknameTaken`, 로그인 실패 → `InvalidCredentials`, `profile_required` → `ProfileRequired`

## 3단계 — 프로필 사진 (2026-11-22)

- 공용 `avatars` 버킷(공개, 5MB, `image/webp` 만, 첫 폴더 = 내 id)과 `profiles.avatar_url` 을 트레이더와 같은 규칙으로 쓴다
- `ProfileRepository.uploadAvatar(image)` → 공개 URL(`{uid}/{시각-임의}.{ext}`), `setAvatar(url?)`(`profiles` 내 행 update), `removeAvatar(url)`(우리 버킷 URL 만, best-effort)
- `AuthUseCase.changeAvatar({currentUrl, image?})` → `ChangeAvatarScenario`: 올리기 → 저장 → 이전 파일 지우기(저장 실패면 새 파일 지우기). image 가 없으면 지우기. 올리기 실패는 `avatarUploadFailed`
- 줄이기: 짧은 변 512px · 200KB. 화면은 시작하기 · 프로필 고치기 맨 위, 고르는 즉시 저장. 나 탭은 고치기에서 돌아오면 세션을 다시 읽는다
- 한계: iOS 는 JPEG 로 줄여 `avatars`(webp 만)가 거부한다 — 트레이더와 같은 한계, v1 QA 는 Android

## 완료 조건(1단계)

- [ ] 마이그레이션 · schema.md §19 · RLS 스크립트에 프로필 경계(남의 modak_profiles 쓰기 불가, 14세 확인 전 모닥 만들기 거부)
- [ ] 저장소(Supabase, gateway 모의) · 오류 변환 단위 테스트
