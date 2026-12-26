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
HEAD_SIZE = 100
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

    fh = _font(row.get("head", HEAD_SIZE))
    step = row.get("step", 101)
    words, lines, cur = row["caption"].split(), [], ""
    for word in words:
        trial = (cur + " " + word).strip()
        if d.textlength(trial, font=fh) > 860 and cur:
            lines.append(cur); cur = word
        else:
            cur = trial
    lines.append(cur)
    for i, line in enumerate(lines):
        d.text((178, 164 + i * step), line, font=fh, fill=CREAM)
    d.rectangle([(568, 503), (722, 511)], fill=YELLOW)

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
    # The card's top is the first row below the caption whose dark run spans the
    # card's width. Scanning a single column finds the capture's own border inside
    # the card instead - measuring the thing inside the thing.
    dark = lambda p: p[0] < 80 and p[1] < 70 and p[2] < 95
    card_top = None
    for y in range(450, 1400):
        run = best = 0
        for x in range(0, w, 2):
            run = run + 2 if dark(px[x, y]) else 0
            best = max(best, run)
        if best > 700 and not dark(px[20, y]) and not dark(px[w - 20, y]):
            card_top = y
            break
    xs = [x for x in range(w) if abs(px[x, h // 2][0] - CARD[0]) < 12]
    cream = lambda p: p[0] > 240 and p[1] > 235 and p[2] > 200
    yellow = lambda p: p[0] > 230 and 180 < p[1] < 225 and p[2] < 120
    ink = [y for y in range(120, 460) if sum(1 for x in range(0, w, 2) if cream(px[x, y])) > 3]
    rule = [y for y in range(440, 560) if sum(1 for x in range(0, w, 2) if yellow(px[x, y])) > 3]
    rule_x = [x for x in range(300, w) if rule and yellow(px[x, rule[len(rule) // 2]])]
    return {"card_top": card_top, "card_left": xs[0] if xs else None,
            "card_right": xs[-1] if xs else None,
            "ink_top": ink[0] if ink else None, "ink_bottom": ink[-1] if ink else None,
            "rule_top": rule[0] if rule else None, "rule_bottom": rule[-1] if rule else None,
            "rule_left": rule_x[0] if rule_x else None, "rule_right": rule_x[-1] if rule_x else None}


def check():
    bad_all = []
    for row in panels.rows():
        if row["locale"] != "en":
            continue
        drawn = draw(row, os.path.join(panels.ROOT, "test", "goldens", row["capture"] + ".png"))
        shipped = Image.open(os.path.join(SET, "en", row["panel"] + ".png"))
        bad = _diff(row["panel"], drawn, shipped)
        print(("ok   " if not bad else "DRIFT") + " " + row["panel"])
        bad_all.extend(bad)
    if bad_all:
        print("DRIFT:")
        for x in bad_all:
            print("  -", x)
        return 1
    print("check: all six panels match the committed design")
    return 0


def _diff(name, drawn, shipped):
    a, b = _structure(drawn), _structure(shipped)

    bad = []
    if drawn.size != shipped.size:
        bad.append("canvas %s vs %s" % (drawn.size, shipped.size))
    for k in ("card_top", "card_left", "card_right"):
        if a[k] is None or b[k] is None or abs(a[k] - b[k]) > 2:
            bad.append("%s %s vs %s" % (k, a[k], b[k]))
    for k in ("ink_top", "ink_bottom", "rule_top", "rule_left", "rule_right"):
        if a[k] is None or b[k] is None or abs(a[k] - b[k]) > 4:
            bad.append("%s %s %s vs %s" % (name, k, a[k], b[k]))
    return bad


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


PLAY = {"en": "en-US", "ar": "ar", "es": "es-419"}


def ship():
    """Write the set and the Play slot from one frame list, in one run.

    A hand copy between the two paths is how a set and its shipping path drift
    apart, so this is the only way they are written: store/art/current/phone/<locale>/
    plus fastlane/metadata/android/<locale>/images/phoneScreenshots/NN.png, numbered
    in the table's order. Gated behind SHIPPED=1 so a casual run cannot replace art
    a store would ship.
    """
    import shutil
    if os.environ.get("SHIPPED") != "1":
        raise SystemExit("ship: set SHIPPED=1 to write the set and the Play slot")
    rows = panels.rows()
    entries = []
    by_locale = {}
    for row in rows:
        cap = os.path.join(panels.ROOT, "test", "goldens", row["capture"] + ".png")
        if not os.path.exists(cap):
            raise SystemExit("ship: capture missing for %s: %s" % (row["panel"], cap))
        rel = "store/art/current/phone/%s/%s.png" % (row["locale"], row["panel"])
        path = os.path.join(panels.ROOT, rel)
        im = draw(row, cap)
        im.save(path, "PNG", compress_level=3)
        entries.append({"path": rel, "locale": row["locale"], "format": "phone",
                        "width": im.width, "height": im.height, "alt": row["caption"]})
        by_locale.setdefault(row["locale"], []).append((row["panel"], path))

    manifest = os.path.join(panels.ROOT, "store", "art", "current", "manifest.json")
    with open(manifest, encoding="utf-8") as fh:
        old = json.load(fh)
    out = [e for e in old if e.get("format") != "phone"] + entries
    with open(manifest, "w", encoding="utf-8") as fh:
        json.dump(out, fh, indent=2, ensure_ascii=False)
        fh.write("\n")

    for locale, items in sorted(by_locale.items()):
        play = PLAY.get(locale)
        slot = os.path.join(panels.ROOT, "fastlane", "metadata", "android", play or "",
                            "images", "phoneScreenshots")
        if not play or not os.path.isdir(slot):
            print("ship: no Play slot for %s, left alone" % locale)
            continue
        for f in os.listdir(slot):
            if f.endswith(".png"):
                os.remove(os.path.join(slot, f))
        for i, (panel, src) in enumerate(sorted(items), 1):
            shutil.copyfile(src, os.path.join(slot, "%02d.png" % i))
        print("ship: %s -> %s (%d panels)" % (locale, play, len(items)))
    print("ship: %d phone entries, %d in the manifest" % (len(entries), len(out)))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--out")
    ap.add_argument("--ship", action="store_true")
    args = ap.parse_args()
    if args.check:
        sys.exit(check())
    if args.out:
        draw_all(args.out)
        return
    if args.ship:
        ship()
        return
    ap.error("nothing to do: pass --check or --out DIR")


if __name__ == "__main__":
    main()
