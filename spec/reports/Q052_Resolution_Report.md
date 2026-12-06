# Natura 0.5.1 — Q-052 Resolution Report

**Date:** 2026-12-06
**Decision:** D-P28, Option C — approved by the user on 2026-12-06.
**Status:** Resolved. The `nothing`/`nullLit` ambiguity is closed by a stated rule (S-712, R-42), not a grammar
change. The accepted string set is unchanged.

---

## 1. The ambiguity

`cmpRhs` has two alternatives that both derive the token `nothing`:

```
cmpRhs = ... | 'present' | 'missing' | 'nothing' | addExpr
```

- **Alternative A:** `cmpRhs → 'nothing'` — the **Null state test** (S-287: `the ⟨p⟩ is nothing`).
- **Alternative B:** `cmpRhs → addExpr → ... → nullLit → 'nothing'` — the **null literal value** (S-164).

Both are valid derivations of `nothing` in `cmpRhs` position, with different semantics. This is a genuine
two-tree ambiguity (S-673 violation).

## 2. The resolution (Option C)

**Normative rule (S-712):**

> A bare `nothing` in any position that accepts `cmpRhs` — `cmpRhs` itself, `conditionPhrase`,
> `elementPredicate`, `isStmt`, and `queryExpr` — is the Null state test (S-287), never a null literal value
> (S-164). A null literal comparison is written with explicit equality: `is equal to nothing`. In `pattern`
> position, `nothing` is the explicit null pattern (S-396), never the `literal → nullLit` path.

This is a **stated rule**, not a grammar change. The accepted string set is unchanged; one of two readings is
chosen and stated.

## 3. Audit of all six affected positions

### 3.1 `cmpRhs` — resolved by S-712

| | |
|---|---|
| Competing derivations | (1) `cmpRhs → 'nothing'` (Null test); (2) `cmpRhs → addExpr → nullLit → 'nothing'` (null literal) |
| Selected interpretation | Bare `nothing` → Null state test (S-287) |
| Normative rule | S-712, §7.1 `cmpRhs` row |
| Revised grammar admits multiple derivations? | **No** — the `addExpr` branch for bare `nothing` is excluded by the rule |
| Minimal positive test | `the value is nothing` → Null state test (T-216) |
| Negative/regression test | `the value is equal to nothing` → null literal comparison (S-164) |

### 3.2 `conditionPhrase` — resolved by S-712

| | |
|---|---|
| Competing derivations | (1) `expr → nullLit → 'nothing'` (null literal); (2) `cmpRhs → 'nothing'` (Null test); (3) `cmpRhs → addExpr → nullLit → 'nothing'` (null literal) |
| Selected interpretation | Bare `nothing` → `cmpRhs → 'nothing'` (Null state test, S-287) |
| Normative rule | S-712, §7.1 `cmpRhs` row (applies because `conditionPhrase` accepts `cmpRhs`) |
| Revised grammar admits multiple derivations? | **No** — the `expr` and `cmpRhs → addExpr` branches for bare `nothing` are excluded |
| Minimal positive test | `How many values are nothing.` (T-217) |
| Negative/regression test | `How many values are equal to nothing.` → null literal comparison |

### 3.3 `elementPredicate` — resolved by S-712

| | |
|---|---|
| Competing derivations | (1) `expr → nullLit → 'nothing'`; (2) `(is\|are) cmpRhs → 'nothing'` (Null test); (3) `(is\|are) cmpRhs → addExpr → nullLit → 'nothing'` |
| Selected interpretation | Bare `nothing` → `(is\|are) cmpRhs → 'nothing'` (Null state test, S-287) |
| Normative rule | S-712, §7.1 `cmpRhs` row |
| Revised grammar admits multiple derivations? | **No** |
| Minimal positive test | `Find all values whose is nothing.` (T-218) |
| Negative/regression test | `Find all values whose is equal to nothing.` |

### 3.4 `isStmt` — resolved by S-712

| | |
|---|---|
| Competing derivations | (1) `cmpRhs → 'nothing'` (Null test); (2) `cmpRhs → addExpr → nullLit → 'nothing'` (null literal) |
| Selected interpretation | Bare `nothing` → Null state test (S-287) |
| Normative rule | S-712, §7.1 `cmpRhs` row |
| Revised grammar admits multiple derivations? | **No** |
| Minimal positive test | `Is the value nothing.` (T-219) |
| Negative/regression test | `Is the value equal to nothing.` |

### 3.5 `queryExpr` — resolved by S-712

| | |
|---|---|
| Competing derivations | (1) `cmpRhs → 'nothing'` (Null test); (2) `cmpRhs → addExpr → nullLit → 'nothing'` (null literal) |
| Selected interpretation | Bare `nothing` → Null state test (S-287) |
| Normative rule | S-712, §7.1 `cmpRhs` row |
| Revised grammar admits multiple derivations? | **No** |
| Minimal positive test | `The value whose state is nothing.` (T-220) |
| Negative/regression test | `The value whose state is equal to nothing.` |

### 3.6 `pattern` — resolved by S-712 (S-396)

| | |
|---|---|
| Competing derivations | (1) `pattern → 'nothing'` (explicit null pattern); (2) `pattern → literal → nullLit → 'nothing'` (null literal pattern) |
| Selected interpretation | `nothing` → explicit null pattern (S-396) |
| Normative rule | S-712, §7.1 `pattern` row; S-396 states `nothing` is an independent pattern form |
| Revised grammar admits multiple derivations? | **No** — the `literal → nullLit` path for `nothing` is excluded |
| Minimal positive test | `Match the value against: when nothing` (T-221) |
| Negative/regression test | `Match the value against: when nothing` must have ONE parse tree |

**Note:** `pattern` is **not** a Null-state testing position, so Option C's rule does not apply directly. It needs
its own rule, which S-396 already supports (`nothing` is an independent pattern form). This is recorded as part
of S-712.

## 4. Verification of `is equal to nothing`

`is equal to nothing` is derivable in the **five comparison positions** under the existing grammar. `pattern` is
**not** a comparison position — pattern matching is governed by S-396, and `is equal to nothing` is not a
pattern form.

| Position | Derivation |
|---|---|
| `cmpExpr` | `addExpr(x) cmpOp('is equal to') addExpr(nothing)` |
| `cmpRhs` | `'equal' 'to' addExpr(nothing)` |
| `isStmt` | `'is' expr cmpRhs → 'equal' 'to' addExpr(nothing)` |
| `conditionPhrase` | `cmpRhs → 'equal' 'to' addExpr(nothing)` |
| `elementPredicate` | `(is\|are) cmpRhs → 'equal' 'to' addExpr(nothing)` |
| `queryExpr` | `(is\|are) cmpRhs → 'equal' 'to' addExpr(nothing)` |

**No grammar change is needed** for the explicit equality form. It is already derivable via `cmpOp`'s
`'is' 'equal' 'to'` and `cmpRhs`'s `'equal' 'to' addExpr`. The `pattern` position is excluded from this
verification: a null pattern is written `nothing` (S-396), not `is equal to nothing`.

## 5. Before-and-after derivation evidence

### Before (Q-052 open)

For `the value is nothing` in `cmpRhs` position:

```
cmpRhs → 'nothing'                          (Null state test, S-287)
cmpRhs → addExpr → nullLit → 'nothing'      (null literal value, S-164)
```

Two derivations, different semantics. **Ambiguous.**

### After (S-712)

For `the value is nothing` in `cmpRhs` position:

```
cmpRhs → 'nothing'                          (Null state test, S-287)  ← the only reading
```

The `addExpr → nullLit` path for bare `nothing` is excluded by S-712. **One derivation.**

For `the value is equal to nothing`:

```
cmpRhs → 'equal' 'to' addExpr → nullLit → 'nothing'   (null literal comparison, S-164)
```

One derivation. **Unambiguous.**

## 6. What this does and does not establish

**Establishes:** the `nothing`/`nullLit` ambiguity is resolved in all six affected positions. Bare `nothing` has
one intended interpretation (Null state test / explicit null pattern); explicit equality against the Null
literal has one valid interpretation. No competing valid parse tree remains in the affected cases.

**Does NOT establish:** that the entire grammar is unambiguous. S-673 remains **not proven**. This correction
closes one ambiguity class; other ambiguities may exist and are not excluded by this correction alone.

## 7. Normative artifacts updated

| Artifact | Change |
|---|---|
| `Natura_Formal_Grammar.md` §7.1 | Added `cmpRhs` and `pattern` rows |
| `Natura_Formal_Grammar.md` expression note 7 | Extended to all `cmpRhs`-accepting positions |
| `Natura_Language_Specification_0.5.md` | Added S-712 |
| `Semantic_Rules_Registry.md` | Added S-712, R-42; count 574 → 575 |
| `Conformance_Test_Suite.md` | Added T-216 … T-221 (Part XXIX) |
| `DESIGN_DECISION_LOG.md` | Added D-106 |
| `OPEN_QUESTIONS_REGISTER.md` | Q-052 resolved |

## 8. Verification run

| Check | Result |
|---|---|
| `tools/check_grammar.ps1` | 175 productions, checks [1]–[11] all 0, exit 0 |
| `tools/analyze_grammar.ps1` | 0 left recursion, 0 unit cycles, 136 FIRST overlaps (unchanged — grammar productions unchanged) |
| `tools/check_registry.ps1` | 25 entries, 0 problems |

The grammar productions are unchanged (only §7.1 documentation rows and note 7 were edited), so the analyzer's
counts are unchanged. The resolution is a stated rule, not a grammar change.