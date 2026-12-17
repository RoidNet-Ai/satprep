# Repetitive-content / spam safety (satprep)

Checked 2026-12-17 against Google Play repetitive-content policy and
Apple Guideline 4.3 (spam). Metadata and docs only; no code change.

## Distinct identity
- Name carries the Score Quest identity in every locale, with the SAT
  keyword kept: EN "SAT Prep: Score Quest" (21/30), AR
  "تحضير SAT: مهمة النتيجة" (23/30), ES "Prep SAT: Misión Puntaje"
  (24/30). Play title and Apple name are the same per locale.
- Apple subtitles name the campus-map identity and repeat no name word:
  EN "Campus map math & vocab" (23/30), AR "خريطة رياضيات ومفردات"
  (21/30), ES "Mapa de mate y vocabulario" (26/30).
- Icon verified visually: original graduation cap and pencil on violet
  notebook paper with a sunny circle and star (assets/icons/icon.png,
  1024x1024; iOS 1024 icon present). No College Board logo.
- Play screenshots verified visually (EN and AR, 3 each, 1080x1920,
  plus feature graphic 1024x500 per locale): Score Quest campus map,
  worked solution, vocabulary card, all in the violet/yellow notebook
  style. Latin digits throughout.
- Content is specific to this app: 565 original SAT-style
  questions (Reading/Writing/Math) with worked solutions, 120
  original vocabulary cards, a
  timed two-stage module and a study-date plan.

## Trademark and originality disclaimer
Every Play and Apple description (EN, AR, ES) now states in full, in
that locale's language: the app is independent, not affiliated with,
endorsed by, or sponsored by the College Board; SAT is a trademark of
the College Board; all questions, solutions, definitions and sentences
are original; no College Board logo or official test questions are
used. Descriptions also carry labeled Terms of Use (EULA) and Privacy
links and the support email. The same non-affiliation and a
distinctness paragraph are in docs/store/app-review-notes.txt.

## Known gaps before submission (not fixed here)
- Only 3 Play screenshots per locale (EN/AR), none for ES, and no Apple
  screenshots in the repo yet. Owner standard is 8 per Play language
  and 10 per Apple locale/size plus header/search assets; these still
  need to be produced from the final build before any store upload.
- No store publish before Muhammad's APK test.
