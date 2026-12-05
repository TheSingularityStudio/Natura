# Natura 0.5.1 — Final Normative Acceptance Audit

**Date:** 2026-12-06
**Scope:** Q-036, Q-046, Q-047, Q-048, Q-049, S-707 re-review, S-300 re-review, full example re-audit, full
cross-check.
**Verdict:** **Conditionally Ready** for normative acceptance. No 0.5.1 defect remains; the conditions are 1.0
design questions that no rule, production, test or example depends on.

Nothing in this round added a language feature, widened an effect or concurrency permission, changed the eight
statement categories, or began Deterministic Parsing.

---

## A. Repairs

| # | Item | Change | Rule IDs | Files |
|---|---|---|---|---|
| A-1 | Q-036 — `Store` in a loop | 07b no longer binds inside the iteration; the task result is `the count of the input`. 03's two `Match` branches bound the same name, so they now bind `standard policy` and `custom policy`. | — (example only, R-35) | `07b_module_main.natura`, `03_control_flow.natura` |
| A-2 | Q-049 — `Shared` write in a parallel branch | **Withdrawn as an error.** S-602 permits the write through a declared `Shared` container and S-603 names `Increase the counter by 1.` as one linearizable operation. No rule changed; no permission widened. | S-602, S-603 (cited only, R-33) | `OPEN_QUESTIONS_REGISTER.md` |
| A-3 | Q-046 — effect attribution | 01's transitions moved into `Task: Record the changes`, which declares `State modification`; 03's task declares it; S-511 states that advancing a declared clock is not a capability. Module-level attribution stays open and unused. | S-511 (amended, R-34), S-583 (cited) | `01_basics`, `03_control_flow`, `06_effects_errors_time`, spec |
| A-4 | Q-047 — `Raise` vs `send` | The `Raise` task was removed; the occurrence event stays declared and unraised, and the gap stays open. No operation word added. | S-482, S-585 (cited, R-35) | `05_rules_events.natura` |
| A-5 | `Modify` is not an operation word | `Modify the program state.` → `Write to the program state.` in the reference and four examples; S-585 states an operation is always one of its listed words. | S-585 (amended, R-36) | spec, reference, `01`, `03`, `06`, `08` |
| A-6 | Q-048 — S-297 | The sentence now matches S-296, S-298 and its own examples: a separator may precede a named parameter but never becomes part of it. | S-297 (amended, R-32) | spec, reference §9 |
| A-7 | S-707 re-review | Confirmed correct as stated; one test was rewritten because it had depended on Q-036 (see §A.1). | S-707 (unchanged) | `Conformance_Test_Suite.md` |
| A-8 | S-300 re-review | A creation also produces a handle (S-245 says it returns a reference); the rule now also names the statements that have **no** handle. | S-300 (amended, R-37, D-100) | spec, tests |

### A.1 Two defects found in the previous round's own output

1. **Audit error.** The earlier entry calling `Increase` on a `Shared` value undefined contradicted S-603. It was
   corrected and recorded under S-691 (R-33).
2. **Test error.** `T-192` asserted acceptance for the same name bound in both branches of one conditional —
   exactly Q-036. It now tests a binding read inside its own branch and a nested conditional, and states why the
   same-name case is not tested.

### A.2 Revision entries and decisions

| Entry | Rule | Substance |
|---|---|---|
| R-32 | S-297 | Separator sentence corrected. |
| R-33 | S-602, S-603 | No text change; audit error corrected. |
| R-34 | S-511 | Advancing a declared clock is not a capability. |
| R-35 | Examples 01, 03, 05, 07b | Examples no longer depend on an unstated rule. |
| R-36 | S-585 | Operations come only from the listed words; `Modify` is not one. |
| R-37 | S-300 | Creation has a handle; no-handle statements named. |

Decisions **D-095 … D-100** are in Stage 10 of the decision log.

---

## B. Grammar Structural Closure

| Check | Result |
|---|---|
| Productions | **175** |
| Undefined nontermals | **0** |
| Duplicate definitions | **0** |
| Unreachable from `program` | **0** |
| `program` reaches `EOF` | **yes** |
| Statement categories reachable | **8 of 8** (declaration, transition, binding, fact, queryStmt, actionStmt, directive, controlStmt) |
| Unbalanced parentheses | **0** |
| Body-clause confinement | **0** problems (`expectClause` → `testDecl`, `retryClause` → `tryStmt`; no `useClause`, `attemptBranch`, `retryStmt`, `openStmt`) |
| Double line-boundary consumption | **0** |
| Statement line-termination | **0** problems |
| Determinism-claim check | clean; S-673 is not claimed |

**Checker coverage limits, stated rather than assumed.** Checks [9] and [10] model identifier tokens, `?`/`*`/`+`
on a token or a parenthesised group, grouping, alternatives, comments and prose segments. They do not model
`{m,n}` counts or `⟦…⟧`; four productions use those forms and are **listed on every run**: `escape`, `dateLit`,
`timeLit`, `instantLit`. None of the four ends a logical line, so the exclusion does not weaken the check that
matters. The checker is not a parser and proves no ambiguity property.

---

## C. Normative Consistency

| Pair | Result |
|---|---|
| Specification ↔ Grammar | consistent; the one disagreement found (`Modify` as an effect operation) was fixed on the specification side, because the grammar is normative for syntax (S-672) |
| Grammar ↔ Registry | consistent; 570 rule headings S-138 … S-707, no gaps, no duplicates, no out-of-order identifiers |
| Registry ↔ Specification | regenerated from the specification; two consecutive builds hash identically (`CA74D0E4…`) |
| Specification ↔ Canonical Reference | §7, §9, §10, §14, §19, §24 match the rules after A-5 and A-6 |
| Specification ↔ Examples | 313 of 313 attributable lines derive (§D) |
| Specification ↔ Conformance Tests | every rule touched this round has a test (§E) |
| Decision Log ↔ Specification | D-095 … D-100 record every change; R-32 … R-37 appear in the registry |
| Open Questions ↔ reality | Q-048 and Q-049 closed; Q-036, Q-046, Q-047 narrowed to "unused"; no closed question is referenced as open |
| Variant Registry ↔ Grammar | no conflict; the registry rewrites to forms the grammar derives |

Withdrawn rules remain exactly three — S-489, S-568, S-695 — each with its `Withdrawn` status line, none
referenced as live.

---

## D. Example Conformance

Metric: a *non-blank, non-comment physical line*. Detail per line is in
[Example_Grammar_Conformance_Audit.md](Example_Grammar_Conformance_Audit.md).

| File | Physical lines | Audited lines | Derivable | Not Derivable | Semantically Undefined | Requires Further Evidence |
|---|---|---|---|---|---|---|
| `01_basics.natura` | 45 | 27 | 27 | 0 | 0 | 0 |
| `02_tasks.natura` | 36 | 19 | 19 | 0 | 0 | 0 |
| `03_control_flow.natura` | 55 | 39 | 39 | 0 | 0 | 0 |
| `04_collections.natura` | 61 | 32 | 32 | 0 | 0 | 0 |
| `05_rules_events.natura` | 81 | 42 | 42 | 0 | 0 | 0 |
| `06_effects_errors_time.natura` | 88 | 57 | 57 | 0 | 0 | 0 |
| `07a_module_reports.natura` | 41 | 23 | 23 | 0 | 0 | 0 |
| `07b_module_main.natura` | 41 | 24 | 24 | 0 | 0 | 0 |
| `08_full_program.natura` | 85 | 50 | 50 | 0 | 0 | 0 |
| **Total** | **533** | **313** | **313** | **0** | **0** | **0** |

Each `Effects:` declaration and its basis:

| File | Entry | Basis |
|---|---|---|
| 01 | `State modification: Write to the program state.` | task sets and transitions properties (S-583, S-585) |
| 03 | same | task sets properties and mutates collections |
| 05 | `Notifications: Send a notification to Ms Chen.` ×3 | `Send` operations to a declared target (`Ms Chen`, a `Teacher`) |
| 06 | `File access` read/create in a folder; `Notifications` to the `report owner` parameter; `Time` read | declared capabilities with literal scopes (S-585, S-586) |
| 06 | event block with the same three groups | a handler must declare what its callee needs (S-586, S-587) |
| 07a | `File access: Create files in the reports folder.` | `from Files` calls need the capability (S-587) |
| 07b | `File access` create; `State modification` write | the callee's capability plus the `Shared` counter it updates |
| 08 | `State modification`; `File access` + `Notifications` + `Time`; event `Notifications` | as above |

No example now depends on Q-036, Q-046 or Q-047; none uses `Use`, handler retry, an unnamed rule,
`the … of the task`, `Return an error …`, or `Modify the program state.`

**This is a reading, not a compilation.** No parser exists, so "Derivable" means a production was identified and
every name resolves — nothing more.

---

## E. Conformance Tests

| Measure | Value |
|---|---|
| Tests written | **162** (T-001 … T-208) |
| Unused identifiers below the maximum | **46** (15–19, 29, 36–39, 52–59, 69, 82–89, 101–109, 125–129, 138, 139, 152–154) — reserved gaps from earlier parts, never reused |
| Duplicate identifiers | 0 |
| Tests with a program block | 162 of 162 |
| Tests with an `Expect` line | 162 of 162 |
| Balance of fenced blocks | 336 fence lines, balanced |
| Withdrawn tests | 0 |

Coverage added by the required areas:

| Area | Tests |
|---|---|
| A. Store / scope | T-192 (binding usable to the block end), T-193 (`UninitializedRead` after a one-branch binding), T-194 (`UnresolvedReference` outside the block), T-168/T-170 (error binding). *Same-name rebinding is Q-036 and is not tested.* |
| B. Parallel / `Shared` | T-203 (`Shared` increment inside a branch), T-204 (non-`Shared` write → `UnsafeSharedAccess`) |
| C. Effects | T-201 (declaration-level `State modification`), T-202 (pinned clock, no effect entry for `Advance`), T-205 (`State modification` entry names `write`) |
| D. Raise / notifications | T-197, T-198, T-199 (notification and trigger forms). *`Raise` as a capability is Q-047 and cannot be tested.* |
| E. Argument lists | T-206 (`,` `and` and line break equivalent), T-207 (doubled separator rejected) |
| F. Result binding | T-188 (query handle), T-189 (`DiscardedQuery`), T-208 (creation handle), T-171/T-173/T-175 (attempt result and error reference) |
| G. Conditional control block | T-192, T-193, T-194 |

### E.1 Status of each kind of check

| Kind | Status |
|---|---|
| Static grammar check (`check_grammar.ps1`, checks [1]–[10]) | **Executed** — 175 productions, every check 0, exit 0 |
| Tool regression (`test_grammar_checker.ps1`) | **Executed** — 7 of 7 cases pass, exit 0 |
| Registry regeneration | **Executed** — 137 + 570 rules, 3 withdrawn, reproducible hash |
| Normative conformance tests | **Written, not executed** — 162 specifications |
| Actual parser conformance | **Not assessed — no parser, compiler or runtime exists** |

---

## F. Open Questions

| ID | Question | Status | Impact |
|---|---|---|---|
| Q-036 | Does `Store` re-bind or re-declare an existing name? | open, **unused** by rules, tests and examples | blocks 1.0 |
| Q-038 | Unit words are plural only, so `1 day` does not derive | open, worked around | blocks the unit registry for 1.0 |
| Q-042 | Which error types can an attempted action raise? | open, bounded by S-705 to non-error types | blocks the 1.0 diagnostic contract |
| Q-044 | How can two error references be observed as equal? | open, identity normative | blocks 1.0 error identity |
| Q-045 | Surface and canonical name of an unnamed rule | open, surface not accepted | blocks only a 1.0 promise |
| Q-046 | Do top-level statements need an `Effects:` block? | open, **unused** | blocks 1.0 |
| Q-047 | Is there an operation word for `Raise`? | open, **unused** | blocks 1.0 effect precision |
| Q-035 | Handler retry execution model | deferred with S-489 withdrawn | not promised |
| U-04 | No error-construction surface | open, no example uses it | blocks 1.0 |
| — | Q-048, Q-049 | **closed** | — |

---

## G. Final Acceptance Matrix

| Item | Status |
|---|---|
| Grammar Structural Closure | **Pass** |
| Normative Consistency | **Pass** |
| Example Grammar Conformance | **Pass** (313 / 313 derivable) |
| Example Semantic Conformance | **Conditional** — every line has a rule, but four questions (Q-036, Q-046, Q-047, Q-042) limit what the language will eventually guarantee; no example depends on them |
| Static Tooling | **Pass** (scoped: EBNF subset stated, 4 productions excluded and listed, negative suite passing) |
| Actual Parser Conformance | **Not Assessed** — no implementation exists |

### Recommendation on Deterministic Parsing

**Not yet.** Structural closure is established, but S-673's single-derivation property is not proven and this
round did not attempt it. The prerequisites are in place — a closed grammar, a closed variant registry, stated
disambiguation rules — but the precedence/associativity work, the `⟦CONT⟧` behaviour and the §7 conflict review
are exactly the Deterministic Parsing stage's subject. Starting it is a decision for the owner, and no part of
this round presupposes it.

### Final statement

0.5.1 is internally consistent: the specification, grammar, registry, reference, examples, tests and logs agree,
and every accepted surface form has a rule behind it. Seven questions remain open, each with a recorded impact
and a target version; none of them is smuggled into an example, a test, or a rule.
