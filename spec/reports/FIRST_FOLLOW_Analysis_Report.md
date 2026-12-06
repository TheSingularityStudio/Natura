# Natura 0.5.1 — FIRST/FOLLOW Analysis Report

**Date:** 2026-12-06
**Phase:** 2 (Determinism Investigation) — executed.
**Status:** Complete. The analysis was run with `tools/analyze_first_follow.ps1`. One genuine ambiguity class
found (the `nothing`/`nullLit` collision); see `Parser_Phase_2_Report.md` §2.

---

## 1. Current state

The existing `tools/analyze_grammar.ps1` computes:

- `[N]` nullable productions (4: `paramMods`, `textChar`, `comment`, `docComment`).
- `[L]` left recursion (0).
- `[U]` unit productions (124) and unit cycles (0).
- `[F]` FIRST-set overlaps within one production (136 reported; 135 genuine + 1 `hex` tool false positive).

It does **not** compute:

- FOLLOW sets.
- LL(k) tables.
- Cross-production FIRST conflicts.
- Nullable-driven ambiguity.
- The `{m,n}` productions (4 excluded: `escape`, `dateLit`, `timeLit`, `instantLit`).

## 2. Coverage

| Production set | Count | Analysed by current tool? |
|---|---|---|
| Productions defined | 175 | — |
| Productions analysed | 171 | Yes |
| `letter`, `zoneName`, `effectPhrase` | 3 | No — zero tokens after normalization |
| `descBlock` | 1 | No — production template, not a nonterminal |
| `escape`, `dateLit`, `timeLit`, `instantLit` | 4 | Partially — `{m,n}` counts not modelled |

## 3. What Phase 2 will compute

### 3.1 Full FIRST/FOLLOW

- Compute FIRST and FOLLOW for every nonterminal over the modelled EBNF subset.
- Report every production whose FIRST set is not disjoint from a following context (FOLLOW conflict).
- Report cross-production FIRST conflicts (a token in FIRST of two different productions at the same position).

### 3.2 Nullable-driven ambiguity

For each nullable production, check whether an optional item's FIRST set intersects the FOLLOW set of the item
that follows it. A non-empty intersection means the sequence is derivable in two ways (take the optional, or
skip it and let the following item absorb the token).

### 3.3 Cross-production ambiguity

Focus on the expression ladder and the `the`-prefixed families:

- `primary` (14 alternatives)
- `aggregateExpr` (9 alternatives)
- `collectionExpr` (6 alternatives)
- `timeExpr` (3 alternatives)
- `queryExpr` (4 alternatives)
- `cmpExpr` (4 alternatives)
- `typeExpr` / `atomType`

Check whether a token can begin two different productions at the same position in a way the §7.1 rules do not
resolve.

### 3.4 Unique derivation

The goal is to determine whether every accepted token sequence has at most one parse tree. If not provable,
report:

- The proven range.
- The unproven range.
- Known counterexamples (A-01 … A-19, all fixed or stated).
- Ambiguity types not yet excluded.

## 4. What is already known

- No left recursion, no unit cycles (proven by the analyzer).
- Every known FIRST overlap has a stated §7.1 rule (135 genuine + 1 tool false positive).
- The four `{m,n}` productions are excluded from token analysis; an overlap inside them would be invisible.
- Variant confluence for arbitrary text is asserted, not proven.

## 5. What is NOT known (the S-673 gap)

- Whether a FOLLOW conflict exists.
- Whether a nullable-driven ambiguity exists.
- Whether a cross-production ambiguity exists that is not a FIRST overlap of one production.
- Whether the §7.1 rules are sufficient for every token sequence.

These are the exact gaps S-673 names. The analysis will either close them or report them as open.

## 6. Method

1. Extend the analyzer (or add a new tool) to compute FOLLOW sets and nullable-driven conflicts.
2. Run it against the frozen grammar.
3. Cross-check the output against the §7.1 table.
4. Report the proven and unproven ranges.
5. Do not lower the proof standard to make the report pass.

## 7. Deliverable

`Grammar_Ambiguity_Investigation.md` and `Parser_Phase_2_Report.md` — the full investigation, with the
proven/unproven ranges and the `nothing`/`nullLit` counterexample. This is the input to the S-673 decision.

## 8. Result summary

| Property | Result |
|---|---|
| Productions analysed | 171 (of 175 defined) |
| Nullable productions | 4 (`paramMods`, `textChar`, `comment`, `docComment`) |
| Nullable-driven FOLLOW conflicts | **0** |
| Cross-production FIRST conflicts | 47 token families; most resolved by position |
| Genuine ambiguity class | **1** — `nothing`/`nullLit` (6 positions) |
| S-673 | **Not proven** — the `nothing`/`nullLit` ambiguity is a counterexample |