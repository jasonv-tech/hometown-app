#!/usr/bin/env python3
"""Compose a professional marketing shot of the live-tracking (Uber-style)
feature from a raw device screenshot.

Pipeline mirrors gen_store_shots.py / gen_app_icons.py: pure PIL, brand palette
from app/lib/core/theme/app_colors.dart, Geist fonts from app/assets/fonts.

It (1) crops the device status bar off the raw shot and paints a clean minimal
one, (2) nests the screen inside a rounded dark device frame with a subtle
shadow, (3) lays it on the brand gradient (consumer indigo -> ink), and (4) sets
an English headline + subline. Output is a single high-res PNG ready to share.
"""

from __future__ import annotations

import os
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
FONTS = os.path.join(ROOT, "app", "assets", "fonts")
SRC = os.path.join(ROOT, "qa", "shots", "506_tracking_en.png")
OUT = os.path.join(ROOT, "qa", "shots", "tracking_uber_pro.png")

# Brand palette (app_colors.dart)
INK = (10, 10, 11)            # canvasDark #0A0A0B
INDIGO = (79, 70, 229)        # consumerAccent #4F46E5
INDIGO_DEEP = (30, 27, 95)    # darkened indigo for the gradient floor
WHITE = (250, 250, 250)       # inkDark
MUTED = (161, 161, 170)       # inkMutedDark
FRAME = (22, 22, 26)          # device bezel
FRAME_EDGE = (44, 44, 52)


def font(name: str, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(os.path.join(FONTS, name), size)


def rounded_mask(size: tuple[int, int], radius: int) -> Image.Image:
    m = Image.new("L", size, 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, size[0] - 1, size[1] - 1],
                                        radius=radius, fill=255)
    return m


def vertical_gradient(size: tuple[int, int], top: tuple, bot: tuple) -> Image.Image:
    w, h = size
    base = Image.new("RGB", (1, h))
    px = base.load()
    for y in range(h):
        t = y / max(1, h - 1)
        px[0, y] = tuple(int(top[i] + (bot[i] - top[i]) * t) for i in range(3))
    return base.resize((w, h))


def clean_status_bar(width: int, height: int) -> Image.Image:
    """A minimal brand status bar: time left, signal/wifi/battery glyphs right."""
    bar = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    d = ImageDraw.Draw(bar)
    f = font("Geist-SemiBold.ttf", int(height * 0.42))
    d.text((int(width * 0.06), height // 2), "9:41", font=f, fill=WHITE,
           anchor="lm")
    # Simple right-side glyph cluster (signal bars, wifi arc, battery).
    x = width - int(width * 0.06)
    bh = int(height * 0.34)
    # battery
    bw = int(bh * 1.9)
    by = height // 2 - bh // 2
    d.rounded_rectangle([x - bw, by, x, by + bh], radius=int(bh * 0.22),
                        outline=WHITE, width=3)
    d.rounded_rectangle([x - bw + 3, by + 3, x - bw + 3 + int(bw * 0.7),
                         by + bh - 3], radius=int(bh * 0.15), fill=WHITE)
    d.rounded_rectangle([x + 2, by + bh // 3, x + 5, by + 2 * bh // 3],
                        radius=2, fill=WHITE)
    # wifi (three rising bars as a clean stand-in)
    wx = x - bw - int(width * 0.05)
    for i in range(3):
        bar_h = int(bh * (0.4 + i * 0.3))
        d.rounded_rectangle([wx + i * 10, by + bh - bar_h, wx + i * 10 + 6,
                             by + bh], radius=2, fill=WHITE)
    return bar


def main() -> None:
    shot = Image.open(SRC).convert("RGB")
    sw, sh = shot.size  # 1080 x 2400

    # 1) Crop the device status bar (top ~70px on this device) and repaint clean.
    bar_h = 74
    body = shot.crop((0, bar_h, sw, sh))
    clean_bar = Image.new("RGB", (sw, bar_h), INK)
    clean_bar.paste(clean_status_bar(sw, bar_h),
                    (0, 0), clean_status_bar(sw, bar_h))
    screen = Image.new("RGB", (sw, sh), INK)
    screen.paste(clean_bar, (0, 0))
    screen.paste(body, (0, bar_h))

    # 2) Device frame: round the screen, wrap a bezel around it.
    scr_radius = 54
    screen.putalpha(rounded_mask((sw, sh), scr_radius))

    bezel = 26
    fw, fh = sw + bezel * 2, sh + bezel * 2
    frame = Image.new("RGBA", (fw, fh), (0, 0, 0, 0))
    fr_radius = scr_radius + bezel
    ImageDraw.Draw(frame).rounded_rectangle([0, 0, fw - 1, fh - 1],
                                            radius=fr_radius, fill=FRAME + (255,))
    ImageDraw.Draw(frame).rounded_rectangle([0, 0, fw - 1, fh - 1],
                                            radius=fr_radius,
                                            outline=FRAME_EDGE + (255,), width=3)
    frame.alpha_composite(screen, (bezel, bezel))

    # 3) Canvas + brand gradient.
    pad_x = 150
    head_h = 560
    foot_h = 150
    cw = fw + pad_x * 2
    ch = fh + head_h + foot_h
    canvas = vertical_gradient((cw, ch), INDIGO_DEEP, INK).convert("RGBA")
    # A soft indigo glow behind the headline.
    glow = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([cw // 2 - 520, -260, cw // 2 + 520, 360],
               fill=INDIGO + (120,))
    glow = glow.filter(ImageFilter.GaussianBlur(140))
    canvas.alpha_composite(glow)

    # Drop shadow under the device.
    shadow = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(
        [pad_x + 18, head_h + 30, pad_x + fw + 18, head_h + fh + 30],
        radius=fr_radius, fill=(0, 0, 0, 170))
    shadow = shadow.filter(ImageFilter.GaussianBlur(48))
    canvas.alpha_composite(shadow)
    canvas.alpha_composite(frame, (pad_x, head_h))

    # 4) Headline + subline.
    d = ImageDraw.Draw(canvas)
    h_font = font("Geist-Bold.ttf", 104)
    s_font = font("Geist-Medium.ttf", 50)
    # eyebrow pill
    eb_font = font("Geist-SemiBold.ttf", 40)
    eb = "LIVE TRACKING"
    eb_box = d.textbbox((0, 0), eb, font=eb_font)
    ebw = eb_box[2] - eb_box[0]
    pill_w, pill_h = ebw + 64, 78
    pill_x = cw // 2 - pill_w // 2
    pill_y = 120
    d.rounded_rectangle([pill_x, pill_y, pill_x + pill_w, pill_y + pill_h],
                        radius=pill_h // 2, fill=INDIGO + (60,),
                        outline=INDIGO + (255,), width=3)
    d.text((cw // 2, pill_y + pill_h // 2), eb, font=eb_font, fill=WHITE,
           anchor="mm")

    d.text((cw // 2, 268), "Track your pro", font=h_font, fill=WHITE,
           anchor="mm")
    d.text((cw // 2, 372), "in real time", font=h_font, fill=WHITE,
           anchor="mm")
    d.text((cw // 2, 470),
           "Live route and ETA — just like rideshare.",
           font=s_font, fill=MUTED, anchor="mm")

    canvas.convert("RGB").save(OUT, "PNG")
    print("wrote", OUT, canvas.size)


if __name__ == "__main__":
    main()
