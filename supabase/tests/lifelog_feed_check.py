#!/usr/bin/env python3
"""lifelog_feed_* 스키마의 1단계 권한 경계를 실제 JWT + REST 로 확인한다.

1단계: anon 은 posts · taste 읽기, reactions 읽기 · 쓰기. posts · taste 쓰기는 service_role 만.
api_usage(Claude 비용 장부)와 reserve/settle 함수는 anon · authenticated 접근 없음, service_role 만.
실행 임대(run_lease · acquire/release_run)도 service_role 만. 함수가 떠 있으면 anon 키 호출이 401/403 인지도 본다.
apps/trader/docs/schema.md §20 이 말하는 것을 DB 로 판정한다.
"""
import json
import time
import urllib.error
import urllib.request

BASE = "http://127.0.0.1:54321"
ANON = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0"
SERVICE = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImV4cCI6MTk4MzgxMjk5Nn0.EGIM96RAZx35lJzdJsyH-qQwv8Hdp7fsn3W0YpN81IU"

results = []


def call(method, path, token, body=None, headers=None):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(f"{BASE}{path}", data=data, method=method)
    req.add_header("apikey", ANON)
    if token is not None:
        req.add_header("Authorization", f"Bearer {token}")
    req.add_header("Content-Type", "application/json")
    for k, v in (headers or {}).items():
        req.add_header(k, v)
    try:
        with urllib.request.urlopen(req) as r:
            raw = r.read().decode()
            return r.status, (json.loads(raw) if raw.strip() else None)
    except urllib.error.HTTPError as e:
        raw = e.read().decode()
        try:
            return e.code, json.loads(raw)
        except json.JSONDecodeError:
            return e.code, raw


def check(name, ok, detail=""):
    results.append((ok, name, detail))
    print(f"{'PASS' if ok else 'FAIL'}  {name}" + (f"  — {detail}" if detail else ""))


SRC = "dcbest-test"
NO = 987654321
post = {"source_id": SRC, "post_no": NO, "title": "테스트 글", "url": "https://m.dcinside.com/board/x/1"}
key = f"source_id=eq.{SRC}&post_no=eq.{NO}"

# 지난 실행이 남긴 행 정리(실패 대비)
call("DELETE", f"/rest/v1/lifelog_feed_posts?{key}", SERVICE)

st, body = call("POST", "/rest/v1/lifelog_feed_posts", SERVICE, post, {"Prefer": "return=minimal"})
check("service 로 posts 삽입", st in (200, 201, 204), f"{st} {str(body)[:80]}")

st, rows = call("GET", f"/rest/v1/lifelog_feed_posts?select=source_id,post_no,status,funny&{key}", ANON)
check("anon 으로 posts 읽기", st == 200 and isinstance(rows, list) and len(rows) == 1
      and rows[0]["status"] == "collected", f"{st} {str(rows)[:80]}")

st, body = call("POST", "/rest/v1/lifelog_feed_posts", ANON, {**post, "post_no": NO + 1})
check("anon 으로 posts 삽입 거부", st in (401, 403), f"{st}")

st, body = call("PATCH", f"/rest/v1/lifelog_feed_posts?{key}", ANON, {"title": "해킹"},
                {"Prefer": "return=representation"})
check("anon 으로 posts 수정 거부", st in (401, 403) or body == [], f"{st} {str(body)[:60]}")
st, rows = call("GET", f"/rest/v1/lifelog_feed_posts?select=title&{key}", SERVICE)
check("거부된 수정은 제목을 바꾸지 않는다", isinstance(rows, list) and rows and rows[0]["title"] == "테스트 글", str(rows)[:60])

st, body = call("PATCH", f"/rest/v1/lifelog_feed_posts?{key}", SERVICE, {"funny": 1.5})
check("funny=1.5 는 CHECK 로 거부", st == 400 and "check" in json.dumps(body, ensure_ascii=False).lower(),
      f"{st} {str(body)[:80]}")

st, body = call("POST", "/rest/v1/lifelog_feed_reactions?on_conflict=source_id,post_no", ANON,
                {"source_id": SRC, "post_no": NO, "liked": True},
                {"Prefer": "resolution=merge-duplicates,return=minimal"})
check("anon 으로 reactions upsert", st in (200, 201, 204), f"{st} {str(body)[:80]}")
st, body = call("POST", "/rest/v1/lifelog_feed_reactions?on_conflict=source_id,post_no", ANON,
                {"source_id": SRC, "post_no": NO, "bookmarked": True},
                {"Prefer": "resolution=merge-duplicates,return=minimal"})
check("anon 으로 reactions 두 번째 upsert(수정)", st in (200, 201, 204), f"{st} {str(body)[:80]}")
st, rows = call("GET", f"/rest/v1/lifelog_feed_reactions?select=liked,bookmarked&{key}", ANON)
check("anon 으로 reactions 읽기", st == 200 and isinstance(rows, list) and len(rows) == 1 and rows[0]["bookmarked"] is True,
      f"{st} {str(rows)[:80]}")

st, body = call("POST", "/rest/v1/lifelog_feed_reactions", ANON,
                {"source_id": SRC, "post_no": NO + 12345, "liked": True})
check("없는 글에 reaction 은 FK 로 거부", st == 409, f"{st} {str(body)[:80]}")

st, body = call("POST", "/rest/v1/lifelog_feed_taste", ANON, {"id": 1, "summary": "해킹"})
check("anon 으로 taste 쓰기 거부", st in (401, 403), f"{st}")
st, body = call("PATCH", "/rest/v1/lifelog_feed_taste?id=eq.1", ANON, {"summary": "해킹"},
                {"Prefer": "return=representation"})
check("anon 으로 taste 수정 거부", st in (401, 403) or body == [], f"{st} {str(body)[:60]}")
st, body = call("GET", "/rest/v1/lifelog_feed_taste?select=id,summary,liked_count", ANON)
check("anon 으로 taste 읽기", st == 200 and isinstance(body, list), f"{st} {str(body)[:60]}")

# --- lifelog_feed_api_usage: service_role 만 ------------------------------------------
USAGE_KEY = "post_key=eq.dcbest-test:987654321"
usage_row = {"model": "claude-haiku-5-5", "input_tokens": 10, "output_tokens": 5,
             "cost_usd": 0.000004, "post_key": "dcbest-test:987654321"}
call("DELETE", f"/rest/v1/lifelog_feed_api_usage?{USAGE_KEY}", SERVICE)

st, body = call("POST", "/rest/v1/lifelog_feed_api_usage", SERVICE, usage_row, {"Prefer": "return=minimal"})
check("service 로 api_usage 삽입", st in (200, 201, 204), f"{st} {str(body)[:80]}")
st, rows = call("GET", f"/rest/v1/lifelog_feed_api_usage?select=model,cost_usd&{USAGE_KEY}", SERVICE)
check("service 로 api_usage 읽기", st == 200 and isinstance(rows, list) and len(rows) == 1
      and float(rows[0]["cost_usd"]) == 0.000004, f"{st} {str(rows)[:80]}")
st, body = call("POST", "/rest/v1/lifelog_feed_api_usage", SERVICE, {**usage_row, "cost_usd": -1})
check("음수 cost_usd 는 CHECK 로 거부", st == 400, f"{st} {str(body)[:80]}")
st, body = call("PATCH", f"/rest/v1/lifelog_feed_api_usage?{USAGE_KEY}", SERVICE, {"cost_usd": 0})
check("service 도 api_usage 수정 못 한다(덧붙이기만)", st in (401, 403), f"{st}")

st, body = call("GET", "/rest/v1/lifelog_feed_api_usage?select=id", ANON)
check("anon 으로 api_usage 읽기 거부", st in (401, 403), f"{st} {str(body)[:60]}")
st, body = call("POST", "/rest/v1/lifelog_feed_api_usage", ANON, usage_row)
check("anon 으로 api_usage 삽입 거부", st in (401, 403), f"{st}")
st, body = call("PATCH", f"/rest/v1/lifelog_feed_api_usage?{USAGE_KEY}", ANON, {"cost_usd": 0},
                {"Prefer": "return=representation"})
check("anon 으로 api_usage 수정 거부", st in (401, 403), f"{st}")
st, body = call("DELETE", f"/rest/v1/lifelog_feed_api_usage?{USAGE_KEY}", ANON)
check("anon 으로 api_usage 삭제 거부", st in (401, 403), f"{st}")

st, _ = call("DELETE", f"/rest/v1/lifelog_feed_api_usage?{USAGE_KEY}", SERVICE)
check("테스트 api_usage 행을 지운다", st in (200, 204), f"{st}")
st, rows = call("GET", f"/rest/v1/lifelog_feed_api_usage?select=id&{USAGE_KEY}", SERVICE)
check("api_usage 행이 사라졌다", rows == [], str(rows)[:60])

# --- 예약 · 정산 함수(lifelog_feed_reserve / settle): service_role 만, 동시 예약도 예산을 못 넘긴다 ----------
import threading

RKEY = "dcbest-test:reserve-check"
RK = f"post_key=eq.{RKEY}"
call("DELETE", f"/rest/v1/lifelog_feed_api_usage?{RK}", SERVICE)


def month_spend():
    st, rows = call("GET", "/rest/v1/lifelog_feed_api_usage?select=cost_usd&limit=100000", SERVICE)
    return sum(float(r["cost_usd"]) for r in rows) if st == 200 else None


def reserve(model, key, worst, budget, token=SERVICE):
    return call("POST", "/rest/v1/rpc/lifelog_feed_reserve", token,
                {"p_model": model, "p_post_key": key, "p_worst_cost": worst, "p_budget": budget})


# 테스트 행 때문에 달 누적이 바뀌므로 현재 누적을 기준으로 예산을 잡는다(30 한도 안일 때)
base = month_spend() or 0.0
st, body = reserve("claude-haiku-5-5", RKEY, 0.5, 100)
check("anon 은 reserve 를 못 부른다", reserve("m", RKEY, 0.1, 1, ANON)[0] in (401, 403), "")
check("authenticated 가 아닌 anon 키로 settle 도 거부",
      call("POST", "/rest/v1/rpc/lifelog_feed_settle", ANON,
           {"p_id": 1, "p_input_tokens": 0, "p_output_tokens": 0, "p_actual_cost": 0})[0] in (401, 403), "")
check("service 로 reserve → id", st == 200 and isinstance(body, int), f"{st} {body}")
rid = body
call("DELETE", f"/rest/v1/lifelog_feed_api_usage?{RK}", SERVICE)

# 월 예산 30 상한: 예산을 1000 으로 줘도 30 으로 잘린다
st, body = reserve("claude-haiku-5-5", RKEY, 31, 1000)
check("예산 인자가 30 을 넘어도 30 으로 잘려 31 은 거부", st == 200 and body is None, f"{st} {body}")
st, body = reserve("claude-haiku-5-5", RKEY, 0.1, 0)
check("예산 0 이면 예약 없음", st == 200 and body is None, f"{st} {body}")
st, body = reserve("claude-haiku-5-5", RKEY, -1, 10)
check("음수 최악 비용은 예약 없음", st == 200 and body is None, f"{st} {body}")

# 동시 예약: 예산 = 현재 누적 + 0.012, 각 0.008 → 열 개가 동시에 와도 하나만 통과
base = month_spend() or 0.0
if base + 0.012 > 30:
    check("동시 예약 검사는 월 누적이 30 에 가까워 건너뜀", False, f"base={base}")
else:
    out = []

    def worker():
        out.append(reserve("claude-haiku-5-5", RKEY, 0.008, base + 0.012))

    threads = [threading.Thread(target=worker) for _ in range(10)]
    [t.start() for t in threads]
    [t.join() for t in threads]
    ids = [b for st, b in out if st == 200 and b is not None]
    check("동시 예약 10건 중 예산 안에는 하나만 통과", len(ids) == 1 and len(out) == 10, f"ids={ids}")
    st, rows = call("GET", f"/rest/v1/lifelog_feed_api_usage?select=id,cost_usd&{RK}", SERVICE)
    check("예약 행은 정확히 한 개, 비용은 최악 비용", st == 200 and len(rows) == 1
          and abs(float(rows[0]["cost_usd"]) - 0.008) < 1e-9, str(rows)[:80])
    # 정산: 최악 비용이 실제 비용으로 바뀐다
    st, _ = call("POST", "/rest/v1/rpc/lifelog_feed_settle", SERVICE,
                 {"p_id": ids[0], "p_input_tokens": 1234, "p_output_tokens": 56, "p_actual_cost": 0.0003})
    st2, rows = call("GET", f"/rest/v1/lifelog_feed_api_usage?select=input_tokens,output_tokens,cost_usd&{RK}", SERVICE)
    check("settle 이 예약을 실제 비용으로 바꾼다", st in (200, 204) and len(rows) == 1
          and rows[0]["input_tokens"] == 1234 and abs(float(rows[0]["cost_usd"]) - 0.0003) < 1e-9, f"{st} {rows}")
    # 정산 뒤엔 여유가 생겨 다시 예약된다
    st, body = reserve("claude-haiku-5-5", RKEY, 0.008, base + 0.012)
    check("정산으로 줄어든 만큼 다시 예약된다", st == 200 and isinstance(body, int), f"{st} {body}")
call("DELETE", f"/rest/v1/lifelog_feed_api_usage?{RK}", SERVICE)

# --- 실행 임대: service_role 만, 겹치면 두 번째는 못 잡는다 ---------------------------
st, _ = call("POST", "/rest/v1/rpc/lifelog_feed_acquire_run", ANON, {"p_ttl_seconds": 60})
check("anon 은 acquire_run 거부", st in (401, 403), f"{st}")
st, _ = call("POST", "/rest/v1/rpc/lifelog_feed_release_run", ANON,
             {"p_holder": "00000000-0000-0000-0000-000000000000"})
check("anon 은 release_run 거부", st in (401, 403), f"{st}")
st, body = call("GET", "/rest/v1/lifelog_feed_run_lease?select=*", ANON)
check("anon 은 run_lease 표 읽기 거부", st in (401, 403), f"{st}")

# 지난 실행이 남긴 임대를 만료시킨다
call("POST", "/rest/v1/rpc/lifelog_feed_acquire_run", SERVICE, {"p_ttl_seconds": 1})
time.sleep(1.2)
st, tok1 = call("POST", "/rest/v1/rpc/lifelog_feed_acquire_run", SERVICE, {"p_ttl_seconds": 60})
check("service 는 임대를 잡는다", st == 200 and isinstance(tok1, str) and len(tok1) == 36, f"{st} {tok1}")
st, tok2 = call("POST", "/rest/v1/rpc/lifelog_feed_acquire_run", SERVICE, {"p_ttl_seconds": 60})
check("쥐고 있는 동안 두 번째는 null", st == 200 and tok2 is None, f"{st} {tok2}")
st, _ = call("POST", "/rest/v1/rpc/lifelog_feed_release_run", SERVICE,
             {"p_holder": "00000000-0000-0000-0000-000000000000"})
st2, tok3 = call("POST", "/rest/v1/rpc/lifelog_feed_acquire_run", SERVICE, {"p_ttl_seconds": 60})
check("남의 토큰으로 놓아도 임대는 그대로", st in (200, 204) and tok3 is None, f"{st} {tok3}")
st, _ = call("POST", "/rest/v1/rpc/lifelog_feed_release_run", SERVICE, {"p_holder": tok1})
st2, tok4 = call("POST", "/rest/v1/rpc/lifelog_feed_acquire_run", SERVICE, {"p_ttl_seconds": 1})
check("놓으면 다시 잡힌다", st in (200, 204) and isinstance(tok4, str), f"{st} {tok4}")
time.sleep(1.2)
st, tok5 = call("POST", "/rest/v1/rpc/lifelog_feed_acquire_run", SERVICE, {"p_ttl_seconds": 60})
check("ttl 이 지나면 저절로 풀린다", st == 200 and isinstance(tok5, str), f"{st} {tok5}")
call("POST", "/rest/v1/rpc/lifelog_feed_release_run", SERVICE, {"p_holder": tok5})

# --- 함수 호출 권한: anon 키는 거부(함수가 떠 있어야 한다) --------------------------------
FN = "/functions/v1/lifelog-feed-collect"
st, body = call("POST", FN, ANON, {})
if st == 404 or st >= 500:
    print(f"SKIP  함수가 떠 있지 않아 호출 권한 확인을 건너뜀 ({st})")
else:
    check("anon 키로 함수를 부르면 401/403", st in (401, 403), f"{st} {str(body)[:60]}")
    st, body = call("POST", FN, None)
    check("키 없이 함수를 부르면 401/403", st in (401, 403), f"{st} {str(body)[:60]}")

# --- 정리 (reactions 는 posts 삭제 cascade) -----------------------------------------
st, _ = call("DELETE", f"/rest/v1/lifelog_feed_posts?{key}", SERVICE)
check("테스트 글을 지운다", st in (200, 204), f"{st}")
st, rows = call("GET", f"/rest/v1/lifelog_feed_reactions?select=post_no&{key}", ANON)
check("글을 지우면 reaction 도 사라진다", rows == [], str(rows)[:60])

print()
failed = [r for r in results if not r[0]]
print(f"{len(results) - len(failed)}/{len(results)} 통과")
for _, name, detail in failed:
    print(f"  FAILED: {name} — {detail}")
raise SystemExit(1 if failed else 0)
