"""Generate the full launcher icon set for Hometown Workforce.

Source: the legacy 1024px brand icon (teal tile, white house+chat glyph,
orange wrench) from the previous Quasar app. The glyph is extracted and
re-dressed in the 2026 dark-first treatment chosen for the brand:
ink gradient background, white glyph, single teal accent on the wrench.

Outputs:
- Android adaptive: foreground / monochrome / background PNGs per density +
  mipmap-anydpi-v26/ic_launcher.xml
- Android legacy: ic_launcher.png per density (rounded tile)
- iOS: full-bleed opaque set per Contents.json
- Preview contact sheet at app/tool/icon_preview.png
"""
import json
import os

from PIL import Image, ImageDraw, ImageFilter

SRC = "/Users/abrahamcarriola/Documents/Otros/Trabajo/Proyectos externos/Hometown/Codings/wfskills_quasar_app/src-cordova/res/ios/1024.png"
APP = "/Users/abrahamcarriola/Documents/Github/wfskills_app/app"
RES = APP + "/android/app/src/main/res"
IOS = APP + "/ios/Runner/Assets.xcassets/AppIcon.appiconset"

# Brand treatment (variant B): design-system inks + bright teal accent.
INK_TOP = (27, 27, 30)        # surface1Dark
INK_BOTTOM = (10, 10, 11)     # canvasDark
ACCENT = (20, 184, 166)       # teal accent for the wrench

src = Image.open(SRC).convert("RGBA")
W, H = src.size
assert (W, H) == (1024, 1024)
px = src.load()

# ---- 1. Extract the glyph ------------------------------------------------
# The tile has large rounded corners: flood-fill the outside from the four
# corners, erode, and only test pixels inside that mask. Teal has R <= ~14;
# the glyph (white/orange) has R >= ~240; ramp the antialiased edge.
flood = src.convert("RGB")
for corner in [(0, 0), (W - 1, 0), (0, H - 1), (W - 1, H - 1)]:
    ImageDraw.floodfill(flood, corner, (255, 0, 255), thresh=40)
fp = flood.load()
tile_mask = Image.new("L", (W, H), 0)
tm = tile_mask.load()
for y in range(H):
    for x in range(W):
        if fp[x, y] != (255, 0, 255):
            tm[x, y] = 255
tile_mask = tile_mask.filter(ImageFilter.MinFilter(25))  # erode ~12px
tm = tile_mask.load()

glyph = Image.new("RGBA", (W, H), (0, 0, 0, 0))
gp = glyph.load()
for y in range(H):
    for x in range(W):
        if tm[x, y] != 255:
            continue
        r, g, b, a = px[x, y]
        alpha = max(0, min(255, int((r - 40) * 255 / 160)))
        if alpha:
            gp[x, y] = (r, g, b, alpha)
glyph = glyph.crop(glyph.getbbox())
gw, gh = glyph.size
assert gw > 300 and gh > 300, "glyph extraction failed"

# ---- 2. Re-dress the glyph: white body, teal wrench ----------------------
def _is_orange(r, g, b):
    return r > 150 and b < 140 and (r - b) > 60

branded = glyph.copy()
bp = branded.load()
for y in range(gh):
    for x in range(gw):
        r, g, b, a = bp[x, y]
        if a == 0:
            continue
        if _is_orange(r, g, b):
            # Keep a hint of the source shading so the wrench reads 3D.
            lum = min(1.0, 0.7 + 0.3 * ((r + g + b) / 765) / 0.6)
            bp[x, y] = (
                int(ACCENT[0] * lum),
                int(ACCENT[1] * lum),
                int(ACCENT[2] * lum),
                a,
            )
        else:
            bp[x, y] = (255, 255, 255, a)

def gradient(size):
    """Diagonal ink gradient."""
    im = Image.new("RGB", (size, size))
    p = im.load()
    for y in range(size):
        for x in range(size):
            t = (x + y) / (2 * (size - 1))
            p[x, y] = tuple(
                int(INK_TOP[i] + (INK_BOTTOM[i] - INK_TOP[i]) * t)
                for i in range(3)
            )
    return im

def paste_glyph(canvas, scale, white=False):
    """Center the branded glyph; max dimension = scale * canvas size."""
    s = canvas.size[0]
    target = int(s * scale)
    f = target / max(gw, gh)
    g = branded.resize(
        (max(1, int(gw * f)), max(1, int(gh * f))), Image.LANCZOS
    )
    if white:
        alpha = g.getchannel("A")
        g = Image.merge("RGBA", [alpha.point(lambda _: 255)] * 3 + [alpha])
    canvas.paste(g, ((s - g.size[0]) // 2, (s - g.size[1]) // 2), g)
    return canvas

# ---- 3. Android adaptive layers ------------------------------------------
DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}
GLYPH_IN_TILE = 0.68  # glyph proportion inside full-bleed tiles

for d, mult in DENSITIES.items():
    s = int(108 * mult)
    folder = f"{RES}/mipmap-{d}"
    os.makedirs(folder, exist_ok=True)
    # foreground: glyph at the 56/108 square keyline
    fg = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    paste_glyph(fg, 56 / 108).save(f"{folder}/ic_launcher_foreground.png")
    # monochrome: white glyph, same geometry
    mono = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    paste_glyph(mono, 56 / 108, white=True).save(
        f"{folder}/ic_launcher_monochrome.png")
    # background: ink gradient
    gradient(s).save(f"{folder}/ic_launcher_background.png")

    # legacy: rounded ink tile + glyph, 48dp, rendered at 4x for clean AA
    ls = int(48 * mult)
    big = ls * 4
    tile = gradient(big).convert("RGBA")
    mask = Image.new("L", (big, big), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, big - 1, big - 1], radius=int(big * 0.225), fill=255)
    tile.putalpha(mask)
    paste_glyph(tile, GLYPH_IN_TILE)
    tile.resize((ls, ls), Image.LANCZOS).save(f"{folder}/ic_launcher.png")

os.makedirs(f"{RES}/mipmap-anydpi-v26", exist_ok=True)
with open(f"{RES}/mipmap-anydpi-v26/ic_launcher.xml", "w") as f:
    f.write("""<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome"/>
</adaptive-icon>
""")

# ---- 4. iOS full-bleed set ------------------------------------------------
master = gradient(1024).convert("RGBA")
paste_glyph(master, GLYPH_IN_TILE)
master = master.convert("RGB")  # opaque, no alpha channel (App Store rule)

with open(f"{IOS}/Contents.json") as f:
    manifest = json.load(f)
for entry in manifest["images"]:
    size = float(entry["size"].split("x")[0])
    scale = int(entry["scale"].rstrip("x"))
    pxs = int(size * scale)
    master.resize((pxs, pxs), Image.LANCZOS).save(f"{IOS}/{entry['filename']}")

# ---- 5. Preview sheet ------------------------------------------------------
sheet = Image.new("RGB", (4 * 216 + 50, 256), (250, 250, 249))
fg = Image.open(f"{RES}/mipmap-xhdpi/ic_launcher_foreground.png")
bg = Image.open(f"{RES}/mipmap-xhdpi/ic_launcher_background.png").convert(
    "RGBA")
adaptive = bg.copy()
adaptive.paste(fg, (0, 0), fg)
circle = Image.new("L", (216, 216), 0)
ImageDraw.Draw(circle).ellipse([10, 10, 206, 206], fill=255)
adaptive.putalpha(circle)
mono = Image.open(f"{RES}/mipmap-xhdpi/ic_launcher_monochrome.png")
mono_bg = Image.new("RGBA", (216, 216), (244, 244, 245, 255))
tinted = Image.merge(
    "RGBA",
    [mono.getchannel("A").point(lambda v, c=c: int(v * c / 255))
     for c in (15, 118, 110)] + [mono.getchannel("A")],
)
mono_bg.paste(tinted, (0, 0), tinted)
mono_bg.putalpha(circle)
legacy = Image.open(f"{RES}/mipmap-xxxhdpi/ic_launcher.png").resize(
    (216, 216))
ios_prev = master.resize((216, 216))
for i, im in enumerate([adaptive, mono_bg, legacy, ios_prev]):
    sheet.paste(im.convert("RGBA"), (10 + i * 216 + i * 10, 20),
                im.convert("RGBA"))
sheet.save(APP + "/tool/icon_preview.png")
print("OK — assets regenerated, preview at app/tool/icon_preview.png")
