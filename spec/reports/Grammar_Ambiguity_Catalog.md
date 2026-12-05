# Grammar Ambiguity Catalog — Natura 0.5.1

Every item the Deterministic Parsing audit found, with its minimal reproduction, the competing readings, the
risk, and its final state. **Status** is one of `FIXED` (grammar or rule changed), `STATED` (a §7 rule already
resolved it and the rule is now auditable), or `TOOL` (a false positive in the analyzer, not a grammar defect).

The evidence tool is `tools/analyze_grammar.ps1`; its FIRST-overlap output is what the §7.1 table is keyed to.

---

## A-01 — `typeExpr` was directly left-recursive

| Field | Value |
|---|---|
| Production | `typeExpr` |
| Minimal input | `Integer or Text or Boolean` |
| Readings | (1) `(Integer or Text) or Boolean`; (2) `Integer or (Text or Boolean)` |
| Risk | **High.** Left recursion alone breaks recursive-descent parsing; two readings mean no single tree. It was the only left-recursive production in the grammar. |
| Fix | Layered the production: `typeExpr = atomType ('or' atomType)*`, `atomType` carries `optional` and the article. Union is left-associative (S-708, R-38). |
| Final state | **FIXED.** Analyzer left-recursion cycles: 1 → 0. |

## A-02 — `elementType` had two derivations

| Field | Value |
|---|---|
| Production | `elementType`, `typeExpr` |
| Minimal input | `a collection of optional Text` |
| Readings | (1) `elementType → 'optional' typeExpr`; (2) `elementType → typeExpr → 'optional' typeExpr` |
| Risk | Medium. Same string, two trees. Harmless semantically but breaks S-673. |
| Fix | Deleted `elementType`; `collectionType` uses `typeExpr` directly, since `optional T` is an `atomType`. |
| Final state | **FIXED.** |

## A-03 — a `bound` accepted a logical `and`

| Field | Value |
|---|---|
| Production | `constraint`, `elementConstraint` via `bound = expr` |
| Minimal input | `A Score is an Integer between 1 and 2 and 3.` |
| Readings | (1) `between 1 and 2`, then a dangling `and 3`; (2) `between (1 and 2) and 3`; (3) `between 1 and (2 and 3)` |
| Risk | **High.** Backtracking-dependent tree; contradicts S-451, which already requires parentheses for a logical `and` inside a bound. |
| Fix | `bound = addExpr`. `and` is not an `addExpr` operator, so a bound cannot absorb the logical conjunction; a parenthesised Boolean bound is still an `atomType → primary`. (R-38, S-708.) |
| Final state | **FIXED.** The accepted set matches what S-451 already required. |

## A-04 — `converted to` and `is a` competed with `or`

| Field | Value |
|---|---|
| Production | `postfix`, `cmpOp` |
| Minimal input | `the value converted to Integer or 0` / `x is a Integer or y is 2` |
| Readings | (1) conversion/kind-test target is `Integer` and `or` is logical; (2) target is `Integer or 0` / `Integer or y…` |
| Risk | **High.** Genuine two-tree strings. |
| Fix | Both take `atomType` instead of `typeExpr`, so the `or` always belongs to the expression level; a union target is parenthesised (S-708, T-212, T-213). |
| Final state | **FIXED.** |

## A-05 — `either … or …` nested with `or`

| Field | Value |
|---|---|
| Production | `typeExpr` |
| Minimal input | `either Integer or Text or Boolean` |
| Readings | (1) union `{Integer, Text, Boolean}`; (2) `either Integer or (Text or Boolean)`; (3) `(either Integer or Text) or Boolean` |
| Risk | Medium. Same set in every reading, but three trees. |
| Fix | `either` is a flat prefix of the union layer and does not nest (S-708). |
| Final state | **FIXED.** |

## A-06 — `If the attempt fails` vs a name called `the attempt`

| Field | Value |
|---|---|
| Production | `ifStmt` (two alternatives) |
| Minimal input | `If the attempt fails` |
| Readings | (1) attempt test; (2) ordinary condition on a declared name `the attempt` |
| Risk | **High** if unresolved: two different meanings. |
| Resolution | §7 row: the attempt-test alternative is taken; `the attempt` is the `Try` outcome, not a name (S-309, S-565). |
| Final state | **STATED** (pre-existing rule, now keyed in §7.1). |

## A-07 — `in parallel` vs a collection named `parallel`

| Field | Value |
|---|---|
| Production | `iterationStmt` |
| Minimal input | `For each x in parallel` |
| Readings | (1) collection named `parallel`; (2) missing collection plus the modifier `in parallel` |
| Risk | Medium. The second reading is not a well-formed statement anyway (no collection), but a greedy parser could commit to it. |
| Resolution | §7.1: `in parallel` is a modifier only when at least one token has been consumed as the collection; otherwise `parallel` is the collection name. |
| Final state | **STATED.** |

## A-08 — eleven `cmpOp` alternatives share `is`

| Field | Value |
|---|---|
| Production | `cmpOp` |
| Minimal input | `x is not the same as y` |
| Readings | several prefixes (`is not …` splits into `not equal to` / `not the same as`) |
| Risk | Low. No two listed spellings share a prefix that is itself a complete spelling, so longest match is decisive. |
| Resolution | §7.1: longest listed spelling, 1–4 tokens. |
| Final state | **STATED.** |

## A-09 — nine `aggregateExpr` alternatives share `the`

| Field | Value |
|---|---|
| Production | `aggregateExpr` |
| Minimal input | `the first element of the scores` |
| Readings | `the ⟨NAME⟩ of postfix` vs `the first element of …` vs `the elements of … from position …` |
| Risk | Low–medium. Note 6 already says the longer production wins. |
| Resolution | §7.1 extends note 6 with the ordered list. |
| Final state | **STATED.** |

## A-10 — `varDecl` type-vs-value

| Field | Value |
|---|---|
| Production | `varDecl` (6 alternatives) |
| Minimal input | `The total is Integer.` |
| Readings | typed declaration with no initialiser, or inferred declaration from a name `Integer` |
| Risk | Medium. |
| Resolution | §7 row (existed) + §7.1: `X` is a type when it names a declared or built-in type, a value otherwise; `, initially` forces the typed form. |
| Final state | **STATED.** |

## A-11 — `⟨NAME⟩` vs `⟨NAME⟩'s ⟨NAME⟩`, and `the ⟨NAME⟩` vs `the ⟨NAME⟩ of postfix`

| Field | Value |
|---|---|
| Production | `primary` |
| Minimal input | `Tom's score` / `the score of Tom` |
| Risk | Low. Longest match over a declared symbol (S-154, note 6). |
| Resolution | §7 rows (existed) + §7.1. |
| Final state | **STATED.** |

## A-12 — parameter: named vs anonymous

| Field | Value |
|---|---|
| Production | `param` |
| Minimal input | `a nickname, which is Text` vs `a collection of Integers` |
| Risk | Medium. Both start `a ⟨words⟩`. |
| Resolution | §7.1: named iff `, which is` or `in ⟨unit⟩` follows. |
| Final state | **STATED.** |

## A-13 — `Store all …`

| Field | Value |
|---|---|
| Production | `binding` |
| Minimal input | `Store all scores as the result.` |
| Risk | Low. A name beginning with `all`. |
| Resolution | §7 row (existed): filtering binding; a name beginning with `all` is referenced without it. |
| Final state | **STATED.** |

## A-14 — `remove every …` vs `remove ⟨value⟩ from …`

| Field | Value |
|---|---|
| Production | `mutation` |
| Risk | Low. `every` cannot begin an expression. |
| Resolution | §7.1. |
| Final state | **STATED.** |

## A-15 — `every ⟨NAME⟩ in ⟨C⟩` vs `every ⟨Type⟩`

| Field | Value |
|---|---|
| Production | `quantifiedCondition` |
| Risk | Low–medium. Presence of `in` decides. |
| Resolution | §7.1. |
| Final state | **STATED.** |

## A-16 — `hex` FIRST overlap (analyzer false positive)

| Field | Value |
|---|---|
| Production | `hex` — the digit and letter ranges |
| Cause | The tool reads `'0'..'9'` as two terminals. |
| Final state | **TOOL.** Listed so the analyzer's count can be reconciled; no grammar change. |

## A-17 — V-006 was not idempotent

| Field | Value |
|---|---|
| Production | Registry entry V-006 |
| Minimal input | `Run the task Calculate the average with [1, 2].` (already canonical) |
| Readings | (1) unchanged; (2) rewritten to `Run the task the task …` if `⟨name⟩` absorbs `the task …` |
| Risk | **High.** Non-terminating growth on re-application; violates §0.5 idempotence. |
| Fix | Pattern excludes `⟨name⟩` beginning with `the task`; §0 now states one-pass application (S-711, R-41). |
| Final state | **FIXED.** Checked by `tools/check_registry.ps1` check [5]. |

## A-18 — `List` in tier 1

| Field | Value |
|---|---|
| Production | `collectionType` |
| Minimal input | `a List of Integers` |
| Risk | Medium. `List` competed with `collection` at the same position, and it is a V-011 spelling, so tier 1 accepted a tier-2 form. |
| Fix | Removed `List` from `collectionType`; V-011 still rewrites it (R-40). |
| Final state | **FIXED** (tier), residual noted for the other tier-2 surfaces. |

## A-19 — `⟦CONT⟧` declared but unused

| Field | Value |
|---|---|
| Production | none |
| Cause | S-144 required an annotation on every non-terminating production; no production carried it, because continuation is decided at the line boundary. |
| Risk | Medium. A rule that describes a mechanism the grammar does not use is untestable and misleads an implementer. |
| Fix | S-144 and S-710 state that continuation is line-level; check [11] fails if a production both carries `⟦CONT⟧` and ends in `NEWLINE`. |
| Final state | **FIXED.** |

---

## Summary

| Status | Count | Items |
|---|---|---|
| FIXED | 9 | A-01, A-02, A-03, A-04, A-05, A-17, A-18, A-19 (and A-05 with A-01) |
| STATED | 9 | A-06 … A-15 |
| TOOL | 1 | A-16 |

| Risk at discovery | Count |
|---|---|
| High | 5 (A-01, A-03, A-04, A-06, A-17) |
| Medium | 10 |
| Low | 4 |

No item remains open. The distinction that matters: **FIXED** items had more than one derivation and now have
one; **STATED** items always had one reading under a written rule, and the rule is now keyed to the analyzer's
output so a future omission is visible.
