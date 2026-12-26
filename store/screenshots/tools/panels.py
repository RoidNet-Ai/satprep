# -*- coding: utf-8 -*-
"""The satprep store-panel table.

One row per panel this table draws. The caption is NOT written here: it is the
alt text for that panel in store/art/current/manifest.json, per locale. A caption
written twice is a caption that will disagree with itself.

    (panel, captures-per-locale, screen, pill)

`panel`    the file stem in the set, e.g. "03_reading"
`captures` the harness frame in test/goldens, per locale
`screen`   what the capture shows, from the closed list below
`pill`     the small line above the headline, or "" for none

A row whose screen is not on the closed list is refused, so a caption cannot point
at a screen the picture is not.
"""
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
MANIFEST = os.path.join(ROOT, "store", "art", "current", "manifest.json")

SCREENS = ("question", "answer", "solution", "plan", "review", "timer",
           "settings", "onboarding")

PILL = "SAT SCORE QUEST"

PANELS = [
    ("03_reading", {"en": "question_en", "ar": "question_ar", "es": "question_en"},
     "question", PILL),
    ("04_writing", {"en": "question_en", "ar": "question_ar", "es": "question_en"},
     "question", PILL),
    # 05_solution's caption is set smaller in the shipped panel: ink 182-254 and
    # 273-345, so a 72px cap at 91px spacing, against 91/101 everywhere else.
    # Measured, not a rule - the shipped design shrank this one caption.
    ("05_solution", {"en": "explanation_en", "ar": "explanation_en",
                     "es": "explanation_en"}, "solution", "", 98, 91),
    ("08_plan", {"en": "plan_en", "ar": "plan_en", "es": "plan_en"}, "plan", ""),
    ("09_review", {"en": "question_answered_en", "ar": "question_answered_en",
                   "es": "question_answered_en"}, "review", ""),
    ("10_timed", {"en": "question_en", "ar": "question_ar", "es": "question_en"},
     "timer", PILL),
]

# Captures the harness writes that no panel uses, so a gap is never silent.
UNUSED = ("drills_en", "drills_ar", "module_en", "vocab_en", "settings_en",
          "onboarding_en")


def captions():
    """panel -> {locale: caption}, read from the manifest alt text."""
    with open(MANIFEST, encoding="utf-8") as fh:
        entries = json.load(fh)
    out = {}
    for e in entries:
        if e.get("format") != "phone":
            continue
        stem = os.path.basename(e["path"])[:-4]
        out.setdefault(stem, {})[e.get("locale", "")] = (e.get("alt") or "").strip()
    return out


def rows():
    """Every row with its caption resolved; refuses a missing caption."""
    caps = captions()
    out = []
    for row in PANELS:
        panel, captures, screen, pill = row[0], row[1], row[2], row[3]
        head = row[4] if len(row) > 4 else 100
        step = row[5] if len(row) > 5 else 101
        if screen not in SCREENS:
            raise SystemExit("panels: %s names screen %r, not in the closed list"
                             % (panel, screen))
        for locale, capture in captures.items():
            caption = caps.get(panel, {}).get(locale)
            if not caption:
                raise SystemExit("panels: %s has no %s caption in the manifest"
                                 % (panel, locale))
            out.append({"panel": panel, "capture": capture, "screen": screen,
                        "pill": pill, "locale": locale, "caption": caption,
                        "head": head, "step": step})
    return out
