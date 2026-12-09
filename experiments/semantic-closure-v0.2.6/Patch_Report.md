# Natura 1.0 — Semantic Closure Patch v0.2.6

**Status:** Proposed algorithm clarification only. No approval or implementation conformance is claimed.

## Result

The v0.2.5 source-order rule did not say whether a multi-candidate earliest site could be skipped. This patch makes the earliest eligible site authoritative: it establishes an anchor only if its final candidate domain contains exactly one type. A later unique site cannot replace an ambiguous or unresolved earlier site.

The v0.2.5 description also called candidate sets monotone-growing while allowing a later fact to resolve a multi-candidate set. Those statements are incompatible. The revised algorithm distinguishes:

- an append-only, finite constraint-evidence ledger; and
- a finite viable-type domain that can only narrow as exact constraints become available.

Only a singleton viable domain is a resolved type. No candidate is selected by discovery order, and no individual candidate from an ambiguous site flows into downstream types or Return joins.

## Diagnostic classification

The existing `unresolved_parameter_type` accurately covers both:

1. no eligible call-site type anchor; and
2. an earliest eligible site whose final viable-type domain is empty, pending, or contains multiple types.

The diagnostic's subject remains the function parameter. Its attached source location/context identifies the earliest blocking call site when one exists. No new diagnostic code is introduced. Later unique sites may still be checked for independent, locally decidable errors, but cannot supply a substitute anchor or downstream type.

## Regression specifications

Added `ANCHOR-04` through `ANCHOR-06`. They cover a persistent ambiguous earliest site, ambiguity resolved by later propagation, and schedule independence for candidate domains, anchor availability, recovery facts, diagnostic codes, and source locations. All three are specifications marked `not_run`.

## Preservation

- O-20 and the DR-3 mapping are unchanged.
- Number rules and independent verification are unchanged and were not rerun.
- O21-01…O21-13, REC-01, and ANCHOR-01…ANCHOR-03 retain their IDs and expected outcomes.
- DR-1…DR-10 remain Proposed. Natura 1.0 is not frozen.
- No Parser, type-checker, or Runtime implementation or test was started.

## Modified file list

All files are new in `experiments/semantic-closure-v0.2.6/`:

- `Patch_Report.md`
- `O21_Final_Anchor_Resolution.md`
- `O21_Final_Anchor_Tests.md`
- `Updated_Open_Issues.md`
- `Updated_Consistency_Report.md`

## Remaining work

The anchor algorithm remains a proposed design and has not been implemented or validated. All 14 prior test specifications and all six anchor regression specifications remain `not_run`. User approval under the existing DR process is still required.
