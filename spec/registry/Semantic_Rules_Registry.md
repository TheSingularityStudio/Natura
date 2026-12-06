# Natura Semantic Rules Registry

**Generated from:** `Natura_Language_Specification_0.4_Collection_Update.md` (S-01 … S-137) and `Natura_Language_Specification_0.5.md` (S-138 … S-711).
**Do not edit by hand:** regenerate with `tools/build_registry.ps1` so the index cannot drift from the specification.

| Range | Count | Status |
|---|---|---|
| S-01 … S-75 | 75 | **Confirmed** |
| S-76 … S-137 | 62 | **Recommended and adopted** (0.4 collection semantics) |
| S-138 … S-712 | 575 | **Recommended and adopted** (0.5) |
| S-489, S-568, S-695 | 3 | **Withdrawn** (0.5.1) |

## Status vocabulary

| Label | Meaning |
|---|---|
| **Confirmed** | Established by the user or by the accepted 0.4 baseline. Cannot change without an explicit, recorded revision. |
| **Recommended and adopted** | Selected under delegated design authority. May be revised by a recorded revision. |
| **Pending user decision** | Awaits the user. No rule in this registry is in this class. |
| **Reserved for future version** | Stated as out of scope by a rule that says so. |
| **Deprecated** | Still functional; scheduled for removal in a major version (S-686). |
| **Withdrawn** | Appeared in a draft of a revision and was withdrawn before that revision was released. The identifier and text are retained for traceability; a withdrawn rule is not a current language capability, is not derivable from the grammar, and must not be used by an example or a test (D-081, S-691). |

## Withdrawn rules

These rules are listed in Part B with a **(Withdrawn)** marker. They keep their identifiers (D-003) but are not
current capabilities.

| ID | Title | Section |
|---|---|---|
| S-489 | Retry. | Part XI — Events and Reactive Behaviour |
| S-568 | Fallback. | Part XV — Errors and Safety |
| S-695 | Fallback value. | Part XXIV — Versioning and Compatibility |

## Revision history

Every change to a previously published rule is recorded here. Ruled text is never silently rewritten.

| Revision | Rule(s) | Change | Consequence |
|---|---|---|---|
| R-01 | S-08 | Scope narrowed: S-08 now governs nested control blocks only; declaration bodies close by S-01/S-11. | Makes every 0.4 declaration example legal without weakening nested-closure checking. |
| R-02 | 0.4 §37 pipeline | "AI-assisted interpretation" removed from the pipeline; AI is authoring-time only. | Compilation is deterministic; `compile(source)` contains no model call. |
| R-03 | S-74 | Trailing sentence superseded: the null literal is `nothing`. | All other content of S-74 unchanged. |
| R-04 | S-91 | `Find any` redefined as "first match in traversal order", identical to `Find the first`; Boolean existential forms separated. | Removes the only conflict between S-91 and S-101. |
| R-05 | 0.4 §5 literal table | Literal registry split: seven token-level literal forms plus calendar literals defined in Part XII. | Keeps the 0.4 table authoritative without contradicting the time model. |
| R-06 | S-619 | Passing a handle grants a borrow; the callee may not store it. | No change to observable behaviour; removes an ambiguity. |
| R-07 | S-174 | Scoping sentence added: a body clause (S-692) is not a statement and is not classified by S-174. | Keeps the closed registry literally accurate without opening a ninth category. |
| R-08 | S-309 | Illustrative program canonicalised: `Try to run the task Calculate the average with the scores.` replaces `Try to calculate the average of the scores.` | The illustration now uses a form the grammar derives; no semantic change (S-672). |
| R-09 | S-692 … S-695 | New rules: body clauses, test assertion, retry policy, fallback value. | `Expect`, `Retry` and `Use` are clause-only and confined to their owners; no new statement category. Amended by R-12 and R-15. |
| R-10 | Grammar `actionStmt`, `effectAction` | `retryStmt` removed from Action (S-694); `openStmt` removed because no rule states an opening form (S-618, S-645). | Narrows acceptance of two forms the specification never defined (S-690); no program with defined behaviour changes meaning. |
| R-11 | Grammar §0 | The "unambiguous by construction" claim is replaced by a structural-closure statement; S-673 is no longer claimed. | Removes an unsupported claim; S-673 itself remains in force unchanged. |
| R-12 | S-568, S-695 | `Use` removed from the language; both rules withdrawn (D-078). `useClause` and `attemptBranch` removed from the grammar. | No fallback clause exists and no replacement keyword is introduced. A failure branch is ordinary statements (S-309, S-310). `Use` was never derivable in a released grammar, so no accepted program changes meaning. |
| R-13 | S-489 | Handler retry withdrawn (D-079); `retryClause` is no longer reachable from `eventDecl`. | No retry capability for event handlers; `UnboundedRetry` is no longer reachable. Handler retry recorded as Q-035. No defined program changes meaning. |
| R-14 | S-694 | Retry policy narrowed to the attempt position only. | One legal position, confined by grammar; a `Retry` elsewhere is `MisplacedClause` (S-702). |
| R-15 | S-696 … S-701 | New rules completing attempt retry: retry unit, counting, outcome and error identity, state and effects, termination, wait. | Attempt retry now has a complete, testable execution model. No other rule changes meaning (S-691). |
| R-16 | S-174, S-692 | Closed clause set reduced to `Expect` and `Retry`. | The statement-category registry stays literally accurate; still no ninth category. |
| R-17 | Grammar `eventDecl`, `ifStmt` | `retryClause?` removed from `eventDecl`; a failure branch is `statement*`. | Narrows acceptance of two forms whose semantics were undefined (S-690); no program with defined behaviour changes meaning. |
| R-18 | S-702 (new) | Clause heads classified as a third closed category. | `Expect`/`Retry` are neither reserved heads (S-156) nor contextual words (S-157); both closed lists are unchanged. A misplaced clause is `MisplacedClause`. |
| R-19 | S-493 | The sentence promising `the firing identity` for retried deliveries is removed; a firing is delivered once and a handler failure is reported (S-488, S-491). | No rule expressed `the firing identity` and handler retry is withdrawn. No defined program changes meaning; a promised but unimplementable value is no longer promised. |
| R-20 | Grammar `tryStmt` | The explicit `NEWLINE` after the attempted action and its optional `Retry` clause is removed. `actionStmt` and `retryClause` already consume their own line terminator. | The first body statement may begin on the very next line, as S-147 requires; before the change the production demanded an empty line. `check_grammar.ps1` check [9] now detects any production that consumes a line boundary twice. No defined program changes meaning. |
| R-21 | S-309, S-311, S-563; S-703, S-704 (new) | The error object of a failed attempt is a read-only reference, may be bound as itself, and is neither a conversion nor a result. | Makes the S-309 illustration derivable and non-contradictory: S-311 and S-563 forbid error-to-value conversion, and S-703/S-704 keep the object, its type, and its identity intact. No existing rule changes meaning (S-691). |
| R-22 | S-565, S-566; S-705 (new) | Diagnostic order fixed: feasibility before exhaustiveness; an impossible test handles nothing; both findings may be reported. | Removes the missing precedence between `ImpossibleErrorTest` and `IncompleteErrorHandling` without a second priority system: S-580 still governs cascade suppression and S-582 output order. |
| R-23 | S-694, S-697; S-706 (new); grammar lexical note 4 | The `Retry` count slot is named a numeric-literal position. | `Retry -1 times` lexes as one `intLit` and reaches `NegativeRetry`; there is still exactly one numeric literal grammar. `Retry 1.5 times` does not derive. |
| R-24 | S-567, S-694, S-701; grammar note 13 | The `waiting` phrase is optional in every statement of the retry policy, and no wait occurs outside the gaps between attempts. | Removes the reading that a wait is mandatory or implicit. `Retry ⟨n⟩ times.` performs `n + 1` attempts with no pause; the `between attempts` phrase adds no meaning. |
| R-25 | Grammar `attemptExpr`; expression note 8 | The attempt expression names only `the attempt` (D-089). | `the result of the task` and `the error of the task` lose their attempt meaning and read only as the property access of S-207. No statement whose rule defines a result loses its binding form: S-300 and S-429 carry it. |
| R-26 | Grammar `nameRef`, `genericRef`, `varDecl`, `keyMember`, `mutation`, `deletion`, `notification`, `payloadClause`, `changeTrigger`, `conditionPhrase`, `creation`, `closeStmt`, `channelSend`, `channelReceive`, `clockDirective`, `advanceStmt`; §7 table | The article forms the rules already describe are made derivable, `are` is accepted as a plural declaration subject, and the identity-key member may state its type (D-090). | Widens only the reference shape, not name matching: §7 already fixed a leading `the` as the article (S-155). `are` declares the same variable (S-220). No meaning changes (S-691). |
| R-27 | S-707 (new); S-704.4 | Branch-local binding visibility is stated: one conditional is one control block, a branch binding is visible to the enclosing block's end marker, and it is never assumed initialised where its branch did not run (D-091). | Closes Q-043. The diagnostic on the unguarded path is `UninitializedRead`, not `UnresolvedReference`. Adds no scope kind and changes no accepted program. |
| R-28 | S-300, S-429 | The statement result handle belongs to every statement whose rule defines a result — invocation, query, and collection action — and is bound by the next `Store the result as ⟨name⟩` (D-092). | S-428 already gave queries a result and S-429 required binding it; S-300 named invocations only. Unifies the form without adding one. |
| R-29 | S-478 | The unnamed-rule surface is not part of 0.5.1: the sentence is `UnclassifiableStatement`, and every rule carries a `Rule:` header (D-093). | No production ever existed for the sentence and its canonical name was undefined. Narrows acceptance under S-690; the deferred design is Q-045. |
| R-30 | S-197, S-236 | The identity-key member may state its type before the key phrase. | Matches the canonical reference and the grammar; the untyped form stays valid. Part of D-090. |
| R-31 | `tools/check_grammar.ps1` checks [9]–[10]; `tools/test_grammar_checker.ps1` (new) | The line-boundary check models optional tokens and optional groups and reports syntax it does not model; check [10] verifies every statement form ends exactly one line; the regression script proves both directions on temporary copies (D-094). | Tools only; no normative consequence. The tracked grammar is never edited by the tests. |
| R-32 | S-297 | The separator sentence is corrected: a separator may precede a named argument's parameter name but may never become part of it, which is what S-296 and both examples already showed. | Editorial correction of a self-contradicting sentence. No accepted program changes meaning (S-691); closes Q-048. |
| R-33 | S-602, S-603 (reference only) | No rule text changed. The audit entry that called a `Shared` increment inside a parallel branch undefined was wrong: S-602 permits the write through a declared `Shared` container and S-603 names the form as one linearizable operation. | Confirms, and does not widen, the existing concurrency permission. Closes Q-049. No accepted program changes meaning. |
| R-34 | S-511 | States that advancing a declared clock is not a capability, because S-585's operation words name no operation for it; no `Effects:` entry is required, while a clock read still needs `Time` where S-509 requires it. | Names an existing gap in the effect vocabulary instead of inventing an operation word. No accepted program changes meaning; the module-level effect question stays Q-046. |
| R-35 | Examples 01, 03, 05, 07b; S-583 (reference only) | Examples no longer depend on an unstated rule: 01 and 03 attribute `State modification` to a task, 05 drops a `Raise` whose capability cannot be declared, 07b does not rely on rebinding. | Example-only repair under S-583; no rule text changed and no meaning changed. Q-036, Q-046 and Q-047 stay open. |
| R-36 | S-585 | States that an entry's operation is always one of the listed words, so a State modification entry reads Write to the program state.; Modify is not an operation word. | The canonical reference and four examples used Modify, which the grammar never accepted. The examples and the reference were corrected rather than the closed operation list widened. Closes an inconsistency between S-585, the grammar, and the canonical reference; no capability changes. |
| R-37 | S-300 | A creation also produces a result handle, because S-245 already says it returns a reference; the rule now states which statements have no handle at all. | Aligns the rule with S-245 and with the grammar: Store the result as ⟨name⟩ may follow a creation. States explicitly that a transition, fact, deletion, mutation, effect action, directive or control construct has no handle. No existing program changes meaning. |
| R-38 | S-708 (new); grammar §2 | Type expressions are layered: `optional` binds tighter than `or`; `or` is left-associative; `either` is a flat prefix and does not nest. The previous `typeExpr = ... | typeExpr 'or' typeExpr` was directly left-recursive and gave `A or B or C` two derivations. | Removes the only left recursion in the grammar. The accepted string set is unchanged; one of two readings is chosen and stated. No runtime meaning changes. |
| R-39 | S-709 (new); grammar §7.1 | Every FIRST-set overlap between alternatives is resolved by exactly one rule keyed by production; an unlisted overlap is a defect. | Makes the resolution table auditable against `tools/analyze_grammar.ps1` output. States no new meaning; it records the rules a parser already needs. |
| R-40 | Grammar `collectionType` | `List` removed from tier 1: it is a registry spelling (V-011) and its tier-1 production competed with `collection` for the same tokens. | Tier-1 text narrows; the language does not, because V-011 rewrites `a List of T` to `a collection of T`. No accepted program changes meaning. |
| R-41 | S-710, S-711 (new); S-144; registry §0; V-006 | Continuation is stated to be decided at the line boundary, so no production carries ⟦CONT⟧; the rewriter is one pass, and V-006 excludes `the task` so canonical text is not rewritten again. | Removes a declared-but-unused annotation and closes an idempotence hole (`Run the task X` would otherwise become `Run the task the task X`). No meaning changes. |
| R-42 | Grammar §7.1 (`cmpRhs`, `pattern`); expression note 7; S-164, S-287, S-396 (cited) | Q-052 resolution (D-P28, Option C): a bare `nothing` in any `cmpRhs`-accepting position (`cmpRhs`, `conditionPhrase`, `elementPredicate`, `isStmt`, `queryExpr`) is the Null state test (S-287), not a null literal value; a null literal comparison is written `is equal to nothing` (S-164). In `pattern` position, `nothing` is the explicit null pattern (S-396), not the `literal → nullLit` path. The rule is a precedence/exclusion rule: in a position that also accepts `expr`, the independent `expr → literal → nullLit` reading is excluded from the canonical parse relation. | Resolves the `nothing`/`nullLit` ambiguity found by the Phase 2 determinism investigation. A stated rule, not a grammar change; the accepted string set is unchanged. No runtime meaning changes. Approved by the user (D-P28). |

## Part A — 0.4 baseline rules (S-01 … S-137)

| ID | Title | Section |
|---|---|---|
| S-01 | Same-Level Declaration Termination | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-02 | Cross-Category Same-Level Termination | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-03 | Ordinary Statements Do Not Terminate Scope | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-04 | Return to Parent Scope | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-05 | Nested Scope Protection | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-06 | Optional Explicit Closure | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-07 | Strict Closure Order | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-08 | Nested Structures Require Explicit Closure | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-09 | Canonical End Marker | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-10 | Required Article in End Marker | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-11 | Top-Level Termination | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-12 | Structural Declaration Registry | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-13 | Canonical Declaration Forms | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-14 | Approved Declaration Variants | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-15 | Natural Declaration Flexibility | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-16 | AI Interpretation Authority | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-17 | Semantic Declaration Classification | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-18 | Independent Declaration Categories | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-19 | Declaration Region | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-20 | Multi-Pass Semantic Analysis | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-21 | Declaration Order Independence | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-22 | Declaration Dependencies | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-23 | Forward References | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-24 | Self-Reference | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-25 | Mutual References | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-26 | Unresolved References | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-27 | Dependency Categories | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-28 | Rule Dependency Layers | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-29 | Dependency Graph | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-30 | Circular Rule Detection | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-31 | Deterministic Rule Evaluation | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-32 | Task Dependency Layers | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-33 | Task Dependency Graph | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-34 | Circular Task Detection | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-35 | Deterministic Task Scheduling | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-36 | Task Definition and Invocation Separation | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-37 | No Implicit Invocation | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-38 | Invocation Result Identity | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-39 | Explicit Task Caching | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-40 | Cache Validity | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-41 | Caching Must Preserve Semantics | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-42 | Task Effect Classification | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-43 | Explicit Effect Declaration | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-44 | Pure Task Restrictions | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-45 | Effectful Task Restrictions | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-46 | Effect-Aware Optimization | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-47 | Hybrid Effect Declaration | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-48 | Effect Category Registry | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-49 | Effect Specification | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-50 | Effect Declaration Enforcement | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-51 | Effect Propagation | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-52 | Default Failure Behavior | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-53 | Explicit Recovery Strategy | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-54 | Error Propagation | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-55 | Error and Result Separation | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-56 | Recovery Determinism | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-57 | Default Single Result | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-58 | Named Multiple Results | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-59 | Result Identity | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-60 | Result Availability | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-61 | Result Type Consistency | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-62 | Hybrid Parameter Model | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-63 | Positional Arguments | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-64 | Named Arguments | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-65 | Mixed Argument Binding | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-66 | Parameter Type Consistency | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-67 | Required Parameters by Default | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-68 | Explicit Default Values | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-69 | Default Value Type Consistency | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-70 | Explicit Argument Overrides | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-71 | Default Value Determinism | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-72 | Parameter Optionality | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-73 | Parameter Nullability | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-74 | Missing and Empty Distinction | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-75 | Default Value Interaction | Part XII — Natura 0.4 Semantic Scope and Task Semantics |
| S-76 | Variable-Length Collections | Part XIV — Natura 0.4 Collection Semantics |
| S-77 | Collection Cardinality Constraints | Part XIV — Natura 0.4 Collection Semantics |
| S-78 | Empty Collection Semantics | Part XIV — Natura 0.4 Collection Semantics |
| S-79 | Element Type Consistency | Part XIV — Natura 0.4 Collection Semantics |
| S-80 | Element Constraints | Part XIV — Natura 0.4 Collection Semantics |
| S-81 | Collection Element Nullability | Part XIV — Natura 0.4 Collection Semantics |
| S-82 | Ordered Collection Default | Part XIV — Natura 0.4 Collection Semantics |
| S-83 | Duplicate Element Policy | Part XIV — Natura 0.4 Collection Semantics |
| S-84 | Nested Collections | Part XIV — Natura 0.4 Collection Semantics |
| S-85 | Homogeneous Collection Default | Part XIV — Natura 0.4 Collection Semantics |
| S-86 | Deterministic Set Iteration | Part XIV — Natura 0.4 Collection Semantics |
| S-87 | Adding Elements | Part XIV — Natura 0.4 Collection Semantics |
| S-88 | Removing Elements | Part XIV — Natura 0.4 Collection Semantics |
| S-89 | Replacing Elements | Part XIV — Natura 0.4 Collection Semantics |
| S-90 | Filtering | Part XIV — Natura 0.4 Collection Semantics |
| S-91 | Finding | Part XIV — Natura 0.4 Collection Semantics |
| S-92 | Membership | Part XIV — Natura 0.4 Collection Semantics |
| S-93 | Mapping | Part XIV — Natura 0.4 Collection Semantics |
| S-94 | Transformation Type | Part XIV — Natura 0.4 Collection Semantics |
| S-95 | Sorting | Part XIV — Natura 0.4 Collection Semantics |
| S-96 | Combining Collections | Part XIV — Natura 0.4 Collection Semantics |
| S-97 | Set Operations | Part XIV — Natura 0.4 Collection Semantics |
| S-98 | Aggregation | Part XIV — Natura 0.4 Collection Semantics |
| S-99 | Non-Mutating Operations by Default | Part XIV — Natura 0.4 Collection Semantics |
| S-100 | Explicit Mutation | Part XIV — Natura 0.4 Collection Semantics |
| S-101 | Deterministic Collection Operations | Part XIV — Natura 0.4 Collection Semantics |
| S-102 | Composable Collection Expressions | Part XIV — Natura 0.4 Collection Semantics |
| S-103 | Expression Equivalence | Part XIV — Natura 0.4 Collection Semantics |
| S-104 | Eager Evaluation | Part XIV — Natura 0.4 Collection Semantics |
| S-105 | Explicit Lazy Evaluation | Part XIV — Natura 0.4 Collection Semantics |
| S-106 | Lazy Evaluation Semantics | Part XIV — Natura 0.4 Collection Semantics |
| S-107 | Explicit Infinite Collections | Part XIV — Natura 0.4 Collection Semantics |
| S-108 | Finite Consumption of Infinite Collections | Part XIV — Natura 0.4 Collection Semantics |
| S-109 | Termination Requirements | Part XIV — Natura 0.4 Collection Semantics |
| S-110 | Explicit Parallel Processing | Part XIV — Natura 0.4 Collection Semantics |
| S-111 | Parallel Determinism | Part XIV — Natura 0.4 Collection Semantics |
| S-112 | Parallel Effect Restrictions | Part XIV — Natura 0.4 Collection Semantics |
| S-113 | Lazy Collection Replayability | Part XIV — Natura 0.4 Collection Semantics |
| S-114 | Collection Materialization | Part XIV — Natura 0.4 Collection Semantics |
| S-115 | Collection Resource Limits | Part XIV — Natura 0.4 Collection Semantics |
| S-116 | Collection Cancellation | Part XIV — Natura 0.4 Collection Semantics |
| S-117 | Collection Task Parameters | Part XIV — Natura 0.4 Collection Semantics |
| S-118 | Collection Task Results | Part XIV — Natura 0.4 Collection Semantics |
| S-119 | Immutable Value Semantics | Part XIV — Natura 0.4 Collection Semantics |
| S-120 | Collection Result Validation | Part XIV — Natura 0.4 Collection Semantics |
| S-121 | Empty Collection Results | Part XIV — Natura 0.4 Collection Semantics |
| S-122 | Lazy Collection Results | Part XIV — Natura 0.4 Collection Semantics |
| S-123 | Lazy Result Lifetime | Part XIV — Natura 0.4 Collection Semantics |
| S-124 | Collection Forwarding | Part XIV — Natura 0.4 Collection Semantics |
| S-125 | No Implicit Flattening | Part XIV — Natura 0.4 Collection Semantics |
| S-126 | Task-Based Collection Mapping | Part XIV — Natura 0.4 Collection Semantics |
| S-127 | Parallel Task Mapping | Part XIV — Natura 0.4 Collection Semantics |
| S-128 | Collection Constraints in Rules | Part XIV — Natura 0.4 Collection Semantics |
| S-129 | Universal Quantification | Part XIV — Natura 0.4 Collection Semantics |
| S-130 | Existential Quantification | Part XIV — Natura 0.4 Collection Semantics |
| S-131 | Negative Quantification | Part XIV — Natura 0.4 Collection Semantics |
| S-132 | Quantification over Empty Collections | Part XIV — Natura 0.4 Collection Semantics |
| S-133 | Rule Evaluation Snapshot | Part XIV — Natura 0.4 Collection Semantics |
| S-134 | Rule Re-evaluation | Part XIV — Natura 0.4 Collection Semantics |
| S-135 | Cross-Collection Constraints | Part XIV — Natura 0.4 Collection Semantics |
| S-136 | Pure Rule Evaluation | Part XIV — Natura 0.4 Collection Semantics |
| S-137 | Rule Violation Handling | Part XIV — Natura 0.4 Collection Semantics |

## Part B — 0.5 rules (S-138 … S-711)

| ID | Title | Section |
|---|---|---|
| S-138 | Source unit. | Part I — Lexical Structure and Basic Syntax |
| S-139 | Source structure. | Part I — Lexical Structure and Basic Syntax |
| S-140 | File extension. | Part I — Lexical Structure and Basic Syntax |
| S-141 | Logical line. | Part I — Lexical Structure and Basic Syntax |
| S-142 | Termination preference. | Part I — Lexical Structure and Basic Syntax |
| S-143 | Determinism of the preference. | Part I — Lexical Structure and Basic Syntax |
| S-144 | Declared continuation. | Part I — Lexical Structure and Basic Syntax |
| S-145 | Description blocks and structural continuation. | Part I — Lexical Structure and Basic Syntax |
| S-146 | Continuation openers (closed set). | Part I — Lexical Structure and Basic Syntax |
| S-147 | Blank lines. | Part I — Lexical Structure and Basic Syntax |
| S-148 | Indentation. | Part I — Lexical Structure and Basic Syntax |
| S-149 | Statement terminators. | Part I — Lexical Structure and Basic Syntax |
| S-150 | Terminator normalization. | Part I — Lexical Structure and Basic Syntax |
| S-151 | Word. | Part I — Lexical Structure and Basic Syntax |
| S-152 | Name. | Part I — Lexical Structure and Basic Syntax |
| S-153 | Name length. | Part I — Lexical Structure and Basic Syntax |
| S-154 | Longest-match with grammatical constraint. | Part I — Lexical Structure and Basic Syntax |
| S-155 | Connector words inside names. | Part I — Lexical Structure and Basic Syntax |
| S-156 | Reserved structural heads. | Part I — Lexical Structure and Basic Syntax |
| S-157 | Contextual words. | Part I — Lexical Structure and Basic Syntax |
| S-158 | Case handling. | Part I — Lexical Structure and Basic Syntax |
| S-159 | Identity of names. | Part I — Lexical Structure and Basic Syntax |
| S-160 | Closed literal registry. | Part I — Lexical Structure and Basic Syntax |
| S-161 | Integer format. | Part I — Lexical Structure and Basic Syntax |
| S-162 | Decimal format. | Part I — Lexical Structure and Basic Syntax |
| S-163 | Boolean literal. | Part I — Lexical Structure and Basic Syntax |
| S-164 | Null literal. | Part I — Lexical Structure and Basic Syntax |
| S-165 | Text literal and escaping. | Part I — Lexical Structure and Basic Syntax |
| S-166 | Collection literal. | Part I — Lexical Structure and Basic Syntax |
| S-167 | Literal typing by context. | Part I — Lexical Structure and Basic Syntax |
| S-168 | Comment. | Part I — Lexical Structure and Basic Syntax |
| S-169 | Documentation comment. | Part I — Lexical Structure and Basic Syntax |
| S-170 | Comment termination. | Part I — Lexical Structure and Basic Syntax |
| S-171 | Normalization. | Part I — Lexical Structure and Basic Syntax |
| S-172 | Empty text is not null. | Part I — Lexical Structure and Basic Syntax |
| S-173 | Character classes. | Part I — Lexical Structure and Basic Syntax |
| S-174 | Closed statement-category registry. | Part I — Lexical Structure and Basic Syntax |
| S-175 | No category, no execution. | Part I — Lexical Structure and Basic Syntax |
| S-176 | No implicit promotion of prose. | Part I — Lexical Structure and Basic Syntax |
| S-177 | No implicit execution. | Part I — Lexical Structure and Basic Syntax |
| S-178 | Quantity. | Part I — Lexical Structure and Basic Syntax |
| S-179 | Closed unit registry. | Part I — Lexical Structure and Basic Syntax |
| S-180 | Ambiguity prevention. | Part I — Lexical Structure and Basic Syntax |
| S-181 | Dimensional checking. | Part I — Lexical Structure and Basic Syntax |
| S-182 | Explicit unit conversion. | Part I — Lexical Structure and Basic Syntax |
| S-183 | Dimensionless by default. | Part I — Lexical Structure and Basic Syntax |
| S-184 | Duration. | Part I — Lexical Structure and Basic Syntax |
| S-185 | Declared units. | Part I — Lexical Structure and Basic Syntax |
| S-186 | Quantity equality. | Part I — Lexical Structure and Basic Syntax |
| S-187 | Quantities in text. | Part I — Lexical Structure and Basic Syntax |
| S-188 | Declaration region. | Part II — Declaration System |
| S-189 | Canonical declaration forms. | Part II — Declaration System |
| S-190 | Declaration heads are unambiguous. | Part II — Declaration System |
| S-191 | Declaration body extent. | Part II — Declaration System |
| S-192 | Explicit end markers. | Part II — Declaration System |
| S-193 | Approved variants. | Part II — Declaration System |
| S-194 | Variant safety. | Part II — Declaration System |
| S-195 | Duplicate declarations. | Part II — Declaration System |
| S-196 | Type declaration form. | Part II — Declaration System |
| S-197 | Member lines. | Part II — Declaration System |
| S-198 | Member block extent. | Part II — Declaration System |
| S-199 | Type membership is nominal. | Part II — Declaration System |
| S-200 | Inheritance. | Part II — Declaration System |
| S-201 | Local types. | Part II — Declaration System |
| S-202 | Entity declaration form. | Part II — Declaration System |
| S-203 | Entity identity. | Part II — Declaration System |
| S-204 | Entity declaration is not a statement inside a body. | Part II — Declaration System |
| S-205 | Entity facts at declaration. | Part II — Declaration System |
| S-206 | The `years old` variant. | Part II — Declaration System |
| S-207 | Property access. | Part II — Declaration System |
| S-208 | Property mutability. | Part II — Declaration System |
| S-209 | Relationship declaration. | Part II — Declaration System |
| S-210 | Relationship integrity. | Part II — Declaration System |
| S-211 | Relationship traversal. | Part II — Declaration System |
| S-212 | Derived property. | Part II — Declaration System |
| S-213 | Derived property recursion. | Part II — Declaration System |
| S-214 | Task declaration. | Part II — Declaration System |
| S-215 | Rule declaration. | Part II — Declaration System |
| S-216 | Event declaration. | Part II — Declaration System |
| S-217 | Module declaration. | Part II — Declaration System |
| S-218 | Declarations are not executed. | Part II — Declaration System |
| S-219 | Constant declaration. | Part II — Declaration System |
| S-220 | Variable declaration. | Part II — Declaration System |
| S-221 | Declaration without an initializer. | Part II — Declaration System |
| S-222 | Implicit declaration is still a declaration. | Part II — Declaration System |
| S-223 | Scope level of declarations. | Part II — Declaration System |
| S-224 | Closed modifier registry. | Part II — Declaration System |
| S-225 | Directive statements. | Part II — Declaration System |
| S-226 | Visibility. | Part II — Declaration System |
| S-227 | Export form. | Part II — Declaration System |
| S-228 | Order independence. | Part II — Declaration System |
| S-229 | Initialization dependency. | Part II — Declaration System |
| S-230 | Forward reference. | Part II — Declaration System |
| S-231 | Unresolved reference. | Part II — Declaration System |
| S-232 | Entity. | Part III — Semantic Core |
| S-233 | Identity. | Part III — Semantic Core |
| S-234 | Identity comparison. | Part III — Semantic Core |
| S-235 | Value equality. | Part III — Semantic Core |
| S-236 | Identity key. | Part III — Semantic Core |
| S-237 | Kind comparison. | Part III — Semantic Core |
| S-238 | References versus values. | Part III — Semantic Core |
| S-239 | Fact statement. | Part III — Semantic Core |
| S-240 | Fact statement versus declaration. | Part III — Semantic Core |
| S-241 | Repeating a fact is not assignment. | Part III — Semantic Core |
| S-242 | Transition is the only mutation. | Part III — Semantic Core |
| S-243 | State and snapshot. | Part III — Semantic Core |
| S-244 | Consistency boundary. | Part III — Semantic Core |
| S-245 | Creation. | Part III — Semantic Core |
| S-246 | Required members at creation. | Part III — Semantic Core |
| S-247 | Lifecycle. | Part III — Semantic Core |
| S-248 | Deletion. | Part III — Semantic Core |
| S-249 | Dangling references. | Part III — Semantic Core |
| S-250 | No resurrection. | Part III — Semantic Core |
| S-251 | Type invariants. | Part III — Semantic Core |
| S-252 | Invariant scope. | Part III — Semantic Core |
| S-253 | Invariant purity. | Part III — Semantic Core |
| S-254 | Invariant reporting. | Part III — Semantic Core |
| S-255 | Variable. | Part IV — Variables, State, and Assignment |
| S-256 | Declared type fixes the variable. | Part IV — Variables, State, and Assignment |
| S-257 | Initialization is not assignment. | Part IV — Variables, State, and Assignment |
| S-258 | Definite assignment. | Part IV — Variables, State, and Assignment |
| S-259 | Transition forms. | Part IV — Variables, State, and Assignment |
| S-260 | Evaluation order of a transition. | Part IV — Variables, State, and Assignment |
| S-261 | Transition preconditions. | Part IV — Variables, State, and Assignment |
| S-262 | Compound transitions. | Part IV — Variables, State, and Assignment |
| S-263 | No implicit simultaneous assignment. | Part IV — Variables, State, and Assignment |
| S-264 | Transition failure leaves no trace. | Part IV — Variables, State, and Assignment |
| S-265 | Immutable by default. | Part IV — Variables, State, and Assignment |
| S-266 | Immutable bindings. | Part IV — Variables, State, and Assignment |
| S-267 | Sharing is invisible. | Part IV — Variables, State, and Assignment |
| S-268 | Local state. | Part IV — Variables, State, and Assignment |
| S-269 | Program state. | Part IV — Variables, State, and Assignment |
| S-270 | Shared state. | Part IV — Variables, State, and Assignment |
| S-271 | Persistent state. | Part IV — Variables, State, and Assignment |
| S-272 | Ownership of state. | Part IV — Variables, State, and Assignment |
| S-273 | Snapshot boundary. | Part IV — Variables, State, and Assignment |
| S-274 | State version. | Part IV — Variables, State, and Assignment |
| S-275 | Consistency of a read. | Part IV — Variables, State, and Assignment |
| S-276 | Lifetime of local state. | Part IV — Variables, State, and Assignment |
| S-277 | Restoration and migration. | Part IV — Variables, State, and Assignment |
| S-278 | Task body sections. | Part V — Tasks |
| S-279 | Parameter section. | Part V — Tasks |
| S-280 | Result section. | Part V — Tasks |
| S-281 | Implicit return. | Part V — Tasks |
| S-282 | Task purity. | Part V — Tasks |
| S-283 | Parameter form. | Part V — Tasks |
| S-284 | Required by default. | Part V — Tasks |
| S-285 | Omission and defaults. | Part V — Tasks |
| S-286 | Nullability is separate from omission. | Part V — Tasks |
| S-287 | The three binding states. | Part V — Tasks |
| S-288 | Default evaluation. | Part V — Tasks |
| S-289 | Parameter constraints. | Part V — Tasks |
| S-290 | Parameters are local immutable bindings. | Part V — Tasks |
| S-291 | Parameter order. | Part V — Tasks |
| S-292 | Duplicate parameter names. | Part V — Tasks |
| S-293 | Variadic parameters. | Part V — Tasks |
| S-294 | Invocation form. | Part V — Tasks |
| S-295 | No implicit invocation. | Part V — Tasks |
| S-296 | Argument list. | Part V — Tasks |
| S-297 | Separator rule. | Part V — Tasks |
| S-298 | Binding algorithm. | Part V — Tasks |
| S-299 | Argument typing. | Part V — Tasks |
| S-300 | Statement result handle. | Part V — Tasks |
| S-301 | Invocation ordering. | Part V — Tasks |
| S-302 | Single result. | Part V — Tasks |
| S-303 | Named results. | Part V — Tasks |
| S-304 | Result identity. | Part V — Tasks |
| S-305 | Result availability. | Part V — Tasks |
| S-306 | Result type agreement. | Part V — Tasks |
| S-307 | Default failure. | Part V — Tasks |
| S-308 | Propagation. | Part V — Tasks |
| S-309 | Recovery form. | Part V — Tasks |
| S-310 | Recovery is program text. | Part V — Tasks |
| S-311 | Errors are not values. | Part V — Tasks |
| S-312 | Recovery determinism. | Part V — Tasks |
| S-313 | Opt-in. | Part V — Tasks |
| S-314 | Cache key. | Part V — Tasks |
| S-315 | Invalidation. | Part V — Tasks |
| S-316 | Effectful tasks are not cacheable. | Part V — Tasks |
| S-317 | Cache transparency. | Part V — Tasks |
| S-318 | Cache scope. | Part V — Tasks |
| S-319 | Cache and purity. | Part V — Tasks |
| S-320 | Task lifetime. | Part V — Tasks |
| S-321 | Cancellation. | Part V — Tasks |
| S-322 | Cancellation is not failure. | Part V — Tasks |
| S-323 | Effectful cancellation. | Part V — Tasks |
| S-324 | Task resource limits. | Part V — Tasks |
| S-325 | Limit declaration. | Part V — Tasks |
| S-326 | Task composition. | Part V — Tasks |
| S-327 | Dependency graph. | Part V — Tasks |
| S-328 | Recursion. | Part V — Tasks |
| S-329 | Collection type forms. | Part VI — Collections |
| S-330 | Cardinality clauses. | Part VI — Collections |
| S-331 | Emptiness is not nullness. | Part VI — Collections |
| S-332 | Element constraints. | Part VI — Collections |
| S-333 | Homogeneity. | Part VI — Collections |
| S-334 | Collection equality. | Part VI — Collections |
| S-335 | Nested collections. | Part VI — Collections |
| S-336 | The find family. | Part VI — Collections |
| S-337 | Determinism of `Find any`. | Part VI — Collections |
| S-338 | Traversal order. | Part VI — Collections |
| S-339 | Filtering. | Part VI — Collections |
| S-340 | Empty result of a search. | Part VI — Collections |
| S-341 | Membership. | Part VI — Collections |
| S-342 | Existence. | Part VI — Collections |
| S-343 | Mapping. | Part VI — Collections |
| S-344 | No implicit distribution. | Part VI — Collections |
| S-345 | Map failure. | Part VI — Collections |
| S-346 | Sorting. | Part VI — Collections |
| S-347 | Sortability. | Part VI — Collections |
| S-348 | Combining. | Part VI — Collections |
| S-349 | Flattening and distinctness. | Part VI — Collections |
| S-350 | Grouping. | Part VI — Collections |
| S-351 | Partitioning. | Part VI — Collections |
| S-352 | Set operation forms. | Part VI — Collections |
| S-353 | Set operation ordering. | Part VI — Collections |
| S-354 | Membership semantics of set operations. | Part VI — Collections |
| S-355 | Set operations are pure. | Part VI — Collections |
| S-356 | Aggregate registry. | Part VI — Collections |
| S-357 | Empty aggregates never invent a value. | Part VI — Collections |
| S-358 | Optional aggregates. | Part VI — Collections |
| S-359 | Numeric aggregate requirements. | Part VI — Collections |
| S-360 | Aggregate determinism. | Part VI — Collections |
| S-361 | Mutation is explicit. | Part VI — Collections |
| S-362 | Mutation atomicity. | Part VI — Collections |
| S-363 | Mutation visibility. | Part VI — Collections |
| S-364 | Replacement target. | Part VI — Collections |
| S-365 | Adding to a set. | Part VI — Collections |
| S-366 | Mutation requires a mutable binding. | Part VI — Collections |
| S-367 | Range. | Part VI — Collections |
| S-368 | Positional access. | Part VI — Collections |
| S-369 | Slicing. | Part VI — Collections |
| S-370 | Positions versus indices. | Part VI — Collections |
| S-371 | Lazy construction. | Part VI — Collections |
| S-372 | Purity of lazy producers. | Part VI — Collections |
| S-373 | Replayability. | Part VI — Collections |
| S-374 | Lazy failure. | Part VI — Collections |
| S-375 | Lazy cancellation. | Part VI — Collections |
| S-376 | Materialization. | Part VI — Collections |
| S-377 | Infinite collections. | Part VI — Collections |
| S-378 | Explicit parallelism. | Part VI — Collections |
| S-379 | Order preservation. | Part VI — Collections |
| S-380 | Effect restriction. | Part VI — Collections |
| S-381 | Resource limits. | Part VI — Collections |
| S-382 | Limit propagation. | Part VI — Collections |
| S-383 | Cancellation. | Part VI — Collections |
| S-384 | Serialization. | Part VI — Collections |
| S-385 | Serialization is total or failing. | Part VI — Collections |
| S-386 | If statement. | Part VII — Conditions and Control Flow |
| S-387 | Otherwise binding. | Part VII — Conditions and Control Flow |
| S-388 | Multiple branches. | Part VII — Conditions and Control Flow |
| S-389 | Exhaustiveness. | Part VII — Conditions and Control Flow |
| S-390 | Compound conditions. | Part VII — Conditions and Control Flow |
| S-391 | Boolean requirement. | Part VII — Conditions and Control Flow |
| S-392 | Nested conditions. | Part VII — Conditions and Control Flow |
| S-393 | Single-statement guard. | Part VII — Conditions and Control Flow |
| S-394 | Evaluation once. | Part VII — Conditions and Control Flow |
| S-395 | Match statement. | Part VII — Conditions and Control Flow |
| S-396 | Case forms. | Part VII — Conditions and Control Flow |
| S-397 | Exhaustiveness of matching. | Part VII — Conditions and Control Flow |
| S-398 | Match as an expression. | Part VII — Conditions and Control Flow |
| S-399 | Conditional expression. | Part VII — Conditions and Control Flow |
| S-400 | Fallback. | Part VII — Conditions and Control Flow |
| S-401 | Branch typing. | Part VII — Conditions and Control Flow |
| S-402 | Return. | Part VII — Conditions and Control Flow |
| S-403 | Stop. | Part VII — Conditions and Control Flow |
| S-404 | Early exit from nested blocks. | Part VII — Conditions and Control Flow |
| S-405 | Unreachable statements. | Part VII — Conditions and Control Flow |
| S-406 | Deterministic branch selection. | Part VII — Conditions and Control Flow |
| S-407 | Structured control flow. | Part VII — Conditions and Control Flow |
| S-408 | Exits are named. | Part VII — Conditions and Control Flow |
| S-409 | Iteration over a collection. | Part VIII — Iteration and Repetition |
| S-410 | Iteration variable. | Part VIII — Iteration and Repetition |
| S-411 | Position clause. | Part VIII — Iteration and Repetition |
| S-412 | Fixed repetition. | Part VIII — Iteration and Repetition |
| S-413 | Conditional repetition. | Part VIII — Iteration and Repetition |
| S-414 | Repetition and state. | Part VIII — Iteration and Repetition |
| S-415 | Early exit and skip. | Part VIII — Iteration and Repetition |
| S-416 | Named iteration targets. | Part VIII — Iteration and Repetition |
| S-417 | Nested iteration. | Part VIII — Iteration and Repetition |
| S-418 | Lazy iteration. | Part VIII — Iteration and Repetition |
| S-419 | Infinite iteration. | Part VIII — Iteration and Repetition |
| S-420 | Parallel iteration. | Part VIII — Iteration and Repetition |
| S-421 | Concurrent mutation during iteration. | Part VIII — Iteration and Repetition |
| S-422 | Error in a step. | Part VIII — Iteration and Repetition |
| S-423 | Partial results on failure. | Part VIII — Iteration and Repetition |
| S-424 | Iteration scope. | Part VIII — Iteration and Repetition |
| S-425 | Termination obligation. | Part VIII — Iteration and Repetition |
| S-426 | Progress is not inferred. | Part VIII — Iteration and Repetition |
| S-427 | Iteration determinism. | Part VIII — Iteration and Repetition |
| S-428 | Query statements. | Part IX — Queries and Expressions |
| S-429 | Query binding. | Part IX — Queries and Expressions |
| S-430 | Query purity. | Part IX — Queries and Expressions |
| S-431 | Query result types. | Part IX — Queries and Expressions |
| S-432 | Definite queries. | Part IX — Queries and Expressions |
| S-433 | Queries inside expressions. | Part IX — Queries and Expressions |
| S-434 | Arithmetic operators. | Part IX — Queries and Expressions |
| S-435 | Division semantics. | Part IX — Queries and Expressions |
| S-436 | Division by zero. | Part IX — Queries and Expressions |
| S-437 | Overflow. | Part IX — Queries and Expressions |
| S-438 | Mixed numeric operands. | Part IX — Queries and Expressions |
| S-439 | Arithmetic on quantities. | Part IX — Queries and Expressions |
| S-440 | Comparison operators. | Part IX — Queries and Expressions |
| S-441 | Comparability. | Part IX — Queries and Expressions |
| S-442 | No chained comparison. | Part IX — Queries and Expressions |
| S-443 | Equality of optionals. | Part IX — Queries and Expressions |
| S-444 | Logical operators. | Part IX — Queries and Expressions |
| S-445 | No bitwise or arithmetic overload. | Part IX — Queries and Expressions |
| S-446 | De Morgan and formatting. | Part IX — Queries and Expressions |
| S-447 | Precedence of `not`. | Part IX — Queries and Expressions |
| S-448 | Precedence table. | Part IX — Queries and Expressions |
| S-449 | Parentheses override. | Part IX — Queries and Expressions |
| S-450 | Non-associative comparison. | Part IX — Queries and Expressions |
| S-451 | The `between … and …` exception. | Part IX — Queries and Expressions |
| S-452 | Unary minus and subtraction. | Part IX — Queries and Expressions |
| S-453 | Left-to-right evaluation. | Part IX — Queries and Expressions |
| S-454 | Purity of expressions. | Part IX — Queries and Expressions |
| S-455 | Determinism of expressions. | Part IX — Queries and Expressions |
| S-456 | Expression type inference. | Part IX — Queries and Expressions |
| S-457 | No implicit effectful conversion. | Part IX — Queries and Expressions |
| S-458 | Rule body. | Part X — Rules and Constraints |
| S-459 | Condition sentences. | Part X — Rules and Constraints |
| S-460 | Quantifier scope. | Part X — Rules and Constraints |
| S-461 | Quantifier semantics. | Part X — Rules and Constraints |
| S-462 | Conjunction. | Part X — Rules and Constraints |
| S-463 | Rule reference. | Part X — Rules and Constraints |
| S-464 | Rule dependency graph. | Part X — Rules and Constraints |
| S-465 | Rule recursion. | Part X — Rules and Constraints |
| S-466 | Mode directive. | Part X — Rules and Constraints |
| S-467 | On-demand evaluation. | Part X — Rules and Constraints |
| S-468 | On-change evaluation. | Part X — Rules and Constraints |
| S-469 | Before-commit evaluation. | Part X — Rules and Constraints |
| S-470 | Snapshot. | Part X — Rules and Constraints |
| S-471 | Rule status. | Part X — Rules and Constraints |
| S-472 | Violation is not an error. | Part X — Rules and Constraints |
| S-473 | Rule purity. | Part X — Rules and Constraints |
| S-474 | Determinism. | Part X — Rules and Constraints |
| S-475 | Evaluation limits. | Part X — Rules and Constraints |
| S-476 | Interaction with tasks. | Part X — Rules and Constraints |
| S-477 | Interaction with events. | Part X — Rules and Constraints |
| S-478 | Unnamed rules. | Part X — Rules and Constraints |
| S-479 | Event structure. | Part XI — Events and Reactive Behaviour |
| S-480 | Trigger kinds. | Part XI — Events and Reactive Behaviour |
| S-481 | Change triggers observe commits, not writes. | Part XI — Events and Reactive Behaviour |
| S-482 | Occurrence triggers are raised explicitly. | Part XI — Events and Reactive Behaviour |
| S-483 | No implicit events. | Part XI — Events and Reactive Behaviour |
| S-484 | Payload. | Part XI — Events and Reactive Behaviour |
| S-485 | Handler body. | Part XI — Events and Reactive Behaviour |
| S-486 | Handler effects. | Part XI — Events and Reactive Behaviour |
| S-487 | Handlers may act; rules may not. | Part XI — Events and Reactive Behaviour |
| S-488 | Handler failure. | Part XI — Events and Reactive Behaviour |
| S-489 | Retry. **(Withdrawn)** | Part XI — Events and Reactive Behaviour |
| S-490 | Handler cancellation. | Part XI — Events and Reactive Behaviour |
| S-491 | Delivery guarantee. | Part XI — Events and Reactive Behaviour |
| S-492 | Ordering. | Part XI — Events and Reactive Behaviour |
| S-493 | Duplicate suppression. | Part XI — Events and Reactive Behaviour |
| S-494 | Propagation. | Part XI — Events and Reactive Behaviour |
| S-495 | Concurrency. | Part XI — Events and Reactive Behaviour |
| S-496 | Lifetime. | Part XI — Events and Reactive Behaviour |
| S-497 | External events. | Part XI — Events and Reactive Behaviour |
| S-498 | Collection change triggers. | Part XI — Events and Reactive Behaviour |
| S-499 | Events and rules. | Part XI — Events and Reactive Behaviour |
| S-500 | Events and tasks. | Part XI — Events and Reactive Behaviour |
| S-501 | Calendar literal forms. | Part XII — Time and Scheduling |
| S-502 | Time types. | Part XII — Time and Scheduling |
| S-503 | Zone requirement. | Part XII — Time and Scheduling |
| S-504 | Zone identity. | Part XII — Time and Scheduling |
| S-505 | Instant arithmetic. | Part XII — Time and Scheduling |
| S-506 | Calendar arithmetic. | Part XII — Time and Scheduling |
| S-507 | Clock changes. | Part XII — Time and Scheduling |
| S-508 | Ordering. | Part XII — Time and Scheduling |
| S-509 | Clock read is a statement. | Part XII — Time and Scheduling |
| S-510 | Clock sources. | Part XII — Time and Scheduling |
| S-511 | Logical clock. | Part XII — Time and Scheduling |
| S-512 | Pinned clock. | Part XII — Time and Scheduling |
| S-513 | No cached time. | Part XII — Time and Scheduling |
| S-514 | Schedule expression. | Part XII — Time and Scheduling |
| S-515 | Deterministic testing. | Part XII — Time and Scheduling |
| S-516 | Missed firings. | Part XII — Time and Scheduling |
| S-517 | Delay and deadline. | Part XII — Time and Scheduling |
| S-518 | Timer. | Part XII — Time and Scheduling |
| S-519 | Determinism. | Part XII — Time and Scheduling |
| S-520 | Historical queries. | Part XII — Time and Scheduling |
| S-521 | Primitive types. | Part XIII — Type System |
| S-522 | Collection types. | Part XIII — Type System |
| S-523 | Optional type. | Part XIII — Type System |
| S-524 | Union type. | Part XIII — Type System |
| S-525 | Type declaration. | Part XIII — Type System |
| S-526 | Constrained type alias. | Part XIII — Type System |
| S-527 | No generic types. | Part XIII — Type System |
| S-528 | Recursive types. | Part XIII — Type System |
| S-529 | Nominal compatibility. | Part XIII — Type System |
| S-530 | Safe implicit conversions. | Part XIII — Type System |
| S-531 | Explicit conversion. | Part XIII — Type System |
| S-532 | Lossy conversion is visible. | Part XIII — Type System |
| S-533 | No conversion by mention. | Part XIII — Type System |
| S-534 | Static checking is mandatory. | Part XIII — Type System |
| S-535 | Inference limits. | Part XIII — Type System |
| S-536 | Boundary validation. | Part XIII — Type System |
| S-537 | Runtime validation of results. | Part XIII — Type System |
| S-538 | Type errors are compile-time. | Part XIII — Type System |
| S-539 | Scope. | Part XIV — Scope and References |
| S-540 | Scope kinds. | Part XIV — Scope and References |
| S-541 | Formal definition of "same semantic level". | Part XIV — Scope and References |
| S-542 | Declaration body versus nested block. | Part XIV — Scope and References |
| S-543 | Independent declaration categories. | Part XIV — Scope and References |
| S-544 | Exit and closure. | Part XIV — Scope and References |
| S-545 | Resolution order. | Part XIV — Scope and References |
| S-546 | Ambiguity. | Part XIV — Scope and References |
| S-547 | Shadowing. | Part XIV — Scope and References |
| S-548 | Minimal shadowing distance. | Part XIV — Scope and References |
| S-549 | Visibility within a block. | Part XIV — Scope and References |
| S-550 | Symbol table. | Part XIV — Scope and References |
| S-551 | Pronoun set. | Part XIV — Scope and References |
| S-552 | Deterministic antecedent resolution. | Part XIV — Scope and References |
| S-553 | Explicit reference wins. | Part XIV — Scope and References |
| S-554 | Pronoun scope boundary. | Part XIV — Scope and References |
| S-555 | `it` under a quantifier. | Part XIV — Scope and References |
| S-556 | Reference classes. | Part XIV — Scope and References |
| S-557 | Reference lifetime. | Part XIV — Scope and References |
| S-558 | Cycles. | Part XIV — Scope and References |
| S-559 | Dependency graph. | Part XIV — Scope and References |
| S-560 | Error classes. | Part XV — Errors and Safety |
| S-561 | Error type. | Part XV — Errors and Safety |
| S-562 | Error identity. | Part XV — Errors and Safety |
| S-563 | Errors are not results. | Part XV — Errors and Safety |
| S-564 | Propagation default. | Part XV — Errors and Safety |
| S-565 | Handling form. | Part XV — Errors and Safety |
| S-566 | Exhaustive handling. | Part XV — Errors and Safety |
| S-567 | Retry. | Part XV — Errors and Safety |
| S-568 | Fallback. **(Withdrawn)** | Part XV — Errors and Safety |
| S-569 | Cancellation. | Part XV — Errors and Safety |
| S-570 | Resource exhaustion. | Part XV — Errors and Safety |
| S-571 | Partial results. | Part XV — Errors and Safety |
| S-572 | Transaction block. | Part XV — Errors and Safety |
| S-573 | Commit and abort. | Part XV — Errors and Safety |
| S-574 | Validation before commit. | Part XV — Errors and Safety |
| S-575 | Atomic visibility. | Part XV — Errors and Safety |
| S-576 | Effects and rollback. | Part XV — Errors and Safety |
| S-577 | Nested transactions. | Part XV — Errors and Safety |
| S-578 | Transaction determinism. | Part XV — Errors and Safety |
| S-579 | Diagnostic content. | Part XV — Errors and Safety |
| S-580 | Multiple diagnostics. | Part XV — Errors and Safety |
| S-581 | No silent recovery. | Part XV — Errors and Safety |
| S-582 | Determinism of diagnostics. | Part XV — Errors and Safety |
| S-583 | Declaration form. | Part XVI — Effects, Permissions, and Security |
| S-584 | Category registry. | Part XVI — Effects, Permissions, and Security |
| S-585 | Capability. | Part XVI — Effects, Permissions, and Security |
| S-586 | Scope narrowing. | Part XVI — Effects, Permissions, and Security |
| S-587 | Effect set. | Part XVI — Effects, Permissions, and Security |
| S-588 | No implicit acquisition. | Part XVI — Effects, Permissions, and Security |
| S-589 | Least privilege. | Part XVI — Effects, Permissions, and Security |
| S-590 | Enforcement time. | Part XVI — Effects, Permissions, and Security |
| S-591 | Denial is explicit. | Part XVI — Effects, Permissions, and Security |
| S-592 | No escalation through calls. | Part XVI — Effects, Permissions, and Security |
| S-593 | Sandbox default. | Part XVI — Effects, Permissions, and Security |
| S-594 | Secret values. | Part XVI — Effects, Permissions, and Security |
| S-595 | Trust boundary. | Part XVI — Effects, Permissions, and Security |
| S-596 | Process execution. | Part XVI — Effects, Permissions, and Security |
| S-597 | Network scope. | Part XVI — Effects, Permissions, and Security |
| S-598 | State modification scope. | Part XVI — Effects, Permissions, and Security |
| S-599 | Effect review. | Part XVI — Effects, Permissions, and Security |
| S-600 | Sequential by default. | Part XVII — Concurrency and Asynchronous Execution |
| S-601 | Parallel region. | Part XVII — Concurrency and Asynchronous Execution |
| S-602 | Isolation. | Part XVII — Concurrency and Asynchronous Execution |
| S-603 | Shared containers. | Part XVII — Concurrency and Asynchronous Execution |
| S-604 | Linearizability. | Part XVII — Concurrency and Asynchronous Execution |
| S-605 | Channels. | Part XVII — Concurrency and Asynchronous Execution |
| S-606 | Merge order. | Part XVII — Concurrency and Asynchronous Execution |
| S-607 | Failure propagation. | Part XVII — Concurrency and Asynchronous Execution |
| S-608 | Cancellation propagation. | Part XVII — Concurrency and Asynchronous Execution |
| S-609 | Race freedom. | Part XVII — Concurrency and Asynchronous Execution |
| S-610 | Determinism of observable results. | Part XVII — Concurrency and Asynchronous Execution |
| S-611 | Effectful parallelism. | Part XVII — Concurrency and Asynchronous Execution |
| S-612 | Asynchrony is not a separate model. | Part XVII — Concurrency and Asynchronous Execution |
| S-613 | Value semantics. | Part XVIII — Memory and Resource Management |
| S-614 | Copy is invisible. | Part XVIII — Memory and Resource Management |
| S-615 | Scope-based release. | Part XVIII — Memory and Resource Management |
| S-616 | Reference lifetime. | Part XVIII — Memory and Resource Management |
| S-617 | No finalizers. | Part XVIII — Memory and Resource Management |
| S-618 | Resource handle. | Part XVIII — Memory and Resource Management |
| S-619 | Resource ownership. | Part XVIII — Memory and Resource Management |
| S-620 | Limits. | Part XVIII — Memory and Resource Management |
| S-621 | Streaming. | Part XVIII — Memory and Resource Management |
| S-622 | Cleanup on cancellation. | Part XVIII — Memory and Resource Management |
| S-623 | A leak is an error. | Part XVIII — Memory and Resource Management |
| S-624 | Module declaration. | Part XIX — Modules, Packages, and Reuse |
| S-625 | Module scope. | Part XIX — Modules, Packages, and Reuse |
| S-626 | Module identity. | Part XIX — Modules, Packages, and Reuse |
| S-627 | Exports. | Part XIX — Modules, Packages, and Reuse |
| S-628 | Uses. | Part XIX — Modules, Packages, and Reuse |
| S-629 | Qualified reference. | Part XIX — Modules, Packages, and Reuse |
| S-630 | Circular modules. | Part XIX — Modules, Packages, and Reuse |
| S-631 | Initialization order. | Part XIX — Modules, Packages, and Reuse |
| S-632 | No dynamic loading. | Part XIX — Modules, Packages, and Reuse |
| S-633 | Standard library access. | Part XIX — Modules, Packages, and Reuse |
| S-634 | Package. | Part XIX — Modules, Packages, and Reuse |
| S-635 | Version constraint. | Part XIX — Modules, Packages, and Reuse |
| S-636 | Reproducibility. | Part XIX — Modules, Packages, and Reuse |
| S-637 | Compatibility. | Part XIX — Modules, Packages, and Reuse |
| S-638 | Language versus library. | Part XX — Standard Library |
| S-639 | Module families. | Part XX — Standard Library |
| S-640 | Effect declarations. | Part XX — Standard Library |
| S-641 | Text. | Part XX — Standard Library |
| S-642 | Math. | Part XX — Standard Library |
| S-643 | Collections. | Part XX — Standard Library |
| S-644 | Time. | Part XX — Standard Library |
| S-645 | Files. | Part XX — Standard Library |
| S-646 | Serialization. | Part XX — Standard Library |
| S-647 | Randomness. | Part XX — Standard Library |
| S-648 | Logging. | Part XX — Standard Library |
| S-649 | Testing. | Part XX — Standard Library |
| S-650 | Console and I/O. | Part XX — Standard Library |
| S-651 | Authoring only. | Part XXI — AI Assistance |
| S-652 | No semantic authority. | Part XXI — AI Assistance |
| S-653 | Confirmation. | Part XXI — AI Assistance |
| S-654 | Proposal, then compile. | Part XXI — AI Assistance |
| S-655 | Canonicalization is the formatter's job. | Part XXI — AI Assistance |
| S-656 | Ambiguity reporting. | Part XXI — AI Assistance |
| S-657 | Provenance. | Part XXI — AI Assistance |
| S-658 | Failure behaviour. | Part XXI — AI Assistance |
| S-659 | Security boundary. | Part XXI — AI Assistance |
| S-660 | Deterministic pipeline. | Part XXII — Compiler and Runtime Architecture |
| S-661 | Stage 3 is rewriting, not interpretation. | Part XXII — Compiler and Runtime Architecture |
| S-662 | Discovery precedes resolution. | Part XXII — Compiler and Runtime Architecture |
| S-663 | Stage 8 rejects every ill-typed or over-privileged program. | Part XXII — Compiler and Runtime Architecture |
| S-664 | Stage 9 fixes order. | Part XXII — Compiler and Runtime Architecture |
| S-665 | Stage 10 preserves meaning. | Part XXII — Compiler and Runtime Architecture |
| S-666 | IR contract. | Part XXII — Compiler and Runtime Architecture |
| S-667 | Runtime independence. | Part XXII — Compiler and Runtime Architecture |
| S-668 | Debug information. | Part XXII — Compiler and Runtime Architecture |
| S-669 | Reproducible builds. | Part XXII — Compiler and Runtime Architecture |
| S-670 | Diagnostics are part of the contract. | Part XXII — Compiler and Runtime Architecture |
| S-671 | Tier separation. | Part XXIII — Formal Grammar and Conformance |
| S-672 | Grammar is normative for syntax. | Part XXIII — Formal Grammar and Conformance |
| S-673 | Disambiguation policy. | Part XXIII — Formal Grammar and Conformance |
| S-674 | Rejection is a first-class outcome. | Part XXIII — Formal Grammar and Conformance |
| S-675 | Suite structure. | Part XXIII — Formal Grammar and Conformance |
| S-676 | Rule coverage. | Part XXIII — Formal Grammar and Conformance |
| S-677 | Equivalence tests. | Part XXIII — Formal Grammar and Conformance |
| S-678 | Determinism tests. | Part XXIII — Formal Grammar and Conformance |
| S-679 | AI-independent tests. | Part XXIII — Formal Grammar and Conformance |
| S-680 | Grammar changes. | Part XXIII — Formal Grammar and Conformance |
| S-681 | Language version declaration. | Part XXIV — Versioning and Compatibility |
| S-682 | Specification versioning. | Part XXIV — Versioning and Compatibility |
| S-683 | Syntax compatibility. | Part XXIV — Versioning and Compatibility |
| S-684 | Semantic compatibility. | Part XXIV — Versioning and Compatibility |
| S-685 | Reserved-word growth. | Part XXIV — Versioning and Compatibility |
| S-686 | Deprecation. | Part XXIV — Versioning and Compatibility |
| S-687 | Migration. | Part XXIV — Versioning and Compatibility |
| S-688 | Compiler compatibility. | Part XXIV — Versioning and Compatibility |
| S-689 | Standard-library versioning. | Part XXIV — Versioning and Compatibility |
| S-690 | Forward-compatibility boundary. | Part XXIV — Versioning and Compatibility |
| S-691 | No silent semantic change. | Part XXIV — Versioning and Compatibility |
| S-692 | Body clauses. | Part XXIV — Versioning and Compatibility |
| S-693 | Test assertion. | Part XXIV — Versioning and Compatibility |
| S-694 | Retry policy. | Part XXIV — Versioning and Compatibility |
| S-695 | Fallback value. **(Withdrawn)** | Part XXIV — Versioning and Compatibility |
| S-696 | Retry unit. | Part XXIV — Versioning and Compatibility |
| S-697 | Retry counting. | Part XXIV — Versioning and Compatibility |
| S-698 | Retry outcome. | Part XXIV — Versioning and Compatibility |
| S-699 | Retry, state, and effects. | Part XXIV — Versioning and Compatibility |
| S-700 | Retry termination. | Part XXIV — Versioning and Compatibility |
| S-701 | Retry wait. | Part XXIV — Versioning and Compatibility |
| S-702 | Clause heads. | Part XXIV — Versioning and Compatibility |
| S-703 | Error reference. | Part XXIV — Versioning and Compatibility |
| S-704 | Error-typed binding. | Part XXIV — Versioning and Compatibility |
| S-705 | Diagnostic order for error tests and exhaustiveness. | Part XXIV — Versioning and Compatibility |
| S-706 | Numeric-literal positions. | Part XXIV — Versioning and Compatibility |
| S-707 | Branch-local binding visibility. | Part XXIV — Versioning and Compatibility |
| S-708 | Type-expression precedence. | Part XXIV — Versioning and Compatibility |
| S-709 | Every overlap has a rule. | Part XXIV — Versioning and Compatibility |
| S-710 | Continuation is decided at the line boundary. | Part XXIV — Versioning and Compatibility |
| S-711 | Variant rewrite termination and idempotence. | Part XXIV — Versioning and Compatibility |
| S-712 | Null-state disambiguation. | Part XXIV — Versioning and Compatibility |
