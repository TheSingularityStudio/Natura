# O-21 — Function Parameter Type Constraint Propagation

**Status: Proposed algorithm; DR-9 remains Proposed. No type checker was executed.**

## 1. Constraint facts

Every function parameter has one type variable whose state is either `Unresolved` or `Known(T)`, where `T` is one exact Natura 1.0 core type. `Unresolved` is analysis state, not a language type. There is no `Any`, union, generic parameter, implicit conversion, or type guess from prose or function intent.

An eligible call site contributes a constraint only when the static type of its argument expression is known. Every known constraint for one target parameter must have exactly the same type, including Record field order and the defined Result type state; otherwise static checking reports `parameter_type_mismatch`. A call whose argument type is not yet known contributes no constraint until a later propagation pass makes it known.

Function bodies' operators and operations check parameter types; they do not infer them. For example, `x + 1` does not independently establish that `x` is Number. A concrete eligible call site must anchor it.

## 2. Whole-program checks and constraint reachability

These are separate scopes. Constraint reachability controls which call sites may anchor parameter types; it does **not** control whether a function body is parsed or statically checked.

1. Parse the entire compilation unit, including every function definition and every statement/expression in every body. Syntax errors in unreachable definitions are still Parse Errors.
2. Collect all program-level function definitions. Check duplicate/reserved definitions and binding-name conflicts everywhere, including unreachable bodies. Resolve every name/reference and every call target in all top-level statements and all function bodies. Check call arity at every call expression. Any function call graph cycle, including one wholly inside unreachable definitions, is `unsupported_recursion`.
3. Perform the existing static semantic and type checks over every expression and statement in every function body, whether or not its function is constraint-reachable. This includes operator operand types, conditions, comparisons, Set assignments, call argument/result types, Result construction/tag tests/narrowing/extraction, closed-Record field access, and Return expressions and joins.
4. A statically absent field on a known closed Record is `unknown_record_field` even in an unreachable body. `absent_field` is not used.
5. Return expressions in unreachable code are still type checked. Function-local reachability is measured from that function body's entry, regardless of whether the function is called by the program. Only Returns on paths statically reachable from the function body's entry contribute to its Return join; a Return expression on a dead path cannot hide a local type error.
6. If a checked expression depends on a parameter whose type is still unresolved, retain the type obligation until propagation finishes. After the fixed point, report `unresolved_parameter_type` for every unresolved formal and attach/report its dependent unresolved expression locations as diagnostic context. Do not treat unresolved types as `Any`, infer from operations, assume a Record shape, or silently accept the expression. Independent type contradictions that can be established from known operands are reported even when another expression in the body is unresolved. No code is generated for a program with unresolved or invalid static checks.

All definitions are syntax-, name-, arity-, recursion-, and type-checked; the following reachability set applies only to **parameter constraint collection**:

1. Executable top-level statements are the program entry. Every statically resolved call expression in those statements is an entry call site, including calls inside a branch that static control-flow analysis marks unreachable.
2. The **constraint-reachable function set** is the least set containing every function called from a top-level call site, then containing every function called in the body of a member. For this traversal, include calls in all source branches, even statically unreachable branches.
3. Gather parameter constraints from top-level call sites and all calls in bodies of constraint-reachable functions, including calls in unreachable branches.
4. Calls inside a function definition outside the constraint-reachable set do not provide parameter constraints to their targets. The calls are still fully parsed, name-resolved, arity-checked, cycle-checked, and their argument expressions are statically checked.
5. An unreachable parameterized function with no eligible entry-reachable call anchor is rejected with `unresolved_parameter_type`; its internal calls cannot anchor other functions.

After parameter types are inferred from eligible sites, validate every call site, including calls inside unreachable function bodies, against each known target parameter type. A mismatch at such a call is `parameter_type_mismatch`, but that call still does not become an anchor. If the target parameter remains unresolved, defer that comparison and reject the unresolved formal with `unresolved_parameter_type`.

This is static call-graph reachability, not runtime execution tracing. A call in a known-dead branch participates if its containing top-level region or function is constraint-reachable. An entirely uncalled function does not become an anchor merely because its body contains literals.

## 3. Deterministic propagation and diagnostics

Use the following monotone fixed-point procedure:

1. Initialize every parameter as `Unresolved`. Collect all function headers and all resolved call nodes; perform the whole-program syntax/name/arity/duplicate/cycle checks first.
2. Compute the constraint-reachable function set as defined above.
3. Repeatedly inspect eligible call expressions and body expressions. Infer expression types from literals, typed lexical bindings, known parameter facts, operators, constructors, and already known function return types. Add each currently known eligible argument type to the target parameter's constraint set. Maintain provisional Return joins using §4; do not emit Return-join diagnostics during this step. A function with no Return has the existing `Nothing` return type. Propagate newly known call result types into enclosing argument/Return expressions on later passes.
4. Stop when a full pass adds no new `Known(T)` parameter or return/expression type fact. The procedure terminates: there are finitely many syntactic type facts, facts only progress from unresolved to known, and call cycles have already been rejected.
5. After propagation, order each parameter's eligible, known call-site constraints by source position. The earliest eligible constraint is the anchor. Every later eligible constraint of a different exact type produces `parameter_type_mismatch`; repeated equal constraints do not. Also compare every ineligible call argument against a known target parameter; an incompatible actual argument produces `parameter_type_mismatch` without changing the anchor.
6. Emit all `parameter_type_mismatch` diagnostics in this exact lexicographic order:
   1. function declaration source order;
   2. parameter declaration order within that function;
   3. conflicting call-site source order for that parameter, whether it is an eligible conflicting constraint or an ineligible call checked against an already known formal.

   Source order means lexical order in the Natura compilation unit. A conflicting-call diagnostic is associated with that call's argument expression; if a call has multiple conflicting argument positions, the parameter declaration order decides their order. Diagnostic ordering is computed from source locations after fixed-point analysis, never from worklist, traversal, or discovery order.
7. Finalize Return joins using §4. Emit `return_type_mismatch` or a Result payload mismatch only from a final join. A provisional conflict is not a committed diagnostic. After final joins, report `unresolved_parameter_type` for remaining unresolved formals in function declaration and parameter order. No execution is generated.

The algorithm can use repeated full passes or a worklist as long as it produces the same constraints and the same required diagnostic ordering.

## 4. Provisional analysis and final Return diagnostics

During fixed-point propagation, a control-flow condition whose type depends on an unresolved parameter or expression creates a pending Boolean type obligation. The checker must not assume it is Boolean, evaluate it, or use it to eliminate either branch.

While the condition remains unresolved:

1. Retain the condition's unresolved type obligation.
2. Continue static checking all expressions and Return statements in both branches.
3. Treat both branches as potentially reachable and include every potentially reachable Return in a **provisional Return join**. If an `Otherwise` is absent, include the possible fallthrough path under the existing `incomplete_return` rule.
4. A conflict found by this provisional join is analysis state only. Do not emit or commit `return_type_mismatch` or a Result payload mismatch yet.

After fixed-point propagation:

1. Determine the final condition types and any branch reachability statically provable under the existing rules. A context that requires Boolean does not infer Boolean for an unresolved expression.
2. Recompute the final Return join using the final reachability information.
3. If the condition remains unresolved, conservatively include all potentially reachable branches in the final join. If it is known Boolean but its value is unknown, include both branches. If static analysis proves a Boolean condition's value, exclude the proven-dead branch's Returns from the final join while still statically checking expressions in that branch.
4. Emit `return_type_mismatch` or the applicable Result payload mismatch only when the **final** Return join conflicts. Discard any provisional conflict that disappears because fixed-point information proves the relevant Return path unreachable.
5. Report `unresolved_parameter_type` independently if the condition remains unresolved. It does not replace a final Return mismatch, and a final Return mismatch does not replace it.

If recomputing final joins establishes a function return type needed by existing expression/call propagation, feed that fact into the same fixed-point analysis and repeat finalization until no new type facts or reachability facts arise. Return diagnostics remain uncommitted until this joint analysis is stable. This does not change parameter constraints or control-flow semantics; it ensures diagnostics use final rather than provisional information.

An unresolved condition is never evaluated or used to infer Boolean. A statically known invalid non-Boolean condition remains a type error and cannot prune a branch. This clarification does not change existing behavior for statically known conditions or known unreachable branches.

## 5. Required case outcomes

| Situation | Outcome |
|---|---|
| Entry directly calls `f(1)` | `f`'s corresponding parameter is `Known(Number)`. |
| Entry calls `A(1)` and A calls `B(x)` | A.x becomes Number, then B's corresponding parameter becomes Number. |
| Multiple eligible calls provide the same exact type | Accepted; one `Known(T)` fact remains. |
| Multiple eligible calls provide differing types | Static `parameter_type_mismatch`, sorted by declaration/parameter/call-site source order. |
| No eligible call supplies a known type | Static `unresolved_parameter_type`. |
| A chain is called only from an unanchored/unreachable function | No seed exists; parameters remain unresolved and are rejected. |
| A function definition is unreachable from all entry call sites | Its body is still fully statically checked; its calls do not constrain targets, but are checked against known target parameters; unresolved parameters are rejected. |
| A call is in an unreachable branch of an entry-reachable region | It still participates in constraints and its argument/body is statically checked. |
| A function body uses a parameter in an operation that requires a type | The operation validates a known type; it does not supply an inference constraint. An unresolved dependency produces `unresolved_parameter_type`, not a silent skip. |
| A known closed Record lacks an accessed field in any body | Static `unknown_record_field`, regardless of constraint reachability. |
| A condition depends on an unresolved parameter | Both branches are checked and included provisionally. No diagnostic is committed from that join before fixed-point finalization. If still unresolved, both remain in the final join; report final Return conflicts and independently `unresolved_parameter_type`. |
| A condition's type is known Boolean but its value is not statically known | Both branches remain possible and contribute to the final Return join. |
| A condition is statically known and makes one branch unreachable | Type-check both branches, exclude the proven-dead branch's Returns from the final join, and discard provisional conflicts that depended only on those Returns. |

## 6. Scope and compatibility

This clarifies Return-diagnostic finalization only. It preserves the v0.2.3 O-20/O-21 core decisions: closed Records with static missing-field rejection; entry-reachable constraint propagation; calls in unreachable branches of reachable regions participate; unreachable function bodies do not anchor parameters; exact type matching; and no recursion. Result, Nothing, function-call graph, and Number rules are unchanged. DR-9 approval and parser/type-checker tests remain required.

