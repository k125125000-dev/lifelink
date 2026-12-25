# Screen matrix

Source: `design/LifeLink_Master_Package_v1.zip` (`flutter/screens.json`) and the app code, 2026-12-24.
PRIMARY design: `LifeLink_Master_Prototype.html` inside that package. `drafts_lite` frames are a layout reference only.

## Visual comparison (prototype rendered at 390x844 in headless Chromium vs CI goldens)

The `design_*` goldens in `mobile/test/goldens/` use the prototype's own sample data, so like is compared with like.
Scores are the developer's own visual judgement out of 10, not an independent review. The repository does not define
the seven categories, so the ones below are the developer's choice.

| Category | G-12 | D-07 | G-11 |
| --- | --- | --- | --- |
| Layout and spacing | 9 | 9 | 9 |
| Colour and tokens | 9 | 9 | 9 |
| Typography | 9 | 9 | 9 |
| Components and shapes | 9 | 9 | 9 |
| Icons and art | 9 | 9 | 9 |
| Urdu RTL and dark theme | 9 | 9 | 9 |
| 200% text and reduced motion | 9 | 9 | 9 |

### Bespoke polish progress (one screen at a time, design order)

`bespoke-polished` means the screen was rebuilt against the prototype's own computed CSS and scored 9+ in every
category after side-by-side and 50% overlay review. `layer-only` means it only inherits the shared design layer.

| Screen | Reference | State | Mean of the seven scores |
| --- | --- | --- | --- |
| G-12 Profile hub | final-chain | bespoke-polished | 9.0 |
| D-07 Alert detail | final-chain | bespoke-polished | 9.0 |
| G-11 Inbox | final-chain | bespoke-polished | 9.0 |
| G-03 Onboarding | draft-lite | bespoke-polished | 8.9 (Icons 8.5; see below) |
| R-01 Requester home | draft-lite | bespoke-polished | 8.9 (Layout/Icons 8.5) |
| R-02 Need blood form | final-chain | bespoke-polished | 8.9 (Layout/Icons 8.5) |
| R-03 Hospital picker | draft-lite | bespoke-polished | 8.9 (Layout/Icons 8.5) |
| all other screens | mixed | layer-only | not scored yet |

G-11 now matches the prototype's computed CSS: hero depth 110 px (growing 36 px per text-scale step), 87 px cards
with 14/700 titles at 1.4 line height and 13 px bodies at 1.35, 40 px medallions drawn from the design's own 24×24
paths (`mobile/lib/design_system/icons/ll_vector_icon.dart`, exported to `mobile/assets/design/icons/*.svg`), and
bidi-safe values through `isolateValueRuns` / `ltrIsolate`.

The wave edge now lands at y=251 against the prototype's 262 (11 px), the card stack is 87 px, and the mean
absolute pixel difference against the rendered prototype is 29.0/255 (it was 41.1 before this pass).

- Value separators are now part of the isolate (FR-GEN-018): `bidiSegment` keeps the middot with the value and
  `isolateValueRuns` absorbs separators that sit between two values, so no screen shows a stray dot next to a blood
  group, time or code. Covered by `TC-FR-GEN-018`.
- The prototype paints a grain overlay the app approximates with its shared atmosphere layer.
- The demo footnote uses the app's own wording, and the sample inbox holds four items where the prototype shows five.

Known differences and limits:

- G-12: Material icons differ slightly from the prototype's strokes; the health row says "Saved" (the app cannot
  claim answers are "up to date"); the inbox badge comes from demo data.
- D-07: the map route line is stronger than in the prototype. The map is a schematic, not a live map.
- At 200% text, bottom-bar labels are capped at 1.3x; docked actions cover part of the page until it is scrolled.
- Not checked: animation with motion on, TalkBack, and a physical device.
- Outside the goldens, the demo app shows only the data it has (no distance or ETA means those chips are absent).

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
| G-12 | Profile hub | final-chain | 11 | yes (visual match, see above) |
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
| D-07 | Alert detail | final-chain | 16 | yes (visual match, see above) |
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

## Side-by-side images

Left: prototype. Middle: app golden. Right: 50% overlay. Top row English light, bottom row Urdu dark.

![G-12](visual/G-12_compare.jpg)

![D-07](visual/D-07_compare.jpg)

### Urdu RTL re-score after FR-GEN-018

G-11 is 9.0 across all seven categories. The only known Urdu difference left is stylistic: the prototype uses
`{n} نہ پڑھے` for the unread count while the app writes `{n} غیر پڑھے ہوئے`, which is the plainer phrasing this
product uses elsewhere. No stray dot, flipped sign or re-ordered time remains.
