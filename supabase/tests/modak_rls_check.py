#!/usr/bin/env python3
"""모닥(modak) 스키마의 권한 경계를 실제 JWT + REST 로 확인한다.

apps/modak/docs/features/{auth,groups,chat,events,safety}/plan.md 의 "완료 조건" 이 말하는 것 —
둘러보기는 로그인 없이, 멤버 목록 · 채팅 · 불 지피기는 그 모닥 멤버만, 쓰기는 RPC(또는 정해진
직접 insert)로만, 정원 · 밴 · 시작한 불 · 신고 대상 검사 — 를 DB 로 판정한다.

"이미 시작한 불" 은 API 로 만들 수 없으므로(starts_in_past) 로컬 DB 컨테이너에서 SQL 로
starts_at 을 과거로 옮겨 만든다(docker exec — service_role 에도 모닥 표 권한이 없다).
"""
import datetime
import json
import subprocess
import urllib.error
import urllib.request
import uuid

BASE = "http://127.0.0.1:54321"
ANON = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0"
SERVICE = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImV4cCI6MTk4MzgxMjk5Nn0.EGIM96RAZx35lJzdJsyH-qQwv8Hdp7fsn3W0YpN81IU"

# 앱이 읽을 보기 컬럼. 막힌 컬럼이 섞이면 여기서 드러난다.
GROUP_COLS = (
    "id,owner_id,name,description,interest_slug,region,cover_path,member_limit,join_policy,"
    "created_at,updated_at,deleted_at,interest_label,owner_nickname,member_count,is_member,my_role"
)
MEMBER_COLS = "group_id,user_id,role,joined_at,nickname,avatar_url,blocked_by_me"
MESSAGE_COLS = "id,group_id,sender_id,kind,body,created_at,sender_nickname,sender_avatar_url"
EVENT_COLS = (
    "id,group_id,host_id,title,description,starts_at,place,capacity,created_at,canceled_at,"
    "host_nickname,attendee_count,attending_by_me"
)

results = []


def call(method, path, token, body=None, headers=None, raw=None, content_type="application/json"):
    data = raw if raw is not None else (json.dumps(body).encode() if body is not None else None)
    req = urllib.request.Request(f"{BASE}{path}", data=data, method=method)
    req.add_header("apikey", ANON)
    req.add_header("Authorization", f"Bearer {token}")
    req.add_header("Content-Type", content_type)
    for k, v in (headers or {}).items():
        req.add_header(k, v)
    try:
        with urllib.request.urlopen(req) as r:
            text = r.read().decode()
            return r.status, (json.loads(text) if text.strip() else None)
    except urllib.error.HTTPError as e:
        text = e.read().decode()
        try:
            return e.code, json.loads(text)
        except json.JSONDecodeError:
            return e.code, text


def signup(nickname):
    """service key 로 사용자를 만들고 그 사용자의 JWT 를 받는다."""
    email = f"{nickname.lower()}-{uuid.uuid4().hex[:8]}@example.test"
    status, body = call(
        "POST", "/auth/v1/admin/users", SERVICE,
        {"email": email, "password": "password123", "email_confirm": True,
         "user_metadata": {"nickname": nickname}},
    )
    assert status == 200, (status, body)
    uid = body["id"]
    status, body = call(
        "POST", "/auth/v1/token?grant_type=password", ANON,
        {"email": email, "password": "password123"},
    )
    assert status == 200, (status, body)
    return uid, body["access_token"]


def check(name, ok, detail=""):
    results.append((ok, name, detail))
    print(f"{'PASS' if ok else 'FAIL'}  {name}" + (f"  — {detail}" if detail else ""))


def rpc(token, fn, **args):
    return call("POST", f"/rest/v1/rpc/{fn}", token, args)


def is_err(st, body, message, code="P0001"):
    """RPC 오류가 errcode · message 둘 다 맞는지."""
    return (st >= 400 and isinstance(body, dict)
            and body.get("code") == code and body.get("message") == message)


def is_denied(st, body):
    """42501 — 로그인 안 함 · 권한 없음 · GRANT 없음."""
    return st in (401, 403) or (isinstance(body, dict) and body.get("code") == "42501")


def get(token, path):
    st, rows = call("GET", f"/rest/v1/{path}", token)
    return st, rows


def iso(delta_hours):
    t = datetime.datetime.now(datetime.timezone.utc) + datetime.timedelta(hours=delta_hours)
    return t.isoformat()


def ready(token, **overrides):
    args = {"p_bio": "안녕하세요", "p_region": "서울 마포구",
            "p_interests": ["running", "boardgame"], "p_age_confirmed": True}
    args.update(overrides)
    return rpc(token, "modak_upsert_profile", **args)


def group_row(token, gid):
    st, rows = get(token, f"modak_groups_with_stats?select={GROUP_COLS}&id=eq.{gid}")
    return st, (rows[0] if isinstance(rows, list) and rows else None)


def messages(token, gid):
    st, rows = get(token, f"modak_messages_visible?select={MESSAGE_COLS}&group_id=eq.{gid}"
                          "&order=created_at.asc,id.asc")
    return st, rows if isinstance(rows, list) else []


def event_row(token, eid):
    st, rows = get(token, f"modak_events_with_stats?select={EVENT_COLS}&id=eq.{eid}")
    return st, (rows[0] if isinstance(rows, list) and rows else None)


def make_event(token, gid, title, hours=48, capacity=None):
    return rpc(token, "modak_create_event", p_group_id=gid, p_title=title,
               p_description="같이 해요", p_starts_at=iso(hours), p_place="망원한강공원",
               p_capacity=capacity)


def sql(query):
    """로컬 DB 에 SQL 을 직접 실행한다. service_role 에도 모닥 표 권한을 주지 않았으므로
    (트레이더 · pawlog 와 같은 규칙) API 로 만들 수 없는 상태 · 확인은 이 길로만 한다."""
    out = subprocess.run(
        ["docker", "exec", "-i", "supabase_db_socialapp", "psql", "-U", "postgres", "-Atc", query],
        capture_output=True, text=True, check=True,
    )
    return out.stdout.strip()


def move_to_past(eid):
    """이미 시작한 불 — API 로는 만들 수 없다(starts_in_past)."""
    return sql(f"update public.modak_events set starts_at = now() - interval '1 hour' "
               f"where id = '{eid}' returning id").splitlines()[0] == eid


suffix = uuid.uuid4().hex[:6]
a_id, A = signup(f"A{suffix}")   # 모닥지기
b_id, B = signup(f"B{suffix}")
c_id, C = signup(f"C{suffix}")
d_id, D = signup(f"D{suffix}")   # 끝까지 비멤버
users = [a_id, b_id, c_id, d_id]

# =============================================================================
# M1 auth · 내 정보
# =============================================================================
st, rows = get(ANON, "modak_interests?select=slug,label,sort&order=sort")
check("anon 이 관심사 16개를 읽는다",
      st == 200 and len(rows) == 16 and rows[0]["slug"] == "running" and rows[-1]["label"] == "카페·맛집",
      f"{st} {len(rows) if isinstance(rows, list) else rows}")

st, body = rpc(A, "modak_create_group", p_name="러닝 모닥", p_description=None,
               p_interest_slug="running", p_region="서울 마포구")
check("14세 확인 전에는 모닥 만들기가 거부된다 (profile_required)",
      is_err(st, body, "profile_required"), f"{st} {str(body)[:80]}")

st, body = ready(A, p_age_confirmed=False)
st2, body2 = rpc(A, "modak_create_group", p_name="러닝 모닥", p_description=None,
                 p_interest_slug="running", p_region="서울 마포구")
check("프로필이 있어도 14세 확인이 없으면 거부된다",
      st in (200, 204) and is_err(st2, body2, "profile_required"), f"{st} {st2} {str(body2)[:80]}")

st, body = ready(A, p_interests=["running", "nope"])
check("없는 관심사는 거부된다 (22023 invalid_interest)",
      is_err(st, body, "invalid_interest", "22023"), f"{st} {str(body)[:80]}")

st, body = ready(A, p_interests=["running"] * 11)
check("관심사 11개는 CHECK 로 거부된다", st == 400, f"{st} {str(body)[:80]}")

st, body = ready(A, p_bio="가" * 151)
check("151자 소개는 CHECK 로 거부된다", st == 400, f"{st} {str(body)[:80]}")

st, body = rpc(ANON, "modak_upsert_profile", p_bio=None, p_region=None,
               p_interests=[], p_age_confirmed=True)
check("anon 은 modak_upsert_profile 을 못 부른다", is_denied(st, body), f"{st}")

for token in (A, B, C, D):
    st, body = ready(token)
    assert st in (200, 204), (st, body)

st, rows = get(A, f"modak_profiles?select=user_id,age_confirmed_at&user_id=eq.{a_id}")
first_confirmed = rows[0]["age_confirmed_at"] if rows else None
st, body = ready(A, p_age_confirmed=False, p_bio="바꾼 소개")
st, rows = get(B, f"modak_profiles?select=user_id,bio,region,interests,age_confirmed_at&user_id=eq.{a_id}")
check("다른 사용자가 소개 · 동네 · 관심사를 읽는다, false 로 저장해도 14세 확인은 남는다",
      st == 200 and len(rows) == 1 and rows[0]["bio"] == "바꾼 소개"
      and rows[0]["age_confirmed_at"] == first_confirmed and first_confirmed is not None,
      f"{st} {str(rows)[:120]}")

st, rows = get(ANON, "modak_profiles?select=user_id&limit=1")
check("anon 은 modak_profiles 를 못 읽는다", is_denied(st, rows), f"{st}")

st, body = call("PATCH", f"/rest/v1/modak_profiles?user_id=eq.{a_id}", B, {"bio": "해킹"},
                {"Prefer": "return=representation"})
check("B 는 A 의 modak_profiles 를 고치지 못한다", is_denied(st, body), f"{st} {str(body)[:60]}")

st, body = call("POST", "/rest/v1/modak_profiles", B,
                {"user_id": a_id, "bio": "x", "age_confirmed_at": iso(0)})
check("modak_profiles 직접 insert 는 거부된다", is_denied(st, body), f"{st} {str(body)[:60]}")

# =============================================================================
# M2 groups
# =============================================================================
st, gid = rpc(A, "modak_create_group", p_name="  망원 러닝 모닥 ", p_description="주말 아침에 뛰어요",
              p_interest_slug="running", p_region="서울 마포구", p_member_limit=3)
check("A 가 모닥을 만든다 (정원 3)", st == 200 and isinstance(gid, str), f"{st} {gid}")

st, body = rpc(A, "modak_create_group", p_name="x", p_description=None,
               p_interest_slug="running", p_region="서울")
check("1자 이름은 CHECK 로 거부된다", st == 400, f"{st} {str(body)[:60]}")

st, body = rpc(A, "modak_create_group", p_name="이상한 모닥", p_description=None,
               p_interest_slug="nope", p_region="서울")
check("없는 관심사로 만들면 22023 invalid_interest", is_err(st, body, "invalid_interest", "22023"),
      f"{st} {str(body)[:60]}")

st, body = rpc(ANON, "modak_create_group", p_name="익명 모닥", p_description=None,
               p_interest_slug="running", p_region="서울")
check("anon 은 모닥을 못 만든다", is_denied(st, body), f"{st}")

st, row = group_row(ANON, gid)
check("anon 이 둘러보기로 모닥을 본다 (관심사 이름 · 모닥지기 · 멤버 수 1 · is_member false)",
      row is not None and row["name"] == "망원 러닝 모닥" and row["interest_label"] == "러닝"
      and row["owner_nickname"] == f"A{suffix}" and row["member_count"] == 1
      and row["is_member"] is False and row["my_role"] is None,
      f"{st} {str(row)[:160]}")

st, rows = get(ANON, f"modak_groups?select=id&id=eq.{gid}")
check("anon 이 기반 테이블에서도 모닥을 본다", st == 200 and len(rows) == 1, f"{st}")

st, row = group_row(A, gid)
check("A 에게 is_member true · my_role owner", row and row["is_member"] is True
      and row["my_role"] == "owner", str(row)[:120])

for label, path in (("멤버 보기", f"modak_members_with_profile?select={MEMBER_COLS}&group_id=eq.{gid}"),
                    ("멤버 표", f"modak_group_members?select=user_id&group_id=eq.{gid}"),
                    ("메시지 보기", f"modak_messages_visible?select={MESSAGE_COLS}&group_id=eq.{gid}"),
                    ("메시지 표", f"modak_messages?select=id&group_id=eq.{gid}"),
                    ("불 지피기 보기", f"modak_events_with_stats?select={EVENT_COLS}&group_id=eq.{gid}")):
    st, rows = get(B, path)
    check(f"비멤버 B 는 {label}에서 0행", st == 200 and rows == [], f"{st} {str(rows)[:60]}")
    st, rows = get(ANON, path)
    check(f"anon 은 {label}을 못 읽는다", is_denied(st, rows), f"{st} {str(rows)[:60]}")

st, rows = get(B, f"modak_group_bans?select=user_id")
check("modak_group_bans 는 아무도 못 읽는다", is_denied(st, rows), f"{st}")

st, body = call("POST", "/rest/v1/modak_group_members", B, {"group_id": gid, "user_id": b_id})
check("멤버 직접 insert 는 거부된다 (RPC 로만)", is_denied(st, body), f"{st} {str(body)[:60]}")

st, body = call("POST", "/rest/v1/modak_groups", B,
                {"name": "직접", "interest_slug": "running", "region": "서울"})
check("모닥 직접 insert 는 거부된다", is_denied(st, body), f"{st} {str(body)[:60]}")

st, body = rpc(B, "modak_join_group", p_group_id=gid)
check("B 가 곁에 앉는다", st in (200, 204), f"{st} {str(body)[:60]}")
st, body = rpc(B, "modak_join_group", p_group_id=gid)
check("이미 멤버면 다시 가입해도 그대로 (오류 없음)", st in (200, 204), f"{st} {str(body)[:60]}")

st, rows = get(B, f"modak_members_with_profile?select={MEMBER_COLS}&group_id=eq.{gid}&order=joined_at")
check("B 가 멤버 목록 2명을 본다 (닉네임 포함)",
      st == 200 and len(rows) == 2 and {r["nickname"] for r in rows} == {f"A{suffix}", f"B{suffix}"},
      f"{st} {str(rows)[:120]}")

st, body = rpc(C, "modak_join_group", p_group_id=gid)
check("C 가 곁에 앉는다 (3/3)", st in (200, 204), f"{st} {str(body)[:60]}")

st, body = rpc(D, "modak_join_group", p_group_id=gid)
check("정원이 차면 거부된다 (group_full)", is_err(st, body, "group_full"), f"{st} {str(body)[:80]}")

st, row = group_row(ANON, gid)
check("member_count 3", row and row["member_count"] == 3, str(row and row["member_count"]))

st, body = rpc(A, "modak_leave_group", p_group_id=gid)
check("모닥지기는 나갈 수 없다 (owner_cannot_leave)", is_err(st, body, "owner_cannot_leave"),
      f"{st} {str(body)[:80]}")

upd = dict(p_group_id=gid, p_name="바뀐 이름", p_description=None, p_interest_slug="running",
           p_region="서울 마포구", p_member_limit=3, p_cover_path=None)
st, body = rpc(B, "modak_update_group", **upd)
check("멤버 B 는 모닥을 고치지 못한다 (42501)", is_denied(st, body), f"{st} {str(body)[:80]}")
st, body = rpc(D, "modak_update_group", **upd)
check("비멤버 D 는 모닥을 고치지 못한다 (42501)", is_denied(st, body), f"{st} {str(body)[:80]}")
st, body = call("PATCH", f"/rest/v1/modak_groups?id=eq.{gid}", A, {"name": "직접"},
                {"Prefer": "return=representation"})
check("모닥지기라도 PATCH modak_groups 는 거부된다", is_denied(st, body), f"{st} {str(body)[:60]}")

st, body = rpc(A, "modak_update_group", **{**upd, "p_member_limit": 2})
check("정원을 현재 인원 아래로는 못 줄인다 (limit_below_members)",
      is_err(st, body, "limit_below_members"), f"{st} {str(body)[:80]}")

st, body = rpc(A, "modak_update_group", **{**upd, "p_cover_path": f"{uuid.uuid4()}/cover.webp"})
check("다른 모닥 폴더의 대표사진 경로는 거부된다 (22023 invalid_cover_path)",
      is_err(st, body, "invalid_cover_path", "22023"), f"{st} {str(body)[:80]}")

for bad in (f"{gid}/../{uuid.uuid4()}/cover.webp", f"{gid}/..", f"{gid}/a/cover.webp",
            f"{gid}/", f"{gid}cover.webp"):
    st, body = rpc(A, "modak_update_group", **{**upd, "p_cover_path": bad})
    check(f"내 폴더라도 '..' · 하위 폴더 · 빈 이름 경로는 거부된다 ({bad.replace(gid, '{id}')})",
          is_err(st, body, "invalid_cover_path", "22023"), f"{st} {str(body)[:80]}")

st, body = rpc(A, "modak_update_group", **{**upd, "p_member_limit": None})
check("정원 null 은 거부된다 (22023 invalid_member_limit)",
      is_err(st, body, "invalid_member_limit", "22023"), f"{st} {str(body)[:80]}")

st, body = rpc(A, "modak_update_group", **{**upd, "p_member_limit": 4,
                                             "p_cover_path": f"{gid}/cover.webp"})
st2, row = group_row(ANON, gid)
check("모닥지기가 고친다 (이름 · 정원 4 · 대표사진 경로)",
      st in (200, 204) and row and row["name"] == "바뀐 이름" and row["member_limit"] == 4
      and row["cover_path"] == f"{gid}/cover.webp", f"{st} {str(body)[:60]} {str(row)[:80]}")

# --- 대표사진 Storage -----------------------------------------------------------
WEBP = b"RIFF\x1a\x00\x00\x00WEBPVP8L\x0d\x00\x00\x00/\x00\x00\x00\x10\x07\x10\x11\x11\x88\x88\xfe\x07\x00"


def upload(token, path, data=WEBP, mime="image/webp"):
    return call("POST", f"/storage/v1/object/modak-group-covers/{path}", token,
                raw=data, content_type=mime, headers={"x-upsert": "true"})


st, body = upload(A, f"{gid}/cover.webp")
check("모닥지기가 대표사진을 올린다", st == 200, f"{st} {str(body)[:80]}")
st, body = upload(B, f"{gid}/cover.webp")
check("멤버 B 는 대표사진을 못 올린다", st in (400, 403), f"{st} {str(body)[:80]}")
st, body = upload(A, f"{uuid.uuid4()}/cover.webp")
check("모닥지기도 남의 폴더(없는 모닥)엔 못 올린다", st in (400, 403), f"{st} {str(body)[:80]}")
st, body = upload(A, f"{gid}/big.webp", data=WEBP + b"\x00" * 310_000)
check("300KB 를 넘는 사진은 버킷이 거부한다", st in (400, 413), f"{st} {str(body)[:80]}")
st, body = upload(A, f"{gid}/cover.png", mime="image/png")
check("png 는 버킷이 거부한다", st in (400, 415), f"{st} {str(body)[:80]}")
req = urllib.request.Request(f"{BASE}/storage/v1/object/public/modak-group-covers/{gid}/cover.webp")
try:
    with urllib.request.urlopen(req) as r:
        pub_status = r.status
except urllib.error.HTTPError as e:
    pub_status = e.code
check("대표사진은 공개 URL 로 읽힌다", pub_status == 200, f"{pub_status}")

# =============================================================================
# M3 chat
# =============================================================================
st, rows = messages(B, gid)
bodies = [r["body"] for r in rows]
check("시스템 메시지: 만들기 · 가입이 채팅에 남는다",
      "모닥에 불이 붙었어요" in bodies and f"B{suffix}님이 곁에 앉았어요" in bodies
      and all(r["sender_id"] is None for r in rows if r["kind"] == "system"),
      str(bodies)[:160])

st, body = call("POST", "/rest/v1/modak_messages", B, {"group_id": gid, "body": "안녕하세요 B 예요"},
                {"Prefer": "return=representation"})
b_msg = body[0]["id"] if st == 201 and body else None
check("멤버 B 가 메시지를 보낸다 (sender_id 는 DB 가 채운다)",
      st == 201 and body[0]["sender_id"] == b_id and body[0]["kind"] == "text",
      f"{st} {str(body)[:80]}")

st, body = call("POST", "/rest/v1/modak_messages", D, {"group_id": gid, "body": "끼어들기"})
check("비멤버 D 의 메시지 보내기는 거부된다", is_denied(st, body), f"{st} {str(body)[:60]}")

st, body = call("POST", "/rest/v1/modak_messages", B, {"group_id": gid, "body": "A 인 척", "sender_id": a_id})
check("남 이름(sender_id 위조)으로 보내기는 거부된다", is_denied(st, body), f"{st} {str(body)[:60]}")

st, body = call("POST", "/rest/v1/modak_messages", B, {"group_id": gid, "body": "가짜 공지", "kind": "system"})
check("system 메시지 직접 insert 는 거부된다", is_denied(st, body), f"{st} {str(body)[:60]}")

st, body = call("POST", "/rest/v1/modak_messages", B, {"group_id": gid, "body": "   "})
check("공백뿐인 메시지는 CHECK 로 거부된다", st == 400, f"{st} {str(body)[:60]}")
st, body = call("POST", "/rest/v1/modak_messages", B, {"group_id": gid, "body": "가" * 1001})
check("1001자 메시지는 CHECK 로 거부된다", st == 400, f"{st} {str(body)[:60]}")

st, body = call("PATCH", f"/rest/v1/modak_messages?id=eq.{b_msg}", B, {"body": "고침"},
                {"Prefer": "return=representation"})
check("메시지 PATCH 는 거부된다", is_denied(st, body), f"{st} {str(body)[:60]}")

st, rows = messages(C, gid)
check("C 가 B 의 메시지를 본다 (닉네임 포함)",
      any(r["id"] == b_msg and r["sender_nickname"] == f"B{suffix}" for r in rows), str(len(rows)))

st, body = call("POST", "/rest/v1/modak_messages", C, {"group_id": gid, "body": "C 예요"},
                {"Prefer": "return=representation"})
c_msg = body[0]["id"]
st, _ = call("POST", "/rest/v1/blocks", C, {"blocked_id": b_id})
st, rows = messages(C, gid)
check("C 가 B 를 차단하면 C 에게 B 의 메시지가 안 보인다",
      st == 200 and all(r["sender_id"] != b_id for r in rows) and len(rows) > 0, f"{st} {len(rows)}")
st, rows = messages(B, gid)
check("차단은 양방향 — B 에게도 C 의 메시지가 숨고 시스템 메시지는 남는다",
      all(r["id"] != c_msg for r in rows) and any(r["kind"] == "system" for r in rows), str(len(rows)))
st, rows = messages(A, gid)
check("차단과 무관한 A 는 B 의 메시지를 본다", any(r["id"] == b_msg for r in rows), str(len(rows)))
st, rows = get(C, f"modak_members_with_profile?select={MEMBER_COLS}&group_id=eq.{gid}&user_id=eq.{b_id}")
check("C 의 멤버 목록에 B 가 blocked_by_me true", rows and rows[0]["blocked_by_me"] is True, str(rows)[:80])
st, rows = get(A, f"modak_members_with_profile?select={MEMBER_COLS}&group_id=eq.{gid}&user_id=eq.{b_id}")
check("A 의 멤버 목록에서 B 는 blocked_by_me false", rows and rows[0]["blocked_by_me"] is False, str(rows)[:80])
call("DELETE", f"/rest/v1/blocks?blocked_id=eq.{b_id}", C)

st, ok = rpc(A, "modak_delete_message", p_message_id=b_msg)
check("남의 메시지는 못 지운다 (false)", st == 200 and ok is False, f"{st} {ok}")
st, body = call("POST", "/rest/v1/modak_messages", B, {"group_id": gid, "body": "지울 메시지"},
                {"Prefer": "return=representation"})
del_msg = body[0]["id"]
st, ok = rpc(B, "modak_delete_message", p_message_id=del_msg)
st2, rows = messages(A, gid)
check("내 메시지를 지우면 보기에서 빠진다", ok is True and all(r["id"] != del_msg for r in rows), f"{st} {ok}")

# last_read_at 은 열 GRANT 에서 빠져 있다 — 남의 읽음 시각은 물론 내 것도 API 로 못 읽는다.
for label, uid in (("남의", a_id), ("내", b_id)):
    st, rows = get(B, f"modak_group_members?select=last_read_at&group_id=eq.{gid}&user_id=eq.{uid}")
    check(f"멤버도 {label} last_read_at 을 직접 읽지 못한다 (열 GRANT)", is_denied(st, rows),
          f"{st} {str(rows)[:60]}")
st, rows = get(B, f"modak_group_members?group_id=eq.{gid}")
check("select=* 도 거부된다 (last_read_at 포함)", is_denied(st, rows), f"{st} {str(rows)[:60]}")
st, rows = get(B, f"modak_group_members?select=group_id,user_id,role,joined_at&group_id=eq.{gid}")
check("허용된 열(group_id · user_id · role · joined_at)은 읽힌다", st == 200 and len(rows) >= 2,
      f"{st} {str(rows)[:60]}")

def last_read(uid):
    return sql(f"select last_read_at from public.modak_group_members "
               f"where group_id = '{gid}' and user_id = '{uid}'")

before = last_read(b_id)
st, body = rpc(B, "modak_mark_read", p_group_id=gid)
after = last_read(b_id)
check("modak_mark_read 가 last_read_at 을 올린다", st in (200, 204) and after > before,
      f"{st} {before} → {after}")

# =============================================================================
# M4 events
# =============================================================================
st, e1 = make_event(B, gid, "토요일 아침 러닝", capacity=2)
check("멤버 B 가 불을 지핀다 (정원 2)", st == 200 and isinstance(e1, str), f"{st} {e1}")
st, row = event_row(B, e1)
check("연 사람은 자동 참여 (attendee_count 1 · attending_by_me true · host_nickname)",
      row and row["attendee_count"] == 1 and row["attending_by_me"] is True
      and row["host_nickname"] == f"B{suffix}", str(row)[:160])
st, rows = messages(A, gid)
check("시스템 메시지: 불 지피기", any(r["body"] == f"B{suffix}님이 불을 지폈어요: 토요일 아침 러닝" for r in rows),
      str([r["body"] for r in rows])[-120:])

st, body = make_event(D, gid, "비멤버 번개")
check("비멤버 D 는 불을 못 지핀다 (not_member)", is_err(st, body, "not_member"), f"{st} {str(body)[:80]}")
st, body = make_event(B, gid, "지난 번개", hours=-1)
check("지난 시각으로는 못 연다 (starts_in_past)", is_err(st, body, "starts_in_past"), f"{st} {str(body)[:80]}")
st, body = make_event(B, gid, "정원 1", capacity=1)
check("정원 1 은 CHECK 로 거부된다", st == 400, f"{st} {str(body)[:60]}")

st, body = rpc(D, "modak_attend_event", p_event_id=e1)
check("비멤버 D 는 참여 못 한다 (not_member)", is_err(st, body, "not_member"), f"{st} {str(body)[:80]}")
st, row = event_row(D, e1)
check("비멤버 D 는 불 지피기를 못 본다", row is None, str(row)[:60])
st, rows = get(D, f"modak_event_attendees?select=user_id&event_id=eq.{e1}")
check("비멤버 D 는 참여자도 못 본다", st == 200 and rows == [], f"{st} {rows}")

st, body = rpc(C, "modak_attend_event", p_event_id=e1)
check("C 가 참여한다 (2/2)", st in (200, 204), f"{st} {str(body)[:60]}")
st, body = rpc(A, "modak_attend_event", p_event_id=e1)
check("정원이 차면 참여가 거부된다 (event_full)", is_err(st, body, "event_full"), f"{st} {str(body)[:80]}")

st, body = rpc(C, "modak_cancel_event", p_event_id=e1)
check("연 사람도 모닥지기도 아닌 C 는 불을 못 끈다 (42501)", is_denied(st, body), f"{st} {str(body)[:80]}")

st, body = rpc(A, "modak_cancel_event", p_event_id=e1)
st2, row = event_row(B, e1)
check("모닥지기 A 는 남이 연 불을 끌 수 있다 (꺼진 불로 남는다)",
      st in (200, 204) and row and row["canceled_at"] is not None, f"{st} {str(body)[:60]}")
st, rows = messages(B, gid)
check("시스템 메시지: 불이 꺼졌어요", any(r["body"] == "불이 꺼졌어요: 토요일 아침 러닝" for r in rows), "")
st, body = rpc(A, "modak_attend_event", p_event_id=e1)
check("꺼진 불엔 참여 못 한다 (event_canceled)", is_err(st, body, "event_canceled"), f"{st} {str(body)[:80]}")

st, e2 = make_event(C, gid, "곧 시작할 불")
st, body = rpc(C, "modak_cancel_event", p_event_id=e2)
check("연 사람 C 는 자기 불을 끈다", st in (200, 204), f"{st} {str(body)[:60]}")

st, e3 = make_event(B, gid, "이미 시작한 불")
check("SQL 로 starts_at 을 과거로 옮긴다", move_to_past(e3), "")
st, body = rpc(C, "modak_attend_event", p_event_id=e3)
check("이미 시작한 불엔 참여 못 한다 (event_started)", is_err(st, body, "event_started"), f"{st} {str(body)[:80]}")
st, body = rpc(B, "modak_leave_event", p_event_id=e3)
check("이미 시작한 불은 참여 취소 못 한다 (event_started)", is_err(st, body, "event_started"), f"{st} {str(body)[:80]}")
st, body = rpc(B, "modak_cancel_event", p_event_id=e3)
check("이미 시작한 불은 끌 수 없다 (event_started)", is_err(st, body, "event_started"), f"{st} {str(body)[:80]}")

st, e4 = make_event(B, gid, "다음 주 러닝")
rpc(C, "modak_attend_event", p_event_id=e4)
st, body = rpc(C, "modak_leave_event", p_event_id=e4)
st2, row = event_row(C, e4)
check("참여 취소하면 attending_by_me false", st in (200, 204) and row and row["attending_by_me"] is False
      and row["attendee_count"] == 1, str(row)[:120])
rpc(C, "modak_attend_event", p_event_id=e4)

# 지난 불에 C 가 참여한 기록 — 나가도 남아야 한다.
st, e5 = make_event(B, gid, "지난주 러닝")
rpc(C, "modak_attend_event", p_event_id=e5)
move_to_past(e5)

st, body = call("POST", "/rest/v1/modak_event_attendees", D, {"event_id": e4, "user_id": d_id})
check("참여 직접 insert 는 거부된다 (RPC 로만)", is_denied(st, body), f"{st} {str(body)[:60]}")
st, body = call("PATCH", f"/rest/v1/modak_events?id=eq.{e4}", B, {"title": "직접"},
                {"Prefer": "return=representation"})
check("불 지피기 PATCH 는 거부된다", is_denied(st, body), f"{st} {str(body)[:60]}")

# --- 나가기 → 다가오는 참여 삭제 --------------------------------------------------------
st, body = rpc(C, "modak_leave_group", p_group_id=gid)
check("C 가 모닥을 나간다", st in (200, 204), f"{st} {str(body)[:60]}")
st, row = event_row(B, e4)
check("나가면 다가오는 불 참여가 지워진다", row and row["attendee_count"] == 1, str(row and row["attendee_count"]))
n = sql(f"select count(*) from public.modak_event_attendees where event_id = '{e5}' and user_id = '{c_id}'")
check("지난 불의 참여 기록은 남는다", n == "1", n)
st, rows = messages(A, gid)
check("시스템 메시지: 자리를 떠났어요", any(r["body"] == f"C{suffix}님이 자리를 떠났어요" for r in rows), "")
st, rows = messages(C, gid)
check("나간 C 는 채팅을 못 읽는다", rows == [], str(len(rows)))
st, body = rpc(C, "modak_leave_group", p_group_id=gid)
check("멤버가 아니면 나가기는 아무것도 안 한다", st in (200, 204), f"{st}")

# =============================================================================
# M5 safety — 신고
# =============================================================================
st, body = call("POST", "/rest/v1/modak_messages", A, {"group_id": gid, "body": "모닥지기 공지"},
                {"Prefer": "return=representation"})
a_msg = body[0]["id"]

st, body = call("POST", "/rest/v1/modak_reports", B,
                {"target_type": "message", "target_id": a_msg, "reason": "spam"})
check("멤버 B 가 메시지를 신고한다", st == 201, f"{st} {str(body)[:60]}")
st, body = call("POST", "/rest/v1/modak_reports", B,
                {"target_type": "message", "target_id": a_msg, "reason": "harassment"})
check("같은 대상 중복 신고는 23505(409) — 앱은 성공으로 본다",
      st == 409 and isinstance(body, dict) and body.get("code") == "23505", f"{st} {str(body)[:60]}")

st, body = call("POST", "/rest/v1/modak_reports", D,
                {"target_type": "message", "target_id": a_msg, "reason": "spam"})
check("비멤버의 메시지 신고는 거부된다 (not_member)", is_err(st, body, "not_member"), f"{st} {str(body)[:80]}")
st, body = call("POST", "/rest/v1/modak_reports", D,
                {"target_type": "event", "target_id": e4, "reason": "scam"})
check("비멤버의 불 지피기 신고는 거부된다 (not_member)", is_err(st, body, "not_member"), f"{st} {str(body)[:80]}")
st, body = call("POST", "/rest/v1/modak_reports", A,
                {"target_type": "message", "target_id": a_msg, "reason": "spam"})
check("내 메시지 신고는 거부된다 (cannot_report_self)", is_err(st, body, "cannot_report_self"),
      f"{st} {str(body)[:80]}")
st, body = call("POST", "/rest/v1/modak_reports", D,
                {"target_type": "user", "target_id": d_id, "reason": "spam"})
check("자기 자신 신고는 거부된다 (cannot_report_self)", is_err(st, body, "cannot_report_self"),
      f"{st} {str(body)[:80]}")
st, body = call("POST", "/rest/v1/modak_reports", D,
                {"target_type": "group", "target_id": gid, "reason": "other", "detail": "광고 모임 같아요"})
check("비멤버도 둘러본 모닥은 신고한다", st == 201, f"{st} {str(body)[:60]}")
st, body = call("POST", "/rest/v1/modak_reports", D,
                {"target_type": "user", "target_id": a_id, "reason": "other"})
check("'other' 는 상세가 없으면 CHECK 로 거부된다", st == 400, f"{st} {str(body)[:60]}")
st, body = call("POST", "/rest/v1/modak_reports", D,
                {"target_type": "group", "target_id": str(uuid.uuid4()), "reason": "spam"})
check("없는 대상 신고는 거부된다 (not_found)", is_err(st, body, "not_found"), f"{st} {str(body)[:80]}")
st, body = call("POST", "/rest/v1/modak_reports", D,
                {"target_type": "user", "target_id": a_id, "reason": "spam", "reporter_id": b_id})
check("reporter_id 위조 신고는 거부된다", is_denied(st, body), f"{st} {str(body)[:60]}")

st, rows = get(D, "modak_reports?select=id,target_type,reporter_id")
check("내 신고만 보인다 (D 는 1건)", st == 200 and len(rows) == 1 and rows[0]["reporter_id"] == d_id,
      f"{st} {str(rows)[:80]}")
st, rows = get(A, "modak_reports?select=id")
check("남의 신고는 못 읽는다 (A 는 0건)", st == 200 and rows == [], f"{st} {rows}")
st, rows = get(ANON, "modak_reports?select=id")
check("anon 은 신고를 못 읽는다", is_denied(st, rows), f"{st}")

# =============================================================================
# M2 내보내기 · 닫기
# =============================================================================
st, e6 = make_event(A, gid, "모닥지기 번개")
rpc(B, "modak_attend_event", p_event_id=e6)

st, body = rpc(B, "modak_kick_member", p_group_id=gid, p_user_id=a_id)
check("멤버는 내보내기를 못 한다 (42501)", is_denied(st, body), f"{st} {str(body)[:80]}")
st, body = rpc(A, "modak_kick_member", p_group_id=gid, p_user_id=a_id)
check("모닥지기는 자기 자신을 못 내보낸다 (cannot_kick_self)", is_err(st, body, "cannot_kick_self"),
      f"{st} {str(body)[:80]}")

st, body = rpc(A, "modak_kick_member", p_group_id=gid, p_user_id=b_id)
check("모닥지기가 B 를 내보낸다", st in (200, 204), f"{st} {str(body)[:80]}")
st, row = event_row(A, e6)
check("내보내면 다가오는 불 참여도 지워진다", row and row["attendee_count"] == 1, str(row and row["attendee_count"]))
st, row = event_row(A, e4)
check("B 가 연 다가오는 불의 B 참여도 지워진다 (host_id 는 남는다)",
      row and row["attendee_count"] == 0 and row["host_id"] == b_id, str(row)[:120])
st, rows = messages(A, gid)
check("시스템 메시지: 모닥을 떠났어요 (내보냈다고 드러내지 않는다)",
      any(r["body"] == f"B{suffix}님이 모닥을 떠났어요" for r in rows), "")
st, rows = messages(B, gid)
check("내보내진 B 는 채팅을 못 읽는다", rows == [], str(len(rows)))
st, body = rpc(B, "modak_join_group", p_group_id=gid)
check("내보내진 B 는 다시 못 들어온다 (banned)", is_err(st, body, "banned"), f"{st} {str(body)[:80]}")

st, body = rpc(C, "modak_join_group", p_group_id=gid)
check("스스로 나간 C 는 다시 들어온다", st in (200, 204), f"{st} {str(body)[:60]}")

st, body = rpc(B, "modak_close_group", p_group_id=gid)
check("모닥지기가 아니면 닫지 못한다 (42501)", is_denied(st, body), f"{st} {str(body)[:80]}")
st, body = rpc(A, "modak_close_group", p_group_id=gid)
check("모닥지기가 모닥을 닫는다", st in (200, 204), f"{st} {str(body)[:60]}")
st, row = group_row(ANON, gid)
check("닫힌 모닥은 둘러보기에서 빠진다", row is None, str(row)[:60])
st, row = group_row(D, gid)
check("닫힌 모닥은 비멤버에게도 안 보인다", row is None, str(row)[:60])
st, row = group_row(C, gid)
check("멤버 C 는 닫힌 모닥을 계속 본다 (deleted_at 채워짐)", row and row["deleted_at"] is not None, str(row)[:80])
st, body = call("POST", "/rest/v1/modak_messages", C, {"group_id": gid, "body": "닫힌 뒤"})
check("닫힌 모닥엔 메시지를 못 보낸다", is_denied(st, body), f"{st} {str(body)[:60]}")
st, body = rpc(D, "modak_join_group", p_group_id=gid)
check("닫힌 모닥엔 가입 못 한다 (group_closed)", is_err(st, body, "group_closed"), f"{st} {str(body)[:80]}")
st, body = make_event(C, gid, "닫힌 뒤 번개")
check("닫힌 모닥엔 불을 못 지핀다 (group_closed)", is_err(st, body, "group_closed"), f"{st} {str(body)[:80]}")
st, body = upload(A, f"{gid}/cover.webp")
check("닫힌 모닥엔 대표사진을 못 올린다", st in (400, 403), f"{st} {str(body)[:60]}")
st, body = call("DELETE", "/storage/v1/object/modak-group-covers", B, {"prefixes": [f"{gid}/cover.webp"]})
check("모닥지기가 아니면 대표사진을 못 지운다 (0건)", st == 200 and body == [], f"{st} {str(body)[:60]}")
st, body = call("DELETE", "/storage/v1/object/modak-group-covers", A, {"prefixes": [f"{gid}/cover.webp"]})
check("닫힌 모닥의 대표사진은 지울 수 있다 (고아 파일 방지)", st == 200 and len(body) == 1,
      f"{st} {str(body)[:60]}")

# =============================================================================
# 탈퇴(delete_account) — profiles cascade · owner_id set null
# =============================================================================
e_id, E = signup(f"E{suffix}")
users.append(e_id)
ready(E)
st, g2 = rpc(E, "modak_create_group", p_name="보드게임 모닥", p_description=None,
             p_interest_slug="boardgame", p_region="서울 성동구")
rpc(D, "modak_join_group", p_group_id=g2)
call("POST", "/rest/v1/modak_messages", E, {"group_id": g2, "body": "E 의 인사"})
st, body = rpc(E, "delete_account")
check("모닥지기 E 가 탈퇴한다 (delete_account)", st in (200, 204), f"{st} {str(body)[:80]}")
st, row = group_row(D, g2)
check("모닥지기가 탈퇴한 모닥은 남은 멤버에게 남고 owner_id 는 null",
      row and row["owner_id"] is None and row["member_count"] == 1, str(row)[:120])
st, row = group_row(ANON, g2)
check("모닥지기가 탈퇴한 모닥은 둘러보기에서 빠진다", row is None, str(row)[:60])
st, rows = messages(D, g2)
check("탈퇴한 사람의 메시지는 sender 가 null 로 남는다",
      any(r["body"] == "E 의 인사" and r["sender_id"] is None for r in rows), str(rows)[:120])
n = sql(f"select count(*) from public.modak_profiles where user_id = '{e_id}'")
check("탈퇴하면 modak_profiles 도 지워진다", n == "0", n)
st, body = rpc(D, "modak_join_group", p_group_id=g2)
check("모닥지기가 없는 모닥엔 이미 멤버면 그대로 (오류 없음)", st in (200, 204), f"{st}")

# --- 정리 ------------------------------------------------------------------------
for uid in (a_id, b_id, c_id, d_id):
    st, _ = call("DELETE", f"/auth/v1/admin/users/{uid}", SERVICE)
    check("테스트 사용자를 지운다", st == 200, f"{st}")
n = sql(f"select count(*) from public.modak_groups where id in ('{gid}', '{g2}') and owner_id is null")
check("탈퇴 뒤 모닥 행은 남고 owner_id 는 null", n == "2", n)
n = sql(f"select count(*) from public.modak_group_members where group_id in ('{gid}', '{g2}')")
check("탈퇴 cascade 로 멤버 행도 사라진다", n == "0", n)

print()
failed = [r for r in results if not r[0]]
print(f"{len(results) - len(failed)}/{len(results)} 통과")
for _, name, detail in failed:
    print(f"  FAILED: {name} — {detail}")
raise SystemExit(1 if failed else 0)
