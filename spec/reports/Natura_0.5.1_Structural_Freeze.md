# Natura 0.5.1 — Structural Freeze

**Date:** 2026-12-06
**Status:** Frozen as the Parser Architecture & Reference Implementation baseline.
**Freeze authority:** the Deterministic Parsing Independent Review
(`Deterministic_Parsing_Independent_Review.md`) and the corrected audit reports
(`Deterministic_Parsing_Audit_Report.md`, `Deterministic_Parsing_Final_Audit.md`).

**Statement of record:**

> Natura 0.5.1 is structurally closed, but unique derivation and parser conformance have not yet been proven.

---

## 1. Frozen scope

The following documents are the normative baseline for the Parser stage. They are frozen: the Parser must
implement them, not revise them.

| Document | Role |
|---|---|
| `spec/Natura_Language_Specification_0.5.md` | Normative semantics and rules (S-01 … S-711). |
| `spec/grammar/Natura_Formal_Grammar.md` | Normative syntax (S-672). Tier 1 canonical grammar. |
| `spec/grammar/Approved_Variant_Registry.md` | Tier 2 approved variants (V-001 … V-025). |
| `spec/registry/Semantic_Rules_Registry.md` | Generated rule index (S-01 … S-711, R-01 … R-41). |
| `spec/reference/Canonical_Syntax_Reference.md` | Canonical syntax reference. |
| `spec/tests/Conformance_Test_Suite.md` | Conformance suite (T-001 … T-215, T-V001 … T-V025, T-D01 … T-D06). |
| `spec/examples/*.natura` | Nine example programs (01 … 08). |
| `spec/DESIGN_DECISION_LOG.md` | Design decision log (D-001 … D-100). |
| `spec/OPEN_QUESTIONS_REGISTER.md` | Open questions register (Q-036, Q-046, Q-047, U-04 remain open). |

## 2. Frozen facts (verified by the independent review)

| Fact | Value | Evidence |
|---|---|---|
| Productions defined | 175 | `tools/check_grammar.ps1` |
| Productions analysed by the current analyzer | 171 | `tools/analyze_grammar.ps1` |
| Productions excluded by the analyzer's EBNF subset | 4 (`letter`, `zoneName`, `effectPhrase`, `descBlock`) | `tools/analyze_grammar.ps1` |
| Left-recursive cycles | 0 | `tools/analyze_grammar.ps1` `[L]` |
| Unit-production cycles | 0 | `tools/analyze_grammar.ps1` `[U]` |
| FIRST overlaps reported by the analyzer | 136 | `tools/analyze_grammar.ps1` `[F]` |
| Tool false positive (`hex`) | 1 | §7.1, A-16 |
| Genuine language FIRST overlaps | 135 across 21 productions | §7.1 minus `hex` |
| §7.1 resolution rows | 22 (21 language productions + `hex`) | grammar §7.1 |
| Variant equivalence tests | 25/25 | `tools/check_registry.ps1`, suite §93 |
| Grammar checker regression | 8/8 (C1 … C8) | `tools/test_grammar_checker.ps1` |
| Static example derivability | 313/313 | `Example_Grammar_Conformance_Audit.md` |
| Parser implementation | Not started | — |
| S-673 unique derivation | **Not proven** | `Deterministic_Parsing_Final_Audit.md` §2 |

## 3. What the freeze does and does not claim

**The freeze claims:**

- The grammar is structurally closed: every nonterminal is defined, every production is reachable, `program`
  reaches `EOF`, the eight statement categories have productions, and no production consumes a line boundary
  twice.
- The grammar has no left recursion and no unit-production cycle.
- Every known FIRST overlap has a stated resolution in §7.1.
- Operator precedence and associativity are stated for every operator, including type expressions.
- Continuation is decided at the line boundary (S-142, S-144, S-145, S-146, S-710).
- The variant registry is terminating and idempotent (S-711); V-006's idempotence hole is closed.
- The 313 example lines derive under a static reading.

**The freeze does NOT claim:**

- Unique derivation (S-673). It is **not proven**.
- Parser conformance. No parser exists.
- Variant confluence for arbitrary text. It is asserted for the 25 known entries, not proven.
- That the 313 examples compile. They derive under a static reading only.
- That LL(k) ≤ 4 is a proven bound. It is an observed recommendation.

## 4. Freeze discipline

1. The Parser must implement the frozen documents, not revise them.
2. A defect found during implementation is recorded and proposed as a formal revision under S-680; it is not
   fixed silently in the Parser.
3. No implementation-stage compromise is written back into 0.5.1.
4. S-673 is not claimed as proven until a proof or exhaustive check exists and is independently verified.
5. A change to the grammar or registry requires a rule identifier, a revision entry, and a conformance test
   (S-680, S-691).

## 5. Open items carried into the Parser stage

| Item | Status | Owner |
|---|---|---|
| S-673 unique derivation | Not proven | Parser stage, determinism investigation |
| Variant confluence (arbitrary text) | Asserted, not proven | Parser stage, determinism investigation |
| FOLLOW-set analysis | Not performed | Parser stage, determinism investigation |
| Nullable-driven / cross-production ambiguity | Not ruled out | Parser stage, determinism investigation |
| LL(k) bound | Observed ≤ 4, not proven | Parser stage, architecture |
| S-142 "can be recognised" mechanism | Not specified | Parser stage, architecture |
| T-214 error code precision | `UnclassifiableStatement` imprecise for trailing-token failure | Parser stage, diagnostics |
| Q-036, Q-046, Q-047, U-04 | Open, no parsing impact | 1.0 design questions |

---

*This freeze is a baseline for implementation, not a claim of determinism. The Parser stage must verify
conformance against the frozen documents and must not silently change the language.*
