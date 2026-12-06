# Natura 0.5.1 — Parser Architecture Design

**Date:** 2026-12-06
**Phase:** 1 (Parser Architecture)
**Baseline:** `Natura_0.5.1_Structural_Freeze.md` (frozen 0.5.1 documents).
**Status:** Design proposal. No parser is implemented yet. This document argues the architecture; the decision
record (`Parser_Architecture_Decision_Record.md`) records the choices and their rationale.

---

## 1. Problem statement

Turn the frozen 0.5.1 normative grammar into a deterministic, testable reference parser **without silently
changing the language**. The parser must:

1. Read Natura source.
2. Apply approved variant normalization (tier 2).
3. Tokenize.
4. Parse into a unique AST.
5. Run syntax and static-semantic checks.
6. Emit accurate diagnostics with source mapping.

It must **not** implement a runtime, execution, standard library, concurrency, or I/O.

---

## 2. The grammar's shape (what the architecture must fit)

### 2.1 Line-oriented, not token-stream-oriented

A logical line is the unit of parsing (S-141). Declarations, statements and clauses end in an explicit
`NEWLINE`. `check_grammar.ps1` [10] proves every statement form consumes exactly one logical line. This is the
single most important structural fact: **the parser is a line dispatcher first, an expression parser second.**

### 2.2 Layered expressions

Nine precedence levels (S-448), transcribed directly into the grammar §5 ladder:

```
expr → condExpr → orExpr → andExpr → notExpr → cmpExpr → addExpr → mulExpr → unaryExpr → postfix → primary
```

Level 6 (comparisons) is non-associative. Type expressions are a separate ladder (§2, S-708):
`typeExpr → atomType ('or' atomType)*`, with `optional` and the article inside `atomType`.

### 2.3 Context-sensitive names

`⟨NAME⟩` is matched by longest-resolving-prefix against a symbol table (S-154). This is **not context-free**.
No parser generator handles it directly. The name matcher needs access to the declaration set mid-parse.

### 2.4 Closed word sets with contextual matching

Reserved heads (S-156) dispatch the line. Contextual words (S-157) act as operators only where the grammar
permits. Dispatch by first word is part of the grammar, not an implementation detail.

### 2.5 Variant pre-pass

Tier 2 rewrites one line at a time before parsing (S-193), first match in `V` order, one pass, idempotent
(S-711).

### 2.6 Continuation at the line boundary

Continuation is decided by S-142/S-145/S-146 from the tokens at the boundary, not per production. No production
carries `⟦CONT⟧` (S-144, S-710).

---

## 3. Candidate architectures

### 3.1 Hand-written recursive descent

**How it fits:** the grammar is already in recursive-descent form after the `typeExpr` fix — no left recursion,
no unit cycles, explicit `NEWLINE`, layered expressions. Line dispatch by head word maps directly to a
`parseStatement()` switch. The name matcher is a natural part of a hand-written parser.

**Strengths:**
- Direct control over the §7/§7.1 decision rules (longest match, longer production wins, following-token tests).
- The name resolver (S-154) is naturally integrated.
- Line-boundary continuation (S-142) is a loop around the statement parser, not a grammar transformation.
- Deterministic, no hidden backtracking unless we add it explicitly.

**Weaknesses:**
- Ordered alternatives must be written carefully to match §7.1 exactly.
- The "longer production wins" rules (aggregate vs `the ⟨NAME⟩ of postfix`) require lookahead or a
  longest-match attempt, which is manual.
- No generator guarantees; correctness is by test.

### 3.2 LL(k) with a generator

**How it fits:** the context-free core is LL(k)-shaped. But `⟨NAME⟩` resolution is context-sensitive and needs
the symbol table mid-parse, which a pure LL(k) generator cannot express. The generator would need a hand-written
pre-pass, splitting the grammar across two mechanisms.

**Weakness:** the name matcher alone rules it out as a *complete* solution. It could be used for the expression
core, but the integration cost is high and the §7.1 rules are more precise than a generator's conflict
resolution.

### 3.3 PEG

**How it fits:** PEG is ordered choice, which is exactly §7.1's mechanism. But PEG **hides** conflicts instead
of requiring a stated rule. The audit's purpose is the opposite: every choice is written down. A PEG would
silently resolve overlaps by order, making the §7.1 table redundant and unverifiable.

**Weakness:** conflicts become implicit. This contradicts S-709 ("every overlap has a rule") and S-673's
disambiguation policy.

### 3.4 LR / LALR

**How it fits:** would work for the context-free part. But:
- `⟨NAME⟩` resolution is context-sensitive (S-154) and needs the symbol table mid-parse.
- LALR would introduce conflicts on the prefix families (`cmpOp` 55 overlaps, `aggregateExpr` 28), which the
  §7.1 rules resolve more precisely than default conflict resolution.
- The line-oriented structure and continuation (S-142) do not map naturally to an LR automaton.

**Weakness:** poor fit for the name resolver and the line-boundary continuation.

### 3.5 Parser combinators

**How it fits:** a library-based recursive descent. Same strengths as hand-written, plus composition. But it
adds a dependency and can obscure the explicit decision procedures the audit requires. The §7.1 rules need to be
*visible* as named decision procedures, not buried in combinator chains.

**Weakness:** acceptable, but the explicitness requirement favors plain hand-written code.

### 3.6 Hybrid

**How it fits:** a hand-written line dispatcher + expression parser, with a separate longest-match name
resolver, and a separate variant normalizer. This is the recommended shape (see §4).

---

## 4. Recommended architecture

**Hand-written recursive descent with explicit decision procedures and a separate semantic name-resolution
support layer.**

The pipeline:

```
Source text
  → [Variant Normalizer]   (tier 2, one pass, ordered, idempotent, source-mapped)
  → Canonical source
  → [Lexer]                (tokens + logical-line boundaries, source-mapped)
  → [Line Dispatcher]      (head-word dispatch, S-156)
  → [Statement Parser]     (recursive descent over the selected production)
  → [Expression Parser]    (precedence ladder, §5)
  → [Name Resolver]        (S-154, consults the declaration set)
  → AST
  → [Static Semantic Checks]
  → Diagnostics
```

**Why this fits Natura:**

1. **Line dispatch by head word** (S-156) is a switch, not a grammar transformation. The reserved heads are a
   closed set.
2. **Layered expressions** are a direct transcription of §5. Each level is one function.
3. **The name resolver** (S-154) is a separate component that the parser calls at `⟨NAME⟩` positions. It is not
   in the lexer (lexical identifier recognition ≠ name resolution) and not in the grammar.
4. **Continuation** (S-142) is a loop: parse a statement; if the line cannot terminate, consume the next
   physical line and continue; if two reductions are possible, the terminating one wins (S-143).
5. **The §7.1 rules** are named decision procedures, each with a comment citing the rule. This makes S-709
   auditable.

---

## 5. Component design

### 5.1 Lexer

**Token types:**

| Token | Notes |
|---|---|
| `WORD` | a word (letter/digit/`_`/`-`), case preserved; keywords are contextual, not reserved at lex time |
| `NAME` | a multi-word name, assembled by the name resolver, not the lexer |
| `INT`, `DEC`, `TEXT`, `BOOL`, `NULL`, `QUANTITY`, `DATE`, `TIME`, `INSTANT`, `COLLECTION_LIT` | literals |
| `SYMBOL` | `+ - * / ( ) [ ] { } , : . ? 's` |
| `NEWLINE` | logical-line boundary (S-141) |
| `EOF` | end of file |
| `COMMENT` | removed before parsing (lexical note 1); retained as metadata for doc comments |

**Lexer rules:**
- **Keywords vs names:** the lexer does **not** classify keywords. It emits `WORD`; the parser decides whether a
  word is a reserved head (S-156), a contextual operator (S-157), or part of a name. This keeps the lexer
  context-free.
- **Identifier boundary:** a word is `letter|_` followed by `wordChar*` (S-152). `-` is part of a word only when
  followed by a letter/digit (wordChar rule); otherwise it is the subtraction operator.
- **Numeric-literal position** (S-452, S-706): `-` is a literal sign only in operand position with no
  intervening space; otherwise it is subtraction. The lexer must know the *position* — this is a lexer/parser
  interface decision (see §5.1.1).
- **Strings and escapes:** `textLit` with `textChar`/`escape` (S-165). Unterminated text → `UnterminatedText`;
  invalid escape → `InvalidEscape`.
- **Numbers, dates, times, zones:** `dateLit`/`timeLit`/`instantLit` are recognized before `intLit`/`decLit` by
  longest match, only when the full shape is present (lexical note 2). `zoneName` is a single token (S-504).
- **Punctuation and optional punctuation:** `.` and `?` are optional terminators (S-149), normalized by S-150
  (one trailing `.`/`?` removed, `?` recorded). A non-final period (as in `25.5`) is part of the token.
- **Comments:** removed before parsing (S-147, lexical note 1). A comment never continues a logical line
  (S-170).
- **Newlines:** preserved as `NEWLINE` tokens; blank and comment-only lines are insignificant (S-147).
- **Error tokens:** an unrecognized character is a lexical error with position; the lexer does not guess.

**5.1.1 Numeric-literal position — a lexer/parser interface decision.**

The grammar's lexical note 4 says `-` is a literal sign only in a *numeric-literal position* (an operand
position or the `retryClause` count slot). This is a **contextual** rule. Two options:

- **(a) Lexer takes a position flag.** The parser tells the lexer "next token is in operand position"; the
  lexer then treats a leading `-` as a sign. This couples the lexer to the parser's position tracking.
- **(b) Lexer always emits `-` as a symbol; the parser assembles unary minus.** The parser's `unaryExpr`
  handles `-` as unary minus, and `intLit` never carries a sign. This keeps the lexer context-free and moves the
  sign decision into the expression parser, where it belongs.

**Recommendation: (b).** It keeps the lexer context-free, matches the grammar's "one numeric-literal grammar"
(lexical note 4), and makes `-1` in operand position parse as `unaryExpr(-, 1)` while `a - b` parses as
`addExpr(a, -, b)`. The `retryClause` count slot (S-706) is then a semantic check: a negative count is
`NegativeRetry`, not a lexing difference. This is a **decision to record** (see Decision Record).

### 5.2 Logical line boundary (S-142 … S-146)

The continuation decision is a loop, not a grammar feature. Pseudocode:

```
function parseLogicalLine():
    tokens = lexPhysicalLine()
    loop:
        # Try to parse a complete statement from the current token buffer.
        result = tryParseStatement(tokens)
        if result is Complete:
            # S-142: a newline terminates when a complete statement is recognised.
            if nextPhysicalLineBeginsContinuationOpener():   # S-146
                # A continuation opener on the next line continues (S-145).
                tokens += lexPhysicalLine()
                continue
            return result
        if result is Incomplete:
            # Termination is grammatically impossible (S-142): continue.
            tokens += lexPhysicalLine()
            continue
        if result is Ambiguous:
            # S-143: the terminating reading wins; if it later fails, reject.
            return result.terminatingReading
        if result is Error:
            return result
```

**The four line-boundary states (S-142/S-143).** The parser must distinguish exactly four cases, and the
distinction is what S-143 protects:

| State | Meaning | Parser action |
|---|---|---|
| **Incomplete — must continue** | the token buffer cannot form a complete statement (unclosed bracket, trailing `,`, trailing `:`, trailing binary operator, missing operand) | consume the next physical line and continue |
| **Complete — next is a new statement** | the buffer forms a complete statement AND the next line does not begin a continuation opener | terminate; the next line is a new statement |
| **Complete — potentially valid continuation** | the buffer forms a complete statement AND the next line begins a continuation opener (S-146) | **S-143: termination wins.** Terminate; the next line is a new statement. If that later fails, reject — do NOT re-parse under the continuation reading. |
| **Ambiguous line-boundary interpretation** | both a complete statement and a continuation are grammatically possible at the same point | **S-143: termination wins.** If the terminating reading later fails, reject, never re-parse. |

**The critical distinction (A3):** "complete statement followed by another statement" and "complete statement
with a potentially valid continuation" are **different** states, and S-143 resolves both the same way:
**termination wins**. The parser must not re-parse a line under the continuation interpretation after the
terminating reading fails. This is a hard rule — no backtracking across a line boundary.

**How each S-145 condition is implemented:**

| Condition | Implementation |
|---|---|
| Unclosed `(` `[` `{` | The lexer tracks bracket depth; a `NEWLINE` at depth > 0 forces continuation. |
| Trailing `,` | The parser's `tryParseStatement` returns `Incomplete` if the last token is `,`. |
| Trailing `:` opening a description block | The parser returns `Incomplete` when a `:` opens a `descBlock` (S-145). |
| Trailing binary operator | `tryParseStatement` returns `Incomplete` if the last token is a binary operator with no right operand. |
| Continuation opener on the next line | Check the first word of the next physical line against the closed set (S-146). |
| Comment-only / blank line | Removed before lexing; never continues or terminates (S-147). |
| EOF | If a construct is unclosed at EOF → `UnclosedStructure`; otherwise EOF terminates. |

**The "can be recognised" test (S-142):** this is the crux. `tryParseStatement` must decide whether the token
buffer forms a complete statement. The implementation is: attempt the selected production; if it consumes all
tokens and reaches a valid end state, it is complete; if it needs more tokens (unclosed bracket, trailing
operator, missing operand), it is incomplete. This is exactly the LL(k) question — see §6.

**S-143 is preserved:** when termination and continuation are both valid, termination wins. A later failure must
not trigger reparsing under the continuation interpretation.

### 5.3 Variant normalizer

```
Source → [Variant Normalizer] → Canonical Source → Lexer → Parser
```

**Contract (registry §0, S-711):**
- Line-local, except V-015, V-018, V-019, V-020 (multi-line).
- Ordered: ascending `V` order, first match wins.
- One pass: no entry re-applied.
- Idempotent: canonical text is left unchanged.
- No semantic model: the rewriter does not know types, scopes, or effects.
- Source-mapped: every rewrite records the original span and the canonical span.

**Implementation:**
- Each entry is a pattern matcher over the *tokenized* line (or over the raw text for the multi-line entries).
- Patterns bind placeholders (`⟨x⟩`) and must use them consistently on both sides.
- A partial match with two possible bindings → `AmbiguousVariant`, no rewrite (registry §0.3).
- V-006's guard: `⟨name⟩` excludes a name beginning with `the task` (S-711).

**Overlap handling:** the registry asserts no two entries match one line (S-194). The normalizer applies first
match in `V` order; if two entries *would* match, that is a registry defect, not a normalizer choice. The
normalizer reports it. Confluence for arbitrary text is **not proven**; the normalizer does not claim it.

**Source mapping:** each rewrite produces a mapping `originalSpan → canonicalSpan`. Diagnostics on rewritten
text report the original span, with the canonical form as context (registry §0.7).

### 5.4 Name resolution (S-154, S-220, S-221)

**Two distinct phases. Name resolution is NOT all post-parse.**

#### 5.4.1 Parse-time symbol resolution (must be available DURING parsing)

| Decision | Rule | Symbol info needed | How maintained |
|---|---|---|---|
| Declaration-aware grammar decisions | S-190, S-220, S-221 | whether a name is a declared/built-in type | symbol table, built as declarations are parsed |
| Longest-resolving-prefix resolution | S-154 | the set of declared names | symbol table |
| Type-versus-value disambiguation (`varDecl`) | S-220, S-221 | whether `X` names a declared/built-in type | symbol table |
| Named-versus-positional argument disambiguation (`arg`) | S-296, S-297 | whether the words before `:` resolve to a declared parameter | parameter table of the enclosing task |
| Module-qualified declaration recognition (`qualifiedRef`) | S-629 | whether `⟨NAME⟩ from ⟨NAME⟩` names a foreign declaration | module export table |
| Parameter named-vs-anonymous (`param`) | S-283 | whether `, which is` or `in ⟨unit⟩` follows | lookahead, not symbol table |

**The `⟨NAME⟩` matcher:** at a `⟨NAME⟩` position, the parser asks the name resolver for the longest word
sequence that (a) the grammar permits at that position and (b) resolves to a declared symbol (S-154). If several
candidates remain, the longest wins; a tie is `AmbiguousName`. No frequency or context heuristic.

**Symbol table maintenance:** the symbol table is threaded through the parse. Declarations are added as they are
completed. Because Natura is line-oriented and declarations precede use in the examples, a single forward pass
suffices for the frozen examples; the parser must not assume this in general (a use before a declaration is a
semantic error, not a parse error). The symbol table is **not** a global mutable singleton — it is a parameter
passed to the statement and expression parsers, so nested scopes (task bodies, control blocks) can be pushed and
popped.

#### 5.4.2 Post-parse semantic resolution (after AST construction)

| Check | Rule |
|---|---|
| Complete AST name validation | every `NameRef` resolves to a declaration |
| Scope and visibility checks | a name is visible where it is used |
| Semantic reference validation | type/scope/effect consistency |

**What is NOT in the lexer:** the lexer does not resolve names. It emits `WORD` tokens. Name assembly is the
resolver's job. The lexer also does not build the symbol table — that is the parser's responsibility, because
declaration discovery is a parse-time activity.

**Boundary rule:** a decision that changes *which production* is selected (type-vs-value, named-vs-positional,
module-qualified) must be made at parse time, because it changes the parse tree. A decision that only validates
an already-built tree (visibility, type consistency) is post-parse. Do not move a parse-time decision to
post-parse: that would change the tree.

### 5.5 Expressions

The expression parser is a direct transcription of §5. Each level is one function:

```
parseExpr()      → parseCondExpr()
parseCondExpr()  → parseOrExpr() [ 'if' parseOrExpr() ','? 'otherwise' parseCondExpr() ]?   # right assoc
parseOrExpr()    → parseAndExpr() ( 'or' parseAndExpr() )*
parseAndExpr()   → parseNotExpr() ( 'and' parseNotExpr() )*
parseNotExpr()   → 'not' parseNotExpr() | parseCmpExpr()
parseCmpExpr()   → parseAddExpr() [ cmpOp parseAddExpr() ]?                                  # non-assoc
parseAddExpr()   → parseMulExpr() ( ('plus'|'minus'|'followed by'|'+'|'-') parseMulExpr() )*
parseMulExpr()   → parseUnaryExpr() ( ('multiplied by'|'divided by'|'*'|'/') parseUnaryExpr() )*
parseUnaryExpr() → ('-'|'negative') parseUnaryExpr() | parsePostfix()
parsePostfix()   → parsePrimary() ( (',' 'or' 'nothing') | ('converted to' parseAtomType()) )*
parsePrimary()   → literal | NAME | NAME's NAME | 'the' NAME | 'the' NAME 'of' postfix
                 | '(' expr ')' | aggregateExpr | collectionExpr | queryExpr | matchExpr
                 | attemptExpr | timeExpr | qualifiedRef | 'a copy of' postfix
```

**Type expressions** (§2, S-708):

```
parseTypeExpr()  → parseAtomType() ( 'or' parseAtomType() )*          # left assoc
parseAtomType()  → parseSimpleType() | parseCompoundType()
                 | ('a'|'an') (simpleType|compoundType)
                 | 'an' 'optional' parseAtomType()
                 | 'optional' parseAtomType()
                 | '(' parseTypeExpr() ')'
```

**AST structure** — see §7.

### 5.6 Error handling

**Diagnostic taxonomy** (mapped to the grammar §7 Rejections table and the spec's error codes):

| Category | Code | Source |
|---|---|---|
| Lexical | `UnterminatedText`, `InvalidEscape`, `UnknownUnit`, `InvalidNumber`, `TrailingComma` | grammar §7, spec |
| Unexpected token | `UnexpectedToken` (proposed, see §5.6.1) | — |
| Unclassifiable statement | `UnclassifiableStatement` | grammar §7 |
| Ambiguous statement | `AmbiguousStatement` | grammar §7 |
| Misplaced clause | `MisplacedClause` | S-702 |
| Unclosed structure | `UnclosedStructure` | grammar §7 |
| Misplaced end marker | `MisplacedEndMarker` | grammar §7 |
| Misplaced otherwise | `MisplacedOtherwise` | grammar §7 |
| Name too long | `NameTooLong` | S-153 |
| Ambiguous name | `AmbiguousName` | S-154 |
| Invalid continuation | `InvalidContinuation` (proposed) | S-142/S-143 |
| Invalid variant | `AmbiguousVariant` | registry §0.3 |
| Semantic | `UnresolvedReference`, `DuplicateDeclaration`, `TypeMismatch`, `NegativeRetry`, `ChainedComparison`, `UnexpectedDescriptionBlock` | spec |

**5.6.1 T-214 error code review.**

`A Score is an Integer between 1 and 2 and 3.` — the head `A` matches `aliasDecl`; the failure is a *trailing
token* after a complete production, not "no production matches the head". `UnclassifiableStatement` is imprecise
here.

The existing taxonomy has no `UnexpectedToken`. The minimal change is to add `UnexpectedToken` for "a complete
statement was parsed but extra tokens remain that no production consumes". This is a **proposed** addition; it
does not change the grammar or the accepted language, only the diagnostic code. It must be recorded as a
diagnostic-taxonomy decision (see Decision Record) and does **not** require a grammar change (S-680 applies to
grammar/registry changes, not to diagnostic codes).

### 5.8 Ambiguity detection

Ordered alternatives are **not** proof of unique derivation. The parser must distinguish four classes of
decision:

| Class | How decided | Detection mechanism |
|---|---|---|
| **Deterministic by construction** | the grammar's structure leaves no choice (e.g. `addExpr`'s operator loop: after a `plus`, only a `mulExpr` can follow) | none needed — the grammar forces it |
| **Requires competing-branch detection** | two alternatives both match the current prefix | the parser must *detect* the competition, not just take the first match |
| **Relies on declaration information** | the choice depends on the symbol table (type-vs-value, named-vs-positional) | the name resolver decides; a tie is `AmbiguousName` |
| **Remains unresolved** | no stated rule covers it | reported as a determinism gap, never silently chosen |

**Competing-branch detection.** For the §7.1 rules, the parser does not simply try alternative A and stop if it
succeeds. It must, where the rule says "longer production wins" or "the following token decides", *scan ahead to
the distinguishing token* and verify that only one alternative is viable. Concretely:

- **Longer production wins** (`aggregateExpr`, `collectionExpr`, `timeExpr`, `queryExpr`, `primary`): the parser
  scans the fixed prefix of each candidate. If two candidates both match the prefix up to the distinguishing
  token, that is a competition; the rule resolves it (longer wins). If the rule does not resolve it, the parser
  reports `AmbiguousStatement`/`AmbiguousName`.
- **Following-token decides** (`param`, `changeTrigger`, `binding`, `creation`, `relationshipMember`,
  `quantifiedCondition`, `paramSection`, `mutation`, `iterationStmt`, `atomType`, `ifStmt`, `replaceTarget`):
  the parser reads the deciding token and selects the branch. If the deciding token is absent or ambiguous, it
  reports, not guesses.
- **Longest listed spelling** (`cmpOp`): the parser matches the longest listed spelling; if two spellings share
  a prefix that is itself a complete spelling, that is a competition the rule must resolve.

**What the parser does NOT do:** it does not treat "alternative A succeeded" as proof that alternative B would
not also succeed. Where a §7.1 rule exists, the parser applies it *and* verifies the competition is resolved. A
competition the rule does not resolve is a defect (S-674), reported, not chosen.

**S-673 is not claimed.** The parser's competing-branch detection makes the §7.1 rules auditable, but it does
not prove that no other ambiguity exists. That is Phase 2's determinism investigation, and it remains open.

### 5.7 Source mapping

Every AST node and every diagnostic carries:

- `file`, `startLine`, `startCol`, `endLine`, `endCol` (original source).
- `canonicalStart`, `canonicalEnd` (post-normalization positions, where different).
- `originalText` (the raw source fragment).
- For rewritten text: the variant entry id and the original→canonical span mapping.

Diagnostics always point at the **original** text the user wrote, with the canonical form shown as context
(registry §0.7).

---

## 6. Lookahead analysis

### 6.1 What is known

- The analyzer reports 136 FIRST overlaps (135 genuine + 1 `hex` tool false positive) across 21 language
  productions.
- §7.1's Lookahead column gives the observed lookahead per production: `cmpOp` 1–4, `aggregateExpr` 2–3,
  `varDecl` 2–3, `collectionExpr` 2–4, `ifStmt` 3, `relationshipMember` 3, `paramSection` 3, others 1–2.
- **Observed maximum: 4** (`cmpOp`).

### 6.2 What is NOT known

- No LL(k) table has been computed. The analyzer computes FIRST sets, not LL(k) tables.
- No FOLLOW-set analysis exists.
- No proof that k tokens suffice for every production.

### 6.3 Design implication

The parser should be written with **unbounded lookahead within a logical line** where needed (the "longer
production wins" rules need to scan ahead to find the distinguishing token), but the *decision procedures* must
be bounded and stated. In practice:

- Most decisions need 1–3 tokens.
- `cmpOp` needs up to 4.
- The "longer production wins" rules (aggregate vs `the ⟨NAME⟩ of postfix`) need to scan until the
  distinguishing token (`of`, `count`, `first`, `elements`, etc.), which is bounded by the production's fixed
  prefix.

The parser should implement each §7.1 rule as a named procedure with a documented lookahead bound. The observed
bound of 4 is a **design target**, not a proven theorem. If a production needs more, the parser must either
handle it or report it as a determinism gap.

---

## 7. AST design

### 7.1 AST vs parse tree

- **Parse tree:** the full derivation, including every nonterminal and every token. Not serialized.
- **AST:** the semantic structure — operators with their operands, statements with their clauses, names resolved
  to declarations. Serialized.

The AST drops grammar scaffolding (e.g. the `orExpr`/`andExpr`/`notExpr` chain collapses to a `BinaryExpr` with
an operator and precedence) but preserves enough to reconstruct the reading.

### 7.2 Node types (initial)

```
Program
  ├── Module? (name)
  ├── Declarations[] (type, entity, alias, task, rule, event, test, constant, var, uses, exports)
  └── Statements[] (transition, binding, fact, query, action, directive, control)

Expression
  ├── Literal (kind, value, unit?)
  ├── NameRef (name, resolvedDecl?)
  ├── PropertyAccess (target, property)
  ├── UnaryExpr (op: not|neg, operand)
  ├── BinaryExpr (op, left, right)          # plus, minus, mul, div, and, or, followed by
  ├── ComparisonExpr (op, left, right)      # non-assoc
  ├── BetweenExpr (value, low, high)
  ├── MembershipExpr (value, collection, negated)
  ├── KindTest (value, atomType)
  ├── ConversionExpr (value, atomType)
  ├── OrNothingExpr (value)
  ├── ConditionalExpr (cond, then, otherwise)
  ├── AggregateExpr (kind, operand, ...)
  ├── CollectionExpr (kind, operands, ...)
  ├── QueryExpr (kind, name, predicate)
  ├── TimeExpr (kind, ...)
  ├── QualifiedRef (kind, name, module)
  └── TypeExpr (union of AtomType)

TypeExpr
  ├── AtomType (simple | compound | optional | article | parenthesized)
  └── UnionType (members[])

Statement
  ├── Transition (target, op, value)
  ├── Binding (value, name)
  ├── Fact (target, property, value)
  ├── Query (kind, ...)
  ├── Action (kind, ...)
  ├── Directive (kind, ...)
  ├── Control (kind, ...)
  └── Clause (expect | retry)
```

### 7.3 Serialization

AST serializes to a stable JSON schema (node type, source span, fields). The schema is versioned. Serialization
must be deterministic (no hash-order dependence) so the same input always produces the same output — a
requirement for the determinism tests (S-678).

### 7.4 Uniqueness

The AST is unique iff the parse is unique. The parser must reject (not guess) when two derivations are possible
(S-674). The §7.1 rules are the mechanism; if a rule is ambiguous, the parser reports `AmbiguousStatement` or
`AmbiguousName`, never a silent choice.

---

## 8. What the architecture does NOT decide

- It does not prove S-673. That is Phase 2 (determinism investigation) and the parser's conformance testing.
- It does not implement a runtime.
- It does not change the grammar, the registry, or the eight statement categories.
- It does not introduce implicit precedence habits; every choice is a stated §7.1 rule.

---

## 9. Open questions for the decision record

1. Numeric-literal position: lexer flag (a) vs parser-assembled unary minus (b). **Recommend (b).**
2. T-214 error code: add `UnexpectedToken`? **Recommend yes, as a diagnostic-taxonomy addition.**
3. Lookahead mechanism: bounded lookahead vs scan-ahead for "longer production wins". **Recommend scan-ahead
   within the fixed prefix, bounded by the production.**
4. AST serialization format: JSON. **Recommend JSON with a versioned schema.**
5. Test framework: **xUnit** via `dotnet test` (approved, D-P24).
6. Implementation language: **C# / .NET 10 LTS** (approved, D-P23). Typed sealed-record AST, System.Text.Json
   canonical serialization, PowerShell retained for grammar/registry tooling and build orchestration.

These are recorded in `Parser_Architecture_Decision_Record.md` and, where they need user approval, flagged there.