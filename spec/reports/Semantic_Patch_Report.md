# Natura 0.5.1 — Semantic Patch Report

**Scope:** implementation of the adjudications in
[`Semantic_Closure_Review.md`](./Semantic_Closure_Review.md), under decisions D-078 … D-083.
**Status:** implemented; **not** accepted. This report is an input to an independent Final Acceptance Audit.
**Out of scope, and not started:** Deterministic Parsing, any parser, any change to the eight statement
categories, the type system, the concurrency model, or the grammar architecture.

---

## 1. Executive Summary

| Item | Before | After |
|---|---|---|
| `Use` | Accepted clause with no consumer (A-1 open) | Removed; S-568 and S-695 withdrawn; no replacement keyword |
| Retry positions | Two (event trigger, `Try` attempt) | One (`Try` attempt only); S-489 withdrawn |
| Attempt retry semantics | Undefined execution model | Defined by S-696 … S-701 |
| Clause set (S-692) | `Expect`, `Retry`, `Use` | `Expect`, `Retry` |
| Clause head classification | Unstated (neither S-156 nor S-157) | S-702: third closed category |
| Registry statuses | No status for a withdrawn draft rule | `Withdrawn` (D-081) |
| Rules | S-01 … S-695 | S-01 … S-702 (3 withdrawn, 7 new) |
| Grammar productions | 175 | 173 |
| Conformance tests (numbered) | 88 | 115 (+27) |
| `tools/check_grammar.ps1` | exit 0 | exit 0, and now rejects a reintroduced `useClause` |

The patch removes two constructs whose semantics could not be completed and completes a third. It adds no
statement category, no type, no effect category, no implicit conversion, and no runtime interpretation.

**Headline caveat.** The removals are classified as defect fixes, not as breaking changes, because neither
`Use` nor handler retry was ever derivable in a released grammar (verified against commits `cc614c7` and
`7fcaae5`). Had 0.5 shipped with those forms, D-078/D-079 would have required a major version under S-682 and
S-685. That conditional is recorded in §9 and §11 rather than glossed over.

---

## 2. Applied Decisions

| Decision | Status | Implemented as |
|---|---|---|
| D-078 — remove `Use` | CONF (user) | S-568, S-695 withdrawn; `useClause` and `attemptBranch` deleted; S-174/S-692 clause set reduced; S-309 illustration and reference §19 rewritten; tests T-130 … T-133 |
| D-079 — withdraw handler retry | CONF (user) | S-489 withdrawn; `retryClause?` removed from `eventDecl`; S-493 amended (R-19); `UnboundedRetry` withdrawn; tests T-134 … T-137 |
| D-080 — keep and complete attempt retry | CONF (user) | S-696 … S-701 added; S-567 and S-694 amended; tests T-140 … T-151 |
| D-081 — `Withdrawn` registry status | ADOPT | Status documented in §0.2, emitted by `tools/build_registry.ps1`, listed in the registry |
| D-082 — clause heads | ADOPT | S-702 added; S-156 and S-157 left untouched |
| D-083 — retry wait | ADOPT (refines the review's default) | S-701: exact `Duration`, `Time` effect (S-509 exception honoured), suspension, no self-advance of a clock |

### 2.1 Where the patch departs from the review, and why

| Review proposal | Patch | Reason |
|---|---|---|
| A wait under a logical clock **advances** that clock | The wait **suspends**; a time source advances the clock | The review's version contradicts S-511 ("advances only when the program advances it"). S-701 keeps S-511 intact and stays testable (a harness advances the clock). |
| `Use` withdrawn, described as "an ordinary `Store` binding" | S-568 states that a failure branch is ordinary statements; it does not name `Store` as a replacement for a keyword | D-078 forbids turning `Use` into an alias of an existing mechanism. The wording describes the branch, not a mapping. |
| Shared retry policy included "no implicit wait" and the wait model | Implemented, plus the explicit S-509 exception | The instruction's default ("a wait needs `Time`") collides with S-509's pinned-clock exception; the patch resolves the collision in S-509's favour and records it here instead of silently overriding a rule. |

---

## 3. Withdrawn Rules

| Rule | Title | Withdrawn by | What its text now says |
|---|---|---|---|
| S-489 | Retry (handler) | D-079 / R-13 | States that 0.5.1 provides no handler retry, names the four rules that made the model unstatable (S-481, S-485, S-488/S-576, S-493), and points to Q-035 and to attempt retry. |
| S-568 | Fallback | D-078 / R-12 | States that 0.5.1 has no fallback clause and no fallback operator; a failure branch is ordinary statements; absent values use optional types (S-400, S-523). |
| S-695 | Fallback value | D-078 / R-12 | States that `Use` is removed, that `useClause` is neither defined nor reachable, and that the only accepted `Use` line is the S-512 clock directive. |

All three keep their identifiers (D-003). None is reused. Nothing else in the language was retracted:
event declarations, triggers, handlers, delivery, ordering, duplicate suppression, and the rest of the `Try`
model are unchanged.

### 3.1 Rules removed *from the language* without a rule number

| Diagnostic | Disposition |
|---|---|
| `UnboundedRetry` | Withdrawn with S-489. `retryClause` requires `intLit`, so no unbounded form ever derived; keeping the code would advertise an unreachable condition. Recorded in R-13 and S-694. |

---

## 4. Attempt Retry Semantics

| Rule | Subject | One-line content |
|---|---|---|
| S-696 | Retry unit | Governs exactly the attached `actionStmt`; each attempt re-executes it, including argument re-evaluation; nothing else re-runs; not block-level repetition (`Repeat`, S-412). |
| S-697 | Counting | `n` = additional attempts, total ≤ `n + 1`; `Retry 0 times` = one attempt; fixed at entry; negative = `NegativeRetry`. |
| S-698 | Outcome | Retries only on an error; success stops immediately; cancellation never retries; `the error of the attempt` = the last attempt's error; earlier errors are not aggregated or observable. |
| S-699 | State and effects | Retry is not a transaction; per-statement atomicity only (S-264, S-362, S-571); a failed attempt's state remains; external effects repeat and are never undone (S-323, S-576). |
| S-700 | Termination | Stops on success, cancellation, or exhausted count; the failure branch runs once and never restarts the sequence; `Stop the attempt.` exits. |
| S-701 | Wait | Between attempts only; exact `Duration`; `CalendarContextRequired` for calendar durations and `TypeMismatch` otherwise; suspends; `Time` effect unless a logical clock is pinned; cancellation-aware; never advances a clock itself. |
| S-702 | Clause heads | `Expect`/`Retry` are a third closed category; misplaced ⇒ `MisplacedClause`; undecodable remainder inside the owner ⇒ `UnclassifiableStatement`. |

### 4.1 Worked consequence of S-699 (why the rule is not vacuous)

```natura
The divisor is 1.

Task: Divide after adjusting

Effects:
    State modification:
        Modify the program state.

Set the divisor to the divisor minus 1.

The result is 10 divided by the divisor.
```

Attempt 1 sets `divisor` to `0` and fails with a division error. Attempt 2 reads `divisor` as `0`, sets it to
`-1`, and produces `-10`. The retry therefore succeeds **because** the failed attempt's state change survived —
exactly what S-699 requires and what a rollback-everything reading would forbid. This program is T-141.

---

## 5. Grammar Changes

| Production | Change | Rule |
|---|---|---|
| `eventDecl` | `retryClause?` removed: `'event' ':' ⟨NAME⟩ NEWLINE trigger ( effectsSection \| statement )* endMarker?` | S-489, R-17 |
| `ifStmt` (attempt alternative) | `attemptBranch` replaced by `statement*` | S-695, R-17 |
| `attemptBranch` | **Removed** (its only content was the optional `useClause`) | S-695, R-12 |
| `useClause` | **Removed** | S-695, R-12 |
| `retryClause` | **Kept**, owner now `tryStmt` only; comment updated | S-567, S-694, S-701 |

Production count: **175 → 173**. The eight S-174 categories are unchanged; every nonterminal is still defined
and reachable (check [1] and [4] below).

Documentation inside the grammar was updated in the same pass: the clause table (two clauses, one owner for
`Retry`), statement notes 6, 7, 9, 10, and 13, the `conditionExpr` comment, expression note 8, a new
`Clause heads (S-702)` row in §6, and the §7 disambiguation rows for `Use the clock …` and for a line beginning
with a clause head.

---

## 6. Registry Changes

`tools/build_registry.ps1` now detects a `*Status: Withdrawn` line immediately after a rule heading, marks the
Part B row with `**(Withdrawn)**`, and emits a dedicated **Withdrawn rules** section plus a summary row in the
range table. The Part A/Part B tables stay three columns, so the diff is 35 insertions / 7 deletions rather than
a rewrite of 565 rows.

| Registry item | Change |
|---|---|
| Range table | `S-138 … S-702`, count `565`, plus `S-489, S-568, S-695 | 3 | Withdrawn (0.5.1)` |
| Status vocabulary | `Withdrawn` added (D-081) |
| Withdrawn rules section | New; generated from the markers, not hand-written |
| Revision history | R-12 … R-19 added; R-09 annotated as amended by R-12/R-15 |
| Rule rows | S-489, S-568, S-695 marked `**(Withdrawn)**`; S-696 … S-702 listed as adopted |

Rule-number integrity, verified mechanically: 565 headings in the 0.5 document, first `S-138`, last `S-702`,
**no gaps, no duplicates, in order**. Every `S-nnn` mention in the specification, grammar, reference, suite,
decision log, and open-questions register resolves to a defined rule (0 unresolved).

---

## 7. Conformance Test Results

**27 tests added** (suite total 115 numbered tests). No test file was deleted; no existing expectation was
weakened.

| Area | Tests | Coverage |
|---|---|---|
| `Use` removal | T-130 … T-133 | `Use` is not a statement; a fallback clause in a branch is rejected; the clock directive still resolves at top level and inside a branch |
| Handler retry withdrawn | T-134 … T-137 | `Retry` after a trigger is `MisplacedClause`; opposite reading still rejected; ordinary event handling and per-commit delivery unchanged |
| Attempt retry | T-140 … T-151 | `Retry 0 times`; `Retry 1 times` succeeding on attempt 2; exhaustion; last-attempt error; only the action repeated; external effect repeated; cancellation not retried; `Time` requirement; accepted wait; non-`Duration` wait; calendar wait; negative count; non-literal count |
| `Try` / failure branch | T-155 … T-161 | `UnhandledAttempt`; both `ResultNotAvailable` directions; `IncompleteErrorHandling`; `CancellationMisuse`; `Expect` inside and outside a `Test:` |
| Previously untested rules now covered | S-309, S-310, S-565, S-566, S-569, S-571, S-649, S-692, S-693, S-694, S-696 … S-702 | Coverage table row `XXV` added; rows `XI` and `XV` extended |

### 7.1 Honest reporting of the test status

These tests are **specified expectations, not executed results**. The repository contains no parser, compiler,
or runtime, so "pass" cannot be claimed. What was actually verified is:

| Verification | Method | Result |
|---|---|---|
| Grammar structural closure | `tools/check_grammar.ps1` | exit 0 (see §8) |
| The check rejects a reintroduced `useClause` | negative run against a modified copy | 2 issues, exit 1 — the check is not vacuous |
| Registry reproducibility | two consecutive runs, SHA-256 compared | identical |
| Rule-number continuity and reference resolution | scripts over the specification | 0 gaps, 0 duplicates, 0 unresolved references |
| No residual `Use` clause in active documents | grep over `spec/**` excluding `reports/` | only the withdrawn S-695 text, the clock directive, and the removal notes |

Every expectation in §7 is therefore a *specification obligation for the implementation to satisfy*, and the
patch report does not present any of them as an executed pass.

---

## 8. S-680 Compliance

S-680 requires four things for a grammar change. For each change:

| Change | (1) Rule identifier | (2) Compatibility classification | (3) Conformance test | (4) Revision entry |
|---|---|---|---|---|
| Remove `useClause` + `attemptBranch` | S-695 (withdrawn), S-568 (withdrawn), S-702 | Patch: defect fix; no released grammar derived the form (S-683, S-684 not engaged) | T-130 … T-133 | R-12, R-17 |
| Remove `retryClause?` from `eventDecl` | S-489 (withdrawn), S-694 | Patch: defect fix; no released grammar derived the form | T-134 … T-137 | R-13, R-14, R-17 |
| Narrow `retryClause` ownership to `tryStmt` | S-694 | Patch: confinement only; the surviving form keeps its meaning | T-135, T-144, T-151 | R-14 |
| Complete attempt retry (no production added) | S-696 … S-701 | Patch: the rule set now defines what S-567 already promised | T-140 … T-151 | R-15 |
| Clause-head classification (no production added) | S-702 | Patch: classification only; S-156 and S-157 unchanged | T-135, T-151, T-161 | R-18 |
| Amend S-493 | S-493 | Patch: removes a promise no production could satisfy | T-137 | R-19 |

`tools/check_grammar.ps1` output (executed):

```
Grammar: spec\grammar\Natura_Formal_Grammar.md
Productions: 173

[1] Undefined nonterminal references: 0
[2] Duplicate production definitions: 0
[3] program defined: True; program reaches EOF: True
[4] Unreachable productions from program: 0
[5] Statement categories reachable from `statement`:
    - declaration  ok
    - transition   ok
    - binding      ok
    - fact         ok
    - queryStmt    ok
    - actionStmt   ok
    - directive    ok
    - controlStmt  ok
[6] Productions with unbalanced parentheses: 0
[7] Body-clause confinement problems: 0
[8] Determinism-claim problems: 0

RESULT: reference graph closed (static check only).
```

The script now enforces the new confinement: `retryClause` must be reachable from `tryStmt` and from nothing
else, and `useClause`/`attemptBranch` must be neither defined nor referenced.

---

## 9. Cross-Document Consistency

| Pair | Check | Result |
|---|---|---|
| Specification ↔ Grammar | every clause, category, and diagnostic named in S-692 … S-702 exists in the grammar; `retryClause` owner matches S-694 | consistent |
| Grammar ↔ Syntax Reference | reference §19 uses the clause form the grammar derives (`Retry …` on the line after `Try to …`); §24 lists `Use`, handler retry, and block-level retry as absent | consistent |
| Registry ↔ Specification | generated from the specification; 565 rules; withdrawn markers match the `*Status:` lines | consistent (reproducible) |
| Examples ↔ current syntax | no `Use` clause and no handler retry remains; example 06 demonstrates attempt retry with a declared `Time` effect | consistent for the two withdrawn constructs; see §11 for pre-existing underivable lines |
| Tests ↔ semantics | every new rule and amendment has at least one test referencing its identifier | consistent |
| Open Questions ↔ decisions | A-1, retry semantics, clause-head classification, and the `Withdrawn` status are moved to "Closed"; Q-035/Q-036/Q-038 remain open | consistent |
| Decision Log ↔ specification | D-078 … D-083 each name the rules and revision entries that implement them | consistent |

Intentionally **not** rewritten: `reports/Grammar_Closure_Report.md` and `reports/Semantic_Closure_Review.md`.
They are snapshots of earlier stages and are cited as history; rewriting them would erase the record the patch
is traceable against. The closure report therefore still describes `useClause` as present — this report and
R-12 supersede it.

---

## 10. Open Questions

### 10.1 Raised or kept open by this patch

| ID | Question | Status |
|---|---|---|
| Q-035 | Handler-retry execution model (snapshot, rebinding, rollback, effect duplication, queue interaction, repeat detection) | Reserved (S-489 withdrawn) |
| Q-036 | Does `Store … as …` re-bind or re-declare? | Deferred. Not raised by retry: a retried unit is an `actionStmt`, and `Store` is a Binding (S-174), so it can never be inside a retried unit. |
| Q-038 | Unit words are plural only, so `1 day` is not a quantity literal | Deferred; pre-existing lexical gap, visible in S-511's and example 06's prose. Fixing it changes the closed unit registry (S-179). |
| Q-039 (new) | When a narrowing failure branch both names an unraisable type and omits a fallthrough, is `ImpossibleErrorTest` (S-565) or `IncompleteErrorHandling` (S-566) reported? | Unspecified. T-158 expects `IncompleteErrorHandling` on the assumption that impossibility is not established; the precedence rule is missing. |
| Q-040 (new) | Is `Store the error of the attempt as ⟨name⟩` a permitted read of the error, or does S-311/S-563 make it a conversion? | Unspecified. The patch reads S-309's "available on failure" as permitting a binding of the error value; no rule calls that a conversion. Used in S-309's illustration, reference §19, example 06, and T-142/T-144. |
| Q-041 (new) | Is a retry count slot a "numeric-literal position" for lexical note 4, so that `-1` lexes as one `intLit`? | Assumed yes (S-161 defines the sign as part of the literal). T-150 depends on it; if the sign does not lex with the literal, the line is `UnclassifiableStatement` instead of `NegativeRetry`. |

### 10.2 Pre-existing gaps not addressed here

U-01 (`modify`), U-04 (error construction), U-06 (unnamed rules), U-09 (pronouns), U-14 (bare imperatives),
U-15, U-17, U-20, U-21, and the effect-phrase shape all remain open. They are out of this patch's scope and are
tracked in `Grammar_Closure_Report.md` §11.10.

---

## 11. Remaining Limitations

1. **No parser, compiler, or runtime exists.** All grammar verification is static and textual. S-673 is **not**
   claimed, and no ambiguity proof is offered.
2. **The suite's expectations are not executed.** See §7.1.
3. **Two pre-existing underivable example lines remain**: `Return an error explaining the problem.` (U-04: no
   error-construction expression exists) in S-309, the reference, examples 05/06/08, and several tests. Fixing
   it needs a new expression form, which this patch is forbidden to add. The lines this patch touched were
   replaced with derivable statements, so the patch added no new instance.
4. **`Advance the test clock by 1 day.`** (example 06) does not derive, because `day` is not a unit word
   (Q-038). Left untouched: correcting it means changing the closed unit registry.
5. **A pre-existing grammar artifact in `tryStmt`**: `'try' 'to' actionStmt retryClause? NEWLINE statement*`
   places a `NEWLINE` after productions that already end with one. Blank lines are insignificant (S-03), so it
   is harmless, but it belongs to the continuation stage. Not changed.
6. **`ResourceExhausted` is unreachable**: S-324/S-325 declare limits but no production expresses a limit, so
   S-570 cannot be tested deterministically. Recorded in the coverage table's blocking note.
7. **Conditional compatibility classification.** The removals are patch-level only because 0.5 never shipped
   with `Use` or handler retry. If an implementation has already published a build that accepts them, S-682 and
   S-685 make removal a major-version change, and that build must be treated as non-conforming.
8. **The registry's `Withdrawn` status is new process vocabulary.** S-686's one-minor-version retention does not
   apply to it; the distinction is documented but has no precedent elsewhere in the project.
9. **Historical reports are stale by design** (§9).

---

## 12. Git Diff Summary

`git status --porcelain`:

```
 M spec/DESIGN_DECISION_LOG.md
 M spec/Natura_Language_Specification_0.5.md
 M spec/OPEN_QUESTIONS_REGISTER.md
 M spec/examples/06_effects_errors_time.natura
 M spec/grammar/Natura_Formal_Grammar.md
 M spec/reference/Canonical_Syntax_Reference.md
 M spec/registry/Semantic_Rules_Registry.md
 M spec/tests/Conformance_Test_Suite.md
 M tools/build_registry.ps1
 M tools/check_grammar.ps1
?? spec/reports/Semantic_Closure_Review.md
?? spec/reports/Semantic_Patch_Report.md
```

`git diff --stat` (tracked files):

```
 spec/DESIGN_DECISION_LOG.md                  |  17 +-
 spec/Natura_Language_Specification_0.5.md    | 159 +++++--
 spec/OPEN_QUESTIONS_REGISTER.md              |  13 +
 spec/examples/06_effects_errors_time.natura  |   8 +-
 spec/grammar/Natura_Formal_Grammar.md        |  65 +--
 spec/reference/Canonical_Syntax_Reference.md |  20 +-
 spec/registry/Semantic_Rules_Registry.md     |  42 +-
 spec/tests/Conformance_Test_Suite.md         | 630 ++++++++++++++++++++++++++-
 tools/build_registry.ps1                     |  57 +-
 tools/check_grammar.ps1                      |  10 +-
 10 files changed, 923 insertions(+), 98 deletions(-)
```

`spec/reports/Semantic_Closure_Review.md` is untracked because it is the previous round's deliverable, produced
outside this patch's diff. `spec/reports/Semantic_Patch_Report.md` (this file) is likewise a new untracked file.
Both are reports, not normative artifacts.

### 12.1 Files, and what changed in each

| File | Change |
|---|---|
| `Natura_Language_Specification_0.5.md` | §0.2 `Withdrawn` status; §0.7 patch summary; version line; S-174 and S-692 clause sets; S-309 illustration; S-489, S-568, S-695 withdrawn; S-493 amended; S-567 and S-694 rewritten; new §95 with S-696 … S-702 |
| `Natura_Formal_Grammar.md` | `eventDecl`, `ifStmt`; `attemptBranch` and `useClause` removed; clause table, notes 6/7/9/10/13, expression note 8, §6 clause-head row, §7 disambiguation rows |
| `Semantic_Rules_Registry.md` | Regenerated: range, status vocabulary, withdrawn section, R-12 … R-19, three markers |
| `Canonical_Syntax_Reference.md` | §19 retry example and prose; §24 absent-forms list |
| `examples/06_effects_errors_time.natura` | `Time` effect added; retry clause added; the failure branch now binds `the error of the attempt` instead of only notifying |
| `Conformance_Test_Suite.md` | Part XXV (27 tests); coverage rows XI, XV, XXV and the blocking note |
| `DESIGN_DECISION_LOG.md` | Stage 6 (D-078 … D-083); verification counters |
| `OPEN_QUESTIONS_REGISTER.md` | Q-035, Q-036, Q-038; section E closing four items |
| `tools/build_registry.ps1` | Withdrawn detection, withdrawn section, R-12 … R-19 |
| `tools/check_grammar.ps1` | Clause owners, removed productions, updated header |

---

## 13. Final Recommendation

The acceptance criteria of this patch are met, and I recommend it for an independent **Final Acceptance Audit**:

- `Use` is fully removed — no production, no clause, no valid example, no open registry reference.
- Handler retry is fully withdrawn — no production position, no example, no test, no diagnostic that implies it.
- Attempt retry has a complete, bounded, deterministic, testable model with an explicit scope.
- Every new or changed rule satisfies S-680's four requirements.
- `Try` / failure-branch has real tests for the first time.
- Grammar, specification, registry, reference, examples, and tests agree; the registry regenerates identically;
  the grammar check passes and rejects a reintroduction.

Two things must **not** be inferred from this report:

1. **No acceptance is declared here.** The patch is implemented, not approved; the audit is independent.
2. **Natura 0.5.1 is not a 1.0 candidate.** The pre-existing gaps of §10.2 — above all U-04 (no
   error-construction expression) and U-14 (bare imperatives in normative examples), both of which still make
   several examples underivable — remain release blockers for a 1.0 release, independently of this patch.

Deterministic Parsing has not been started, and the open items of §10 should be adjudicated before it is.

*End of report. No file outside those listed in §12 was created or modified.*
