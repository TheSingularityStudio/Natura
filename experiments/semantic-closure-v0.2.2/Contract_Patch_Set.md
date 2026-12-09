# Contract Patch Set — v0.2.2

This is an editorial, non-destructive patch to the v0.2.1 candidate. Apply these clauses only in future revised copies. The v0.2 and v0.2.1 source files remain unchanged. The O-20 and O-21 core choices are preserved.

## 1. Test identifier correction

Replace the O-20 regression ID `O21-14` everywhere with `REC-01`. Retain O-21 IDs `O21-01` through `O21-13`. The resulting set contains exactly 14 cases: 13 O-21 tests and one O-20 Record-field regression.

Update the O-20 Resolution's test reference to `REC-01` in `O21_Function_Type_Propagation_Tests.md`. No semantic expectation changes: a missing field on a known closed Record remains static `unknown_record_field`.

## 2. O-21 static-check scope

Insert into O-21 §2:

> Constraint reachability limits only parameter type anchors. Parse the entire compilation unit, collect all definitions, resolve names, check duplicate/reserved definitions and binding conflicts, validate arity at every call site, and reject recursion across the whole program, including unreachable definitions. Perform all existing static semantic/type checks in every function body, reachable or not. This includes operator operands, conditions/comparisons, Set assignments, call arguments/results, Result construction/tests/narrowing/extraction, closed-Record field access, and Return expressions/joins. A Return expression in dead code is checked locally; only Returns on statically reachable paths contribute to the existing function Return join. An unreachable body cannot provide parameter constraints to another function.

> Defer checks only when a required type fact is unresolved. Continue checking every independent, known obligation. After the fixed point, report `unresolved_parameter_type` for unresolved formals and identify dependent expression locations; do not treat them as Any, guess from operations, or silently accept them. A statically invalid known operation/field/Result/Return is still rejected even if the body is unreachable. No code is generated when any such error or unresolved type remains.

> Function-local Return reachability is measured from the function body's entry, not from program call-graph reachability. After eligible parameter types are known, validate every call, including calls in unreachable function bodies, against known target formals. An incompatible argument produces `parameter_type_mismatch` but does not anchor or alter the target parameter; an unresolved target formal remains `unresolved_parameter_type`.

The formal treatment is in `O21_Function_Type_Propagation.md`. O-20's closed-Record rule remains unchanged.

## 3. O-21 deterministic conflict ordering

Replace any traversal-order wording for `parameter_type_mismatch` with:

> Gather eligible known constraints to completion before emitting conflicts. For each parameter, sort eligible call-site argument constraints by source order; the earliest eligible constraint is the anchor. Each later eligible constraint whose exact type differs from the anchor produces a conflict diagnostic. Also compare ineligible call-site arguments against known target formals; mismatches are diagnosed but do not alter the anchor. Sort all `parameter_type_mismatch` diagnostics first by function declaration source order, then parameter declaration order, then conflicting call-site source order. Worklist or pass discovery order must not affect the diagnostics. Associate each conflict with its call argument source location.

Other O-21 propagation/reachability rules are unchanged.

## 4. Updated test and O-20 references

Use `REC-01` for the closed-Record missing-field case and O21-01…O21-13 for parameter propagation. Update the O-20 decision document and cross-document report to refer to REC-01. O21-07 specifies static type checking in an unreachable function body; all 14 cases remain test specifications, not results.

## 5. Approval and execution status

- DR-1…DR-10 remain **Proposed**. In particular, O-20 remains under DR-3 and O-21 remains under DR-9.
- No change is made to the Number mathematical verification, its report, or verifier; do not rerun or relabel those results as implementation conformance.
- All 14 v0.2.2 test cases are `not_run`. No Natura parser, static checker, or runtime test was executed.
- Natura 1.0 is not frozen and has not passed implementation tests.

