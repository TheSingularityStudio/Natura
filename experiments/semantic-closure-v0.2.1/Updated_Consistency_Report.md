# Cross-Document Consistency Report — Patch v0.2.1

**Scope:** v0.2 contracts as amended by the explicit clauses in `Contract_Patch_Set.md`, plus this patch's O-20/O-21/Number reports. This is a document audit, not approval or implementation evidence.

## Canonical v0.2.1 candidate rules

| Concept | v0.2.1 meaning | Documents aligned |
|---|---|---|
| Record field access | Closed Record field present in static type: valid. Absent field: static `unknown_record_field`. No dynamic field access in 1.0. | O20 resolution; Contract Patch §1; O21 test REC-01; Updated Open Issues O-20 |
| `absent_field` | Not a 1.0 runtime error or executable SM outcome. Reserved for a future dynamic-Record feature only. | O20 resolution; Contract Patch §§1–2; Updated Open Issues O-14/O-20 |
| Parameter constraints | Parameter starts Unresolved; an eligible known call-argument type anchors it; all constraints must exact-match. | O21 algorithm §§1–3; tests O21-01…13; Contract Patch §3; Updated Open Issues O-21 |
| Constraint reachability | Entry calls and bodies transitively reachable through syntactic calls participate; all branches in these regions count, even statically unreachable ones. Unreachable function bodies do not anchor types. | O21 algorithm §2; tests O21-07…09; Contract Patch §3 |
| Propagation termination | Monotone `Unresolved -> Known(T)` facts; conflicts reject; finite fixed point; function call cycles rejected before propagation. | O21 algorithm §3; O21 tests O21-10…13 |
| Number vector status | Exact rational conversion/rounding and shortest-rendering expectations independently agree with all 23 v0.2 vectors; Natura implementations remain untested. | Number verification report; Patch Report; Updated Open Issues O-08/O-15 |
| Approval status | DR-1…DR-10 remain Proposed. O-20/O-21 proposals do not change this. | Patch Report; Updated Open Issues; Contract Patch §4 |

## Checks and residual caveats

1. **O-20 consistency:** the old v0.2 `absent_field` EvaluationError table row and Semantic Representation example are expressly superseded for the 1.0 candidate by the patch clauses. Historical v0.2 files remain untouched. No v0.2 semantic test expects a runtime missing-field error; REC-01 adds static rejection.
2. **O-21 consistency:** v0.2's broad “all program call nodes” wording is clarified to an entry-reachable constraint region. Calls in unreachable branches of that region still constrain types, preserving the previous whole-AST branch policy. Calls in unreachable function definitions do not. All definitions are nevertheless name/arity/cycle checked. Unresolved parameter positions are errors in deterministic source order.
3. **Function return inference:** the existing v0.2 Return joins remain unchanged. The fixed-point procedure delays expression/return facts when an input parameter or callee return is unresolved; it does not widen or infer a parameter from a body operation.
4. **Number status:** each row's mathematical expected bit pattern/rendering agrees. The verifier is not an implementation of Natura and cannot establish parser tokenization, arithmetic execution, renderer bytes, or cross-target conformance.
5. **Compatibility:** historical recommendation conflicts and sample statuses are not deleted or retroactively approved.

## Verdict

The three requested gaps now have explicit, internally aligned candidate treatments. O-20 is resolved at proposal level; O-21 has an implementable deterministic algorithm; all 23 Number vectors have independent mathematical verification with no differences. **No Natura 1.0 rule has been approved or frozen, and no Natura parser/runtime/121-test conformance claim is made.**

