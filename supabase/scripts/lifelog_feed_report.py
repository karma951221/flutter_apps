#!/usr/bin/env python3
"""lifelog-feed-collect 품질 리포트(로컬 전용).

판단된 글이 --until 개가 될 때까지 수집 함수를 부르고(호출 사이 5초, 최대 60번),
그 판단기가 매긴 글 전부를 funny 내림차순 마크다운 표로 stdout 에 쓴다.
진행 상황은 stderr 로 나간다. 함수는 service_role 만 받아서 키를 SERVICE_ROLE_KEY 환경변수나
`supabase status -o env` 에서 읽는다.

    supabase start
    supabase functions serve lifelog-feed-collect \\
        --env-file supabase/functions/lifelog-feed-collect/.env.local
    python3 supabase/scripts/lifelog_feed_report.py --until 50 > feed_report.md

표에는 --judge(기본 ollama:gemma4, lifelog_feed_posts.judge 값)로 판단된 행만 나온다.
"""
import argparse
import json
import os
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

BASE = "http://127.0.0.1:54321"


def load_service_key():
    """함수는 service_role 만 받는다. 키는 저장소에 적지 않는다: 환경변수 SERVICE_ROLE_KEY 또는 `supabase status -o env`."""
    key = os.environ.get("SERVICE_ROLE_KEY", "").strip()
    if key:
        return key
    try:
        out = subprocess.run(["supabase", "status", "-o", "env"], capture_output=True, text=True, timeout=60).stdout
    except (OSError, subprocess.SubprocessError):
        out = ""
    for line in out.splitlines():
        if line.startswith("SERVICE_ROLE_KEY="):
            return line.split("=", 1)[1].strip().strip('"')
    raise SystemExit("service_role 키가 없다: SERVICE_ROLE_KEY 환경변수를 주거나 supabase start 를 먼저 한다")


SERVICE = load_service_key()
FUNCTION = "/functions/v1/lifelog-feed-collect"
MAX_CALLS = 60
GAP_SECONDS = 5
CALL_TIMEOUT = 600


def log(msg):
    print(msg, file=sys.stderr, flush=True)


def request(method, path, body=None, headers=None, timeout=60):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(f"{BASE}{path}", data=data, method=method)
    req.add_header("apikey", SERVICE)
    req.add_header("Authorization", f"Bearer {SERVICE}")
    req.add_header("Content-Type", "application/json")
    for k, v in (headers or {}).items():
        req.add_header(k, v)
    try:
        with urllib.request.urlopen(req, timeout=timeout) as r:
            raw = r.read().decode()
            return r.status, r.headers, (json.loads(raw) if raw.strip() else None)
    except urllib.error.HTTPError as e:
        raw = e.read().decode()
        try:
            return e.code, e.headers, json.loads(raw)
        except json.JSONDecodeError:
            return e.code, e.headers, raw


def judged_filter(judge):
    return f"status=eq.judged&judge=eq.{urllib.parse.quote(judge, safe='')}"


def count_judged(judge):
    status, headers, body = request(
        "GET",
        f"/rest/v1/lifelog_feed_posts?select=post_no&{judged_filter(judge)}",
        headers={"Prefer": "count=exact", "Range": "0-0"},
    )
    if status not in (200, 206):
        raise SystemExit(f"판단 수 조회 실패 {status}: {body}")
    # content-range: 0-0/123 또는 */0
    return int(headers.get("Content-Range", "*/0").rsplit("/", 1)[1])


def fetch_rows(judge):
    path = (
        "/rest/v1/lifelog_feed_posts"
        "?select=funny,board,title,types,reason,url"
        f"&{judged_filter(judge)}"
        "&order=funny.desc,post_no.desc"
    )
    status, _, body = request("GET", path)
    if status != 200:
        raise SystemExit(f"판단 결과 조회 실패 {status}: {body}")
    return body


def cell(value):
    """표 칸 하나: | 는 이스케이프, 줄바꿈은 공백으로."""
    text = "" if value is None else str(value)
    text = " ".join(text.split())
    return text.replace("|", "\\|")


def run_until(until, judge):
    """판단 수가 until 이 될 때까지 함수를 부른다. (이번에 판단한 수, 그 데 쓴 초)."""
    judged_now = 0
    seconds = 0.0
    current = count_judged(judge)
    log(f"시작: {judge} 판단 {current}개 / 목표 {until}개")
    calls = 0
    while current < until and calls < MAX_CALLS:
        if calls > 0:
            time.sleep(GAP_SECONDS)
        calls += 1
        started = time.monotonic()
        try:
            status, _, report = request("POST", FUNCTION, body={},
                                        timeout=CALL_TIMEOUT)
        except (urllib.error.URLError, TimeoutError) as e:
            raise SystemExit(f"함수 호출 실패(functions serve 를 띄웠나?): {e}")
        elapsed = time.monotonic() - started
        if status != 200 or not isinstance(report, dict):
            raise SystemExit(f"함수 응답 {status}: {report}")
        log(f"#{calls} {elapsed:.1f}s {json.dumps(report, ensure_ascii=False)}")
        if report.get("judged", 0) > 0:
            judged_now += report["judged"]
            seconds += elapsed
        elif report.get("judgeError"):
            # 판단기가 멈췄다(서버 꺼짐 · 모델 없음 등). 60번 돌지 않고 멈춘다.
            raise SystemExit(f"판단 멈춤: {report['judgeError']}")
        current = count_judged(judge)
        log(f"   → {judge} 판단 {current}개")
    if current < until:
        log(f"경고: 호출 {MAX_CALLS}번 뒤에도 {current}개(< {until})")
    return judged_now, seconds


def render(rows, judge, judged_now, seconds):
    kind, _, model = judge.partition(":")
    lines = [
        "| funny | 갤 | 제목 | 유형 | 이유 | 링크 |",
        "|---:|---|---|---|---|---|",
    ]
    for r in rows:
        funny = "" if r["funny"] is None else f"{r['funny']:.2f}"
        lines.append("| " + " | ".join([
            funny,
            cell(r["board"]),
            cell(r["title"]),
            cell(", ".join(r["types"] or [])),
            cell(r["reason"]),
            f"[열기]({cell(r['url'])})",
        ]) + " |")
    lines.append("")
    lines.append(f"- 판단기: {kind} · 모델: {model or '-'} · 판단된 글 {len(rows)}개")
    if judged_now > 0:
        lines.append(
            f"- 글당 평균 시간: {seconds / judged_now:.1f}초"
            f"(이번 실행 {judged_now}개, 목록 · 본문 · 짤 받기 포함)"
        )
    else:
        lines.append("- 글당 평균 시간: 이번 실행에서 새로 판단한 글 없음")
    return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--until", type=int, default=50,
                        help="판단된 글이 이만큼 될 때까지 부른다(기본 50)")
    parser.add_argument("--judge", default="ollama:gemma4",
                        help="표에 넣을 판단기 이름(lifelog_feed_posts.judge)")
    args = parser.parse_args()

    judged_now, seconds = run_until(args.until, args.judge)
    print(render(fetch_rows(args.judge), args.judge, judged_now, seconds))


if __name__ == "__main__":
    main()
