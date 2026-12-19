# Open questions and owner decisions

## Active (not blocking F0 authoring)

| ID | Question / dependency | Current direction | Owner |
|---|---|---|---|
| OQ-F0-01 | G-02 Language screen owner and final design approval | No owner. Implement DRAFT from SRS + Design Bible in F1; no approved/frozen status. | Unassigned |
| OQ-F0-02 | G-04 Welcome (guest) owner and production source of public aggregate counts | No owner. Implement DRAFT from SRS + Design Bible in F1. Use live aggregates in production; sample only when explicitly labelled. | Unassigned |
| OQ-F0-03 | Authoritative app repo path, target branch, and GitHub credentials/access | Current repo is local at `/home/user/lifelink-monorepo`, no remote is configured. Provide authorized GitHub access or push locally using commands in `docs/F0_EVIDENCE_REPORT.md`. | User/project owner |
| OQ-F0-04 | Flutter/Android/Supabase test environment | Install Flutter stable (bundled Dart), Android command-line tools/platform-tools + SDK platform/build-tools, Supabase CLI, and Docker; then rerun CI-equivalent tests. | Environment owner |
| OQ-F0-05 | Urdu typeface asset and redistribution/license | SRS/Design Bible calls for bundled Noto Nastaliq Urdu; no licensed font asset was supplied. Obtain approved font file/license before release packaging. | User/project owner |

## Scheduled decisions (per user)

- D-03–D-05: design from SRS and Design Bible during F1.
- R-01, R-03–R-06: audit Batch 6A at F3; treat its fidelity as lower.
- S-06–S-10: rendered sources absent; do not block F0; handle at W1.
- M-05–M-12: rendered sources absent; do not block F0; handle at W2. Follow SRS mapping: **M-07 is Audit log**.
- Staff/Admin portals remain English-only. Mobile targets EN/UR, light/dark, and 200% text.

## Confirmed

- Part 13.6 severity/release rubric applies. S2 is Major/no workaround and blocks release unless accepted in writing.
- G-08 disclosure access and D-10 live navigation must be fixed in code before release. Also carry the audited R-02 and G-11 S2 fixes into their feature implementations and tests.
- F0 is foundations + widget catalogue only. G-02/G-04 are rebuilt as DRAFTs in F1; do not port the old HTML modifications into app code.
