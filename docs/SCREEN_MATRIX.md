# Screen matrix

Source: `design/LifeLink_Master_Package_v1.zip` (`flutter/screens.json`) and the app code, 2026-12-24.
PRIMARY design: `LifeLink_Master_Prototype.html` inside that package. `drafts_lite` frames are a layout reference only.

## First visual comparison (prototype rendered in headless Chromium vs CI goldens)

Scores are a reviewer's judgement of layout and visual match, out of 10. Frames compared: English light and Urdu dark (app Urdu golden is at 200% text, so size differences there are not counted).

| Screen | Score | Main differences |
| --- | --- | --- |
| G-12 Profile | 4 | Design hero is full-bleed with a wave edge; app uses an inset card. Design has two "verified" chips and a pill segmented control; app has one chip and an outlined control. Bottom navigation not visible in the app golden. Urdu sample name and avatar initials differ. |
| D-07 Alert detail | 3 | Design has a drop-shaped blood group hero, countdown ring, map card and a docked Accept / Decline pair. App has a circle, a "not configured" notice, no map and a different action. Deadline and distance are missing because the sample data has none. |
| G-01 Splash | not scored | Package marks it draft-lite (rebuild planned). |

## All 80 screens

| ID | Screen | Design status in package | PNG frames | App code |
| --- | --- | --- | --- | --- |
| G-01 | Splash / Loading | draft-lite | 0 | yes (not design-verified) |
| G-02 | Language | new-final | 10 | yes (not design-verified) |
| G-03 | Onboarding (3 slides) | draft-lite | 0 | yes (not design-verified) |
| G-04 | Welcome (guest) | new-final | 12 | yes (not design-verified) |
| G-05 | Phone entry | final-chain | 0 | yes (not design-verified) |
| G-06 | OTP | final-chain | 0 | yes (not design-verified) |
| G-07 | Role choice | final-chain | 0 | yes (not design-verified) |
| G-08 | Terms and privacy consent | final-chain | 0 | yes (not design-verified) |
| G-09 | Notification permission primer | final-chain | 0 | yes (not design-verified) |
| G-10 | Location permission primer | final-chain | 0 | yes (not design-verified) |
| G-11 | Inbox | final-chain | 13 | yes (not design-verified) |
| G-12 | Profile hub | final-chain | 11 | yes (not design-verified) |
| G-13 | Edit profile | final-chain | 0 | yes (not design-verified) |
| G-14 | Settings | final-chain | 0 | yes (not design-verified) |
| G-15 | Language and theme | new-final | 14 | yes (not design-verified) |
| G-16 | Privacy and data | new-final | 20 | yes (not design-verified) |
| G-17 | Help centre | new-final | 16 | yes (not design-verified) |
| G-18 | Guide detail | new-final | 16 | yes (not design-verified) |
| G-19 | Report a problem | new-final | 16 | yes (not design-verified) |
| G-20 | My reports | draft-lite | 0 | yes (not design-verified) |
| G-21 | Update required | draft-lite | 0 | yes (not design-verified) |
| G-22 | System states | draft-lite | 0 | yes (not design-verified) |
| D-01 | Donor basics | final-chain | 0 | yes (not design-verified) |
| D-02 | Blood group | final-chain | 0 | yes (not design-verified) |
| D-03 | Health questionnaire | new-final | 16 | yes (not design-verified) |
| D-04 | Location consent (privacy dial) | new-final | 14 | yes (not design-verified) |
| D-05 | Registration complete | new-final | 14 | yes (not design-verified) |
| D-06 | Donor home | final-chain | 0 | yes (not design-verified) |
| D-07 | Alert detail | final-chain | 16 | yes (not design-verified) |
| D-08 | Declaration and accept | final-chain | 10 | yes (not design-verified) |
| D-09 | Accepted route preview | final-chain | 0 | yes (not design-verified) |
| D-10 | Live navigation | draft-lite | 0 | yes (not design-verified) |
| D-11 | Arrival QR | draft-lite | 0 | yes (not design-verified) |
| D-12 | Thank you | draft-lite | 0 | yes (not design-verified) |
| D-13 | Deferral message | draft-lite | 0 | yes (not design-verified) |
| D-14 | Eligibility and cooldown | draft-lite | 0 | yes (not design-verified) |
| D-15 | Donation history (in Activity hub) | final-chain | 14 | yes (not design-verified) |
| D-16 | Campaigns | draft-lite | 0 | yes (not design-verified) |
| D-17 | Campaign detail and booking | draft-lite | 0 | yes (not design-verified) |
| D-18 | Badges | draft-lite | 0 | yes (not design-verified) |
| D-19 | Availability and quiet hours | draft-lite | 0 | yes (not design-verified) |
| D-20 | Nearby centres | draft-lite | 0 | yes (not design-verified) |
| R-01 | Requester home | draft-lite | 0 | yes (not design-verified) |
| R-02 | Need blood form | final-chain | 15 | yes (not design-verified) |
| R-03 | Hospital picker | draft-lite | 0 | yes (not design-verified) |
| R-04 | Upload requisition | draft-lite | 0 | yes (not design-verified) |
| R-05 | Review and submit | draft-lite | 0 | yes (not design-verified) |
| R-06 | Waiting and verification | draft-lite | 0 | yes (not design-verified) |
| R-07 | Status timeline | draft-lite | 0 | yes (not design-verified) |
| R-08 | Live map | draft-lite | 0 | yes (not design-verified) |
| R-09 | Donor contact card | draft-lite | 0 | yes (not design-verified) |
| R-10 | Closure and feedback | draft-lite | 0 | yes (not design-verified) |
| R-11 | My requests (in Activity hub) | final-chain | 0 | yes (not design-verified) |
| R-12 | Create series | draft-lite | 0 | yes (not design-verified) |
| R-13 | Series detail | final-chain | 0 | yes (not design-verified) |
| R-14 | Cancel confirmation | final-chain | 0 | yes (not design-verified) |
| R-15 | Blood bank stock | final-chain | 0 | yes (not design-verified) |
| S-01 | Staff login | not-started | 0 | no |
| S-02 | Bank dashboard | not-started | 0 | no |
| S-03 | Verification queue | not-started | 0 | no |
| S-04 | Request review | not-started | 0 | no |
| S-05 | Matching monitor | not-started | 0 | no |
| S-06 | Inventory grid | not-started | 0 | no |
| S-07 | Unit add and detail | not-started | 0 | no |
| S-08 | Scan and record donation | not-started | 0 | no |
| S-09 | Campaign manager | not-started | 0 | no |
| S-10 | Donor lookup | not-started | 0 | no |
| S-11 | Bank reports | not-started | 0 | no |
| M-01 | Admin dashboard | not-started | 0 | no |
| M-02 | Users | not-started | 0 | no |
| M-03 | User detail | not-started | 0 | no |
| M-04 | Partner banks | not-started | 0 | no |
| M-05 | Complaints | not-started | 0 | no |
| M-06 | Configuration console | not-started | 0 | no |
| M-07 | Audit log | not-started | 0 | no |
| M-08 | Demand map | not-started | 0 | no |
| M-09 | Forecast and ML monitor | not-started | 0 | no |
| M-10 | System health | not-started | 0 | no |
| M-11 | Feature flags | not-started | 0 | no |
| M-12 | Reports and exports | not-started | 0 | no |
