# Baseline and fixes (CI)

| Check | Baseline `d293671` (run 51579156070) | `66b2a9f` (run 51594028897) |
|---|---|---|
| build_runner | FAIL (analyzer crash) | removed: nothing in the repo used it |
| Format | FAIL (generated token files) | PASS |
| Analyze | FAIL, 57 infos | PASS |
| Tests | 280 passed, 13 failed | PASS (293 passed on the run before the Android change) |
| Release APK | never reached | **not finished when this was written** |

## Defects found and fixed
- Splash showed a Material-icon emblem instead of the LifeLink logo.
- Urdu button labels rendered as empty boxes in goldens (no font fallback on button styles).
- Blood group showed as `+A` in Urdu on G-12. Other call sites still need a sweep.
- Catalogue golden deadlocked (font-load Future cached across test zones).
- `permission_handler` needs compileSdk 37.

## Test changes
Tests for G-04, G-09, G-10, D-01, D-08, D-09, D-19 and R-11 still described screens that had since been rebuilt.
Finders and setup were updated to the current UI (fake OS permission service, health reconfirmation step).
No test was skipped or deleted. Goldens were re-rendered; G-01, G-12 and D-07 were inspected.

## Open (seen in renders)
- G-01 Urdu at 200%: button text overflows into the guest link (S3).
- G-12 and D-07 Urdu: "Sample donor", "Donor/Requester", "URGENT", "Whole blood", "units" are English (S3).
- Original G-14 off-screen tap and donor-journey timeout were not separately reproduced.
