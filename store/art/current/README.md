# Current store art

1.2.1+4, captured from `19f9246`. AR, EN, ES. 123 RGB PNGs.

| Path under this folder | Per locale | Pixels |
| --- | ---: | --- |
| `phone/<locale>/` | 6 | 1290 × 2796 |
| `small/<locale>/` | 6 | 1179 × 2556 |
| `tablet/<locale>/` | 6 | 2048 × 2732 |
| `play/<locale>/` | 4 screenshots | 1080 × 1920 |
| `play/<locale>/feature.png` | 1 | 1024 × 500 |
| `promotional/<locale>/header.png` | 1 | 3840 × 1646 |
| `promotional/<locale>/search.png` | 1 | 3840 × 2560 |

`manifest.json` lists every image with its locale, dimensions and localized alt text. Use this folder, not legacy frames. The two promotional graphics are separate from the Apple screenshot sets.

English, Arabic and Spanish interface; the SAT questions, worked text and vocabulary content are English in every locale. Some English punctuation on the RTL question widget follows the app’s existing bidi layout. Reading and Writing appear together in frame 02. Counts checked against the 565-question bank and 120-card deck. The College Board non-affiliation statement is on the wide art.

The screen pixels are rendered from the current Flutter app widgets and original question data, at distinct phone and iPad logical sizes. The capture test uses a local demonstration learner for progress screens, not a live account. The only outside artwork is the frame, backdrop and title. No prices or personal data are seeded into the captures. No store upload or submission was done.


## Generation

The six phone panels in `phone/<locale>/` were redrawn in one run by
`store/screenshots/tools/render_panels.py`, from the captures in `test/goldens/` and
the table in `panels.py`. `--check` is green on all six: canvas, card rectangle and
caption ink box match the previous panels within 2px.

They differ from the previous generation by the decoration (the sparkles are gone) and
a small baseline shift on the caption. That is deliberate, not drift: one run drew all
eighteen files, so the set is internally consistent, which a set where five panels are
old and one is new is not. Do not try to reconcile the two generations by eye.

Captions come from the manifest alt text, and the manifest is written by the composer
from its own rows, so the copy has one source.

The Play slot mirrors this folder: `fastlane/metadata/android/{en-US,ar}/images/phoneScreenshots/`
holds the same six panels, in the same order, copied from `phone/<locale>/`. A release
run takes its screenshots from there, so if the two disagree the old art ships. The composer writes both in one run: `SHIPPED=1 python3 store/screenshots/tools/render_panels.py --ship`
writes this folder, the manifest and the Play slot from one frame list, so the two cannot
drift apart. Without `SHIPPED=1` it refuses, so a casual run cannot replace art a store
would ship. Committing to `fastlane/` is not publishing - the upload stays a deliberate step.
