"""번역 스파이크용 합성 메뉴 사진을 만든다(실제 사진이 오기 전 하네스 점검용).

글자를 그린 메뉴판을 기울이고 · 흐리고 · 잡음을 넣어 큰 '사진' 안에 놓는다.
정답(truth.json)과 사각형(0~1 비율)을 함께 쓴다. 실제 사진의 정확도를 대신하지는 않는다.

    python3 make_samples.py <out_dir>
"""

import json
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

FONT = "/usr/share/fonts/truetype/wqy/wqy-zenhei.ttc"

MENUS = {
    "tw_noodle": {
        "src": "zh-Hant",
        "title": "麵食類",
        "items": [
            ("牛肉麵", "180"), ("紅燒牛肉湯麵", "200"), ("滷肉飯", "45"),
            ("雞肉飯", "50"), ("餛飩湯", "60"), ("炸醬麵", "80"),
            ("麻醬麵", "70"), ("酸辣湯", "40"), ("燙青菜", "40"),
            ("滷蛋", "15"), ("豬腳飯", "120"), ("排骨飯", "110"),
            ("蚵仔煎", "75"), ("大腸麵線", "65"), ("珍珠奶茶", "55"),
        ],
        "notice": "本店不收信用卡",
    },
    "tw_breakfast": {
        "src": "zh-Hant",
        "title": "早餐",
        "items": [
            ("蛋餅", "30"), ("鹹豆漿", "35"), ("甜豆漿", "25"),
            ("飯糰", "40"), ("燒餅油條", "45"), ("蘿蔔糕", "35"),
            ("小籠包", "90"), ("煎餃", "60"),
        ],
        "notice": "內用請先付款",
    },
    "cn_simple": {
        "src": "zh-Hans",
        "title": "家常菜",
        "items": [
            ("宫保鸡丁", "38"), ("鱼香肉丝", "32"), ("麻婆豆腐", "22"),
            ("回锅肉", "36"), ("西红柿炒鸡蛋", "18"), ("干煸四季豆", "24"),
        ],
        "notice": "米饭免费续",
    },
    "jp_izakaya": {
        "src": "ja",
        "title": "おしながき",
        "items": [
            ("焼き鳥盛り合わせ", "880"), ("枝豆", "380"), ("唐揚げ", "580"),
            ("だし巻き卵", "480"), ("刺身三点盛り", "1280"), ("お茶漬け", "450"),
        ],
        "notice": "お通し代300円をいただきます",
    },
}


def render_menu(menu: dict, small: bool) -> Image.Image:
    size = 30 if small else 46
    font = ImageFont.truetype(FONT, size)
    head = ImageFont.truetype(FONT, int(size * 1.4))
    line_h = int(size * 1.7)
    w = size * 16
    h = line_h * (len(menu["items"]) + 4)
    img = Image.new("RGB", (w, h), (245, 238, 220))
    d = ImageDraw.Draw(img)
    y = size // 2
    d.text((size, y), menu["title"], font=head, fill=(120, 20, 20))
    y += int(line_h * 1.4)
    for name, price in menu["items"]:
        d.text((size, y), name, font=font, fill=(30, 30, 30))
        d.text((w - size * 4, y), price, font=font, fill=(30, 30, 30))
        y += line_h
    d.text((size, y + size // 2), menu["notice"], font=font, fill=(90, 90, 90))
    return img


def to_photo(menu_img: Image.Image, rnd: random.Random, blur: float, small: bool) -> tuple[Image.Image, list[float]]:
    """4:3 '사진'(4000×3000) 안에 기울여 놓고(small 이면 멀리서 찍은 듯 작게), 메뉴를 감싸는 사각형을 0~1 비율로 돌려준다."""
    W, H = 4000, 3000
    bg = Image.new("RGB", (W, H), (rnd.randint(60, 110),) * 3)
    scale = min(W * 0.7 / menu_img.width, H * 0.85 / menu_img.height) * (0.45 if small else 1.0)
    m = menu_img.resize((int(menu_img.width * scale), int(menu_img.height * scale)))
    m = m.rotate(rnd.uniform(-6, 6), expand=True, fillcolor=bg.getpixel((0, 0)))
    x = (W - m.width) // 2 + rnd.randint(-150, 150)
    y = (H - m.height) // 2 + rnd.randint(-100, 100)
    bg.paste(m, (x, y))
    if blur:
        bg = bg.filter(ImageFilter.GaussianBlur(blur))
    noise = Image.effect_noise((W, H), 18).convert("RGB")
    bg = Image.blend(bg, noise, 0.06)
    pad = 40
    rect = [(x - pad) / W, (y - pad) / H, (x + m.width + pad) / W, (y + m.height + pad) / H]
    return bg, [max(0.0, min(1.0, v)) for v in rect]


def main() -> None:
    out = Path(sys.argv[1])
    out.mkdir(parents=True, exist_ok=True)
    rnd = random.Random(7)
    truth = {}
    variants = [("", False, 0.0), ("_small_blur", True, 2.2)]
    for key, menu in MENUS.items():
        for suffix, small, blur in variants:
            name = f"{key}{suffix}.jpg"
            photo, rect = to_photo(render_menu(menu, small), rnd, blur, small)
            photo.save(out / name, quality=90)
            truth[name] = {
                "src": menu["src"],
                "rect": rect,
                "items": [{"orig": n, "price": p} for n, p in menu["items"]],
            }
    (out / "truth.json").write_text(json.dumps(truth, ensure_ascii=False, indent=1))
    print(f"{len(truth)} images -> {out}")


if __name__ == "__main__":
    main()
