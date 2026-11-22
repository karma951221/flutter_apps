#!/usr/bin/env python3
"""모닥 브랜드 PNG(런처 아이콘 · 스플래시)를 만든다.

SVG 도구(rsvg · magick · inkscape · cairosvg)가 없어 docs/brand/icon.svg 와
docs/brand/splash-first-frame.svg 의 도형을 PIL 로 그대로 다시 그린다. 원본 SVG 를 고치면
이 파일의 좌표도 같이 고친다. 4배로 그린 뒤 줄여 가장자리를 부드럽게 한다.

    python3 apps/modak/tool/render_brand_assets.py   (PIL 필요)
"""

from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
RES = ROOT / "android/app/src/main/res"
IOS = ROOT / "ios/Runner/Assets.xcassets"
SS = 4  # 슈퍼샘플링 배율

NAVY = "#26324D"
NIGHT = "#141A2A"
EMBER = "#F2762E"
CORE = "#FFC15E"
BACK_PERSON = "#D9B48A"
FRONT_PERSON = "#FFD9A8"
LOG_DARK = "#8A5A3C"
LOG_LIGHT = "#A8714D"


def rgba(hex_color, opacity=1.0):
    h = hex_color.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), round(255 * opacity))


def cubic(p0, p1, p2, p3, steps=48):
    pts = []
    for i in range(steps + 1):
        t = i / steps
        u = 1 - t
        pts.append((
            u**3 * p0[0] + 3 * u * u * t * p1[0] + 3 * u * t * t * p2[0] + t**3 * p3[0],
            u**3 * p0[1] + 3 * u * u * t * p1[1] + 3 * u * t * t * p2[1] + t**3 * p3[1],
        ))
    return pts


def quad(p0, p1, p2, steps=32):
    pts = []
    for i in range(steps + 1):
        t = i / steps
        u = 1 - t
        pts.append((
            u * u * p0[0] + 2 * u * t * p1[0] + t * t * p2[0],
            u * u * p0[1] + 2 * u * t * p1[1] + t * t * p2[1],
        ))
    return pts


class Canvas:
    """SVG 좌표(user unit)로 그리는 RGBA 캔버스. 도형마다 따로 그려 합성해 불투명도를 지킨다."""

    def __init__(self, width_px, height_px, scale, offset=(0.0, 0.0), background=None):
        self.w, self.h = width_px * SS, height_px * SS
        self.scale = scale * SS
        self.offset = (offset[0] * SS, offset[1] * SS)
        self.image = Image.new("RGBA", (self.w, self.h), rgba(background) if background else (0, 0, 0, 0))

    def _xy(self, p):
        return (self.offset[0] + p[0] * self.scale, self.offset[1] + p[1] * self.scale)

    def _layer(self, draw_fn):
        layer = Image.new("RGBA", (self.w, self.h), (0, 0, 0, 0))
        draw_fn(ImageDraw.Draw(layer))
        self.image = Image.alpha_composite(self.image, layer)

    def polygon(self, pts, color, opacity=1.0):
        self._layer(lambda d: d.polygon([self._xy(p) for p in pts], fill=rgba(color, opacity)))

    def circle(self, c, r, color, opacity=1.0):
        x, y = self._xy(c)
        rr = r * self.scale
        self._layer(lambda d: d.ellipse([x - rr, y - rr, x + rr, y + rr], fill=rgba(color, opacity)))

    def round_rect(self, x, y, w, h, rx, color):
        a, b = self._xy((x, y))
        c, d_ = self._xy((x + w, y + h))
        self._layer(lambda d: d.rounded_rectangle([a, b, c, d_], radius=rx * self.scale, fill=rgba(color)))

    def line(self, p0, p1, width, color):
        a, b = self._xy(p0), self._xy(p1)
        wpx = width * self.scale
        r = wpx / 2

        def draw(d):
            d.line([a, b], fill=rgba(color), width=round(wpx))
            for x, y in (a, b):  # stroke-linecap="round"
                d.ellipse([x - r, y - r, x + r, y + r], fill=rgba(color))

        self._layer(draw)

    def result(self, size=None):
        out = self.image.resize((self.w // SS, self.h // SS), Image.LANCZOS)
        return out if size is None else out.resize(size, Image.LANCZOS)


# ---- docs/brand/icon.svg (viewBox 160) -------------------------------------------------------

def flame(cv, dx=0.0, dy=0.0):
    """icon.svg 의 불꽃 두 겹(바깥 · 속)."""
    o = lambda x, y: (x + dx, y + dy)
    outer = cubic(o(80, 38), o(108, 72), o(106, 110), o(80, 113)) + cubic(o(80, 113), o(54, 110), o(52, 72), o(80, 38))
    inner = cubic(o(80, 76), o(93, 92), o(92, 110), o(80, 111)) + cubic(o(80, 111), o(68, 110), o(67, 92), o(80, 76))
    cv.polygon(outer, EMBER)
    cv.polygon(inner, CORE)


def person(cv, tx, ty, s, color):
    """<g transform="translate(tx,ty) scale(s)"> 머리 원 + 어깨(Q 곡선 두 개)."""
    t = lambda x, y: (tx + x * s, ty + y * s)
    cv.circle(t(0, -22), 8 * s, color)
    body = quad(t(-14, 0), t(-14, -14), t(0, -14)) + quad(t(0, -14), t(14, -14), t(14, 0))
    cv.polygon(body, color)


def icon_content(cv, with_background):
    if with_background:
        cv.round_rect(0, 0, 160, 160, 36, NAVY)
    cv.circle((80, 96), 52, EMBER, 0.14)
    flame(cv)
    person(cv, 40, 104, 0.8, BACK_PERSON)
    person(cv, 120, 104, 0.8, BACK_PERSON)
    person(cv, 24, 142, 1.15, FRONT_PERSON)
    person(cv, 136, 142, 1.15, FRONT_PERSON)


def full_icon(px, rounded=True):
    """원본 그대로(둥근 남색 판). iOS 는 투명이 안 되므로 판을 꽉 채운다."""
    cv = Canvas(px, px, px / 160, background=None if rounded else NAVY)
    icon_content(cv, with_background=rounded)
    return cv.result()


def adaptive_foreground(px):
    """적응형 아이콘 앞 겹 — 108dp 캔버스, 내용 160 단위를 60dp 로(안전 영역 66dp 원 안)."""
    content_dp = 60
    scale = px * content_dp / 108 / 160
    off = (px - 160 * scale) / 2
    cv = Canvas(px, px, scale, offset=(off, off))
    icon_content(cv, with_background=False)
    return cv.result()


# ---- docs/brand/splash-first-frame.svg (viewBox 200×356) ----------------------------------------
# 불꽃 + 장작만 잘라 가운데 놓는다(별은 화면 모서리 기준이라 비트맵 하나로 옮길 수 없다).

FIRE_BOX = (70, 120, 60, 90)  # x, y, w, h (SVG 단위)


def splash_fire(cv):
    cv.line((80, 202), (120, 191), 6, LOG_DARK)
    cv.line((80, 191), (120, 202), 6, LOG_LIGHT)
    outer = cubic((100, 128), (124, 156), (122, 190), (100, 193)) + cubic((100, 193), (78, 190), (76, 156), (100, 128))
    inner = cubic((100, 160), (111, 174), (110, 190), (100, 191)) + cubic((100, 191), (90, 190), (89, 174), (100, 160))
    cv.polygon(outer, EMBER)
    cv.polygon(inner, CORE)


def fire_image(width_px, height_px, units_per_px_scale, background=None):
    """FIRE_BOX 가운데를 캔버스 가운데에 맞춘다."""
    bx, by, bw, bh = FIRE_BOX
    s = units_per_px_scale
    off = (width_px / 2 - (bx + bw / 2) * s, height_px / 2 - (by + bh / 2) * s)
    cv = Canvas(width_px, height_px, s, offset=off, background=background)
    splash_fire(cv)
    return cv.result()


DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}


def main():
    for name, d in DENSITIES.items():
        mip = RES / f"mipmap-{name}"
        mip.mkdir(parents=True, exist_ok=True)
        full_icon(round(48 * d)).save(mip / "ic_launcher.png")
        adaptive_foreground(round(108 * d)).save(mip / "ic_launcher_foreground.png")

        draw = RES / f"drawable-{name}"
        draw.mkdir(parents=True, exist_ok=True)
        # Android 11 이하: 1 단위 = 2dp → 120×180dp.
        bw, bh = FIRE_BOX[2], FIRE_BOX[3]
        fire_image(round(bw * 2 * d), round(bh * 2 * d), 2 * d).save(draw / "splash_fire.png")
        # Android 12+: 240dp 아이콘 칸, 160dp 원 안에 보인다 → 1 단위 = 1.3dp.
        fire_image(round(240 * d), round(240 * d), 1.3 * d).save(draw / "splash_fire_android12.png")

    # iOS 앱 아이콘(불투명) · 실행 화면 이미지.
    appicon = IOS / "AppIcon.appiconset"
    for f in appicon.glob("Icon-App-*.png"):
        stem = f.stem.replace("Icon-App-", "")
        size, scale = stem.split("@")
        px = round(float(size.split("x")[0]) * int(scale.rstrip("x")))
        full_icon(px, rounded=False).convert("RGB").save(f)
    launch = IOS / "LaunchImage.imageset"
    for scale, name in ((1, "LaunchImage.png"), (2, "LaunchImage@2x.png"), (3, "LaunchImage@3x.png")):
        bw, bh = FIRE_BOX[2], FIRE_BOX[3]
        fire_image(round(bw * 2 * scale), round(bh * 2 * scale), 2 * scale).save(launch / name)


if __name__ == "__main__":
    main()
