# F0 Evidence Report

**PHASE:** F0  
**DATE:** 2026-12-19  
**COMMIT:** populated after local commit in this workspace (see final response for full hash).  
**Branch:** `feat/f0-flutter-foundation`  
**Remote/push:** no remote configured; no GitHub credential or push attempted.

## Built

- Monorepo directories: `/mobile`, `/web/staff`, `/web/admin`, `/supabase`, `/ml`, `/design`, `/docs`, `/.github/workflows`.
- Root `.gitignore`, README, CONTRIBUTING, OPEN_QUESTIONS, IMPROVEMENTS, CHANGELOG and `docs/traceability.csv`.
- Flutter F0 authoring sources: palette tokens, themes, motion tokens, shared LL widget library, LLBottomNav shell, EN/UR ARB assets and loader, go_router paths/shell, async state components, OpenAPI-based fake API boundary, widget catalogue, widget/state/localization/golden-harness tests.
- CI workflow `.github/workflows/ci.yml` now runs build_runner, formatting, Flutter analyze/tests, and Supabase pgTAP RLS tests; later Flutter checks are attempted even if an earlier check fails, and any step error fails its job. CI awaits the user's push; no CI run is claimed yet.
- Supabase project skeleton, `profiles` RLS migration, seed placeholder and pgTAP RLS test.
- G-02/G-04 are not implemented in F0; their DRAFT status and F1 rebuilding requirement are recorded. D-03–D-05 are deferred to F1. User scheduling for R screens (F3), Staff (W1), Admin (W2) is recorded.
- The prior HTML patches remain references only at `design/reference_html/`; they are not considered Flutter fixes.

## Toolchain availability

- Flutter SDK: **NOT AVAILABLE** (`flutter` not found).
- Dart SDK: **NOT AVAILABLE** (`dart` not found).
- Android SDK platform-tools / `adb`: **NOT AVAILABLE**.
- Android command-line tools / `sdkmanager`: **NOT AVAILABLE**.
- Java: **AVAILABLE**, OpenJDK 21.0.13.1.
- Git and zip: **AVAILABLE**.
- Supabase CLI / Docker: **NOT AVAILABLE** in the authoring environment.

## Tests / verification

**Flutter tests:** 0 passed / 0 failed / 8 NOT RUN (Flutter toolchain absent); 2 golden cases SKIPPED pending approved baselines.  
**Supabase pgTAP tests:** 0 passed / 0 failed / 1 NOT RUN (Supabase CLI and Docker absent).  
**Goldens:** NOT RUN; baselines have not been generated or approved.  
**Android build/install:** NOT RUN; Flutter/Android SDK absent.  
**Static workspace checks:** directory/file/CSV structure checked by local Python; this is not a Dart analyzer or compile result.  
**Coverage:** not measured.  
**P0 traceability:** foundation rows in `docs/traceability.csv` all remain NOT RUN until proper toolchain verification.

To verify when dependencies are available:

```sh
cd mobile
flutter pub get
flutter gen-l10n
 dart format --set-exit-if-changed lib test
flutter analyze
flutter test
cd ..
supabase start
supabase test db
```

## Defects, improvements, and open questions

- Open S2 improvements: 4 (G-08, G-11, R-02, D-10), logged in `IMPROVEMENTS.md`. They must be implemented and tested with their owning feature phases before release; no waiver exists.
- S1: 0 newly evidenced in F0; the foundation is not a product release audit.
- S3/S4 carryover: unchanged from `/home/user/audit/step0-final-audit-report.md`; not remediated in F0.
- Open questions: OQ-F0-01 through OQ-F0-05 in `OPEN_QUESTIONS.md`, including design owners, source repo/remote, missing toolchain, and approved Urdu font/license.

## Stop decision

F0 source scaffolding is authored, but the Part 11 F0 exit gate is **NOT VERIFIED** because Flutter/Dart/Android/Supabase tooling is absent. No screens/features beyond the foundation catalogue are claimed built, and no S2 fix is claimed integrated. Stop here and wait for the user's next **GO** after the required verification setup.
