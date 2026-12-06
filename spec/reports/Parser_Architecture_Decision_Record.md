# Natura 0.5.1 — Parser Architecture Decision Record

**Date:** 2026-12-06
**Phase:** 1 (Parser Architecture)
**Status:** Decisions proposed. Items marked **[APPROVAL]** require user approval before implementation; items
marked **[DECIDED]** are ordinary engineering decisions the architect may make and record.

---

## 1. Architecture choice

| # | Decision | Status |
|---|---|---|
| D-P1 | **Hand-written recursive descent** with explicit decision procedures and a separate semantic name-resolution support layer. | **[DECIDED]** — argued in `Parser_Architecture_Design.md` §3–§4. |
| D-P2 | Pipeline: `Source → Variant Normalizer → Canonical Source → Lexer → Line Dispatcher → Statement Parser → Expression Parser → Name Resolver → AST → Static Semantic Checks → Diagnostics`. | **[DECIDED]** |
| D-P3 | Reject PEG, LR/LALR, and pure LL(k) generator as the *complete* solution. PEG hides conflicts (contradicts S-709); LR/LALR cannot handle the context-sensitive `⟨NAME⟩` (S-154) or the line-boundary continuation (S-142); a pure generator needs a hand-written pre-pass that splits the grammar. | **[DECIDED]** |

## 2. Lexer

| # | Decision | Status |
|---|---|---|
| D-P4 | The lexer emits `WORD` tokens, not keyword classifications. Reserved heads (S-156) and contextual words (S-157) are decided by the parser. | **[DECIDED]** |
| D-P5 | **Numeric-literal position:** the lexer always emits `-` as a symbol; the expression parser assembles unary minus in `unaryExpr`. `-1` in operand position parses as `unaryExpr(-, 1)`; `a - b` parses as `addExpr(a, -, b)`. The `retryClause` count slot (S-706) is a semantic check (`NegativeRetry`), not a lexing difference. | **[DECIDED]** — keeps the lexer context-free; matches lexical note 4's "one numeric-literal grammar". |
| D-P6 | `dateLit`/`timeLit`/`instantLit` recognized before `intLit`/`decLit` by longest match, only when the full shape is present (lexical note 2). | **[DECIDED]** |
| D-P7 | `.`/`?` optional terminators normalized by S-150 (one trailing removed, `?` recorded); a non-final period is part of the token. | **[DECIDED]** |
| D-P8 | Comments removed before parsing (S-147); doc comments retained as metadata. | **[DECIDED]** |

## 3. Logical line boundary

| # | Decision | Status |
|---|---|---|
| D-P9 | Continuation is a loop around the statement parser, not a grammar feature. `tryParseStatement` returns `Complete` / `Incomplete` / `Ambiguous` / `Error`. | **[DECIDED]** |
| D-P10 | S-143: if both termination and continuation are possible, the terminating reading wins; if it later fails, the program is rejected, never re-parsed. No backtracking across a line boundary. | **[DECIDED]** |
| D-P11 | The "can be recognised" test (S-142) is implemented as: attempt the selected production; complete if it consumes all tokens and reaches a valid end state; incomplete if it needs more tokens. | **[DECIDED]** — the mechanism is the LL(k) question; see D-P16. |

## 4. Variant normalizer

| # | Decision | Status |
|---|---|---|
| D-P12 | Normalizer applies entries in ascending `V` order, first match wins, one pass, idempotent (S-711). | **[DECIDED]** |
| D-P13 | A partial match with two possible bindings → `AmbiguousVariant`, no rewrite (registry §0.3). | **[DECIDED]** |
| D-P14 | Confluence for arbitrary text is **not claimed**. The normalizer reports a registry defect if two entries would match one line (S-194). | **[DECIDED]** |
| D-P15 | Every rewrite records `originalSpan → canonicalSpan`; diagnostics point at the original text (registry §0.7). | **[DECIDED]** |

## 5. Lookahead

| # | Decision | Status |
|---|---|---|
| D-P16 | **Lookahead mechanism:** scan-ahead within a production's fixed prefix for the "longer production wins" rules (aggregate vs `the ⟨NAME⟩ of postfix`), bounded by the production. Most decisions need 1–3 tokens; `cmpOp` needs up to 4. The observed bound of 4 is a **design target**, not a proven theorem. | **[DECIDED]** — see §6 of the design doc. |
| D-P17 | Each §7.1 rule is implemented as a named procedure with a documented lookahead bound. If a production needs more than the observed bound, it is reported as a determinism gap, not silently handled. | **[DECIDED]** |

## 6. Diagnostics

| # | Decision | Status |
|---|---|---|
| D-P18 | **T-214 error code:** add `UnexpectedToken` for "a complete statement was parsed but extra tokens remain that no production consumes". This is a diagnostic-taxonomy addition, not a grammar change (S-680 applies to grammar/registry, not diagnostic codes). | **[APPROVED]** — user decision, 2026-12-06. |
| D-P19 | Diagnostic taxonomy follows the grammar §7 Rejections table and the spec's error codes; each category is distinct. | **[DECIDED]** |

## 7. AST

| # | Decision | Status |
|---|---|---|
| D-P20 | AST is distinct from the parse tree: it drops grammar scaffolding but preserves the reading. | **[DECIDED]** |
| D-P21 | AST serializes to a versioned JSON schema; serialization is deterministic (no hash-order dependence) for the determinism tests (S-678). | **[DECIDED]** |
| D-P22 | The AST is unique iff the parse is unique; the parser rejects (never guesses) when two derivations are possible (S-674). | **[DECIDED]** |

## 8. Implementation language and test framework

| # | Decision | Status |
|---|---|---|
| D-P23 | **Implementation language.** C# / .NET 10 LTS. Typed AST using sealed record hierarchies; immutable collections; System.Text.Json with an explicit canonical serialization contract. PowerShell retained for existing grammar checks, registry generation, build orchestration and repository automation. | **[APPROVED]** — user decision, 2026-12-06. |
| D-P24 | **Test framework.** xUnit, run via `dotnet test`, parameterized `[Theory]`/`[InlineData]`/`[MemberData]`, TRX reporting. PowerShell orchestrates existing grammar checks and invokes .NET tests. | **[APPROVED]** — user decision, 2026-12-06. |

### D-P23 — approved decision (user, 2026-12-06)

**C# / .NET 10 LTS** is the reference parser implementation language.

- **Stack:** C# with .NET 10 LTS (SDK 10.0.115 verified installed; runtime 10.0.15 verified).
- **AST:** typed sealed record hierarchies; immutable collections where appropriate.
- **Serialization:** System.Text.Json with an explicitly defined canonical serialization contract — stable node
  kind identifiers, fixed property ordering, stable collection ordering, explicit null handling, invariant
  numeric formatting, stable string escaping, source-span inclusion rules, no runtime-generated identifiers, no
  dependence on dictionary iteration order. The same canonical AST must produce byte-identical canonical JSON.
- **Testing:** xUnit, `dotnet test`, TRX reporting.
- **Architecture separation:** PowerShell remains the repository tooling layer; C# is the core parsing
  implementation layer. Existing PowerShell tools are **not** rewritten. The parser is callable from PowerShell
  through a stable CLI interface.
- **Environment verification:** SDK 10.0.115 and runtime 10.0.15 confirmed present. xUnit package versions to be
  pinned for reproducible builds.

### D-P24 — approved decision (user, 2026-12-06)

**xUnit** is the test framework. Parameterized tests cover the Lexer, Variant Normalizer, Parser, AST, Source
Mapping, Diagnostics and Conformance suites. Test execution is `dotnet test`; reporting is TRX. PowerShell
orchestrates existing grammar checks and invokes .NET tests.

---

## 8.1 Phase 1 review corrections (A1, A2, A3)

| # | Correction | Status |
|---|---|---|
| D-P25 | **Name resolution is two-phase.** Parse-time symbol resolution (declaration-aware grammar decisions, longest-resolving-prefix, type-vs-value, named-vs-positional, module-qualified) is available DURING parsing via a threaded symbol table. Post-parse semantic resolution (AST name validation, scope/visibility, semantic reference validation) happens after AST construction. A decision that changes which production is selected must be parse-time; a decision that only validates an already-built tree is post-parse. | **[DECIDED]** — Phase 1 review A1. |
| D-P26 | **Ordered alternatives are not proof of unique derivation.** The parser distinguishes deterministic-by-construction decisions, competing-branch detection (scan-ahead to the distinguishing token, verify only one alternative is viable), declaration-information decisions, and unresolved ambiguities (reported, never silently chosen). S-673 is not claimed. | **[DECIDED]** — Phase 1 review A2. |
| D-P27 | **S-142/S-143 four states.** Incomplete-must-continue, complete-next-is-new-statement, complete-with-potentially-valid-continuation, and ambiguous-line-boundary. In the last two, termination wins; a later failure rejects, never re-parses under the continuation reading. | **[DECIDED]** — Phase 1 review A3. |

## 8.2 Phase 2 finding — the `nothing`/`nullLit` ambiguity (Q-052)

| # | Decision | Status |
|---|---|---|
| D-P28 | **`nothing`/`nullLit` resolution (Option C).** A bare `nothing` in `cmpRhs` position is the Null state test (S-287); a null literal value is written `is equal to nothing`. This is a stated rule, not a grammar change, consistent with expression note 7's approach. | **[APPROVED]** — user decision, 2026-12-06. |

**Rationale for Option C:** it is the minimal change, requires no grammar or semantics change, and is consistent
with the existing note 7 approach (a bare `nothing` is the presence/Null test, not a value). Options A and B
would change semantics (S-287's Null test or null-literal comparison would need another spelling).

## 9. Approved decisions

The following were **[APPROVAL]** decisions, approved by the user on 2026-12-06:

1. **D-P18** — Add `UnexpectedToken` diagnostic code (T-214 precision). **Approved.**
2. **D-P23** — Implementation language: **C# / .NET 10 LTS**. **Approved.**
3. **D-P24** — Test framework: **xUnit** via `dotnet test`. **Approved.**

These do not change the grammar, the registry, the eight statement categories, name resolution, or any semantic
rule. They are engineering choices that affect the implementation only.

**Environment verified:** .NET SDK 10.0.115 and runtime 10.0.15 are installed. No environment blocker.