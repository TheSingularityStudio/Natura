# Natura 1.0 — Approval Sheet, v0.2.4

**Decision draft only. Every DR remains Proposed; no approval is recorded or implied.**

| DR | Grouped decision scope | Current candidate | Status |
|---|---|---|---|
| DR-1 | Minimal core boundary | Keep a small deterministic core; unsupported constructs are rejected; original samples remain unchanged. | Proposed; user approval required |
| DR-2 | Let/Set and value semantics | Let fixes inferred type; Set rebinds same type only; no observable mutation through shared aliases. | Proposed; user approval required |
| DR-3 | **One grouped Null-model taxonomy decision:** Nothing/no-nullable semantics and O-20 absent-field semantics, distinguished from empty Lists, missing results, and execution errors. | Nothing is independent and not nullable. Closed Records reject statically absent fields as `unknown_record_field`; dynamic Records and runtime `absent_field` are outside 1.0. Empty List needs known `List<T>`; missing-search behavior stays explicitly unsupported/OPEN. These taxonomy choices are grouped under this single DR-3; O-20 is not a separate DR. DR-4 separately governs Result/try/permission mechanisms. | Proposed; user approval required |
| DR-4 | Result, EvaluationError, try, permissions/effects | ResultValue is ordinary; EvaluationError is separate; try captures EvaluationError only; static effects and runtime grants remain distinct. | Proposed; user approval required |
| DR-5 | Number and observable output | Binary64 and the specified canonical output candidate remain proposed. Prior independent mathematical vector check does not imply implementation conformance. | Proposed; user approval required |
| DR-6 | Sort | Pure, stable transform with explicit result binding. | Proposed; user approval required |
| DR-7 | `the results` | Exclude implicit anaphora; require explicit bindings. | Proposed; user approval required |
| DR-8 | User-defined types | Defer from 1.0 Core; reject unsupported type declarations. | Proposed; user approval required |
| DR-9 | Function calls and parameter propagation | Parenthesized calls, no zero-parameter functions, forward resolution, no recursion, exact call-site type propagation, deterministic mismatch ordering, and final Return diagnostics after provisional analysis. | Proposed; user approval required |
| DR-10 | CSV Schema and paths | Strict explicit Schema; Text path expressions with host-defined path policy. | Proposed; user approval required |

## DR-3 mapping note

The single DR-3 row intentionally covers both Nothing/nullability and O-20 field-access semantics as parts of the missing/null taxonomy. This mapping follows the original DR-3 Null-model question and the revised approval materials; it is not inferred solely from an Open Issues table. DR-4 remains the separate decision for Result, try, and permission mechanisms. O-20 changes the candidate recommendation from a general absent-field runtime error to static rejection for closed Records, but does not create a new DR number.

All DR-1…DR-10 remain Proposed. No decision has been approved, and Natura 1.0 is not frozen.

