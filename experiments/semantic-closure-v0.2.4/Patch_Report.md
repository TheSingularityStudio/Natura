# Natura 1.0 — Semantic Closure Patch v0.2.4

**Status: Final editorial consistency patch. No DR approval, implementation test, or protocol freeze is claimed.**

## Changes

1. **Return diagnostics:** Provisional Return joins during fixed-point propagation are analysis state only. After propagation, final condition types/reachability are determined and Return joins are recomputed. Only final-join conflicts emit `return_type_mismatch` or a Result payload mismatch. An unresolved final condition keeps all potentially reachable branches in the final join and independently retains `unresolved_parameter_type`. Provisional conflicts on later-proven dead paths are discarded.
2. **O21-07:** Preserved the existing source, ID, and expected rejection. Clarified that both Returns contribute to the final join because `x` remains unresolved; the exact conflict is `return_type_mismatch`, plus `unresolved_parameter_type`.
3. **DR mapping:** Audited the canonical DR documents and approval sheets. DR-3 explicitly groups Nothing/nullability and absent-field semantics as one Null-model decision; O-20 is within DR-3, not a new or separate DR. New Open Issues and Approval Sheet copies state that grouping explicitly.
4. **Preservation:** O-20 semantics, Number verification, all test IDs/outcomes, and all DR approval states are unchanged.

## Modified file list

All deliverables are new files in `experiments/semantic-closure-v0.2.4/`:

- `Patch_Report.md`
- `O21_Function_Type_Propagation.md`
- `O21_Function_Type_Propagation_Tests.md`
- `Updated_Open_Issues.md`
- `Updated_Approval_Sheet.md`
- `DR_Mapping_Audit.md`
- `Updated_Consistency_Report.md`

No file in v0.2 through v0.2.3 was modified.

## Remaining issues

- DR-1…DR-10 remain Proposed; DR-3 remains a grouped decision awaiting user approval.
- O-21 remains subject to DR-9 approval and implementation validation.
- All 14 test specifications (O21-01…O21-13 and REC-01) remain `not_run`; no Parser, type checker, or Runtime tests were started.
- The previous Number mathematical verification was neither changed nor rerun; it is not implementation conformance.
- Natura 1.0 is not frozen and has no implementation-conformance claim.

