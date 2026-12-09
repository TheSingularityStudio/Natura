# Cross-Document Consistency Report — Patch v0.2.4

**Scope:** final Return diagnostic commitment, O21-07, DR-3 mapping, and unchanged O-20/Number/test/approval rules. No implementation evidence is implied.

## Consistency matrix

| Topic | Final v0.2.4 statement | Documents aligned |
|---|---|---|
| Provisional joins | During fixed-point propagation, unresolved conditions include all potentially reachable branches in provisional Return joins. Provisional conflicts are analysis state, not committed diagnostics. | O-21 algorithm §4; O21-07; Updated Open Issues |
| Final reachability | After propagation, determine final condition types and statically provable reachability, then recompute Return joins. A still-unresolved condition retains all potentially reachable branches; known Boolean but nonconstant conditions retain both; proven-dead branches' Returns are excluded but their expressions remain checked. | O-21 algorithm §4; O21-07; Updated Open Issues |
| Return diagnostics | Emit `return_type_mismatch` or applicable Result payload mismatch only from final joins. Remove provisional conflicts if final reachability proves their Return path dead. | O-21 algorithm §§3–5; O21-07; Updated Open Issues |
| Unresolved conditions | Do not infer Boolean, evaluate the condition, or eliminate branches. Retain the type obligation and report `unresolved_parameter_type` independently if unresolved after propagation. | O-21 algorithm §4; O21-07; Updated Open Issues |
| O21-07 | `If x` remains unresolved; both Returns are in final join, producing the existing `return_type_mismatch`; `orphan.x` independently produces `unresolved_parameter_type`. | Test specification; algorithm §4; Patch Report |
| DR-3 mapping | One grouped Null-model taxonomy request covers Nothing/nullability and absent-field behavior, including O-20; DR-4 separately governs Result/try/permission mechanics. The current static rejection is a candidate refinement, not a new DR. | DR Mapping Audit; Updated Approval Sheet DR-3; Updated Open Issues O-04/O-20 |
| O-20 and Number | O-20 remains static missing-field rejection for closed Records. Number verification is unchanged and was not rerun. | Patch Report; O-20 references; DR Mapping Audit |
| Test IDs/status | O21-01…O21-13 plus REC-01 = 14; all remain `not_run`. | Test specification; Patch Report; Updated Open Issues |
| Approval status | DR-1…DR-10 remain Proposed; no approval or freeze. | Updated Approval Sheet; Patch Report; Updated Open Issues |

## DR-3 audit conclusion

The original canonical DR-3 asks one Null-model question that explicitly groups `nothing`, absent fields, empty collections, missing results, and errors as distinctions. Revised decision and approval documents preserve both Nothing and absent-field semantics in a single DR-3 row. DR-4 separately covers Result/try/permission mechanisms. O-20 therefore remains within DR-3; no renumbering, split, or new DR is warranted. The historical recommendation of a runtime absent-field error and the current static-rejection candidate differ in rule, not in DR assignment.

## Verdict

Provisional and final Return diagnostics are now distinct and consistently specified; O21-07 tests the final join and retains both required diagnostics. DR-3's grouped scope is supported by canonical source documents, not inferred from Open Issues. O-20 and Number rules, test identifiers/outcomes, and approval states remain unchanged. No parser/type checker/Runtime test was run.

