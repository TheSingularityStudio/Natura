# Issue Traceability Matrix — Patch v0.2

Source ledger remains `experiments/feasibility-v0.1/Design_Issues.md`. Each historical Issue ID appears once below. Status refers to the candidate treatment, not approval.

| ID | Original issue | v0.2 status and disposition | Classification | DR | Rules/tests |
|---|---|---|---|---|---|
| DI-001 | No grammar | **OPEN / implementation gate.** Added a targeted grammar sketch; full normative grammar and parser still pending approval/implementation. | REQUIRED_FOR_CORE | DR-1, DR-9, DR-10 | Revised Syntax; FN/CSV tests |
| DI-002 | Let vs Set | **PROPOSED.** Fixed type on Let; Set same-type rebind only. | REQUIRED_FOR_CORE | DR-2 | Revised Binding; binding tests |
| DI-003 | Numeric typing/rendering | **PROPOSED / candidate closed.** Finite binary64, precise conversion/arithmetic/shortest formatting algorithm and vectors. | REQUIRED_FOR_CORE | DR-5 | Revised Core §10; NUM-01…23 |
| DI-004 | Comparison/Boolean vocabulary and types | **PROPOSED.** Fixed vocabulary/precedence, operand types, ordering/equality and short-circuit semantics; parser work remains under DI-001. | REQUIRED_FOR_CORE | DR-1 | Revised Core §5a; OP-01…05 |
| DI-005 | `where` binding | **PROPOSED.** `it` scoped to predicate; bare field means `it.field`. | REQUIRED_FOR_CORE | DR-1 | Revised Core §7 |
| DI-006 | Sort mutation/output conflict | **PROPOSED.** Pure stable transform; explicit new result binding. | REQUIRED_FOR_CORE | DR-6 | Revised Core §7; SORT cases |
| DI-007 | `the results` anaphora | **PROPOSED.** Not in core; explicit result bindings required. | REQUIRED_FOR_CORE | DR-7 | Revised Core §1/9; CSV tests |
| DI-008 | Null/missing model | **PROPOSED / BLOCKED edge.** Independent Nothing/no nullable is specified; closed Record typing conflicts with making a statically absent field a runtime `absent_field` without a dynamic Record source. See O-20. | REQUIRED_FOR_CORE | DR-3 | Revised Binding §3; Open O-20 |
| DI-009 | Error/permission model | **PROPOSED.** ResultValue distinct from EvaluationError; static effects vs runtime authorization separated. | REQUIRED_FOR_CORE | DR-4 | Revised Result/Permission; RST/PERM tests |
| DI-010 | Group/Aggregate absent | **DEFERRED.** 1.0 rejects; no Agent interpretation. | REQUIRED_FOR_LATER_VERSION | DR-1 | Revised Core §1; unsupported test |
| DI-011 | Inert user type declaration | **DEFERRED.** No custom types in core; original P-010 untouched. | REQUIRED_FOR_LATER_VERSION | DR-8 | Revised Core §1; unsupported test |
| DI-012 | Function definition/call collision | **PROPOSED.** Definition `Define ... from ...:`, call `name(args)`; zero args prohibited. | REQUIRED_FOR_CORE | DR-9 | Revised Syntax §2/4; FN tests |
| DI-013 | Show rendering unspecified | **PROPOSED / candidate closed.** Type-specific byte rules including Text and containers. | REQUIRED_FOR_CORE | DR-5 | Revised Core §10; NUM and output tests |
| DI-014 | CSV schema/I/O undefined | **PROPOSED.** Strict Schema, Text path expression, conversion/errors/output. | REQUIRED_FOR_CORE | DR-10 | Revised CSV; CSV tests |
| DI-015 | Semantic Model insufficient | **OPEN / serialization gate.** Required nodes and properties stated; no approved machine JSON Schema. | REQUIRED_FOR_CORE | DR-1, DR-4, DR-6, DR-10 | Revised Core/Result/Permission; SM assertions |
| DI-016 | Agent protocol cannot prevent invention | **OPEN / protocol gate.** Reports must reject gaps; no formal approved Agent report schema. | REQUIRED_FOR_CORE | DR-1 | Patch Report; needs protocol decision |
| DI-017 | No byte-exact test oracle | **PROPOSED / test gate.** Exact vectors/bytes listed, not executed in Natura. | REQUIRED_FOR_CORE | DR-5, DR-10 | Revised Tests |
| DI-018 | Host result/exit convention | **OPEN / safely host-deferable.** Success 0, error nonzero proposed; exact error exit code remains host contract. | OPTIONAL | DR-4 | Revised Result §6; boundary tests |
| DI-019 | No modules/imports | **DEFERRED.** Unsupported in 1.0; reject explicitly. | REQUIRED_FOR_LATER_VERSION | None required for deferral; preserve DI-019 | Unsupported construct test |
| DI-020 | Samples not conformance suite | **OPEN / test gate.** Keep samples exploratory; new conformance suite only after approval and implementation. | REQUIRED_FOR_CORE | DR-1, DR-5 | Revised Tests; all not_run |

## Count and identifier audit

| Classification | Count | IDs |
|---|---:|---|
| REQUIRED_FOR_CORE | 16 | DI-001…DI-009, DI-012…DI-017, DI-020 |
| REQUIRED_FOR_LATER_VERSION | 3 | DI-010, DI-011, DI-019 |
| OPTIONAL | 1 | DI-018 |
| **Total** | **20** | **DI-001…DI-020** |

The v0.1 matrix's “14 + 3 + 1 = 18” remains recorded as a historical arithmetic error. Its listed core IDs total 16; this patch does not change or renumber issues.

## DR traceability

| DR | Main DI | v0.2 contracts |
|---|---|---|
| DR-1 | DI-001, 004, 005, 015, 016, 020 | Core scope, grammar, SM, Agent report |
| DR-2 | DI-002 | Binding/type |
| DR-3 | DI-008 | Nothing/missing |
| DR-4 | DI-009, 015, 018 | Result/Error, effects, host boundary |
| DR-5 | DI-003, 013, 017 | Number and observable bytes |
| DR-6 | DI-006, 015 | Sort and SM transform |
| DR-7 | DI-007 | Explicit bindings |
| DR-8 | DI-011 | User-defined types deferred |
| DR-9 | DI-012 | Function grammar/call resolution |
| DR-10 | DI-014, 015 | CSV Schema/path and I/O |
