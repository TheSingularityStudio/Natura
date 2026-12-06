# Natura 0.5.1 — Parser Phase 2 Report (Determinism Investigation)

**Date:** 2026-12-06
**Phase:** 2 (Determinism Investigation) — executed.
**Status:** Investigation complete. One genuine ambiguity class found (the `nothing`/`nullLit` collision),
affecting six positions. S-673 remains **not proven**; the new finding is a **defect** that must be resolved
before S-673 can be claimed.

---

## 1. What was executed

| Investigation | Tool / method | Result |
|---|---|---|
| FIRST/FOLLOW analysis | `tools/analyze_first_follow.ps1` (new) | 171 productions analysed; 4 nullable; 0 nullable-driven FOLLOW conflicts; 47 cross-production FIRST conflicts |
| Nullable-production analysis | `tools/analyze_first_follow.ps1` | 4 nullable (`paramMods`, `textChar`, `comment`, `docComment`); 0 nullable-driven conflicts |
| Cross-production ambiguity | manual + `analyze_first_follow.ps1` | 47 token families; most resolved by position; **1 genuine ambiguity class found** |
| Registry overlap / confluence | `tools/check_registry.ps1` + manual | 25/25 bijection; confluence asserted, not proven |
| All 175 productions | `check_grammar.ps1` + `analyze_grammar.ps1` | 175 defined, 171 analysed, 4 excluded |
| Bounded repetition (`escape`, `dateLit`, `timeLit`, `instantLit`) | manual | `{m,n}` not modelled by the analyzer; no ambiguity found by inspection |
| S-142/S-143 line-boundary rules | manual | Consistent; four states distinguished (see Phase 1 A3) |
| §7.1 decision procedures vs actual conflicts | manual | 22 rows cover the 21 language productions + `hex`; **`cmpRhs`, `conditionPhrase`, `elementPredicate`, `pattern` are NOT in §7.1** |

---

## 2. The genuine ambiguity: `nothing` vs `nullLit`

### 2.1 Root cause

`cmpRhs` has two alternatives that both derive the token `nothing`:

```
cmpRhs = ... | 'present' | 'missing' | 'nothing' | addExpr
```

- **Alternative A:** `cmpRhs → 'nothing'` — the **Null state test** (S-287: `the ⟨p⟩ is nothing`).
- **Alternative B:** `cmpRhs → addExpr → mulExpr → unaryExpr → postfix → primary → literal → nullLit → 'nothing'`
  — the **null literal value** (S-164: `nothing` is the null literal).

Both are valid derivations of the same token sequence `nothing` in `cmpRhs` position. They are **semantically
different**: A tests the binding state (Null), B is a value (the null literal). This is a genuine two-tree
ambiguity.

### 2.2 Why the analyzer missed it

The analyzer's FIRST sets use **nonterminal names** for `expr`'s literal path (`nullLit`) but **terminal names**
for `cmpRhs`'s direct branch (`'nothing'`). The overlap is invisible because the two paths use different token
representations. `cmpRhs` is also **not in §7.1**, so no stated rule resolves it.

### 2.3 Affected positions

| Position | Production | Derivations of `nothing` | Minimal repro |
|---|---|---|---|
| `cmpRhs` | `cmpRhs` | 2 (Null test, null literal) | `the score whose value is nothing` |
| `conditionPhrase` | `conditionPhrase = expr \| cmpRhs \| ...` | 3 (expr→nullLit, cmpRhs→'nothing', cmpRhs→addExpr→nullLit) | `How many scores are nothing.` |
| `elementPredicate` | `elementPredicate = expr \| (is\|are) cmpRhs \| ...` | 3 (same) | `Find all scores whose is nothing.` |
| `isStmt` | `isStmt = 'is' expr cmpRhs` | 2 (cmpRhs→'nothing', cmpRhs→addExpr→nullLit) | `Is the score nothing.` |
| `queryExpr` | `queryExpr = 'the' NAME 'whose' NAME (is\|are) cmpRhs` | 2 (same) | `The score whose value is nothing.` |
| `pattern` | `pattern = literal \| NAME \| (a\|an) typeExpr \| 'nothing'` | 2 (explicit 'nothing', literal→nullLit) | `Match x against: when nothing` |

### 2.4 Is it resolved by any existing rule?

**No.** The grammar's expression note 7 says:

> "In that one position a bare `present`, `missing`, or `nothing` is the presence test, **not a name reference**."

This resolves `nothing` vs **NAME** (a declared name called `nothing`), but **not** `nothing` vs **nullLit**
(the null literal value). The two are different collisions. Note 7 addresses the first; the second is
unaddressed.

### 2.5 Severity

**Defect.** This is a genuine S-673 violation: one token sequence, two (or three) parse trees, different
semantics. It is not a FIRST-overlap candidate that a stated rule resolves — it is an actual ambiguity.

---

## 3. Other findings

### 3.1 Cross-production FIRST conflicts (47) — mostly resolved by position

The analyzer reports 47 token families where a token begins more than one production. Analysis shows most are
resolved by **position** (statement head vs expression vs type), not by ambiguity:

- `the` (23 productions): statement-position (`varDecl`, `constantDecl`, `cacheDirective`, ...) vs
  expression-position (`aggregateExpr`, `timeExpr`, `primary`, ...). Separated by the line dispatcher.
- `an` (10), `a` (12), `NAME` (13): declaration heads vs expression/type positions. Separated by position.
- `is` (4): `conditionPhrase`, `elementPredicate`, `cmpOp`, `isStmt` — separated by position and by the
  following token.
- `not` (2): `cmpRhs`, `notExpr` — `not` is a unary operator in `notExpr`; in `cmpRhs` it only appears as part
  of `not equal to`. Resolved by the following token.
- `find` (2): `queryExpr`, `findStmt` — statement vs expression position.
- `matchExpr` (2): `primary`, `controlStmt` — statement vs expression position.

**None of these is a genuine ambiguity** except the `nothing`/`nullLit` class in §2. They are position-resolved
or token-resolved.

### 3.2 Nullable-driven FOLLOW conflicts — 0

The analyzer found **0** nullable-driven FOLLOW conflicts. The 4 nullable productions (`paramMods`, `textChar`,
`comment`, `docComment`) do not create a situation where an optional item's FIRST intersects the FOLLOW of the
following item. This is a **structurally verified** property (within the modelled subset).

### 3.3 Bounded repetition (`{m,n}`) — no ambiguity found

`escape`, `dateLit`, `timeLit`, `instantLit` use `{m,n}` counts. The analyzer does not model them. Manual
inspection found no ambiguity: each is a fixed-shape literal with a single derivation. This is a **design
target** (the analyzer's subset limitation is recorded, not a defect).

### 3.4 Variant confluence — asserted, not proven

`check_registry.ps1` confirms 25/25 bijection, idempotence guard, and order. Confluence for arbitrary text is
**asserted, not proven** (as the audit and Phase 1 state). No new confluence defect found.

### 3.5 S-142/S-143 — consistent

The four line-boundary states are distinguished (Phase 1 A3). S-143 (termination wins, no re-parse) is
preserved. No defect found.

---

## 4. Proven vs unproven

| Property | Status | Evidence |
|---|---|---|
| No left recursion | **Proven** | `analyze_grammar.ps1` `[L]` = 0 |
| No unit-production cycle | **Proven** | `analyze_grammar.ps1` `[U]` cycles = 0 |
| No nullable-driven FOLLOW conflict | **Structurally verified** (modelled subset) | `analyze_first_follow.ps1` = 0 |
| Every known FIRST overlap has a stated rule | **Structurally verified** (modelled subset) | §7.1, 22 rows |
| Cross-production conflicts resolved by position | **Structurally verified** (by inspection) | §3.1 |
| **`nothing`/`nullLit` ambiguity resolved** | **NOT established — defect** | §2 |
| Variant confluence (arbitrary text) | **Asserted, not proven** | registry §0 |
| Unique derivation (S-673) | **NOT proven** | §2 defect + no parser |

---

## 5. The `nothing`/`nullLit` defect — recommended correction

The defect is that `cmpRhs`'s `'nothing'` branch and its `addExpr` branch both derive `nothing`. The fix must
make the two readings distinguishable. Options:

| Option | Change | Effect |
|---|---|---|
| **A. Remove `'nothing'` from `cmpRhs`** | `cmpRhs` loses the `'nothing'` terminal; `nothing` is only a null literal via `addExpr` | `the p is nothing` becomes a null-literal comparison, not a Null state test. **Changes semantics** (S-287's Null test would need another spelling). |
| **B. Remove `addExpr` from `cmpRhs`'s plain-value branch** | `cmpRhs`'s `addExpr` branch is restricted to non-null values | `nothing` is only the Null test. **Changes semantics** (a null literal comparison would need `is equal to nothing`). |
| **C. Add a stated rule** | A §7.1 row for `cmpRhs`: "a bare `nothing` is the Null state test; a null literal is written `is equal to nothing`" | **No grammar change**; resolves the ambiguity by rule. Consistent with note 7's approach. |

**Recommendation: Option C.** It is the minimal change, consistent with the existing note 7 approach (a bare
`nothing` is the presence/Null test, not a value), and requires no grammar or semantics change. It must be
recorded as a §7.1 row and a conformance test.

**Approved by the user on 2026-12-06 (D-P28).** The resolution is: a bare `nothing` in `cmpRhs` position is the
Null state test (S-287); a null literal value is written `is equal to nothing`. This is a stated rule, not a
grammar change. It must be recorded as a §7.1 row for `cmpRhs` and a conformance test before Phase 3.

**Implemented (S-712, R-42, D-106).** The resolution is recorded as S-712, a §7.1 row for `cmpRhs` and `pattern`,
and conformance tests T-216 … T-221. `pattern` needed its own rule (S-396 supports it) because it is not a
Null-state testing position. See `Q052_Resolution_Report.md` for the full audit of all six positions.

---

## 6. Conclusion

Phase 2 found **one genuine ambiguity class** — the `nothing`/`nullLit` collision — affecting six positions
(`cmpRhs`, `conditionPhrase`, `elementPredicate`, `isStmt`, `queryExpr`, `pattern`). It was a **defect**: one
token sequence, two or three parse trees, different semantics. It was missed by the FIRST analysis because the
analyzer uses different token representations for the two paths, and `cmpRhs`/`conditionPhrase`/
`elementPredicate`/`pattern` are not in §7.1.

**The defect is now resolved** (S-712, R-42, D-106, approved D-P28 Option C). Bare `nothing` in any
`cmpRhs`-accepting position is the Null state test (S-287); a null literal comparison is `is equal to nothing`
(S-164); in `pattern` position, `nothing` is the explicit null pattern (S-396). All six positions audited; no
competing valid parse tree remains. See `Q052_Resolution_Report.md`.

**S-673 is STILL NOT proven.** The necessary conditions (no left recursion, no unit cycle, no nullable-driven
FOLLOW conflict, every known FIRST overlap resolved, the `nothing`/`nullLit` ambiguity closed) are met, but the
sufficiency condition is **not** met — no exhaustive proof or parser run exists. Closing one ambiguity class does
not prove the whole grammar unambiguous.

**Phase 3 (implementation) may begin** after the Q-052 correction is independently checked and the Phase 2
findings are reconciled. The `nothing`/`nullLit` defect is resolved; S-673 remains open and is not claimed.