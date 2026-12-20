# Competitor study — satprep (2026-12-17)

Independent study app. Not affiliated with or endorsed by the College
Board. SAT is a trademark of the College Board. No College Board logo
or official-affiliation claim is used anywhere.

## Prices seen (US store listings, Dec 2026, via web search)
- SAT Exam Prep 2026 Test: weekly $6.99, monthly $16.99, yearly
  $39.99, lifetime $79.99 (1210+ questions claimed).
- SAT Prep Guide 2026 (SatFocus): weekly $9.99, monthly $6.99 in text,
  yearly $59.99 in text / $29.99-34.99 IAP, lifetime $39.99-49.99.
- SAT Exam Practice Test 2026: weekly $4.99, yearly $24.99,
  lifetime $19.99.
- SAT Math Prep: Digital SAT: monthly $5.99, yearly $11.99,
  lifetime $17.99 (123 free questions claimed).
- Ace: Digital SAT & ACT Prep: monthly $9.99, annual $39.99.
- Digital SAT Practice & Math: weekly $5.99, monthly $14.99,
  quarterly $29.99 (875+ questions claimed).
- Smartschool / AlphaTest / Makon AI: $49.99+/month tiers, far above
  this app's content size.

## Repeated negative-review / listing gaps in this niche
1. Paywall before real practice, tiny free tier. Fix here: 35% of
   every section free (21+8+19+21 questions, 21 of 60 word cards),
   counts shown on every station, rewarded video opens +10 more.
2. Explanations locked or missing. Fix here: every worked solution is
   free, in the free tier too, stated on the paywall and listing.
3. Overlapping/confusing plans and $9.99/week entry. Fix here: four
   clear plans, entry weekly below every rival above except the two
   cheapest math-only apps, discount offer with real products.
4. Generic template look across exam apps (owner concern: store
   penalty for near-identical siblings). Fix here: satprep-only
   identity — vivid violet + sunny yellow notebook paper, sticker
   cards with ink outlines, campus Score Quest map with winding
   stations, original graduation-cap + pencil icon and programmatic
   star/path drawing. No sibling layout, cards or navigation reused.
5. Score claims that sound official. Fix here: score band labeled an
   estimate, non-affiliation disclaimer in onboarding, paywall,
   settings, map and listings.

## Our prices (set for 202 questions + 60 word cards; kept after expansion)
- pro_weekly $2.99, pro_monthly $6.99, pro_yearly $24.99,
  pro_lifetime $34.99.
- Discount offer after closing the first paywall:
  pro_yearly_discount $17.99, pro_lifetime_discount $24.99 on Google Play; on Apple the same offer prices use the clean identifiers pro_yearly_offer and pro_lifetime_offer because the Apple discount identifiers are burned empty records.
- Yearly matches the cheapest full-prep rival yearly ($24.99) while
  the free tier and free solutions beat theirs; lifetime undercuts
  the $39.99+ lifetime rivals. Content is smaller than the big banks,
  so prices stay modest instead of matching $39.99-79.99 tiers.
- The app never hardcodes prices: the paywall shows only store
  prices, or "plans unavailable" when the store returns none.

## Content counts before expansion (verified by test/free_tier_test.dart)
Algebra 61, Advanced Math 25, Problem Solving & Data 55, Geometry 61
= 202 original questions; 60 vocabulary cards.
Free (35% per section, cap 100): 21+8+19+21 questions, 21 word cards.
See the 2026-12-17 update below for the expanded 565-question bank.

## Update 2026-12-17 (bank expansion, owner order: more questions, higher quality)

Digital SAT shape (College Board structure): Reading & Writing 54
questions (2 modules x 27, 32 min each) and Math 44 (2 x 22, 35 min
each), 98 total. Our old bank was math-only (202 Math, 0
Reading/Writing) — the single biggest quality gap versus every full
competitor and versus the real test. Fixed in 1.2.0+3:

- Reading 100, Writing 100, algebra 100, advanced math 82, problem
  solving & data 91, geometry 92 = 565 original questions; vocabulary
  cards 60 -> 120. Reading/Writing is 35% of the bank, Math 65%, with
  every station at 82-100 questions so no section feels thin.
- Reading follows digital SAT domains: words in context, main idea /
  purpose, inference and detail, evidence, cross-text, data and logic.
  Writing follows: transitions, punctuation and sentence boundaries,
  verb forms and agreement, modifiers / parallelism / pronouns,
  rhetorical synthesis from notes, concision and precise word choice.
- Every new solution explains the correct choice step by step and why
  the other choices fail; math answers were computed and verified by
  the generator, and test/bank_quality_test.dart gates counts,
  duplicates, distinct options and explanation length in CI.
- Free tier grows with the bank: 35% per section = 196 free questions
  (35+35+35+28+31+32) plus 42 free word cards, solutions always free,
  rewarded video +10. That is far above the tiny free tiers reviewers
  complain about (below).

Fresh negative-review / review-site gaps (Dec 2026 web check):
1. Smartschool SAT Prep: strict paywall, "waste time, paywall",
   long personalization survey before any practice, repeating
   questions, hard subscription cancellation, $99/month complaints.
   Ours: practice first, 196 free questions with counts shown, no
   survey gate, no repeated question texts (CI-checked), store-managed
   subscriptions.
2. OnePrep: free tier "very little material", Pro overpriced
   ($89-99/month tiers), explanations short and AI-chat gated.
   Ours: written step-by-step explanations free for every question,
   weekly $2.99 / yearly $24.99 / lifetime $34.99.
3. Acely: free version extremely limited, explanations locked behind
   $50-150/month plans. Ours: explanations never locked.
4. Math-only rivals (e.g. SAT Math Prep) cannot cover the 54-question
   Reading & Writing section; full-prep rivals charge $39.99-79.99
   lifetime. Ours now covers both sections at $34.99 lifetime.
5. Score promises: rivals imply score gains; we label the module band
   an estimate, never promise a score, and carry the College Board
   non-affiliation disclaimer in app and listings.

Search keywords targeted honestly in listings: digital SAT practice,
SAT reading, SAT writing, SAT math, vocabulary, flashcards, adaptive
module, study plan, practice test. No keyword stuffing, no rival or
College Board branding in title/subtitle.

Prices unchanged: content grew 202 -> 565 questions, so the existing
prices are now better value against the same rivals; raising them
would weaken the best-value position.
