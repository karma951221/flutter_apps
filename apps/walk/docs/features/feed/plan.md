# 피드 — 착수 계획

> **제거됨(2026-12-27).** 이 기능의 코드 · 수집 함수 · 표는 저장소에 없다 — [기록](../../history.md#2026-12-27--알람-qa--피드-제거). 아래는 당시 기록이다.

> [걷기 허브](../../README.md) · [진행 현황](../../status.md) · [설계](../../../../../docs/superpowers/specs/2026-12-08-walk-feed-design.md) ·
> [1단계 실행 계획](../../../../../docs/superpowers/plans/2026-12-08-walk-feed-collector.md) ·
> [앱 계획](../../../../../docs/superpowers/plans/2026-12-09-walk-feed-app.md) · [기록](history.md) · [테스트](testing.md)

"웃긴 글 찾기 귀찮음"을 없앤다. 서버 쪽 수집기가 디시인사이드 실시간 베스트(실베)를 가져와 AI 로 웃긴 글만
고르고, 앱은 그것을 쇼츠처럼 한 장씩 넘겨 보여 준다. 설계 근거와 결정은 위 설계 문서가 기준이다.

## 1단계 범위 (수집기 · 판단기)

- 로컬 Supabase 위 Edge Function `lifelog-feed-collect`(Deno/TypeScript, `supabase/functions/`).
- 호출마다 "목록 수집 한 번 + 판단 몇 개"만 하고 끝난다. 진행은 `lifelog_feed_posts.status` 로 이어진다.
- 소스(`FeedSource`) · 판단기(`FeedJudge`) · 저장(`FeedStore`)은 인터페이스 뒤에 둔다.
- 판단기는 `FEED_JUDGE=ollama|claude|rules`(기본 `rules`)로 고른다. 원격 반영은 하지 않는다.
- 이 단계에는 앱 화면이 없다. 피드 탭은 품질 관문 통과 뒤 [앱 계획](../../../../../docs/superpowers/plans/2026-12-09-walk-feed-app.md)으로 만들었다([앱 실행](#앱-실행)).

## 품질 관문

앱 화면에 들어가기 전에 **실베 50개 판단 결과 표**(제목 · 갤러리 · funny · 유형 · 이유 · 링크)를 사용자에게 보여
"잘 고른다"는 확인을 받는다. 핵심 가치는 넘기기 UI 가 아니라 고르기의 품질이라, 직접 실베를 보는 것보다 낫지
않으면 실패다. 통과하지 못하면 모델 · 프롬프트를 바꾸거나 Claude 판단기를 먼저 붙인다.

## 로컬 실행 절차

수집기는 로컬 Supabase 에서만 돈다(원격 반영 없음). 판단기는 Mac 에서 직접 도는 Ollama 의 `gemma4`
(8B · 이미지 지원)를 쓴다. 측정(짤 있는 글 3개): 생각 끔(`think: false`) 글당 약 6초 · JSON 3/3,
생각 켬 약 34초. 그래서 Ollama 요청은 늘 생각을 끈다. `qwen3.5` 는 생각 끔으로도 약 19초 · JSON 2/3 이었다.

1. **Docker · Ollama** — Docker Desktop 을 켜고, `ollama serve` 가 떠 있는지(`ollama list` 에 `gemma4`) 확인한다.
   edge runtime 컨테이너에서 Ollama 는 `http://host.docker.internal:11434` 다.
2. **로컬 Supabase** — 프로젝트 루트에서 `supabase start`.
3. **설정** — `cp supabase/functions/lifelog-feed-collect/.env.example supabase/functions/lifelog-feed-collect/.env`
   (`FEED_JUDGE=ollama` · `FEED_JUDGE_MODEL=gemma4`). `.env` 는 커밋하지 않는다. 판단기를 빼고 수집만 볼 때는
   `FEED_JUDGE=rules`.
4. **함수 띄우기** — `supabase functions serve lifelog-feed-collect --env-file supabase/functions/lifelog-feed-collect/.env`.
   함수는 **service_role 키만** 받는다(anon 키는 403). 한 번 부르기:
   `curl -X POST -H "Authorization: Bearer $(supabase status -o env | sed -n 's/^SERVICE_ROLE_KEY="\(.*\)"$/\1/p')" http://127.0.0.1:54321/functions/v1/lifelog-feed-collect`
   (이미 다른 실행이 돌고 있으면 `{"skipped":"running"}` 을 돌려주고 끝낸다 — 실행 임대, [schema §20](../../../../trader/docs/schema.md)).
   → `RunReport` JSON(`collected` · `judged` · `failed` · `gone` · `listError` · `judgeError` · `tasteUpdated`).
   호출당 판단은 `FEED_JUDGE_BATCH`(기본 2)개, `FEED_TIME_BUDGET_MS`(기본 120초) 안에서 끊는다.
5. **품질 리포트** — (키는 `SERVICE_ROLE_KEY` 환경변수나 `supabase status -o env` 에서 읽는다) `python3 supabase/scripts/lifelog_feed_report.py --until 50 > feed_report.md`.
   판단된 글이 50개가 될 때까지 함수를 부르고(호출 사이 5초, 최대 60번) funny 내림차순 표를 쓴다.
   표에는 `--judge`(기본 `ollama:gemma4`, `lifelog_feed_posts.judge` 값)가 판단한 글만 나온다. 판단기가 멈추면
   (판단 0개 + `judgeError`) 그 오류를 찍고 멈춘다.
6. **cron 켜고 끄기** — 10분마다 부르는 등록:
   `KEY=$(supabase status -o env | sed -n 's/^SERVICE_ROLE_KEY="\(.*\)"$/\1/p')` 로 키를 읽어 설치할 때만 넘긴다(파일에 적지 않는다):
   `docker exec -i supabase_db_socialapp psql -U postgres -v service_key="$KEY" < supabase/scripts/lifelog_feed_cron.sql`
   (`pg_cron` · `pg_net` 을 켜고 `net.http_post('http://kong:8000/functions/v1/lifelog-feed-collect')`, 다시 돌려도 덮어쓴다).
   실행 기록은 `cron.job_run_details`, HTTP 결과는 `net._http_response` 에서 본다. 개발 중에는 켜 두지 않는다 —
   확인이 끝나면 `select cron.unschedule('lifelog-feed-collect');`.

### Claude 판단기 (비용 상한)

**권장 판단기는 `claude-haiku-5-5`** 다. 실베 50개를 판단하는 데 $0.036(글당 약 $0.0007)이었고 품질 관문을 통과했다.
월 상한(`FEED_MONTHLY_BUDGET_USD`, 최대 30)이면 이론상 4만 글 넘게 판단할 수 있어 사실상 여유가 크다.

`FEED_JUDGE=claude` 로 바꾸면 같은 글을 Claude 로 판단한다. 키는 `supabase/functions/lifelog-feed-collect/.env.local`
(`ANTHROPIC_API_KEY=`, 커밋 금지 — `supabase/.gitignore` 가 막는다)에 둔다. **`supabase functions serve` 는
`--env-file` 을 하나만 쓴다**(여러 번 줘도 앞의 하나만 읽혀 `.env` 의 ollama 설정이 그대로 돌았다). 그래서 `.env.local`
한 파일에 키와 판단기 설정을 함께 둔다 — 이 줄들을 직접 적어 넣는다:

```
ANTHROPIC_API_KEY=...
FEED_JUDGE=claude
FEED_JUDGE_MODEL=claude-haiku-5-5
```

`supabase functions serve lifelog-feed-collect --env-file supabase/functions/lifelog-feed-collect/.env.local`
허용 모델은 정확히 `claude-haiku-5-5`(비우면 기본) · `claude-sonnet-5-5` · `claude-sonnet-5` 셋이고, Opus · Fable ·
그 밖의 값은 함수가 시작 단계에서 오류(HTTP 500 + `console.error`)로 멈춘다 — rules 로 몰래 내려가지 않는다.
월 예산은 `FEED_MONTHLY_BUDGET_USD`(기본 30, 30 초과는 30, 잘못된 값은 0 = 호출 안 함). 호출 전에 DB 함수
`lifelog_feed_reserve` 가 이번 달(Asia/Seoul) 누적 비용 + 이번 호출의 최악 비용이 예산을 넘는지 보고 안이면 최악
비용을 원자적으로 예약하며(동시 실행도 못 넘긴다), 넘거나 예약이 실패하면 호출하지 않고 `judgeError` 로 멈추며(글은 collected
로 남는다), 호출 뒤 응답 `usage` 로 예약을 실제 비용으로 정산한다(시간 초과 · 정산 실패면 최악 비용이 남는다). 요청은 `thinking` 끔 · `effort: low`.

이미지는 한 변이 8000px 를 넘으면(긴 웹툰형 짤) Claude 가 요청 전체를 400 으로 거부해서, 헤더에서 크기를 읽어 그
이미지만 빼고 나머지로 판단한다. 4xx 는 오류 본문의 type · message(300자까지)를 로그에 남긴다.

**CPU 한도.** 로컬 `serve` 는 한 요청이 오래 CPU 를 쓰면 `CPU time soft limit reached` 를 내고 격리를 끝내며
심하면 HTTP 546 이 난다. 호출당 판단 글 수(`FEED_JUDGE_BATCH`, 기본 2)를 작게 두고, 모바일 본문은 한 번만 파싱하며
PC 본문은 `.write_div` 부분만 파싱한다. rules 판단기는 이미지를 받지 않는다. 디시 요청 간격은 1초 이상 그대로다.

다른 판단기로 다시 매기려면 해당 행을 `status='collected', attempts=0` 으로 돌리고 판단 열(`funny` · `types` ·
`tags` · `reason` · `judge` · `judged_at`)을 비운 뒤 리포트를 다시 돌린다(로컬 데이터만).

## 앱 실행

앱 피드 탭은 로컬 Supabase 의 PostgREST 를 anon 키로 직접 읽고 쓴다(`http` 사용 — walk 는 `supabase_flutter` 를 쓰지 않는다).
수집기를 돌려 `status='judged'` 글이 쌓여 있어야 카드가 보인다([로컬 실행 절차](#로컬-실행-절차)).
기록 · 설계는 [history](history.md), 확인 결과는 [testing](testing.md).

1. **로컬 Supabase** 가 켜져 있어야 한다(`supabase start`). anon 키는 `supabase status -o env` 의 `ANON_KEY`.
2. **접속 설정** — `apps/walk/config/feed.example.json` 을 `config/feed.json` 으로 복사해 키를 채운다. `config/feed.json` 은
   gitignore 이므로 커밋하지 않는다.
   - 에뮬레이터: `FEED_SUPABASE_URL` = `http://10.0.2.2:54321`(에뮬레이터에서 본 맥). 이 값이 안드로이드 기본이다.
   - 실기기(같은 와이파이): `FEED_SUPABASE_URL` = `http://<맥 IP>:54321`(지금 `172.30.1.82`). 에뮬레이터도 이 주소로 붙는다.
     디버그 `network_security_config.xml` 이 이 IP 만 평문으로 허용하므로, 맥 IP 가 바뀌면(`ipconfig getifaddr en0`)
     두 곳을 함께 바꾼다. 맥 방화벽이 켜져 있으면 54321 을 열어야 한다.
   - 실기기(USB): `adb reverse tcp:54321 tcp:54321` 를 하고 `FEED_SUPABASE_URL` = `http://localhost:54321` 로 둔다.
3. **실행** — `cd apps/walk && flutter run -d <기기> --dart-define-from-file=config/feed.json`. 키가 없으면 피드 탭이
   "config/feed.json" 안내를 보이고(재시도 없음), 서버가 꺼져 있으면 "맥에서 Supabase 가 켜져 있나요?" 와 다시 시도를 보인다.
4. 디버그 빌드만 `10.0.2.2` · `localhost` · `127.0.0.1` 평문 HTTP 를 허용한다(`android/app/src/debug/res/xml/network_security_config.xml`).
   릴리스 빌드는 평문을 막으므로 원격 배포 때는 https 주소를 쓴다.
5. 이미지는 디시가 `Referer: https://m.dcinside.com/` 가 있어야 내려주므로 앱이 그 헤더를 붙인다.
