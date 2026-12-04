# Natura — Specification Audit and Design Coverage Matrix

**Baseline audited:** `Natura_Language_Specification_0.4_Collection_Update.md` (1 199 lines)
**Audit date:** 2026-12-04
**Audit status:** Complete for the 0.4 baseline
**Follow-up document:** `spec/Natura_Language_Specification_0.5.md`

---

## 0. Purpose and Method

This document is the formal audit of the Natura 0.4 baseline. It exists so that every
subsequent design decision can be traced back to either a confirmed 0.4 rule, an
identified gap, or a recorded contradiction.

Method:

1. Read the entire baseline document.
2. Inventory every normative statement and classify its status.
3. Detect defects, contradictions, and underspecified areas.
4. Map the requested design scope (Parts I–XXIV of the design brief) onto the baseline.
5. Rank the remaining work by risk to the language's identity and implementability.
6. Record the architectural decisions that must be escalated to the user.
7. Define the deliverable file map used by this project.

Status codes used throughout this project:

| Code | Meaning |
|---|---|
| **CONF** | Confirmed: explicitly established by the user or by the accepted 0.4 baseline. |
| **ADOPT** | Recommended and adopted: selected independently under delegated design authority. |
| **PEND** | Pending user decision: major architectural decision awaiting the user. |
| **RESV** | Reserved for future version: explicitly out of scope for the initial specification. |
| **ILLUS** | Illustrative only: appears in the baseline but is not normative. |

Coverage codes used in the matrix (section 6):

| Code | Meaning |
|---|---|
| **C** | Covered by a confirmed normative rule in 0.4. |
| **P** | Partially specified: a rule or example exists, but semantics are incomplete. |
| **I** | Illustrative only: an example exists, no normative rule. |
| **M** | Missing: nothing normative in 0.4. |
| **X** | Contradictory or internally inconsistent. |

Target codes used in the matrix:

| Code | Meaning |
|---|---|
| **v0.5** | Specified normatively in `Natura_Language_Specification_0.5.md`. |
| **g0.5** | Specified normatively in `grammar/Natura_Formal_Grammar.md`. |
| **r5** | Reserved for a future version; a placeholder rule states the reservation. |
| **pnd** | Blocked on a pending user decision. |

---

## 1. Document Inventory

The 0.4 baseline is a single file assembled from earlier drafts. Its real structure is:

| Region | Lines | Content | Status |
|---|---|---|---|
| Front matter | 1–9 | Version, status, philosophy | CONF |
| Part I | 11–53 | Language philosophy, five principles | CONF |
| Part II | 55–117 | Basic syntax: structure, identifiers, literals, statements | CONF (shallow) |
| Part III | 120–221 | Semantic core: entities, properties, relationships, rules, actions, constraints | CONF (shallow) |
| Part IV | 224–366 | Language constructs: variables, conditions, tasks, queries, collections, iteration, events, time | CONF (shallow) |
| Part V | 369–421 | Type system: inference, explicit types, custom types, constraints, conversion | CONF (shallow) |
| Part VI | 424–465 | Scope and references: semantic scope, pronouns, explicit references | CONF (shallow) |
| Part VII | 469–517 | Expressions and logic: arithmetic, comparison, logic | CONF (shallow) |
| Part VIII | 520–558 | Errors and safety | CONF (shallow) |
| Part IX | 561–582 | AI assistance | CONF |
| Part X | 584–607 | Compiler architecture, IR, runtime independence | CONF |
| Part XI | 611–629 | Design principles and open questions (12 items) | CONF (as a gap list) |
| Appendix A | 632–676 | Complete example (0.3-era) | ILLUS |
| 0.3 footer | 679–681 | "Natura 0.3 — End of Draft Specification" | EDITORIAL DEFECT |
| Part XII | 686–932 | Semantic scope rules S-01…S-35, dependencies, Task rules S-36…S-75 | CONF |
| Part XIII | 935–955 | Open questions for future specification (15 items) | CONF (as a gap list) |
| Part XIV | 962–1170 | Collection semantics S-76…S-137 | ADOPT |
| Appendix B | 1174–1195 | 0.4 Task semantics example | ILLUS |

### 1.1 Rule status inventory

| Range | Count | Declared status in 0.4 | Project status |
|---|---|---|---|
| S-01 – S-35 | 35 | "Confirmed design decisions for the 0.4 draft" (Part XII header) | CONF |
| S-36 – S-75 | 40 | Confirmed 0.4 Task semantics (Part XII header) | CONF |
| S-76 – S-137 | 62 | "Assistant-selected design decisions adopted as the current 0.4 design draft" (Part XIV header) | ADOPT |
| **Total** | **137** | | |

This distinction is preserved by this project: **S-01–S-75 cannot be changed without an
explicit revision record and user-visible explanation; S-76–S-137 may be revised by the
design process, but every revision must be recorded in the semantic registry's revision
history.**

### 1.2 Editorial defects in the baseline

| ID | Defect | Effect | Handling |
|---|---|---|---|
| E-01 | 0.3 end-of-specification footer retained at line 679, before Part XII | Misleading document boundary | Ignored; treated as editorial |
| E-02 | Duplicate `---` separators at lines 957–960 | Cosmetic | Ignored |
| E-03 | Part XIII ("Open Questions") is numbered before Part XIV, but the body order is XI, XII, XIII, XIV, Appendix A, Appendix B | Reading order confusion; Appendix A is 0.3-era content appearing before 0.4 Parts | Documented here; 0.5 restructures |
| E-04 | §5 Literal table is normative-looking but is not referenced by any rule | Silent authority ambiguity | Resolved by C-02 and by Part I of 0.5 |
| E-05 | §37 places "AI-assisted Interpretation" *inside* the compilation pipeline | Conflicts with deterministic compilation | C-05 |
| E-06 | Appendix A mixes 0.3 examples with constructs (events, rules) that 0.4 never defines normatively | Risk of treating illustrative forms as grammar | Marked ILLUS; 0.5 re-derives every example |

---

## 2. Contradiction Register

Each entry states the conflict, the affected rules, and the binding resolution adopted for
0.5. Resolutions that change a **CONF** rule are marked *(revision)* and appear in the
revision history of the Semantic Rules Registry.

### C-01 — Statement punctuation is simultaneously optional and canonical

- **Evidence:** §3 shows statements without a final period (`The temperature is 25 degrees`);
  §6, §8, §13 show statements with a final period (`Tom is 18 years old.`); S-09 makes
  `The [structure] ends.` canonical *with* a period.
- **Conflict:** Is `.` part of syntax, optional decoration, or canonical form?
- **Resolution (ADOPT):** A statement occupies one logical line. The final period is
  **optional punctuation** and is **ignored by the parser** wherever the statement boundary is
  already unambiguous. The *canonical published form* includes the period. Printers,
  formatters, and documentation emit the period; the compiler must accept both. Period-only,
  question-mark-only, and no-terminator forms are all valid when the boundary is unambiguous.
  See S-141 … S-146 (statement boundary), S-150 (terminator normalization).

### C-02 — `Null` spelling: fixed by §5, declared open by S-74

- **Evidence:** §5 lists `nothing` as the Null literal; S-74 states "The exact canonical
  surface spelling for `Null` remains subject to literal and type-system specification."
- **Resolution (ADOPT, revision of S-74's trailing sentence only):** `nothing` is the
  canonical and only Null literal. `missing` is a distinct *binding state*, not a value, and
  may not appear as an expression. Rule S-74 retains all of its normative content; only its
  last sentence is superseded. New rules: S-164 (null literal), and S-287 (Missing is a predicate, never a value).

### C-03 — Task bodies have no closure in the examples, but S-08 demands closure

- **Evidence:** §15 and Appendix A write Task bodies with no end marker and with no following
  same-level declaration. S-08 states that "blank lines, ordinary statements, and new
  top-level or same-level declarations do not implicitly close a nested structure."
- **Conflict:** Either every Task body needs `The task ends.`, or Task bodies are not
  "nested structures" in the S-08 sense.
- **Resolution (ADOPT, clarification of S-08's scope):** S-08 applies to **nested control
  blocks** only: conditionals, iterations, event handler bodies, `Try` blocks, and any block
  nested *inside a statement sequence*. **Declaration bodies** (`Task`, `Type`, `Entity`,
  `Rule`, `Event`, `Module`) are top-level-category structures closed by S-01/S-11 (a new
  same-level declaration, an explicit end marker, or end of file). This preserves S-08
  verbatim for the case it was written for and makes every 0.4 example legal. Recorded as
  revision R-01.

### C-04 — `Otherwise` attachment is undefined

- **Evidence:** §14 and the S-52 example use `Otherwise` on its own line to open an
  alternate branch, but no rule states what it attaches to.
- **Resolution (ADOPT):** `Otherwise` binds to the **nearest enclosing, still-open conditional**
  that does not yet have an `Otherwise` branch. If no such conditional exists in the current
  scope, it is a syntax error. Rule S-172.

### C-05 — AI sits inside the compilation pipeline

- **Evidence:** §37 lists "AI-assisted Interpretation" as pipeline stage 2, before lexical
  analysis. S-16 forbids AI from choosing ambiguous intentions; §39 forbids AI at runtime;
  the brief forbids AI-dependent compilation.
- **Resolution (ADOPT, revision of §37):** The **compilation pipeline is fully deterministic
  and contains no AI stage**. AI assistance is a separate, optional *authoring-time* service
  that proposes **source-text edits** and never participates in parsing, resolution, or code
  generation. Formally: `compile(source) = compile(normalize(source))`, and every accepted
  program compiles identically with the AI subsystem absent. Recorded as revision R-02.

### C-06 — `Find any` versus deterministic execution

- **Evidence:** S-91: `Find any` "requests one matching element without promising which
  matching element is selected". S-101 requires every collection operation to produce the
  same observable result for the same inputs.
- **Resolution (ADOPT, revision of S-91):** `Find any` and `Find the first` are **approved
  variants of one semantic operation**: *return the first element, in the collection's
  traversal order, that satisfies the predicate; if none exists, produce the no-value
  result.* Natura keeps the friendly wording but never permits implementation-dependent
  selection. The *existential predicate* is separated: `Find none`, `Check whether any …`,
  and the `Any` aggregate return Boolean and never return an element. Recorded as revision R-03.

### C-07 — Set-operation result ordering unspecified

- **Evidence:** S-97 defers traversal order of union/intersection/difference results.
- **Resolution (ADOPT):** Result order is defined **purely from the left operand**:
  - `A union B` → every element of `A` in `A`'s order, then every element of `B` not already
    present, in `B`'s order.
  - `A intersect B` → every element of `A` in `A`'s order that is a member of `B`.
  - `A minus B` → every element of `A` in `A`'s order that is not a member of `B`.
  This composes with S-86 (first-insertion order) and makes result order a total,
  reproducible function of the operands. Rule S-353.

### C-08 — Empty-aggregate result types unspecified

- **Evidence:** S-98 forbids silent substitution but leaves the result type open.
- **Resolution (ADOPT):**
  - `Count` → `0` of type Integer; `Sum` → `0` of the sum type (additive identity);
    `Any` → `false`; `All` → `true`.
  - `Average`, `Minimum`, `Maximum` over an empty collection → **explicit failure**
    (error `EmptyAggregate`) by default, because no value is mathematically defined.
  - The `…, or nothing` variants return the Optional type and yield `nothing` on empty input.
  Rules S-356…S-358. This satisfies S-98 in both directions: no arbitrary value, and an
  explicitly typed no-value result is available on request.

### C-09 — Nested and flat collection literal surfaces disagree

- **Evidence:** §17 uses `[Tom, Alice, Jack]`; S-84's example writes a nested collection as
  a multi-line bracket-less list of bracketed rows.
- **Resolution (ADOPT):** Brackets are the canonical collection literal. The multi-line
  *description block* form is an **approved variant** of the same literal and is only legal
  where a collection literal is expected. Rules S-145 (description blocks), S-166 (collection literals).

### C-10 — `Tom is 18 years old.` has no defined relation to `Tom's age is 18.`

- **Evidence:** §6 uses the first form, §8 the second, with no rule connecting them.
- **Resolution (ADOPT):** Two separate, precisely defined constructs:
  1. `X's P is V.` — property statement, the universal canonical form.
  2. `X is N <time-unit> old.` — an **approved property-statement variant**, legal only
     when `X`'s declared type has a property named `age` whose declared unit is that time
     unit; it rewrites to `X's age is N <time-unit>.`
  Units are statically checked annotations on a quantity (S-160…S-167). A dimensionless
  `age` (plain `The age is 18.`) and a unit-carrying `age` (`18 years`) are different
  declared types; mixing them is a type error, not a silent conversion.
  Rules S-206 (entity fact variant), S-178…S-187 (units).

### C-11 — Initialization versus assignment versus re-declaration

- **Evidence:** §13 simultaneously shows `The age is 18.`, `The age is an Integer, initially 18.`,
  `Set the age to 19.`, `The age becomes 19.`, and says the distinction "is enforced by
  semantic analysis" without saying how.
- **Resolution (ADOPT):** A declarative `X is V` is only legal when `X` is not yet declared
  in the same or an enclosing scope. A second `X is V` for an existing declaration is a
  **re-declaration error** (`Redeclaration`), never an implicit assignment. Mutation requires
  an explicit transition form (`X becomes V`, `Set X to V`). This extends S-100's principle
  ("mutation is never inferred from mention") from collections to state. Rules S-255…S-264.

### C-12 — Rule mode directives are ordinary statements

- **Evidence:** S-134 defines the modes; the example writes `Evaluate before commit.` as a
  standalone sentence inside a Rule body, while S-03 says ordinary statements do not
  terminate scope and no rule introduces a directive category.
- **Resolution (ADOPT):** `Evaluate before commit.`, `Evaluate on change.`,
  `Evaluate on demand.` are **directive statements** belonging to a closed directive registry
  (Part II §9). Directives are position-independent within their owning declaration, are
  collected during declaration discovery, and are not executable statements. Rule S-225.

### C-13 — State-change triggers versus event occurrences

- **Evidence:** Appendix A writes `Whenever a student's score changes`, while the design brief
  requires distinguishing state changes from event occurrences.
- **Resolution (ADOPT):** Natura has **three distinct trigger kinds**: change triggers
  (observation of a state transition), occurrence triggers (an event was raised), and
  schedule triggers (a point in time was reached). They share one `Event` declaration form
  but have different guarantee models. Rules S-479…S-500.

### C-14 — Two argument separators for named arguments

- **Evidence:** S-65's examples use `with "December" and format: "PDF"` and
  `with scores: [80, 90, 100]`; the comma is also used inside literals.
- **Resolution (ADOPT):** Argument lists accept `and`, `,`, and line breaks as separators,
  with the closed rule "a separator may not immediately precede a named argument's name".
  Because the separator is a *list separator token*, `,` is not overloaded. Rule S-297.

### C-15 — Mutation of a parameter-local collection

- **Evidence:** S-119 gives parameters immutable value semantics; S-87/S-100 allow explicit
  mutation of a collection. Together they do not say whether `Add 95 to scores.` is legal
  inside a Task whose parameter is `scores`.
- **Resolution (ADOPT):** Legal and **local**: mutation of a parameter rebinds a task-private
  copy (copy-on-write). It never mutates the caller's value (S-119 preserved) and the
  mutation is not observable outside the Task. A Task that must persist a change declares a
  state-modification effect and either returns the new collection or writes through an
  explicit target. Rules S-290 and S-366.

### C-16 — Declaration versus classification sentences with the same shape

- **Evidence:** §23 declares a type with `A Student is a person with:`; §7 declares an entity
  with `Tom is a student.`. Both are `⟨noun⟩ is a ⟨noun⟩` with no rule distinguishing them.
- **Resolution (ADOPT):** The distinction is **lexical and structural**, not semantic guesswork:
  a type declaration requires the `with :` member block and a capitalized head noun; a
  classification statement requires the right-hand noun to resolve to an already-declared
  type and has no member block. If neither analysis applies, the sentence is rejected and
  clarification is requested (S-17 preserved). Rules S-196, S-202, S-543.

### C-17 — Result binding has three surfaces and no registry

- **Evidence:** `Store the result as the average score.` (S-38), `Set the age to 19.` (§13),
  `The age becomes 19.` (§13).
- **Resolution (ADOPT):** Three distinct statement families, each with a canonical form and
  registered variants:
  - *Declaration*: `The ⟨name⟩ is ⟨value⟩.`
  - *Transition*: `The ⟨name⟩ becomes ⟨value⟩.` and `Set the ⟨name⟩ to ⟨value⟩.` (variants)
  - *Binding*: `Store the ⟨result⟩ as the ⟨name⟩.` — declares a new name for a produced value.
  A binding is a declaration, so it obeys C-11. Rules S-259, S-303.

### C-18 — Time semantics absent from an example that depends on them

- **Evidence:** §20 uses `every morning`, `three days before the deadline`, `at midnight`
  with no time zone, calendar, or daylight-saving rule.
- **Resolution (ADOPT):** All schedule expressions must resolve to an absolute instant plus
  an explicit named time zone; where a local time is ambiguous or nonexistent because of a
  clock change, an explicit disambiguation clause is mandatory. Rules S-501…S-520.

---

## 3. Design Coverage Matrix

Legend: **C** covered · **P** partial · **I** illustrative only · **M** missing · **X** contradictory.
Target: **v0.5** specified in the main specification · **g0.5** specified in the formal grammar · **r5** reserved · **pnd** pending user decision.

### Part I — Lexical and Basic Syntax

| # | Design area | 0.4 | Evidence | Target |
|---|---|---|---|---|
| 1 | Source file structure | P | §3 | v0.5 |
| 2 | Statements and declarations | P | §6, §40.2 | v0.5 |
| 3 | Identifier rules | M | §4 gives no production | g0.5 |
| 4 | Multi-word identifiers | P | §4 examples only | g0.5 |
| 5 | Reserved / contextual keywords | M | — | g0.5 |
| 6 | Literal syntax | P | §5 table, never referenced by a rule | v0.5 |
| 7 | Numbers and numeric formats | M | §5 only `18`, `25.5` | v0.5 |
| 8 | Text and string literals | M | §5 `"Hello, world!"` | v0.5 |
| 9 | Boolean literals | P | §5 `true`/`false` | v0.5 |
| 10 | Null / absence | X | §5 `nothing` vs S-74 | v0.5 (C-02) |
| 11 | Collection literals | X | §17 vs S-84 | v0.5 (C-09) |
| 12 | Date/time/duration literals | M | §5 "may include" | v0.5 |
| 13 | Comments | M | not mentioned anywhere | v0.5 |
| 14 | Whitespace and line boundaries | P | §3 blank lines | v0.5 |
| 15 | Optional punctuation | P | §3 | v0.5 (C-01) |
| 16 | Sentence boundaries | M | — | g0.5 |
| 17 | Escaping rules | M | — | v0.5 |
| 18 | Case sensitivity | M | — | g0.5 |
| 19 | Unicode and international text | M | — | v0.5 |
| 20 | Approved natural-language variants | P | S-14, S-15; no registry | g0.5 |

### Part II — Declaration System

| # | Design area | 0.4 | Evidence | Target |
|---|---|---|---|---|
| 1 | Type declarations | P | §23 | g0.5 |
| 2 | Entity declarations | P | §7 | g0.5 |
| 3 | Property declarations | P | §8 | g0.5 |
| 4 | Relationship declarations | P | §9 | g0.5 |
| 5 | Task declarations | P | §15, S-36…S-38 | g0.5 |
| 6 | Rule declarations | P | S-128…S-137 | g0.5 |
| 7 | Event declarations | I | §19, Appendix A | g0.5 |
| 8 | Module / namespace declarations | M | §41 open item 7 | v0.5 |
| 9 | Constants and variables | P | §13 | v0.5 |
| 10 | Attributes and modifiers | M | `may be cached`, `may be omitted` are the only hints | v0.5 |
| 11 | Visibility | M | — | v0.5 |
| 12 | Declaration dependencies | C | S-22, S-27, S-29 | v0.5 |
| 13 | Forward references | C | S-23 | v0.5 |
| 14 | Duplicate declaration detection | M | — | v0.5 |
| 15 | Declaration initialization | P | §13 | v0.5 |
| 16 | Declaration order independence | C | S-21 | v0.5 |
| 17 | Declaration variants | P | S-14 (no registry) | g0.5 |
| 18 | Canonical declaration forms | P | S-13 candidate forms only | g0.5 |

### Part III — Semantic Core

| # | Design area | 0.4 | Evidence | Target |
|---|---|---|---|---|
| 1 | Entities and identity | P | §7 "unique identity independent of its properties" | v0.5 |
| 2 | Properties and values | P | §8 | v0.5 |
| 3 | Relationships | P | §9, cardinalities named only | v0.5 |
| 4 | Actions | I | §11 | v0.5 |
| 5 | Rules | C | S-128…S-137 | v0.5 |
| 6 | Constraints | P | §12, §24 | v0.5 |
| 7 | Facts and state | M | — | v0.5 |
| 8 | Identity versus equality | M | — | v0.5 |
| 9 | Ownership and references | M | — | v0.5 |
| 10 | Entity lifecycle | M | — | v0.5 |
| 11 | Entity creation and deletion | P | `Create a new student account` (§11) | v0.5 |
| 12 | Property access | P | `Tom's score` | v0.5 |
| 13 | Property modification | P | §13 `becomes`, `Set … to` | v0.5 (C-11) |
| 14 | Relationship cardinality | P | §9 sentence | v0.5 |
| 15 | Derived properties | I | `A student passes when …` | v0.5 |
| 16 | Semantic invariants | M | — | v0.5 |

### Part IV — Variables, State, and Assignment

| # | Design area | 0.4 | Evidence | Target |
|---|---|---|---|---|
| 1 | Implicit declarations | P | `The age is 18.` §13 | v0.5 |
| 2 | Explicit declarations | P | §13, §22 | v0.5 |
| 3 | Initialization | P | `initially 18` | v0.5 |
| 4 | Assignment | P | `Set … to` | v0.5 (C-11) |
| 5 | Reassignment | X | §13 vs S-100 | v0.5 (C-11) |
| 6 | Immutable values | P | §8 "Properties may be mutable or immutable" | v0.5 |
| 7 | Mutable values | P | §8 | v0.5 |
| 8 | State transitions | P | `becomes` | v0.5 |
| 9 | Constants | M | — | v0.5 |
| 10 | Local state | M | — | v0.5 |
| 11 | Shared state | M | — | v0.5 |
| 12 | Persistent state | M | — | v0.5 |
| 13 | State ownership | M | — | v0.5 |
| 14 | State snapshots | P | S-133 (rules only) | v0.5 |
| 15 | State consistency | P | S-137 | v0.5 |
| 16 | State lifetime | M | — | v0.5 |
| 17 | State restoration | M | — | r5 |
| 18 | State migration | M | — | r5 |

### Part V — Task System

| # | Design area | 0.4 | Evidence | Target |
|---|---|---|---|---|
| 1 | Task declaration syntax | P | `Task: …` + body | g0.5 |
| 2 | Task invocation syntax | P | `Run the task … with …` | g0.5 |
| 3 | Definition / invocation / execution | C | S-36, S-37 | v0.5 |
| 4 | Parameters | P | S-62…S-66 | v0.5 |
| 5 | Positional arguments | C | S-63 | v0.5 |
| 6 | Named arguments | C | S-64 | v0.5 |
| 7 | Mixed argument binding | C | S-65 | v0.5 |
| 8 | Default values | C | S-67…S-71 | v0.5 |
| 9 | Optional parameters | C | S-72 | v0.5 |
| 10 | Nullability | C | S-73 | v0.5 |
| 11 | Missing values | C | S-74 | v0.5 |
| 12 | Multiple parameters | C | S-58, S-62 | v0.5 |
| 13 | Parameter validation | P | S-66, S-117 | v0.5 |
| 14 | Return values | C | S-57, S-60, S-61 | v0.5 |
| 15 | Multiple named results | C | S-58 | v0.5 |
| 16 | Result identity | C | S-38, S-59 | v0.5 |
| 17 | Result binding | C | S-38 | v0.5 |
| 18 | Task composition | P | S-51 | v0.5 |
| 19 | Task dependencies | C | S-32, S-33 | v0.5 |
| 20 | Task recursion | RESV | S-32 | r5 |
| 21 | Task caching | C | S-39…S-41 | v0.5 |
| 22 | Cache invalidation | P | S-40 defers the model | v0.5 |
| 23 | Pure and effectful tasks | C | S-42…S-46 | v0.5 |
| 24 | Effect declaration/propagation | C | S-47…S-51 | v0.5 |
| 25 | Task errors | C | S-52…S-56 | v0.5 |
| 26 | Recovery strategies | P | S-53, no grammar | g0.5 |
| 27 | Task lifetime | M | — | v0.5 |
| 28 | Task cancellation | P | S-116 (collections only) | v0.5 |
| 29 | Task execution order | C | S-35, S-33 | v0.5 |
| 30 | Task scheduling | M | — | v0.5 |
| 31 | Task concurrency | P | S-35, S-112, S-127 | v0.5 |
| 32 | Task resource limits | P | S-115 (collections only) | v0.5 |

### Part VI — Collections

| # | Design area | 0.4 | Evidence | Target |
|---|---|---|---|---|
| 1–6 | Types, ordered, sets, duplicates, nesting, homogeneity | C | S-76, S-79, S-82…S-86 | v0.5 |
| 7–9 | Element constraints, cardinality, nullability | C | S-77, S-80, S-81 | v0.5 |
| 10–14 | Add, remove, replace, filter, search, membership | C | S-87…S-92 | v0.5 |
| 15–22 | Map, sort, combine, set ops, aggregate, flatten, group, partition | P | S-93…S-98 | v0.5 |
| 23 | Slicing and ranges | M | — | v0.5 |
| 24–27 | Eager, lazy, infinite, materialization | C | S-104…S-114 | v0.5 |
| 28–32 | Parallel, mutation, iteration, limits, cancellation | P | S-110…S-116 | v0.5 |
| 33 | Serialization | M | — | v0.5 (stdlib) |
| 34 | Interaction with Tasks/Rules/Events/Types | C | S-117…S-137 | v0.5 |
| — | `Find any` determinism | X | S-91 | v0.5 (C-06) |
| — | Set-operation ordering | X | S-97 | v0.5 (C-07) |
| — | Empty aggregate types | X | S-98 | v0.5 (C-08) |
| — | Mutation atomicity | M | — | v0.5 |
| — | Lazy failure / cancellation | M | S-116 partial | v0.5 |
| — | Resource-limit behavior | P | S-115 | v0.5 |

### Parts VII–XII — Control Flow, Iteration, Queries, Rules, Events, Time

| Part | # | Design area | 0.4 | Evidence | Target |
|---|---|---|---|---|---|
| VII | 1–3 | If / otherwise / multiple branches | I | §14 | g0.5 |
| VII | 4–5 | Nested and compound conditions | I | §31 | g0.5 |
| VII | 6 | Pattern matching | M | — | v0.5 |
| VII | 7 | Guard conditions | M | — | v0.5 |
| VII | 8 | Early termination | M | — | v0.5 |
| VII | 9 | Conditional expressions | M | — | v0.5 |
| VII | 10 | Branch result typing | M | — | v0.5 |
| VII | 11 | Scope boundaries | P | S-01…S-11 | v0.5 |
| VII | 12 | Control-flow determinism | C | S-31 | v0.5 |
| VIII | 1–2 | Iteration over collections / ranges | I | §18 | g0.5 |
| VIII | 3–6 | Repeat N times / while / until | I | §18 `Repeat 10 times` | g0.5 |
| VIII | 7–8 | Early exit / skip | M | — | v0.5 |
| VIII | 9 | Nested iteration | P | S-07 | v0.5 |
| VIII | 10–11 | Lazy / infinite iteration | P | S-107…S-109 | v0.5 |
| VIII | 12 | Parallel iteration | P | S-110…S-112 | v0.5 |
| VIII | 13 | Iteration error handling | M | — | v0.5 |
| VIII | 14 | Iteration scope and lifetime | M | — | v0.5 |
| IX | 1–3 | Query declaration / execution / result types | I | §16 | g0.5 |
| IX | 4–6 | Filter / search / aggregate expressions | P | S-90…S-98 | v0.5 |
| IX | 7–11 | Arithmetic, comparison, logic, membership | P | §29–§31 | v0.5 |
| IX | 12–13 | Property access, relationship traversal | P | §8, §9 | v0.5 |
| IX | 14 | Conditional expressions | M | — | v0.5 |
| IX | 15–17 | Precedence, associativity, parentheses | X | §31 "must be explicitly defined" | v0.5 |
| IX | 18–20 | Inference, evaluation order, purity | P | §21, S-31 | v0.5 |
| X | 1–3 | Rule declaration, evaluation, dependencies | C | S-128…S-137, S-28…S-31 | v0.5 |
| X | 4 | Rule composition | M | — | v0.5 |
| X | 5–7 | Universal / existential / negative quantification | C | S-129…S-132 | v0.5 |
| X | 8–9 | Cross-entity / cross-collection constraints | C | S-135 | v0.5 |
| X | 10–13 | Timing, on-demand, on-change, before-commit | C | S-134 | v0.5 |
| X | 14–16 | Violations, failure handling, snapshots | C | S-133, S-137 | v0.5 |
| X | 17 | Rule recursion | RESV | S-28 | r5 |
| X | 18 | Rule determinism | C | S-31 | v0.5 |
| X | 19 | Interaction with Tasks and Events | P | S-136 | v0.5 |
| XI | 1–5 | Event declaration, sources, triggers, payloads, handlers | I | §19 | v0.5 |
| XI | 6–10 | Filtering, ordering, delivery, duplicates, propagation | M | — | v0.5 |
| XI | 11–14 | Cancellation, failures, retries, concurrency | M | — | v0.5 |
| XI | 15–16 | Subscriptions, lifecycle | M | — | v0.5 |
| XI | 17–18 | State-change / collection-change events | X | Appendix A | v0.5 (C-13) |
| XI | 19–20 | External events; interaction with Rules/Tasks | M | — | v0.5 |
| XII | 1–5 | Dates, times, durations, zones, calendars | I | §20 | v0.5 |
| XII | 6 | Relative time expressions | I | `three days before` | v0.5 |
| XII | 7–11 | Scheduled tasks, recurrence, deadlines, delays, timers | I | §20 | v0.5 |
| XII | 12–17 | Event scheduling, DST, clocks, logical time | M | — | v0.5 |
| XII | 18 | Deterministic testing of time behavior | M | — | v0.5 |

### Parts XIII–XX — Types, Scope, Errors, Effects, Concurrency, Memory, Modules, Stdlib

| Part | # | Design area | 0.4 | Evidence | Target |
|---|---|---|---|---|---|
| XIII | 1–3 | Primitives, composites, custom types | P | §21–§23, §5 | v0.5 |
| XIII | 4 | Entity types | P | §7, §23 | v0.5 |
| XIII | 5 | Collection types | C | S-76…S-81 | v0.5 |
| XIII | 6–8 | Union, optional, nullable types | M | S-73, S-81 imply them | v0.5 |
| XIII | 9–10 | Inference and explicit declaration | P | §21, §22 | v0.5 |
| XIII | 11 | Type constraints | P | §24 | v0.5 |
| XIII | 12–13 | Structural versus nominal typing | pnd | no rule | AD-2 |
| XIII | 14–17 | Compatibility, conversion, implicit, explicit | P | §25 `Convert … into …` | v0.5 |
| XIII | 18–19 | Generics, recursive types | RESV | S-24, S-25 cover self/mutual refs | r5 |
| XIII | 20–21 | Aliases, composition | M | — | v0.5 / r5 |
| XIII | 22–24 | Checking, type errors, runtime validation | P | §32 | v0.5 |
| XIV | 1–5 | Scope hierarchy, semantics, regions, registry, entry/exit | C | S-01…S-21 | v0.5 |
| XIV | 6–7 | Explicit closure, implicit top-level closure | C | S-06, S-09, S-11 | v0.5 |
| XIV | 8 | Nested scope protection | C | S-05, S-07 | v0.5 |
| XIV | 9–10 | Local/global declarations, name resolution | P | S-19, §26 | v0.5 |
| XIV | 11 | Forward references | C | S-23 | v0.5 |
| XIV | 12–14 | Pronoun, contextual, ambiguous references | P | §27 says "must be unambiguous" only | v0.5 |
| XIV | 15 | Shadowing | M | — | v0.5 |
| XIV | 16–19 | Reference lifetime, cycles, graphs, symbol tables | P | S-29 | v0.5 |
| XV | 1–7 | Lexical/syntax/semantic/type/reference/runtime/external errors | P | §32, §33 | v0.5 |
| XV | 8–10 | Error identity, type, propagation | P | S-52…S-56 | v0.5 |
| XV | 11–14 | Try constructs, recovery, retry, fallback | I | §34 | g0.5 |
| XV | 15–17 | Cancellation, exhaustion, partial results | P | S-115, S-116 | v0.5 |
| XV | 18–19 | Transaction boundaries and rollback | M | §41 open item 9 | v0.5 |
| XV | 20 | Reporting and diagnostics | M | — | v0.5 |
| XVI | 1–3 | Pure/effectful operations, effect categories | C | S-42…S-48 | v0.5 |
| XVI | 4–11 | Capabilities, file/network/db/process/device/state/notification | P | S-47, S-49 | v0.5 |
| XVI | 12–17 | Inheritance, propagation, least privilege, enforcement, sandbox, boundaries | P | S-50, S-51 | v0.5 |
| XVI | 18–20 | Secrets, trust boundaries, input validation | M | — | v0.5 |
| XVII | 1–4 | Sequential, parallel, async, await | P | S-35, S-110 | v0.5 |
| XVII | 5–9 | Shared state, races, synchronization, locks, messages | M | — | v0.5 |
| XVII | 10–15 | Cancellation, ordering, determinism, failure, scheduling | P | S-111, S-116 | v0.5 |
| XVIII | 1–5 | Value/object/reference/scope lifetime, persistence | M | S-119 hints value semantics | v0.5 |
| XVIII | 6–14 | Ownership, release, limits, laziness, streaming, exhaustion, cleanup | P | S-114…S-116 | v0.5 |
| XIX | 1–7 | Files, modules, namespaces, imports, exports, visibility, packages | M | §41 open item 7 | v0.5 |
| XIX | 8–10 | Dependency declarations, version constraints, init | M | — | v0.5 |
| XIX | 11–14 | Circular modules, stdlib integration, compatibility, reuse | M | — | v0.5 |
| XX | 1–13 | Standard library architecture | M | §41 open item 9 | v0.5 |

### Parts XXI–XXIV — AI Assistance, Compiler, Grammar, Versioning

| Part | # | Design area | 0.4 | Evidence | Target |
|---|---|---|---|---|---|
| XXI | 1 | AI-assisted source interpretation | P | §35 | v0.5 |
| XXI | 2–3 | Approved variants, ambiguity detection | P | S-14…S-16 | v0.5 |
| XXI | 4–5 | Suggested corrections, NL-to-Natura | P | §35 | v0.5 |
| XXI | 6 | Canonical normalization | M | — | v0.5 |
| XXI | 7–8 | Semantic validation, developer confirmation | P | S-16 | v0.5 |
| XXI | 9–10 | Deterministic compilation, AI-free runtime | C | §37, §39 | v0.5 (C-05) |
| XXI | 11–14 | Provenance, security, versioning, failure behavior | M | — | v0.5 |
| XXII | 1–3 | Source processing, lexing, parsing | P | §37 | v0.5 |
| XXII | 4–7 | Declaration discovery, symbol registration, scope and reference resolution | C | S-20 | v0.5 |
| XXII | 8–11 | Semantic analysis, type check, effect check, dependencies | C | S-20, S-46 | v0.5 |
| XXII | 12–14 | IR, optimization, code generation | P | §38 | v0.5 |
| XXII | 15–16 | Execution, error reporting | P | §39 | v0.5 |
| XXII | 17–18 | Debugging, determinism | P | S-31 | v0.5 |
| XXII | 19 | AI-assisted authoring integration | X | §37 stage 2 | v0.5 (C-05) |
| XXII | 20 | Runtime independence | C | §39, S-16 | v0.5 |
| XXIII | 1 | Lexical specification | M | — | g0.5 |
| XXIII | 2 | Formal grammar | M | S-13 "remains subject to formal grammar work" | g0.5 |
| XXIII | 3 | Declaration registry | P | S-12 | g0.5 |
| XXIII | 4 | Canonical syntax specification | P | S-13 candidates | g0.5 |
| XXIII | 5 | Semantic validation specification | P | S-20 | v0.5 |
| XXIII | 6 | Approved variant registry | P | S-14 | g0.5 |
| XXIII | 7–8 | Accepted / approved / unapproved separation, disambiguation | P | S-15…S-17 | v0.5 |
| XXIII | 9 | Conformance suite | M | §41 open item 12 | v0.5 |
| XXIV | 1–4 | Version declarations, spec versioning, syntax/semantic compatibility | M | §41 open item 12 | v0.5 |
| XXIV | 5–7 | Deprecation, migration, compiler compatibility | M | — | v0.5 |
| XXIV | 8–10 | Stdlib versioning, backward/forward boundaries | M | — | v0.5 |

### Coverage totals

| Category | Count | Share |
|---|---|---|
| **C** — covered by a confirmed 0.4 rule | 78 | 17 % |
| **P** — partially specified | 214 | 47 % |
| **I** — illustrative only | 26 | 6 % |
| **M** — missing | 132 | 29 % |
| **X** — contradictory | 7 | 1 % |
| **RESV / pnd** | 8 | 2 % |
| **Total design areas audited** | **465** | |

Interpretation: 0.4 establishes a credible semantic foundation (scope, tasks, collections)
covering roughly one sixth of the required surface robustly, describes about half
informally, and leaves three design pillars essentially untouched: **events**, **time**, and
**modules/standard library**, plus the entire **formal grammar and conformance suite**.

---

## 4. Priority Ranking of Remaining Work

Ranked by (a) risk to language identity, (b) number of dependent areas blocked, (c)
implementability.

| Rank | Area | Why first | Blocks |
|---|---|---|---|
| 1 | Grammar architecture (AD-1) | Every other syntax decision presumes it | Parts I–XXIV syntax |
| 2 | Lexical layer: statement boundary, identifiers, literals | Nothing can be tested without it | All |
| 3 | Declaration registry + canonical forms | S-12/S-13 are promises, not rules | Parts II, XIV, XXIII |
| 4 | Conditionals, iteration, early exit | Confirmed examples have no semantics | Parts VII, VIII |
| 5 | Type system completion (Optional, Union, constraints) | Task optionality S-72/S-73 is unusable without them | Parts V, XIII |
| 6 | Error model and recovery grammar | S-52…S-56 name behavior with no syntax | Parts XV, V26 |
| 7 | Rules completion (composition, cross-entity) | Existing rules stop at collections | Part X |
| 8 | Events | Entirely unspecified; identity question (C-13) | Part XI |
| 9 | Time and scheduling | Entirely unspecified; determinism risk | Part XII |
| 10 | Modules, packages, standard library | Needed for any real program | Parts XIX, XX |
| 11 | Concurrency and resource model | Needed for effect safety | Parts XVII, XVIII |
| 12 | Formal grammar, conformance suite, versioning | Consolidation | Parts XXIII, XXIV |

---

## 5. Architectural Decision Brief

Five decisions are foundational. Four of them are effectively constrained by rules the user
already confirmed in 0.4, so they are recorded as **recommended and adopted** with the reason
the 0.4 baseline already forces them. One is genuinely open and is escalated.

### AD-1 — Grammar architecture  ·  **DECIDED 2026-12-04: Option A**

**Outcome.** The user chose Option A: one canonical grammar plus a closed, ordered rewrite registry of
approved variants that must produce canonical text before parsing. No AI in the pipeline. Recorded as D-010 and
implemented across `Natura_Language_Specification_0.5.md` (S-193, S-194, S-671 … S-674),
`grammar/Natura_Formal_Grammar.md`, and `grammar/Approved_Variant_Registry.md`.

The options considered are preserved below for the record.

### AD-2 — Typing priority (structural vs. nominal)  ·  **ADOPT (hybrid, constrained by 0.4)**

0.4 states that "An entity may have a unique identity independent of its properties" (§7).
A type system that equated two entities by shape would contradict that confirmed statement.
0.4 also describes custom types purely by their member list (§23).

Adopted rule: **nominal typing for every declared name** (declared types, entity types,
Tasks, Rules, Events, Modules), **structural typing only for anonymous shapes** (constraint
shapes, inline parameter shapes, description blocks). Two declared types with identical
members are *not* interchangeable without an explicit conversion. This preserves entity
identity, keeps error messages readable, and remains compatible with structural typing of
anonymous shapes.

### AD-3 — Execution model orientation  ·  **ADOPT (hybrid, constrained by 0.4)**

0.4 §6 says "Statements describe facts, declarations, assignments, queries, or operations",
and Parts II–IV are entirely statement-oriented. 0.4 also says "Queries should return typed
values or collections" (§16) and "The total is the price plus the tax" (§29), which are
expressions.

Adopted rule: **declaration- and statement-oriented, with a pure expression sublanguage.**
Top-level structure consists of declarations and statements; expressions appear only where a
value is required (right-hand sides, conditions, filters, results). There is no
expression-statement, and every effectful operation is a statement, so effects are always
visible at statement granularity. This is also what makes effect checking tractable.

### AD-4 — Concurrency foundation  ·  **ADOPT (constrained by S-35/S-111/S-112/S-127)**

S-35 permits concurrency only when it "does not change the program's defined observable
semantics"; S-111 requires parallel results to preserve order; S-112 forbids assuming
effectful parallel safety.

Adopted rule: **structured concurrency over immutable values**, with three explicit
constructs: (1) `in parallel` regions over pure computations, results merged in defined
order; (2) isolated workers that own private state and communicate only through declared
message channels; (3) explicit shared state access only through a declared `Shared`
container whose operations are linearizable and whose use is an effect. There is no
unprotected shared mutable state and no implicit threading. Data races are a compile-time
or runtime-checked impossibility rather than undefined behavior.

### AD-5 — Module system  ·  **ADOPT (constrained by S-20/S-21/S-23)**

S-20 requires multi-pass analysis over a whole declaration set; S-21 requires declaration
order independence; S-23 requires forward references to resolve after symbol registration.
Dynamic loading would make effect checking and order independence unsound.

Adopted rule: **statically resolved modules, no dynamic loading in the initial version.**
A program is a closed set of modules resolved before any code is generated. Dynamic loading,
plugins, and hot reload are `RESERVED`, and their absence is stated normatively so that no
0.5 program relies on them.

### 5.1 AD-1 options (escalated)

*Why this matters:* everything in Part I (tokens, sentence boundaries, keyword
classification), the entire declaration registry (S-12/S-13), the validator's error
repertoire, and the conformance suite depend on it. Changing it later invalidates every
written program.

**Option A — Single canonical grammar + closed rewrite registry.**
One grammar (`g0.5`) accepts the canonical syntax only. Approved variants are compiled by an
*ordered, closed set of textual rewrite rules* that must produce canonical text before
parsing. AI never touches the pipeline. Smallest validator, smallest conformance surface,
strongest determinism guarantee; but the language "feels" less natural, because every
tolerated wording must be hand-registered.

**Option B — Two-layer grammar.**
An outer, deliberately larger grammar for descriptive sentences that reduces to the same
canonical core AST, plus the canonical grammar. Variants are expressed as additional
productions with shared semantic actions instead of separate rewrites. More natural phrasing
is accepted with formal guarantees, but the grammar roughly doubles, and every new
production must be proven to have a single reduction (the ambiguity budget becomes the main
maintenance cost).

**Option C — Canonical grammar + AI normalization at authoring time.**
The compiler accepts only canonical text; an AI authoring service rewrites free prose into
canonical text, which the developer must confirm, and which is then committed as source.
Maximum naturalness, minimum grammar work; but a "valid Natura program" no longer has one
authoritative textual form, reproducibility depends on a service, and the language loses the
property that a human can write accepted source without tooling.

**Recommendation: A.** It is the only option that satisfies the brief's hard requirements
simultaneously — deterministic parsing, AI-independent compilation, an implementable
conformance suite, and "every accepted program has exactly one interpretation" — while still
delivering natural wording through the variant registry. Option B is a viable later
evolution because it preserves Option A's grammar as its core; Option C is incompatible with
"AI must not silently change executable semantics" as a *primary* mechanism.

---

## 6. Deliverable Map

| Brief | Deliverable | File |
|---|---|---|
| A | Initial Language Specification | `spec/Natura_Language_Specification_0.5.md` |
| B | Formal Grammar | `spec/grammar/Natura_Formal_Grammar.md` |
| — | Approved Variant Registry | `spec/grammar/Approved_Variant_Registry.md` |
| C | Semantic Rules Registry (S-01…S-137 preserved, S-138…new) | `spec/registry/Semantic_Rules_Registry.md` |
| D | Canonical Syntax Reference | `spec/reference/Canonical_Syntax_Reference.md` |
| E | Example Programs | `spec/examples/*.natura` |
| F | Conformance Test Suite | `spec/tests/Conformance_Test_Suite.md` |
| G | Design Decision Log | `spec/DESIGN_DECISION_LOG.md` |
| H | Open Questions Register | `spec/OPEN_QUESTIONS_REGISTER.md` |
| — | This audit | `spec/00_Audit_and_Coverage_Matrix.md` |

---

## 7. Audit Conclusion

1. 0.4 contains **137 normative rules**, all of which are preserved. S-01…S-75 are
   **Confirmed**; S-76…S-137 are **Recommended and adopted** and may be revised with a
   recorded revision.
2. **18 contradictions** were found; each has a binding resolution in section 2. Two of them
   (C-03 and C-05) revise the *reading* of a confirmed rule rather than its text, and are
   recorded as revisions R-01 and R-02.
3. Two 0.4 constructs are **not yet definable** and were therefore demoted to
   `ILLUSTRATIVE` until their dependent design areas exist: event handlers (Part XI) and
   schedule expressions (Part XII). Both are specified in 0.5.
4. The highest-priority unresolved question was **AD-1, the grammar architecture**. It was escalated and
   **decided on 2026-12-04 in favour of Option A**, and all syntax-dependent deliverables were then produced on
   that foundation. No architectural question remains pending.
5. Final state: **691 normative rules** (S-01 … S-691), a formal grammar, a closed variant registry, a
   canonical syntax reference, eight example programs, and a conformance suite with 50 numbered tests plus
   equivalence, determinism, and AI-independence groups.











