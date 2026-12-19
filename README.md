# LifeLink monorepo

F0 foundation workspace for LifeLink. This is a new local Git repository with Flutter mobile foundations, staff/admin web placeholders, Supabase schema/test scaffolding, ML placeholders, design tokens, and project evidence. F0 is intentionally limited to foundations and the widget catalogue; feature screens and S2 remediation behavior belong to their owning feature phases.

## Repository layout

- `mobile/` Flutter foundation (tokens, themes, motion, localization, router, app shell, widgets, catalogue, tests).
- `web/staff/`, `web/admin/` W1/W2 placeholders; no portal app source is claimed.
- `supabase/` local project configuration, first RLS-protected table, edge-function placeholder, seed, pgTAP test.
- `ml/` service/notebook/model-card placeholders.
- `design/` JSON token source and reference HTML copies.
- `docs/` OpenAPI contract, traceability, architecture/evidence documents.
- `.github/workflows/` CI workflow definitions.

## Prerequisites

Flutter stable (Dart bundled), Android command-line tools/platform-tools and SDK platform/build-tools, Supabase CLI, and Docker for local Supabase database tests. The F0 authoring environment did not have Flutter, Dart, Android SDK tools, Supabase CLI, or Docker available; those test jobs are marked **NOT RUN**, never PASS.

## Mobile

```sh
cd mobile
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter test --update-goldens  # only when intentionally updating reviewed baselines
./scripts/bootstrap_android.sh # generate Android runner after SDK install
```

## Supabase foundation

```sh
supabase start
supabase test db
```

Never put Supabase service-role keys, signing keystores, API secrets, or `.env` files in Git. Use local environment files outside the repository and supply only the public Supabase URL/anon key at runtime.

## F0 status

The widget catalogue is the only F0 screen. G-02/G-04 remain DRAFT requirements for F1; D-03–D-05 are deferred to F1. G-08/D-10/R-02/G-11 remediation is logged in `docs/IMPROVEMENTS.md` and is to be implemented with its feature screen, not as disconnected prototype patches. See `docs/F0_EVIDENCE_REPORT.md` for the Part 13.7 evidence and unavailable toolchain details.
