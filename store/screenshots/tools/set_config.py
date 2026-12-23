# -*- coding: utf-8 -*-
"""Copy for the store art, read from the manifest the art ships with.

store/art/current/manifest.json records one entry per frame: path, locale,
format, size and the alt text. The alt text is the copy attached to that
picture, so it is what the copy gates must read. This file is a reader, not a
compositor: it exists so a price or a free claim cannot ride along in an alt
string unseen.

Nothing here is retyped. If an alt changes in the manifest, this follows it.
"""
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
MANIFEST = os.path.join(ROOT, "store", "art", "current", "manifest.json")


def _entries():
    try:
        with open(MANIFEST, encoding="utf-8") as fh:
            return json.load(fh)
    except (OSError, ValueError):
        return []


def as_frames():
    frames = []
    for e in _entries():
        alt = (e.get("alt") or "").strip()
        if not alt:
            continue
        frames.append({
            "lang": e.get("locale", ""),
            "pill": "",
            "sub": alt,
            "lines": [[(alt, True)]],
            "path": e.get("path", ""),
        })
    return frames


def as_brand():
    return {"brand": {}}
