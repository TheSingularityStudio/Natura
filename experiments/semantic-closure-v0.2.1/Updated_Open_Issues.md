# Open Issues — v0.2.1 Update

This is a full status update of the v0.2 open-issue ledger. A recommendation is not an approval. All source v0.2 records remain unchanged.

| ID | Status | Why still open / v0.2.1 change | Minimal decision or action | Required behavior meanwhile |
|---|---|---|---|---|
| O-01 / DR-1 | BLOCKED: approval | Core boundary remains Proposed. | Approve or alter the stated core inventory? | No claim of Natura 1.0 conformance. |
| O-02 / DI-001 | BLOCKED: normative grammar | Grammar sketch is not a frozen grammar/parser. | Approve grammar direction, then commission exact lexer/EBNF and parser suite? | Reject ambiguous/unrecognized source; no codegen. |
| O-03 / DR-2 | BLOCKED: approval | Fixed-type mutable bindings remain unapproved. | Approve Let/Set semantics? | Do not treat exploratory mutation samples as normative. |
| O-04 / DR-3 | BLOCKED: approval | Nothing/no-nullable proposal remains unapproved. **O-20 recommendation now selects static rejection for absent closed-Record fields; it does not approve DR-3.** | Approve independent Nothing/no-nullable and the O-20 static-field rule? | Reject missing closed-Record fields statically; no dynamic Record inference. |
| O-05 / DR-4 | BLOCKED: approval | Result, ErrorSnapshot, and permission design is consequential. | Approve or revise the Result/effect choices? | No Result-aware code generation. |
| O-06 / DI-015 | BLOCKED: SM schema | Required semantic nodes are described, but no approved serialized schema/validator exists. | Approve a versioned SM schema as a separate task? | Experimental SM is not conformance evidence. |
| O-07 / DI-016 | BLOCKED: Agent protocol | No normative report schema/stop condition or traceability payload is approved. | Approve required unsupported/ambiguity reporting? | Agent must stop and disclose unresolved source; no defaults. |
| O-08 / DR-5, DI-017 | BLOCKED: approval + execution | v0.2.1 independently verifies the 23 vector expectations mathematically; no Natura implementation passed them. | Approve renderer, then execute identical vectors on each target? | Do not claim cross-target byte equivalence. |
| O-09 / DR-6/7 | BLOCKED: approval | Pure Sort and explicit bindings differ from historical in-place/anaphoric material. | Approve these source-language changes? | Historical forms remain exploratory and untouched. |
| O-10 / DR-8 | BLOCKED: approval | User-defined types are deferred, not approved as excluded. | Approve deferral? | Candidate checker rejects `Define a type`. |
| O-11 / DR-9, DI-001 | BLOCKED: approval + parser | Parenthesized calls, arity/recursion rules, and O-21 propagation algorithm remain Proposed and unimplemented. | Approve function boundary and propagation rules; then run parser/type tests? | No Agent inference; unresolved/conflicting parameters are static errors. |
| O-12 / DR-10 | BLOCKED: approval + host policy | Text paths and strict Schema are proposed; root/sandbox policy is host-supplied. | Approve path rule and specify host configuration interface? | Missing root/sandbox is `path_policy_error`; no CWD fallback. |
| O-13 / DI-018 | OPEN, safely host-deferable | Exact nonzero exit code is a host convention. | Is a particular failure code required? | Success is 0; failure is nonzero; do not assert an exact failure code. |
| O-14 / EvaluationError registry | BLOCKED: registry details | Complete context schemas/order and non-CSV I/O cases remain unspecified. v0.2.1 removes `absent_field` from the 1.0 runtime registry; it is reserved for a future dynamic-Record feature. | Approve a closed code/context registry? | Agents may not invent codes/context fields. |
| O-15 / DI-020 | OPEN, implementation gate | No Natura Parser/Runtime suite was executed. | Build/run the suite after approvals? | Keep all v0.2 tests `not_run`. |
| O-16 / DI-010/011/019 | SAFE DEFER, subject to DR-1/8 | Grouping, custom types, and modules can remain outside the core. | Approve explicit deferral as part of DR-1/8? | Reject as unsupported; no Agent lowering/emulation. |
| O-17 / Missing search | SAFE DEFER, if operation excluded | No global empty/error default is justified. | No separate decision if search is excluded; otherwise define its contract. | Reject unspecified search; never default to empty/not_found. |
| O-18 / Recursion | SAFE DEFER, subject to DR-9 | Recursion is not needed for the core. | Approve recursion exclusion? | Reject any call-graph cycle with `unsupported_recursion`. |
| O-19 / Nullable/reference/Break/Continue | SAFE DEFER, subject to DR-1/3 | These add type/control/alias rules. | No separate choice unless inclusion is requested. | Reject unsupported constructs; no nullable or shared-mutation fallback. |
| O-20 / DI-008 absent-field reachability | **RECOMMENDED RESOLUTION; AWAITING DR-3.** Use closed Record types and reject a missing known field statically as `unknown_record_field`. `absent_field` is not a 1.0 EvaluationError; dynamic Records remain future-version space. | User must approve or reject the recommendation under DR-3. | Apply static rejection as the candidate; do not generate or catch runtime `absent_field`. |
| O-21 / DR-9 parameter propagation | **PROPOSED ALGORITHM; BLOCKED on approval/implementation.** Define entry-reachable, whole-AST call-site propagation with a finite monotone fixed point, exact matching, and deterministic unresolved diagnostics. | Approve or revise the O-21 algorithm as part of DR-9; then implement and test the checker. | Until approved, no implementation may infer parameter types by natural-language intent or operations alone. |

## Test status

The 13 O-21 tests and the O-20 regression REC test are specifications only and remain `not_run`. All 121 v0.2 semantic tests remain `not_run`. Independent Number arithmetic checks validate only vector expectations, not Natura conformance.

