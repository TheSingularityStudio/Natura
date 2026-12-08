# Core Test Requirements — Natura 1.0 Core Definition v0.1

**Status:** PROPOSAL. Test requirements derived from the ten original samples plus newly
discovered edge cases. Each requirement maps to a rule in `Semantic_Contract_Proposal.md`.

**Test ID convention:** `CT-<area>-<n>`. Every test must be executable and byte-exact where
the core defines rendering.

---

## 1. Numeric and Arithmetic (P-001, P-004, P-005)

| ID | Source | Expected | Rule |
|---|---|---|---|
| CT-NUM-01 | `Let total be 120 * 3 * 0.9` then `Show total` | `324` | §1.2 rendering trims `.0` |
| CT-NUM-02 | `Let average be 436 / 5` then `Show average` | `87.2` | §1.3 float division |
| CT-NUM-03 | `Let x be 200 * 0.9` then `Show x` | `180` | §1.2 rendering trims `.0` |
| CT-NUM-04 | `Let x be 1 / 0` | execution error | §1.3 division by zero |
| CT-NUM-05 | `Let x be 0.1 + 0.2` then `Show x` | `0.30000000000000004` | §1.2 IEEE-754 (documented, not "fixed") |

## 2. Binding and State (P-004)

| ID | Source | Expected | Rule |
|---|---|---|---|
| CT-STATE-01 | `Let total be 0` then `Set total to 5` then `Show total` | `5` | §2.1 Set reassigns |
| CT-STATE-02 | `Set y to 2` (y unbound) | compile-time error | §2.1 Set on unbound |
| CT-STATE-03 | `Let x be 1` then `Let x be 2` | compile-time error | §2.1 Let on duplicate |
| CT-STATE-04 | P-004 full program | `87.2` | §2.4 loop-carried state |
| CT-STATE-05 | `For each s in []: Set total to total + s` | `total` unchanged | §3.2 empty loop |

## 3. Control Flow (P-002, P-007)

| ID | Source | Expected | Rule |
|---|---|---|---|
| CT-CF-01 | P-002 full program | `Adult` | §3.1 conditional |
| CT-CF-02 | `Let age be 16` + P-002 body | `Minor` | §3.1 otherwise branch |
| CT-CF-03 | `If true: Show "yes"` (no Otherwise) | `yes` | §3.1 optional otherwise |
| CT-CF-04 | `If 5: Show "x"` | type error | §3.1 non-Boolean condition |
| CT-CF-05 | P-007 full program | `[REDACTED]` then `Missing email` | §3.2 loop + §5.4 null |

## 4. Functions (P-005)

| ID | Source | Expected | Rule |
|---|---|---|---|
| CT-FN-01 | P-005 full program | `180` | §4.1 call |
| CT-FN-02 | `Define f from x: Return x + 1` then `Show f from 41` | `42` | §4.1 |
| CT-FN-03 | `Define f from x: x + 1` (no Return) then `Show f from 1` | `nothing` | §4.2 missing return |
| CT-FN-04 | `Define f from x, y: Return x + y` then `Show f from 1, 2` | `3` | §4.1 multi-param |

## 5. Null and Missing (P-007)

| ID | Source | Expected | Rule |
|---|---|---|---|
| CT-NULL-01 | `Let x be nothing` then `Show x` | `nothing` | §5.4 literal |
| CT-NULL-02 | `Let x be nothing` then `If x is nothing: Show "yes"` | `yes` | §5.4 test |
| CT-NULL-03 | `Let r be { a: 1 }` then `Show r.b` | error(absent_field) | §5.4 absent field |
| CT-NULL-04 | `Let r be { a: nothing }` then `If r.a is nothing: Show "null"` | `null` | §5.4 present-but-null |
| CT-NULL-05 | `Let l be []` then `Show count of l` | `0` | §5.3 empty collection |

## 6. Errors and Results (P-008, P-006)

| ID | Source | Expected | Rule |
|---|---|---|---|
| CT-ERR-01 | `Let r be try (1 / 0)` then `If r is error: Show "failed"` | `failed` | §5.1 try + is error |
| CT-ERR-02 | `Let r be try (1 + 1)` then `If r is ok: Show "ok"` | `ok` | §5.1 try + is ok |
| CT-ERR-03 | `Let r be try (1 / 0)` then `Show r` | `error(...)` | §5.1 unwrap propagates |
| CT-ERR-04 | `Require permission file_write` then `Save ... to "x.csv"` without grant | error(permission_denied) | §7.2 authorization |
| CT-ERR-05 | `Read users from "missing.csv"` | error(not_found) | §7.1 effect failure |

## 7. Data Operations (P-003, P-006)

| ID | Source | Expected | Rule |
|---|---|---|---|
| CT-DATA-01 | P-003 filter + sort | `[David, Alice, Charlie]` | §6.1 filter, §6.2 sort |
| CT-DATA-02 | `Let l be [3, 1, 2]` then `Sort l by it in ascending order` then `Show l` | `[1, 2, 3]` | §6.2 in-place |
| CT-DATA-03 | `Let l be [1, 2, 3]` then `Let m be l where it is greater than 1` then `Show m` | `[2, 3]` | §6.1 filter |
| CT-DATA-04 | `Let l be [1, 2, 3]` then `Show count of l` | `3` | §6.3 count |
| CT-DATA-05 | P-006 end-to-end with fixture | `Charlie, Alice, David` | §6.1/6.2 + §7.1 |

## 8. Rendering (DI-013)

| ID | Source | Expected | Rule |
|---|---|---|---|
| CT-REND-01 | `Show 324.0` | `324` | §8 Number |
| CT-REND-02 | `Show "Adult"` | `Adult` | §8 Text |
| CT-REND-03 | `Show true` | `true` | §8 Boolean |
| CT-REND-04 | `Show nothing` | `nothing` | §8 Nothing |
| CT-REND-05 | `Show [1, 2, 3]` | `[1, 2, 3]` | §8 List |
| CT-REND-06 | `Show { name: "A", age: 22 }` | `{ name: "A", age: 22 }` | §8 Record |

## 9. Determinism and Ambiguity

| ID | Source | Expected | Rule |
|---|---|---|---|
| CT-DET-01 | `Let x be 1` then `Show x` twice | same output both times | §9 determinism |
| CT-DET-02 | `Let l be [1, 2]` then `Let m be l where it is greater than 1` | `[2]` | §9 no silent guessing |
| CT-DET-03 | `Let l be [1, 2]` then `Let m be l where it is greater than 1 and it is less than 3` | `[2]` | §2.5 precedence |

---

## 10. Coverage Summary

| Area | Tests | Source samples |
|---|---|---|
| Numeric/Arithmetic | 5 | P-001, P-004, P-005 |
| Binding/State | 5 | P-004 |
| Control Flow | 5 | P-002, P-007 |
| Functions | 4 | P-005 |
| Null/Missing | 5 | P-007 |
| Errors/Results | 5 | P-008, P-006 |
| Data Operations | 5 | P-003, P-006 |
| Rendering | 6 | all |
| Determinism | 3 | all |
| **Total** | **43** | |

**Every core rule has at least one test.** Tests for deferred features (grouping, types,
API) are intentionally absent — those features are not in the core.
