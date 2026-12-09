# O-20 — Record Field Access Resolution

**Status: Recommended proposal; DR-3 remains Proposed and requires user approval.**

Natura 1.0 Records have closed, statically known structural types. A field declared by the Record type may be accessed. Access to a field not in the closed type is rejected during static checking with `unknown_record_field`; it cannot produce a runtime `EvaluationError`. Dynamic Record values, open rows, and runtime-dynamic field lookup are outside Natura 1.0 Core and remain possible future-version design space.

`absent_field` is not a Natura 1.0 Core runtime error. It must not occur in the 1.0 EvaluationError registry, executable Semantic Representation, or expected runtime outcomes. Historical v0.2 examples of `EvaluationError(absent_field)` are superseded for the proposed 1.0 candidate and describe only a hypothetical dynamic-Record extension.

`unknown_record_field` is a static diagnostic, not a value or EvaluationError. It is reported before execution/code generation. Exact diagnostic serialization remains part of the unapproved error/report schema.

The O-20 regression is named **REC-01** in `O21_Function_Type_Propagation_Tests.md`. It expects static rejection for `r.email` when `r` has the closed type `{name: Text}`. No Natura test was executed; REC-01 remains `not_run`.

This remains a recommendation, not user approval. DR-3 is Proposed.

