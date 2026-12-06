# Natura — Design Decision Log

**Project:** Natura descriptive programming language
**Baseline:** 0.4 (`Natura_Language_Specification_0.4_Collection_Update.md`)
**Current design version:** 0.5 draft

Every significant decision is recorded here with its status. Statuses:

- **CONF** — Confirmed by the user or by the accepted 0.4 baseline.
- **ADOPT** — Recommended and adopted under delegated design authority.
- **PEND** — Pending user decision.
- **RESV** — Reserved for a future version.
- **REV** — Revision of an earlier decision; supersedes the entry named in *Supersedes*.

Decisions are numbered `D-nnn` in creation order and are never renumbered.

---

## Stage 0 — Baseline preservation

| ID | Decision | Status | Rationale | Date |
|---|---|---|---|---|
| D-001 | S-01…S-75 are carried forward unchanged in wording and meaning. | CONF | 0.4 declares them confirmed; the brief requires preserving confirmed rules. | 2026-12-04 |
| D-002 | S-76…S-137 are carried forward as binding semantics but remain revisable, with every change recorded. | CONF | 0.4 declares them assistant-selected adoptions. | 2026-12-04 |
| D-003 | Rule identifiers continue from S-137. No existing identifier is reused. Revised rules keep their number and gain a revision entry. | ADOPT | Explicit project requirement (brief §6). | 2026-12-04 |
| D-004 | The 0.4 document is retained unmodified as the historical baseline; 0.5 is a new document. | ADOPT | Auditability; prevents silent rewriting of history. | 2026-12-04 |

## Stage 1 — Architecture

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-010 | Grammar architecture: **Option A** — one canonical grammar plus a closed, ordered rewrite registry of approved variants that must produce canonical text before parsing. No AI in the pipeline. | CONF (user decision, 2026-12-04) | Chosen over a two-layer grammar (Option B) and AI normalization (Option C) because it uniquely satisfies deterministic parsing, AI-independent compilation, and a finite testable conformance surface. Option B remains a compatible future evolution because it would keep this grammar as its core. |
| D-011 | Nominal typing for named declarations, structural typing only for anonymous shapes. | ADOPT | Forced by §7 entity identity; keeps error messages and conversions explicit. See audit AD-2. |
| D-012 | Declaration- and statement-oriented language with a pure expression sublanguage; no expression statements. | ADOPT | Forced by §6 and Parts II–IV; makes effects visible at statement granularity. See audit AD-3. |
| D-013 | Structured concurrency over immutable values; explicit `in parallel` regions, isolated workers, declared `Shared` containers. | ADOPT | Constrained by S-35, S-111, S-112, S-127. See audit AD-4. |
| D-014 | Statically resolved, closed module set; no dynamic loading in the initial version. | ADOPT | Constrained by S-20, S-21, S-23. See audit AD-5. |
| D-015 | Compilation pipeline is deterministic and contains no AI stage. AI is an authoring-time service proposing source edits. | ADOPT (REV of §37) | §37 contradicted S-16, §39, and the AI-independence requirement. See C-05 / R-02. |
| D-016 | The runtime never consults an AI model; validated IR is self-contained. | CONF | §39, S-16. |
| D-017 | Multi-word identifiers are the norm, not sugar; a name is a sequence of words with no capitalization requirement. | ADOPT | §4; keeps Natura's descriptive character while remaining tokenizable. |
| D-018 | Keywords and unit words are matched case-insensitively; identifiers resolve case-insensitively but keep their declared spelling for diagnostics. | ADOPT | Natural-language feel; avoids the `Student`/`student` trap seen in §7/§23. |
| D-019 | Every accepted program has exactly one canonical text form, produced by the formatter, and one semantic form. | ADOPT | Supports equivalence tests and the canonical-grammar architecture. |

## Stage 2 — Lexical and statement-boundary decisions

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-020 | A statement occupies one logical line. Newline is a terminator whose significance is grammar-determined: termination is preferred whenever a complete statement can be reduced; continuation is taken only when termination is grammatically impossible. | ADOPT | Makes multi-line descriptive sentences legal without ad-hoc continuation keywords. |
| D-021 | The final period is optional punctuation and canonical in published form. `?` marks a query sentence; it is a distinct statement kind, not decoration. | ADOPT | Resolves C-01. |
| D-022 | Continuation is *declared* by the grammar: productions that cannot terminate annotate their continuation requirement, so implementers never guess. | ADOPT | Determinism and implementability. |
| D-023 | Blank lines are never semantically significant. | CONF | §3, S-03, S-08. |
| D-024 | Indentation is never semantically significant, but tooling may report inconsistency between indentation and semantic scope. | CONF | §26, C-03. |
| D-025 | Comments: `#` to end of line; `##` immediately preceding a declaration is a documentation comment and attaches to it. Doc comments are metadata, never executable. | ADOPT | 0.4 had no comment syntax at all (Part I gap 13). |
| D-026 | `nothing` is the unique null literal; `missing` is never an expression. | ADOPT (REV of S-74 sentence) | Resolves C-02. |
| D-027 | Units are closed-registry annotations participating in static checking; a quantity carries its unit at runtime; `Duration` is the time-dimension case. | ADOPT | Resolves C-10 without inventing a measurement system. |
| D-028 | Collection literals are canonical in `[…]` form; the description-block form is an approved variant. | ADOPT | Resolves C-09. |

## Stage 3 — Declaration and state decisions

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-030 | Statement categories are closed and registered: declaration, transition, binding, fact/assertion, query, action, directive, control-flow. A sentence matching none is rejected. | ADOPT | S-17 requires deterministic classification; prevents prose from executing. |
| D-031 | A declarative `X is V` may not re-declare an existing name; mutation requires an explicit transition form. | ADOPT | Resolves C-11; extends S-100 to state. |
| D-032 | Directive statements (`Evaluate before commit.` etc.) are collected at declaration time and are not executable statements. | ADOPT | Resolves C-12. |
| D-033 | `Otherwise` binds to the nearest open conditional lacking an `Otherwise` branch. | ADOPT | Resolves C-04. |
| D-034 | Declaration bodies close by S-01/S-11; only nested control blocks require explicit closure under S-08. | ADOPT (REV R-01) | Resolves C-03 without weakening S-08. |
| D-035 | Parameters are immutable value bindings; mutating one rebinds a task-private copy and is not observable to the caller. | ADOPT | Resolves C-15; preserves S-119. |

## Stage 4 — Collection decisions

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-040 | `Find any` and `Find the first` denote one operation: first match in traversal order. Boolean existential forms are separate operations. | ADOPT (REV of S-91) | Resolves C-06; preserves S-101. |
| D-041 | Set-operation result order derives only from the left operand. | ADOPT | Resolves C-07. |
| D-042 | Empty aggregates: `Count`/`Sum`/`Any`/`All` return identities; `Average`/`Minimum`/`Maximum` fail with `EmptyAggregate` unless the `or nothing` variant is used. | ADOPT | Resolves C-08; satisfies S-98 exactly. |
| D-043 | Collection mutation is atomic per operation and observable only after completion; a failed mutation leaves the collection unchanged. | ADOPT | S-101 requires determinism; atomicity was open. |
| D-044 | A lazy collection that fails during traversal fails the consuming operation; partial output is never presented as a complete result. | ADOPT | Consistent with S-115 and S-116. |

## Stage 5 — 0.5 specification decisions

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-050 | Statement boundary: newline terminates whenever a complete statement can reduce; continuation only when termination is impossible, with continuation declared per production. | ADOPT | S-141 … S-144; the only rule that makes multi-line description deterministic. |
| D-051 | Description blocks are delimited by indentation *relative to their own opening line* and never create scope. | ADOPT | S-145; reconciles "indentation is not semantic" with indented member lists. |
| D-052 | Eight statement categories, closed. Every logical line must reduce to exactly one. | ADOPT | S-174 … S-176; the mechanism that prevents prose from executing. |
| D-053 | Units are a closed registry; a quantity carries its unit; `degrees` alone is an angle; no implicit unit conversion. | ADOPT | S-178 … S-187; removes the last ambiguity in 0.4's literal examples. |
| D-054 | Types declare members with clause order: constraint, `which is`, `, in ⟨unit⟩`, `which may change`. | ADOPT | S-197; single canonical order keeps the formatter and the grammar aligned. |
| D-055 | `Find any` ≡ `Find the first`; Boolean existential forms are separate operations. | ADOPT | S-336, S-337. |
| D-056 | Aggregates: identities for Count/Total/Any/All, explicit failure for Average/Min/Max, `or nothing` for the optional form. | ADOPT | S-356 … S-358. |
| D-057 | Set operations order by the left operand only. | ADOPT | S-353. |
| D-058 | Mutation is atomic per statement and never inferred from mention. | ADOPT | S-361, S-362. |
| D-059 | Positions are one-based; `index` is not a Natura term. | ADOPT | S-370; removes an off-by-one class of ambiguity from prose. |
| D-060 | No truthiness anywhere; every condition is `Boolean`. | ADOPT | S-391. |
| D-061 | `Otherwise, if` chains share one end marker; `Otherwise` binds to the nearest open conditional. | ADOPT | S-387, S-388. |
| D-062 | `Match` must be exhaustive or end in `otherwise`; non-exhaustive matching is a compile error. | ADOPT | S-397. |
| D-063 | Early exit is always named (`Stop the iteration.`, `Stop the ⟨name⟩ loop.`). | ADOPT | S-403, S-416. |
| D-064 | Rules produce a status value, not an exception; violations are data. | ADOPT | S-471, S-472. |
| D-065 | Three trigger kinds only (change, occurrence, schedule); a state change raises no event. | ADOPT | S-480, S-483. |
| D-066 | Change triggers fire once per committed change set, after commit. | ADOPT | S-481, S-493. |
| D-067 | Every local time names a zone; DST ambiguity and nonexistence require an explicit policy. | ADOPT | S-503, S-507. |
| D-068 | Clock reads are statements, not expressions; logical clocks make time testable. | ADOPT | S-509, S-511. |
| D-069 | Nominal compatibility only; four implicit conversions total. | ADOPT | S-529, S-530. |
| D-070 | Optional values never unwrap implicitly. | ADOPT | S-523. |
| D-071 | External input has type `Unvalidated Text` until an explicit `Validate` step. | ADOPT | S-536, S-595. |
| D-072 | Transactions roll back state, never external effects; nested transactions rejected. | ADOPT | S-576, S-577. |
| D-073 | Concurrency: no locks, no `async`/`await`; `Shared` + channels + parallel regions only. | ADOPT | S-600 … S-612. |
| D-074 | Modules are statically resolved and closed; module cycles are errors. | ADOPT | S-630, S-632. |
| D-075 | Formatter is the canonicalizer; the assistant never canonicalizes. | ADOPT | S-655. |
| D-076 | Conformance suite must reference rule identifiers; untested rules block release. | ADOPT | S-675, S-676. |
| D-077 | Reserved-word growth is a major-version change. | ADOPT | S-685. |

## Stage 6 — 0.5.1 semantic patch

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-078 | `Use` is removed from the language. S-568 and S-695 are withdrawn; `useClause` and `attemptBranch` are removed from the grammar. No replacement keyword is introduced and no existing mechanism is renamed. | CONF (user decision) | The clause had no consumer: it created no name, changed no state, and did not make the attempt result available, so an accepted `Use` had no observable effect. `Use` was never derivable in a released grammar, so removal changes no accepted program (S-690, S-683). |
| D-079 | Handler retry is withdrawn from 0.5.1. S-489 is withdrawn; `retryClause` is not reachable from `eventDecl`; the `UnboundedRetry` diagnostic is withdrawn with it. S-493 is amended so that it no longer promises `the firing identity`. Handler retry is recorded as Q-035. | CONF (user decision) | The execution model was unstatable without amending S-481, S-485 and S-493, and S-493's `the firing identity` has no production. A construct whose behaviour is undefined is not accepted (S-690). |
| D-080 | Attempt retry is kept and completed. `n` counts additional attempts (total ≤ `n + 1`); `Retry 0 times` performs one attempt; the governed unit is the single `actionStmt`; the failure branch runs once after the last attempt; `the error of the attempt` is the last attempt's error; retry is not a transaction and never rolls back external effects. | CONF (user decision) | It is the only retry position with a complete surrounding failure model (S-309, S-310) and a unit that introduces no names and observes no event snapshot. |
| D-081 | The registry gains a `Withdrawn` status, distinct from `Deprecated` and `Reserved`. The status is emitted by `tools/build_registry.ps1` and documented in the specification's status table. | ADOPT | A rule withdrawn before release was never a capability, so S-686's retention period does not apply, and `Reserved` would wrongly imply a future implementation. Withdrawn rules keep their identifiers (D-003). |
| D-082 | `Expect` and `Retry` are *clause heads*, a third closed category. They are neither reserved heads (S-156) nor contextual words (S-157); a clause head outside its owner is `MisplacedClause`. | ADOPT | Avoids growing the closed reserved-head list (S-685, a major-version change) while keeping the diagnostic precise; both closed lists remain unchanged. |
| D-083 | A retry wait is an exact `Duration`, requires the `Time` effect (unless a logical clock is pinned, as S-509 provides), suspends, and never advances a clock by itself. A logical clock reaches the deadline only when a time source advances it. | ADOPT (refines the review's default) | The review proposed that a wait advance the logical clock; that would contradict S-511's "advances only when the program advances it". Suspension plus an external time source keeps S-511 intact and remains deterministic for a test that advances the clock explicitly. The `Time`-effect exception mirrors S-509 exactly. |

## Stage 7 — 0.5.1 closure patch

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-084 | `the error of the attempt` is a read-only reference to the error object, and `Store the error of the attempt as the ⟨name⟩.` binds that object. The binding keeps the error's declared type, identity, payload, and raising site; it is neither a conversion (S-311, S-563) nor a copy, and it never makes the attempt successful. | ADOPT (P-02) | The S-309 illustration already used the form, while S-311 and S-563 forbid error-to-value conversion. Naming the reference and the binding as object operations makes the three ideas distinct — reference, ordinary result, explicit conversion — without touching the type system or `Store`'s general scoping (Q-036). |
| D-085 | Error-test feasibility (S-565) is decided before exhaustiveness (S-566). An impossible test handles nothing, so it cannot make a chain exhaustive; the two findings are independent and may both be reported. | ADOPT (P-03) | The two diagnostics could both apply and no order was stated. Making the order semantic rather than a parser preference keeps S-580 (cascade suppression) and S-582 (output order) as the only general rules, so no second priority system exists. |
| D-086 | The count slot of a `Retry` clause is a numeric-literal position: the sign belongs to the literal when it directly precedes a digit, so `Retry -1 times` reaches `NegativeRetry` rather than failing to derive. | ADOPT (P-04) | S-161 defines the sign as part of the literal, but lexical note 4 attached it to operand position, leaving the count slot undecided. Naming the position keeps one numeric-literal grammar instead of adding a second. |
| D-087 | The `waiting` phrase is optional in every statement of the retry policy, and no wait occurs outside the gaps between attempts. | ADOPT (P-05) | S-701 already permitted omission while S-567 and S-694 wrote the phrase as if mandatory. One wording in all three rules removes the inconsistency without a new wait mechanism. |
| D-088 | The explicit `NEWLINE` after the attempted action and its optional `Retry` clause is removed from `tryStmt`, and `check_grammar.ps1` gains a structural check for any production that consumes a line boundary twice. | ADOPT (P-01) | `actionStmt` and `retryClause` each end with `NEWLINE`, so the extra one demanded an empty line — a requirement S-147 makes meaningless. The check keeps the defect from returning. |

## Stage 8 — Verification performed (closure patch)

| Check | Method | Result |
|---|---|---|
| Rule identifier continuity | script over both documents | S-01 … S-706, no gaps, no duplicates |
| Forward references | script over `S-nnn` mentions | every mention ≤ 706 and resolvable |
| Grammar fences | manual review of `Natura_Formal_Grammar.md` | balanced |
| Line-boundary consumption | `tools/check_grammar.ps1` check [9] | no production consumes `NEWLINE` twice; verified non-vacuous against two reintroduced defects |
| Registry regeneration | `tools/build_registry.ps1` | reproduces the checked-in registry; two runs hash identically |
| Examples | reviewed against canonical forms | consistent with the reference |

## Stage 9 — 0.5.1 normative consistency closure

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-089 | `attemptExpr` names only `the attempt`. `the result of the task` and `the error of the task` carry no attempt meaning; they match the general property access `the ⟨NAME⟩ of postfix` and must resolve as such. | ADOPT (P-02) | The production generated four forms while only two had a rule. Narrowing the production removes the unsupported meaning without inventing an error surface or a task-result expression; a task's result is bound with the handle form and its error is reached through a failure branch. |
| D-090 | The grammar gains `nameRef = ⟨article⟩? ⟨NAME⟩` and `genericRef = ⟨article⟩? ⟨NAME⟩`, used in mutation targets, notification recipients, payload names, change-trigger subjects, `has`/`have`, `named`, the clock directive and `advance`. `varDecl` accepts `are`; `keyMember` accepts the member type. | ADOPT (P-05, P-08) | The rules and every example already wrote `the ⟨name⟩` in these positions, and §7 already fixed the reading (a leading `the` is the article, S-155). The productions make the accepted language match the rules instead of widening name matching. `are` is a purely morphological form of the same declaration; the identity key's type was stateable in the reference but not in the grammar. |
| D-091 | Branch-local binding visibility is stated, not merely derivable: one conditional is one control block, a `Store` in a branch is visible from its line to the enclosing control block's end marker, and it is never assumed initialised where its branch did not run. | ADOPT (P-03) | Q-043 recorded that tests could only depend on a derivation. Stating it adds no scope kind, changes no resolution order and changes no accepted program (S-691), and it makes the diagnostic precise: `UninitializedRead`, not `UnresolvedReference`. |
| D-092 | A statement result handle belongs to every statement whose rule defines a result — invocations, queries, and collection actions that produce a new collection — and is bound by the immediately following `Store the result as ⟨name⟩`. | ADOPT (P-08) | S-428 gave queries a result and S-429 required binding it, while S-300 attached the handle to invocations only. Extending S-300 to the statements that already produce results is the smallest unification; it adds no new form. |
| D-093 | The unnamed-rule surface is not part of 0.5.1. S-478 now states that a condition sentence without a `Rule:` header is `UnclassifiableStatement`, and example 05 was rewritten to a named rule. | ADOPT (P-04) | No production ever existed for the sentence, and neither its meaning nor its canonical name was defined. Declining to accept it (S-690) is smaller and safer than inventing a rule-body form; Q-045 records the deferred design. |
| D-094 | `check_grammar.ps1` models optional tokens and optional groups, adds check [10] (every statement form ends exactly one logical line), reports syntax it does not model, and ships with `tools/test_grammar_checker.ps1`. | ADOPT (P-07) | The previous check tokenized groups flatly and ignored optionality, so it could neither be trusted on a new construct nor demonstrate that it still caught the P-01 defect. The regression script proves both directions on temporary copies and never edits the tracked grammar. |

## Stage 10 — 0.5.1 final acceptance repair

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-095 | An example attributes its effects to the declaration that performs them. 01's transitions moved into a task that declares `State modification`; 03's task declares it. Module-level effect attribution is not invented; it stays Q-046. | ADOPT | S-583 binds an effect block to a declaration, so a top-level transition has nowhere to declare it. Moving the statements is smaller than designing a module-level effect system, and the question stays recorded. |
| D-096 | Advancing a declared clock is not a capability. S-511 states that S-585's operation words name no operation for it, so no entry can state it and none is required; a clock read still needs `Time` where S-509 requires it. | ADOPT | The alternative was to add an operation word, which widens a closed registry for a statement that modifies no shared resource and touches only a declared clock (S-510, S-512). |
| D-097 | S-297's separator sentence is corrected to match S-296 and both of its examples: a separator may precede a named parameter but never becomes part of it. | ADOPT | The sentence contradicted the examples it introduced and the binding algorithm of S-298. The correction changes no accepted program. |
| D-098 | A `State modification` entry is written `Write to the program state.` The canonical reference and four examples used `Modify`, which no production accepts. S-585 now states that an operation is always one of its listed words, and the closed list is not widened. | ADOPT | The grammar is normative for syntax (S-672), so the undocumented word is the defect. Correcting the surface keeps the effect registry closed and adds no capability. |
| D-099 | Q-049 is withdrawn as an error in the earlier audit. S-602 already permits a branch write through a declared `Shared` container, and S-603 names `Increase the counter by 1.` on a `Shared` value as one linearizable operation. | ADOPT | The rule text was read too narrowly. Recording the correction is required by S-691: a claim in a report must not contradict the specification. No rule changed and no permission widened. |
| D-100 | A creation produces a result handle. S-300 now names creation (S-245) alongside query and collection action, and states that a transition, fact, deletion, mutation, effect action, directive or control construct has no handle at all. | S-245 already said a creation returns a reference, so the enumeration in S-300 was incomplete. Naming the statements that have no handle removes the room for an implicit 	he result after one of them. No existing program changes meaning. |
## Stage 11 — Verification performed


| Check | Method | Result |
|---|---|---|
| Rule identifier continuity | script over both documents | S-01 … S-707, no gaps, no duplicates |
| Forward references | script over `S-nnn` mentions | every mention ≤ 707 and resolvable |
| Grammar fences | manual review of `Natura_Formal_Grammar.md` | balanced |
| Line-boundary consumption | `tools/check_grammar.ps1` checks [9] and [10] | no production consumes `NEWLINE` twice; every statement form ends exactly one line |
| Checker regression | `tools/test_grammar_checker.ps1` | 7 cases: 4 defects detected, 3 optional-construct controls clean |
| Registry regeneration | `tools/build_registry.ps1` | reproduces the checked-in registry; two runs hash identically |
| Examples | line-by-line audit, `reports/Example_Grammar_Conformance_Audit.md` | 9 examples; 311 attributable lines, all derivable; Q-036, Q-046 and Q-047 no longer bind any line |



## Stage 12 — 0.5.1 deterministic parsing audit

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-101 | Type expressions are layered by precedence: `optional` binds tighter than `or`, `or` is left-associative, `either` is a flat prefix, parentheses override. | ADOPT | The previous `typeExpr = … \| typeExpr 'or' typeExpr` was directly left-recursive, the only left recursion in the grammar, and gave `A or B or C` two derivations. Layering removes it without changing the accepted string set. |
| D-102 | Every FIRST-set overlap between alternatives must be resolved by exactly one rule in the grammar's §7/§7.1, keyed by production; an unlisted overlap is a defect. | ADOPT | Makes the resolution auditable against `tools/analyze_grammar.ps1`, which prints every overlap. Without a keyed table a new production can silently introduce an overlap. |
| D-103 | Continuation is decided at the line boundary (S-142, S-145, S-146); no production carries `⟦CONT⟧`. | ADOPT | The annotation appeared in no production, so S-144 described a mechanism the grammar did not use. Stating the line-level rule removes the gap and matches the behaviour the examples already rely on. |
| D-104 | The variant rewriter is one pass, and V-006 excludes `⟨name⟩` beginning with `the task` so canonical text is not rewritten again. | ADOPT | One pass makes termination trivial; the guard closes an idempotence hole where `Run the task X with …` would become `Run the task the task X with …`. |
| D-105 | `List` is removed from tier-1 `collectionType`; the remaining tier-2 surfaces stay and are recorded as a residual. | ADOPT | `List` competed with `collection` for the same tokens at the same position, so it was both a tier leak and a redundancy. The others are unambiguous at their position and carry no determinism risk; removing them is a tier-boundary decision, not a determinism fix, and is deferred with the residual recorded. |
| D-106 | Q-052 resolution (Option C): a bare `nothing` in any `cmpRhs`-accepting position (`cmpRhs`, `conditionPhrase`, `elementPredicate`, `isStmt`, `queryExpr`) is the Null state test (S-287), not a null literal value; a null literal comparison is written `is equal to nothing` (S-164). In `pattern` position, `nothing` is the explicit null pattern (S-396), not the `literal → nullLit` path. | CONF (user decision, 2026-12-06) | Resolves the `nothing`/`nullLit` ambiguity found by the Phase 2 determinism investigation. A stated rule, not a grammar change; the accepted string set is unchanged. No runtime meaning changes. |

## Stage 13 — Verification performed (deterministic parsing audit)

| Check | Method | Result |
|---|---|---|
| Left recursion | `tools/analyze_grammar.ps1` | 0 cycles (was 1: `typeExpr -> typeExpr`) |
| Unit-production cycles | `tools/analyze_grammar.ps1` | 0 cycles (124 single unit productions, indirection only) |
| FIRST-set overlaps | `tools/analyze_grammar.ps1` | 136 pairs, all keyed to a §7/§7.1 row |
| Continuation annotation | `check_grammar.ps1` check [11] | 0 annotated productions, 0 contradictions |
| Variant registry structure | `tools/check_registry.ps1` | 25 entries, 0 problems; 25 of 25 have equivalence tests |
| Grammar closure | `tools/check_grammar.ps1` | 175 productions, checks [1]–[11] all 0 |
| Rule numbering | script | S-01 … S-711, no gaps, no duplicates |
