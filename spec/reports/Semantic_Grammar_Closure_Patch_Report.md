# Natura 0.5.1 — Semantic and Grammar Closure Patch Report

**Baseline:** `spec/Natura_Language_Specification_0.5.md` at 0.5.1 (semantic patch), as committed in `a21c1ed`
**Round:** Natura 0.5.1 — Semantic and Grammar Closure Patch (P-01 … P-05)
**Scope:** repair five closure defects found by cross-review; no new language design, no parser, no runtime
**Status of this document:** implementation report. It describes what was changed and what was verified. It does
not declare the release accepted.

---

## 1. Executive summary

Five defects were repaired. All five were inconsistencies inside the 0.5.1 specification set, not new
capabilities:

| Fix | Defect | Result |
|---|---|---|
| P-01 | `tryStmt` required a second line terminator, so a `Try` body had to be preceded by an empty line | One production changed; the line boundary is consumed once. |
| P-02 | S-309, S-311 and S-563 disagreed about binding `the error of the attempt` | S-703 and S-704 define the error object reference and its binding; both are neither conversions nor results. |
| P-03 | `ImpossibleErrorTest` and `IncompleteErrorHandling` had no order and could both apply | S-705 fixes feasibility before exhaustiveness, so the handled set is defined and both findings are reportable. |
| P-04 | The retry count slot was not a named numeric-literal position, so `-1` could fail to derive | S-706 names the position; one numeric-literal grammar is kept. |
| P-05 | S-567 and S-694 wrote `waiting` as if mandatory while S-701 allowed omission | The three rules now state one policy in one wording. |

Totals: **4 new rules** (S-703 … S-706), **9 amended rules**, **5 revision entries** (R-20 … R-24), **5 design
decisions** (D-084 … D-088), **24 new conformance tests** (T-162 … T-185), **4 corrected tests**, **0 rules
withdrawn in this round**. The withdrawn set is unchanged: S-489, S-568, S-695.

Every mechanical check that can run without a compiler was executed and passes. No parser, compiler or runtime
exists, so **no conformance test was executed**; §7 separates what ran from what did not.

**Verdict:** the patch set is internally consistent and ready for an independent Final Acceptance Audit. It is
not itself an acceptance, and the open questions in §9 remain open.

---

## 2. P-01 … P-05 — files and lines

Line numbers are the state after this round.

### P-01 — `tryStmt` consumed the line boundary twice

| File | Line | Change |
|---|---|---|
| `spec/grammar/Natura_Formal_Grammar.md` | 364 | `tryStmt = 'try' 'to' actionStmt retryClause? statement* endMarker` — the explicit `NEWLINE` is removed. |
| `spec/grammar/Natura_Formal_Grammar.md` | 465 | Statement note 9 now states that `tryStmt` takes the terminators of `actionStmt` and `retryClause` as they are (S-147). |
| `tools/check_grammar.ps1` | 288-357 | New check [9]: no production consumes `NEWLINE` twice; reachability of "necessarily ends in `NEWLINE`" is computed to a fixpoint over the production graph. |
| `spec/tests/Conformance_Test_Suite.md` | 1541-1671 | T-162 … T-167: no-Retry, with-Retry, several body statements, immediate first body statement, blank-line equivalence, no blank line at all, and end-marker attribution. |

Why the form is correct: every alternative of `actionStmt` and `retryClause` ends with `NEWLINE`, and `statement*`
starts at the next logical line. Requiring one more `NEWLINE` demanded an empty line, which S-147 makes
insignificant. `check_grammar.ps1` computes `endsWithNewline` recursively; the pre-change grammar reports
`tryStmt consumes NEWLINE twice (after retryClause)` and, with the clause removed, `… (after actionStmt)`.

### P-02 — error object reference and binding

| File | Line | Change |
|---|---|---|
| `spec/Natura_Language_Specification_0.5.md` | 3197 | New **S-703 — Error reference**: object, not a copy; available only in a failure branch; type, identity, payload, raising site preserved; not a conversion; no implicit conversion out. |
| `spec/Natura_Language_Specification_0.5.md` | 3217 | New **S-704 — Error-typed binding**: `Store the error of the attempt as the ⟨name⟩.` binds the object; type and identity preserved; passable to a parameter of that error type; ordinary `Store` scoping; never a task result; no comparison surface (Q-044). |
| `spec/Natura_Language_Specification_0.5.md` | 1109 | S-309: the illustration's binding is stated to store the error object (S-703, S-704). |
| `spec/Natura_Language_Specification_0.5.md` | 1133 | S-311: binding the object is not a conversion. |
| `spec/Natura_Language_Specification_0.5.md` | 2482 | S-563: referencing or binding the object is neither a return nor a conversion. |
| `spec/Natura_Language_Specification_0.5.md` | 2491 | S-565: the narrowing test is tied to the reference's type (S-703.2). |
| `spec/grammar/Natura_Formal_Grammar.md` | 603 | Expression note 8: the `error` form of `attemptExpr` is a reference, not a conversion. |
| `spec/reference/Canonical_Syntax_Reference.md` | 294-334 | §19 rewritten: derivable chain, error binding, diagnostic order, optional wait. |
| `spec/examples/06_effects_errors_time.natura` | 22-30 | Failure branch keeps the binding and the notification; the underivable `Return an error explaining the problem.` line is removed. |
| `spec/tests/Conformance_Test_Suite.md` | 1672-1908 | T-168 … T-175: bind, type preservation, identity (normative), success-branch rejection, cancellation-branch rejection, result-is-not-an-error, error-is-not-text, last error after retry. |
| `spec/OPEN_QUESTIONS_REGISTER.md` | 34-38, 91 | Q-042 (raisable set), Q-043 (branch visibility), Q-044 (identity not observable); Q-039/Q-040/Q-041 closed in §F. |

Three ideas are now distinct and named: **error object reference** (S-703), **ordinary result value**
(S-302 … S-305), **explicit error-to-value conversion** (S-311). The binding adds no mechanism to `Store`: it
is an ordinary `Store` of an expression that already derived as `attemptExpr`.

### P-03 — diagnostic order

| File | Line | Change |
|---|---|---|
| `spec/Natura_Language_Specification_0.5.md` | 3238 | New **S-705**: feasibility first; an impossible test handles nothing; exhaustiveness second; both findings reportable; S-580/S-582 remain the only general rules. |
| `spec/Natura_Language_Specification_0.5.md` | 2491 | S-565 points at S-705. |
| `spec/Natura_Language_Specification_0.5.md` | 2496 | S-566 defines the general **failure** branch and points at S-705. |
| `spec/tests/Conformance_Test_Suite.md` | 1479 | T-158 expectation clarified (feasibility not established ⇒ only `IncompleteErrorHandling`). |
| `spec/tests/Conformance_Test_Suite.md` | 1909-2008 | T-176 … T-180: only impossible, only incomplete, both, repaired-impossible, complete chain. |
| `spec/reference/Canonical_Syntax_Reference.md` | 325-329 | §19 states the order in one sentence. |

One substantive clarification was required: a **success** `Otherwise` branch is not a general failure branch. A
try-conditional's `Otherwise` runs only when no error occurred, so it cannot handle an error; only
`Otherwise, if the attempt fails` with no narrowing test does. S-566 now says so, and the diagnostic tests use
that form.

### P-04 — retry count lexing

| File | Line | Change |
|---|---|---|
| `spec/Natura_Language_Specification_0.5.md` | 3265 | New **S-706 — Numeric-literal positions**: expression operands plus the retry count slot; the sign attaches in that position; `-1` reaches `NegativeRetry`; `1.5` and `1 - 1` do not derive; no second literal grammar. |
| `spec/Natura_Language_Specification_0.5.md` | 3111 | S-694: the count is an `intLit` taken in a numeric-literal position. |
| `spec/Natura_Language_Specification_0.5.md` | 3142 | S-697: sign attachment and `NegativeRetry`. |
| `spec/grammar/Natura_Formal_Grammar.md` | 88 | Lexical note 4: `-` belongs to the literal in a numeric-literal position, which includes the retry count slot. |
| `spec/grammar/Natura_Formal_Grammar.md` | 428 | `retryClause` production cites S-706. |
| `spec/tests/Conformance_Test_Suite.md` | 2010-2082 | T-181 (`12`), T-182 (`1.5`), T-183 (`1 - 1`); T-140 (`0`), T-141 (`1`), T-150 (`-1`) and T-151 (name) already existed. |

### P-05 — the wait is optional everywhere

| File | Line | Change |
|---|---|---|
| `spec/Natura_Language_Specification_0.5.md` | 2502 | S-567 states both forms and says the absence of `waiting` means no pause. |
| `spec/Natura_Language_Specification_0.5.md` | 3111 | S-694 states both forms and the absence of a wait. |
| `spec/Natura_Language_Specification_0.5.md` | 3168 | S-701: no wait before the first attempt, after the last, or after success/cancellation; `between attempts` adds no meaning. |
| `spec/grammar/Natura_Formal_Grammar.md` | 465, 481 | Notes 9 and 13 state the phrase is optional and that `between attempts` adds no meaning. |
| `spec/reference/Canonical_Syntax_Reference.md` | 309-317 | §19 states both canonical forms. |
| `spec/tests/Conformance_Test_Suite.md` | 2084-2183 | T-184 (no implicit wait) and T-185 (a wait in each gap, and only there). |

---

## 3. Rules added, modified, withdrawn

### Added (4)

| Rule | Title | Section | Belongs to |
|---|---|---|---|
| S-703 | Error reference | §96 | Part XV (errors) |
| S-704 | Error-typed binding | §96 | Part XV / Part V (binding) |
| S-705 | Diagnostic order for error tests and exhaustiveness | §96 | Part XV (diagnostics) |
| S-706 | Numeric-literal positions | §96 | Part I (literals), Part XV (retry) |

§96 explains why the rules sit at the end of the document: rule numbers must stay in document order even when a
rule belongs to an earlier Part.

### Modified (9)

| Rule | Change | Revision |
|---|---|---|
| S-309 | The illustration's binding is the error object | R-21 |
| S-311 | Binding the object is not a conversion | R-21 |
| S-563 | Referencing/binding is neither a return nor a conversion | R-21 |
| S-565 | Feasibility is the first check | R-22 |
| S-566 | General failure branch defined; exhaustiveness after feasibility | R-22 |
| S-567 | Both retry forms; the wait is optional | R-24 |
| S-694 | Count position; optional wait | R-23, R-24 |
| S-697 | Sign attachment; `NegativeRetry` | R-23 |
| S-701 | Wait positions; `between attempts`; no implicit wait | R-24 |

### Withdrawn (0 in this round)

S-489, S-568 and S-695 remain `Withdrawn` from the semantic patch. No rule was withdrawn, reinstated, or
renumbered.

### Grammar productions

One production changed (`tryStmt`). The `retryClause` comment now cites S-706, four notes were updated
(`spec/grammar/Natura_Formal_Grammar.md` 88, 465, 481, 603), and one rejection-table row was corrected to name
the two existing clauses (680). The production count is **173**, unchanged; no production was removed or added
this round, and no statement category changed.

---

## 4. Grammar before and after

### Before (semantic patch)

```
tryStmt        = 'try' 'to' actionStmt retryClause? NEWLINE statement* endMarker
```

`actionStmt` ends with `NEWLINE` and `retryClause` ends with `NEWLINE`. The two written lines therefore already
supply the boundary, so the production's extra `NEWLINE` can only be satisfied by an empty line — and S-147 makes
blank lines insignificant. Without the clause, `actionStmt`'s terminator is consumed and a second one is still
demanded.

### After

```
tryStmt        = 'try' 'to' actionStmt retryClause? statement* endMarker        (* S-309, S-310, S-567, S-696 *)
```

The boundary is consumed exactly once, by the sub-production that owns it. Both forms derive:

```
Try to run the task Something.      → actionStmt consumes its NEWLINE
Retry 1 times.                      → retryClause consumes its NEWLINE
If the attempt fails                → statement*
```

### Related lexical rule

`spec/grammar/Natura_Formal_Grammar.md` line 88:

> `-` is part of a numeric literal only when it directly precedes a digit and the position is a
> *numeric-literal position* — an expression operand position or the count slot of `retryClause` (S-452, S-706);
> otherwise it is the subtraction operator. There is one numeric-literal grammar; a numeric-literal position does
> not create a second one.

### Mechanised check

`tools/check_grammar.ps1` check [9] builds `endsWithNewline` for every production and flags any production where
such a nonterminal is immediately followed by `NEWLINE` (whether required or optional). It is non-vacuous:

```
[9] Double line-boundary consumption problems: 1
    - tryStmt consumes NEWLINE twice (after retryClause)
```

and, with the clause removed from the defective production:

```
[9] Double line-boundary consumption problems: 1
    - tryStmt consumes NEWLINE twice (after actionStmt)
```

Both negative runs were made against temporary copies; the checked-in grammar reports `0`.

---

## 5. Registry rebuild

`tools/build_registry.ps1` regenerates `spec/registry/Semantic_Rules_Registry.md` from the specification headings.

| Item | Value |
|---|---|
| 0.4 baseline rules | 137 (S-01 … S-137) |
| 0.5 rules | 569 (S-138 … S-706) |
| Total identifiers | 706 |
| Withdrawn | 3 (S-489, S-568, S-695) |
| Range row | `S-138 … S-706` / `569` / **Recommended and adopted** |
| Withdrawn row | `S-489, S-568, S-695` / `3` / **Withdrawn** (0.5.1) |
| Output | `0.4 rules: 137; 0.5 rules: 569; withdrawn: 3` |
| Reproducible | two consecutive runs produced `SHA256 DEF0F82301DF49B107FB530989DAF17D497D44A1CD71E19943DA89FA14A33135` |

The generator gained R-20 … R-24 in its revision table (`tools/build_registry.ps1` line 110 onward). The registry
was regenerated, never hand-edited.

**Known cosmetic limitation (pre-existing):** the generator attributes a rule to the last `# Part` heading, so the
supplementary rules S-692 … S-706 are listed under *Part XXIV — Versioning and Compatibility*. Their own
sections state that they belong to earlier Parts. This misattribution predates this round (S-692 … S-702 already
had it) and is left unchanged rather than reworking the generator's Part tracking in a closure patch.

---

## 6. Static check output (verbatim)

### `tools/check_grammar.ps1`

```
Grammar: D:\22739\Documents\Developing\Natura\spec\grammar\Natura_Formal_Grammar.md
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
[9] Double line-boundary consumption problems: 0

RESULT: reference graph closed (static check only).
EXITCODE=0
```

### Rule numbering and cross-references (script over the documents)

```
rule headings 0.5: 569 range: 138 - 706
duplicates: []
out-of-order: []
gaps: []
unresolved S references: []
max S reference: 706
unknown Q references: []
```

### Registry

```
0.4 rules: 137; 0.5 rules: 569; withdrawn: 3
0.4 rules: 137; 0.5 rules: 569; withdrawn: 3
HASH1=DEF0F82301DF49B107FB530989DAF17D497D44A1CD71E19943DA89FA14A33135
HASH2=DEF0F82301DF49B107FB530989DAF17D497D44A1CD71E19943DA89FA14A33135
REPRODUCIBLE=yes
```

### Conformance-suite structure (script over `Conformance_Test_Suite.md`)

```
fence lines: 290 balanced: True
tests: 139 structurally incomplete: []
duplicate ids: []
descending: []
```

That check asserts, for every `### T-nnn` heading, that a fenced `natura` block is present, fences are balanced,
and an `**Expect:**` line follows. It does **not** compile anything.

---

## 7. Executed tests versus expectations

This round must not blur the line, so the four categories are separated.

### 7.1 Actually executed, and passed

| Check | Command | Result |
|---|---|---|
| Grammar closure (9 checks) | `pwsh -File tools/check_grammar.ps1` | exit 0, all nine clean |
| Double-boundary detection is non-vacuous | `check_grammar.ps1 -GrammarPath <temp copy>` on two defective grammars | exit 1, one issue each, correct production named |
| Registry generation and reproducibility | `pwsh -File tools/build_registry.ps1` twice | identical SHA-256 |
| Rule identifier continuity | script over both specification files | 569 headings, no duplicate, no gap, in order |
| Cross-reference closure | script over every `.md`, `.natura`, `.ps1` | 0 unresolved `S-nnn`, 0 unknown `Q-nnn` |
| Test-suite structure | script over the suite | 139 tests, balanced fences, every test has a block and an `Expect` line |

### 7.2 Static checks, not execution

- Grammar closure is a reference-graph check on text, not a parse. It does not prove S-673.
- Cross-reference closure proves that an identifier exists, not that the sentence using it is right.
- The test-suite structure check proves form, not behaviour.

### 7.3 Specification expectations not executed (no parser)

All 139 conformance tests, including the 24 added and the 4 corrected here, are **expectations**. No parser
exists, so none was compiled, parsed or run. The suite says so in its own header.

### 7.4 Behaviour that a future runtime must verify

T-142, T-164, T-168, T-175, T-181, T-184, T-185 and the existing runtime tests describe observable results
(counters, last-attempt error, wait count). They can only be confirmed by an implementation.

---

## 8. Cross-document consistency

| Pair | Check | Result |
|---|---|---|
| Specification ↔ Grammar | `tryStmt` shape, `Retry` and `Expect` owners, clause notes, numeric-literal note | consistent |
| Grammar ↔ Syntax Reference | §19 uses only productions the grammar derives (`Retry` both forms, narrowing, `Otherwise, if`, notification) | consistent |
| Specification ↔ Registry | 569 headings extracted; statuses and titles match; 3 withdrawn | consistent |
| Specification ↔ Examples | example 06 binds the error, waits with a `Duration` and declares `Time`; the underivable pseudo-return and the singular unit are gone | consistent |
| Specification ↔ Conformance tests | every new rule has at least one test; every test cites existing rule identifiers | consistent |
| Decision log ↔ Specification | D-084 … D-088 recorded with the rule they produced | consistent |
| Open questions ↔ actual gaps | Q-039/Q-040/Q-041 closed and recorded; Q-042/Q-043/Q-044 recorded with their consequences | consistent |
| Registry generation | regenerated, not edited | consistent |

**Deliberately not modified:**

- `spec/reports/Grammar_Closure_Report.md`, `spec/reports/Semantic_Closure_Review.md` and
  `spec/reports/Semantic_Patch_Report.md` are stage snapshots. Rewriting them would erase the evidence this round
  acts on.
- `spec/00_Audit_and_Coverage_Matrix.md` records the 0.4 baseline against the design brief. Its target column is
  historical; it was reviewed and left unchanged.
- `spec/grammar/Approved_Variant_Registry.md`: no variant entry was added or removed. S-706 names a literal
  position, not a surface variant, and `between attempts` is accepted by the canonical grammar itself.

---

## 9. Open questions

| ID | Question | Status | Blocks 1.0? |
|---|---|---|---|
| Q-035 | Handler retry execution model (withdrawn with S-489) | RESERVED | no |
| Q-036 | Does `Store` re-bind or re-declare? | unresolved, pre-existing | yes, before a general `Store` contract |
| Q-038 | Singular unit words (`1 day`) do not derive | unresolved, pre-existing | yes, lexical |
| Q-042 | Which error types can an action raise? No error-surface declaration exists, so `ImpossibleErrorTest` is decidable only for a type that cannot be an error | unresolved, introduced here | yes, for a complete diagnostic contract |
| Q-043 | Is a branch-local `Store` visible after its branch? Only derivable (S-540 + S-221), not stated | unresolved, discovered here | no, but should be stated |
| Q-044 | Errors have identity but no comparison surface, so identity is normative rather than observable | unresolved, discovered here | no |

Pre-existing blockers outside this round, unchanged: U-04 (no surface for constructing an error; examples 05 and
08 still contain `Return an error explaining the problem.`), U-14 (bare imperatives), U-01 (`modify` effect
operation), U-20 (`the result of the task`), U-21 (library-call surface), Q-038.

Q-042 is the most consequential new item. It does not weaken S-705 — the order is defined and both diagnostics are
decidable for the cases the rules determine — but `ImpossibleErrorTest` cannot reach an error type until an action
can declare what it raises. S-705.3 states that boundary rather than guessing.

---

## 10. Readiness for Final Acceptance Audit

**Recommended: yes, with the conditions below.** This is a readiness judgement, not an acceptance.

Met:

- `Use` remains fully removed; no `useClause` or `attemptBranch` exists or is referenced; the only `Use` lines are
  the clock directive and explicit withdrawal text.
- Handler retry remains withdrawn; `Retry` is reachable only from `tryStmt`.
- Attempt retry has a complete model (S-696 … S-701) with the five open points of P-01 … P-05 closed.
- Every rule added or amended here carries a rule identifier, a compatibility classification (patch, R-20 … R-24),
  a conformance test, and a revision entry — S-680's four requirements.
- `Try` / failure branch now has real tests: T-155 … T-161 and T-162 … T-185.
- Grammar, specification, reference, examples, registry and tests agree on every form this round touched.
- All executable checks pass, and the new grammar check was shown to fail on the defect it targets.
- No architecture, statement category, type-system, concurrency or AI-boundary change was made.

Conditions an auditor should apply:

1. Treat §7 as binding: 24 tests are expectations, not results.
2. Confirm the reading that a success `Otherwise` is not a general failure branch (S-566, S-705.3); it is the one
   semantic clarification this round added beyond the five fixes.
3. Decide whether Q-042 must be answered before 1.0, since it limits `ImpossibleErrorTest` to non-error types.
4. Accept the registry's Part attribution for S-692 … S-706 as a known cosmetic limitation (§5).

Not claimed: S-673, parser behaviour, determinism of the grammar, or that Natura 0.5.1 has passed acceptance.

---

## Appendix A — Files changed

| File | Lines changed | Nature |
|---|---|---|
| `spec/Natura_Language_Specification_0.5.md` | +147 / −28 | §0.8; S-309, S-311, S-563, S-565, S-566, S-567, S-694, S-697, S-701; new §96 with S-703 … S-706 |
| `spec/grammar/Natura_Formal_Grammar.md` | +16 / −9 | `tryStmt`; lexical note 4; notes 9, 13; expression note 8; rejection-table row |
| `spec/registry/Semantic_Rules_Registry.md` | +12 / −3 | regenerated: range, R-20 … R-24, S-703 … S-706 rows |
| `spec/reference/Canonical_Syntax_Reference.md` | +24 / −9 | §19 rewritten; §24 extended |
| `spec/examples/06_effects_errors_time.natura` | +1 / −2 | pseudo-return removed; `1 day` → `24 hours` |
| `spec/tests/Conformance_Test_Suite.md` | +684 / −13 | Part XXVI (24 tests); T-141, T-142, T-145, T-158 corrected; coverage rows |
| `spec/DESIGN_DECISION_LOG.md` | +15 / −4 | Stage 7 (D-084 … D-088); Stage 8 verification |
| `spec/OPEN_QUESTIONS_REGISTER.md` | +17 / −0 | Q-042 … Q-044; §F closings; gap note |
| `tools/build_registry.ps1` | +5 / −0 | R-20 … R-24 |
| `tools/check_grammar.ps1` | +73 / −1 | check [9] and its helpers |
| `spec/reports/Semantic_Grammar_Closure_Patch_Report.md` | new | this report |

## Appendix B — Git state

`git status --short` (before this report was added; the report itself is the only new file):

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
```

`git diff --stat`:

```
 spec/DESIGN_DECISION_LOG.md                  |  19 +-
 spec/Natura_Language_Specification_0.5.md    | 175 +++++--
 spec/OPEN_QUESTIONS_REGISTER.md              |  17 +
 spec/examples/06_effects_errors_time.natura  |   3 +-
 spec/grammar/Natura_Formal_Grammar.md        |  25 +-
 spec/reference/Canonical_Syntax_Reference.md |  33 +-
 spec/registry/Semantic_Rules_Registry.md     |  15 +-
 spec/tests/Conformance_Test_Suite.md         | 697 ++++++++++++++++++++++++++-
 tools/build_registry.ps1                     |   5 +
 tools/check_grammar.ps1                      |  74 ++-
 10 files changed, 994 insertions(+), 69 deletions(-)
```

## Appendix C — Remaining limitations

1. Nothing was parsed, compiled or executed; the suite remains a specification.
2. Q-042 limits `ImpossibleErrorTest` to types that cannot be errors.
3. Q-043 leaves branch-local `Store` visibility derivable rather than stated.
4. Q-044 leaves error identity normative rather than observable.
5. Examples 05 and 08 contain `Return an error explaining the problem.`, which resolves to no symbol; fixing it
   needs an error-construction surface (U-04), which this round must not invent.
6. The registry attributes S-692 … S-706 to Part XXIV (§5).
7. Deterministic Parsing has not been started, and S-673 is not claimed.
