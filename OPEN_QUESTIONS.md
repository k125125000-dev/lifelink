# Open questions

- Confirm Android application ID before distribution; current scaffold uses `com.lifelink.lifelink`.
- Provide the Supabase project URL and anon key through local environment variables or GitHub Actions secrets before enabling Live mode. Never use a service-role key in the app.
- OQ-01/OQ-02: pilot city/partner banks and client owner.
- OQ-03/OQ-04: partner-bank-approved eligibility thresholds and component shelf lives; until then, display `sample configuration, medical review pending`.
- OQ-05/OQ-06/OQ-07: Google Maps provider, SMS provider/sender ID, and Supabase hosting region.
- OQ-09/OQ-11/OQ-12: approved emergency numbers, legal review of consent/provincial rules, and minor-account policy (18+ remains the current rule).
- OQ-F0-05: bundled Noto Nastaliq Urdu and Plus Jakarta Sans are from Google Fonts under included SIL OFL 1.1 licenses.
- G-02/G-04 have no design owner; build DRAFTs from the SRS and Design Bible as directed.
- R-02 urgency options (Emergency / Urgent / Scheduled) appear in Batch 2B but are not defined as an SRS field; retained as a labelled design assumption, not medical guidance.

- Batch 9 is absent from the visible `selected final UI/` listing; self-design G-20, G-21, G-22 and push-notification cards from the Design Bible and document each implemented screen here.
- Batch 6B is absent from the visible listing; use Part 8 and remaining available references, then design any uncovered screens in the Design Bible language. R-07 status timeline is self-designed from SRS §7.3; review against Batch 6B if it becomes available.
