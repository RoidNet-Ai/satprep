# SAT Prep: Math + Vocab

Digital SAT practice app by RoidNet: original math drills, a vocabulary
deck, an adaptive two-stage module and a study plan.

## Content (all original)

- 150 SAT-style math questions with worked solutions:
  algebra 50, problem solving & data 50, geometry 50.
- 60 high-frequency SAT words with original definitions and context
  sentences; flip-card deck with known/learning tracking.
- Adaptive module: 18 timed questions in two stages, stage-2 routed by
  stage-1 score, with a rough score band labeled as an estimate.
- Study plan: set a test date, get a weekly focus plan.
- Not affiliated with the College Board; SAT is its trademark.

## Monetisation

AdMob banners (test IDs) and RevenueCat placeholders:
`pro_weekly`, `pro_monthly`, `pro_yearly`, `pro_lifetime`.

## Locales

English, Spanish, Arabic (full RTL).

## Build

    flutter pub get
    flutter gen-l10n
    flutter analyze   # 0 errors
    flutter test      # 10 tests

## December 2 2026 dedup
Rewrote 25 redundant math questions: 7 exact duplicate stems (sat062, sat076, sat077, sat086, sat090, sat124, sat145 second copies) and 18 members of same-template groups (8x one-step linear, 7x right-triangle legs, 6x plain percent-of, 5x slope from two points, 5x rectangle perimeter) into distinct originals (median of even set, sine to cosine, triangle area, cylinder volume, hexagon interior angle, two-step linear, inequality, system, function eval, slope-intercept forms, absolute value, circle area to circumference, isosceles right hypotenuse, similar triangles, percent change, ratio, probability, average-to-total, y-intercept, point-slope, parallel line, square perimeter, parallelogram area, rectangle word problem). All answers recomputed and verified by script; answer-balance and longest-option guards pass. Bank stays 177. Known gap vs the digital SAT (satsuite.collegeboard.org): no Advanced Math skill (about 35 percent of the real Math section) and no Reading and Writing questions; SatSkill.advanced approved and batch 1 shipped same day: 13 original computed questions (quadratics/factoring, exponentials, radical equations, vertex form, exponent rules, doubling growth, inverse variation, Vieta sum, rational-undefined, exponential equation, parabola roots, absolute value), bank 202 (advanced 25) after batch 2: nonlinear systems, composition, completing the square, discriminant, exponential decay, polynomial simplification, radical simplification, 7-24-25 hypotenuse, (x-2)^2-9, inverse function value, power-of-power, perfect-square double root.
