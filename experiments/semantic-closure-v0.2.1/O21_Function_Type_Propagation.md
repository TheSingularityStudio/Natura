# O-21 — Function Parameter Type Constraint Propagation

**Status: Proposed algorithm; DR-9 remains Proposed. No type checker was executed.**

## 1. Constraint facts

Every function parameter has one type variable whose state is either `Unresolved` or `Known(T)`, where `T` is one exact Natura 1.0 core type. `Unresolved` is analysis state, not a language type. There is no `Any`, union, generic parameter, implicit conversion, or type guess from prose or function intent.

An eligible call site contributes a constraint only when the static type of its argument expression is known. The target parameter becomes `Known(T)` on its first such constraint. Any later constraint must have exactly the same type, including Record field order and the defined Result type state; otherwise static checking reports `parameter_type_mismatch` at the target parameter. A call whose argument type is not yet known contributes no constraint until a later propagation pass makes it known.

Function bodies' operators and operations check parameter types; they do not infer them. For example, `x + 1` does not independently establish that `x` is Number. A concrete call site must anchor it.

## 2. Program call graph and participating sites

1. Collect every program-level function definition before resolving calls. Validate duplicate names, reserved names, arity, undefined targets, and call cycles across the whole program, including definitions that are not entry-reachable. Any cycle is `unsupported_recursion`.
2. Treat executable top-level statements as the program entry. Every statically resolved call expression in those statements is an entry call site, including calls inside a branch that static control-flow analysis marks unreachable.
3. The **constraint-reachable function set** is the least set containing every function called from a top-level call site, then containing every function called in the body of a member. For this reachability traversal, include call expressions in all source branches, even statically unreachable branches.
4. Parameter constraints are gathered from top-level call sites and from all call expressions in bodies of constraint-reachable functions, including calls in unreachable branches.
5. Calls inside a function definition outside the constraint-reachable set do not provide parameter constraints to their targets. Such definitions and their call expressions are still parsed and checked for names, arity, duplicate declarations, and recursion. An unreachable parameterized function itself has no entry anchor and is rejected with `unresolved_parameter_type`; its calls cannot anchor another function.

This is static call-graph reachability, not runtime execution tracing. A call in a known-dead branch still participates if its containing top-level region or function is entry-reachable. An entirely uncalled function does not become an anchor merely because its body contains literals.

## 3. Deterministic propagation algorithm

Use the following monotone fixed-point procedure:

1. Initialize every parameter as `Unresolved`. Collect all function headers and all resolved call nodes; check arity and reject graph cycles first.
2. Compute the constraint-reachable function set as defined above.
3. Repeatedly, in source order of call expressions:
   - Infer expression types from literals, already typed lexical bindings, known parameter facts, operators, constructors, and any already known function return types.
   - For each eligible call, add each currently known argument type to the corresponding target parameter constraint.
   - For each function whose body expression facts are now available, infer its Return type using the existing v0.2 return-path join rules. A function with no Return has the existing `Nothing` return type.
   - Propagate newly known call result types into enclosing argument/Return expressions on the next pass.
4. Stop when a full pass adds no new `Known(T)` parameter or return/expression type fact.
5. If any parameter receives two non-identical types, report `parameter_type_mismatch`. If a Return-path join conflicts, use the existing return mismatch rule (`result_payload_type_mismatch` for incompatible same-tag Result payloads; otherwise `return_type_mismatch`).
6. After reaching a fixed point, report `unresolved_parameter_type` for every parameter still unresolved, ordered by function declaration source order and parameter order. No execution is generated.

Facts only move from `Unresolved` to one `Known(T)`; a different second type is an error, never a replacement. There are finitely many parameter positions, call-expression nodes, Return nodes, and syntactic types in the program, so each pass can add only finitely many facts. The algorithm therefore terminates. The call graph is also acyclic by the pre-check. Implementations may use a worklist instead of repeated full passes if they preserve the same result and diagnostic ordering.

## 4. Required case outcomes

| Situation | Outcome |
|---|---|
| Entry directly calls `f(1)` | `f`'s corresponding parameter is `Known(Number)`. |
| Entry calls `A(1)` and A calls `B(x)` | A.x becomes Number, then the type of `B`'s argument becomes Number and anchors B's corresponding parameter. |
| Multiple eligible calls provide the same exact type | Accepted; one `Known(T)` fact remains. |
| Multiple eligible calls provide differing types | Static `parameter_type_mismatch`; no conversion or overload selection. |
| No eligible call supplies a known type | Static `unresolved_parameter_type`. |
| A chain is called only from an unanchored/unreachable function | No seed exists; parameters remain unresolved and are rejected. |
| A function definition is unreachable from all entry call sites | Its body calls do not constrain other functions; its own unresolved parameters are rejected. |
| A call is in an unreachable branch of an entry-reachable region | It still participates in constraints, matching the prior v0.2 whole-AST rule. It can therefore expose a static type conflict. |
| A function body uses a parameter in an operation that requires a type | The operation validates a known type; it does not supply an inference constraint. An otherwise unanchored parameter is unresolved. |

## 5. Scope and compatibility

This resolves the propagation-algorithm gap only. It preserves v0.2's parenthesized calls, no zero-parameter functions, forward function collection, exact type matching, and recursion rejection. It does not alter Result, Return, Nothing, or expression type rules. DR-9 approval and parser/type-checker tests are still required.

