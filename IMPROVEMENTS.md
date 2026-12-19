# Improvements and remediation ledger

| ID | Finding / improvement | Planned feature phase | Acceptance evidence | Status |
|---|---|---|---|---|
| IMP-S2-01 | G-08 disclosure remains readable and consent cannot be accepted until the required content has been reached/read. | F1 auth/onboarding | Widget + golden tests at EN/UR, light/dark, 1x/2x; end-scroll gate test. | OPEN — implement with G-08 |
| IMP-S2-02 | D-10 shows a meaningful ETA and moving route marker while live navigation is active; location/privacy states remain truthful. | F4 live response | deterministic fake-clock/location tests, widget/golden, integration/E2E; offline/GPS weak/consent off states. | OPEN — implement with D-10 |
| IMP-S2-03 | R-02 invalid required-by selection has visible, semantic field-level feedback and cannot proceed. | F3 requester | validator unit test + widget test for `aria` semantics/validation and disabled action. | OPEN — implement with R-02 |
| IMP-S2-04 | G-11 Urgent filter shows only urgent notifications; urgent-empty state has no non-urgent rows and an accurate empty state. | F2 donor core | filter unit/widget tests including empty and populated cases. | OPEN — implement with G-11 |
| IMP-F0-01 | Establish shared LL widget catalogue and cover every shared widget's design states. | F0 | Widget catalogue + goldens light/dark, EN/UR, 1x/2x. | SOURCE ADDED; RUNS NOT RUN (toolchain unavailable) |
| IMP-F0-02 | Maintain an explicit F0 theme, typography, motion, RTL, and state contract rather than app-specific ad hoc values. | F0 | token/theme/state tests and static analysis. | SOURCE ADDED; RUNS NOT RUN (toolchain unavailable) |
