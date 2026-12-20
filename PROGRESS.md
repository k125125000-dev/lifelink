NEXT STEP: Build the requester journey starting with R-01–R-06 in Demo mode; after that continue R-07–R-15 and the remaining Stage A scope.

## Stages
- [ ] Stage A — Flutter Demo mode, all 57 mobile screens and states
- [ ] Stage B — Supabase backend and Live-mode wiring
- [ ] Stage C — Rule ranker, ML service and agent
- [ ] Stage D — Staff and Admin web portals
- [ ] Stage E — Hardening and end-to-end verification

## Screens (80)
### General/mobile
- [~] G-01 Splash
- [~] G-02 Language
- [~] G-03 Onboarding
- [~] G-04 Welcome (guest)
- [~] G-05 Phone entry
- [~] G-06 OTP
- [~] G-07 Role choice
- [~] G-08 Terms and privacy consent
- [~] G-09 Notification permission primer
- [~] G-10 Location permission primer
- [~] G-11 Inbox
- [~] G-12 Profile hub
- [~] G-13 Edit profile
- [~] G-14 Settings
- [~] G-15 Language and theme
- [~] G-16 Privacy and data
- [~] G-17 Help centre
- [~] G-18 Guide detail
- [~] G-19 Report a problem
- [~] G-20 My reports
- [~] G-21 Update required
- [~] G-22 System states

### Donor/mobile
- [~] D-01 Donor basics
- [~] D-02 Blood group
- [~] D-03 Health questionnaire
- [~] D-04 Location consent
- [~] D-05 Registration complete
- [~] D-06 Donor home
- [~] D-07 Alert detail
- [~] D-08 Declaration and accept
- [~] D-09 Accepted, route preview
- [~] D-10 Live navigation
- [~] D-11 Arrival QR
- [~] D-12 Thank-you
- [~] D-13 Deferral
- [~] D-14 Eligibility and cooldown
- [~] D-15 Donation history
- [~] D-16 Campaigns
- [~] D-17 Campaign detail and booking
- [~] D-18 Badges (R2)
- [~] D-19 Availability and quiet hours
- [~] D-20 Nearby centres

### Requester/mobile
- [ ] R-01 Requester home
- [ ] R-02 Need-blood form
- [ ] R-03 Hospital picker
- [ ] R-04 Upload requisition
- [ ] R-05 Review and submit
- [ ] R-06 Waiting and verification
- [ ] R-07 Status timeline
- [ ] R-08 Live map
- [ ] R-09 Donor contact card
- [ ] R-10 Closure and feedback
- [ ] R-11 My requests (Activity hub)
- [ ] R-12 Create series
- [ ] R-13 Series detail
- [ ] R-14 Cancel confirmation
- [ ] R-15 Blood bank stock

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
- G-01–G-22 and D-01–D-20 are WIP only; no screen has passed design review and green CI verification.
- Widget-test bisect did not reach test body: Flutter reported “No tests ran” then `Bad state: Cannot add event while adding stream`; 120s timeout. Test environment/harness remains suspect; CI still needs verification.
- Donor registration/acceptance widget test timed out at 120s (tester subprocess SIGTERM); behavior remains unverified. Route-ID test passed.
- Flutter analysis has 34 informational findings; zero-findings requirement is unmet.
- All 80 screen IDs are present exactly once; screen names/design labels still need source-by-source verification.
- G-08 legal text is not configured; current sample policy is non-binding, pending OQ-11 review.
- Full 80-screen SRS scope is incomplete; no web portal or ML service exists yet.
- Backend CI is not green/verified. Do not claim backend readiness.
- `AREENA_BRIEF.md` is a concise working copy, not a verbatim duplicate of the full user prompt.
