"""JSONL 파서 · 끝 판정 점검(설계 §5 표). 키 · 네트워크 없이 돈다.

    python3 test_parser.py
"""

import spike

META = '{"t":"meta","src":"zh-Hant","kind":"menu","title":""}'
ITEM = '{"t":"item","orig":"牛肉麵","read":"niú ròu miàn","tr":"우육면","desc":"","price":"180"}'
END = '{"t":"end","note":""}'


def run(lines: list[str], stop: str = "end_turn", chunk: int = 7) -> tuple[spike.Parsed, str]:
    """실제 스트림처럼 줄 경계와 어긋난 조각으로 넣는다."""
    p = spike.Parsed()
    text = "\n".join(lines)
    buf = ""
    for i in range(0, len(text), chunk):
        buf += text[i : i + chunk]
        while "\n" in buf:
            line, buf = buf.split("\n", 1)
            spike.feed_line(p, line)
    if buf:
        spike.feed_line(p, buf)
    return p, spike.outcome(p, stop)


CASES = [
    ("정상", [META, ITEM, END], "end_turn", "done", 1),
    ("코드펜스 · 머리말", ["Here is the translation:", "```jsonl", META, ITEM, END, "```"], "end_turn", "done", 1),
    ("end 없이 끊김", [META, ITEM, '{"t":"item","orig":"滷'], "end_turn", "partial", 1),
    ("출력 상한", [META, ITEM], "max_tokens", "partial", 1),
    ("상한인데 end 까지 옴", [META, ITEM, END], "max_tokens", "partial", 1),
    ("거절", [META, ITEM], "refusal", "partial", 1),
    ("같은 언어", [META, '{"t":"same"}'], "end_turn", "same", 0),
    ("글자 없음", [META, '{"t":"none","reason":"글자가 없어요"}'], "end_turn", "none", 0),
    ("아무것도 없음", [], "end_turn", "failed", 0),
    ("meta 만", [META, END], "end_turn", "failed", 0),
    ("모르는 t · 깨진 줄", [META, '{"t":"zzz"}', "not json", "[1,2]", ITEM, END], "end_turn", "done", 1),
    ("tr 빠진 항목은 버림", [META, '{"t":"item","orig":"牛肉麵"}', END], "end_turn", "failed", 0),
    ("문자열 안 따옴표 이스케이프", [META, '{"t":"text","orig":"「本日」","tr":"\\"오늘\\" 한정"}', END], "end_turn", "done", 0),
    ("한 줄에 두 객체(규칙 위반)도 읽음", [META, ITEM + ITEM, END], "end_turn", "done", 2),
    ("객체 뒤 깨진 꼬리", [META, ITEM + " trailing", END], "end_turn", "done", 1),
    ("섹션 머리 · 통화", ['{"t":"meta","src":"zh-Hant","kind":"menu","title":"","cur":"TWD"}', '{"t":"section","orig":"麵食類","tr":"면 요리"}', ITEM, END], "end_turn", "done", 1),
    ("CRLF 줄바꿈", [META + "\r", ITEM + "\r", END + "\r"], "end_turn", "done", 1),
]


def main() -> None:
    bad = 0
    for name, lines, stop, want, want_items in CASES:
        p, got = run(lines, stop)
        ok = got == want and len(p.items) == want_items
        bad += not ok
        print(f"{'ok ' if ok else 'BAD'} {name:28} -> {got:8} items={len(p.items)} skipped={p.skipped}"
              + ("" if ok else f"   (기대 {want}, items={want_items})"))
    raise SystemExit(1 if bad else 0)


if __name__ == "__main__":
    main()
