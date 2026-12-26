# How this app's store captures are produced

**The gate first: `STORE_SHOTS=1`.** Every one of these sets was believed to need a device or a runner because the golden test is skipped unless `STORE_SHOTS=1` is set, and a skipped test reads in a CI log as "no tests" rather than "no device". It is a test gate, not a feature flag. Set it and the app's own pages render at phone size in about a minute, with no emulator and no store account.

Three things get called "a capture run", and only one of them needs a device.

1. **goldens written by a widget test** - the app's own pages rendered at phone
   size by `flutter test`, written straight into the repo with
   `matchesGoldenFile`. No emulator, no runner, no store account. Needs a Flutter
   SDK and about a minute.
2. **real captures from a running build** - an emulator or device, a capture
   define, and a CI job or a local run.
3. **no harness at all** - somebody drew the set by hand or from screenshots
   nobody kept, and it cannot be rebuilt.

The fleet spent a week treating every capture as type 2, mostly because ielts and
nclexrn gate their golden test behind `STORE_SHOTS=1` and it looks like a
feature flag rather than a test gate. It is a test gate: without it the test is
skipped, which reads in a CI log as "no tests" rather than "no device".

## This app

**Type:** a widget test exists, but its output is not committed

`test/screenshot_test.dart` writes `matchesGoldenFile('goldens/$name')`, i.e. into `test/goldens/`, and no PNGs exist there. The header says to copy them into the fastlane metadata afterwards.

**Command:**

```
STORE_SHOTS=1 flutter test test/screenshot_test.dart --update-goldens
```

The harness is real and it is a test, not a device run, so satprep is not blocked on a runner either. What is missing is the committed output and the step that copies it into the store folders.

**State, 2026-12-26:** The set in `store/art/current` carries free-plan lines inside the app screens (for example `Free for this station. No payment.` in `play/en/01_map.png`), so it cannot be used as it stands.

## What was tried, 2026-12-26

The obvious fix, and the one that worked on ielts, is to seed the Pro state so no
frame prints a free claim. It cannot work here, and the reason is in the app
model rather than the harness:

- there is no `pro_cached` and no Pro flag at all in `lib/`. satprep is not a
  free/Pro app; it opens questions with rewarded videos and with the free tier.
- the station card prints `N free of M` for every station, and
  `Free for this station. No payment.` under any station that is not fully open.
  Both strings are copy, not state: `watchAdSub` in `lib/l10n/app_en.arb:174`.
- seeded `rewarded_reading: 100` and re-ran the harness. The Reading station then
  read `100 free of 100 - 0 locked`, the word is still there because the count
  itself is phrased as free, and the Writing station still carried the rewarded
  line.

So satprep is blocked on app copy, not on a capture run and not on a seed. Until
`N free of M` and `Free for this station` change, no frame of a station card can
go into a set under the store-image rule.

Two other things found while trying:

- the harness writes four frames at 360x800 (`drills_en`, `module_en`, `vocab_en`,
  `drills_ar`), not the ten-panel set in `store/art/current`. The store set is
  not produced by this harness at all.
- `test/goldens/` is not committed, so a run produces the frames and nothing
  records them.

## What ships, decided 26 Dec 2026

The composed set at `store/art/current/phone/` is ten panels. Four of them print a
free claim and are dropped, which leaves six. Six strong study screens beat eight
with two weak ones. This is the owner's decision, recorded here so it does not get
reopened.

Dropped, with the reason:

| Panel | Why it is out |
| --- | --- |
| `01_map` | station card: `N free of 100`, `65 locked`, `Watch a video, open +10 - Free for this station. No payment.` |
| `02_stations` | station list: the same `free of` counts and the same footer line on every card |
| `06_vocab` | word card: `42 free of 120`, `78 locked`, the same footer line |
| `07_module` | adaptive module: `Free plan: questions come from your open stations.` (`modulePoolNote`, `lib/l10n/app_en.arb:232`) |

The six that ship, all clean of free wording:

`03_reading` (question), `04_writing` (question), `05_solution` (worked solution),
`08_plan` (populated plan), `09_review` (mistakes), `10_timed` (timer).

Two more claim-free screens exist and were considered, then rejected:

- **Onboarding slide 1** (`Your score quest starts here`). No free claim, but it is a
  marketing slide, not the product working.
- **Settings.** No free claim, but it carries an `Upgrade to Premium` row, which is a
  purchase prompt on a store frame. It breaks no written rule and earns nothing.

The panel count was reached by opening each frame at full size, not by reading
filenames. If a screen is added to the app later, check it for free wording before it
enters this list; the two free strings above are copy and will reappear on any new
screen that reuses the station card.

## The harness, corrected 26 Dec 2026

Two defects in `test/screenshot_test.dart`, both fixed, no app code touched.

- **Every frame was 360x800.** The harness set `physicalSize = 1080x2400` and
  `devicePixelRatio = 3.0`, then captured `find.byType(Scaffold)`. A golden of a
  widget is taken at that widget's logical size, so the frame came out at 360x800 -
  the logical size, not the surface - and was too small to compose a store panel
  from. Capture `find.byType(MaterialApp)` and the frame is 1080x2400. Any set in the
  fleet that looks like a sub-1080 raw widget render is probably this same line.
- **The debug banner was on.** The harness built its own `MaterialApp` without
  `debugShowCheckedModeBanner: false`, so a red corner sat over the top-right of every
  frame, covering the `Correct: N` chip on the question screens. Fixed in the harness
  wrapper; `lib/app.dart:59` already sets it false for the app itself, which is why the
  app on a phone never showed it.

The harness now writes eleven frames at 1080x2400: `drills_en`, `module_en`,
`vocab_en`, `drills_ar`, `question_en`, `question_ar`, `question_answered_en`,
`explanation_en`, `plan_en`, `settings_en`, `onboarding_en`. The four original frames
are unchanged in what they capture; the rest are the screens the set is composed from.

`test/goldens/` is still not committed. A run produces the frames and nothing records
them, so the next person cannot tell a stale frame from a fresh one. Committing them,
or a manifest with their hashes, is open work.

## Arabic

An Arabic satprep set can differ from the English one only in the interface strings.
The question bank is English (`lib/features/quiz/data/`), so the Arabic frame mirrors
the chrome - counter right, chips right, options right-aligned - while the question and
its four options stay in English. That is correct bidi rendering of English content,
not a broken frame. Anyone promising an Arabic listing for this app should read this
first: there is no Arabic question content to show.


## For whoever builds the composer

Two things are already settled, so they do not get decided again:

- **The caption is the manifest's alt text.** `store/art/current/manifest.json` holds
  the copy for every panel, per locale. The composer reads it; it does not restate it.
  A caption written twice is a caption that will disagree with itself. If the copy
  changes, change the manifest and redraw.
- **Rejected panels stay out of `fastlane/`.** Deliver walks
  `fastlane/screenshots/<locale>/` and treats every folder there as a locale, so
  rejected art parked under that path can be uploaded as one. That is why the four
  free-claim panels live in `store/art/current/rejected/`.

The pattern to follow is ielts's composer: a panel table that names the capture, the
caption, the locale and the screen, plus a renderer with a `--check` that redraws one
committed panel and refuses if the design has drifted. `--check` green comes before
anything is drawn.
