# Open questions

- Confirm Android application ID before distribution; current scaffold uses `com.lifelink.lifelink`.
- Provide the Supabase project URL and anon key through local environment variables or GitHub Actions secrets before enabling Live mode. Never use a service-role key in the app.
- OQ-01/OQ-02: pilot city/partner banks and client owner.
- OQ-03/OQ-04: partner-bank-approved eligibility thresholds and component shelf lives; until then, display `sample configuration, medical review pending`.
- OQ-05/OQ-06/OQ-07: Google Maps provider, SMS provider/sender ID, and Supabase hosting region.
- OQ-09/OQ-11/OQ-12: approved emergency numbers, legal review of consent/provincial rules, and minor-account policy (18+ remains the current rule).
- OQ-F0-05: bundled Noto Nastaliq Urdu and Plus Jakarta Sans are from Google Fonts under included SIL OFL 1.1 licenses.
- G-02 Language — self-designed from the SRS and Design Bible. Checked `/home/user/google_drive/Batch 3A_wip.html` (it is titled Batch 2 · Part B and contains no language picker) and `/home/user/google_drive/batch 3A final ubdated.zip` (only G-05–G-07 HTML, board, spec and assets; no G-02 screen). Implemented English/Urdu choice with immediate persisted locale switching and live RTL preview. G-04 guest welcome — self-designed from the SRS and Design Bible after checking the same supplied files (neither contains a guest welcome screen). It presents one value sentence, phone-number and guest routes, clearly labelled donor/requester Demo entries, a no-threshold eligibility note, help access, and no unlabelled or fabricated aggregate counts; live counts are reserved for the real public aggregate source.
- R-02 urgency options (Emergency / Urgent / Scheduled) appear in Batch 2B but are not defined as an SRS field; retained as a labelled design assumption, not medical guidance.
- D-03 Health questionnaire, D-04 Location consent, and D-05 Registration complete are self-designed from the SRS and Design Bible; the available Batch 4A WIP HTML does not contain their designs. Review and rebuild if the owner supplies matching selected-final UI assets.

- Batch 9 is absent from the visible `selected final UI/` listing; self-design G-20, G-21, G-22 and push-notification cards from the Design Bible and document each implemented screen here.
- Batch 6B is absent from the visible listing; use Part 8 and remaining available references, then design any uncovered screens in the Design Bible language. R-07 status timeline is self-designed from SRS §7.3; review against Batch 6B if it becomes available.
- R-11 source check: `Batch 2B _ALL.zip` is present in Drive and includes the Activity hub spec, English/Urdu mockups, state strip and Active/Closed requester examples. R-11 is implemented against that reference, not self-designed; replace it only if a later uploaded design supersedes Batch 2B.
- R-12 Create series: Batch 6B remains unavailable; the screen is self-designed from SRS FR-SCH-001/002 and the Design Bible (interval, count cap 52, future first occurrence, local sample supporting-document label, pending one-time staff approval with six-month approval validity). Rebuild from the batch design if Batch 6B is later uploaded.
- R-13 Series detail: Batch 9 remains unavailable; implemented as a self-design from SRS FR-SCH-003/004/005 and the Design Bible. Rebuild from Batch 9 if it is later uploaded.
- R-14 Cancel confirmation: Batch 9 remains unavailable; implemented as a self-design from SRS FR-REQ-012/UX-011 and the Design Bible (Live-mode 60-second accepted-donor notice and thank-you; Demo clearly makes no notification). Rebuild from Batch 9 if it is later uploaded.
- R-15 Blood bank stock: Batch 9 remains unavailable; implemented as a self-design from SRS FR-INV-012 and the Design Bible (sample-only OK/LOW/OUT, age freshness and >24-hour unverified state). Rebuild from Batch 9 if it is later uploaded.
