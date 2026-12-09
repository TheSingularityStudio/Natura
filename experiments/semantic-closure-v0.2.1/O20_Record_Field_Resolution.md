# O-20 — Record Field Access Resolution

**Status: Recommended proposal; DR-3 remains Proposed and requires user approval.**

## Resolution

Natura 1.0 Records have closed, statically known structural types. For a Record binding of known type:

1. A field declared by the Record type may be accessed.
2. Access to a field not in the closed type is rejected during static checking with `unknown_record_field`.
3. This access must not produce a runtime `EvaluationError`.
4. Dynamic Record values, open rows, and runtime-dynamic field lookup are outside Natura 1.0 Core.

This chooses the smaller alternative already recommended in v0.2 and avoids adding a dynamic Record source solely to make a runtime error reachable. It does not expand the language.

## Error-model effect

`absent_field` is **not** a Natura 1.0 Core runtime error. It must not occur in the 1.0 `EvaluationError` registry, executable Semantic Representation, or expected runtime outcomes. Any v0.2 examples of `EvaluationError(absent_field)` describe a hypothetical future dynamic-Record extension only; they are superseded for the proposed 1.0 candidate by `Contract_Patch_Set.md`.

`unknown_record_field` is a static diagnostic, not a value and not an `EvaluationError`. It is reported before execution/code generation. Its context should identify the receiver binding/type and requested field; exact diagnostic serialization remains part of the unapproved error/report schema.

## Compatibility and future extension

Programs that rely on trying a missing field and catching `absent_field` are not valid under this 1.0 candidate. They must be rejected statically. A future version may introduce a dynamic Record type/source and a runtime `absent_field` contract, but must do so explicitly and independently; this proposal reserves that design space without defining it.

## Tests and validation status

- `REC-01` in `O21_Function_Type_Propagation_Tests.md` checks a known closed Record with a missing field and expects static `unknown_record_field`.
- The existing v0.2 Result tests contain no test that requires runtime `absent_field`; their Result/EvaluationError distinction remains unchanged.
- No Natura test was executed. `REC-01` is specified and `not_run`.

