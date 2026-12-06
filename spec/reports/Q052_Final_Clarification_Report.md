# Natura 0.5.1 — Q-052 Final Clarification Report

**Date:** 2026-12-06
**Status:** Addendum to `Q052_Resolution_Report.md`. Clarifies the three levels of uniqueness, the independent
expression branches, the test classification, and the explicit-equality wording. The approved semantics
(D-P28 Option C, S-712) are unchanged.

---

## 1. Three levels of uniqueness

The Q-052 resolution must be stated at the correct level. The original CFG is **not** made unambiguous by
S-712; S-712 defines the **canonical parse relation**.

| Level | What it means | Status of `nothing` in `cmpRhs` position |
|---|---|---|
| **1. Grammar-level derivation uniqueness** | The CFG as written: how many derivations does the grammar admit? | **Two.** `cmpRhs → 'nothing'` and `cmpRhs → addExpr → nullLit → 'nothing'` both derive `nothing`. S-712 does **not** change the CFG. |
| **2. Normative parsing-decision uniqueness** | After applying all mandatory decision procedures (S-451, S-708, S-712, §7.1), how many canonical parses result? | **One.** S-712 selects the `cmpRhs → 'nothing'` reading (Null state test) and excludes the `addExpr → nullLit` reading from the canonical parse relation. |
| **3. Actual parser implementation behavior** | What a concrete parser does. | **Not yet assessed.** No parser exists. The parser must implement S-712's decision procedure; until then this is a normative expectation, not a measured result. |

**The original CFG still contains both derivation paths.** S-712 is a *precedence/exclusion* rule that formally
restricts which derivations constitute valid canonical parses. It does not delete a CFG alternative.

### What does S-673 require?

S-673 states: "The grammar must be unambiguous by construction: no production may have two distinct derivations
for one token sequence. Where the natural-language surface would be ambiguous, the grammar resolves it by a
**stated rule** (S-451), converting a hidden choice into a documented precedence."

S-673's own text establishes that it requires **unique normative parse result after applying the mandatory
decision procedures**, not unique CFG derivation. S-451 is the model: `between … and …`'s `and` belongs to the
operator, excluding the logical-conjunction reading. The CFG for `cmpExpr` still *could* derive the excluded
reading; S-451 makes it non-canonical. S-712 is the same mechanism.

**Therefore:** S-673 requires unique normative parsing. S-712 excludes the alternative derivation from the
canonical parse relation by the same mechanism S-451 uses. This is **not** a redefinition of S-673 — it is the
mechanism S-673 already names.

**If one insisted on unique CFG derivation** (level 1), then the original grammar remains ambiguous, and S-712
does not satisfy that reading. But S-673's own text ("resolves it by a stated rule") shows the intended reading
is level 2. This is recorded so the requirement is not silently redefined.

---

## 2. Independent expression branches

The concern: S-712 is attached to `cmpRhs`. In `conditionPhrase` and `elementPredicate`, the `expr` alternative
is **independent** — it does not pass through `cmpRhs`. A rule on `cmpRhs` must not be assumed to constrain an
independent `expr` alternative without a documented precedence or exclusion rule.

### `conditionPhrase`

```
conditionPhrase = expr | cmpRhs | (is|are) cmpRhs | (has|have) genericRef (...) | (exist|exists) 'in' postfix
```

For a bare `nothing`:

- `expr` branch: `expr → ... → literal → nullLit → 'nothing'` (null literal value, S-164).
- `cmpRhs` branch: `cmpRhs → 'nothing'` (Null state test, S-287).

**Decision procedure (S-712):** in `conditionPhrase` position, a bare `nothing` is parsed as the
`cmpRhs → 'nothing'` reading. The independent `expr → literal → nullLit` reading is **excluded** from the
canonical parse relation. This is an explicit precedence rule: when both `expr` and `cmpRhs` can derive a bare
`nothing`, the `cmpRhs` reading wins.

This is **not** an automatic consequence of the `cmpRhs` rule; it is a separate statement in S-712 that the
`expr` alternative is not taken for a bare `nothing` in a `cmpRhs`-accepting position.

### `elementPredicate`

```
elementPredicate = expr | (is|are) cmpRhs | (has|have) NAME cmpOp addExpr
```

For a bare `nothing`:

- `expr` branch: `expr → ... → nullLit → 'nothing'` (null literal value).
- `(is|are) cmpRhs` branch: `(is|are) cmpRhs → cmpRhs → 'nothing'` (Null state test).

**Decision procedure (S-712):** in `elementPredicate` position, a bare `nothing` is parsed as the
`(is|are) cmpRhs → 'nothing'` reading. The independent `expr → literal → nullLit` reading is excluded.

### `cmpRhs`, `isStmt`, `queryExpr`

These have no independent `expr` alternative at the `nothing` position:

- `cmpRhs`: the two paths are both inside `cmpRhs` (`'nothing'` vs `addExpr → nullLit`). S-712 selects
  `'nothing'`.
- `isStmt = 'is' expr cmpRhs`: the `nothing` is in `cmpRhs`, so S-712 applies directly.
- `queryExpr = 'the' NAME 'whose' NAME (is|are) cmpRhs`: the `nothing` is in `cmpRhs`, so S-712 applies
  directly.

### `pattern`

`pattern` is **not** a `cmpRhs`-accepting position. It is governed by S-396: `nothing` is an independent pattern
form. The `pattern → literal → nullLit` path is excluded by S-712's `pattern` clause, which cites S-396.

---

## 3. Test classification

The six tests are classified by what they assert. All are **normative expected results** until a parser
executes them.

| Test | Position | Classification | Expected AST node |
|---|---|---|---|
| T-216 | `cmpRhs` | acceptance + AST interpretation | `NullStateTest(value)` |
| T-217 | `conditionPhrase` | acceptance + AST interpretation + ambiguity regression | `NullStateTest(value)` |
| T-218 | `elementPredicate` | acceptance + AST interpretation + ambiguity regression | `NullStateTest` |
| T-219 | `isStmt` | acceptance + AST interpretation | `NullStateTest(value)` |
| T-220 | `queryExpr` | acceptance + AST interpretation | `NullStateTest(state)` |
| T-221 | `pattern` | acceptance + AST interpretation + ambiguity regression | `NullPattern` |

**T-221 is NOT a negative test.** The input `Match the value against: when nothing` is **accepted**. The
ambiguity-regression assertion is that it produces exactly **one** canonical parse tree, not that it is
rejected. This is stated explicitly in the test.

**Negative tests** (not yet added as separate cases) would assert rejection of a genuinely invalid form, e.g. a
bare `nothing` where no `cmpRhs`-accepting position exists. None of T-216…T-221 is a negative test.

---

## 4. Explicit-equality wording

The Q-052 report §4 now distinguishes the **five comparison positions** from `pattern`:

- `is equal to nothing` is derivable in `cmpExpr`, `cmpRhs`, `isStmt`, `conditionPhrase`, `elementPredicate`,
  and `queryExpr` (the comparison positions).
- `pattern` is **not** a comparison position. Pattern matching is governed by S-396; a null pattern is written
  `nothing`, not `is equal to nothing`.

The phrase "derivable in all six positions" is corrected to "derivable in the five comparison positions;
`pattern` is governed by S-396".

---

## 5. What is established and what is not

**Established:**
- The `nothing`/`nullLit` ambiguity is resolved at the **normative parsing-decision** level (level 2) in all six
  positions.
- The decision procedure for each position is documented, including the exclusion of the independent `expr`
  branch in `conditionPhrase` and `elementPredicate`.
- `is equal to nothing` is derivable in the five comparison positions; `pattern` is governed by S-396.
- The test classification distinguishes acceptance, AST interpretation, ambiguity regression, and negative
  tests; T-221 is not a negative test.

**Not established:**
- **S-673 is not proven.** The original CFG still contains both derivation paths (level 1). S-712 selects one
  canonical parse (level 2), but no exhaustive proof or parser run establishes that no other ambiguity exists.
- **Parser implementation behavior (level 3) is not assessed.** No parser exists.

**The approved semantics (D-P28 Option C, S-712) are unchanged.** This addendum clarifies the level at which the
resolution operates; it does not alter the semantics.

---

## 6. Phase 3 gate

Phase 3 (Reference Parser implementation) must not begin until:
1. The distinction between grammar-level and normative parse uniqueness is resolved — **done** (§1).
2. The independent expression branches are verified — **done** (§2).
3. The test classification is strengthened — **done** (§3).
4. The explicit-equality wording is corrected — **done** (§4).
5. The independent acceptance review is complete — **pending** (this report is submitted for review).

S-673 remains **not proven** and is not claimed.