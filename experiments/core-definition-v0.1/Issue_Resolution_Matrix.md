# Issue Resolution Matrix — Natura 1.0 Core Definition v0.1

**Status:** PROPOSAL. Preserves all 20 issue IDs from the feasibility experiment. No issue
is merged or discarded. Each row records the original experimental assumption, the exact
ambiguity, the consequences of leaving it unresolved, dependencies, and core membership.

**Classification legend:**
- `REQUIRED_FOR_CORE` — must be resolved before the core is usable.
- `REQUIRED_FOR_LATER_VERSION` — real but not needed for the core samples.
- `OPTIONAL` — cheap to include, no sample depends on it.
- `NOT_JUSTIFIED` — no evidence supports it; do not add.

---

## 1. Blocker Issues (4)

### DI-001 — No grammar exists at all
| Field | Value |
|---|---|
| Severity | Blocker |
| Affected | all samples |
| Original assumption | EA-001-1…EA-010-6 (all constructs assumed by example) |
| Exact ambiguity | No lexical or syntactic grammar; no way to decide if a token sequence is a valid program. |
| Consequence if unresolved | Deterministic interpretation is impossible; two Agents can disagree. |
| Dependencies | none |
| Core membership | REQUIRED_FOR_CORE |
| Proposed resolution | Minimal EBNF in `Minimal_Syntax_Proposal.md` §2, scoped to P-001…P-007 constructs. |
| Status | PROPOSED |

### DI-002 — `Let` vs `Set` semantics unresolved
| Field | Value |
|---|---|
| Severity | Blocker |
| Affected | P-004 |
| Original assumption | EA-004-1 (`Set` mutates an existing binding; `Let` creates one) |
| Exact ambiguity | Whether `Let` is immutable or mutable; whether `Set` rebinds or is sugar. |
| Consequence if unresolved | P-004 and every accumulator/state machine is uninterpretable. |
| Dependencies | DI-001 (needs grammar), DI-015 (needs SM node) |
| Core membership | REQUIRED_FOR_CORE |
| Proposed resolution | Option A: `Let` creates a mutable binding; `Set` reassigns an existing one. `Set` on unbound name and `Let` on duplicate name are compile-time errors. |
| Status | PROPOSED (see Decision_Requests.md DR-2) |

### DI-008 — No null / missing-value model
| Field | Value |
|---|---|
| Severity | Blocker |
| Affected | P-007, P-008 |
| Original assumption | EA-007-1 (`nothing` is the null literal), EA-007-2 (`is nothing` test), EA-007-3 (present-but-null distinct from absent) |
| Exact ambiguity | No literal, type, test, or SM node for `nothing`; absent field vs null vs empty vs error conflated. |
| Consequence if unresolved | P-007 uninterpretable; the four-way distinction the design demands is impossible. |
| Dependencies | DI-001, DI-009 (error model) |
| Core membership | REQUIRED_FOR_CORE |
| Proposed resolution | Single `nothing` literal + `is nothing` test. Absent field access is an error, not `nothing`. Empty collection is a `List` with `count 0`. Missing search result is `ok(empty_list)` or `error(not_found)` (OPEN). |
| Status | PROPOSED (see Decision_Requests.md DR-3) |

### DI-009 — No error model and no permission model
| Field | Value |
|---|---|
| Severity | Blocker |
| Affected | P-006, P-008, P-009 |
| Original assumption | EA-006-4 (Save overwrites), EA-008-1 (network read), EA-009-2 (aggregate) |
| Exact ambiguity | No error type, no propagation rule, no permission-check construct, no SM node. |
| Consequence if unresolved | Every effectful program is unverifiable; the "Execution Environment checks authorization" promise is unenforceable. |
| Dependencies | DI-001, DI-008 |
| Core membership | REQUIRED_FOR_CORE |
| Proposed resolution | `Result<T, E>` with `ok`/`error`, `try` for propagation, `is ok`/`is error` tests. `Require permission <cap>` declares capability; authorization is separate from semantics. |
| Status | PROPOSED (see Decision_Requests.md DR-4) |

---

## 2. Major Issues (11)

### DI-003 — Numeric rendering and typing undefined
| Field | Value |
|---|---|
| Severity | Major |
| Affected | P-001, P-004, P-005 |
| Original assumption | EA-001-2 (mixed arithmetic promotes to float), EA-004-4 (`/` is float division) |
| Exact ambiguity | Integer vs float typing; promotion; how a Number is printed. |
| Consequence if unresolved | Numeric output is unverifiable byte-for-byte (`324` vs `324.0`). |
| Dependencies | DI-001 |
| Core membership | REQUIRED_FOR_CORE |
| Proposed resolution | All `Number`s are IEEE-754 doubles. Rendering trims a trailing `.0`. |
| Status | PROPOSED (see Decision_Requests.md DR-5) |

### DI-004 — Comparison and boolean vocabulary undefined
| Field | Value |
|---|---|
| Severity | Major |
| Affected | P-002, P-003, P-006, P-007, P-009, P-010 |
| Original assumption | EA-002-2 (`is greater than or equal to` = `>=`), EA-010-3 (`and` = conjunction) |
| Exact ambiguity | Operator vocabulary, precedence, `not`/`or` absent. |
| Consequence if unresolved | Every conditional is ambiguous. |
| Dependencies | DI-001 |
| Core membership | REQUIRED_FOR_CORE |
| Proposed resolution | Fixed keyword table + precedence table in `Minimal_Syntax_Proposal.md` §2.5. |
| Status | PROPOSED |

### DI-005 — `where` clause and implicit `current_item`
| Field | Value |
|---|---|
| Severity | Major |
| Affected | P-003, P-006, P-009, P-010 |
| Original assumption | EA-003-1 (field access relative to current element), EA-010-6 (multi-line `where`) |
| Exact ambiguity | Binding rule for the implicit element variable. |
| Consequence if unresolved | Nested filters are ambiguous. |
| Dependencies | DI-001 |
| Core membership | REQUIRED_FOR_CORE |
| Proposed resolution | Implicit `it` scoped to the condition; bare field name is `it.field`. |
| Status | PROPOSED |

### DI-006 — `Sort` statement vs expression, mutation vs rebinding
| Field | Value |
|---|---|
| Severity | Major |
| Affected | P-003, P-006, P-009 |
| Original assumption | EA-003-3 (Sort mutates in place), EA-003-5 (stable) |
| Exact ambiguity | Whether `Sort` mutates the binding or produces a new value; §4.4 contradicts P-003. |
| Consequence if unresolved | Aliasing and SM data-flow edges are undefined. |
| Dependencies | DI-001, DI-015 |
| Core membership | REQUIRED_FOR_CORE |
| Proposed resolution | `Sort` is a statement that sorts in place, stable. Matches P-003. |
| Status | PROPOSED (see Decision_Requests.md DR-6) |

### DI-007 — Anaphoric `the results`
| Field | Value |
|---|---|
| Severity | Major |
| Affected | P-006, P-009 |
| Original assumption | EA-006-3 (`the results` = previous operation output) |
| Exact ambiguity | Binding rule for the implicit result; §4.4 forbids SM context memory. |
| Consequence if unresolved | Either the source allows anaphora (SM must model it) or the samples are invalid. |
| Dependencies | DI-001, DI-015 |
| Core membership | REQUIRED_FOR_CORE |
| Proposed resolution | `the results` binds to the previous producing operation's output, valid until the next producing operation. |
| Status | PROPOSED (see Decision_Requests.md DR-7) |

### DI-010 — No grouping or aggregation construct
| Field | Value |
|---|---|
| Severity | Major |
| Affected | P-009 |
| Original assumption | EA-009-1 (group shape), EA-009-2 (sum aggregate), EA-009-3 (`total amount` identifier) |
| Exact ambiguity | No syntax, no SM node, no output shape. `total amount` is not a valid identifier. |
| Consequence if unresolved | Aggregation — the most common data operation — is unproven. |
| Dependencies | DI-001, DI-015 |
| Core membership | REQUIRED_FOR_LATER_VERSION |
| Proposed resolution | Defer out of the core. Add `Group ... by ...` + `Aggregate ... using sum(...) as ...` as the first extension. |
| Status | DEFERRED |

### DI-011 — Type declarations are inert and undefined
| Field | Value |
|---|---|
| Severity | Major |
| Affected | P-010 |
| Original assumption | EA-010-1 (`Define a type`), EA-010-2 (type never applied) |
| Exact ambiguity | No type-declaration syntax; declared type is never used. |
| Consequence if unresolved | A sample demonstrates a feature that does nothing. |
| Dependencies | DI-001 |
| Core membership | REQUIRED_FOR_LATER_VERSION |
| Proposed resolution | Remove the type block from P-010; design record types later. |
| Status | DEFERRED (see Decision_Requests.md DR-8) |

### DI-012 — Function definition and call syntax collide
| Field | Value |
|---|---|
| Severity | Major |
| Affected | P-005 |
| Original assumption | EA-005-1 (Define from param), EA-005-3 (call from arg) |
| Exact ambiguity | `<name> from <x>` is both definition header and call. |
| Consequence if unresolved | Fragile for humans and parsers; invites mis-parse. |
| Dependencies | DI-001 |
| Core membership | REQUIRED_FOR_CORE |
| Proposed resolution | Keep `from` for Phase 1 (samples unchanged); document `Define` as the disambiguator. Revisit parentheses in a later version. |
| Status | PROPOSED (see Decision_Requests.md DR-9) |

### DI-013 — `Show` rendering is unspecified
| Field | Value |
|---|---|
| Severity | Major |
| Affected | P-001, P-003, P-004, P-005, P-007, P-010 |
| Original assumption | EA-001-3 (Show writes default rendering + newline), EA-003-4 (list rendering), EA-007-4 (Text no decoration) |
| Exact ambiguity | No rendering rule per type; no newline/stream rule. |
| Consequence if unresolved | No test can be byte-exact. |
| Dependencies | DI-003 |
| Core membership | REQUIRED_FOR_CORE |
| Proposed resolution | Canonical rendering per type in `Semantic_Contract_Proposal.md` §8; `Show` writes value + newline to stdout. |
| Status | PROPOSED |

### DI-014 — CSV/data-source handling undefined
| Field | Value |
|---|---|
| Severity | Major |
| Affected | P-006, P-009 |
| Original assumption | EA-006-1 (CSV header row), EA-006-2 (age coerced to Number), EA-006-5 (relative paths) |
| Exact ambiguity | No schema, no coercion rule, no header/quoting/encoding rule. |
| Consequence if unresolved | Silent coercion is exactly the "silent guessing" the design forbids. |
| Dependencies | DI-001, DI-009 |
| Core membership | REQUIRED_FOR_CORE |
| Proposed resolution | Explicit `as { field: Type }` schema in `Read`; no implicit coercion. |
| Status | PROPOSED (see Decision_Requests.md DR-10) |

### DI-015 — Semantic Model cannot express several required meanings
| Field | Value |
|---|---|
| Severity | Major |
| Affected | P-004, P-007, P-008, P-009, P-010 |
| Original assumption | EA-004-1 (loop-carried state), EA-007-3 (optionality), EA-009-1/2 (group/aggregate) |
| Exact ambiguity | No SM node for loop-carried binding, optionality, error channel, permission check, group-by, aggregate, type declaration, in-place sort. |
| Consequence if unresolved | The SM cannot serve as the Agent↔compiler contract. |
| Dependencies | DI-002, DI-008, DI-009, DI-010 |
| Core membership | REQUIRED_FOR_CORE |
| Proposed resolution | Extend SM minimally: loop-carried binding, optional, error, permission. Defer group/aggregate/type nodes. |
| Status | PROPOSED |

### DI-016 — Agent Protocol does not prevent the failures observed here
| Field | Value |
|---|---|
| Severity | Major |
| Affected | all |
| Original assumption | (none — protocol-level) |
| Exact ambiguity | No report format, no stop threshold, no per-feature checklist. |
| Consequence if unresolved | Two Agents can produce different programs from the same source. |
| Dependencies | DI-001 |
| Core membership | REQUIRED_FOR_CORE |
| Proposed resolution | Mandatory Assumptions Register in the Agent output contract; per-feature conformance checklist. |
| Status | PROPOSED |

---

## 3. Minor Issues (5)

### DI-017 — Expected outputs are not oracles
| Field | Value |
|---|---|
| Severity | Minor |
| Affected | P-001, P-003, P-004, P-005, P-006, P-009 |
| Original assumption | (none) |
| Exact ambiguity | Documented expected outputs are illustrative, not byte-exact. |
| Consequence if unresolved | "Tests pass" is unfalsifiable. |
| Dependencies | DI-003, DI-013 |
| Core membership | REQUIRED_FOR_CORE |
| Proposed resolution | Annotate each expected output as `exact` or `illustrative`; provide byte-exact oracles for the core. |
| Status | PROPOSED |

### DI-018 — `Show` vs return value vs exit code
| Field | Value |
|---|---|
| Severity | Minor |
| Affected | all |
| Original assumption | (none) |
| Exact ambiguity | No exit-code or result-value convention. |
| Consequence if unresolved | No embedding or CI use. |
| Dependencies | DI-009 |
| Core membership | OPTIONAL |
| Proposed resolution | Exit 0 on success, non-zero on unhandled error. |
| Status | PROPOSED |

### DI-019 — No module, import, or multi-file story
| Field | Value |
|---|---|
| Severity | Minor (this experiment) / Blocker (Phase 2) |
| Affected | none of the samples |
| Original assumption | (none) |
| Exact ambiguity | No module/import syntax. |
| Consequence if unresolved | Blocks any real multi-file program. |
| Dependencies | none |
| Core membership | REQUIRED_FOR_LATER_VERSION |
| Proposed resolution | Defer explicitly; do not let it creep into the core. |
| Status | DEFERRED |

### DI-020 — Samples are not a conformance suite
| Field | Value |
|---|---|
| Severity | Minor |
| Affected | all |
| Original assumption | (none) |
| Exact ambiguity | Samples were written to explore, not verify. |
| Consequence if unresolved | Treating them as a pass/fail gate is a category error. |
| Dependencies | DI-001…DI-015 |
| Core membership | REQUIRED_FOR_CORE |
| Proposed resolution | Keep as exploratory probes; build a separate conformance suite once the core is specified. |
| Status | PROPOSED |

---

## 4. Summary

| Classification | Count | IDs |
|---|---|---|
| REQUIRED_FOR_CORE | 14 | DI-001…DI-009, DI-012…DI-017, DI-020 |
| REQUIRED_FOR_LATER_VERSION | 3 | DI-010, DI-011, DI-019 |
| OPTIONAL | 1 | DI-018 |
| NOT_JUSTIFIED | 0 | — |

**All 20 issues accounted for. No issue merged or discarded.**

**Dependency graph (blockers first):**

```mermaid
graph TD
    DI001[DI-001 Grammar] --> DI002[DI-002 Let/Set]
    DI001 --> DI003[DI-003 Numeric]
    DI001 --> DI004[DI-004 Comparison]
    DI001 --> DI005[DI-005 where]
    DI001 --> DI006[DI-006 Sort]
    DI001 --> DI007[DI-007 the results]
    DI001 --> DI008[DI-008 Null]
    DI001 --> DI009[DI-009 Error/Permission]
    DI001 --> DI012[DI-012 Call syntax]
    DI001 --> DI013[DI-013 Show]
    DI001 --> DI014[DI-014 CSV]
    DI002 --> DI015[DI-015 SM]
    DI008 --> DI015
    DI009 --> DI015
    DI010[DI-010 Group] --> DI015
    DI003 --> DI017[DI-017 Oracles]
    DI013 --> DI017
    DI009 --> DI018[DI-018 Exit code]
    DI001 --> DI016[DI-016 Agent Protocol]
    DI001 --> DI020[DI-020 Conformance]
```
