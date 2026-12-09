# Cross-Document Consistency Report — Patch v0.2.6

**Scope:** earliest-site anchor selection, ambiguity resolution, diagnostics, regression specifications, and preservation of prior decisions.

## Consistency matrix

| Topic | v0.2.6 rule | Documents |
|---|---|---|
| Earliest eligible site | Every eligible site, including pending and multi-candidate sites, participates in source ordering. The first is never skipped. | Final Anchor Resolution §§2/4; ANCHOR-04/05 |
| Anchor availability | Only a singleton final domain at the earliest site establishes an anchor. A later unique site cannot replace an earlier ambiguous or pending site. | Final Anchor Resolution §§4/7; ANCHOR-04 |
| Candidate resolution | Evidence is append-only; finite viable domains narrow under existing exact typing equations. No arbitrary member is selected or propagated. | Final Anchor Resolution §§3/6; ANCHOR-05/06 |
| Successful type model | Successful parameters remain `Known(T)`; otherwise unresolved/invalid. Candidate domains are solver state, not Natura union types. | Final Anchor Resolution §§1/3; Patch Report |
| Diagnostic | `unresolved_parameter_type` covers both no eligible anchor and a non-singleton/pending earliest site at fixed point. No new code is introduced. | Final Anchor Resolution §5; Updated Open Issues |
| Later constraints | Used for independent diagnostics; compared against the anchor only when the earliest site established one. No later-site baseline is invented. | Final Anchor Resolution §4; ANCHOR-04 |
| Schedule independence | Finite evidence additions and finite domain narrowing reach the same closure under fair schedules; source ordering determines anchors and diagnostics. | Final Anchor Resolution §6; ANCHOR-06 |
| Regression outcomes | ANCHOR-04 blocks a later anchor; ANCHOR-05 resolves the earliest site to Number then diagnoses the later Text conflict; ANCHOR-06 compares schedules. | Final Anchor Tests; Patch Report |
| Preserved history | O21-01…O21-13, REC-01, ANCHOR-01…ANCHOR-03 keep IDs/outcomes; O-20, DR-3, and Number are unchanged. | Patch Report; Final Anchor Tests; Updated Open Issues |
| Status | All 14 prior tests and six anchor specifications are `not_run`; DR-1…DR-10 remain Proposed; no implementation testing. | Patch Report; Final Anchor Tests; Updated Open Issues |

## Required ambiguity cases

- **Persistent ambiguity:** ANCHOR-04's earliest target argument remains `{Number, Text}` after closure. The later Number argument does not establish an anchor or flow into `target`; `unresolved_parameter_type` is required.
- **Resolved ambiguity:** ANCHOR-05 starts with a multi-candidate earliest expression, then an independent existing type equation narrows it to `{Number}`. Number becomes the anchor; the later Text call reports `parameter_type_mismatch`, and recovery uses Number.
- **Scheduling:** ANCHOR-06 requires identical final candidate domains, anchor availability, downstream recovery facts, and diagnostic codes/locations/order under all listed fair schedules.

## Preserved scope and limits

- O-20 semantics and the DR-3 mapping are unchanged.
- Number rules and independent verification are unchanged and were not rerun.
- O21-01…O21-13, REC-01, and ANCHOR-01…ANCHOR-03 are unchanged.
- DR-1…DR-10 remain Proposed.
- No Parser, type checker, or Runtime implementation/conformance test was performed.
