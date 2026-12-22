NEXT STEP: D-03, D-16, D-17, D-18, D-19, D-20, and G-13 through G-20 are rebuilt and individually committed. D-19: `c063bcc`; D-20: `658fa20`; G-13/G-14: `1086712`; G-15: `f98d843`; G-16: `49e9f56`; G-17: `df95def`; G-18: `123fa7e`; G-19: `e4514c7`; G-20: `82db5f0`. Focused G-17 FAQ, five G-18 guide-topic tests, and G-19→G-20 report flow/empty-state tests pass. G-18/G-19 targeted analysis completes with no warnings/errors (line-length infos only). Older G-13–G-16 widget suites remain unverified after test-compiler crashes. G-21 is implemented and its CTA/fallback test passes; commit it individually, then complete G-22 and push cards. Visual review for D-03/D-04/D-05 remains limited: the available `LifeLink_Batch4A_wip.html` omits their designs, so those screens follow the SRS and Design Bible. Never mark [x] without the user message CI GREEN <commit>. G-02/G-04 are self-designed from the SRS/Design Bible; G-05–G-07 use Batch 3A Part 1; R-02/D-15 use Batch 2B; LLBottomNav/D-06 use Batch 2A; R-15 is self-designed from FR-INV-012/Design Bible.

## Stages
- [ ] Stage A — Flutter Demo mode, all 57 mobile screens and states
- [ ] Stage B — Supabase backend and Live-mode wiring
- [ ] Stage C — Rule ranker, ML service and agent
- [ ] Stage D — Staff and Admin web portals
- [ ] Stage E — Hardening and end-to-end verification

## Latest validation (donor journey continuation)
- Targeted analysis clean for D-03, D-08, D-10 through D-14, D-16 through D-18 and app routing; D-03 questionnaire suite (8 tests), D-16–D-18 library suite (22 tests), and donor journey suite (42 tests) pass. D-08 acceptance now requires complete stored self-declaration answers and per-request reconfirmation.
- Not a CI-green declaration; no screen is marked [x]. Android APK build remains blocked by missing Android SDK.
- D-08 declaration and accept: three confirmations, requester privacy/final-screening disclosure, and accessible slide-to-accept control retain DemoStore acceptance behavior. Targeted analysis clean; donor journey regression suite passes. D-08 is [~], pending CI and visual review.
- D-09 route preview: full-screen custom isometric route illustration with animated route reveal, mapped donor/destination markers, glass destination card, configured ETA fallback, and Demo-labelled navigation action. Tested five screen states, Urdu at 200% text in dark theme, and acceptance navigation; targeted analysis clean. Drive folder 2 `selected final UI/` was not returned by Drive search, so implemented against the D-09 reference in `/home/user/google_drive/LifeLink_Batch4A_wip.html`.
- D-10 live navigation: eased schematic marker follows the drawn route, ETA ring updates with vertically rolling digits, and a foreground `LocationService` interface is injected with a fake for tests. Demo never starts device tracking; only explicit `liveMode` plus `liveLocationConsent` starts the hook. Live fixes remain in memory, are not shown as exact coordinates, and tracking stops when leaving D-10. Five-state, 15-second ETA/marker progression, consent gate, and stop-on-arrival tests pass; targeted analysis clean. Batch 4B HTML reference checked; not using its unsupported distance/precision/ETA numerics.
- D-11 arrival QR: themed crimson glass check-in ticket displays a Demo-only signed local token, countdown/expiry border, refresh, and simulated scan outcome; Urdu 200%/dark and five page states pass.
- D-12 thank-you: custom-painted burst hero, reduced-motion handling, sample-only status and explicit no-record state; does not claim donation completion without simulated staff outcome. Urdu 200%/dark and five page states covered.
- D-13 deferral: gentle illustrated hero, neutral no-reason-required copy, locally persisted optional reminder preference clearly marked unscheduled in Demo, and repeatable confirmation. Urdu 200%/dark and five page states tested.
- D-14 eligibility: sample-only halo hero, configured cooldown/date display with medical-review disclaimer, responsive hero height at 200% text, and no eligibility decision beyond supplied sample configuration; Urdu/dark/200% and five states tested.

## Mark key and Demo scope
- [ ] Not started · [w] wireframe/template requiring a design-faithful rebuild · [~] built from its design in this session · [x] only after CI GREEN <commit>.
- Demo mode is a COMPLETE playable app with labelled sample data (Part 12.1); never leave screens empty or suppressed.

## Demo persistence plumbing
- [~] Local DemoStore persists preferences, profile, inbox, drafts, reports, requests, donor history, campaign bookings and outbox; UI wiring remains incomplete. The app now restores and persists language, theme mode, large-text mode, role, terms acceptance, notification preference and separate location choices; targeted widget verification passes.

## Demo journey tasks (rebuild, lost with the previous workspace)
- [~] Persist donor availability locally. D-06 restores and updates the local availability switch.
- [~] Donor home has a clearly labelled sample alert and campaign; play D-06 → D-07 → D-08 → D-09 → D-10 → D-11. D-06 reads the baseline sample alert or latest active requester-submitted sample request, links to D-07, and exposes a sample campaign link. D-07/D-08 show that request's sample fields; accepting it updates both `requests` and `activeRequest` to `accepted`. D-09/D-10 use the stored configured sample ETA when present; the route marker eases along the schematic path and the accessible ETA ring/digits update on 15-second ticks. D-10 changes the shared request to `on_the_way`. Donor end-to-end journey remains incomplete.
- [~] Persist editable local profile fields: date, gender and blood group. D-01 saves sample profile entries and D-02 saves the self-declared group to DemoStore.
- [~] Label Demo OTP code 246810; accept it locally and send no real SMS. G-05 now routes to G-06, which shows the labelled code and advances only on an exact match; no bypass, resend claim, or unsupported expiry/rate numbers are presented.
- [~] Route location setup according to the saved role. G-07 selection is stored and restored; G-10 saves separate coarse-area/live-location preferences and routes requester to R-01, donor/both to D-01, or an unset role back to G-07.
- [~] Provide direct Demo entry points for donor and requester journeys. G-04 visibly labels Demo mode/sample data and offers separate donor D-06 and requester R-01 launches; selected Demo role is saved locally.
- [~] R-04 reads the saved requester draft on entry; a widget test seeds a persisted requester draft, navigates into R-04, and verifies group/component/units/hospital summary.
- [~] Request submissions are visible as D-06 sample alerts and donor acceptance updates the shared requester record; live requester timeline/map/contact integration tests remain pending.
- [~] Demo QR is a locally HMAC-signed, one-use token with 10-minute expiry, local offline cache, refresh, expired state and a depleting final-minute border. The Demo-labelled simulated staff scan updates the shared request to arrived and presents Donated/Deferred choices.
- [~] Persist language, theme, large-text mode, donor availability, quiet hours, inbox read state, notification preference, report/request drafts and profile preferences through DemoStore. A restart-style widget test rebuilds LifeLinkApp and verifies notification preference, inbox read state, requester/report drafts and the restored report field; other form-specific draft variants remain to be covered.
- [~] Inbox and profile show labelled sample content; verify remaining notification preference states and profile fields during the relevant rebuild batches.
- [~] G-19 creates a local report visible in G-20; report submission is local-only and G-20 no longer invents review outcomes.
- [~] G-22 probes network reachability and displays offline/online/checking plus persisted queued actions; Demo remains explicitly local and does not sync to a live backend.

## Screens (80)
### General/mobile
- [~] G-01 Splash
- [~] G-02 Language — self-designed after checking the supplied Batch 3A WIP HTML and final ZIP (neither contains a language picker); English/Urdu cards persist and switch the app locale immediately, with an interactive LTR/RTL preview and route to Language and theme in G-15.
- [~] G-03 Onboarding
- [~] G-04 Welcome (guest) — self-designed after checking the supplied Batch 3A WIP HTML and final ZIP (neither contains a guest welcome screen); one-sentence value proposition, phone/guest actions, donor/requester Demo entries, guest help and eligibility disclosure, and no unlabelled aggregate counts.
- [~] G-05 Phone entry — compared with Batch 3A Part 1 light/dark references; rebuilt as crimson progress hero with code-entry form, +92 prefix, privacy copy and explicit local Demo action. 200% type layout switches to a stacked phone field and compact action.
- [~] G-06 OTP — compared with Batch 3A Part 1 light/dark references; rebuilt with the shared quarter-progress drop hero, six accessible digit boxes, exact local Demo code handling and explicit no-SMS disclosure. No unsupported expiry or resend timer is shown.
- [~] G-07 Role choice — compared with Batch 3A Part 1 light/dark references; rebuilt with donor/requester illustrated choice cards, Both selection, persisted role behavior and pinned Continue. Large text reflows cards into scrollable full-width tiles.
- [~] G-08 Consent — rebuilt against Batch 3B: full-height shield hero, scroll-linked progress ring, three policy cards, legal-review placeholder, persistent medical disclaimer above consent action, and read-to-end unlock. Full approved policy remains pending OQ-11.
- [~] G-09 Notification primer — Batch 3B bell hero and four alert-purpose cards; Android permission check/request uses PermissionService, records only granted/provisional status, offers app settings after permanent denial, and Not now advances without a request. Demo factory and widget tests use FakePermissionService.
- [~] G-10 Location primer — Batch 3B map hero, separate default-off area/live switches, OS permission requested only on opt-in, approximate allowed for area only, precise foreground required for live sharing, permanent-denial settings route, and role-based continuation preserved. No background permission.
- [~] G-11 Inbox — rebuilt with crimson header, persistent All/Urgent/Updates filters, DemoStore-backed sample notifications/read state, and a constrained urgent empty state.
- [~] G-12 Profile hub — reference-style crimson profile medallion, local sample profile/group/history facts, persisted role selector, grouped account/privacy rows, and explicit Settings summary/route.
- [~] G-13 Edit profile — Batch 7 ID-card hero with live name/initials and schematic decorative map, saved local profile fields, month/year privacy copy, gender/weight/area/email inputs, self-declared/verified blood-group status with local request-only review action, OTP-gated phone-change explainer, requester-only view, conflict/pending variants, discard confirmation, validation, English/Urdu and dark/200% layouts. Targeted widget tests are written, but the Flutter test compiler exited unexpectedly twice (test written, not run); targeted analysis is clean.
- [~] G-14 Settings — Batch 7 collapsing SliverAppBar hero with section-jump chips; locally persisted alert preferences, locked emergency control with D-19 route, language/theme, privacy, accessibility, export/delete local-only flags with explicit no-server/no-deletion copy, undo, and sign-out confirmation. Common five states plus permission/availability/export/deletion variants, bilingual/RTL, dark/200% and reduced-motion-aware section navigation. Targeted tests written but not run after two Dart compiler crashes; targeted analysis is clean.
- [~] G-15 Language and theme — Batch 8 theme/light/dark/system and English/Urdu controls persist through app callbacks; hero appearance responds with a reduced-motion fallback, and the preview uses the saved sample profile while explicitly not changing donor status, matching or alerts. Common five states and Urdu RTL/dark/200% test coverage are authored. Targeted analysis is clean; widget test not run after the two prior compiler crashes per continuation rule.
- [~] G-16 Privacy and data — Batch 8 consent page with separately persisted default-off approximate-area and precise-live-location choices, opt-in SMS and analytics preferences, Demo-no-GPS/no-SMS disclosure, terms/privacy review links, D-19 Do not contact entry, local-only export/deletion status, and DemoStore restoration. All five common states and Urdu RTL/dark/200% layouts have authored coverage. Targeted analysis clean; widget tests remain written, not run after two test-compiler crashes.
- [~] G-17 Help centre — Batch 8 offline-searchable bilingual FAQ with Demo-local/consent/location answers, medical decision disclaimer, eligibility-guide route, emergency-number OQ-09 placeholder without fabricated numbers, and G-19 report route; clear-search and empty-results support. The focused search/FAQ widget test passes; common five states plus Urdu RTL/dark/200% tests are authored. Initial analyzer attempts stalled; the later G-18 targeted analyzer completed without errors.
- [~] G-18 Guide detail — Batch 8 bilingual chapter guides for donation, eligibility, medical disclaimer, terms, and privacy; FAQ/settings links select their topic, chapters expand locally, and legal/privacy/sample content is clearly marked as pending review. Five topic widget tests pass; targeted analysis completed without errors (28 line-length infos, no warnings/errors).
- [~] G-19 Report a problem — Batch 8 local-only report form with persisted category/description draft, five issue categories, non-empty description requirement, 2,000-character cap, explicit no-upload/ no-server disclosure, OPEN sample report saved only to this device/session, and success state linking directly to G-20. G-19→G-20 flow test passes.
- [~] G-20 My reports — Self-designed local report list and empty state; category/status only (never reporter details), explicit not-sent outcome, honest local OPEN pill, and no progress bar implying remote review. Empty-state and G-19→G-20 flow tests cover no fabricated RESOLVED outcome.
- [~] G-21 Update required — Self-designed non-dismissible update gate, sample-version disclosure, and explicit store-link-not-configured dialog (no invented listing or version). Targeted widget test verifies CTA and honest configuration fallback.
- [w] G-22 System states

### Donor/mobile
- [~] D-01 Donor basics — Batch 3B donor-drop/map hero with live initials, step/back continuity, local profile persistence, and self-reported-not-clearance disclaimer; age checks enforce the SRS configured-default range of 18–60 in Demo. The SRS and Design Bible were located in `/home/user/google_drive`; FR-DON-002 and SR-024 specify a configurable maximum with default 60, correcting the earlier assumption that no maximum was specified.
- [~] D-02 Blood group — Batch 3B preview-drop hero with selected group, eight LTR choices, self-declared/blood-bank-confirmation copy, and Urdu/200%-text test.
- [~] D-03 Health questionnaire — config-backed 9-question bilingual Demo self-declaration, exact OQ-03 sample/review label, one-card yes/no stepper, autosave and resume in donor profile, progress/back/final summary, and neutral staff-review note. A Yes never blocks registration. D-08 links to stored answers, routes to D-03 for completion/review, and requires per-request reconfirmation before accepting. Tested all five states, config round-trip, resume, Yes-through-registration, Urdu RTL/dark at 200% text. The available Batch 4A WIP HTML has no D-03 design; uses the Design Bible shield hero and token-based card/stepper.
- [~] D-04 Location consent — two separate default-off approximate-area and precise live-location choices; requests foreground permission only on opt-in, safe continuation after denial, and system-settings shortcut after permanent denial. Approximate/precise permission requirements are enforced separately. Based on FR-DON-003/013 and the Design Bible; the available Batch 4A WIP HTML has no D-04 screen design.
- [~] D-05 Registration complete — uses the configured Batch 3B hero, provides next-step copy, and labels badges/levels as Release 2 rather than implying a verified donation. Based on FR-DON-016 and the Design Bible; the available Batch 4A WIP HTML has no D-05 screen design.
- [~] D-06 Donor home — rebuilt from Batch 2A reference; preserves local availability, sample alert/campaign, Demo labels, and D-07 routing.
- [~] D-07 Alert detail — rebuilt with reference-style crimson need hero, blood group medallion, response-window panel and compact request facts; unavailable deadline/distance remain explicitly unconfigured.
- [~] D-08 Declaration and accept — three affirmations and an accessible Demo slide-to-accept control; behavior is local-only. Targeted analysis and donor-journey regression pass; requester privacy and medical disclaimer are retained.
- [~] D-09 Accepted, route preview — D-08 WIP HTML isometric map reference: full-screen map illustration, eased route reveal, source/destination markers, glass destination card, configured ETA or explicit unconfigured state, and Demo-only navigation; tested five states and Urdu at 200% text/dark mode.
- [~] D-10 Live navigation — moving route marker/easing and rolling ETA ring, schematic map with no invented distance/ETA; foreground service interface, consent/live-mode gate, fake service test, stops on leaving screen.
- [~] D-11 Arrival QR — signed local Demo token inside an animated expiry ticket with sample blood-group/unit header, used/expired states, refresh, simulated staff scan, and Urdu/200% dark-mode regression coverage; all five page states tested.
- [~] D-12 Thank-you — illustrated reduced-motion burst hero with explicit Demo-only sample outcome vs preview-only no-record state; five states, Urdu/200% dark accessibility coverage.
- [~] D-13 Deferral — no-pressure custom illustration, reason-free response, persisted optional reminder preference with no false scheduling claim, and Urdu/200% dark tests.
- [~] D-14 Eligibility and cooldown — sample-only halo hero, configured sample date/cooldown and pending-review disclaimer, responsive at Urdu/200% dark text; five states covered.
- [~] D-15 Donation history — Batch 2B activity composition, Requests route, year filters derived from saved sample history, timeline cards, and eligibility disclaimer without invented claims.
- [~] D-16 Campaigns — Batch 5 date-tile glass cards, code-drawn illustrated community hero with reduced-motion entrance, three interactive filters, sample dates/distances/slot counts copied from Batch 5 and labelled Demo only, link to D-17/D-20; five states and Urdu RTL/dark/200% test.
- [~] D-17 Campaign detail and booking — Batch 5 code-drawn festival/blood-drop hero, accessible sample slot picker with full-slot waitlist, persistent local booking/waitlist, Demo check-in QR preview labelled not valid for live use, confirmation before cancellation; all five states and Urdu/dark/200% tested.
- [~] D-18 Badges (R2) — Batch 5 illustrated level path for First Drop/Lifesaver/Hero with code-drawn painter and reduced-motion-aware sparkle only on unseen blood-bank-verified award records; locked criteria remain unconfigured, no thresholds/streaks/guilt/statistics invented, recognition-only disclaimer; five states and Urdu/dark/200% tests.
- [~] D-19 Availability and quiet hours — local DemoStore persistence for availability/end date, quiet-hour times, emergency override, daily alert cap, and confirmed Do not contact; custom dial, date validation, save action, English/Urdu RTL, dark/200% layouts, all five screen states, reduced-motion-neutral rendering and semantics. Targeted widget tests written; test compiler exited unexpectedly twice (not run to completion), and analyzer stalled in this environment.
- [~] D-20 Nearby centres — Batch 5 schematic map with dark-mode palette, selectable sample centres, open/accepting/campaign filters, sample-only centre hours/distances/stock, location-off/no-centres/stock-unverified/centre-closed/maps-down variants, and Demo-only directions/call actions. English/Urdu RTL, all five common screen states, 200% text and semantics covered in targeted tests. A filtered D-20 test body passed, but the Flutter test runner also reported a Dart compiler crash and exited non-zero; targeted suite is written, not run to completion. Analyzer remains stalled in this environment.

### Requester/mobile
- [~] R-01 Requester home
- [~] R-02 Need-blood form — checked against Batch 2B and rebuilt with crimson header, no-invented response-time notice, urgency chips, drop-shaped blood-group choices, bottom summary/action dock and shared nav; field-level errors and 200% dock are tested.
- [~] R-03 Hospital picker
- [~] R-04 Upload requisition
- [~] R-05 Review and submit
- [~] R-06 Waiting and verification
- [~] R-07 Status timeline
- [~] R-08 Live map
- [~] R-09 Donor contact card
- [~] R-10 Closure and feedback
- [~] R-11 My requests (Activity hub)
- [~] R-12 Create series
- [~] R-13 Series detail
- [~] R-14 Cancel confirmation
- [~] R-15 Blood bank stock

### Staff/portal
- [ ] S-01 Staff login
- [ ] S-02 Bank dashboard
- [ ] S-03 Verification queue
- [ ] S-04 Request review
- [ ] S-05 Matching monitor
- [ ] S-06 Inventory grid
- [ ] S-07 Unit add and detail
- [ ] S-08 Scan and record donation
- [ ] S-09 Campaign manager
- [ ] S-10 Donor lookup
- [ ] S-11 Bank reports

### Admin/portal
- [ ] M-01 Dashboard
- [ ] M-02 Users
- [ ] M-03 User detail
- [ ] M-04 Partner banks
- [ ] M-05 Complaints
- [ ] M-06 Configuration console
- [ ] M-07 Audit log
- [ ] M-08 Demand map
- [ ] M-09 Forecast and ML monitor
- [ ] M-10 System health
- [ ] M-11 Feature flags
- [ ] M-12 Reports and exports

## Backend checklist
- [~] Initial schema, RLS, seed and selected workflow/QR RPCs and Edge Functions exist; incomplete and not CI-verified.
- [ ] Full SRS schema, deny-by-default RLS and authorization/IDOR/concurrency tests.
- [ ] Auth hook, OTP limits, storage validation, realtime privacy/policies, retention/anonymization and scheduled jobs.
- [ ] Remaining SRS endpoints, staff RPCs, notification dispatch, jobs and idempotent offline outbox.
- [ ] Local Supabase CI with migrations, pgTAP and Deno tests green; exact setup README.

## ML checklist
- [ ] Rule ranker with configured weights, top-three reasons and fairness slots.
- [ ] FastAPI service, Docker hardening, health/readiness, 500-candidate contract and 300 ms fallback.
- [ ] Allowed-feature/privacy/fairness tests, outcome logs, drift/metrics and reproducible synthetic generator.
- [ ] Forecast baseline/gradient boosting, model registry/cards, shadow/promotion/rollback gates and audited overrides/fraud score.

## Portal checklist
- [ ] Shared React 18/TypeScript/Vite/TanStack/Tailwind design-token package.
- [ ] Staff S-01–S-11, bank isolation, scanner input, keyboard shortcuts, idle timeout and OTP step-up.
- [ ] Admin M-01–M-12, separate-domain setup, aggregate-only locations and configuration/audit flows.
- [ ] Keyboard/a11y/Playwright mocked CI and live-configured tests.

## Known issues
- G-01–G-22 and D-01–D-20 code paths exist as WIP. Batch 3B screens G-08/G-09/G-10/D-01/D-02 have been visually rebuilt and wired; 7 permission-primer widget tests, onboarding, donor journey, and donor persistence suites pass; targeted analysis reports no issues. Android APK build could not run because the workspace has no Android SDK. No screen is marked [x] or CI-green.
- R-01 home tests now use bounded pumps; shared test helpers disable perpetual R-01/R-06 motion before the app is pumped and reset the test override after each test. `requester_home_test.dart` passes all five tests, and R-02–R-04 plus R-05–R-07 regression suites pass. `pumpAndSettle` has been removed from all tests. Targeted analyzer first timed out; the single retry reported one unused import, which was removed, but analysis was not rerun after that fix under the one-retry limit.
- R-02–R-04 are implemented and routed from Batch 2B/6A; their analysis and requester-flow widget tests passed. R-04's attachment is a labelled local Demo sample; real file upload is not implemented.
- R-05 is implemented from Batch 6A with local idempotent Demo submission, duplicate warning and offline outbox; its analysis and status-flow tests passed.
- R-06 is implemented from Batch 6A with verification, more-info, rejection, cancellation and privacy-safe sample states; its analysis and status-flow tests passed.
- R-07 is self-designed from SRS §7.3 because Batch 6B was absent; it implements the submitted→verified→searching→alerted→accepted→on-the-way→arrived→fulfilled Demo timeline. Analysis and status-flow tests passed.
- R-08–R-10 are implemented from the Design Bible/SRS and routed from R-07. R-08 has a schematic sample map, clearly labelled sample partner-bank stock and simulated alert/donor counts, sample ETA, and a persisted consent toggle that gates a ~100 m rounded donor marker until acceptance plus consent. R-09 shows only a sample donor profile for accepted/on-the-way/arrived open requests, hides it after cancellation, and has no real calling/messaging. R-10 saves one local outcome once, with optional private 1–5 rating/feedback, and never queues feedback for public or backend delivery. No live location, stock, contact, or donor assertion is made. Targeted analysis found no issues; five new R-08–R-10 widget tests and six R-05–R-07 regression tests passed.
- R-11 follows the available Batch 2B Activity hub design: Donations/Requests primary segmented tabs, Active/Closed requester filters, status pills and unit progress, sample request cards, bottom navigation, and empty/loading/error/offline states. It reads saved local requests, links active cards to R-07, and offers request creation from the empty state. English/Urdu ARB strings, RTL flow, theme surfaces, responsive text, reduced-motion segment transitions and semantics are included. Three R-11 widget tests passed. Targeted analyzer was run with one retry; the retry reported a single line-length info, fixed immediately afterward; no third run was made per the one-retry limit (so final analyzer status is not confirmed).
- R-12 is a locally persisted, Demo-labelled recurring-series form. It validates units and the SRS 1–52 occurrence cap, requires a future first date and a labelled local sample supporting-document flag, builds the dated occurrence list, and leaves one-time staff approval pending. English/Urdu strings, loading/error/offline/validation/saved states, accessible fields, responsive layout and design tokens are used. The two R-12 widget tests pass and targeted analyzer reports no issues.
- R-13 is a self-designed series detail screen from SRS FR-SCH-003/004/005 and the Design Bible; it shows pending approval, dates/count, per-occurrence donor commitment sample data, the seven-day activation rule, and allows rescheduling or cancelling a single occurrence without ending the series. English/Urdu and loading/empty/error/offline/content states are present. Both R-13 widget tests pass. Targeted analyzer ran with one retry; its remaining line-length/raw-type infos were fixed after the retry and not re-analyzed under the one-retry limit.
- R-14 is a self-designed, routed confirmation screen from FR-REQ-012/UX-011. It states the Live-mode 60-second accepted-donor notification consequence, clearly distinguishes Demo-only local cancellation with no message, provides Keep/Confirm actions, blocks cancellation after terminal states, and updates the requester record locally so R-08/R-09 read the cancelled state. Both R-14 widget tests pass; the R-05–R-07 regression suite passes; targeted analyzer reports no issues.
- R-15 is a self-designed, routed stock-status screen from FR-INV-012 and the Design Bible. It displays sample-only OK/LOW/OUT group statuses, a sample session update age, an older-than-24-hours unverified sample bank, loading/empty/error/offline/content states, and a call affordance that sends nothing. R-08 links to it. English/Urdu strings and semantic status icons are included. Both R-15 tests pass and targeted analyzer reports no issues.
- G-08 policy text remains a non-binding sample pending OQ-11 legal review.
- Donor registration persistence, D-06 sample-alert, D-07/D-08 acceptance, and the full `donor_journey_test.dart` suite pass. FR-DON-007 now scrolls its review, travel-consent and accept controls into view with bounded pumps. Targeted analysis of `donor_journey_screen.dart` and `donor_journey_test.dart` reports no issues.
- D-11 uses an actual QR-encoded HMAC-SHA256 token with an explicitly Demo-only embedded key; token metadata is cached locally and token validity is checked against its request and 10-minute lifetime. A used flag prevents another scan; the last-minute border depletes; expired tokens can be refreshed offline. QR/token tests and donor journey tests pass; simulated scan marks the shared request arrived and displays the two sample outcome choices.
- D-12/D-13 now persist the locally simulated staff outcome. Donated is deduplicated in a read-only `donorHistory`, updates the linked requester request to fulfilled, and derives a sample cooldown from `eligibilityConfig` (84 days for male, 112 for female, explicitly pending medical review). D-14 presents the labelled configuration and next-eligible date; D-15 displays saved sample history. Deferred remains neutral, reopens matching in sample state, and does not record a donation or set cooldown. Targeted `donor_outcome_test.dart` covers both branches and requester R-07→R-10 closure; analysis and both tests pass.
- D-19 now hydrates/persists availability, optional end date, quiet-hour start/end, emergency override, daily alert cap and Do not contact through `DemoStore`; includes exact date validation, a custom quiet-hours dial, save action, and confirmation before opting out of request contact. Targeted coverage was added for persistence/rebuild, Urdu RTL/dark/200% text, and all five states. The test compiler exited unexpectedly twice (test written, not run); analyzer commands stalled, so analysis is unconfirmed. Commit: `c063bcc`.
- D-20 now uses a code-drawn schematic map (no live location/network), sample-labelled centre cards and stock, interactive filters and safe Demo-only directions/call affordances. Special preview states cover location off, no centres, unverified stock, centre closed, and directions unavailable; no live centre or inventory claims are made. Targeted filtered test body passed, but the runner then exited non-zero due to Dart compiler instability; D-20 suite is written, not run to completion, and analyzer remains unconfirmed.
- G-19 report drafts now persist locally; submitting creates an explicitly Demo-only local report, and G-20 lists the submitted category/status rather than fabricated static reports. G-20 explains the report was not sent for review. Targeted `demo_reports_test.dart` passes.
- G-22 now checks actual network reachability using a bounded DNS probe, displays checking/online/offline state, and shows persisted queued outbox actions. It accurately warns that Demo does not send or sync actions to a live backend. `demo_offline_status_test.dart` uses an injected connectivity probe and verifies offline status plus a persisted request action; analysis and test pass.
- Batch 1 visual rebuild: G-01 now uses the dark branded splash composition, raised heart/heartbeat mark, lower liquid-red wave, and explicit first-run/guest Demo actions. G-03 now has the deep-red donor route scene, light isometric map scene, and framed drop scene matching `drive_extracted/design_batch_1/LifeLink_Part1_board@2x.png`; the reading order and route logic are retained. English/Urdu RTL onboarding checks pass at 200% text, reduced-motion advances without animation, and the general onboarding regression suite passes.
- Batch 2A visual rebuild: D-06 now follows the reference's deep crimson eligibility hero, sample donor identity, availability/quiet-hours row, three donor stats, nearby sample alert, campaigns and history/preferences entry points. It retains DemoStore-backed availability, latest requester-submitted or baseline sample alert data, D-07 routing and explicit sample-data/no-real-distance labels. LLBottomNav now has an animated selected-destination blob, with reduced-motion instant fallback, plus persistent five-destination routing from D-06. Targeted analysis reported no issues; all five donor persistence/navigation tests passed, including Urdu RTL at 200% text.
- Batch 2B D-07 visual rebuild: reference-inspired dark crimson hero, blood-group medallion, urgency pill, dynamic need summary and hospital, response-window panel, three sample fact cards, and a clearly labelled Demo banner. Unconfigured distance and response deadline are not fabricated; the preserved action reviews through D-08. Targeted analysis reported no issues; donor acceptance integration test passed (D-07 request data remains shared through acceptance).
- Batch 2B G-11 visual rebuild: crimson header, unread count/mark-all-read, All/Urgent/Updates filters and sample message cards now read and update DemoStore inbox data. Empty urgent state is constrained and appears when there are no matching alerts. English/Urdu copy is supported; targeted analysis and the full general onboarding regression suite passed, including persisted read-state and empty-inbox checks.
- Batch 2B G-12 visual rebuild: crimson profile medallion and locally sourced name, self-declared blood group and donation-history count; avoids unconfigured verification and donor-since claims. Donor/requester role is saved to DemoStore; grouped account/privacy-language settings include a summary and working G-14 route. Targeted analysis and all 13 general onboarding tests passed, including role persistence and Settings navigation.
- Batch 7 G-13/G-14 rebuilt from the local `batch 7 .zip` reference and spec. G-13 saves editable profile fields only to DemoStore and does not change blood group or phone; G-14 persists preference switches and records export/deletion as local Demo flags only. Targeted analysis reports no issues. Tests were authored, but the compiler exited unexpectedly twice during G-13 execution (test written, not run); do not mark these units [x]. Commit: `1086712`.
- Batch 8 G-15 language/theme now has immediate persistent English/Urdu and System/Light/Dark choices, a reduced-motion-aware theme hero, and a sample-profile preview that does not mutate participation state. Targeted analysis clean; widget coverage is written but not run because the Flutter test compiler has crashed twice in this environment.
- G-16 consent preferences now persist in DemoStore with separate default-off coarse-area and active-request location choices; the Demo explicitly reads no GPS and sends no SMS/analytics. Terms/privacy route to the sample guide; export/deletion remain local-only flags. Targeted analysis reports no issues; tests are written but not run under the test-compiler crash continuation rule.
- G-17 now searches local bilingual FAQ content offline, distinguishes sample help from advice, directs medical/eligibility decisions to the blood bank, and exposes emergency number OQ-09 without inventing contact details. Analyzer stalled after the changes; widget tests are written but not run following the repeated test-compiler crash rule.
- Urdu RTL/text-scale corrections: G-11 uses a responsive, high-contrast filter treatment and stacked unread actions above 130% text; G-12 scales its profile medallion to avoid bottom overflow at 200%. Both were checked in golden runs with Urdu dark at 200%.
- Visual proof goldens: `test/visual_proof_goldens_test.dart` loads bundled Plus Jakarta Sans, Noto Nastaliq Urdu and Material Icons so output reflects app fonts. Twelve PNGs (English/light/1x and Urdu/dark/2x for G-01, G-03, D-06, D-07, G-11, G-12) are under `mobile/test/goldens/`; each was generated individually with `--update-goldens`, then all 12 matched in a non-update verification run.
- Demo persistence closure: R-04 now has a test that seeds the saved requester draft, routes into the screen and verifies its saved group/component/units/hospital summary. A restart-style widget test writes the notification preference, inbox read state and request/report drafts, rebuilds `LifeLinkApp`, and verifies persisted values plus restored report text and notification UI. Targeted analysis passed; R-04 flow and restart test passed.
- Batch 2B D-15 visual rebuild: activity hero with Donations/Requests tabs, locally derived year filters, read-only sample donation timeline, sample data badges and explicit eligibility disclaimer. Requests opens R-11; D-18 badges and D-14 eligibility details remain routed. Filters only display years present in saved history; widget tests verify year filtering, Requests navigation, donation outcome history and requester closure. Targeted analysis and all three donor outcome tests passed.
- Batch 2B R-02 visual check/rebuild: dark crimson header and urgency chips; response-time estimate explicitly says not configured; blood groups are custom clipped drop medallions; field-level validation remains attached to each section. Summary CTA remains pinned above five-tab navigation and switches to stacked mode at 200% text. Targeted analysis passed; all six R-02/R-04 requester request-flow tests pass, including the 200% dock/error case.
- Backend migrations, seed, selected RPCs and QR functions exist but are incomplete and unverified.
- Stage B–E remain incomplete; no web portals or ML service exist in the seed repository.
- Requested `PROGRESS (2).md` was absent from Drive; available `uploads/PROGRESS (1).md` matches the repo progress notes.
