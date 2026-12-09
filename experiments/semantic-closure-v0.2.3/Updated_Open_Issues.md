# Open Issues — v0.2.3 Update

This update preserves the v0.2.1 issue IDs and statuses while clarifying O-21 Return analysis. Proposals are not approvals.

| ID | Status | Current issue / v0.2.3 note | Decision or action required |
|---|---|---|---|
| O-01 / DR-1 | BLOCKED: approval | Core boundary remains Proposed. | Approve or alter the stated core inventory. |
| O-02 / DI-001 | BLOCKED: normative grammar | Grammar sketch is not a frozen grammar/parser. | Approve grammar direction, then complete grammar and parser validation. |
| O-03 / DR-2 | BLOCKED: approval | Fixed-type mutable bindings remain unapproved. | Approve Let/Set semantics. |
| O-04 / DR-3 | BLOCKED: approval | Nothing/no-nullable proposal remains unapproved; O-20 static missing-field rejection is still a recommendation. | Approve Nothing/nullability and O-20 recommendation. |
| O-05 / DR-4 | BLOCKED: approval | Result, ErrorSnapshot, and permission design remains consequential and unapproved. | Approve or revise those choices. |
| O-06 / DI-015 | BLOCKED: SM schema | No approved serialized Semantic Model schema/validator. | Approve a versioned schema and validator task. |
| O-07 / DI-016 | BLOCKED: Agent protocol | No normative report schema/stop condition or traceability payload. | Approve protocol reporting requirements. |
| O-08 / DR-5, DI-017 | BLOCKED: approval + execution | v0.2.1 mathematical vector verification is unchanged; no Natura implementation passed it. | Approve renderer and later test each target implementation. |
| O-09 / DR-6/7 | BLOCKED: approval | Pure Sort and explicit bindings differ from historical material. | Approve these source-language changes. |
| O-10 / DR-8 | BLOCKED: approval | User-defined types are deferred, not approved as excluded. | Approve deferral. |
| O-11 / DR-9, DI-001 | BLOCKED: approval + parser | O-21 propagation and Return-path rules remain Proposed and unimplemented. v0.2.3 clarifies unresolved-condition branch inclusion but does not execute tests. | Approve function rules and implement/validate parser and type checker. |
| O-12 / DR-10 | BLOCKED: approval + host policy | Text paths and strict Schema are proposed; root/sandbox policy is host-supplied. | Approve path rule and specify host interface. |
| O-13 / DI-018 | OPEN, safely host-deferable | Exact nonzero exit code remains a host convention. | Decide only if an exact host code is required. |
| O-14 / EvaluationError registry | BLOCKED: registry details | Complete error context schemas/order and non-CSV I/O cases remain unspecified; `absent_field` remains outside 1.0 runtime semantics. | Approve a closed code/context registry. |
| O-15 / DI-020 | OPEN, implementation gate | No Natura Parser/Runtime suite has been executed. | Run conformance suite after approvals. |
| O-16 / DI-010/011/019 | SAFE DEFER, subject to DR-1/8 | Grouping, custom types, and modules remain outside the candidate core. | Approve explicit deferral under DR-1/8. |
| O-17 / Missing search | SAFE DEFER, if operation excluded | No global empty/error default is defined. | Define only if search is retained in core. |
| O-18 / Recursion | SAFE DEFER, subject to DR-9 | Recursion remains excluded. | Approve exclusion; retain `unsupported_recursion`. |
| O-19 / Nullable/reference/Break/Continue | SAFE DEFER, subject to DR-1/3 | These remain outside core. | No separate decision unless inclusion is requested. |
| O-20 / DI-008 | RECOMMENDED RESOLUTION; AWAITING DR-3 | Closed-Record absent fields are statically rejected as `unknown_record_field`; dynamic Records are deferred. v0.2.3 does not change this. | User approval under DR-3. |
| O-21 / DR-9 parameter propagation | PROPOSED; BLOCKED on approval/implementation | Entry-reachable constraints, whole-program static checking, deterministic mismatch ordering, and provisional Return joins are specified. An unresolved condition does not infer Boolean or eliminate either branch; all potentially reachable Returns participate, known conflicts use `return_type_mismatch`, and unresolved parameters still report `unresolved_parameter_type`. | Approve under DR-9; implement and test the parser/type checker. |

## Test status

O21-01…O21-13 and REC-01 remain exactly 14 specifications and all are `not_run`. The prior 121 v0.2 semantic tests remain `not_run`. No Number verification was changed or rerun. No Parser, type checker, or Runtime test was executed.

