# SAT Prep: Score Quest

Independent SAT study app by RoidNet. Not affiliated with or endorsed
by the College Board; SAT is a trademark of the College Board. No
College Board logo is used.

## Identity (2026-12-17)

Student notebook on a campus quest: vivid violet + sunny yellow on
white notebook paper, sticker cards with ink outlines and hard offset
shadows, a winding Score Quest map of skill stations, original
graduation-cap + pencil icon and programmatic star/path drawing.
Deliberately unlike the sibling exam apps in layout, cards and
navigation.

## Content (all original)

- 565 questions with step-by-step solutions: Reading 100, Writing
  100, algebra 100, advanced math 82, problem solving & data 91,
  geometry 92. Balanced like the digital SAT (54 Reading/Writing vs
  44 Math per test) instead of the old math-only bank.
- 120 vocabulary cards with original definitions and sentences.
- Timed two-stage module (18 questions) with an estimated score band.
- Study plan by test date. English / Spanish / Arabic (RTL).

## Monetization (owner rules)

- Free: 35% of every section, capped at 100 open per section
  (35+35+35+28+31+32 questions, 42/120 word cards). Every solution is free.
- Rewarded video opens +10 in a section, entry visible before the
  free quota runs out.
- Five ad formats wired (banner above the slim bottom bar, collapsing
  when unfilled; interstitial at natural breaks; app-open on return;
  native labeled in the list with a real MediaView; rewarded on tap).
  Pro removes all ads. AdMob ids are empty until the owner creates
  the satprep AdMob record (API create blocked, 403); the app then
  runs quietly with no empty banner box. See
  `lib/core/config/ad_config.dart`.
- Paywall once after onboarding; closing it shows the student
  discount offer (real discount products); closing that goes home.
- Prices US: weekly $2.99, monthly $6.99, yearly $24.99, lifetime
  $34.99, discount yearly $17.99, discount lifetime $24.99
  (docs/competitor-study.md). The app shows only store prices.

## Build / proof (CI only)

GitHub Actions: `ci.yml` (analyze, tests, release APK),
`release_proof.yml` (exact release APK on an emulator, then Telegram
