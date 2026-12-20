# LifeLink Build Brief (working copy)

This working brief is governed by the full **LIFELINK: AREENA BUILD BRIEF (FULL SRS, FLUTTER APP + BACKEND + AI AGENT + PORTALS)** supplied by the project owner on 2026-12-20. That full prompt is the canonical instruction; preserve it when handing this repository between sessions. The user-provided prompt and the SRS/Design Bible take precedence over this short handoff copy.

## Mission and authority

Build the complete LifeLink Pakistan pilot: 57 Flutter Android screens, full Supabase backend, SRS matching/decision-support agent plus separate ML service, and 23 React portal screens (11 staff, 12 admin). Total target: 80 screens. Demo mode must work without credentials. No chatbot. Build the app for an owner-produced release APK. Do not claim any unverified behavior works.

Authority: (1) LifeLink SRS for behavior, privacy, wording, numbers, data and tests; (2) LifeLink Design Bible and approved screen designs for visual language/motion; (3) the owner's full Areena brief; (4) HTML prototypes/screenshots. SRS wins conflicts. Use only the logo palette, English and Urdu RTL, light/dark, accessible layouts, and safe medical language. Never invent clinical/legal thresholds, emergency contacts, hospital data, statistics or credentials. Use clearly labeled configuration placeholders and add unresolved decisions to `OPEN_QUESTIONS.md`.

Source folder: https://drive.google.com/drive/folders/1IYHaGL8RANeSvD1cttyugjdHVdqNe5p4?usp=sharing
Repository branch: `feat/f0-flutter-foundation`.

## Stage order

A. Flutter Demo-mode app and all 57 mobile screens. B. Supabase schema, RLS, functions, jobs and live wiring. C. Rule/ML agent and evaluation gates. D. Staff/Admin portals. E. Hardening. Work continuously; commit after each batch with a matching `PROGRESS.md` update. At every stage end, provide a ZIP including `.git`. The user connects Supabase; provide exact setup instructions and secret names only. Never commit secrets. Default QR TTL is 600 seconds. Do not claim backend readiness until its CI is green.

## Non-negotiable behavior and safety

- SRS privacy, state machines, error codes, consent, retention, rate limits and matching rules are acceptance criteria.
- LifeLink coordinates and does not determine medical fitness. Required wording includes “appears eligible, confirmed by the blood bank” and “final screening at the centre.” No patient identity/contact before donor acceptance; no donor position to requesters; reported parties never see reporter identity.
- All data must be real in Live mode; Demo/synthetic data is visibly labelled. No secrets or service-role keys in the client, repository or history.
- Every screen needs loading, empty, error, offline and success states, English/Urdu directionality, light/dark, accessibility, 200% scale support, reduced-motion behavior, and tests. Controls must work; no TODO or placeholder screens.
- Use design and motion tokens, shared widgets, bundled approved assets only, secure storage, local cache/outbox, and Demo/Live repository parity. Build no new medical/legal rules.
- Stage C ranker remains the permanent fallback; ML is gated, explainable, pseudonymized and uses only allowed features. No chatbot.
- Staff portal is bank-isolated, keyboard-first, has visible focus/shortcuts, USB scanner support, 30-minute idle timeout and OTP step-up for destructive actions. Admin is a separate domain and sees aggregate-only location data.

## Quality and handoff

Keep `PROGRESS.md` accurate against code. Run formatter, analyzer and tests file-by-file with bounded background execution; never weaken a failing test. Zero analyzer findings is the target. CI must build debug-signed APKs without signing secrets and upload artifacts; backend, portal and ML jobs must test their systems. Keep only necessary code, tests, README files, `OPEN_QUESTIONS.md`, this file and `PROGRESS.md`; no reports/evidence. At handoff, commit work in progress, reconcile progress, list verification limits, and continue at the exact `NEXT STEP`.
