#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Draw satprep's store panels from panels.py.

    --check   redraw en 03_reading and compare its structure with the committed
              file: canvas, card rectangle, caption ink box. Refuses if the design
              has drifted. Nothing is written.
    --out D   draw every row under D, in the paths the table names, and write
              D/manifest.json from the rows themselves.

The design is measured from the committed panels, not invented: 1290x2796 canvas,
ground #2A1264 with a darker rule every 64px and a yellow margin line at x=124,
a yellow pill line, a cream headline in the app's own Almarai Bold, a 200x10 yellow
rule, then a cream card at (137,584)-(1154,2732) at radius 72 with an 8px #2B1B3D
stroke and the capture scaled inside it.

The caption comes from the manifest alt text through panels.rows(). This renderer
never holds a copy of the copy.
"""
import argparse
import json
import os
import sys

from PIL import Image, ImageDraw, ImageFont

import panels

W, H = 1290, 2796
GROUND = (42, 18, 100)
RULE = (33, 13, 82)
MARGIN_LINE = (242, 193, 78)
CREAM = (255, 246, 220)
CARD = (255, 251, 240)
STROKE = (43, 27, 61)
YELLOW = (252, 213, 84)

CARD_BOX = (137, 584, 1154, 2732)
CARD_RADIUS = 72
STROKE_W = 19
PILL_SIZE = 44
HEAD_SIZE = 96
FONT_DIR = os.path.join(panels.ROOT, "assets", "fonts", "almarai")
SET = os.path.join(panels.ROOT, "store", "art", "current", "phone")


def _font(size):
    path = os.path.join(FONT_DIR, "Almarai-Bold.ttf")
    return ImageFont.truetype(path, size)


def draw(row, capture_path):
    im = Image.new("RGB", (W, H), GROUND)
    d = ImageDraw.Draw(im)
    for y in range(0, H, 64):
        d.line([(0, y), (W, y)], fill=RULE, width=2)
    d.line([(124, 0), (124, H)], fill=MARGIN_LINE, width=3)

    if row["pill"]:
        f = _font(PILL_SIZE)
        tw = d.textlength(row["pill"], font=f)
        d.text(((W - tw) / 2, 46), row["pill"], font=f, fill=YELLOW)

    fh = _font(HEAD_SIZE)
    d.text((137, 120), row["caption"], font=fh, fill=CREAM)
    d.rectangle([(W / 2 - 100, 320), (W / 2 + 100, 330)], fill=YELLOW)

    card = Image.new("RGB", (CARD_BOX[2] - CARD_BOX[0], CARD_BOX[3] - CARD_BOX[1]), CARD)
    shot = Image.open(capture_path).convert("RGB")
    inner_w = card.width - 2 * 16
    inner_h = card.height - 2 * 16
    scale = min(inner_w / shot.width, inner_h / shot.height)
    shot = shot.resize((int(shot.width * scale), int(shot.height * scale)), Image.LANCZOS)
    card.paste(shot, ((card.width - shot.width) // 2, (card.height - shot.height) // 2))
    mask = Image.new("L", card.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, card.width - 1, card.height - 1],
                                           radius=CARD_RADIUS, fill=255)
    im.paste(card, (CARD_BOX[0], CARD_BOX[1]), mask)
    d.rounded_rectangle(CARD_BOX, radius=CARD_RADIUS, outline=STROKE, width=STROKE_W)
    return im


def _structure(im):
    """Card rectangle and caption ink box, measured from pixels."""
    px = im.convert("RGB").load()
    w, h = im.size
    ys = [y for y in range(h) if px[w // 2, y] != GROUND]
    card_top = next((y for y in range(h // 4, h) if abs(px[w // 2, y][0] - CARD[0]) < 12
                     and abs(px[w // 2, y][2] - CARD[2]) < 18), None)
    xs = [x for x in range(w) if abs(px[x, h // 2][0] - CARD[0]) < 12]
    ink = [y for y in range(40, 400)
           if any(px[x, y] != GROUND and px[x, y] != RULE for x in range(0, w, 2))]
    return {"card_top": card_top, "card_left": xs[0] if xs else None,
            "card_right": xs[-1] if xs else None,
            "ink_top": ink[0] if ink else None, "ink_bottom": ink[-1] if ink else None}


def check():
    row = next(r for r in panels.rows() if r["panel"] == "03_reading" and r["locale"] == "en")
    drawn = draw(row, os.path.join(panels.ROOT, "test", "goldens", row["capture"] + ".png"))
    shipped = Image.open(os.path.join(SET, "en", "03_reading.png"))
    a, b = _structure(drawn), _structure(shipped)
    print("drawn  ", a)
    print("shipped", b)
    bad = []
    if drawn.size != shipped.size:
        bad.append("canvas %s vs %s" % (drawn.size, shipped.size))
    for k in ("card_top", "card_left", "card_right"):
        if a[k] is None or b[k] is None or abs(a[k] - b[k]) > 2:
            bad.append("%s %s vs %s" % (k, a[k], b[k]))
    for k in ("ink_top", "ink_bottom"):
        if a[k] is None or b[k] is None or abs(a[k] - b[k]) > 24:
            bad.append("%s %s vs %s" % (k, a[k], b[k]))
    if bad:
        print("DRIFT:")
        for x in bad:
            print("  -", x)
        return 1
    print("check: design matches the committed panel")
    return 0


def draw_all(out):
    rows = panels.rows()
    entries = []
    for row in rows:
        cap = os.path.join(panels.ROOT, "test", "goldens", row["capture"] + ".png")
        if not os.path.exists(cap):
            raise SystemExit("render: capture missing for %s: %s" % (row["panel"], cap))
        path = os.path.join(out, "phone", row["locale"], row["panel"] + ".png")
        os.makedirs(os.path.dirname(path), exist_ok=True)
        im = draw(row, cap)
        im.save(path, "PNG", compress_level=3)
        entries.append({"path": os.path.relpath(path, os.path.dirname(out)),
                        "locale": row["locale"], "format": "phone",
                        "width": im.width, "height": im.height, "alt": row["caption"]})
        print("wrote", path)
    with open(os.path.join(out, "manifest.json"), "w", encoding="utf-8") as fh:
        json.dump(entries, fh, indent=2, ensure_ascii=False)
        fh.write("\n")
    print("wrote manifest with %d entries" % len(entries))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--out")
    args = ap.parse_args()
    if args.check:
        sys.exit(check())
    if args.out:
        draw_all(args.out)
        return
    ap.error("nothing to do: pass --check or --out DIR")


if __name__ == "__main__":
    main()
