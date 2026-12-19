# Contributing

## Workflow

1. Branch from `main` using `feat/<scope>` or `fix/<scope>`.
2. Keep changes scoped and cite SRS/UX IDs in commit messages (example: `F0: add theme and motion tokens (UX-001, UX-002)`).
3. Before a PR, run `dart format --set-exit-if-changed lib test`, `flutter analyze`, `flutter test`, the OpenAPI validation, and relevant Supabase tests. Attach command output/evidence; list any NOT RUN with a reason.
4. Do not push or merge a failing required check. Do not add secrets or real user data.
5. Update `docs/traceability.csv`, `docs/IMPROVEMENTS.md`, `CHANGELOG.md`, and `OPEN_QUESTIONS.md` when requirements, improvements, or decisions change.
6. Approved designs are read-only absent a written `CHANGE REQUEST:`. G-02/G-04 are DRAFT and not frozen.

## Design and accessibility

Use `design/tokens/lifelink_tokens.json` as the token source. Use `LifeLinkTheme`, `LLMotion`, and the shared LL widgets; do not add raw palette values or ad hoc durations. Every UI change must be checked in EN/UR, light/dark, text scale 1.0/2.0, with semantics and focus/48dp targets. Port S2 fixes only with their feature behavior and test evidence.

## Local toolchain

See root README prerequisites. In the F0 authoring environment Flutter/Dart/Android SDK/Supabase CLI were unavailable; no unverified test result may be called passing.
