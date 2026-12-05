# Natura 0.5.1 — Normative Consistency Closure Report

**Date:** 2026-12-05
**Round:** normative consistency closure (P-01 … P-09)
**Status of 0.5.1 after this round:** **Conditionally Ready** for a normative acceptance audit — see §F.

This report is an implementation record. It does not declare Natura 0.5.1 accepted. No parser, compiler, or
runtime was written or used, and no conformance test was executed.

---

## A. Changes

### A.1 Item-by-item

| Item | Defect | Repair | Rules | Files |
|---|---|---|---|---|
| **P-01** | `tryStmt` had already been corrected in the previous round; the remaining risk was that an individual `actionStmt` alternative consumed no terminator or consumed two. | Every alternative checked by reading and by a new mechanical check [10] (see §B). No defect found; nothing changed. | S-147, S-309, S-567, S-696 | `grammar`, `tools/check_grammar.ps1` (check added) |
| **P-02** | `attemptExpr` generated `the result of the task` and `the error of the task`, which no rule defines. | Production narrowed to `'the' ('result'\|'error') 'of' 'the' 'attempt'`. The two task forms now match only the general property access of S-207 and must resolve as such. | S-207, S-300, S-703, R-25 | `grammar`, `spec` §0.9, `reference` §24, expression note 8 |
| **P-03** | Q-043: branch-local `Store` visibility was derivable but not stated. | New rule **S-707**: one conditional is one control block; a branch binding is visible from its line to the enclosing control block's end marker; it is never assumed initialised where its branch did not run. No scope kind added. | **S-707** (new), S-540, S-544, S-549, S-704.4 | `spec` §97, `tests` T-192…T-194 |
| **P-04** | S-478 described an unnamed rule whose sentence had no production. | S-478 narrowed: 0.5.1 has no unnamed-rule surface; the sentence is `UnclassifiableStatement`; every rule carries a `Rule:` header. Example 05 rewritten. Deferred as Q-045. | S-478, R-29 | `spec`, `examples/05`, `tests` T-195 |
| **P-05** | Seven example defects (05, 06, 08) from undeclared names, missing productions, and the use of `the`/`a` in reference slots the grammar did not accept. | `nameRef` and `genericRef` productions; `varDecl` `are`; `keyMember` optional type. Examples rewritten to declared names where a name was missing. Full list in `Example_Grammar_Conformance_Audit.md` §11. | S-155, S-207, S-220, S-236, R-26, R-30 | `grammar`, `spec`, `examples/03,04,05,06,07a,07b,08`, `reference`, `tests` T-196…T-200 |
| **P-06** | No line-by-line example audit existed; the earlier review extract (E.4) contradicted its own "all other lines derive" list. | `spec/reports/Example_Grammar_Conformance_Audit.md` rebuilt from the actual files: 258 attributed lines, 0 Not Derivable, 0 Semantically Undefined, 12 Requires Further Evidence. | S-672 | new report |
| **P-07** | Check [9] tokenised groups flatly, ignored optionality, and had no reproducible negative test. | Check [9] rewritten over a real EBNF subset (tokens, groups, `?`/`*`/`+`); check [10] added; unmodelled syntax reported; `tools/test_grammar_checker.ps1` added with 7 cases on temporary copies. | R-31 | `tools/check_grammar.ps1`, new `tools/test_grammar_checker.ps1` |
| **P-08** | Cross-document inconsistencies: S-429 required binding a query result with no binding form; S-300 named invocations only; S-197/S-236 could not state an identity key's type; S-478 had no production; `Raise` has no effect-entry operation word. | S-300 extended to every statement whose rule defines a result (queries, collection actions); S-197/S-236 and `keyMember` aligned; S-478 narrowed; `Raise` recorded as Q-047. Success vs failure `Otherwise` verified in S-566/S-705 (no change needed). | S-300, S-429, S-197, S-236, S-478, R-26…R-30 | `spec`, `grammar`, `reference`, `tests` T-186…T-191 |
| **P-09** | Tests, registry, reference, decision log and open questions needed to match the repairs. | Part XXVII added (T-186 … T-200); coverage row XXVII; registry regenerated (570 rules); reference §7, §13, §14, §24 updated; decision log Stage 9 (D-089 … D-094) and Stage 10; open questions Q-045 … Q-049 added, Q-043 closed. | S-680 | `tests`, `registry`, `reference`, `DESIGN_DECISION_LOG`, `OPEN_QUESTIONS_REGISTER`, `tools/build_registry.ps1` |

### A.2 Rules added, amended, withdrawn

| Kind | Identifier | What changed |
|---|---|---|
| **Added** | S-707 | Branch-local binding visibility (closes Q-043). |
| Amended | S-197 | Member table gains the identity-key row, with and without a stated type. |
| Amended | S-220 | `The ⟨name⟩ are …` declares the same variable as `is`; `are` also accepted with an explicit type. |
| Amended | S-236 | The identity key may state its type before the key phrase. |
| Amended | S-300 | Renamed *Statement result handle*: the handle belongs to every statement whose rule defines a result. |
| Amended | S-429 | Names the binding form for a query result (the following `Store the result as`). |
| Amended | S-478 | The unnamed-rule surface is not part of 0.5.1. |
| Amended | S-704 | Item 4 now cites S-707 for visibility. |
| Withdrawn | — | **None.** No rule was withdrawn this round. |

Revision entries **R-25 … R-31** were added to `tools/build_registry.ps1` and therefore to the generated
registry. Rule identifiers remain contiguous S-01 … S-707 with no gaps, no duplicates, and no reuse.

### A.3 Files changed

Modified (16): `spec/Natura_Language_Specification_0.5.md`, `spec/grammar/Natura_Formal_Grammar.md`,
`spec/registry/Semantic_Rules_Registry.md`, `spec/reference/Canonical_Syntax_Reference.md`,
`spec/tests/Conformance_Test_Suite.md`, `spec/DESIGN_DECISION_LOG.md`, `spec/OPEN_QUESTIONS_REGISTER.md`,
`spec/examples/03_control_flow.natura`, `04_collections.natura`, `05_rules_events.natura`,
`06_effects_errors_time.natura`, `07a_module_reports.natura`, `07b_module_main.natura`,
`08_full_program.natura`, `tools/build_registry.ps1`, `tools/check_grammar.ps1`.

Added (3): `spec/reports/Example_Grammar_Conformance_Audit.md`, `tools/test_grammar_checker.ps1`, this report.

Unchanged: `spec/examples/01_basics.natura`, `02_tasks.natura`, `spec/grammar/Approved_Variant_Registry.md`,
`spec/00_Audit_and_Coverage_Matrix.md`, and the three earlier reports (kept as stage snapshots).

---

## B. Grammar

### B.1 Counts

| Measure | Value |
|---|---|
| Productions | **175** (was 173: `+nameRef`, `+genericRef`) |
| Undefined nonterminal references | **0** |
| Duplicate production definitions | **0** |
| Unreachable productions from `program` | **0** |
| `program` defined and reaches `EOF` | **yes** |
| Eight S-174 statement categories reachable | **8 of 8** |
| Productions with unbalanced parentheses | **0** |
| Body-clause confinement problems | **0** |
| Double line-boundary consumption | **0** |
| Statement line-termination problems | **0** |
| Productions outside the modelled EBNF subset | **4** — `escape`, `dateLit`, `timeLit`, `instantLit` (all use `{m,n}` counts; none ends a logical line) |

### B.2 `tryStmt` and the `actionStmt` alternatives (P-01)

`tryStmt = 'try' 'to' actionStmt retryClause? statement* endMarker`

| Alternative | Terminator | Consumes exactly one boundary | Duplicate |
|---|---|---|---|
| `invocation` | `.`? `NEWLINE` | yes | no |
| `creation` (entity) | `.`? `NEWLINE` | yes | no |
| `creation` (collection) | `.`? `NEWLINE` | yes | no |
| `mutation` ×6 | `.`? `NEWLINE` | yes | no |
| `deletion` | `.`? `NEWLINE` | yes | no |
| `effectAction` → `notification` | `.`? `NEWLINE` | yes | no |
| `effectAction` → `raiseStmt` | `.`? `NEWLINE` | yes | no |
| `effectAction` → `channelSend` | `.`? `NEWLINE` | yes | no |
| `effectAction` → `channelReceive` | `.`? `NEWLINE` | yes | no |
| `effectAction` → `closeStmt` | `.`? `NEWLINE` | yes | no |
| `validation` | `.`? `NEWLINE` | yes | no |
| `collectionAction` ×7 | `.`? `NEWLINE` | yes | no |
| `clockAction` ×3 | `.`? `NEWLINE` | yes | no |
| `taskControl` → `cancelStmt` | `.`? `NEWLINE` | yes | no |

`actionStmt` therefore necessarily ends a logical line, and so does `retryClause`. With no `Retry` the next token
is the head of the first body `statement`; with `Retry` the clause consumes its own terminator. Both forms derive,
and the body still closes at the `Try`'s own `endMarker` (T-162 … T-167).

`creation`'s `with field ('and' field)*` does not accept a line break between fields, although `argList` does. This
matches no example and is recorded as a limitation, not a defect: no rule promises a multi-line `creation`.

### B.3 Production changes

| Production | Before | After |
|---|---|---|
| `attemptExpr` | `'the' ('result'\|'error') 'of' 'the' ('attempt'\|'task')` | `'the' ('result'\|'error') 'of' 'the' 'attempt'` |
| `nameRef` | — | `( 'the' )? ⟨NAME⟩` |
| `genericRef` | — | `( 'a' \| 'an' \| 'the' )? ⟨NAME⟩` |
| `varDecl` | 3 alternatives | 6 — the three existing plus the `are` forms of each |
| `keyMember` | `… ⟨NAME⟩ ',' 'which' 'is' 'the' 'identity' 'key'` | optional `, which is ⟨type⟩` before the key phrase |
| `creation` | `'named' ⟨NAME⟩` | `'named' nameRef` |
| `mutation`, `deletion`, `closeStmt`, `notification`, `channelSend`, `channelReceive`, `advanceStmt`, `clockDirective` | bare `⟨NAME⟩` target | `nameRef` |
| `changeTrigger`, `conditionPhrase` (`has`/`have`) | bare `⟨NAME⟩` | `genericRef` |
| `payloadClause` | `'carrying' ⟨NAME⟩ ('and' ⟨NAME⟩)*` | `'carrying' nameRef ('and' nameRef)*` |

Three §7 disambiguation rows were added (`⟨article⟩? ⟨NAME⟩`, the identity-key tail, `The ⟨NAME⟩ are …`), and four
statement notes were renumbered to make room for note 6 (`nameRef`/`genericRef`), note 7 (`are`), and note 8
(`keyMember`).

### B.4 What the grammar still does not claim

`S-673` is unchanged and still not established: type-expression precedence and associativity, `⟦CONT⟧`
behaviour, and the §7 collisions remain the work of the Deterministic Parsing stage. Neither this round nor the
tooling claims otherwise.

---

## C. Examples

Detail in `Example_Grammar_Conformance_Audit.md`. Summary:

| Measure | Value |
|---|---|
| Tracked examples | **9** |
| Attributed lines (statements, members, directive entries) | **258** |
| Derivable | **258** |
| Not Derivable | **0** |
| Semantically Undefined | **0** |
| Requires Further Evidence | **12 line instances**, in 4 files |
| Files fully clear | 5 (`02`, `04`, `07a`, `08`, and `01` apart from effect declaration) |

The 12 instances reduce to five questions, none of which is a grammar defect:

| Question | Lines | Effect on 0.5.1 |
|---|---|---|
| Q-046 — module-level and pinned-clock effect declarations | 01:22,26,28,37; 03:24,26,28; 06:82 | No example is rejected by a stated rule; a rule is missing |
| Q-047 — no `raise` operation word for an effect entry | 05:86 with 05:88 | The statement derives; the entry's operation word is imprecise |
| Q-036 — `Store` rebinding | 07b:24 | Pre-existing; unchanged by this round |
| Q-049 — `Increase` on a shared container in a parallel branch | 07b:26 | The only line a stated rule may reject (S-602) |
| Q-048 — S-297 contradicts its examples | 02:32,36; 06:74 | Rule text only; the lines derive |

**Every line the previous review listed as non-derivable is now fixed.** The audit's §11 records each repair and
why it was needed. No example contains pseudo-syntax, and no example uses the withdrawn `Use`, handler retry, an
unnamed rule, `the result of the task`, or `Return an error …`.

---

## D. Conformance

### D.1 Tests

| Measure | Value |
|---|---|
| Tests in the suite | **154** (T-001 … T-200) |
| Added this round | **15** — T-186 … T-200 |
| Updated this round | **0** |
| Duplicate identifiers | 0 |
| Tests without a program block | 0 |
| Tests without an `Expect` line | 0 |
| Fenced blocks balanced | yes |

New coverage: `attemptExpr` narrowing (T-186, T-187), query-result binding (T-188, T-189), `are` (T-190, T-191),
branch-local visibility (T-192, T-193, T-194), unnamed-rule rejection (T-195), typed identity key (T-196), article
forms (T-197), generic change-trigger subject and payload (T-198), `must have a …` (T-199), article-qualified
creation name (T-200).

### D.2 Static checks — actually executed

| Check | Command | Result | Exit |
|---|---|---|---|
| Grammar closure, checks [1]–[10] | `tools/check_grammar.ps1` | 175 productions; 0 problems on every check; 4 productions reported as outside the modelled subset | 0 |
| Checker regression | `tools/test_grammar_checker.ps1` | 7 of 7 cases behaved as expected | 0 |
| Registry build | `tools/build_registry.ps1` | 137 baseline + 570 current rules; 3 withdrawn | 0 |
| Registry reproducibility | build twice, SHA-256 | `DBEFF93C8E28009227310BA4B82DEC51C11CBE0FA9D9A3A73933AAD5554C8B4E` both times | — |
| Rule numbering | script over the specification | 570 headings, S-138 … S-707, 0 gaps, 0 duplicates, 0 out of document order | — |
| Baseline rules present | script over the registry | 137 rows, S-01 … S-137, none missing | — |
| Reference resolution | script over spec, tests, register | every `S-nnn` and `Q-nnn` mention resolves | — |
| Test-reference resolution | script | every `T-nnn` mention resolves to a test heading | — |

### D.3 Negative regression detail

| Case | Injection | Expected | Result |
|---|---|---|---|
| C1 | restore the P-01 defect in `tryStmt` | exit 1, `tryStmt consumes NEWLINE twice (after retryClause)` | pass |
| C2 | remove `NEWLINE` from `deletion` | exit 1, check [10] names the `deletion` alternative | pass |
| C3 | reference an undefined nonterminal | exit 1, check [1] counts 1 | pass |
| C4 | define one production twice | exit 1, check [2] counts 1 | pass |
| C5 | `( 'now' )?` before a required `NEWLINE` | exit 0, no double reported | pass |
| C6 | `'please'?` before a required `NEWLINE` | exit 0, no double reported | pass |
| C7 | optional `NEWLINE?` at the end of a production | exit 0, no double reported | pass |

The cases run against temporary copies in the system temp directory, which is deleted afterwards. The tracked
grammar is never modified by a test.

### D.4 Not executed — stated plainly

There is no parser, no compiler, and no runtime in this repository. Consequently:

1. **No conformance test was run.** All 154 tests, including the 15 added here, are *normative expectations*.
2. **No example was accepted by a program.** The audit is a manual reading against productions.
3. **No determinism, equivalence, or AI-independence test was run.** T-V, T-D and T-A entries remain
   specifications.
4. Every "pass" in §D.2 is a static, textual tool result, not a language-acceptance result.

---

## E. Open Questions

| ID | Question | Status | Effect on 0.5.1 | Effect on 1.0 |
|---|---|---|---|---|
| Q-036 | Does `Store` of an existing name re-bind or re-declare it? | unchanged | Pre-existing; 07b:24 depends on it | Blocking |
| Q-038 | Unit words are plural only, so `1 day` does not derive | unchanged | Worked around in every example | Blocking for the unit registry |
| Q-042 | Which error types can an attempted action raise? | unchanged | Limits `ImpossibleErrorTest` to non-error types | Blocking for the diagnostic contract |
| Q-044 | How can two error references be observed as the same error? | unchanged | Identity is normative, not observable | Blocking for error identity |
| **Q-045** | What is the surface and canonical name of an unnamed rule? | **new** | None: the surface is not accepted | Blocking for any unnamed-rule promise |
| **Q-046** | Do module-level and pinned-clock statements need an `Effects:` block, and on what declaration? | **new** | 12 example lines rest on it | Blocking |
| **Q-047** | Is there an effect-entry operation word for `Raise`? | **new** | Examples declare `send` | Blocking for a precise effect contract |
| **Q-048** | S-297's sentence contradicts its own examples | **new** | Editorial | Blocking as an editorial defect |
| **Q-049** | Is `Increase` on a shared container a permitted write in a parallel branch? | **new** | 07b:26 may be `UnsafeSharedAccess` | Blocking |
| Q-035 | Handler retry execution model | deferred (S-489 withdrawn) | none | not promised |

Closed this round: **Q-043** (S-707). Partially closed: Q-042 (the grammar over-generation, not the missing error
surface). The register's section G records every closure with its rule and revision entry.

---

## F. Acceptance Assessment

| Dimension | Verdict | Evidence |
|---|---|---|
| **1. Grammar structural closure** | **Pass** | 175 productions, 0 undefined, 0 duplicate, 0 unreachable, `program` reaches `EOF`, 8 of 8 categories reachable, 0 line-boundary defects, 0 line-termination defects. Deterministic parsing is *not* claimed. |
| **2. Normative consistency** | **Pass with recorded gaps** | Every rule touched this round now has a production or an explicit statement that it has none (S-478). Five questions (Q-045 … Q-049) record where a rule is missing; none of them is a contradiction inside an accepted construct. Q-048 is a textual contradiction and is recorded. |
| **3. Example conformance** | **Pass with recorded gaps** | 258 attributed lines, 0 Not Derivable, 0 Semantically Undefined, 12 Requires Further Evidence in 4 files. Every previously non-derivable line is repaired. The 12 rest on Q-036/Q-046/Q-047/Q-049, which are rules, not syntax. |
| **4. Static tooling reliability** | **Pass, scoped** | Grammar closure and registry reproducibility are mechanical and repeatable; the checker has a reproducible negative suite and is honest about the subset it models. It is not an EBNF validator and not a parser. |
| **5. Actual parser conformance** | **Not assessed — no parser exists** | Nothing was executed against a language implementation. This dimension cannot be passed by this round and is not claimed. |

### Conclusion

**Conditionally Ready** for a normative acceptance audit.

The conditions are explicit and small:

1. **Q-049** should be decided before example 07b is called conformant: as written, one line of that example may
   be `UnsafeSharedAccess` under S-602. This is the only place where a *stated* rule may reject an example.
2. **Q-046** should be decided before the examples are called effect-complete: 12 lines change state or advance a
   clock without a rule saying whether a declaration is required. Deciding it either adds a rule or confirms the
   current reading; no syntax changes.
3. **Q-045** is a narrowing, not a defect: 0.5.1 no longer accepts an unnamed rule, and the register records the
   deferred design.
4. **Deterministic Parsing has not begun.** S-673 is still unproven and the grammar does not claim it.

Nothing in this round touched the immutable design commitments: one canonical grammar plus a closed ordered
variant registry, variant → canonical → one parse, no AI in the runtime, deterministic execution, the eight
statement categories, `Expect`/`Retry` as a third clause-head category, the hybrid type system, the concurrency
model, or the decision set D-078 … D-083.

### Remaining limitations, stated rather than hidden

1. **Registry section attribution.** `tools/build_registry.ps1` attributes a rule to the last `# Part` heading it
   saw. Rules placed at the end of the document so that numbers stay in order — S-692 … S-707 — are therefore
   listed under "Part XXIV". This is cosmetic, affects no rule text, and is unchanged from the previous round.
2. **`creation` is single-line.** `with field ('and' field)*` takes no line break, while `argList` does. No rule
   promises otherwise, and no example needs it.
3. **The audit is a reading.** `Example_Grammar_Conformance_Audit.md` attributes 258 lines to productions by hand.
   It is reproducible by a reader, not by a machine.
4. **`00_Audit_and_Coverage_Matrix.md` was not regenerated.** It remains the 0.5 audit snapshot.

**No parser, compiler or runtime was started. No acceptance is declared.**
