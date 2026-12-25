# Progress state

Updated 2026-12-23. Branch `arena/93539d47-lifelink` (PR #1). `main` untouched.

## Done
- Task 3.1 (CI hang): fixed. Cause: the 768 MB Gradle heap; runner override in `19115eb`. Run `51608801619` on `2b152f5` passed formatting, analyze, tests and both release APK builds (artifact `lifelink-android-release-apks`, debug-signed).
- Task 3.2 (FR-GEN-001): `core/text/bidi.dart`, applied to blood groups/phone; `test/ltr_blood_group_test.dart` (`c767c63`).
- Task 3.3 (FR-GEN-001): Urdu display for Demo sample values; `test/urdu_copy_test.dart` (`c767c63`).
- Follow-up: 8 analyzer line-length infos; G-12 role selector (unselected "Requester" was invisible on the dark hero; long Urdu label clipped at 200%).
- Task 3.5: `docs/BACKEND_WIRING_PLAN.md` (waiting for GO).
- Task 3.6: zip-on-main report below.

## Not done
- Sections 1–2 (extract designs, choose PRIMARY, matrix): BLOCKED, files not in the sandbox (`design/MANIFEST.md`).
- Task 3.4 (re-score G-01, G-12, D-07) and section 4 (five screens): NOT RUN, need the design source.
- G-01 Urdu dark 2x overflow: fixed (`cd1da06`), golden re-rendered and viewed.
- 2026-12-23 "continue": no new design upload on GitHub or Drive; repository still public.

## Zip on `main` (`lifelink-latest (4).zip`)
17,577,060 bytes, SHA-256 `3ed71dde4cab1429e732005b372d7c7e521c880389ad5d1b539c87ab5d987030`, 1,774 files.
- Pattern scan (JWT, private keys, common API key formats): no hit. This is not a proof that no secret exists.
- `mobile/env.json`, `env.example.json`: all keys empty.
- `mobile/android/local.properties`: local SDK paths containing a machine user name.
- Contains an embedded `.git` folder with 107 commits (no `.git/config`).
- Emails found: tool author address and `@example.test` fixtures only. No Pakistani mobile numbers matched.
- The repository is public.
Recommendation: the source is already on the branch, so remove the zip from `main` through a normal commit after PR #1 is merged; make the repository private first. A history rewrite is not needed on current evidence. Nothing was deleted.

## Open questions
1. Upload `LifeLink_Master_Package_v1.zip` to this branch (repo is public: make it private first?).
2. Where is the master prompt "LIFELINK: MASTER BUILD PROMPT FOR AREENA"?
3. Package README says G-01 and G-03 are lite drafts to be rebuilt; should they still be treated as targets?
4. Package STATUS_COVERAGE: 22 final, 10 new, 25 draft, 23 web not started. Confirm it outranks the older batch files.

## Resume
`gh run list -b arena/93539d47-lifelink -L 4`; annotations: `gh api --paginate "repos/{owner}/{repo}/check-runs/<jobId>/annotations?per_page=100"`.

## 2026-12-24: design package and GO received

- Package and master prompt are in `design/` (package MD5 matches Drive). Matrix and first scores: `docs/SCREEN_MATRIX.md`.
- Database tests pass in CI (5 files, 20 tests, run 51619771451).
- Not done: next 5 screens, G-12/D-07 redesign, app-to-backend wiring.
- Master prompt conflicts to confirm: it names the repository `MrShabanDev/Life_link_final_App` and another Drive folder (work continues here); it asks for a Step 0 report and GO before code.
- Owner decisions needed: Supabase region, SMS provider. Repository is still public and now contains the design package.

## 2026-12-24: G-12 and D-07 matched to the primary design

- Shared components: `mobile/lib/design_system/widgets/hero_widgets.dart`; restyled bottom bar, segmented control,
  urgency pill and list tile.
- D-07 now has docked Accept (goes to D-08) and Decline (asks for confirmation, records `declined`).
- Scores and limits: `docs/SCREEN_MATRIX.md`. Data is still the on-device demo store; no backend wiring.
- Next: five MISSING/PARTIAL screens (not started), then wait for the owner's NEXT.

## 2026-12-25: world-class pass, batch 1 (design layer + backend hardening)

- New app-wide quality layer: `docs/DESIGN_QUALITY.md` (depth, rim light, grain, atmosphere,
  press/haptics, entrances, shimmer, page transitions).
- Shared widgets upgraded once, so all 80 screens inherit: gradient `LLButton`, layered
  `LLCard`/`LLGlassCard`, shimmer `LLSkeleton`, illustrated `LLEmptyState`, glass dialog,
  sheet, toast, frosted bottom nav, richer hero art and map route casing.
- Splash: grain, top glow, lit wave crest, self-drawing heartbeat, frosted status pill.
- Migration `0005_hardening.sql` + `tests/database/hardening.test.sql` (14 assertions, green):
  audit trail with append-only grants, fixed-window rate limits, reservation capacity guard,
  `updated_at` triggers, integrity constraints, 14 hot-path indexes, least-privilege function
  grants, admin-only audit read policy.
- Fixed `donor_acceptance_flow_test` to scroll the card above the docked nav before tapping
  (content legitimately grew when the empty-state art did).
- Verified: analyze clean (0 issues), full widget suite green, both release APK builds green,
  pgTAP 20/20 (+14 new hardening assertions) at `3fe76e5`.
- Known nits for the next batch: the countdown ring's outer glow reaches the card edge in
  D-07, the inbox "Earlier" section is an empty band, and scroll views have no nav-height
  bottom inset so the last row sits under the floating bar.

## 2026-12-25: bespoke polish, screen 1 of 5 (G-11 Inbox)

- Owner's three nits fixed once, in shared places: the D-07 ring glow is clipped to the card, the inbox gained real
  `TODAY`/`EARLIER` grouping (no empty band), and every nav-bearing scroll view reserves
  `LLSpacing.navHeight + 18` (+48 at 200% text) plus the system inset through `LLNavScaffold`.
  `mobile/test/nav_inset_test.dart` proves the last row clears the docked bar in en and ur at 200% text.
- G-11 rebuilt against the prototype CSS: crimson hero with the `All | Urgent | Updates` segmented pill row inside
  the hero, live unread count, `Mark all read`, wave edge, then 24-radius cards with filled medallions, 14/700
  titles, 77%-ink bodies, right-aligned time with the unread dot and the 3 px start accent (4-item seed:
  `sample-alert-01`, `sample-update-01`, `sample-urgent-02`, `sample-update-02`).
- `All` is the default segment, matching the prototype; `FR-NOT-010` was updated to that behaviour instead of
  asserting the old urgent-first default.
- New goldens: `R-01`..`R-03` frames and 200% text frames for `G-03`, `G-11`, `R-01`..`R-03`.
- Honest score for G-11: 8.8 mean (typography, icons, Urdu RTL are 8.5). Remaining gaps are listed in
  `docs/SCREEN_MATRIX.md`; three tenths are still open before I move to G-03.
- Note for the workflow: a `[render-goldens]` push re-renders the PNGs in a follow-up bot commit, so the `android`
  job in that same run compares against the previous PNGs and reports goldens as changed. Dispatch `ci.yml` on the
  bot commit to get a true verdict.

## 2026-12-25: bespoke polish, G-11 fix pass (typography, icons, Urdu)

- Hero metrics from the prototype: 110 px of hero below the filter row, plus 36 px per text-scale step so 200%
  text never sits on the wave; cards pinned to the design's 87 px with a `minHeight` that still grows for large type.
- Typography: 14/700 title at 1.4 line height, 13 px body at 1.35 with the design's 77% ink — the app no longer uses
  a theme step down from the design.
- Icons: `LLVectorIcon` draws the prototype's own 24×24 path data with a small SVG path scanner (arc flags, implicit
  repeats, absolute and relative commands). Exported to `mobile/assets/design/icons/*.svg`; no Material glyph or emoji
  is used in the inbox. `LLIconMedallion` is the shared 40 px disc.
- Urdu bidi: `isolateValueRuns` in `lib/core/text/bidi.dart` isolates times, dates and digit runs inside Urdu copy;
  the inbox time goes through `ltrIsolate`, so `9:00 AM` keeps its order. Unit tests in
  `test/bidi_value_isolation_test.dart`, widget tests in `test/g11_inbox_bidi_test.dart` (medallions, 14/700 metrics,
  RTL time isolation, 200% Urdu layout).
- CI note: the goldens bot rewrites and re-formats files in a follow-up commit, so a `[render-goldens]` push always
  shows golden/lint noise in its own `android` job. Dispatch `ci.yml` on the bot commit for the true verdict.
- Next: G-03 onboarding, then the requester flow, one screen at a time.

## 2026-12-25: G-11 wave depth (final metric)

- Hero bottom padding is 52 px (+20 per text-scale step), which puts the wave edge at y=251 against the prototype's
  262; mean absolute pixel difference against the rendered prototype dropped from 41.1 to 29.0.
- CI green on `20b815c`: analyze clean, formatting clean, 336 widget/unit tests, all goldens consistent.
- Open Urdu tenth: the `·` separator can fall outside an isolation mark at 200% text (see `docs/SCREEN_MATRIX.md`).
- Next: fix that separator, then G-03 onboarding, then the requester flow, one screen at a time.

## 2026-12-25: FR-GEN-018, separators inside the isolate

- `bidiSegment(value, separator)` keeps the app's middot (or `, `) inside the left-to-right isolate instead of after
  it, and `isolateValueRuns` now absorbs separators that sit between two values (`O- · A+ · B+` becomes one isolate)
  while still leaving a trailing separator outside so punctuation is not swallowed.
- Swept every screen and component: 15 call sites across donor, requester and general screens moved from
  `'${ltrIsolate(x)} · …'` to `'${bidiSegment(x)}…'`; the remaining `ltrIsolate` uses are bare values inside
  sentences or semantics labels and are correct as they are.
- Tests: `TC-FR-GEN-018` in `mobile/test/bidi_blood_group_test.dart` — group alone, in a sentence, in a list, a
  trailing separator, units and a phone code, plus a widget test in Urdu RTL asserting no `·` after an isolate and no
  flipped sign. G-11 Urdu RTL re-scored 9.

## 2026-12-25: FR-GEN-018 closed, G-11 accepted at 9.0

- `bidiSegment` now keeps only the middot inside the isolate (`' ·'`) and leaves the following space to the copy, so a
  call site reads `'${bidiSegment(group)} $status'` and still gets exactly one space. The comma variant is
  `separator: ','`.
- 15 call sites swept (donor journey/library/registration, general, donor contact, need blood, request activity,
  cancel, closure, series detail, status timeline); no `ltrIsolate(...)` is followed by a separator any more.
- `TC-FR-GEN-018` (`mobile/test/bidi_blood_group_test.dart`) covers a group alone, inside an Urdu sentence, inside a
  list, a trailing separator, units and a phone code, plus a widget test in RTL asserting no `·` after an isolate and
  no flipped sign. `D-06` expectations updated to the corrected string.
- CI green on `b019ea0`: 343 tests, analyze 0 issues, formatting clean.
- G-11 re-scored: Layout 9, Colour 9, Typography 9, Components 9, Icons 9, Urdu RTL 9, 200%/reduced motion 9 (9.0).
- Next: G-03 onboarding (draft-lite reference), then the requester flow, one screen per pass.


## 2026-12-25: G-03, R-01, R-02 bespoke-polished and scored (8.9 each)

Compares (design | en light | ur dark 200%): `docs/visual/G-03_compare.jpg`,
`docs/visual/R-01_compare.jpg`, `docs/visual/R-02_compare.jpg`. CI green on `fc3898a`
(347 tests, analyze clean, formatting clean).

### G-03 onboarding — 8.9
Layout 9, Colour 9, Typography 9, Components 9, Icons 8.5, Urdu RTL 9, 200%/motion 9.
Remaining gap: the pawn scene is a faithful flat rendition of the design's glossy 3D
figures (gloss streaks and disc reflections approximated in the painter); slide art is
stylised rather than dimensional. Urdu title uses a capped text scaler (32 base,
max 1.3x), mirroring the prototype's own per-element caps; counter stays LTR-isolated.

### R-01 requester home — 8.9
Layout 8.5, Colour 9, Typography 9, Components 9, Icons 8.5, Urdu RTL 9, 200%/motion 9.
Remaining gaps: the hero drop is a taller teardrop than the design's rounder drop;
the two sample-hospital chips wrap onto two rows; the greeting shows the store profile
name instead of the design's sample name (honest sample data).

### R-02 need blood — 8.9
Layout 8.5, Colour 9, Typography 9, Components 9, Icons 8.5, Urdu RTL 9, 200%/motion 9.
Remaining gaps: the hero stays inset in the scroll list instead of full-bleed (a fixed
hero overflowed the body column at 200% text, so the hero scrolls with the form);
the title wraps to two lines beside the back arrow and urgency pill; the disclaimer
link sits on its own line so it wraps safely at 200%; the stepper's small "Units"
caption was removed so the heading stays the single `Units` text (semantics still
announce the count); the dock button is outlined while the form is invalid and filled
red once it can submit; blood tiles are taller drops than the design's.

### Process notes (for the next screens)
- `TextScaler.clamp` does not exist in this Flutter version: clamp via
  `TextScaler.linear(MediaQuery.textScalerOf(context).scale(1).clamp(min, max))`.
  Manual `fontSize * scale` double-applies the ambient scaler -- avoid.
- A `Flexible`/`Expanded` is only legal inside a Flex. Keep flexes out of
  `TextButton.icon` labels (the `material_ui` shim's icon button) and out of
  `Wrap` children.
- Widget tests run in the Ahem font: a 200% overflow in tests can be invisible in
  goldens (real font). The R-02 header pill overflowed by exactly the Ahem
  `EMERGENCY` width; giving the title and pill fixed flex shares (2:3) fixed both
  the test and the 1x truncation.
- `find.text` skips offstage widgets, so duplicated visible labels
  (`Units` heading + stepper caption) broke `scrollUntilVisible`/`findsOneWidget`.
- Header-in-Column (fixed hero) overflowed at 200% because dock + nav + hero exceed
  the body height; heroes that exceed the viewport must stay in the scroll flow.
- Next bespoke screen: R-03 (5th and last of this pass), on the user's NEXT.

## 2026-12-23: R-03 hospital picker bespoke-polished and scored (8.9)

R-03 (`HospitalMapScreen`; router chain R-02 -> R-03 -> R-04) restyled from the master
prototype's embedded draft b6a, screen 3 ("Choose the hospital"): in-flow header with
back button and 24px w800 title, card-style filled search, 330px crimson radial map
hero (r32) with a white-road painter and plus marks, a rotated teardrop pin with a
dark plus (tap toggles the two sample hospitals), a glass sample pill, a white
distance label, 44px deep-crimson hospital icon boxes with bold names, and a 56px
manual-entry outlined button. Logic untouched: draft hydration, search filter, and
the draft save on confirm.

Score 8.9 (Layout 8.5, Icons 8.5, all other categories 9). Gaps: the map hero is
330px against the design's 390px (viewport fit); the demo banner and glass sample
pill are retained as honest demo affordances; the design's single result card is our
two-row sample list; the pin's plus renders as a times under the Ahem test font
(cosmetic, real on device); roads are straight chords rather than the design's
street web. Compare: `docs/visual/R-03_compare.jpg`. This closes the five-screen
bespoke pass (G-11, G-03, R-01, R-02, R-03).

Next bespoke screen: R-04 upload requisition (draft b6a, screen 4), on the user's
NEXT. Backend wiring still waits for the user's GO.
