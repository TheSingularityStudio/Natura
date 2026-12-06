# Deterministic Parsing Audit — Natura 0.5.1

**Date:** 2026-12-06
**Baseline:** the Final Normative Acceptance Audit (175 productions, S-138 … S-707, 162 tests).
**Question:** can the canonical grammar give one parse per accepted program, and what must change for that to be
true?

**Answer in one line:** the grammar had exactly one structural defect that made determinism impossible — a
left-recursive `typeExpr` — plus four genuine two-tree ambiguities and one non-idempotent variant. All six are
fixed. 136 FIRST-set overlaps remain, and every one is now resolved by a rule keyed to its production. S-673 is
still **not proven**, and no parser exists.

---

## 1. Scope and method

| Item | Value |
|---|---|
| Productions defined | 175 |
| Productions analysed | 171 (the analyzer's EBNF subset skips `letter`, `zoneName`, `effectPhrase` as zero-token, and `descBlock` as a template) |
| Productions excluded by the analyzer's subset | 4 (`letter`, `zoneName`, `effectPhrase`, `descBlock`) |
| Method | mechanical FIRST/nullable/left-recursion analysis plus manual review of every production's alternatives |
| Tool | `tools/analyze_grammar.ps1` (new) |
| Grammar edits | `typeExpr` layering, `elementType` removal, `bound`, `cmpOp`, `postfix`, `collectionType` |
| Rules added | S-708 … S-711 |
| Revision entries | R-38 … R-41 |
| Tests added | T-209 … T-215 (part XXVIII); 14 equivalence tests restored |
| Examples changed | none — all 313 attributed lines still derive |

The audit proceeded in the order the task requires: inventory, expressions, continuation, variant rewrite,
catalog, strategy, fixes, verification.

---

## 2. Grammar characteristics

**Line-oriented.** A logical line is the unit of parsing (S-141). Declarations, statements and clauses each end
in an explicit `NEWLINE`; the checker proves every statement form consumes exactly one (check [10]). No
production is left-recursive after the fix, so the grammar is suitable for recursive descent.

**Layered expressions.** Nine precedence levels (S-448) with explicit associativity; level 6 non-associative.
The ladder in §5 is a direct transcription, so precedence is not inferred — it is in the productions.

**Context-sensitive names.** `⟨NAME⟩` is matched by longest-resolving-prefix against a symbol table (S-154). This
is not context-free and no parser generator handles it; it needs a hand-written matcher with access to the
declaration set. That is the single strongest argument for recursive descent over a generator.

**Closed word sets with contextual matching.** Reserved heads (S-156) dispatch the line; contextual words
(S-157) act as operators only where the grammar permits. Dispatch by first word is therefore part of the
grammar, not an implementation detail.

**Variant pre-pass.** Tier 2 rewrites one line at a time before parsing (S-193), first match in `V` order.

---

## 3. Structural defects found and fixed

| # | Defect | Evidence | Fix |
|---|---|---|---|
| 1 | `typeExpr` directly left-recursive | analyzer `[L]`: `typeExpr -> typeExpr` | layered `typeExpr = atomType ('or' atomType)*` |
| 2 | `elementType` had two derivations for `optional T` | manual + FIRST | removed; `collectionType` takes `typeExpr` |
| 3 | `bound = expr` let a bound absorb a logical `and` | counterexample `between 1 and 2 and 3` | `bound = addExpr` |
| 4 | `converted to typeExpr` competed with `or` | counterexample `x converted to A or B` | target is `atomType` |
| 5 | `is a typeExpr` competed with `or` | counterexample `x is a A or B` | target is `atomType` |
| 6 | V-006 non-idempotent | `Run the task X` → `Run the task the task X` | pattern excludes `the task`; one pass stated |

Full records, minimal inputs and candidate trees are in `Grammar_Ambiguity_Catalog.md` (A-01 … A-19).

---

## 4. Ambiguity analysis

`tools/analyze_grammar.ps1` reports 136 FIRST-set overlaps across 22 productions. One of those 22 is `hex`, a
tool false positive (the analyzer reads `'0'..'9'` as two terminals), so the genuine language count is **135
pairs across 21 productions**. The distribution is dominated by
three families:

| Production | Pairs | Nature |
|---|---|---|
| `cmpOp` | 55 | eleven spellings all starting `is` |
| `aggregateExpr` | 28 | nine forms all starting `the` |
| `varDecl` | 15 | six forms all starting `the` |
| others (19 productions) | 38 | prefixes distinguished within 1–4 tokens |

**None is a genuine ambiguity.** Each is a common prefix whose continuations differ, and §7.1 now names the
resolving rule and the lookahead for every one. The distinction that matters for S-673:

- A FIRST overlap is **necessary but not sufficient** for ambiguity. Two alternatives can share a first token and
  still be disjoint (different second tokens), as all 136 are.
- Two alternatives that share a first token and cannot be separated by lookahead **are** ambiguous. That class was
  A-01 … A-05, and it is now empty.

The analyzer's raw output is the audit trail; §7.1 is keyed to it, so a new production that introduces an overlap
without a row is visible.

---

## 5. Precedence and associativity

Full table and nine parse trees: `Operator_Precedence_Table.md`.

| Level | Operators | Associativity |
|---|---|---|
| 1 | primary | — |
| 2 | `converted to`, `, or nothing` | left |
| 3 | `not`, unary `-`/`negative` | right |
| 4 | `multiplied by`, `divided by`, `quotient`, `remainder` | left |
| 5 | `plus`, `minus`, `followed by` | left |
| 6 | comparisons, `is in`, `is between … and …`, kind test, presence, rule status | non-associative |
| 7 | `and` | left |
| 8 | `or` | left |
| 9 | `… if …, otherwise …` | right |

Type expressions: `optional` tighter than `or`; `or` left; `either` flat; parentheses override (S-708).

The gaps closed here: type-expression precedence was previously **unstated**, and `typeExpr` was left-recursive;
`converted to`/`is a` had no rule separating a union target from the logical `or`.

---

## 6. Continuation

`⟦CONT⟧` appears **zero times in any production** (twice in §0 prose, once in S-144). It was a declared mechanism
the grammar never used.

The rule that actually decides continuation is S-142 with S-145:

1. A newline terminates when a complete statement can be recognised.
2. Continuation is taken only when termination is grammatically impossible.
3. Termination is impossible when: a bracket is unclosed; the line ends with `,`, an opening `:`, or a binary
   operator; or the next line begins with one of the 16 continuation openers (S-146).
4. Blank and comment-only lines are insignificant (S-147) and never continue or terminate.

This is now stated in S-144 and S-710, and check [11] fails if a production both carries `⟦CONT⟧` and ends in
`NEWLINE`. No newline rule was relaxed to remove an ambiguity: the four ambiguities in §3 were fixed in the
productions that created them.

Boundary cases verified by reading:

| Case | Behaviour | Basis |
|---|---|---|
| `The total is the price plus` ⏎ `the tax.` | continues | trailing operator (S-145) |
| `Try to run …` ⏎ `If the attempt fails` | two logical lines | action ends its line (check [10]) |
| `Expect … , otherwise …` spanning lines | one line | trailing comma |
| A comment after a trailing `+` | still continues | comment removed before lexing |
| `Repeat 3 times` ⏎ body | two lines | `times` completes the header |

---

## 7. Variant rewrite

Contract: line-local, ordered, first match, one pass, idempotent, no semantic model (§0 of the registry; S-711).

| Property | Status |
|---|---|
| Termination | **Guaranteed by construction**: one pass over a finite line, no entry re-applied. |
| Uniqueness of order | Entries are applied in ascending `V` order; S-194 and S-677 require no two entries to match one line, checked by the equivalence tests. |
| Idempotence | **Was violated by V-006**; fixed by excluding `the task` from its name. All other canonical forms contain no token the registry rewrites. |
| Confluence (order-independence) | **Not proven.** It follows from "no two entries match one line", which is asserted per entry and tested for the 25 known entries, not proved for arbitrary text. |
| Rewritten text parses | Each canonical column is a canonical form; T-V001 … T-V025 assert variant ≡ canonical IR. Not executed (no compiler). |
| Unregistered text rejected | S-671 tier 3; the rewriter has no fallback. |

New tool `tools/check_registry.ps1` checks ids, ordering, rule references, the variant↔test bijection, the
contract text, and the V-006 guard. It cannot execute the rewriter, so confluence remains **asserted, not
proven**.

The check also found a real gap: **14 of 25 variants had no equivalence test**, which S-677 requires. They were
added to the equivalence table.

---

## 8. Parsing strategy

**Recommended: hand-written recursive descent with ordered alternatives and bounded lookahead (LL(k), k ≤ 4),
plus a separate longest-match name resolver.**

Why not the alternatives:

| Strategy | Why not |
|---|---|
| LL(1) | 136 FIRST overlaps; k = 1 is insufficient for `cmpOp` (up to 4) and several others. |
| LR(1) / LALR(1) | Would work for the context-free part, but `⟨NAME⟩` resolution is context-sensitive (S-154) and needs the symbol table mid-parse. LALR would also introduce conflicts on the prefix families, which the §7 rules resolve more precisely than default conflict resolution. |
| PEG | Equivalent to ordered choice — which is exactly §7 — but it hides conflicts instead of requiring a stated rule. The audit's purpose is the opposite: every choice is written down. |
| Parser generator | The name matcher alone rules it out; a generator would need a hand-written pre-pass and then the grammar would be split across two mechanisms. |

The chosen strategy matches the grammar's actual shape: line dispatch by head word, layered expressions,
explicit NEWLINE, and a name resolver that consults the declaration set.

**No grammar transformation is proposed.** The grammar is already in the form recursive descent needs after the
`typeExpr` fix; no left-recursion elimination, factorisation, or precedence-climbing rewrite is required.

---

## 9. What is proven, and what is not

| Claim | Evidence | Strength |
|---|---|---|
| No left recursion | analyzer `[L]` = 0 | **Proven** for the grammar as written (fixpoint over the "can begin with" graph). |
| No unit-production cycle | analyzer `[U]` = 0 | **Proven** (unit graph). |
| Every FIRST overlap is keyed to a rule | analyzer `[F]` = 136 (135 genuine + 1 `hex` tool false positive), §7.1 has 22 rows covering 22 productions (21 language productions + `hex`) | **Verified by inspection of the mapping.** |
| No two-tree derivations | — | **Not proven.** FIRST analysis cannot see all ambiguities; no parser was run. S-673 open. |
| Examples still derive | manual audit, 313/313 | **Static reading**, not compilation. |
| A parser would follow these rules | — | **Not assessed.** No implementation. |

The gap between "no left recursion and every known overlap resolved" and "unique derivation" is exactly the gap
S-673 names, and it is not closed here.

---

## 10. Residual issues

1. **Tier-1 leakage.** `set`, `increase`/`decrease`, `the P of N`, the symbols `+ - * /`, `run X`, `, whose …`,
   `find any` remain derivable in tier 1 as well as through the registry. They are unambiguous at their position
   (no FIRST overlap, no precedence conflict), so they cannot create two parses; they only blur the tier boundary.
   `List` was removed because it *did* compete. Recorded for a future tier-boundary decision, not fixed here.
2. **Confluence of the registry is asserted, not proven** (§7).
3. **`analyzer`'s `{m,n}` blindness:** four productions use `{1,6}`/`{2}` counts and are excluded from token
   analysis; they are listed on every run.
4. **Q-036, Q-046, Q-047, U-04 unchanged.** None affects parsing.
5. **No parser exists**, so every test in part XXVIII is a normative expectation.

---

## 11. Conclusion

The grammar is now **structurally closed and free of both left recursion and unit cycles**, and every FIRST
overlap is resolved by a stated rule. Six defects that made a single parse impossible — or made the registry
non-idempotent — were fixed with seven tests and four rules. Nothing in the language's accepted surface was
removed except `List`, which the registry still supplies.

**Unique derivation (S-673) is still unproven and is not claimed.** The next step is a parser implementing §7 and
§7.1, whose conformance can then be tested against the fixtures in `Parse_Tree_Conformance_Tests.md`.
