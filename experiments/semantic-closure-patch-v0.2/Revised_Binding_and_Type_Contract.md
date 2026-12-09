# Binding and Type Contract — Patch v0.2

**Status: Proposed; DR-1/DR-2/DR-3/DR-4 approval required.**

## 1. Bindings

- `Let x be e`: evaluate e; create x in current scope with the inferred, fixed static type.
- `Set x to e`: x must be visible and already bound; e must have exactly the same type; rebind x only. Type mismatch is `set_type_mismatch`.
- Duplicate Let in one scope, Set of an unknown name, or type-changing Set is a static error.
- Nested block may shadow an outer binding. Parameters and loop variables are local. Exiting a block restores the outer scope.
- Function and variable names share one namespace. A variable may not use any function name, even in a nested scope; duplicate/colliding names are `duplicate_binding`.
- `ok` and `error` are reserved constructor names and cannot be binding/function names.
- Conditional paths merge binding types by exact equality; incompatible assigned types are static errors, never implicit coercions.

## 2. Type equality

Core types: Number, Text, Boolean, Nothing, List<T>, ordered structural Record, and built-in tagged Result. There is no Any, subtyping, nullable, union, general generic syntax, implicit cast, or open Record row.

List<T> elements must be exactly same T. For Records this means identical field set, field types and **field order**. `[ {x: 1}, {x: "a"} ]` is static `list_element_type_mismatch`, even if a particular Sort key might appear comparable.

## 2a. Operator types

- Unary minus and `+`, `-`, `*`, `/` accept only Number; Text concatenation is not supported.
- `and`, `or`, `not` accept only Boolean. `and` and `or` short-circuit left-to-right; both operands are statically checked.
- Ordering comparisons accept matching Number, Text or Boolean operands using the order in Revised Core §5a. Equality/inequality accepts equal static types and recursively compares scalar, ordered List, ordered Record and tagged Result values; Nothing equals Nothing only.
- Different static types in a comparison are `comparison_type_mismatch`. `is nothing` accepts any type; Result tests require Result.

Record field order is intrinsic observable value metadata, established by literal order or Read Schema order. It is independent of structural compatibility and independent of a Save Schema's output order.

## 3. Nothing

Nothing is the singleton type whose only value is `nothing`. It is not a nullable marker.

| Use | Result |
|---|---|
| `Let n be nothing`; `Set n to nothing` | Valid; n remains Nothing |
| Set a Nothing binding to Text/Number | Static type mismatch |
| `[nothing]`, `List<Nothing>` | Rejected as `nothing_collection_element`; Nothing is not a generic placeholder or collection element |
| Nothing as ordinary function argument | Rejected as `nothing_argument` |
| `Let xs be []` without expected List<T> | `ambiguous_empty_list_type` |
| Empty List where expected List<T> is statically known | Valid List<T> |
| `{x: nothing}` | x has exact Nothing field type; no nullable coercion |
| Custom Record field declaration of Nothing | Unsupported (no user-defined types/field declarations); CSV Schema rejects Nothing |
| Function with no Return | Returns Nothing; this does not satisfy a different required return type |

A dynamically shaped Record with an absent field is `EvaluationError(absent_field)`, but no dynamic Record source is included in the 1.0 core. Accessing a field absent from a statically closed Record is BLOCKED pending DR-3 (O-20); no Agent may invent a dynamic row type. An empty Text, empty List, Nothing, missing search result and EvaluationError are distinct. Missing-search default is not defined; unsupported search behavior is rejected.

## 4. Structural value semantics

List and Record are logical values. Copying/rebinding/passing/returning has value semantics. Implementations may share physical storage only if no program can observe a mutation through another binding. Core contains no in-place element/field mutation. `Set b to newValue` changes b, not other bindings. Function parameters are logical value copies; Set in the callee does not affect caller's binding.

## 5. Result type state

Result typing is finite and described in `Revised_Result_and_Error_Contract.md`:

```text
variants = {ok}, {error}, or {ok,error}
each payload = Known(Type) or Unknown
```

Unknown payload is not Any; cannot be used/extracted/converted. `ok(v)` and `error(e)` set one known variant and leave the other Unknown. `try e` sets ok to `type(e)` and error to ErrorSnapshot. Branches narrow; impossible branch is marked unreachable. At joins, for a reachable tag, every reachable incoming payload must be Known and exactly the same type to preserve Known; a reachable Unknown input makes the joined payload Unknown; differing known types are static `result_payload_type_mismatch`. Function Return paths use the same join.

## 6. Functions and call resolution

- Definition: `Define name from p1, p2:`. Invocation: `name(arg1, arg2)`.
- Zero-parameter function declaration/call is unsupported and rejected (`zero_parameter_function` / `zero_argument_call`).
- Before type/effect checking bodies, collect all program-level function declarations. Forward calls to later declarations are supported. Resolve function names in the unified program-level namespace. A variable binding may not use any function name, even in a nested scope; this prevents shadowing from changing call resolution. Ordinary variable-to-variable lexical shadowing remains allowed.
- Unknown function: `undefined_function`; duplicate/colliding name: `duplicate_binding`; recursion/call graph cycle: `unsupported_recursion`.
- Calls with the wrong number of arguments are `call_arity_mismatch`. Parameters infer constraints from all program call nodes after function collection, including calls in unreachable branches. Incompatible uses are `parameter_type_mismatch`; a parameter with no concrete call site is `unresolved_parameter_type`. Call arguments evaluate left-to-right and pass by logical value.
- `Return` outside any function body is static `return_outside_function`.
- No Return statements means Nothing return. With any Return, every reachable exit must return; otherwise `incomplete_return`. Return types must join exactly; same-tag Result payload mismatch is `result_payload_type_mismatch`.

## 7. Result narrowing checklist

| Context | Legal? |
|---|---|
| `is ok` / `is error` on non-Result | No: `result_test_requires_result` |
| Test known single-variant Result for absent tag | Test allowed; corresponding branch unreachable |
| Extract known payload in matching reachable branch | Yes |
| Extract in opposite branch | No: `result_variant_mismatch` |
| Extract in unguarded/unknown tag | No: `unchecked_result_extraction` |
| Extract Unknown payload | No: `unknown_result_payload` |
| Extract inside impossible branch | No: `unreachable_result_extraction` |
| Copy Result binding, then extract based on source test | No refinement transfer to alias |
| Set tested binding, then extract using old narrowing | No; Set invalidates narrowing |

No full pattern-matching system is introduced.
