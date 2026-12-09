# Contract Patch Set — v0.2.1

This file is an explicit, non-destructive patch to the v0.2 candidate. Apply the following clauses only in a future revised copy. Do not edit the v0.2 historical files in place. All additions remain Proposed.

## 1. Replace the absent-field clauses in Binding §3 and Core §5

Replace any sentence saying that a dynamically shaped Record missing a field raises a 1.0 `EvaluationError(absent_field)`, and replace the O-20 “BLOCKED pending DR-3” field-access sentence, with:

> Natura 1.0 Record values have closed structural types. A field access is statically valid only if the receiver's statically known Record type contains that field. Otherwise static checking rejects the access with `unknown_record_field`; no runtime field lookup is generated. Dynamic Records and dynamic field access are outside the 1.0 Core and may be specified in a future version.

`unknown_record_field` is a static diagnostic, not an EvaluationError. Field order and exact structural equality rules in v0.2 are unchanged.

## 2. Amend Result §4 registry and §7 Semantic Representation

Remove `absent_field` from the Natura 1.0 candidate runtime EvaluationError code table. Replace it with this note:

> `absent_field` is reserved for a possible future dynamic-Record feature. It is not a Natura 1.0 Core runtime error. The 1.0 static diagnostic for access to a field absent from a closed Record type is `unknown_record_field`.

Remove the `{"kind":"evaluation_error","code":"absent_field",...}` example from the 1.0 Semantic Representation examples. If retained as historical background, label it explicitly **future extension only; not Natura 1.0 SM**. Keep the distinct `result_value` and `evaluation_error` node kinds for actual EvaluationErrors.

## 3. Replace Binding §6 parameter-inference paragraphs; amend Core §6 and Syntax §4

Replace statements that parameter constraints come from “all call nodes across the whole program” with:

> Parameter types are inferred by the O-21 finite fixed-point algorithm. Collect all definitions and validate name resolution, arity, and recursion over the whole program. Seed constraints from statically resolved top-level call expressions. Propagate through calls in functions transitively reachable from those entry call sites. In the entry region and every reachable function body, call nodes in all branches participate, including statically unreachable branches. Calls inside a function definition outside that constraint-reachable set do not constrain their targets. Every unresolved formal parameter is a static `unresolved_parameter_type`; differing exact types are `parameter_type_mismatch`. Function bodies and call graphs are still name-, arity-, and cycle-checked even when unreachable.

> Propagate facts monotonically from `Unresolved` to `Known(T)`, repeatedly inferring known call-argument expression types and available function return types until a pass adds no facts. A different second type is a conflict, not a replacement. After the fixed point, report unresolved formals in function declaration and parameter order. The procedure terminates because the call graph is acyclic and only finitely many syntactic type facts can be added.

The complete formal algorithm and rationale are in `O21_Function_Type_Propagation.md`. Existing argument order, exact type equality, Return joins, and no-recursion rules are unchanged.

## 4. Add O-20/O-21 test references

Add `REC-01` and O21-01…O21-14 from `O21_Function_Type_Propagation_Tests.md` to a future revised semantic test document. Expected outcomes are specifications only; do not mark them passed without executing the relevant Natura implementation.

The v0.2 RST, FN, and NUM test IDs/expected values are unchanged. No existing test may expect a 1.0 runtime `absent_field`.

## 5. Approval and status clauses

- DR-3 remains **Proposed**; it must explicitly accept or reject the O-20 recommendation.
- DR-9 remains **Proposed**; it must explicitly accept or reject the O-21 propagation and reachability rules.
- DR-5 remains **Proposed**. The independent mathematical vector verification is not user approval and is not Runtime conformance.
- All 121 v0.2 semantic test cases remain `not_run`. This patch's O-21 and REC tests also remain `not_run` until actually executed against a Natura parser/type checker.

When preparing a future revised Approval Sheet, update only the candidate wording (not status): under DR-3, state that absent fields on closed Records are statically rejected and dynamic Records are deferred; under DR-9, include the O-21 constraint-reachable fixed-point algorithm, unreachable-branch participation, exclusion of unreachable function bodies as type anchors, and deterministic unresolved/conflict diagnostics. Keep both rows **Proposed; user approval required**.

