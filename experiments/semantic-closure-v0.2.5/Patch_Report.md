# Natura 1.0 — Semantic Closure Patch v0.2.5

**Status: Narrow algorithm clarification. No approval or implementation conformance is claimed.**

## Resolution

An eligible call-site type is no longer assigned to a parameter merely because it was discovered first. Constraint discovery stores source-indexed type facts without committing `Known(T)`. After the fact set stabilizes, the earliest source-order eligible call site selects the anchor. If constraints conflict, the earliest type is retained only as a deterministic diagnostic-recovery anchor; all other constraints still produce conflicts, and no valid program type is committed.

The final semantic type representation remains `Unresolved | Known(T)` for successful programs. An internal source-indexed constraint ledger and candidate-type facts are analysis state, not Natura union types or a language feature. This prevents a later-propagated, earlier-source constraint from being lost.

## Determinism

- Candidate facts are accumulated by stable call-site identity; set union is independent of worklist order.
- Anchor selection is a final minimum by source position, not first discovery.
- Conflicted parameters use the selected anchor only for a deterministic diagnostic replay; later constraints cannot overwrite it.
- Downstream parameter constraints and diagnostic-recovery return types are recomputed from the stable anchor map.
- Diagnostics retain the established function/parameter/call-site ordering.
- The type facts and anchor eligibility transitions are finite; the worklist terminates.

## Regression coverage

Added `ANCHOR-01`…`ANCHOR-03` specifications. They cover an earlier call whose argument type arrives after several propagation steps, a later immediately known conflicting call, downstream anchor/diagnostic/return recovery results, and reversed worklist schedules. All are `not_run`.

The prior O21-01…O21-13 and REC-01 source, IDs, and expected outcomes are unchanged and remain `not_run`.

## Modified file list

All files are new in `experiments/semantic-closure-v0.2.5/`:

- `Patch_Report.md`
- `O21_Deterministic_Anchor_Resolution.md`
- `O21_Deterministic_Anchor_Tests.md`
- `Updated_Open_Issues.md`
- `Updated_Consistency_Report.md`

No v0.2 through v0.2.4 file was modified. O-20, DR-3 mapping, Number rules, and Number verification are unchanged.

## Remaining issues

- DR-1…DR-10 remain Proposed; O-21 remains subject to DR-9 approval.
- All 14 prior test specifications and three new anchor tests are `not_run`.
- No Parser, type checker, or Runtime validation was run.
- Natura 1.0 is not frozen and has no implementation-conformance claim.

