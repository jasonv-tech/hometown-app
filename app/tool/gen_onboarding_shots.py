#!/usr/bin/env python3
"""Prepare onboarding tour screenshots: crop the OS status bar off raw device
captures and write clean content PNGs into the app's onboarding asset folder,
under the exact names the tour slides expect.

The phone frame (bezel + shadow + glow) is drawn at runtime by the Flutter
`PhoneFramedShot` widget, so this script only needs to produce a clean,
status-bar-free screenshot of the screen content. Pure PIL (same toolchain as
gen_tracking_shot.py / gen_app_icons.py).

Usage:
  1. Capture each screen on-device (ideally with the app in English), e.g.:
       adb exec-out screencap -p > /tmp/pro_availability.png
  2. Map raw captures to slide slots in SLIDES below (or drop files named
     <slot>_raw.png into qa/shots/onboarding_src/).
  3. python3 app/tool/gen_onboarding_shots.py
     → writes app/assets/images/onboarding/<slot>.png

Re-run any time screenshots change; assets are overwritten in place.
"""

from __future__ import annotations

import os
import sys
from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SRC_DIR = os.path.join(ROOT, "qa", "shots", "onboarding_src")
OUT_DIR = os.path.join(ROOT, "app", "assets", "images", "onboarding")

# Slide slot -> source screenshot under qa/shots/. Swap the right-hand paths for
# fresh English captures as they're taken. A slot with no existing source is
# skipped (the widget shows a branded placeholder until the asset lands).
SLIDES = {
    "pro_availability": "qa/shots/465_agenda.png",
    "pro_sms": "qa/shots/202_inbox.png",
    "pro_estimate": "qa/shots/103_booking_final.png",
    "pro_materials": "qa/shots/25_estimator.png",
    "pro_refer": None,  # no good capture yet — leave to runtime placeholder
    "consumer_estimate": "qa/shots/102_booking_redesigned.png",
    "consumer_browse": "qa/shots/220_feed_tab.png",
}

# moto g85: 1080x2400, the OS status bar is ~74px tall.
STATUS_BAR_H = 74


def prepare(src_path: str, out_path: str) -> bool:
    if not os.path.exists(src_path):
        print(f"  skip (missing): {src_path}")
        return False
    im = Image.open(src_path).convert("RGB")
    w, h = im.size
    # Crop the OS status bar so only app content shows inside the frame.
    bar = STATUS_BAR_H if h > STATUS_BAR_H * 4 else 0
    content = im.crop((0, bar, w, h))
    content.save(out_path, "PNG")
    print(f"  wrote {out_path} ({content.size[0]}x{content.size[1]})")
    return True


def main() -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    wrote = 0
    for slot, src in SLIDES.items():
        out = os.path.join(OUT_DIR, f"{slot}.png")
        # Prefer an explicit override in onboarding_src/<slot>_raw.png.
        override = os.path.join(SRC_DIR, f"{slot}_raw.png")
        chosen = override if os.path.exists(override) else (
            os.path.join(ROOT, src) if src else None
        )
        if chosen is None:
            print(f"  skip (no source): {slot}")
            continue
        if prepare(chosen, out):
            wrote += 1
    print(f"done: {wrote}/{len(SLIDES)} slide assets written to {OUT_DIR}")
    if wrote == 0:
        print("(no sources found — slides render the branded placeholder)")
        sys.exit(0)


if __name__ == "__main__":
    main()
