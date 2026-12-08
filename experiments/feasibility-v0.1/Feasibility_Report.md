# Natura 1.0 Feasibility Experiment v0.1 — Report

**Date:** 2026-12-08
**Scope:** First feasibility experiment for Natura 1.0 as a deterministic programming protocol.
**Status:** Complete — all ten samples audited, eligible samples translated, tests executed.

---

## 1. Executive Summary

Natura 1.0's current design is **directionally sound but not yet implementable as a
deterministic protocol**. The core idea — a hybrid natural-structured language that humans
read easily and Agents translate deterministically — is well supported by the samples. But
the design materials contain **no grammar, no type rules, no null model, no error model, no
permission model, and no grouping/aggregation construct**. Every one of the ten samples
required at least one `EXPERIMENTAL_ASSUMPTION` to translate, and one (P-008) could not be
translated at all without inventing an endpoint, an error model, and a permission model.

**Headline numbers:**

| Metric | Value |
|---|---|
| Samples audited | 10 / 10 |
| Samples translated to Python | 9 / 10 |
| Samples executed with tests | 6 / 10 |
| Samples matching documented expected output byte-for-byte | 2 / 10 (P-002, P-007) |
| Samples matching on value but not rendering | 4 / 10 (P-001, P-004, P-005, P-006) |
| Samples not translatable without invention | 1 / 10 (P-008) |
| `EXPERIMENTAL_ASSUMPTION`s required | 25 |
| Design issues identified | 20 (4 Blocker, 11 Major, 5 Minor) |
| Issues requiring user approval | 15 |

**The honest verdict:** Natura's *style* is viable. Natura's *specification* is not yet
sufficient to guarantee deterministic translation. The experiment did not fail because the
samples are hard; it failed because the materials are underspecified. The next step is not
to add more features — it is to write down the rules the ten samples already assume.

---

## 2. Method

1. Read `Natura_1.0_Design_Materials_v0.1.md` in full (614 lines).
2. Audited P-001…P-010 against six criteria (intent, syntax determinism, semantics, SM
   expressiveness, translatability without invention, expected-output adequacy).
3. Classified every issue into `LANGUAGE_GAP`, `SEMANTIC_GAP`, `MODEL_GAP`, `AGENT_GAP`,
   `TEST_GAP`, or `ENVIRONMENT_GAP`.
4. For each sample whose meaning was sufficiently defined, produced a proposed Semantic
   Model (JSON), generated Python, wrote pytest tests, and executed them.
5. Where a decision was missing, documented it and used an explicitly labelled
   `EXPERIMENTAL_ASSUMPTION` — never presented as an approved rule.
6. Did **not** modify the design materials, the ten samples, or any approved decision.

All generated code, SM files, and tests live under `experiments/feasibility-v0.1/`.

---

## 3. Sample-by-Sample Audit

Full detail is in [Sample_Audit.md](Sample_Audit.md). Summary:

| ID | Status | Gaps | Notes |
|---|---|---|---|
| P-001 | TRANSLATED+EXECUTED | LANG, TEST | Value correct; rendering `324.0` vs `324` |
| P-002 | TRANSLATED+EXECUTED | LANG, MODEL | Cleanest sample; matches exactly |
| P-003 | TRANSLATED+EXECUTED | LANG, MODEL, TEST | Sort in-place vs pipeline contradiction |
| P-004 | PARTIAL | LANG, MODEL, TEST | `Let`/`Set` unresolved by design |
| P-005 | TRANSLATED+EXECUTED | LANG, MODEL, AGENT, TEST | Call syntax collides with definition header |
| P-006 | TRANSLATED+EXECUTED | LANG, MODEL, ENV, TEST | Anaphoric `the results`; CSV coercion |
| P-007 | TRANSLATED+EXECUTED | LANG, MODEL, TEST | Null model undefined |
| P-008 | ANALYZED_NOT_EXECUTED | LANG, MODEL, ENV, TEST | No endpoint, error, or permission model |
| P-009 | PARTIAL | LANG, MODEL, ENV, TEST | No group/aggregate; `total amount` not an identifier |
| P-010 | PARTIAL | LANG, MODEL, TEST | `Define a type` invented; type inert |

---

## 4. Translation Results

### 4.1 Successfully translated and executed (6)

| Sample | Python file | Test result | Matches documented output? |
|---|---|---|---|
| P-001 | `Generated_Code/p001_basic_calculator.py` | PASS (value), XFAIL (rendering) | Value yes, bytes no |
| P-002 | `Generated_Code/p002_age_classification.py` | PASS | **Yes, byte-for-byte** |
| P-003 | `Generated_Code/p003_user_filtering.py` | PASS (structure) | Structure yes, bytes unspecified |
| P-005 | `Generated_Code/p005_discount_function.py` | PASS (value), XFAIL (rendering) | Value yes, bytes no |
| P-006 | `Generated_Code/p006_csv_processing.py` | PASS (end-to-end) | Content yes, bytes unspecified |
| P-007 | `Generated_Code/p007_missing_data.py` | PASS | **Yes, byte-for-byte** |

### 4.2 Successfully analyzed but not executed (1)

| Sample | Reason |
|---|---|
| P-008 | No endpoint, no error model, no permission model, no fixture. The materials forbid binding to a real service. |

### 4.3 Partially understood (3)

| Sample | What is missing |
|---|---|
| P-004 | `Let` vs `Set` semantics explicitly deferred by the design. Translated under assumption. |
| P-009 | Grouping/aggregation have no syntax or SM node. `total amount` is not a valid identifier. |
| P-010 | `Define a type` does not exist in the materials; the declared type is never applied. |

### 4.4 Cannot currently be interpreted reliably (0)

No sample is *entirely* uninterpretable — but P-008 is effectively so, and P-004/P-009/P-010
are only interpretable under assumptions the design has not sanctioned.

---

## 5. Executed Test Results

Command: `python -m pytest Tests/test_samples.py -v` (Python 3.11.0, pytest 8.3.5).

```
13 passed, 2 xfailed in 0.68s
```

The 2 xfails are deliberate and documented:

- `test_p001_documented_expected_output` — materials say `324`, Python renders `324.0`.
- `test_p005_documented_expected_output_exact` — materials say `180`, Python renders `180.0`.

Both are **TEST_GAP / LANGUAGE_GAP** (numeric rendering unspecified), not translation bugs.
They are marked `xfail(strict=True)` so the suite fails loudly if the rendering rule is ever
defined and the translation is not updated.

Full log: `Tests/test_results.txt`.

---

## 6. Identified Design Gaps

20 issues, detailed in [Design_Issues.md](Design_Issues.md). The four blockers:

| ID | Issue | Affects |
|---|---|---|
| DI-001 | No grammar exists at all | all |
| DI-002 | `Let` vs `Set` semantics unresolved | P-004 |
| DI-008 | No null / missing-value model | P-007, P-008 |
| DI-009 | No error model and no permission model | P-006, P-008, P-009 |

The most consequential non-blocker is **DI-006**: the Semantic Model's own pipeline sketch
(§4.4) shows `sort` producing a *new* value, while P-003 uses `Sort adults by …` as an
in-place statement. The materials contradict themselves. This must be resolved before the
SM can be a stable contract.

---

## 7. Architectural Assessment

### A. Can the current proposed Natura style express useful programming tasks naturally?

**Yes, mostly.** P-001…P-007 and P-010 read like a real language. The hybrid style works:
simple operations are English-like, control flow is structured, and the samples are
genuinely readable. P-009 is the exception — grouping/aggregation is where the style breaks
down, because there is no syntax for it.

### B. Can its expressions be interpreted deterministically?

**No, not yet.** Without a grammar (DI-001), "deterministic interpretation" is a hope, not a
property. Two Agents can both be reasonable and disagree. The comparison vocabulary,
precedence, `where` binding, and `the results` anaphora are all undefined. The only reason
this experiment produced consistent results is that one Agent made all the decisions.

### C. Is the proposed Semantic Model sufficiently expressive?

**No.** The SM cannot represent: loop-carried mutable state (P-004), optionality/nullability
(P-007), an error channel (P-008), a permission check (P-008), group-by (P-009), aggregate
(P-009), a type declaration (P-010), or in-place vs producing sort (P-003). §4.2 says not to
add nodes "just for classification" — but these are not classifications, they are missing
semantics. The SM needs a minimal extension (loop-carried binding, optional, error, group,
aggregate) or Phase 1 must be restricted to the subset it can express.

### D. Does the Agent Protocol provide enough constraints to prevent semantic invention?

**No.** AG-001…AG-007 are necessary but insufficient. They say "report ambiguity" but define
no report format, no stop threshold, and no per-feature checklist. In this experiment the
Agent still had to invent 25 assumptions to make 9 of 10 samples run. The protocol's value is
measured by whether two independent Agents produce the same output; nothing in it ensures
that. A mandatory **Assumptions Register** in the Agent output contract would help.

### E. Are there unnecessary abstractions or overly complicated design elements?

**Yes, a few.** The four-layer architecture is fine, but the SM's six-element taxonomy is
both too coarse (no error/optional/group nodes) and too rigid (no way to express in-place
mutation). The `Define … from` / `<name> from <arg>` call syntax is needlessly ambiguous
(DI-012). The `the results` anaphora (DI-007) is a readability win but a determinism cost.

### F. Which features should be included in the initial language core?

1. `Let` (immutable binding) + `Set` (mutable rebinding) — with DI-002 resolved.
2. Arithmetic (`+ - * /`), comparison (`>=`, `==`, …), boolean `and`/`or`/`not`.
3. `If` / `Otherwise` with indented blocks.
4. `For each … in` loops.
5. `Define … from` functions with `Return`.
6. List and record literals; field access.
7. `where` filter with an implicit element variable.
8. `Sort … by …` (as an expression, per DI-006).
9. `Show` (with a defined rendering rule, per DI-013).
10. `Read`/`Save` for CSV with explicit field typing (per DI-014).

### G. Which features should be deferred?

1. **Grouping and aggregation** (DI-010) — defer out of Phase 1; add only when a real
   program needs it.
2. **User-defined types** (DI-011) — the P-010 type block is inert; remove it from the
   sample and design types later.
3. **API/network access** (P-008) — defer until the error and permission models exist.
4. **Concurrency, macros, generics, inheritance, self-modifying code** — already deferred
   by §4.8; keep them deferred.
5. **Modules/imports** (DI-019) — defer explicitly.

### H. Does the architecture allow a future native parser and compiler to replace Agent-based translation without changing program semantics?

**Yes, in principle — and this is the strongest part of the design.** The four-layer
architecture, the SM as a language-independent intermediate, and the "reuse the same
semantic definitions and tests" requirement in §2.3 are exactly right. The SM is the
contract. **But** the SM must first be made expressive enough to represent the samples
(see C), and the tests must be made byte-exact (see DI-017). If those two things happen, a
native compiler can slot into Layer 3 without changing Layer 1 or Layer 4.

---

## 8. Recommendations

1. **Write the grammar first.** A minimal EBNF covering exactly the constructs in
   P-001…P-010. This is DI-001 and it is the single highest-value action.
2. **Resolve `Let` vs `Set`** (DI-002) before any more samples are written. Recommend:
   `Let` immutable, `Set` mutates an existing binding.
3. **Define the null model** (DI-008): a single `nothing` literal + `is nothing` test, with
   the four-way distinction (absent / null / empty / error) documented, not silently merged.
4. **Define the error and permission model** (DI-009): `Result<T, E>` with `try`/`on error`,
   and a permission-check construct. Without this, P-008 and every effectful program are
   unverifiable.
5. **Fix the SM** (DI-015): add loop-carried binding, optional, error, group, and aggregate
   nodes — each justified by a sample. Restrict Phase 1 to what the SM can express.
6. **Make `Sort` an expression** (DI-006) to match §4.4, and update P-003 accordingly.
7. **Replace `from` call syntax with parentheses** (DI-012): `calculateDiscount(200)`.
8. **Define `Show` rendering** (DI-013) or declare it implementation-defined and test on
   parsed values only.
9. **Add an Assumptions Register** to the Agent output contract (DI-016) so every
   `EXPERIMENTAL_ASSUMPTION` is visible and reviewable.
10. **Do not expand the language.** The experiment's most important finding is that the
    design needs *fewer* invented features and *more* written rules. Resist the urge to add
    grouping, types, or networking until the core is specified.

---

## 9. What Should Happen Next

1. **User decision required on 15 issues** (see `Design_Issues.md`). The four blockers
   (DI-001, DI-002, DI-008, DI-009) must be resolved before any further translation work.
2. **Rewrite the ten samples as a conformance suite** once the core is specified — the
   current samples are exploratory probes, not a pass/fail gate (DI-020).
3. **Re-run this experiment** after the grammar and core semantics are written. The success
   criterion should be: *zero* `EXPERIMENTAL_ASSUMPTION`s required for the core samples, and
   byte-exact expected outputs.
4. **Keep the four-layer architecture.** It is sound. The problem is the content of Layer 2
   (the protocol), not the shape of the layers.

---

## 10. Honest Assessment

**Is Natura 1.0's current design viable?**

- **As a style:** yes. The samples read well and the hybrid natural-structured approach is
  genuinely promising.
- **As a deterministic protocol:** no, not yet. The design is a set of good intentions and
  illustrative examples, not a specification. It cannot currently guarantee that two Agents
  produce the same program from the same source.
- **As a path to a native compiler:** yes, conditionally. The architecture is right; the SM
  must be extended and the tests made byte-exact first.

**The experiment's real finding is not "the samples are hard". It is that the design is
underspecified.** The ten samples collectively assume a grammar, a type system, a null
model, an error model, a permission model, and a rendering rule — none of which are written
down. Until they are, Natura is a readable notation, not a programming protocol.

**Nothing in this report modifies the language.** All assumptions are labelled
`EXPERIMENTAL_ASSUMPTION`. All generated code is experimental. No sample was edited. No
approved decision was changed.
