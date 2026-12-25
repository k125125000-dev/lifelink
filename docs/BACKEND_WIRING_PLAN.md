# Backend wiring plan (GO received 2026-12-24)

Basis: static reading of `supabase/migrations` 0001–0004, `supabase/functions` and `mobile/openapi.yaml` on 2026-12-23. Step 0 progress: the pgTAP tests (20 assertions, including RLS on every public table) pass in CI (`.github/workflows/database.yml`) against a throwaway local stack. This does not prove every endpoint below. Hosted project created 2026-12-25 (owner confirmed all three decisions): `lifelink`, ref `itdpbjhsehcjzkoqjrhq`, region `ap-south-1` (Mumbai), free plan, organization "Mr shaban". SMS: **mock OTP for now** - Supabase phone auth needs a paid provider per message, and no free production SMS route sustains real traffic in Pakistan, so development uses mock/test OTP numbers and the paid provider is chosen at launch. Repository visibility unchanged (still public) per the owner. The database password is not recorded anywhere in this repo; it can be reset in the Supabase dashboard. Wiring itself still waits for the owner's GO: no migrations have been pushed and no screen has been switched to the hosted project yet.

Today: the app has a Supabase bootstrap and `LifeLinkApi` with only `getHealth` / `getPublicSummary`, which no screen uses. All journeys run on `DemoStore`.

| Order | Screens | Endpoint | Exists? |
| --- | --- | --- | --- |
| 0 | — | Run `tests/database` in CI against a throwaway Postgres; create the Supabase project; env via `env.json` only | tests PASS in CI; hosted project created, migrations not yet applied |
| 1 | G-01, G-22 | `health` function, `rpc public_summary` | yes |
| 2 | G-05, G-06 | Supabase Auth phone OTP (needs an SMS provider: owner decision) | config needed |
| 3 | G-07, G-12, G-13 | `profiles` table, `handle_new_auth_user`, `custom_access_token_hook` | yes |
| 4 | D-01–D-06 | `rpc enable_donor_account`, `donor_profiles` | yes; health answers have no table |
| 5 | R-02–R-05 | `rpc create_blood_request` (idempotent), bucket `request-documents`, `hospitals` | yes |
| 6 | S-03, S-04 (web), R-06, R-07 | `rpc verify_blood_request`, `blood_requests`, `request_events` | RPC yes; portal not built |
| 7 | D-07, D-08 | `donor_responses`, `rpc accept_donor_request` | accept yes; matching/fan-out MISSING |
| 8 | R-09, D-09 | `rpc get_accepted_donor_contact` (contact only after acceptance) | yes |
| 9 | D-11, S-08 | `issue-checkin-qr`, `verify-checkin-qr`, `donations` | yes |
| 10 | G-11 | `notification_devices`, `outbox_events` + push sender | tables yes; sender MISSING |
| 11 | R-15, S-06, S-07 | `inventory`, `rpc reserve_inventory`; a read path for requesters | partly |
| 12 | G-19, G-20, M-05 | `complaints` | table yes |
| later | D-10, R-08 live location; D-16–D-18 campaigns; R-12, R-13 series; M-06–M-12 | no tables/functions found | MISSING |

Rules for every step: RLS test before the screen is switched over; no patient name or requester phone before acceptance; never log tokens, phone numbers or coordinates; Demo mode stays as the fallback.


## Applied hardening (migration 0005)

| Concern | Mechanism |
| --- | --- |
| Who changed what | `private.record_audit()` triggers on requests, responses, memberships, inventory, donor profiles; `audit_log` is insert-only for clients and readable only by platform admins |
| Abuse | `private.take_rate_token()` fixed-window buckets; 6 request creations and 5 complaints per user per hour |
| Oversell | `private.check_reservation_capacity()` refuses any reservation beyond `unexpired holds + new units` |
| Stale timestamps | `private.touch_updated_at()` on every table with `updated_at` |
| Data quality | unit range, deadline-after-create, verified pair, event-type format, metadata size, description and device-token length (all `NOT VALID` for live projects) |
| Speed | 14 indexes including request timeline, response status, available donors by group, low stock, audit lookup |
| Least privilege | `revoke execute` from `public`/`anon` on every function, then explicit grants; default privileges hardened for future functions |
