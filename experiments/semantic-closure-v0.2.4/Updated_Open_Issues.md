# Open Issues — v0.2.4 Update

This update preserves the existing issue and DR identifiers. DR-3 is a single grouped decision covering Nothing/nullability and O-20 Record field access. Proposals remain unapproved.

| ID | Status | Current issue | Decision or action required |
|---|---|---|---|
| O-01 / DR-1 | BLOCKED: approval | Core boundary remains Proposed. | Approve or alter the stated core inventory. |
| O-02 / DI-001 | BLOCKED: normative grammar | Grammar sketch is not a frozen grammar/parser. | Approve grammar direction, then complete grammar and parser validation. |
| O-03 / DR-2 | BLOCKED: approval | Fixed-type mutable bindings remain unapproved. | Approve Let/Set semantics. |
| O-04 / DR-3 | BLOCKED: approval | Nothing/no-nullable and closed-Record missing-field behavior are both components of the original grouped Null-model DR-3. O-20 recommends static rejection for a known absent field; dynamic Records remain excluded. | Decide the grouped DR-3 candidate as a whole, including the O-20 static-field recommendation. |
| O-05 / DR-4 | BLOCKED: approval | Result, ErrorSnapshot, and permission design remains consequential and unapproved. | Approve or revise those choices. |
| O-06 / DI-015 | BLOCKED: SM schema | No approved serialized Semantic Model schema/validator. | Approve a versioned schema and validator task. |
| O-07 / DI-016 | BLOCKED: Agent protocol | No normative report schema/stop condition or traceability payload. | Approve protocol reporting requirements. |
| O-08 / DR-5, DI-017 | BLOCKED: approval + execution | Number mathematical verification is a vector check only; no Natura implementation passed it. v0.2.4 did not rerun it. | Approve renderer and later test each target implementation. |
| O-09 / DR-6/7 | BLOCKED: approval | Pure Sort and explicit bindings differ from historical material. | Approve these source-language changes. |
| O-10 / DR-8 | BLOCKED: approval | User-defined types are deferred, not approved as excluded. | Approve deferral. |
| O-11 / DR-9, DI-001 | BLOCKED: approval + parser | O-21 propagation and final Return diagnostics remain Proposed and unimplemented. | Approve function rules and implement/validate parser and type checker. |
| O-12 / DR-10 | BLOCKED: approval + host policy | Text paths and strict Schema are proposed; root/sandbox policy is host-supplied. | Approve path rule and specify host interface. |
| O-13 / DI-018 | OPEN, safely host-deferable | Exact nonzero exit code remains a host convention. | Decide only if an exact host code is required. |
| O-14 / EvaluationError registry | BLOCKED: registry details | Complete error context schemas/order and non-CSV I/O cases remain unspecified; `absent_field` remains outside 1.0 runtime semantics. | Approve a closed code/context registry. |
| O-15 / DI-020 | OPEN, implementation gate | No Natura Parser/Runtime suite has been executed. | Run conformance suite after approvals. |
| O-16 / DI-010/011/019 | SAFE DEFER, subject to DR-1/8 | Grouping, custom types, and modules remain outside the candidate core. | Approve explicit deferral under DR-1/8. |
| O-17 / Missing search | SAFE DEFER, if operation excluded | No global empty/error default is defined. | Define only if search is retained in core. |
| O-18 / Recursion | SAFE DEFER, subject to DR-9 | Recursion remains excluded. | Approve exclusion; retain `unsupported_recursion`. |
| O-19 / Nullable/reference/Break/Continue | SAFE DEFER, subject to DR-1/3 | These remain outside core; nullable remains outside under the DR-3 candidate. | No separate decision unless inclusion is requested. |
| O-20 / DI-008 | RECOMMENDED RESOLUTION; AWAITING DR-3 | Static `unknown_record_field` for absent closed-Record fields; dynamic Records are deferred. This is a component of grouped DR-3, not a separate DR. | User approval as part of DR-3. |
| O-21 / DR-9 parameter propagation | PROPOSED; BLOCKED on approval/implementation | Entry-reachable constraints, whole-program static checks, deterministic mismatch order, and final Return diagnostics are specified. Provisional joins are not committed errors; final joins use final reachability. | Approve under DR-9; implement and test the parser/type checker. |

## O-21 final Return diagnostic status

During propagation, unresolved conditions include all potentially reachable branches in provisional joins. Only after fixed point are final condition types/reachability determined and joins recomputed. A still-unresolved condition retains all possible branches; known Boolean values can prune only proven-dead Returns. Emit `return_type_mismatch` or Result payload mismatch only from final joins; retain `unresolved_parameter_type` independently.

## Test status

O21-01…O21-13 and REC-01 remain exactly 14 specifications and all are `not_run`. The prior 121 v0.2 semantic tests remain `not_run`. No Number verification was changed or rerun. No Parser, type checker, or Runtime test was executed.

