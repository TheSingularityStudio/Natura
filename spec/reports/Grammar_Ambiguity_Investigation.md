# Natura 0.5.1 — Grammar Ambiguity Investigation

**Date:** 2026-12-06
**Phase:** 2 (Determinism Investigation) — executed.
**Status:** Complete. One genuine ambiguity class found (the `nothing`/`nullLit` collision). See
`Parser_Phase_2_Report.md` for the full analysis.

---

## 1. Objective

Determine whether every accepted Natura 0.5.1 token sequence has at most one parse tree. If not provable,
report the proven range, the unproven range, known counterexamples, and the ambiguity types not yet excluded.

## 2. Known state (from the frozen baseline)

| Property | Value |
|---|---|
| Left recursion | 0 (proven) |
| Unit-production cycles | 0 (proven) |
| FIRST overlaps reported | 136 (135 genuine + 1 `hex` tool false positive) |
| §7.1 resolution rows | 22 (21 language productions + `hex`) |
| Nullable productions | 4 (`paramMods`, `textChar`, `comment`, `docComment`) |
| `{m,n}` productions excluded from analysis | 4 (`escape`, `dateLit`, `timeLit`, `instantLit`) |
| Variant confluence (arbitrary text) | asserted, not proven |

## 3. Investigation areas

### 3.1 FOLLOW-set conflicts

Compute FOLLOW for every nonterminal. Check whether a production's FIRST set intersects the FOLLOW set of a
preceding nullable item (nullable-driven ambiguity), and whether two productions at the same position can begin
with the same token in a way §7.1 does not resolve.

### 3.2 Nullable-driven ambiguity

For each nullable production, check whether an optional item's FIRST set intersects the FOLLOW set of the item
that follows it. A non-empty intersection means the sequence is derivable in two ways.

### 3.3 Cross-production ambiguity

Focus on the expression ladder and the `the`-prefixed families:

- `primary` (14 alternatives)
- `aggregateExpr` (9 alternatives)
- `collectionExpr` (6 alternatives)
- `timeExpr` (3 alternatives)
- `queryExpr` (4 alternatives)
- `cmpExpr` (4 alternatives)
- `typeExpr` / `atomType`

### 3.4 Variant confluence

- Pattern overlap analysis.
- Canonical output collision analysis.
- Order dependence analysis.
- Idempotence tests.
- Negative tests.

## 4. Known counterexamples (all fixed or stated)

A-01 … A-19 in `Grammar_Ambiguity_Catalog.md`. All are FIXED (9) or STATED (9) or TOOL (1). None remains open.

## 5. Proven vs unproven

| Claim | Status |
|---|---|
| No left recursion | **Proven** |
| No unit cycle | **Proven** |
| Every known FIRST overlap has a stated rule | **Proven** (for the modelled subset) |
| No FOLLOW conflict | **Not established** |
| No nullable-driven ambiguity | **Not established** |
| No cross-production ambiguity | **Not established** |
| Unique derivation (S-673) | **Not proven** |

## 6. Method

1. Extend the analyzer (or add a C# tool) to compute FOLLOW sets and nullable-driven conflicts.
2. Run against the frozen grammar.
3. Cross-check against §7.1.
4. Report proven/unproven ranges.
5. Do not lower the proof standard.

## 7. Deliverable

This document and `Parser_Phase_2_Report.md` are the full investigation. The `nothing`/`nullLit` ambiguity is
the one genuine counterexample to S-673 found.

## 8. Result

| Claim | Status |
|---|---|
| No left recursion | **Proven** |
| No unit cycle | **Proven** |
| No nullable-driven FOLLOW conflict | **Structurally verified** (modelled subset) |
| Every known FIRST overlap has a stated rule | **Structurally verified** (modelled subset) |
| No cross-production ambiguity | **NOT established** — the `nothing`/`nullLit` collision is a counterexample |
| Unique derivation (S-673) | **NOT proven** |