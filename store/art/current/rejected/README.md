# Rejected panels

These are the four panels that were in the set and are not shipped. They are kept
here so they can still be seen and understood, not because they might go back.

Moved out on 26 Dec 2026, on the owner's decision. The reason is the same for all
four: each one prints a free claim on the screen, and a store image may not carry
free, Free, price or discount wording. The claim is app copy, not a capture defect,
so re-shooting will not clear it.

| Panel | What it prints |
| --- | --- |
| `01_map` | station card: `N free of 100`, `65 locked`, `Watch a video, open +10 - Free for this station. No payment.` |
| `02_stations` | station list: the same `free of` counts and the same footer line on every card |
| `06_vocab` | word card: `42 free of 120`, `78 locked`, the same footer line |
| `07_module` | adaptive module: `Free plan: questions come from your open stations.` (`modulePoolNote`, `lib/l10n/app_en.arb:232`) |

Present for all three locales (en, ar, es) at phone, small, tablet and play sizes:
48 files.

The set itself now holds six panels per locale at each size: `03_reading`,
`04_writing`, `05_solution`, `08_plan`, `09_review`, `10_timed`. They are listed in
`../manifest.json`, which describes only what ships.

Two other claim-free screens were considered to fill the set back up to eight and
were rejected too, with their reasons in `../../../docs/store-set-capture.md`: the
onboarding slide is a marketing slide rather than the product working, and the
settings screen carries an `Upgrade to Premium` row.

If the station card copy changes in the app, these four can be re-shot and brought
back. Until then they stay here.

## Two rules that go with this folder

**Keep rejected art out of `fastlane/`.** Fastlane's deliver walks
`fastlane/screenshots/<locale>/` and treats every folder there as a locale, so a
`rejected/` folder inside that path can be uploaded as one. That is why rejected
sets live under `store/art/rejected/` and not beside the shipped ones. If you are
tidying and it feels natural to move these back under `fastlane/`, this line is why
you should not.

**A caption written twice is a caption that will disagree with itself.** The caption
on a panel is the alt text for that panel in `manifest.json`. It is the single source
of truth: a composer reads it, it does not restate it. If the copy changes, change the
manifest and redraw; never keep a second copy in the renderer.
