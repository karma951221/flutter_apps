# 작업 인수인계 (2027-01-02)

다음 세션은 [CLAUDE.md](CLAUDE.md) → [전체 진행 현황](docs/status.md) → 작업할 앱의 `status.md` 순서로 읽는다.
진행 상태의 단일 기준은 각 `status.md`이고, 이 문서는 어디서 이어 갈지만 적는다.

## 지금 상태

- `main`의 마지막 작업은 walk(Life Log): 일기 삭제 되돌리기 안내를 5초 뒤 닫기(2026-12-29).
- 이번 인수인계 때 테스트는 다시 돌리지 않았다. 이어 가기 전에 해당 앱에서 `flutter analyze` · `flutter test`를 돌린다.

## 이어서 할 일

### walk (가장 최근 작업)
코드는 대부분 끝났고 **실제 폰 · 실제 API 키 확인**이 남았다. 목록은 [walk status](apps/walk/docs/status.md), 절차는 [testing](apps/walk/docs/testing.md).
- [ ] 알람: PIN · 패턴 잠금 폰에서 QA-1 ~ QA-3
- [ ] 주고받기: CSV 엑셀 열기(GT-6) · 연락처 권한(GT-7) · 유형 관리(GT-9 · GT-10) · AI 모드(AM-26 ~ AM-30)
- [ ] 물어보기 말로 하기: AM-31 ~ AM-33
- [ ] 일기 보기 · 사진 고르기 PK-1 ~ PK-5, 앱 색 PL-1 · PL-2
- [ ] 번역: 실제 API 측정 · TR-1 ~ TR-10
- [ ] 로컬 DB에 `20261227090000_drop_lifelog_feed` 적용. **모은 글 · 북마크가 지워지므로 먼저 확인**

### modak
- [ ] 모닥지기 넘기기 구현. 설계 초안만 있고 `modak` 브랜치에 있다(`docs/superpowers/specs/2026-12-05-modak-owner-handover-design.md`)
- [ ] 모닥을 끌 때 대표사진 파일 지우기 · gateway 통합 테스트 · 실기기 확인([modak status](apps/modak/docs/status.md))

## main에 안 합쳐진 원격 브랜치

| 브랜치 | 내용 | 할 일 |
|---|---|---|
| `modak` | 모닥지기 넘기기 설계 초안 1커밋 | 구현할 때 합친다 |
| `claude/upbeat-darwin-ibrhfu` | 잠금 화면 위 전용 알람 울림 화면 1커밋(2026-12-24) | main의 `f44f0996`(잠긴 폰에서 바로 울림)과 겹치는지 먼저 비교 |
