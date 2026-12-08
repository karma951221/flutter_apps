#!/usr/bin/env python3
"""lifelog_feed_* 스키마의 1단계 권한 경계를 실제 JWT + REST 로 확인한다.

1단계: anon 은 posts · taste 읽기, reactions 읽기 · 쓰기. posts · taste 쓰기는 service_role 만.
api_usage(Claude 비용 장부)는 anon · authenticated 접근 없음, service_role 만.
apps/trader/docs/schema.md §20 이 말하는 것을 DB 로 판정한다.
"""
import json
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
