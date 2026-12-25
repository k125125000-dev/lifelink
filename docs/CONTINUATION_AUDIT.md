# LifeLink: continuation audit (Phase A)

Date: 2026-12-23. Branch: `arena/93539d47-lifelink` (PR #1). Statuses are conservative: nothing is DONE-VERIFIED
because no screen has been compared with its design source.

## 1. Access proof

| Source | Result |
|---|---|
| Repo `k125125000-dev/lifelink` (public) | OPENED. Commit `1466a754` is an ancestor of this branch. |
| Reference repo `MrShabanDev/Life_link_final_App` | Readable (HEAD `b6fad98`). Nothing pushed, not reviewed in depth. |
| Drive UI folder `1HKOK...` | LISTED. 2 ZIPs, SRS docx, Logo folder. |
| `selected final UI.zip` (49,539,720 B) | **NOT OPENED**: over the connector's 25 MB cap; download host blocked. |
| `All screen preview in in one file of life link.zip` (94,492,973 B) | **NOT OPENED**: same reason. |
| Drive folder `selected final UI` (20 files) | LISTED. HTML files open as text (Batch 4B checked). **Batch ZIPs cannot be opened.** |
| SRS docx / Design Bible docx | Opened as text, partially read. |
| `areena ai instruction prompt.zip` | **NOT OPENED** (ZIP). |

**UI ZIP comparison / PRIMARY:** cannot be decided. Neither ZIP was opened, so screen IDs, format and
differences are unknown. To unblock, upload the contents to this repo under `design/` (PNG/HTML, each file
under 25 MB): at minimum batches 1, 2A, 2B, 3A, 3B, 7, 10, 11, 12.

## 2. Repository

- 117+ commits; remotes: `origin` only. Folders present: `mobile/`, `supabase/`, `.github/`. Absent: `web/`, `ml/`, `design/`.
- Flutter/Dart: CI uses the unpinned `stable` channel (lockfile needs Flutter >=3.47, Dart >=3.14). Risk: drift.
- Android flavors: none. ARB files exist, but most screen copy is inline `_copy(en, ur)` / `_c(en, ur)`.
- 467 raw `Color(0x`/`Colors.` uses outside `design_system/`.
- Local environment cannot install Flutter (hosts blocked). Flutter results come from GitHub Actions only.

## 3. Screen matrix (80)

No S-/M- screens exist. Motion IDs M01..M16, offline/slow states and reduced motion were not audited per screen.
Routes: G/R = `/screen/<ID>`, D = `/donor/<ID>`, G-01 = splash. Real backend is **N for every screen**.

| ID | Design source | Code (under `mobile/lib`) | Status | Backend | Tests | Render | Visual score | Issues |
|---|---|---|---|---|---|---|---|---|
| G-01 | batch 1 final .zip | — | DONE-UNVERIFIED | N | general_onboarding, visual_proof_goldens | rendered EN light 1x + UR dark 2x | NOT SCORED | logo restored; UR 2x button text overflows into guest link |
| G-02 | none (lean draft / self-design) | features/general/general_screen.dart | DONE-UNVERIFIED | N | demo_preferences, general_onboarding | not rendered | NOT SCORED | — |
| G-03 | batch 1 final .zip | features/general/general_screen.dart | DONE-UNVERIFIED | N | general_onboarding, visual_proof_goldens | rendered EN light 1x + UR dark 2x | NOT SCORED | rendered |
| G-04 | none (lean draft / self-design) | features/general/general_screen.dart | DONE-UNVERIFIED | N | demo_entry_points, general_onboarding | not rendered | NOT SCORED | — |
| G-05 | batch 3A final ubdated.zip | features/general/general_screen.dart | DONE-UNVERIFIED | N | general_onboarding, missing_account_states | not rendered | NOT SCORED | — |
| G-06 | batch 3A final ubdated.zip | features/general/general_screen.dart | DONE-UNVERIFIED | N | general_onboarding, missing_account_states | not rendered | NOT SCORED | — |
| G-07 | batch 3A final ubdated.zip | features/general/general_screen.dart | DONE-UNVERIFIED | N | first_launch_role_routing, general_onboarding | not rendered | NOT SCORED | — |
| G-08 | batch 3B .zip | features/general/general_screen.dart | DONE-UNVERIFIED | N | general_onboarding | not rendered | NOT SCORED | — |
| G-09 | batch 3B .zip | features/general/general_screen.dart | DONE-UNVERIFIED | N | demo_restart_persistence, first_launch_role_routing, permission_primers | not rendered | NOT SCORED | uses real OS permission; tests updated |
| G-10 | batch 3B .zip | features/general/general_screen.dart | DONE-UNVERIFIED | N | first_launch_role_routing, permission_primers | not rendered | NOT SCORED | — |
| G-11 | Batch 2B _ALL.zip | features/requester/requester_home_screen.dart | DONE-UNVERIFIED | N | donor_persistence, general_onboarding, visual_proof_goldens | rendered EN light 1x + UR dark 2x | NOT SCORED | rendered |
| G-12 | Batch 2B _ALL.zip | features/general/general_screen.dart | DONE-UNVERIFIED | N | donor_persistence, general_onboarding, missing_account_states | rendered EN light 1x + UR dark 2x | NOT SCORED | UR: "Sample donor", "Donor/Requester" still English |
| G-13 | batch 7 .zip | features/general/general_screen.dart | DONE-UNVERIFIED | N | general_profile_settings | not rendered | NOT SCORED | — |
| G-14 | batch 7 .zip | features/general/general_screen.dart | DONE-UNVERIFIED | N | general_onboarding, general_profile_settings | not rendered | NOT SCORED | — |
| G-15 | LifeLink_Batch8.html | features/general/general_screen.dart | DONE-UNVERIFIED | N | general_profile_settings | not rendered | NOT SCORED | — |
| G-16 | LifeLink_Batch8.html | features/general/general_screen.dart | DONE-UNVERIFIED | N | general_profile_settings | not rendered | NOT SCORED | — |
| G-17 | LifeLink_Batch8.html | features/general/general_screen.dart | DONE-UNVERIFIED | N | general_profile_settings, missing_account_states | not rendered | NOT SCORED | — |
| G-18 | LifeLink_Batch8.html | features/general/general_screen.dart | DONE-UNVERIFIED | N | general_profile_settings | not rendered | NOT SCORED | — |
| G-19 | LifeLink_Batch8.html | features/general/general_screen.dart | DONE-UNVERIFIED | N | demo_reports, demo_restart_persistence | not rendered | NOT SCORED | — |
| G-20 | 9 not in folder | features/general/general_screen.dart | DONE-UNVERIFIED | N | demo_reports | not rendered | NOT SCORED | — |
| G-21 | 9 not in folder | features/general/general_screen.dart | DONE-UNVERIFIED | N | g21_update_required | not rendered | NOT SCORED | — |
| G-22 | 9 not in folder | features/general/general_screen.dart | DONE-UNVERIFIED | N | demo_offline_status, g22_system_status, general_onboarding | not rendered | NOT SCORED | — |
| D-01 | batch 3B .zip | features/donor/donor_registration_screen.dart | DONE-UNVERIFIED | N | donor_journey, donor_persistence, first_launch_role_routing | not rendered | NOT SCORED | — |
| D-02 | batch 3B .zip | features/donor/donor_registration_screen.dart | DONE-UNVERIFIED | N | donor_persistence | not rendered | NOT SCORED | — |
| D-03 | none found in Batch 4A_wip.html (self-design) | features/donor/donor_registration_screen.dart | DONE-UNVERIFIED | N | health_questionnaire | not rendered | NOT SCORED | — |
| D-04 | none found in Batch 4A_wip.html (self-design) | features/donor/donor_registration_screen.dart | DONE-UNVERIFIED | N | permission_primers | not rendered | NOT SCORED | — |
| D-05 | none found in Batch 4A_wip.html (self-design) | features/donor/donor_registration_screen.dart | DONE-UNVERIFIED | N | — | not rendered | NOT SCORED | — |
| D-06 | batch 2 A.zip | features/donor/donor_registration_screen.dart | DONE-UNVERIFIED | N | donor_acceptance_flow, donor_journey, donor_persistence | rendered EN light 1x + UR dark 2x | NOT SCORED | rendered |
| D-07 | Batch 2B _ALL.zip | features/donor/donor_journey_screen.dart | DONE-UNVERIFIED | N | donor_journey, stage_a_journeys, visual_proof_goldens | rendered EN light 1x + UR dark 2x | NOT SCORED | UR: "units", "URGENT", "Whole blood" still English |
| D-08 | Batch 4A_wip.html | features/donor/donor_journey_screen.dart | DONE-UNVERIFIED | N | — | not rendered | NOT SCORED | — |
| D-09 | Batch 4A_wip.html | features/donor/donor_journey_screen.dart | DONE-UNVERIFIED | N | donor_journey, donor_navigation | not rendered | NOT SCORED | — |
| D-10 | Batch 4B.html | features/donor/donor_journey_screen.dart | DONE-UNVERIFIED | N | donor_journey, donor_navigation, location_service | not rendered | NOT SCORED | — |
| D-11 | Batch 4B.html | features/donor/donor_journey_screen.dart | DONE-UNVERIFIED | N | donor_journey, donor_outcome, donor_qr_flow | not rendered | NOT SCORED | — |
| D-12 | Batch 4B.html | features/donor/donor_journey_screen.dart | DONE-UNVERIFIED | N | donor_journey | not rendered | NOT SCORED | — |
| D-13 | Batch 4B.html | features/donor/donor_journey_screen.dart | DONE-UNVERIFIED | N | donor_journey | not rendered | NOT SCORED | — |
| D-14 | Batch 4B.html | features/donor/donor_journey_screen.dart | DONE-UNVERIFIED | N | donor_journey, donor_outcome | not rendered | NOT SCORED | — |
| D-15 | Batch 2B _ALL.zip | features/donor/donor_library_screen.dart | DONE-UNVERIFIED | N | donor_journey, donor_outcome | not rendered | NOT SCORED | — |
| D-16 | Batch 5.html / batch 5.zip | features/donor/donor_library_screen.dart | DONE-UNVERIFIED | N | donor_library_rebuild | not rendered | NOT SCORED | — |
| D-17 | Batch 5.html / batch 5.zip | features/donor/donor_library_screen.dart | DONE-UNVERIFIED | N | donor_library_rebuild | not rendered | NOT SCORED | — |
| D-18 | Batch 5.html / batch 5.zip | features/donor/donor_library_screen.dart | DONE-UNVERIFIED | N | donor_library_rebuild | not rendered | NOT SCORED | — |
| D-19 | Batch 5.html / batch 5.zip | features/general/general_screen.dart | DONE-UNVERIFIED | N | donor_library_rebuild, donor_preferences | not rendered | NOT SCORED | — |
| D-20 | Batch 5.html / batch 5.zip | features/donor/donor_library_screen.dart | DONE-UNVERIFIED | N | donor_journey, donor_library_rebuild | not rendered | NOT SCORED | — |
| R-01 | Batch 6A.html | features/requester/need_blood_screen.dart | DONE-UNVERIFIED | N | first_launch_role_routing, requester_home | not rendered | NOT SCORED | — |
| R-02 | Batch 2B _ALL.zip | features/requester/requester_home_screen.dart | DONE-UNVERIFIED | N | requester_request_flow | not rendered | NOT SCORED | — |
| R-03 | Batch 6A.html | features/requester/need_blood_screen.dart | DONE-UNVERIFIED | N | requester_request_flow | not rendered | NOT SCORED | — |
| R-04 | Batch 6A.html | features/requester/verification_wait_screen.dart | DONE-UNVERIFIED | N | requester_request_flow | not rendered | NOT SCORED | — |
| R-05 | Batch 6A.html | features/requester/requisition_upload_screen.dart | DONE-UNVERIFIED | N | requester_status_flow, stage_a_journeys | not rendered | NOT SCORED | — |
| R-06 | Batch 6A.html | features/requester/request_status_timeline_screen.dart | DONE-UNVERIFIED | N | requester_status_flow, stage_a_journeys | not rendered | NOT SCORED | — |
| R-07 | 6B not in folder | features/requester/verification_wait_screen.dart | DONE-UNVERIFIED | N | donor_outcome, requester_status_flow, stage_a_journeys | not rendered | NOT SCORED | — |
| R-08 | 6B not in folder | features/requester/donor_contact_screen.dart | DONE-UNVERIFIED | N | requester_live_closure_flow | not rendered | NOT SCORED | — |
| R-09 | 6B not in folder | features/requester/request_status_timeline_screen.dart | DONE-UNVERIFIED | N | requester_live_closure_flow | not rendered | NOT SCORED | — |
| R-10 | 6B not in folder | features/requester/request_status_timeline_screen.dart | DONE-UNVERIFIED | N | donor_outcome, requester_live_closure_flow | not rendered | NOT SCORED | — |
| R-11 | Batch 2B _ALL.zip | features/requester/requester_home_screen.dart | DONE-UNVERIFIED | N | requester_activity_hub | not rendered | NOT SCORED | — |
| R-12 | 6B not in folder | features/requester/request_series_detail_screen.dart | DONE-UNVERIFIED | N | requester_series_create | not rendered | NOT SCORED | — |
| R-13 | batch 7 .zip | features/requester/request_series_create_screen.dart | DONE-UNVERIFIED | N | requester_series_detail | not rendered | NOT SCORED | — |
| R-14 | batch 7 .zip | features/requester/request_status_timeline_screen.dart | DONE-UNVERIFIED | N | requester_cancel_confirmation | not rendered | NOT SCORED | — |
| R-15 | batch 7 .zip | features/requester/request_live_map_screen.dart | DONE-UNVERIFIED | N | requester_blood_bank_stock | not rendered | NOT SCORED | — |
| S-01 | batch 10/11/12.zip (not opened) | — | MISSING | N | — | — | NOT SCORED | — |
| S-02 | batch 10/11/12.zip (not opened) | — | MISSING | N | — | — | NOT SCORED | — |
| S-03 | batch 10/11/12.zip (not opened) | — | MISSING | N | — | — | NOT SCORED | — |
| S-04 | batch 10/11/12.zip (not opened) | — | MISSING | N | — | — | NOT SCORED | — |
| S-05 | batch 10/11/12.zip (not opened) | — | MISSING | N | — | — | NOT SCORED | — |
| S-06 | batch 10/11/12.zip (not opened) | — | MISSING | N | — | — | NOT SCORED | — |
| S-07 | batch 10/11/12.zip (not opened) | — | MISSING | N | — | — | NOT SCORED | — |
| S-08 | batch 10/11/12.zip (not opened) | — | MISSING | N | — | — | NOT SCORED | — |
| S-09 | batch 10/11/12.zip (not opened) | — | MISSING | N | — | — | NOT SCORED | — |
| S-10 | batch 10/11/12.zip (not opened) | — | MISSING | N | — | — | NOT SCORED | — |
| S-11 | batch 10/11/12.zip (not opened) | — | MISSING | N | — | — | NOT SCORED | — |
| M-01 | batch 10/11/12.zip (not opened) | — | MISSING | N | — | — | NOT SCORED | — |
| M-02 | batch 10/11/12.zip (not opened) | — | MISSING | N | — | — | NOT SCORED | — |
| M-03 | batch 10/11/12.zip (not opened) | — | MISSING | N | — | — | NOT SCORED | — |
| M-04 | batch 10/11/12.zip (not opened) | — | MISSING | N | — | — | NOT SCORED | — |
| M-05 | batch 10/11/12.zip (not opened) | — | MISSING | N | — | — | NOT SCORED | — |
| M-06 | batch 10/11/12.zip (not opened) | — | MISSING | N | — | — | NOT SCORED | — |
| M-07 | batch 10/11/12.zip (not opened) | — | MISSING | N | — | — | NOT SCORED | — |
| M-08 | batch 10/11/12.zip (not opened) | — | MISSING | N | — | — | NOT SCORED | — |
| M-09 | batch 10/11/12.zip (not opened) | — | MISSING | N | — | — | NOT SCORED | — |
| M-10 | batch 10/11/12.zip (not opened) | — | MISSING | N | — | — | NOT SCORED | — |
| M-11 | batch 10/11/12.zip (not opened) | — | MISSING | N | — | — | NOT SCORED | — |
| M-12 | batch 10/11/12.zip (not opened) | — | MISSING | N | — | — | NOT SCORED | — |

Design source names are taken from `OPEN_QUESTIONS.md` / `AREENA_BRIEF.md` and the Drive listing, not from opening the ZIPs.
Batch 6B, 9, 13 and 14 are not in the Drive folder.

## 4. Other layers

| Layer | State (static reading, not run) |
|---|---|
| Migrations | 4 files, about 19 tables, 28 policies, one storage bucket. Never applied in this session. |
| Edge Functions | `health`, `issue-checkin-qr`, `verify-checkin-qr`. |
| SQL tests | `supabase/tests/database`. NOT RUN (no Postgres/Supabase CLI in CI). |
| Scheduled jobs, realtime | None found in migrations. |
| App to backend | **Not wired.** `LifeLinkApi` has two read methods and no screen uses it; all flows use the local Demo store. |
| Staff / Admin portals | MISSING. |
| ML | MISSING. |
| CI | Flutter format, analyze, test, APK build. No secret scan, SQL or function tests. |

## 5. Summary

**Done:** 57 mobile screen IDs have code (self-reported demo flows). **Remaining:** backend wiring, 23 portal
screens, ML, design verification of every screen.

**Top risks**
1. Demo-only app: no real request, alert, or donor matching.
2. Design parity unverified; several screens are self-designed because batches are missing or unreadable.
3. Urdu gaps and RTL bidi issues (blood group order was wrong on two screens; other call sites need a sweep).
4. Unpinned Flutter version.
5. Public repository, with the uploaded source ZIP still on `main`.

**UNKNOWN:** contents of both UI ZIPs, RLS behaviour, device performance, accessibility with a screen reader,
real-device permission flows.
