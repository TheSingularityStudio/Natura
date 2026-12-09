# Result and Evaluation Error Contract — Patch v0.2

**Status: Proposed; DR-4 approval required.**

## 1. Semantic distinction

```text
Value(ResultValue(tag, payloads))    ordinary Natura value
EvaluationError(code, context)      evaluation control completion
```

`error("failed")` creates `Value(ResultValue(error, payload))`; it does not fail execution. A field access, division, Read/Save, permission check or function expression may instead finish as `EvaluationError`. A Result constructor does not wrap an EvaluationError arising while evaluating its argument.

## 2. Finite static type representation

Use the finite shape:

```text
ResultType {
  variants: subset of {ok, error}, nonempty
  ok_payload: Known(Type) | Unknown
  error_payload: Known(Type) | Unknown
}
```

Unknown means a payload type is unavailable for that variant (unconstructed on a path or incomplete type information); it is never a value type or Any.

| Expression/path | Inferred type |
|---|---|
| `ok(v)` | variants `{ok}`; ok payload `type(v)`; error payload Unknown |
| `error(e)` | variants `{error}`; error payload `type(e)`; ok payload Unknown |
| `try e` | variants `{ok,error}`; ok payload `type(e)`; error payload ErrorSnapshot |
| Return paths containing only `ok(v)` | variants `{ok}` with joined ok payload |
| Return paths containing only `error(e)` | variants `{error}` with joined error payload |
| Return paths with both tags | union of those tags; each payload joined independently |

Payload joins are exact type equality only. For each tag, ignore paths on which that tag is absent. If every path on which the tag is reachable has a Known payload of the same type (including structural field order), the joined payload is Known. Differing Known types produce static `result_payload_type_mismatch`. If any path on which the tag is reachable has Unknown payload, the join is Unknown; Unknown is never promoted to Known. No widening, coercion, Any, or union payload type. A path that cannot construct a tag contributes no payload for it. An Unknown payload cannot be extracted or used as an ordinary value.

Every function with at least one Return must return on all reachable exits; mixed Return/fallthrough is `incomplete_return`. If there are no Return statements, function result is Nothing. Result returns are ordinary function results and are not implicitly unwrapped.

## 3. Branch reachability and narrowing

`is ok` and `is error` require a Result binding; other operand types produce static `result_test_requires_result`.

- If the binding's VariantSet excludes the tested variant, that branch is statically unreachable. It is parsed and name-resolved but not emitted/evaluated. Payload extraction in that branch is rejected as `unreachable_result_extraction`.
- If the tested variant is possible, the true branch narrows the binding to that singleton tag and exposes only its Known payload type. The false branch narrows to the other tag if it is in VariantSet; otherwise false branch is unreachable.
- Refinement is branch-local and binding-specific. Copying to another binding does not copy refinement. `Set` invalidates it.
- `error value of r` is legal only in reachable error-narrowed branch with known error payload. `success value of r` is legal only in reachable ok-narrowed branch with known ok payload. Wrong branch is `result_variant_mismatch`; unknown payload is `unknown_result_payload`; no dominating test is `unchecked_result_extraction`.
- No complete pattern matching, implicit extraction or extraction outside the guard is supported.

### Required outcomes

1. `Let r be ok(3)` then `If r is error:`: static pass; error branch unreachable; the else branch has ok/Number. Extraction in dead error branch is a static unreachable-extraction error.
2. `Let r be error("failed")` then `If r is ok:`: static pass; ok branch unreachable; error branch has error/Text.
3. A Result whose tag is `{ok,error}` permits both branches; each extraction passes only if its payload type is Known. If a reachable variant has Unknown payload, extraction in that branch is static `unknown_result_payload`, not Any.
4. Return `ok(Number)` and `error(Text)` joins to `{ok:Number,error:Text}`.
5. Returns `ok(Number)` and `ok(Text)` reject with `result_payload_type_mismatch`.
6. `try` with normal expression type T joins to `{ok:T,error:ErrorSnapshot}`. For T itself Result, the ok payload is that whole Result type.
7. A caller of a function returning `{ok:Number,error:Text}` can test the tag and extract the matching payload; the function call does not unwrap.

## 4. Evaluation and propagation

Operands evaluate left-to-right; an EvaluationError stops the current expression and propagates through blocks and function boundaries until a `try` or program boundary. A call argument error prevents function entry. Return of a Result remains a normal value; Return evaluation error propagates.

Candidate stable runtime codes:

| Code | Meaning |
|---|---|
| `division_by_zero` | Divide by +0 or -0 |
| `non_finite_number` | Arithmetic result overflows to infinity or NaN |
| `absent_field` | A dynamically shaped Record lacks the requested field; dynamic Record inputs are not in the 1.0 core, and closed-Record missing-field behavior is BLOCKED (O-20) |
| `permission_denied` | Runtime lacks a required file capability |
| `file_not_found` | Resolved input path does not exist |
| `csv_schema_error` | Header/row/schema mismatch |
| `csv_conversion_error` | Cell does not convert under declared Schema |
| `csv_encoding_error` | Invalid UTF-8 or forbidden BOM |
| `csv_line_ending_error` | CRLF or bare CR record delimiter |
| `csv_syntax_error` | Invalid quoting/CSV syntax |
| `io_error` | Other file or stdout operation failure |
| `path_policy_error` | Execution Environment has no configured path policy or cannot resolve path |

Error context fields are ordered by code definition. The executor does not expose host exception text as a protocol value.

## 5. `try`

```text
Value(v)            -> Value(Result.ok(v))
EvaluationError(e)  -> Value(Result.error(ErrorSnapshot(e)))
```

ErrorSnapshot is the ordinary ordered Record `{code: Text, context: List<{name: Text, value: Text}>}`. The caught control completion ends. The produced Result.error remains a normal value; later `is error` and guarded extraction operate on that value. A normally returned Result is nested under ok. `try` catches `permission_denied`, but it neither alters declarations nor runtime grants.

## 6. Program boundary and display

An unhandled EvaluationError is reported once to stderr as `NaturaError: <code>\n`; structured context is available separately in the host execution result, not appended to stdout. Exit status is nonzero (proposed 1) and success is 0; exact code remains a host-contract approval item. A normal Result.error may be shown and exits successfully.

Show rules are in Revised Core §10 and the numbered vectors in Revised Tests. In particular, Show of a Result.error is not an unhandled error.

## 7. Semantic Representation

SM has distinct nodes:

```json
{"kind":"result_value","variant":"error","payload":{"kind":"text","value":"failed"}}
{"kind":"evaluation_error","code":"absent_field","context":[{"name":"field","value":"email"}]}
```

`try` has an explicit capture edge from EvaluationError to a ResultValue with ErrorSnapshot payload. Branch nodes record narrowed VariantSet and reachability. Function nodes record return-path types and joined ResultType. This is a required conceptual shape, not an approved serialization schema.
