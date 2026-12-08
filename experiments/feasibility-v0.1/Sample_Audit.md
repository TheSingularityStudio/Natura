# Sample Audit — Natura 1.0 Feasibility v0.1

Legend for **Status**:

- `TRANSLATED+EXECUTED` — SM produced, Python generated, tests run and compared.
- `PARTIAL` — SM produced only under explicit `EXPERIMENTAL_ASSUMPTION`s; meaning not fully determined.
- `ANALYZED_NOT_EXECUTED` — SM analysis done; execution impossible or meaningless.
- `NOT_INTERPRETABLE` — no reliable SM can be produced without inventing semantics.

Legend for **Gaps**: `LANG` = LANGUAGE_GAP, `SEM` = SEMANTIC_GAP, `MODEL` = MODEL_GAP,
`AGENT` = AGENT_GAP, `TEST` = TEST_GAP, `ENV` = ENVIRONMENT_GAP.

| ID | Intent clear? | Syntax deterministic? | Semantics defined? | SM can represent? | Translatable w/o invention? | Expected output OK? | Status | Gaps |
|---|---|---|---|---|---|---|---|---|
| P-001 Basic Calculator | Yes | Mostly (no grammar, but unambiguous shape) | Partially — numeric typing & rendering undefined | Yes | Yes, with 4 assumptions | Partially — `324` vs `324.0` | TRANSLATED+EXECUTED | LANG, TEST |
| P-002 Age Classification | Yes | Mostly | Partially — comparison vocabulary undefined | Yes | Yes, with 4 assumptions | Yes | TRANSLATED+EXECUTED | LANG, MODEL |
| P-003 User Filtering | Yes | No — `where`, `Sort … in ascending order` undefined | Partially | Partially — sort in-place vs pipeline conflict | Yes, with 5 assumptions | Partially — rendering unspecified | TRANSLATED+EXECUTED | LANG, MODEL, TEST |
| P-004 Score Statistics | Yes | No — `Set` vs `Let` unresolved by design | No — mutation model undefined | Partially — no mutable-accumulator node | Only under assumption | Yes (`87.2`) | PARTIAL | LANG, MODEL, TEST |
| P-005 Discount Function | Yes | No — call syntax identical to definition header | Partially | Yes | Yes, with 4 assumptions | Partially — `180` vs `180.0` | TRANSLATED+EXECUTED | LANG, MODEL, AGENT, TEST |
| P-006 CSV Processing | Yes | No — `the results` anaphora, CSV coercion | Partially | Partially — needs synthetic binding for implicit result | Yes, with 5 assumptions | Partially — byte format unspecified | TRANSLATED+EXECUTED | LANG, MODEL, ENV, TEST |
| P-007 Missing Data | Yes | Partially | No — null model undefined | Partially — no optionality/nullability in SM | Yes, with 4 assumptions | Yes (happy path only) | TRANSLATED+EXECUTED | LANG, MODEL, TEST |
| P-008 API Data Retrieval | Yes (intent) | No — no endpoint/auth/error syntax | No — no error or permission model | No — no error channel, no permission node | **No** | No — no fixture, no expected bytes | ANALYZED_NOT_EXECUTED | LANG, MODEL, ENV, TEST |
| P-009 Multi-step Processing | Yes | No — `total amount` is not an identifier; group shape undefined | No — group/aggregate semantics undefined | No — no group/aggregate node | Only under 5 assumptions | No — prose only, no fixture | PARTIAL | LANG, MODEL, ENV, TEST |
| P-010 User Management | Yes | No — `Define a type` does not exist in the materials | No — type declaration inert, boolean/concat undefined | Partially — no type-declaration node | Only under 6 assumptions | Yes (happy path) | PARTIAL | LANG, MODEL, TEST |

## Per-sample notes

### P-001 — Basic Calculator
Intent obvious. The only real defect is that the materials never state how a Number is
printed, so the documented `324` and Python's `324.0` diverge. Arithmetic itself is
unambiguous. **Executed; matches on value, not on rendering.**

### P-002 — Age Classification
The clearest sample in the set. The only real gaps are the comparison vocabulary and the
absence of a grammar. **Executed; matches expected output exactly.**

### P-003 — User Filtering
Works, but only because we assumed (a) `where` binds the current element implicitly,
(b) `Sort … in ascending order` mutates in place, (c) sort is stable, (d) `Show` on a
list renders *something* readable. The SM's own §4.4 pipeline sketch contradicts (b):
it shows `sort` producing a *new* value. This is a genuine internal inconsistency in the
materials, not just a missing rule.

### P-004 — Score Statistics
The materials explicitly refuse to settle `Let` vs `Set` ("不得擅自认定 Let 或 Set 的最终语义").
The sample is therefore **not interpretable without a decision the design has deferred**.
We translated it under an explicit assumption and marked it PARTIAL. The SM has no node
for a mutable accumulator across loop iterations; we encoded it as re-binding `total`.

### P-005 — Discount Function
Translates cleanly, but the call syntax `calculateDiscount from 200` is lexically
identical to the definition header `Define calculateDiscount from price`. An Agent must
use the presence of `Define` to disambiguate. That is an AGENT_GAP and a grammar smell.

### P-006 — CSV Processing
Works end-to-end against a fixture. Two structural problems: (1) `the results` is an
anaphoric reference the SM forbids in principle (§4.4: "语义模型不能依赖模糊的上下文记忆")
yet the sample relies on it at source level; (2) CSV field `age` arrives as Text and must
be coerced to Number with no rule authorising the coercion.

### P-007 — Missing Data
The sample is the only one that exercises the null path, and the materials define neither
the `nothing` literal nor the `is nothing` test nor the absent-vs-null distinction the
sample itself demands ("必须区分：字段无值、对象不存在、查询无结果、操作执行失败").
Translated under assumptions; the four-way distinction is **not** representable in the SM.

### P-008 — API Data Retrieval
Not translatable. No endpoint, no error model, no permission model, no fixture. The
materials forbid binding to a real service. Producing code would mean inventing all three.
**Not executed.**

### P-009 — Multi-step Processing
The hardest sample that still yields runnable code. `total amount` (with a space) is not a
valid identifier in any grammar the materials sketch. Grouping and aggregation have no SM
nodes. We synthesised a fixture and translated under five assumptions. **PARTIAL.**

### P-010 — User Management Mini-program
`Define a type User:` is invented by the sample; no such construct exists in the materials.
Worse, the declared type is never applied to any value, so it is inert — the sample
demonstrates a feature that does nothing. Boolean literals, `and`, and `+` on Text are all
undefined. **PARTIAL.**

## Summary counts

| Status | Count | Samples |
|---|---|---|
| TRANSLATED+EXECUTED | 6 | P-001, P-002, P-003, P-005, P-006, P-007 |
| PARTIAL | 3 | P-004, P-009, P-010 |
| ANALYZED_NOT_EXECUTED | 1 | P-008 |
| NOT_INTERPRETABLE | 0 | — |

Of the 6 executed samples, **2 match the documented expected output byte-for-byte**
(P-002, P-007), **4 match on value but not on rendering** (P-001, P-004, P-005) or on
structure rather than bytes (P-003, P-006). No sample was executed against a fully
specified, byte-exact oracle, because no such oracle exists in the materials.
