# Cross-Document Consistency Report — Patch v0.2.2

**Scope:** v0.2.1 O-20/O-21 proposals with only the editorial clarifications in this directory. No approval or implementation evidence is implied.

## Canonical statements checked

| Topic | v0.2.2 candidate rule | Documents |
|---|---|---|
| O-20 Record fields | Closed Record field present: valid; absent: static `unknown_record_field`. `absent_field` is not a 1.0 runtime error. | `O20_Record_Field_Resolution.md`; `O21_Function_Type_Propagation_Tests.md` REC-01; `Contract_Patch_Set.md` §1–2 |
| Test IDs/count | O21-01…O21-13 are O-21; REC-01 is the sole O-20 regression; total 14. | Test specification; O-20 decision; Contract Patch §1/4; Patch Report |
| Whole-program static checks | All definitions/bodies are parsed, name-resolved, arity/duplicate/cycle checked, and statically type checked, whether or not constraint-reachable. Function-local Return reachability starts at the body's entry. | O-21 algorithm §§2–3; tests O21-07/O21-13; Contract Patch §2 |
| Constraint anchors | Only top-level entry call sites and calls transitively in constraint-reachable function bodies provide anchors. All branches in those regions count; unreachable function bodies do not anchor. | O-21 algorithm §2; tests O21-07…09; Contract Patch §2 |
| Unreachable body type checks | Existing static checks still run, including operator, Result, field, Set, Return, and call-argument checks. Calls cannot anchor types, but are checked against known target formals; unresolved dependencies result in `unresolved_parameter_type` and cannot be accepted or code-generated. | O-21 algorithm §2; O21-07/O21-11; Contract Patch §2 |
| Return joins | Return expressions are locally checked everywhere; only statically reachable Returns participate in the existing function Return join. | O-21 algorithm §2; test O21-07; Contract Patch §2 |
| `parameter_type_mismatch` ordering | Function declaration order, parameter declaration order, then conflicting argument call-site source order. Earliest eligible constraint is the anchor. | O-21 algorithm §3; O21-04/O21-10; Contract Patch §3 |
| Number verification | v0.2.1 mathematical verification is unchanged and was not rerun by v0.2.2; it is not Natura implementation conformance. | Patch Report; Contract Patch §5 |
| Approval/testing status | DR-1…DR-10 remain Proposed; all 14 v0.2.2 cases remain `not_run`. | Patch Report; O-20 decision; O-21 tests; Contract Patch §5 |

## Consistency findings

1. The duplicate O21-14 identifier has been removed. No v0.2.2 file assigns an O-20 test an O-21 ID.
2. Static-check scope is broader than parameter-anchor scope. No rule skips type checking merely because a function is outside the constraint-reachable set.
3. Calls in unreachable function bodies remain excluded as type anchors but are still resolved, arity/cycle checked, and their expressions are statically checked. If the target formal is known from eligible sites, the call argument must match it.
4. O-21 diagnostics are independent of fixed-point/worklist processing order due to the explicit source-order sort.
5. O-20/O-21 semantics are unchanged from v0.2.1; only these clarifications and references changed.
6. No Number verification artifact was edited or rerun. No Natura implementation test was run.

## Verdict

The requested editorial issues are closed in the candidate documents with no change to the O-20/O-21 core proposals. This does not approve any DR, freeze Natura 1.0, or establish Parser/Runtime conformance.

