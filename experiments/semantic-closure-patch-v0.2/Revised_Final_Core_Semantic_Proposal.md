# Natura 1.0 Core Semantic Proposal — Targeted Patch v0.2

**Status: Proposed; requires user approval. Not a frozen specification.** This is a targeted revision of the v0.1 integrated candidate. It does not modify or supersede historical materials.

## 1. Scope and architecture

Natura remains a readable, deterministic bridge between AI prompts and conventional code. Meaning is independent of Agent/model. Agents analyze, translate and validate; they do not supply missing meaning. Generated code executes without AI.

The four layers remain **Natura Language**, **Natura Protocol**, **Agent Toolchain**, and **Execution Environment**. The core stays limited to bindings, scalar/structural values, expressions, conditionals, loops, functions, Filter, pure Sort, Show, CSV Read/Save, Result and declared permissions. Unsupported constructs are rejected with source location and reason.

## 2. Completion and value model

Expression evaluation returns exactly one of:

```text
Completion<T> = Value(T) | EvaluationError(ErrorData)
```

`EvaluationError` is a control completion, not a Natura value. `ResultValue` is an ordinary tagged Natura value. In particular:

```text
Value(Result.error("bad")) != EvaluationError("bad")
```

Operands evaluate left-to-right. Once an EvaluationError occurs, remaining operands and the containing operation do not execute. Errors propagate through expression, block and function-call boundaries until an enclosing `try` or program boundary.

## 3. Finite Result type model

Result is the sole built-in tagged sum; this is not general union/generic inference. Its static type is represented as:

```text
ResultType {
  variants: subset of {ok, error}, nonempty
  ok_payload: Known(Type) | Unknown,
  error_payload: Known(Type) | Unknown
}
VariantSet = {ok}, {error}, or {ok,error}
```

The runtime value always has exactly one tag. `Unknown` means that no payload type is statically available for that variant (because it is unconstructed on a path or type information is incomplete); it is not `Any`, is not a value type, cannot be used in operations or extraction, and cannot be converted.

- `ok(v)` has known ok payload type `type(v)` and unknown error payload.
- `error(e)` has known error payload type `type(e)` and unknown ok payload.
- An unconditionally known tag makes the opposite `is` branch unreachable. An unknown tag permits both branches.
- A branch test refines the tested binding's `VariantSet` and selects the corresponding payload type. The refinement is valid only within that branch, for that binding, until it is Set; Set invalidates it. Aliases do not inherit refinements.
- Extraction is legal only for the matching variant in a reachable refined branch and only when its payload type is Known. Otherwise it is a static error. No full pattern matching is added.
- At control-flow merges, join the variant sets. For each tag, ignore incoming paths on which that tag is absent. If all paths on which it is reachable have Known payloads of exactly the same structural type, the joined payload is Known; differing known types are `result_payload_type_mismatch`. If any path on which it is reachable has Unknown payload, the joined payload is Unknown. Unknown is never promoted to a known type.
- Function Return paths use the same join, after requiring every reachable function exit either to Return or to be a no-Return fallthrough (a function with no Return anywhere returns Nothing). Mixing a reachable fallthrough with a value Return is a static `incomplete_return` error. Different Result tags may have different payload types. Same-tag incompatible types are rejected.
- `is ok` and `is error` require a Result-typed binding; otherwise `result_test_requires_result`. The test returns Boolean and never extracts.

Concrete cases:

| Program fact | Static result |
|---|---|
| `Let r be ok(3)` then `If r is error:` | Static pass; error branch unreachable; `error value of r` there has no runtime value and is prohibited as an extraction in dead code (`unreachable_result_extraction`). Else/ok branch is reachable; success payload type Number. |
| `Let r be error("failed")` then `If r is ok:` | Static pass; ok branch unreachable; success extraction there is `unreachable_result_extraction`. Error branch is reachable; error payload Text. |
| Static-checker fixture for a binding with `variants={ok,error}`; each matching branch extracts | Static pass only if the corresponding payload type is Known for that variant; a reachable Unknown payload makes that branch extraction `unknown_result_payload`. This is a type-state fixture, not a Natura source construct. |
| One Return `ok(Number)`, another Return `error(Text)` | Static pass; type is `{ok:Number,error:Text}`. |
| Two Returns `ok(Number)` and `ok(Text)` | Static reject `result_payload_type_mismatch`. |
| `try e`, where `e` has normal type T and can raise EvaluationError | Type is `{ok:T,error:ErrorSnapshot}`; if T itself is Result, it is nested under ok. |
| Function returns `ok(Number)` / `error(Text)`; caller branches and extracts | Static pass with the joined type `{ok:Number,error:Text}` and narrowed extraction types. |

Unreachable branches are still parsed and name-resolved, but are not emitted or executed. Their expressions are checked for syntax and declaration correctness; variant extraction in an impossible branch is rejected rather than assigned a fabricated payload type.

## 4. `try` and ordinary Result

`try e` evaluates `e` once:

```text
Value(v)            -> Value(ok(v))
EvaluationError(e)  -> Value(error(ErrorSnapshot(e)))
```

The resulting static type is exactly `{ok:type(e), error:ErrorSnapshot}`. A normally returned Result is not unwrapped: `try (ok(3))` has type `{ok: Result<{ok:Number,error:Unknown}>, error:ErrorSnapshot}`. A function returning Result returns that Result as an ordinary value. A function EvaluationError propagates to a surrounding try. `try` catches `permission_denied` but never grants permission.

ErrorSnapshot is an ordered Record `{code: Text, context: List<{name: Text, value: Text}>}`. Context entries follow the error-code contract's order. Extracting it gives an ordinary Record value, distinct from the original EvaluationError.

## 5. Binding, structural values and Nothing

- `Let` introduces a new binding and fixes its inferred type. Same-scope duplicate binding is a static error. `Set` rebinds an existing visible binding only to exactly the same type; unbound target or mismatch is a static error.
- Nested scopes may shadow outer bindings. Parameters and loop variables are local. Function and variable names share one program-level namespace; duplicate names are rejected.
- List and Record are logical structural values. Physical sharing is allowed only if mutation is unobservable. Core has no in-place List/Record field/element mutation. Rebinding one binding never changes what another observes.
- Nothing is a singleton independent type. It is not nullable and is not a universal placeholder. `List<Nothing>`, Nothing collection elements, and Nothing function arguments are rejected. An empty List requires a known expected `List<T>` type; otherwise static `ambiguous_empty_list_type`. A Record literal may have a field whose exact type is Nothing, but this does not make it nullable.
- List elements require identical structural type, including Record field set, field types and field order. An incompatible list literal is rejected before use.
- A dynamically shaped Record with a missing field would raise EvaluationError `absent_field`; dynamic Records are not otherwise in the 1.0 core. For a statically closed Record whose type omits the requested field, behavior is BLOCKED pending DR-3 (O-20); an Agent must not treat it as a dynamic record.

## 5a. Operator typing and evaluation

- Unary `-` and binary `+`, `-`, `*`, `/` require Number operands and return Number. Text concatenation is not supported. Division by either zero sign produces `division_by_zero`; other arithmetic follows §10.
- `not`, `and`, and `or` require Boolean operands and return Boolean. `and` and `or` short-circuit left-to-right; static type checking still analyzes both operand expressions.
- `is greater than`, `is less than`, and their inclusive forms require matching operand types, limited to Number, Text, and Boolean. Ordering is finite numeric order (`-0` equals `+0`), Unicode scalar-value lexicographic Text order without normalization, and `false < true`, respectively.
- `is equal to` and `is not equal to` require the same static type and compare values structurally: scalar equality by value; List equality elementwise in order; Record equality by corresponding ordered field names and values; Result equality by tag and payload. Nothing equals only Nothing. Mismatched static types are `comparison_type_mismatch`.
- A Result whose reachable variant payload is Unknown cannot be shown or compared as a whole; report `unknown_result_payload`. Tag tests remain legal because they do not inspect payloads.
- `is nothing` accepts any ordinary value and returns whether it is Nothing. `is ok`/`is error` are restricted to Result bindings (§3). Comparison chaining is rejected unless parenthesized.

## 6. Functions and calls

- Function definitions use `Define f from x, y:`; calls use `f(x, y)`. Calls require at least one argument; zero-parameter definitions/calls are unsupported and rejected.
- `ok` and `error` are reserved built-in constructor names, not user-definable functions or bindings; their call syntax constructs ResultValue nodes.
- All function definitions are collected program-wide before body analysis, so a call to a later definition is a valid forward call. Function names resolve program-wide in the shared namespace.
- Unknown call target: static `undefined_function`; duplicate definition/name: `duplicate_binding`; any call-graph cycle, including self-call: static `unsupported_recursion`.
- Calls must match the declared parameter count (`call_arity_mismatch`). A parameter position must have exactly the same inferred type at every call site (`parameter_type_mismatch`). `Return` is legal only inside a function (`return_outside_function`).
- No binding may use any program-level function name (including a nested local binding), avoiding function/value shadow ambiguity. Ordinary lexical bindings may still shadow other outer bindings.
- Arguments evaluate left-to-right, by logical value. A parameter assignment is local. EvaluationError in an argument prevents function entry. Result returns normally as a value.
- A function with no Return statements returns Nothing. If it has any Return, all reachable exits must Return and all paths must have a compatible return type; otherwise static `incomplete_return` or `return_type_mismatch`.
- Parameter types are inferred from all statically resolved call sites across the whole program, including call nodes in unreachable branches. Each parameter position must have one exact type; incompatible call sites are static errors. A function parameter with no concrete call-site type is rejected as `unresolved_parameter_type`. Forward resolution is performed before this inference; recursion rejection makes the call graph acyclic.

## 7. Data operations

- Filter is pure, preserves source order, and creates a new List. `it` is scoped to one predicate evaluation; a bare field in a predicate means `it.field`.
- Sort is a pure expression, written `Sort source by key in ascending order` or `... descending order`. The caller binds the result explicitly. Semantic Representation records `input`, `key`, `direction`, `output`, `stable=true`, `mutates=false`.
- Each key expression is evaluated exactly once per input element, left-to-right, before comparisons. A key error propagates. Keys must be homogeneous Number, Text, or Boolean. Number ordering is finite numeric order with -0 equal to +0; Text uses Unicode scalar-value lexicographic order (no locale or normalization); Boolean uses false < true. Stable ties retain input order in both directions.
- Count returns Number. Missing-search behavior has no global default; search operations without an explicit core rule are rejected.

## 8. Effects and permissions

Effects are statically recorded in two categories:

| Category | Core examples | Declaration | Runtime grant |
|---|---|---|---|
| Ambient Effect | `stdout_write` | No `Require permission` | No capability check; Execution Environment provides stdout |
| Capability-gated Effect | `file_read`, `file_write` | Required at function and file scope for transitive requirements | Required before each file effect |

Effect sets propagate by direct-effect plus callee transitive-effect union. Permission sets are the capability-gated subset. Missing static declaration is a compile/validation error before execution. Runtime authorization is separate; on denial, `permission_denied` is produced before any file open/read/create/truncate/write. A `try` may catch denial and continue with pure computation; a later unauthorized effect is checked and denied again. Ambient stdout failure produces `io_error`, never `permission_denied`.

## 9. CSV paths and schema

Read and Save take a **Text expression**, not just a string literal:

```natura
Require permission file_read
Require permission file_write
Let inputPath be "users.csv"
Read users from inputPath as { name: Text, age: Number }
Save users to "out.csv" as { name: Text, age: Number }
```

The path expression must statically type-check as Text; other types are static `path_type_mismatch`. Read evaluates its path once; Save evaluates its data expression, then path, once in source order. EvaluationError propagates before the Save file operation. After pure lexical path-policy checks, runtime grant is checked before filesystem metadata access or symlink resolution. Execution Environment must provide the path root, sandbox and resolution policy; missing policy is `path_policy_error`, never an Agent default.

Read and Save each declare an ordered, nonempty Schema. CSV header field set must exactly equal the Schema set; types are not inferred. Read normalizes Record field order to its Schema. Save accepts structurally compatible Records even if their source field order differs; output columns always follow the explicit Save Schema. See `Revised_CSV_Contract.md`.

The Semantic Representation for Read/Save records the path expression and its inferred Text type, ordered Schema, capability-gated effect, and operation evaluation order. Read also records its output binding; Save records its data input and Schema-defined output column order. This remains a conceptual node contract, not an approved serialization schema.

## 10. Number and observable output

Number values are finite IEEE-754 binary64. Decimal source literals convert by exact decimal-to-binary rounding to nearest, ties-to-even; a literal that rounds to infinity is a static `number_literal_out_of_range`, while underflow follows correctly rounded IEEE-754, including subnormal results and rounding to signed zero. Each arithmetic operation rounds once to binary64, roundTiesToEven, with no reassociation or fused contraction. Division by ±0 is `division_by_zero`; arithmetic overflow/non-finite result is EvaluationError `non_finite_number`. Underflow is not an error. NaN and Infinity are not source literals and are not valid successful Number values.

Canonical Number text is defined by a unique shortest-decimal rule, then notation policy:

1. For the finite binary64 magnitude, choose a decimal significand with the fewest significant digits that parses back (under the specified decimal-to-binary rule) to exactly that binary64.
2. Among equal-length candidates choose the exact decimal value closest to the binary64 value; on an exact distance tie choose the candidate with an even final significand digit.
3. Strip insignificant trailing significand zeros. This yields a unique pair of significand and base-10 exponent.
4. For the absolute value of the shortest decimal in `[10^-6, 10^21)`, expand that pair to fixed notation. Otherwise use scientific notation with one digit before the decimal point, omit a decimal point when there are no fractional digits, use lowercase `e`, include `+` for nonnegative exponent, and never pad exponent digits with zero.
5. Prefix `-` exactly when the binary64 sign bit is negative and magnitude is nonzero; never prefix `+`. Omit `.0`; render either signed zero as `0`.

This is a protocol algorithm, not a host formatter call. Every target must use an implementation conforming to it (e.g. a verified Ryu/Schubfach implementation plus the exact notation policy) and pass byte vectors in `Revised_Semantic_Closure_Tests.md`.

Show writes top-level Text literally (including embedded control characters), nested Text in double quotes, Boolean and Nothing as `true`/`false`/`nothing`, List as `[v1, v2]`, Record as `{field: value, ...}` in field order, and Result as `ok(value)`/`error(value)`. Delimiters use exactly comma plus one ASCII space; no other optional spaces occur. Nested Text escaping is: `\\` for backslash, `\"` for quote, `\n`, `\r`, `\t`; U+0000–U+001F other than those three and U+007F–U+009F use lowercase `\u{hex}` with no leading zeroes; all other Unicode scalar values are emitted literally as UTF-8, with no normalization. Top-level Text is emitted raw UTF-8 without quoting or escaping. Each Show appends exactly one LF byte after the rendered value. These rules plus vectors are in Revised Tests.

## 11. Status

Every item here remains Proposed. P1 Result rules, P2 Number algorithm, P3 path rule, P4 effects, P5 function boundary, and P6 Record/Schema ordering are specified as candidates. If a user rejects a recommendation, revise the affected contracts/tests before any conformance claim. Nothing in this proposal marks a DR approved.
