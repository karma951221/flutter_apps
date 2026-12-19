"""번역 스파이크 — 사진 → 자르기 · 줄이기 → 벤더 스트리밍 → JSONL 파싱, 구간별 시간 · 토큰 · 재현율을 잰다.

설계: docs/superpowers/specs/2026-12-17-walk-photo-translate-design.md §5 · §6 · §10-1.
앱(Dart)과 같은 지시(system_prompt.md) · 같은 JSONL 규칙을 쓴다. 시간은 이 컨테이너 망 기준이라
폰 · 로밍과 다르다 — 모델 사이 비교와 첫 항목 · 전체 시간의 비율을 본다.

키: ANTHROPIC_API_KEY · OPENAI_API_KEY (SDK 기본 경로). 키 값은 출력하지 않는다.

    python3 spike.py --images <dir> [--truth <dir>/truth.json] \
        --run anthropic:claude-haiku-5-5 --run anthropic:claude-sonnet-5-5 --run openai:<model> \
        [--max-side 1568] [--quality 85] [--reading on|off] [--target ko] [--repeat 1] [--out results.jsonl]
"""

import argparse
import base64
import io
import json
import re
import statistics
import sys
import time
from dataclasses import asdict, dataclass, field
from pathlib import Path

from PIL import Image, ImageOps

HERE = Path(__file__).parent
SYSTEM = (HERE / "system_prompt.md").read_text()

LANG_NAMES = {"ko": "Korean", "en": "English", "ja": "Japanese"}


# --- 사진 준비 (앱 §6: EXIF 회전 굽기 → 비율 사각형으로 자르기 → 긴 변 줄이기 → JPEG) ------------


def prepare(path: Path, rect: list[float] | None, max_side: int, quality: int) -> tuple[bytes, dict]:
    t0 = time.perf_counter()
    img = ImageOps.exif_transpose(Image.open(path)).convert("RGB")
    if rect:
        w, h = img.size
        l, t, r, b = rect
        img = img.crop((int(l * w), int(t * h), int(r * w), int(b * h)))
    img.thumbnail((max_side, max_side), Image.LANCZOS)
    buf = io.BytesIO()
    img.save(buf, "JPEG", quality=quality)
    data = buf.getvalue()
    return data, {
        "prep_ms": round((time.perf_counter() - t0) * 1000),
        "bytes": len(data),
        "size": img.size,
        "est_image_tokens": round(img.size[0] * img.size[1] / 750),
    }


def tail(target: str, reading: bool) -> str:
    lang = LANG_NAMES.get(target, target)
    # D13: 대상 언어가 한국어면 한글 발음, 아니면 로마자(병음 · 로마지).
    if not reading:
        read = 'Omit the "read" field.'
    elif target == "ko":
        read = ('Reading rule: write "read" in Hangul as the source is pronounced locally '
                '(e.g. 牛肉麵 -> 뉴러우몐, 小籠包 -> 샤오룽바오, 唐揚げ -> 가라아게), no tone marks or romanization.')
    else:
        read = 'Reading rule: write "read" in romanization (pinyin with tone marks for Chinese, romaji for Japanese).'

    return f"Target language: {lang} ({target}). {read}"


# --- JSONL 파서 (앱 파서와 같은 규칙: 펜스 · 머리말 · 깨진 줄 · 모르는 t 는 건너뜀) --------------------


@dataclass
class Parsed:
    meta: dict | None = None
    items: list = field(default_factory=list)
    texts: list = field(default_factory=list)
    sections: list = field(default_factory=list)
    special: str | None = None  # same | none
    ended: bool = False
    skipped: int = 0


_DECODER = json.JSONDecoder()


def feed_line(p: Parsed, line: str) -> str | None:
    """한 줄을 읽는다. 규칙을 어기고 한 줄에 객체를 붙여 써도(`{…}{…}`) 차례로 읽는다.
    돌려주는 값은 그 줄의 마지막으로 받아들인 t."""
    line = line.strip()
    if not line or line.startswith("```"):
        return None
    last = None
    pos = 0
    while pos < len(line):
        try:
            obj, end = _DECODER.raw_decode(line, pos)
        except json.JSONDecodeError:
            p.skipped += 1
            return last
        t = _accept(p, obj)
        if t == "item" and last != "item":
            last = "item"
        elif t and last is None:
            last = t
        pos = end
        while pos < len(line) and line[pos] in " ,\t":
            pos += 1
    return last


def _accept(p: Parsed, obj) -> str | None:
    if not isinstance(obj, dict):
        p.skipped += 1
        return None
    t = obj.get("t")
    if t == "meta":
        p.meta = obj
    elif t == "item" and obj.get("orig") and obj.get("tr"):
        p.items.append(obj)
    elif t == "text" and obj.get("orig") and obj.get("tr"):
        p.texts.append(obj)
    elif t == "section" and obj.get("orig"):
        p.sections.append(obj)
    elif t in ("same", "none"):
        p.special = t
    elif t == "end":
        p.ended = True
    else:
        p.skipped += 1
        return None
    return t


def outcome(p: Parsed, stop: str) -> str:
    if p.items or p.texts:
        return "done" if p.ended and stop not in ("max_tokens", "refusal") else "partial"
    if p.special:
        return p.special
    return "failed"


# --- 벤더 스트림: 글 조각을 내보낸다 ----------------------------------------------------------------


def stream_anthropic(model: str, image: bytes, user_tail: str, usage: dict, max_tokens: int):
    import anthropic

    client = anthropic.Anthropic(base_url="https://api.anthropic.com")
    # 생각 끄기: Haiku 5.5 는 disabled(effort medium 이하), Sonnet 5.5 는 between_tools(도구가 없으니 생각 없음).
    thinking = {"type": "between_tools"} if "sonnet-5-5" in model else {"type": "disabled"}
    with client.messages.stream(
        model=model,
        max_tokens=max_tokens,
        system=[{"type": "text", "text": SYSTEM, "cache_control": {"type": "ephemeral"}}],
        thinking=thinking,
        messages=[
            {
                "role": "user",
                "content": [
                    {
                        "type": "image",
                        "source": {
                            "type": "base64",
                            "media_type": "image/jpeg",
                            "data": base64.standard_b64encode(image).decode(),
                        },
                    },
                    {"type": "text", "text": user_tail},
                ],
            }
        ],
    ) as stream:
        for text in stream.text_stream:
            yield text
        final = stream.get_final_message()
    u = final.usage
    usage.update(
        input=u.input_tokens,
        output=u.output_tokens,
        cache_read=getattr(u, "cache_read_input_tokens", 0) or 0,
        cache_write=getattr(u, "cache_creation_input_tokens", 0) or 0,
        stop=final.stop_reason,
    )


def stream_openai(model: str, image: bytes, user_tail: str, usage: dict, max_tokens: int):
    import openai

    client = openai.OpenAI(base_url="https://api.openai.com/v1")
    url = "data:image/jpeg;base64," + base64.standard_b64encode(image).decode()
    with client.responses.stream(
        model=model,
        max_output_tokens=max_tokens,
        instructions=SYSTEM,
        input=[
            {
                "role": "user",
                "content": [
                    {"type": "input_image", "image_url": url, "detail": "high"},
                    {"type": "input_text", "text": user_tail},
                ],
            }
        ],
    ) as stream:
        for event in stream:
            if event.type == "response.output_text.delta":
                yield event.delta
        final = stream.get_final_response()
    u = final.usage
    usage.update(
        input=u.input_tokens,
        output=u.output_tokens,
        cache_read=getattr(getattr(u, "input_tokens_details", None), "cached_tokens", 0) or 0,
        cache_write=0,
        stop="max_tokens" if getattr(final, "incomplete_details", None) else "end_turn",
    )


def make_replay(directory: Path):
    """저장된 출력(<이미지 이름>.jsonl)을 작은 조각으로 흘린다 — 키 없이 파서 · 채점을 점검한다.
    시간 · 토큰은 의미 없다. `--run replay:<dir>`."""

    def stream_replay(model: str, image: bytes, user_tail: str, usage: dict, max_tokens: int, *, name: str):
        text = (directory / (Path(name).stem + ".jsonl")).read_text()
        for i in range(0, len(text), 17):  # 줄 경계와 어긋난 조각으로 쪼갠다
            yield text[i : i + 17]
        usage.update(input=0, output=0, cache_read=0, cache_write=0, stop="end_turn")

    return stream_replay


VENDORS = {"anthropic": stream_anthropic, "openai": stream_openai}


# --- 한 번 돌리기 -----------------------------------------------------------------------------


def run_one(vendor: str, model: str, path: Path, truth: dict | None, args) -> dict:
    rect = truth.get("rect") if truth else None
    image, prep = prepare(path, rect, args.max_side, args.quality)
    usage: dict = {}
    parsed = Parsed()
    buf = ""
    t0 = time.perf_counter()
    first_byte = first_item = None
    error = None
    try:
        if vendor == "replay":
            stream = make_replay(Path(model))(model, image, "", usage, args.max_tokens, name=path.name)
        else:
            stream = VENDORS[vendor](model, image, tail(args.target, args.reading == "on"), usage, args.max_tokens)
        for chunk in stream:
            if first_byte is None:
                first_byte = time.perf_counter() - t0
            buf += chunk
            while "\n" in buf:
                line, buf = buf.split("\n", 1)
                if feed_line(parsed, line) == "item" and first_item is None:
                    first_item = time.perf_counter() - t0
        if buf:
            feed_line(parsed, buf)
    except Exception as e:  # noqa: BLE001 — 스파이크: 실패도 한 줄 결과로 남긴다
        error = f"{type(e).__name__}: {str(e)[:200]}"
    total = time.perf_counter() - t0

    recall = price_ok = None
    if truth and truth.get("items"):
        want = [i["orig"] for i in truth["items"]]
        got = {re.sub(r"\s", "", i["orig"]) for i in parsed.items}
        hit = [w for w in want if w in got]
        recall = round(len(hit) / len(want), 3)
        prices = {re.sub(r"\s", "", i["orig"]): re.sub(r"\D", "", i.get("price", "")) for i in parsed.items}
        ok = sum(1 for i in truth["items"] if prices.get(i["orig"]) == i["price"])
        price_ok = round(ok / len(truth["items"]), 3)

    return {
        "image": path.name,
        "vendor": vendor,
        "model": model,
        "max_side": args.max_side,
        "reading": args.reading,
        **prep,
        "first_byte_s": round(first_byte, 2) if first_byte else None,
        "first_item_s": round(first_item, 2) if first_item else None,
        "total_s": round(total, 2),
        **usage,
        "outcome": outcome(parsed, usage.get("stop", "")) if not error else "error",
        "src": (parsed.meta or {}).get("src"),
        "kind": (parsed.meta or {}).get("kind"),
        "items": len(parsed.items),
        "texts": len(parsed.texts),
        "skipped_lines": parsed.skipped,
        "recall": recall,
        "price_ok": price_ok,
        "error": error,
        "sample": parsed.items[:3],
    }


def summarize(rows: list[dict]) -> str:
    out = ["| 모델 | 해상도 | 읽기 | n | 첫 바이트 중앙 | 첫 항목 중앙 | 전체 중앙 | 전체 최대 | 입력 | 출력 | 재현율 | 가격 | 실패 |",
           "|---|---|---|---|---|---|---|---|---|---|---|---|---|"]
    keys = sorted({(r["vendor"], r["model"], r["max_side"], r["reading"]) for r in rows})
    for k in keys:
        rs = [r for r in rows if (r["vendor"], r["model"], r["max_side"], r["reading"]) == k]
        ok = [r for r in rs if r["outcome"] in ("done", "partial")]

        def med(f):
            v = [r[f] for r in ok if r.get(f) is not None]
            return f"{statistics.median(v):.2f}" if v else "-"

        def mx(f):
            v = [r[f] for r in ok if r.get(f) is not None]
            return f"{max(v):.2f}" if v else "-"

        def avg(f, nd=0):
            v = [r[f] for r in ok if r.get(f) is not None]
            return f"{statistics.mean(v):.{nd}f}" if v else "-"

        out.append(
            f"| {k[1]} | {k[2]} | {k[3]} | {len(rs)} | {med('first_byte_s')} | {med('first_item_s')} | {med('total_s')} | "
            f"{mx('total_s')} | {avg('input')} | {avg('output')} | {avg('recall', 2)} | {avg('price_ok', 2)} | {len(rs) - len(ok)} |"
        )
    return "\n".join(out)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--images", type=Path, required=True)
    ap.add_argument("--truth", type=Path)
    ap.add_argument("--run", action="append", required=True, help="vendor:model")
    ap.add_argument("--max-side", type=int, default=1568)
    ap.add_argument("--quality", type=int, default=85)
    ap.add_argument("--reading", choices=["on", "off"], default="on")
    ap.add_argument("--target", default="ko")
    ap.add_argument("--max-tokens", type=int, default=4000)
    ap.add_argument("--repeat", type=int, default=1)
    ap.add_argument("--out", type=Path, default=Path("results.jsonl"))
    ap.add_argument("--prep-only", action="store_true", help="네트워크 없이 자르기 · 줄이기만 잰다")
    args = ap.parse_args()

    truth = json.loads(args.truth.read_text()) if args.truth else {}
    images = sorted(p for p in args.images.iterdir() if p.suffix.lower() in (".jpg", ".jpeg", ".png"))
    if args.prep_only:
        for p in images:
            _, prep = prepare(p, truth.get(p.name, {}).get("rect"), args.max_side, args.quality)
            print(p.name, prep)
        return

    rows = []
    with args.out.open("a") as f:
        for spec in args.run:
            vendor, model = spec.split(":", 1)
            for _ in range(args.repeat):
                for p in images:
                    row = run_one(vendor, model, p, truth.get(p.name), args)
                    rows.append(row)
                    f.write(json.dumps(row, ensure_ascii=False) + "\n")
                    print(
                        f"{model:28} {p.name:28} {row['outcome']:7} first_item={row['first_item_s']} "
                        f"total={row['total_s']} items={row['items']} recall={row['recall']} {row['error'] or ''}",
                        file=sys.stderr,
                    )
    print(summarize(rows))


if __name__ == "__main__":
    main()
