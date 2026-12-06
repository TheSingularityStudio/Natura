# Natura 0.5.1 — Parser Phase 1 Report

**Date:** 2026-12-06
**Phase:** 1 (Parser Architecture) — completed.
**Status:** Architecture proposed and decisions approved. Awaiting phase review before Phase 3 (implementation).

---

## 1. What was done

- **Phase 0 (documentation correction + structural freeze):** corrected the three numeric discrepancies in the
  audit reports; created `Natura_0.5.1_Structural_Freeze.md`.
- **Phase 1 (architecture):** produced `Parser_Architecture_Design.md` and
  `Parser_Architecture_Decision_Record.md`; obtained user approval for the three major decisions.
- **Phase 2 (determinism investigation):** produced `FIRST_FOLLOW_Analysis_Report.md` (plan) and
  `Grammar_Ambiguity_Investigation.md` (plan).

## 2. The ten questions the phase report must answer

### Q1. Recommended parsing architecture?

**Hand-written recursive descent** with explicit decision procedures and a separate semantic name-resolution
support layer. Pipeline: `Source → Variant Normalizer → Canonical Source → Lexer → Line Dispatcher → Statement
Parser → Expression Parser → Name Resolver → AST → Static Semantic Checks → Diagnostics`.

### Q2. Why does it fit Natura?

1. The grammar is already in recursive-descent form: no left recursion, no unit cycles, explicit `NEWLINE`,
   layered expressions.
2. Line dispatch by head word (S-156) is a switch, not a grammar transformation.
3. The context-sensitive `⟨NAME⟩` (S-154) needs the symbol table mid-parse — only a hand-written parser
   integrates this naturally.
4. Continuation (S-142) is a loop around the statement parser, not a grammar feature.
5. The §7.1 rules are named decision procedures, making S-709 auditable.

### Q3. How much lookahead is actually needed?

- **Observed maximum: 4** (`cmpOp`). Most decisions need 1–3 tokens.
- **Not proven:** no LL(k) table exists; no FOLLOW analysis exists. The bound of 4 is a design target, not a
  theorem.
- **Mechanism:** scan-ahead within a production's fixed prefix for the "longer production wins" rules, bounded
  by the production.

### Q4. Which parts need symbol-table support?

- `⟨NAME⟩` resolution (S-154): longest-resolving-prefix against the declaration set.
- `varDecl` type-vs-value (S-220/S-221): whether `X` names a declared/built-in type.
- `arg` named-vs-positional (S-296/S-297): whether the words before `:` resolve to a declared parameter.
- `param` named-vs-anonymous (S-283): whether `, which is` or `in ⟨unit⟩` follows.
- `qualifiedRef` (S-629): module-qualified foreign declarations.

### Q5. How is S-142's line-termination decision handled?

`tryParseStatement` returns `Complete` / `Incomplete` / `Ambiguous` / `Error`. A newline terminates when the
selected production consumes all tokens and reaches a valid end state; it continues when termination is
grammatically impossible (unclosed bracket, trailing `,`, trailing `:`, trailing binary operator, or a
continuation opener on the next line). S-143: if both are possible, the terminating reading wins; if it later
fails, the program is rejected, never re-parsed.

### Q6. How is Variant Normalization handled?

One pass, ascending `V` order, first match wins, idempotent (S-711). A partial match with two bindings →
`AmbiguousVariant`, no rewrite. Every rewrite records `originalSpan → canonicalSpan`; diagnostics point at the
original text. Confluence for arbitrary text is **not claimed**.

### Q7. How is AST uniqueness guaranteed?

The AST is unique iff the parse is unique. The parser rejects (never guesses) when two derivations are possible
(S-674). The §7.1 rules are the mechanism; an ambiguous rule reports `AmbiguousStatement` or `AmbiguousName`,
never a silent choice. AST serializes to a versioned JSON schema with deterministic ordering.

### Q8. How are undiscovered ambiguities detected?

Phase 2: full FIRST/FOLLOW analysis, nullable-driven ambiguity checks, cross-production ambiguity checks, and
variant confluence analysis. The current analyzer covers 171 of 175 productions; the 4 excluded (`letter`,
`zoneName`, `effectPhrase`, `descBlock`) and the 4 `{m,n}` productions (`escape`, `dateLit`, `timeLit`,
`instantLit`) are the known blind spots.

### Q9. What is missing for S-673?

- FOLLOW-set analysis (not performed).
- Nullable-driven ambiguity check (not performed).
- Cross-production ambiguity check (not performed).
- Variant confluence proof (asserted, not proven).
- A parser run against the fixtures (no parser exists).

### Q10. Which items need user approval?

Approved on 2026-12-06: **D-P18** (add `UnexpectedToken`), **D-P23** (C# / .NET 10 LTS), **D-P24** (xUnit).
No further approval is needed for ordinary engineering choices.

## 3. Environment verification

- .NET SDK **10.0.115** installed.
- .NET runtime **10.0.15** installed.
- xUnit to be pinned for reproducible builds.
- PowerShell can invoke the .NET project via a stable CLI interface.

## 4. Deliverables produced this phase

| File | Purpose |
|---|---|
| `Natura_0.5.1_Structural_Freeze.md` | Freeze baseline (Phase 0). |
| `Parser_Architecture_Design.md` | Architecture design (Phase 1). |
| `Parser_Architecture_Decision_Record.md` | Decision record, approvals (Phase 1). |
| `FIRST_FOLLOW_Analysis_Report.md` | Determinism analysis plan (Phase 2). |
| `Grammar_Ambiguity_Investigation.md` | Ambiguity investigation plan (Phase 2). |
| `Parser_Phase_1_Report.md` | This report. |

## 5. Next step

Await phase review. On approval, proceed to Phase 3 (Reference Parser implementation in C# / .NET 10 LTS):
Lexer, Variant Normalizer, Parser, AST, Source Mapping, Diagnostics, and the xUnit test suite.

**Phase 2 finding (added after Phase 1):** the determinism investigation found one genuine ambiguity class —
the `nothing`/`nullLit` collision affecting six positions (`cmpRhs`, `conditionPhrase`, `elementPredicate`,
`isStmt`, `queryExpr`, `pattern`). See `Parser_Phase_2_Report.md` §2. This is a **defect** that must be resolved
before S-673 can be claimed, and it requires user approval (Option C recommended).