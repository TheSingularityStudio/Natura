# Deterministic Parsing — Final Audit, Natura 0.5.1

**Date:** 2026-12-06
**Purpose:** state exactly which verification level has been reached, so that no level is reported as another.

---

## 1. The four levels, defined

| Level | Claim it makes | How it is established |
|---|---|---|
| **L1 — Structural closure** | every nonterminal is defined, every production is reachable, the entry chain reaches `EOF`, the eight statement categories have productions, and no production consumes a line boundary twice | `tools/check_grammar.ps1`, checks [1]–[11] |
| **L2 — Unique derivation** | every accepted token sequence has at most one parse tree (S-673) | no left recursion, no unit cycle, every FIRST overlap resolved, **and** a proof or exhaustive check that no other ambiguity exists |
| **L3 — Parser implementation verification** | a specific parser implements the grammar and the §7 rules, and passes the fixtures | a parser, run against `Parse_Tree_Conformance_Tests.md` and the conformance suite |
| **L4 — Runtime verification** | the parser's output executes with the specified semantics | a compiler and runtime, run against the suite |

---

## 2. What this round reached

### L1 — reached

| Check | Result |
|---|---|
| Productions | 175 |
| Undefined nonterminals | 0 |
| Duplicate definitions | 0 |
| Unreachable from `program` | 0 |
| `program` reaches `EOF` | yes |
| Statement categories reachable | 8 of 8 |
| Unbalanced parentheses | 0 |
| Body-clause confinement | 0 |
| Double line-boundary consumption | 0 |
| Statement line-termination | 0 |
| Continuation annotations | 0 annotated, 0 contradictions |

### L2 — partially reached, **not** reached overall

| Required for L2 | Status |
|---|---|
| No left recursion | **yes** — analyzer `[L]` = 0 (was 1) |
| No unit-production cycle | **yes** — analyzer `[U]` cycles = 0 |
| Every FIRST overlap resolved by a stated rule | **yes** — 136 pairs reported (135 genuine + 1 `hex` tool false positive), 22 §7.1 rows, one per production (21 language productions + `hex`) |
| Operator precedence and associativity stated | **yes** — S-448 … S-452, S-708; nine trees in `Operator_Precedence_Table.md` |
| Type-expression precedence stated | **yes** — S-708 (was unstated) |
| Continuation decided and consistent | **yes** — S-144, S-710; check [11] |
| Variant rewrite terminating and idempotent | **yes** for termination and the V-006 hole; **confluence only asserted** |
| **No other ambiguity exists** | **not established** — FIRST analysis is necessary, not sufficient; no exhaustive search or proof |
| **Every accepted sequence has one tree** | **not established** — S-673 remains open |

**L2 verdict: the necessary conditions are met and the known defects are fixed; the sufficiency condition is
not met.** Calling this "deterministic parsing proven" would be false.

### L3 — not started

No parser exists. The fixtures in `Parse_Tree_Conformance_Tests.md` (20 positive, 6 negative, 5 boundary cases,
17 rewrite rows) and the 169 conformance tests are **unexecuted expectations**.

### L4 — not started

No compiler and no runtime exist.

---

## 3. Defects fixed this round

| Defect | Class | Evidence it was real |
|---|---|---|
| `typeExpr` left recursion | L2 blocker | analyzer `[L]`: `typeExpr -> typeExpr` |
| `elementType` double derivation | L2 | two trees for `optional T` |
| `bound = expr` absorbing `and` | L2 | two trees for `between 1 and 2 and 3` |
| `converted to typeExpr` vs `or` | L2 | two trees for `x converted to A or B` |
| `is a typeExpr` vs `or` | L2 | two trees for `x is a A or B` |
| `either` nesting | L2 | three trees for `either A or B or C` |
| V-006 non-idempotence | rewrite | `Run the task X` → `Run the task the task X` |
| `List` in tier 1 | tier | competed with `collection` |
| `⟦CONT⟧` declared and unused | L1/L2 | zero occurrences in productions |
| 14 variants without an equivalence test | S-677 | registry/suite bijection check |

---

## 4. Verification actually executed

| Check | Command | Result |
|---|---|---|
| Grammar closure, checks [1]–[11] | `tools/check_grammar.ps1` | 175 productions, every check 0, exit 0 |
| Grammar analysis | `tools/analyze_grammar.ps1` | 171 productions analysed (175 defined; `letter`, `zoneName`, `effectPhrase`, `descBlock` excluded), 0 left recursion, 0 unit cycles, 136 FIRST overlaps listed (135 genuine + 1 `hex` tool false positive), exit 0 |
| Variant registry | `tools/check_registry.ps1` | 25 entries, 0 problems, exit 0 |
| Tool regression | `tools/test_grammar_checker.ps1` | 8/8 cases (C1…C8), exit 0 |
| Registry build | `tools/build_registry.ps1` | 137 + 574 rules, 3 withdrawn, reproducible |
| Rule numbering | script | S-01 … S-711, 0 gaps, 0 duplicates |
| Examples | manual audit | 313/313 attributable lines derive |

Everything above is a **static or textual** check. None is a parser run.

---

## 5. Final matrix

| Acceptance item | Status |
|---|---|
| Grammar Structural Closure | **Pass** |
| Unique Derivation (S-673) | **Not established** — necessary conditions met, sufficiency not shown |
| Parser Implementation Verification | **Not assessed** — no parser |
| Runtime Verification | **Not assessed** — no runtime |
| Normative Consistency | **Pass** — spec, grammar, registry, reference, examples, tests and logs agree |
| Example Grammar Conformance | **Pass** — 313/313 derivable |
| Static Tooling | **Pass, scoped** — three checkers with negative tests; EBNF subset stated; 4 `{m,n}` productions excluded and listed |

---

## 6. Conclusion

The audit found and fixed every defect that **made** a single parse impossible or made the registry
non-idempotent. It established, mechanically, the properties that static analysis can establish: no left
recursion, no unit cycle, and an explicit rule for every FIRST overlap.

It did **not** prove S-673. FIRST-set analysis cannot rule out an ambiguity that depends on deeper context, and
nothing was executed. The honest statement is:

> Natura 0.5.1 has a structurally closed grammar with no left recursion, no unit cycle, stated precedence and
> associativity for every operator including type expressions, a line-level continuation rule, an idempotent
> variant registry, and a stated resolution for every known FIRST overlap. It does not yet have a proof of unique
> derivation, a parser, or a runtime.

The next step is a parser that implements §7 and §7.1 and is measured against the fixtures; only then can L3, and
the sufficiency half of L2, be claimed.
