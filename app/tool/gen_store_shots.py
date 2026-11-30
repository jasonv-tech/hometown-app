"""Compose App Store / Google Play marketing screenshots: each app capture
sits in a drawn phone frame on a brand gradient, with a big English headline
above. Produces three store sizes:
  - Apple iPhone 6.5"  1284×2778 (App Store, required)
  - Apple iPad 13"     2048×2732 (App Store iPad, required)
  - Google phone       1080×1920 (Play, 9:16)
plus the Play feature graphic (1024×500).

The source captures come from an Android device, so its status bar is cropped
off before framing (it doesn't match an iPhone); the drawn bezel supplies the
device look. Source: qa/shots/store_*.png (1080×2400, light mode, English).
Run: python3 app/tool/gen_store_shots.py
"""
import os

from PIL import Image, ImageDraw, ImageFont

ROOT = "/Users/abrahamcarriola/Documents/Github/wfskills_app"
SHOTS = ROOT + "/qa/shots"
OUT = ROOT + "/store_assets"
FONTS = ROOT + "/app/assets/fonts"

# Android status-bar height to crop off the 1080×2400 captures (px).
STATUS_BAR_PX = 66

# Brand palette (design system).
INK_TOP = (17, 24, 28)
INK_BOTTOM = (10, 10, 11)
TEAL = (20, 184, 166)
WHITE = (245, 245, 245)
MUTED = (165, 180, 185)

# capture file -> (headline, subtitle). Wording is benefit-led and avoids the
# word "AI" (uses "smart"/neutral) so it never reads as off-putting tech.
# Mix of contractor and consumer surfaces.
PANELS = [
    # 1 — contractor home (lead = the value prop at a glance)
    ("store_01_dashboard", "Run your day\nat a glance", "Today's jobs, earnings, and quick actions"),
    # 2 — the estimator (the standout feature: photo/description → priced quote)
    ("store_09_estimate", "Quote any job\nin seconds", "Real-time Home Depot material prices"),
    # 3 — job detail
    ("store_04_jobdetail", "Every job,\nfully handled", "Call, text, navigate, and bill in one tap"),
    # 4 — jobs list
    ("store_03_jobs", "Track every\njob's status", "Scheduled, in progress, done"),
    # 5 — invoices
    ("store_08_invoices", "Get paid\nfaster", "See what's outstanding, send in seconds"),
    # 6 — contractor calendar
    ("store_07_calendar", "Your week,\norganized", "A clean calendar that fills itself"),
    # 7 — consumer: book a local pro (chat concierge)
    ("store_06_booking", "Book a trusted\nlocal pro", "Describe the job, get matched fast"),
    # 8 — consumer: browse by category
    ("store_05_search", "Help for anything\naround the house", "Cleaning, plumbing, electrical, and more"),
]

# iPad panels use REAL tablet-proportion captures (1536×2048) so the App Store
# shows the genuine tablet layout, not a scaled-up phone (which Apple rejects).
IPAD_PANELS = [
    ("ipad_01_dashboard", "Run your business\nfrom one screen", "Jobs, earnings, and quick actions"),
    ("ipad_08_invoices", "Get paid faster", "Track what's outstanding, send in seconds"),
    ("ipad_03_jobs", "Every job, tracked", "Scheduled, in progress, done"),
]

# Status bar to crop from the 1536-wide tablet captures (px).
IPAD_STATUS_BAR_PX = 40


def font(name, size):
    return ImageFont.truetype(f"{FONTS}/{name}", size)


def gradient(w, h):
    im = Image.new("RGB", (w, h))
    px = im.load()
    for y in range(h):
        t = y / (h - 1)
        c = tuple(int(INK_TOP[i] + (INK_BOTTOM[i] - INK_TOP[i]) * t) for i in range(3))
        for x in range(w):
            px[x, y] = c
    return im


def _rounded_mask(size, radius, ss=4):
    """An antialiased rounded-rect alpha mask: draw at ss× then downsample so
    the corners are smooth instead of stair-stepped."""
    w, h = size
    big = Image.new("L", (w * ss, h * ss), 0)
    ImageDraw.Draw(big).rounded_rectangle(
        [0, 0, w * ss - 1, h * ss - 1], radius=radius * ss, fill=255
    )
    return big.resize((w, h), Image.LANCZOS)


def phone_frame(shot, target_w):
    """Scale a screenshot into a rounded dark phone bezel of width target_w.
    Corners are supersampled for smooth (non-pixelated) edges."""
    bezel = max(10, target_w // 28)
    radius = target_w // 9
    inner_w = target_w - bezel * 2
    scale = inner_w / shot.width
    inner_h = int(shot.height * scale)
    screen = shot.resize((inner_w, inner_h), Image.LANCZOS).convert("RGBA")
    # Antialiased screen-corner mask.
    sr = radius - bezel // 2
    smask = _rounded_mask((inner_w, inner_h), sr)
    screen.putalpha(smask)

    frame_w, frame_h = target_w, inner_h + bezel * 2
    # Antialiased bezel body.
    body = Image.new("RGBA", (frame_w, frame_h), (0, 0, 0, 0))
    bmask = _rounded_mask((frame_w, frame_h), radius)
    fill = Image.new("RGBA", (frame_w, frame_h), (20, 20, 22, 255))
    body = Image.composite(fill, body, bmask)
    body.alpha_composite(screen, (bezel, bezel))
    return body


def compose(shot_name, headline, subtitle, canvas_w, canvas_h, out_path,
            frame_frac=0.82):
    bg = gradient(canvas_w, canvas_h).convert("RGBA")
    d = ImageDraw.Draw(bg)
    # Type scales with width but caps near the phone size so the iPad's wide
    # canvas doesn't blow the headline up.
    tw = min(canvas_w, 1320)
    pad = int(canvas_w * 0.08)
    h_font = font("Geist-Bold.ttf", int(tw * 0.092))
    s_font = font("Geist-Medium.ttf", int(tw * 0.038))

    y = int(canvas_h * 0.06)
    for line in headline.split("\n"):
        d.text((pad, y), line, font=h_font, fill=WHITE)
        y += int(h_font.size * 1.06)
    y += int(h_font.size * 0.22)
    d.text((pad, y), subtitle, font=s_font, fill=TEAL)
    y += int(s_font.size * 1.8)

    shot = Image.open(f"{SHOTS}/{shot_name}.png").convert("RGBA")
    # Crop the Android status bar off the top — it doesn't match an iPhone, and
    # the drawn bezel provides the device chrome. ~66px at this capture height.
    shot = shot.crop((0, STATUS_BAR_PX, shot.width, shot.height))
    frame_w = int(canvas_w * frame_frac)
    frame = phone_frame(shot, frame_w)
    # place phone, clipped at the bottom edge for a "rising" feel
    fx = (canvas_w - frame.width) // 2
    fy = y
    if fy + frame.height < canvas_h:
        fy = canvas_h - frame.height + int(frame.height * 0.04)
    bg.alpha_composite(frame, (fx, fy))

    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    bg.convert("RGB").save(out_path, quality=92)


def compose_ipad(shot_name, headline, subtitle, out_path):
    """iPad 2048×2732: a real tablet-proportion capture in a landscape-ish
    rounded bezel, centered on the brand gradient under a headline. Uses the
    genuine tablet layout (Apple rejects scaled-up phone screenshots)."""
    canvas_w, canvas_h = 2048, 2732
    bg = gradient(canvas_w, canvas_h).convert("RGBA")
    d = ImageDraw.Draw(bg)
    pad = int(canvas_w * 0.07)
    h_font = font("Geist-Bold.ttf", int(canvas_w * 0.058))
    s_font = font("Geist-Medium.ttf", int(canvas_w * 0.026))
    y = int(canvas_h * 0.05)
    for line in headline.split("\n"):
        d.text((pad, y), line, font=h_font, fill=WHITE)
        y += int(h_font.size * 1.08)
    y += int(h_font.size * 0.18)
    d.text((pad, y), subtitle, font=s_font, fill=TEAL)
    y += int(s_font.size * 2.0)

    shot = Image.open(f"{SHOTS}/{shot_name}.png").convert("RGBA")
    shot = shot.crop((0, IPAD_STATUS_BAR_PX, shot.width, shot.height))
    # Frame the tablet capture in a dark bezel, sized to fit the canvas width.
    frame = phone_frame(shot, int(canvas_w * 0.80))
    fx = (canvas_w - frame.width) // 2
    fy = y
    if fy + frame.height < canvas_h:
        fy = canvas_h - frame.height + int(frame.height * 0.04)
    bg.alpha_composite(frame, (fx, fy))
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    bg.convert("RGB").save(out_path, quality=92)


def feature_graphic():
    """Play feature graphic 1024×500: wordmark-ish headline + brand bg."""
    w, h = 1024, 500
    bg = gradient(w, h).convert("RGBA")
    d = ImageDraw.Draw(bg)
    title = font("Geist-Bold.ttf", 64)
    sub = font("Geist-Medium.ttf", 30)
    d.text((64, 150), "Hometown Workforce", font=title, fill=WHITE)
    d.text((66, 240), "The pocket toolkit for home-service pros", font=sub, fill=TEAL)
    # brand mark on the right
    try:
        mark = Image.open(ROOT + "/app/assets/images/brand_icon.png").convert("RGBA")
        m = mark.resize((220, 220), Image.LANCZOS)
        bg.alpha_composite(m, (w - 280, h // 2 - 110))
    except OSError:
        pass
    os.makedirs(OUT + "/google", exist_ok=True)
    bg.convert("RGB").save(OUT + "/google/feature_graphic.png", quality=92)


def main():
    for i, (name, head, sub) in enumerate(PANELS, 1):
        n = f"{i:02d}"
        # Apple iPhone 6.5" — 1284×2778 (App Store, required).
        compose(name, head, sub, 1284, 2778, f"{OUT}/apple/6.5/{n}_{name}.png")
        # Google phone — 1080×1920 (Play, 9:16).
        compose(name, head, sub, 1080, 1920, f"{OUT}/google/phone/{n}_{name}.png")
    # Apple iPad 13" — 2048×2732 from REAL tablet-proportion captures.
    for i, (name, head, sub) in enumerate(IPAD_PANELS, 1):
        compose_ipad(name, head, sub, f"{OUT}/apple/ipad13/{i:02d}_{name}.png")
    feature_graphic()
    # contact sheet preview (downscaled — safe to open).
    previews = [
        Image.open(f"{OUT}/apple/6.5/0{i}_{PANELS[i-1][0]}.png").resize((300, 652))
        for i in range(1, 5)
    ]
    sheet = Image.new("RGB", (300 * 4 + 50, 672), (24, 24, 27))
    for i, p in enumerate(previews):
        sheet.paste(p, (10 + i * 310, 10))
    sheet.save(ROOT + "/app/tool/store_preview.png")
    print("OK store assets in", OUT)


if __name__ == "__main__":
    main()
