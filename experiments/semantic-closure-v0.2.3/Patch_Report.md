# Natura 1.0 — Semantic Closure Patch v0.2.3

**Status: Non-destructive clarification. No design approval or implementation conformance is claimed.**

## Scope

This patch resolves the Return-path analysis gap when a control-flow condition's type remains unresolved. It changes no parameter-propagation, call-graph, constraint-reachability, O-20, or Number rule.

## Changes made

1. **O-21 algorithm:** Added a pending Boolean type obligation for unresolved conditions. Such conditions do not establish Boolean type, get evaluated, or eliminate branches. Both potentially reachable branches and all their Return statements participate in a provisional Return join. Independently determinable `return_type_mismatch` conflicts are reported. After propagation, unresolved parameter conditions still produce `unresolved_parameter_type`. Existing statically known conditions and known unreachable branches retain their prior treatment.
2. **O21-07:** Clarified that `If x` remains unresolved, so both Returns are included in the provisional join. The Number/Text conflict is `return_type_mismatch`; `orphan.x` also receives `unresolved_parameter_type`, and the program is rejected before execution.
3. **Open Issues:** Updated O-21's status description to include the unresolved-condition Return rule. Approval and implementation validation remain open.
4. **Consistency report:** Cross-checked the algorithm, O21-07, issue status, IDs, DR states, test status, and unchanged O-20/Number material.

## Modified file list

- `O21_Function_Type_Propagation.md`
- `O21_Function_Type_Propagation_Tests.md`
- `Updated_Open_Issues.md`
- `Updated_Consistency_Report.md`
- `Patch_Report.md`

All files are newly created in `experiments/semantic-closure-v0.2.3/`. The v0.2, v0.2.1, and v0.2.2 directories were not modified.

## Unresolved issues

- DR-1…DR-10 remain **Proposed**; no approval was initiated.
- O-21 remains subject to DR-9 approval and implementation validation.
- The O21-01…O21-13 and REC-01 specifications remain `not_run`; no Parser, type checker, or Runtime test was executed.
- The Number mathematical verification is unchanged and was not rerun. No Natura Number or cross-target conformance is claimed.
- Natura 1.0 is not frozen and has not passed implementation conformance.

