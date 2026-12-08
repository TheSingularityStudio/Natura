# Core Definition Proposal — Natura 1.0 Core Definition v0.1

**Status:** PROPOSAL. The recommended minimal normative core, derived from the feasibility
experiment. **Not normative.** Nothing here is frozen. Every rule is a recommendation that
requires user approval before it becomes a Natura rule.

**Scope:** The smallest coherent design that supports deterministic Natura programs. It is
deliberately limited to the constructs exercised by P-001…P-007. Features used only by
deferred samples (P-008 API, P-009 grouping, P-010 types) are excluded.

---

## 1. What the Core Is

The core is the set of rules that make the six executed samples (P-001…P-007) valid and
deterministic **without inventing semantics**. It is not a complete programming language.

### 1.1 Included

| Area | Constructs |
|---|---|
| Values | `Number` (IEEE-754 double), `Text`, `Boolean`, `Nothing`, `List<T>`, `Record`, `Result<T,E>` |
| Binding | `Let`, `Set` |
| Control | `If`/`Otherwise`, `For each ... in` |
| Functions | `Define ... from`, `Return` |
| Data | list/record literals, field access, `where`, `Sort`, `count of` |
| I/O | `Read` (CSV), `Save` (CSV), `Show` |
| Null | `nothing`, `is nothing` |
| Errors | `Result`, `try`, `is ok`, `is error` |
| Permissions | `Require permission` |

### 1.2 Excluded (deferred)

| Feature | Reason |
|---|---|
| Grouping/aggregation | DI-010 — no SM node, no syntax |
| User-defined types | DI-011 — inert in P-010 |
| API/network | DI-009 — no error/permission model yet |
| Modules/imports | DI-019 |
| Concurrency, macros, generics, inheritance, self-modifying code | §4.8 of design materials |

---

## 2. Core Rules

### 2.1 Values and Types

1. **R1 — Number.** All `Number`s are IEEE-754 double precision. There is no separate
   integer type. `120`, `0.9`, `87.2` are all `Number`.
2. **R2 — Text.** A `Text` is a Unicode string, written with double quotes: `"Adult"`.
3. **R3 — Boolean.** `true` and `false` are the only `Boolean` values.
4. **R4 — Nothing.** `nothing` is the only value of type `Nothing`.
5. **R5 — List.** `[1, 2, 3]` is a `List<Number>`. Elements are homogeneous.
6. **R6 — Record.** `{ name: "A", age: 22 }` is a `Record`. Field access is `r.field`.
7. **R7 — Result.** `Result<T, E>` has two constructors: `ok(value)` and `error(e)`.

### 2.2 Binding and State

8. **R8 — Let.** `Let <name> be <expr>` creates a mutable binding in the current scope.
9. **R9 — Set.** `Set <name> to <expr>` reassigns an existing binding in the current scope.
10. **R10 — No implicit declaration.** `Set` on an unbound name is a compile-time error.
11. **R11 — No duplicate binding.** `Let` on a name already bound in the same scope is a
    compile-time error. Shadowing in a nested scope is allowed.
12. **R12 — Scope.** A binding is visible from its declaration to the end of the enclosing
    block. Loop body, function body, and `If`/`Otherwise` blocks introduce new scopes.
13. **R13 — Loop-carried state.** A binding declared before a loop and reassigned inside the
    loop body is loop-carried state; its value after the loop is its value after the last
    iteration.

### 2.3 Control Flow

14. **R14 — Conditional.** `If <cond>:` runs the `then` block if `<cond>` is `true`, else the
    `Otherwise` block if present. `<cond>` must be `Boolean`.
15. **R15 — Loop.** `For each <var> in <list>:` iterates in order. `<var>` is scoped to the
    loop body. An empty list runs the body zero times.

### 2.4 Functions

16. **R16 — Definition.** `Define <name> from <params>:` defines a function. `<params>` is a
    comma-separated list of identifiers.
17. **R17 — Call.** `<name> from <args>` calls the function. `Define` is the disambiguator
    (a `Define` header is always followed by `:`).
18. **R18 — Return.** `Return <expr>` returns `<expr>`. A function reaching the end of its
    body without `Return` returns `nothing`.

### 2.5 Data Operations

19. **R19 — Filter.** `<list> where <cond>` produces a new `List` of elements for which
    `<cond>` is `true`, in original order. The source list is unchanged.
20. **R20 — Implicit element.** In a `where` condition, the implicit variable `it` is bound
    to the current element. A bare field name `age` is shorthand for `it.age`.
21. **R21 — Sort.** `Sort <name> by <field> in <order>` sorts the binding `<name>` in place.
    Sort is stable. `<field>` is evaluated per element with `it` bound.
22. **R22 — Count.** `count of <list>` returns the number of elements as a `Number`.

### 2.6 Null and Missing

23. **R23 — Null test.** `x is nothing` is `true` iff `x` is `nothing`.
24. **R24 — Present-but-null.** A record field explicitly set to `nothing` is present-but-
    null, distinct from an absent field.
25. **R25 — Absent field.** Accessing a field not present in a record is an error
    (`error(absent_field)`), not `nothing`.
26. **R26 — Empty collection.** An empty `List` is a valid value; `count of []` is `0`. It is
    distinct from `nothing` and from an error.

### 2.7 Errors and Permissions

27. **R27 — Result.** Every operation that can fail produces a `Result<T, E>`.
28. **R28 — Try.** `try <expr>` unwraps a `Result` to its value on `ok`, or propagates the
    error to the nearest enclosing `try`/function/program boundary on `error`.
29. **R29 — Result tests.** `x is ok` and `x is error` test a `Result` without unwrapping.
30. **R30 — Permission declaration.** `Require permission <cap>` declares that the program
    needs a capability (`file_read`, `file_write`, `stdout_write`).
31. **R31 — Authorization separation.** The program declares what it needs; the Execution
    Environment decides whether to grant it. A denied capability fails with
    `error(permission_denied)` before the effect runs. Semantics and authorization are
    separate.

### 2.8 Rendering

32. **R32 — Show.** `Show <expr>` renders the value and writes it to stdout followed by a
    newline.
33. **R33 — Number rendering.** A `Number` is rendered as its shortest round-trip decimal
    with a trailing `.0` trimmed. `324.0` → `324`, `87.2` → `87.2`.
34. **R34 — Other rendering.** `Text` renders as itself (no quotes); `Boolean` as
    `true`/`false`; `Nothing` as `nothing`; `List` as `[a, b, c]`; `Record` as
    `{ f: v, ... }`; `Result` as `ok(v)`/`error(e)`.

### 2.9 Determinism

35. **R35 — Determinism.** Same source + same inputs + same external conditions ⇒ same
    observable behavior. Non-deterministic sources must be declared explicitly.
36. **R36 — No silent guessing.** Any ambiguity is a compile-time error, not a default.

---

## 3. The Four Blocker Areas

### 3.1 Minimal Syntax (DI-001)

A minimal EBNF is in `Minimal_Syntax_Proposal.md` §2. It covers exactly the constructs in
§1.1. Required vs optional vs unsupported vs unresolved is classified there.

### 3.2 Variable and State Model (DI-002)

`Let` creates a mutable binding; `Set` reassigns it. Mutability is the default (Option A).
This is the smallest change that makes P-004 valid. See `Decision_Requests.md` DR-2.

### 3.3 Type and Null Model (DI-008)

Five distinct concepts, never collapsed:

| Concept | Representation |
|---|---|
| A value that is nothing | `nothing` (type `Nothing`) |
| An absent record field | `error(absent_field)` on access |
| An empty collection | `List` with `count 0` |
| A missing search result | `ok(empty_list)` or `error(not_found)` (OPEN) |
| An execution error | `error(e)` (type `Result<T,E>`) |

### 3.4 Error and Capability Model (DI-009)

`Result<T, E>` with `try` propagation. `Require permission` declares capabilities; the
Execution Environment grants or denies them. Program semantics are separate from runtime
authorization. See `Decision_Requests.md` DR-4.

---

## 4. Major and Minor Issue Classification

Full matrix in `Issue_Resolution_Matrix.md`. Summary:

| Classification | Count | IDs |
|---|---|---|
| REQUIRED_FOR_CORE | 14 | DI-001…DI-009, DI-012…DI-017, DI-020 |
| REQUIRED_FOR_LATER_VERSION | 3 | DI-010, DI-011, DI-019 |
| OPTIONAL | 1 | DI-018 |
| NOT_JUSTIFIED | 0 | — |

**Reasons for the three deferred:**
- **DI-010 (grouping):** no SM node, no syntax, `total amount` is not an identifier. Adding
  it would require inventing a group representation.
- **DI-011 (types):** the P-010 type block is inert. Including it would teach the wrong
  lesson.
- **DI-019 (modules):** not exercised by any sample; blocks Phase 2, not Phase 1.

---

## 5. Determinism Guarantees

Every rule in §2 has:
1. A precise definition (the rule text).
2. At least one valid example (in `Minimal_Syntax_Proposal.md` §6).
3. At least one invalid or ambiguous example where relevant (same section).
4. A predictable semantic interpretation (in `Semantic_Contract_Proposal.md`).
5. A corresponding test case (in `Core_Test_Requirements.md`).

Rules that cannot be justified by current evidence are marked **OPEN**:
- Missing search result → `ok(empty_list)` vs `error(not_found)` (R26, §3.3).
- `Sort` as statement vs expression (R21) — recommended statement, needs approval.
- `Show` on `List<Record>` compact vs pretty-printed (R34) — recommended compact.
- Function parameter pass-by-value vs by-reference — not exercised by any sample.

---

## 6. What This Does Not Do

- Does **not** modify the ten original samples.
- Does **not** modify the completed feasibility experiment.
- Does **not** silently change existing design decisions.
- Does **not** introduce advanced features (concurrency, macros, generics, inheritance).
- Does **not** treat experimental assumptions as normative rules.
- Does **not** write hundreds of rules. The core is 36 rules.
- Preserves the four-layer Natura architecture.

---

## 7. Next Steps

1. **User reviews the 10 decision requests** in `Decision_Requests.md`. All require approval.
2. **On approval**, the core rules become the normative baseline for Phase 1.
3. **Build a conformance suite** from `Core_Test_Requirements.md` (43 tests) — the current
   ten samples remain exploratory probes (DI-020).
4. **Re-run the feasibility experiment** against the core. Success criterion: zero
   `EXPERIMENTAL_ASSUMPTION`s for core samples, byte-exact outputs.
5. **Only then** consider extensions (grouping, types, API) driven by real programs.

---

## 8. Honest Assessment

The core above is the **smallest coherent design** that can support deterministic Natura
programs. It is not a complete language — it is a foundation. Its 36 rules are the minimum
needed to make the six executed samples valid without invention.

The experiment's key finding stands: **Natura needs fewer invented features and more written
rules.** This proposal writes down the rules the samples already assume. It does not add
anything new.

**Nothing here is normative.** All rules are recommendations. All decisions require user
approval. No sample, experiment artifact, or approved decision was modified.
