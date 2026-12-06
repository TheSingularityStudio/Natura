# Deterministic Parsing — Independent Review, Natura 0.5.1

**Date:** 2026-12-06
**Reviewer role:** independent verification of the Deterministic Parsing Audit (0.5.1).
**Method:** read the actual grammar, registry, specification, conformance suite, audit reports and tools; re-ran
`tools/check_grammar.ps1`, `tools/analyze_grammar.ps1`, `tools/check_registry.ps1` and
`tools/test_grammar_checker.ps1`; cross-checked every numeric claim against the files and tool output. No file was
modified.

**Verdict in one line:** the audit's *structural* claims reproduce, but the *determinism* claim (S-673) is
correctly **not** made, and three numeric statements in the reports do not match the tools. The grammar is
structurally closed and free of left recursion and unit cycles; unique derivation is **not established**; no
parser exists.

---

## 0. What was verified, and how

| Claim | Tool / source | Result |
|---|---|---|
| 175 productions | `check_grammar.ps1` | **Confirmed** — 175 collected, 0 undefined, 0 duplicate, 0 unreachable, `program` reaches `EOF`, 8/8 categories, 0 unbalanced, 0 clause problems, 0 double newline, 0 line-termination problems, 0 `⟦CONT⟧` contradictions. (The analyzer analyses 171 of these; see §8.1.) |
| 0 left-recursive cycles | `analyze_grammar.ps1` `[L]` | **Confirmed** — 0. |
| 0 unit-production cycles | `analyze_grammar.ps1` `[U]` | **Confirmed** — 0 cycles (124 unit productions are indirection, not defects). |
| 136 FIRST overlaps | `analyze_grammar.ps1` `[F]` | **Confirmed** — 136 pairs reported. |
| 22 §7.1 rows | grammar §7.1 | **Confirmed** — 22 rows, one per production. |
| 25/25 variant equivalence tests | `check_registry.ps1` + suite §93 | **Confirmed** — 25 registry entries, 25 `T-Vnnn` tests, bijection exact. |
| 8/8 grammar checker tests | `test_grammar_checker.ps1` | **Confirmed** — 8 cases (C1…C8) pass. |
| 313/313 examples derivable | `Example_Grammar_Conformance_Audit.md` | **Confirmed as a static reading** — 313 attributable lines, 313 derive, 0 not derivable. Not a compilation. |

**Discrepancies found (details in §8):**

1. `analyze_grammar.ps1` analyses **171** productions, not 175. Three productions (`letter`, `zoneName`,
   `effectPhrase`) tokenise to zero tokens and are skipped; `descBlock` is a template and is skipped. The audit
   report's "Productions reviewed 175 (all)" is imprecise.
2. `Deterministic_Parsing_Final_Audit.md` §4 states the tool regression as **7/7** cases; the tool actually runs
   and passes **8/8** (C1…C8).
3. Of the 136 FIRST overlaps, **one** (`hex`, A-16) is a tool false positive, not a language production. The
   audit report's "22 rows covering 22 productions" includes `hex`; the real language productions with overlaps
   are 21.

---

## 1. A — FIRST/FOLLOW and ambiguity analysis

### A.1 — Are the 136 overlaps real? — **Confirmed with limitation**

The analyzer enumerates 136 pairs across 22 productions. Re-running it reproduces exactly 136. The distribution
matches the report: `cmpOp` 55, `aggregateExpr` 28, `varDecl` 15, others 38.

**Limitation:** one of the 22 productions is `hex`, which the analyzer reads as `'0'..'9'` (two terminals) and
`'a'..'f'`. This is a tool artefact (A-16, correctly labelled `TOOL`), not a grammar defect. The genuine
language productions with FIRST overlaps are 21, and the genuine overlap count is 135. The report's "136" is the
tool's count, which is reproducible but includes one false positive.

### A.2 — Does every overlap have a unique, normalised resolution? — **Confirmed with limitation**

§7.1 has 22 rows, one per production the analyzer reports. Each row names a resolution and a lookahead. The
resolutions are stated rules, not parser habits: longest listed spelling (`cmpOp`), longer production wins
(`aggregateExpr`, `collectionExpr`, `timeExpr`, `queryExpr`, `primary`), presence of a following token decides
(`param`, `changeTrigger`, `binding`, `creation`, `relationshipMember`, `quantifiedCondition`, `paramSection`,
`mutation`, `iterationStmt`, `atomType`, `ifStmt`, `replaceTarget`), and type-vs-value by declaration discovery
(`varDecl`).

**Limitation:** the resolutions are *stated*, not *proved sufficient*. §7.1's own note says an unlisted overlap
is a defect, but the table is keyed to the analyzer's output, which is itself a heuristic over an EBNF subset.
The analyzer does not model `{m,n}` counts (4 productions excluded: `escape`, `dateLit`, `timeLit`,
`instantLit`), so an overlap inside those productions would be invisible. The report records this as residual
issue 3; it is honest but means "every overlap has a rule" is true only for the modelled subset.

### A.3 — Any rule that depends only on parser implementation habit? — **Confirmed (none found)**

No §7.1 resolution is phrased as "the parser should try X then Y". Each is a stated decision (longest match,
longer production, following-token test). The one place a habit could creep in is `varDecl`'s type-vs-value
choice, which depends on declaration discovery (S-220, S-221) — that is a semantic rule, not a parser habit, and
it is stated. **However**, see A.5: the *absence* of a FOLLOW-set analysis means a habit could hide in a case
FIRST analysis cannot see.

### A.4 — Are FOLLOW-set conflicts missed? — **Not established**

The audit performs FIRST-set analysis only. There is **no FOLLOW-set analysis** anywhere in the grammar, the
reports, or the tools (grep for `FOLLOW`/`follow set` returns nothing). For a recursive-descent parser this is
less acute than for LR, but it is not vacuous:

- `cmpExpr` has four alternatives all beginning `addExpr`. The §7.1 rule is "parse one `addExpr`; if the next
  token is not `is`, the comparison is the operand itself." This is a *decision after parsing one operand*, which
  is exactly the kind of rule that needs a FOLLOW-set argument to be sound: what if `addExpr` itself can end in a
  way that is also a valid start of a continuation? The analyzer does not compute this.
- `primary` has `⟨NAME⟩` and `⟨NAME⟩ '''s ⟨NAME⟩` sharing FIRST. The rule "longest name followed by `'s`" is
  sound only if `'s` cannot be part of a longer name under S-154. That is asserted, not computed.

**Verdict:** the audit does not claim FOLLOW-set completeness, and it does not need to for the claims it makes.
But the review question "is a FOLLOW-set conflict missed?" cannot be answered from the evidence; it is
**not established** either way.

### A.5 — Can two parse trees arise without a FIRST-set conflict? — **Not established**

FIRST-set analysis is necessary, not sufficient. The audit says this itself (§9: "FIRST analysis cannot see all
ambiguities"). Two concrete classes are unexamined:

1. **Nullable-driven ambiguity.** Four productions are nullable (`paramMods`, `textChar`, `comment`,
   `docComment`). A nullable alternative can make a sequence derivable in two ways (take the optional, or skip
   it and let the following item absorb the token). The analyzer's `Get-First` treats `?`/`*` as "may be empty"
   but does not compute the *follow* of the nullable item, so a conflict of the form "optional X followed by Y,
   where FIRST(Y) ∩ FIRST(X) ≠ ∅" is not detected.
2. **Nested expressions and multi-level alternatives.** `expr` → `condExpr` → `orExpr` → `andExpr` → `notExpr`
   → `cmpExpr` → `addExpr` → `mulExpr` → `unaryExpr` → `postfix` → `primary`. The analyzer computes FIRST per
   production, but a token can be in the FIRST set of a *different* production at a different level (e.g. `the`
   is in FIRST of `aggregateExpr`, `collectionExpr`, `timeExpr`, `queryExpr`, `primary`). The §7.1 rules resolve
   the *known* collisions, but the analyzer does not prove that no *cross-production* collision exists that is
   not a FIRST overlap of one production.

**Verdict:** the audit is honest that this is open. It is **not established** that no two-tree derivation
exists. This is the correct reading of S-673.

---

## 2. B — LL(k) ≤ 4 basis

### B.1 — Distinguish the three levels — **Confirmed with limitation**

| Level | What the evidence supports | Status |
|---|---|---|
| **Proven maximum lookahead** | Nothing. The analyzer computes FIRST sets, not LL(k) tables. It does not prove that k tokens suffice for any production. | **Not established** |
| **Observed maximum lookahead** | §7.1's Lookahead column: `cmpOp` 1–4, `aggregateExpr` 2–3, `varDecl` 2–3, `collectionExpr` 2–4, `ifStmt` 3, `relationshipMember` 3, `paramSection` 3, others 1–2. Max observed = **4**. | **Confirmed** (as an observation) |
| **Recommended k** | Audit §8: "hand-written recursive descent with ordered alternatives and bounded lookahead (LL(k), k ≤ 4)". | **Confirmed** (as a recommendation) |

**The audit does not claim k ≤ 4 is proven.** §8 says "Recommended", and §9 says "A parser would follow these
rules — Not assessed." The Final Audit correctly places this under L2 "not reached". So the recommendation is
sound as a design target, but it must not be read as a theorem. **Confirmed with limitation** — the limitation
being that "k ≤ 4" is an observed bound on the *known* overlaps, not a bound on all possible token sequences.

### B.2 — Does the recursive-descent architecture hold? — **Confirmed with limitation**

The grammar is line-oriented, has explicit `NEWLINE`, no left recursion, and a layered expression ladder. A
hand-written recursive-descent parser with ordered alternatives is a reasonable fit. The two genuine
complications are correctly identified:

- `⟨NAME⟩` resolution is context-sensitive (S-154) and needs the declaration set mid-parse. This rules out a
  pure parser generator. **Confirmed.**
- The §7.1 rules are *ordered-choice* rules. A PEG would implement them, but the audit's point — that every
  choice is written down rather than hidden — is well taken. **Confirmed.**

**Limitation:** the architecture is *recommended*, not *validated*. No parser exists, so "recursive descent
follows these rules" is untested. The Final Audit's L3 is "not started", which is correct.

---

## 3. C — Variant rewrite

### C.1 — Overlap matching — **Confirmed with limitation**

The registry has 25 entries, ids unique and ascending, 5 columns each, rule references resolve, test references
resolve, and the variant↔test bijection is exact (25/25). `check_registry.ps1` passes all 5 checks.

**Limitation:** "no two entries match one line" (S-194) is **asserted, not proved**. The audit says so itself
(§7: "asserted per entry and tested for the 25 known entries, not proved for arbitrary text"). The equivalence
tests are normative expectations, not executions.

### C.2 — Rule-order dependence — **Confirmed**

Entries are applied in ascending `V` order, first match wins. This is stated in §0.2 and §0.6 and checked by
`check_registry.ps1` [1]. Because order is fixed and first-match-wins, order dependence is *defined*, not a
defect. **Confirmed.**

### C.3 — Termination — **Confirmed**

One pass over a finite line, no entry re-applied. §0.6 states one-pass; S-711 states it normatively. A rewrite
cannot loop because each entry is applied at most once. **Confirmed.**

### C.4 — Idempotence — **Confirmed**

V-006 was the only non-idempotent entry. Its pattern now excludes a `⟨name⟩` beginning with `the task`, so
`Run the task X with …` is canonical and left alone. `check_registry.ps1` [5] verifies the guard. The other 24
canonical forms contain no token the registry rewrites (checked by reading each canonical column). **Confirmed.**

### C.5 — Confluence (order-independence) — **Not proven (correctly marked)**

The audit explicitly marks confluence as **Not proven** (§7). This is the honest statement. It follows from
"no two entries match one line", which is asserted for the 25 known entries and not proved for arbitrary text.
**Confirmed with limitation** — the limitation being that the audit does not overclaim; it says "asserted, not
proven".

### C.6 — Different rewrite paths give the same canonical text — **Not established**

Because confluence is not proven, "different rewrite paths give the same canonical text" is **not established**.
The audit does not claim it. This is a genuine gap to close before S-673 can be claimed, but it is correctly
flagged.

---

## 4. D — Continuation

### D.1 — S-142 / S-144 / S-145 / S-146 consistency with the grammar — **Confirmed**

- S-142 (termination preference): a newline terminates when a complete statement is recognisable; continuation
  only when termination is grammatically impossible.
- S-144 (declared continuation): no production carries `⟦CONT⟧` in 0.5.1. The grammar §0 states this; the
  analyzer and `check_grammar.ps1` [11] confirm 0 annotated productions, 0 contradictions.
- S-145 (description blocks and structural continuation): a trailing `:`, `,`, unclosed bracket, or binary
  operator continues; a continuation opener on the next line continues.
- S-146 (continuation openers, closed set): 16 words (`and`, `or`, `beginning`, `starting`, `increasing`,
  `decreasing`, `sorted`, `ordered`, `which`, `whose`, `where`, `containing`, `including`, `excluding`,
  `unless`, `by`, `from`). The grammar §6 lists exactly these 16.

The grammar's §0 prose and S-710 agree: continuation is decided at the line boundary, not per production.
`check_grammar.ps1` [11] fails if a production both carries `⟦CONT⟧` and ends in `NEWLINE`; it reports 0.
**Confirmed.**

### D.2 — Logical-line termination — **Confirmed**

`check_grammar.ps1` [10] verifies every statement form (`transition`, `binding`, `fact`, `queryStmt`,
`actionStmt`, `directive`, `controlStmt`) necessarily ends exactly one logical line. 0 problems. **Confirmed.**

### D.3 — Operator continuation — **Confirmed**

A trailing binary operator makes termination grammatically impossible (no right operand), so S-142 forces
continuation. Minimal positive case: `The total is the price plus` ⏎ `the tax.` (T-215, B-01). **Confirmed.**

### D.4 — Bracket-internal newline — **Confirmed**

An unclosed `(` `[` `{` continues (S-145). The grammar's `collectionLit` and `argList` use brackets; a newline
inside them is a continuation. No production carries `⟦CONT⟧`, so the boundary rule alone decides. **Confirmed.**

### D.5 — Comments and EOF — **Confirmed**

Comments are removed before lexing (lexical note 1, S-147); a comment-only line is insignificant and never
continues or terminates. EOF terminates any open construct only if it is closed; an unclosed control construct is
`UnclosedStructure`. `check_grammar.ps1` [3] confirms `program` reaches `EOF`. **Confirmed.**

### D.6 — Minimal positive and negative cases — **Confirmed**

| Case | Behaviour | Basis |
|---|---|---|
| `The total is the price plus` ⏎ `the tax.` | **continues** (positive) | trailing binary operator (S-145, T-215) |
| `The total is 10.` ⏎ `The tax is 2.` | **two statements** (negative) | first line terminates (S-142, B-02) |
| `Store the students who passed as the passing students` ⏎ `and the failures as the failing students.` | **continues** (positive) | next line begins with `and`, a continuation opener (S-146, B-03) |
| `The total is the price plus` ⏎ `# comment` ⏎ `the tax.` | **continues** (positive) | comment removed before lexing (S-147, B-04) |

**Confirmed.** The negative case (B-02) is the correct minimal negative: a completed statement does not
continue.

### D.7 — S-142's "can be recognised" is a semantic description, not an algorithm — **Requires architectural decision**

S-142 says a newline terminates "whenever a complete statement can be recognised". This is a *property*, not a
procedure. An implementation must decide how to test "can be recognised" without committing to a reading that
later fails. The audit's §7 algorithm says: parse the selected production; if the line cannot reduce, take a
continuation; if two reductions are possible at a newline, the terminating one wins, and if that leads to a
later failure the program is rejected rather than re-parsed (S-143). This is a coherent strategy, but it
requires the parser to *detect* "two reductions are possible", which is exactly the LL(k) question in §2. The
audit does not specify the mechanism (backtracking? lookahead? a decision table?). **This is an architectural
decision for the Parser stage, not a defect in the audit.**

---

## 5. E — Conformance tests T-209 … T-215

### E.1 — T-209 — **Confirmed**

`Integer or Text or Boolean` as a union, read `(Integer or Text) or Boolean`. The grammar's `typeExpr =
atomType ('or' atomType)*` is left-associative and flat, so the reading is the only one. The test's expectation
(`accept`) matches the grammar. The semantic note (union is a set, so tree shape does not change the type) is
consistent with S-524.

### E.2 — T-210 — **Confirmed**

`an optional Integer or a Text` read `(optional Integer) or Text`. `optional` is inside `atomType`, which binds
tighter than `or`. The grammar gives exactly this. The test's rejection of the alternative reading
(`optional (Integer or Text)`) is correct: `optional` takes one `atomType`, and `Integer or Text` is not an
`atomType` without parentheses.

### E.3 — T-211 — **Confirmed**

`the value is an Integer or the flag is true` read `(the value is an Integer) or (the flag is true)`. `cmpOp`'s
`is a` alternative takes one `atomType` (S-708), so `or` is logical. The grammar gives exactly this. The test
matches.

### E.4 — T-212 — **Confirmed**

`the value is a (Integer or Text)` — the parentheses make the kind test apply to the whole union. `atomType`
includes `'(' typeExpr ')'`, so this derives. The test matches.

### E.5 — T-213 — **Confirmed**

`the raw converted to Integer or 0` read `(the raw converted to Integer) or 0`. `postfix`'s `converted to`
alternative takes one `atomType` (S-530, S-708). The grammar gives exactly this. The test matches.

### E.6 — T-214 — **Confirmed with limitation**

`A Score is an Integer between 1 and 2 and 3.` — `bound = addExpr`, and `and` is not an `addExpr` operator, so
`between 1 and 2` is the constraint and the trailing `and 3` has no production. The test expects
`reject : UnclassifiableStatement`.

**Limitation:** the *error code* is arguable. The line's head `A` does match `aliasDecl`'s head; the failure is
a *trailing token* after a complete production, not "no production matches the head". The grammar's §7
Rejections table has no `UnexpectedToken` code, so `UnclassifiableStatement` is the closest available, but it is
not a precise description of the failure. This is a diagnostic-precision question, not a determinism defect. It
should be revisited when the parser defines its diagnostic taxonomy.

### E.7 — T-215 — **Confirmed**

`The total is the price plus` ⏎ `the tax.` — a trailing binary operator cannot terminate, so it continues
(S-145, S-710). The test matches. No production carries `⟦CONT⟧`, and the boundary rule alone decides.

### E.8 — Test descriptions vs actual semantics — **Confirmed (no mismatch found)**

Each of T-209…T-215's description, source, and expectation is consistent with the grammar as written and with
S-708/S-709/S-710/S-711. No test asserts a reading the grammar does not give, and no test's expectation
contradicts its description.

---

## 6. Extra checks — numeric claims

| Claim | Evidence | Verdict |
|---|---|---|
| 175 productions | `check_grammar.ps1` reports 175. | **Confirmed** (as the checker's count). |
| 0 left-recursive cycles | `analyze_grammar.ps1` `[L]` = 0. | **Confirmed.** |
| 0 unit-production cycles | `analyze_grammar.ps1` `[U]` cycles = 0. | **Confirmed.** |
| 136 FIRST overlaps all have a rule | `analyze_grammar.ps1` `[F]` = 136; §7.1 has 22 rows. | **Confirmed with limitation** — 1 of the 136 (`hex`) is a tool false positive; the genuine language count is 135 across 21 productions. |
| 25/25 variant equivalence tests | `check_registry.ps1` [3] + suite §93: 25/25 bijection. | **Confirmed.** |
| 8/8 grammar checker tests | `test_grammar_checker.ps1` runs C1…C8, all pass. | **Confirmed** (the tool runs 8; see §8.2 for the report's 7/7). |
| 313/313 examples derivable | `Example_Grammar_Conformance_Audit.md`: 313/313. | **Confirmed as a static reading** — not a compilation. |

---

## 7. Findings summary

| # | Finding | Status |
|---|---|---|
| 1 | 175 productions, 0 left recursion, 0 unit cycles, 8/8 categories, closure checks pass | **Confirmed** |
| 2 | 136 FIRST overlaps reproduced; §7.1 has 22 rows, one per production | **Confirmed** |
| 3 | 1 of the 136 overlaps (`hex`) is a tool false positive; genuine count is 135 across 21 productions | **Confirmed with limitation** |
| 4 | `analyze_grammar.ps1` analyses 171 productions, not 175 (3 zero-token productions + `descBlock` skipped) | **Confirmed with limitation** |
| 5 | `Deterministic_Parsing_Final_Audit.md` §4 says "7/7" checker cases; the tool runs 8/8 | **Defect** (documentation) |
| 6 | No FOLLOW-set analysis anywhere; FOLLOW conflicts not examined | **Not established** |
| 7 | Two-tree derivations without a FIRST conflict (nullable-driven, cross-production) not ruled out | **Not established** |
| 8 | LL(k) ≤ 4 is a recommendation, not a proof; observed max lookahead is 4 | **Confirmed with limitation** |
| 9 | Variant confluence (order-independence) is asserted, not proven | **Not proven** (correctly marked) |
| 10 | V-006 idempotence fixed; guard verified | **Confirmed** |
| 11 | Continuation S-142/S-144/S-145/S-146 consistent with grammar; minimal +/− cases verified | **Confirmed** |
| 12 | S-142's "can be recognised" needs an implementation mechanism (backtracking / lookahead / decision table) | **Requires architectural decision** |
| 13 | T-209…T-215 each match the grammar; no description/semantics mismatch | **Confirmed** |
| 14 | T-214's error code `UnclassifiableStatement` is imprecise for a trailing-token failure | **Confirmed with limitation** |
| 15 | S-673 remains unproven; no parser exists | **Confirmed** (the audit is honest) |

---

## 8. Defects and discrepancies

### 8.1 — Analyzer analyses 171, not 175 (report imprecision)

`analyze_grammar.ps1` skips `letter`, `zoneName`, `effectPhrase` (zero tokens after normalisation) and
`descBlock` (template). It reports "Productions analysed: 171". The audit report §1 says "Productions reviewed
175 (all)". The 175 figure is `check_grammar.ps1`'s count; the analyzer's is 171. **This is a documentation
imprecision, not a grammar defect** — the 4 skipped productions are not analysable by the tool's EBNF subset and
the report's residual issue 3 acknowledges the `{m,n}` blindness. But the claim "175 (all)" should say "175
defined, 171 analysed".

### 8.2 — Final Audit says 7/7 checker cases; the tool runs 8/8

`Deterministic_Parsing_Final_Audit.md` §4: "Tool regression | `tools/test_grammar_checker.ps1` | 7/7 cases, exit
0". The tool actually runs **8** cases (C1…C8) and reports "RESULT: 8 checker cases behaved as expected". The
"7/7" is stale. **Documentation defect.**

### 8.3 — `hex` counted as a production with an overlap

§7.1 lists `hex` as a row with resolution "Not a language production: the analyzer reads `'0'..'9'` as two
terminals. Recorded as a tool false positive." This is correct and honest, but it means the headline "136 FIRST
overlaps, 22 rows covering 22 productions" overstates the language surface by one production and one overlap.
The genuine figures are 21 productions and 135 overlaps.

---

## 9. Conclusion

### 9.1 — Can the 0.5.1 specification candidate be frozen?

**Yes, with conditions.** The grammar is structurally closed, free of left recursion and unit cycles, has a
stated precedence and associativity for every operator including type expressions, a line-level continuation
rule, an idempotent variant registry, and a stated resolution for every known FIRST overlap. These are the
necessary conditions for a deterministic parser, and they are reproduced. The conditions are:

1. The three documentation discrepancies (§8.1, §8.2, §8.3) should be corrected before the freeze is announced,
   so the record matches the tools.
2. The freeze must be stated as "structurally closed, necessary conditions met" — **not** as "deterministic
   parsing proven". S-673 is not established.

### 9.2 — Can the project enter Parser Architecture & Reference Implementation?

**Yes, as a design phase.** The recommended architecture (hand-written recursive descent, ordered alternatives,
bounded lookahead, separate longest-match name resolver) is a sound fit for the grammar's shape. The Final
Audit's L3 (parser implementation verification) is correctly "not started". Entering the parser phase is
appropriate **provided** the phase's first deliverable is a parser that is measured against
`Parse_Tree_Conformance_Tests.md` and the conformance suite, and that the parser's behaviour is compared to the
§7/§7.1 rules rather than assumed to follow them.

### 9.3 — What must be fixed first?

1. **Documentation discrepancies** (§8.1, §8.2, §8.3): align the reports with the tools. These are cheap and
   prevent the record from being read as stronger than it is.
2. **T-214's error code** (§7.14): decide whether `UnclassifiableStatement` is the right code for a
   trailing-token failure, or whether the parser's diagnostic taxonomy needs an `UnexpectedToken`-style code.
   This is a diagnostic-precision decision, not a determinism blocker.

### 9.4 — What can wait until the Parser stage?

1. **FOLLOW-set analysis** (§7.6): compute FOLLOW sets and check for conflicts the FIRST analysis cannot see.
   This is part of the L2 sufficiency argument and belongs with the parser.
2. **Nullable-driven and cross-production ambiguity** (§7.7): an exhaustive or proof-based check that no
   two-tree derivation exists. This is the core of S-673 and cannot be done by FIRST analysis alone.
3. **Variant confluence proof** (§7.9): prove (or test exhaustively) that no two entries match one line for
   arbitrary text, not just the 25 known entries.
4. **S-142's implementation mechanism** (§7.12): decide how "can be recognised" is tested (backtracking,
   lookahead, or a decision table). This is an architectural decision for the parser.
5. **LL(k) bound proof** (§7.8): if the parser needs a formal bound, prove it; otherwise keep "k ≤ 4" as an
   observed recommendation.

### 9.5 — Can S-673 be claimed as proven?

**No.** S-673 is **not proven** and the audit does not claim it. The Final Audit's L2 verdict — necessary
conditions met, sufficiency not shown — is the correct and honest statement. The independent review confirms
this. S-673 remains open, exactly as the audit and the grammar's §0 state.

---

## 10. What this review does not establish

- It does **not** prove unique derivation (S-673). No parser was run; no exhaustive ambiguity search was
  performed.
- It does **not** validate the recommended architecture. No parser exists.
- It does **not** prove variant confluence for arbitrary text.
- It does **not** compute FOLLOW sets or check FOLLOW conflicts.
- It does **not** verify that the 313 examples *compile*; it verifies they *derive* under a static reading.

These are the honest limits of a static review, and they are the same limits the audit itself declares.
