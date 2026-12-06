# Natura — Open Questions Register

**Purpose:** record *only* genuinely unresolved questions. Ordinary design questions are resolved in the
specification and in `DESIGN_DECISION_LOG.md`; they do not appear here.

**Statuses:** `PENDING` (awaiting the user, blocks dependent work) · `DEFERRED` (a 0.5 rule exists, a better
answer is likely later) · `RESERVED` (intentionally out of scope for the initial specification).

Identifiers are never reused. A gap in the sequence means the question it named was closed and its row removed or
moved to a closing table, so nothing is silently renumbered.

---

## A. Pending user decisions

**None.** The one major decision this project escalated — AD-1, the grammar architecture — was decided on
2026-12-04 in favour of Option A (canonical grammar + closed rewrite registry). It is recorded as D-010 and is
now a confirmed architectural commitment, not an open question.

## B. Deferred (a 0.5 rule exists; a better answer is likely later)

| ID | Question | 0.5 position | Why deferred |
|---|---|---|---|
| Q-010 | Should `Type` declarations be allowed in local scope? | Reserved: no local types; S-201 hoists and diagnoses. | Needs usage evidence; adding later is backward-compatible, removing is not. |
| Q-011 | Should generic types exist, and in which form? | Reserved: none (S-527). | Large type-system cost; homogeneous collections and unions cover the initial need. |
| Q-012 | Exact permission language for effects (path patterns, host expressions, capability tokens). | Closed vocabulary with literal scopes (S-585, S-586). | Needs an implementation to validate ergonomics. |
| Q-013 | Should `Before commit` rules span several collections in one atomic transaction? | Yes, but only inside one transaction block, against one snapshot (S-469, S-572 … S-578). | The guarantee model needs a storage design to be final. |
| Q-014 | Streaming-first versus materialized-first collections for very large inputs. | Eager by default, lazy on request (S-104/S-105 preserved, S-371). | Performance-driven; semantics unaffected. |
| Q-015 | Time-zone database source and update policy. | Named IANA zones resolved at run time; database version reported (S-504, S-688). | Distribution policy, not language semantics. |
| Q-016 | Whether `Shared` containers need multi-key atomic operations. | Reserved: single-container atomic operations only (S-603, S-604). | Needs the concurrency model to mature in use. |
| Q-017 | Whether `Find any` should be deprecated now that it is a synonym for `Find the first`. | Kept as an approved variant (S-337). | Purely editorial; harmless while documented. |
| Q-036 | Does `Store ⟨expr⟩ as the ⟨name⟩` re-bind an existing name or re-declare it? | Unstated. `DuplicateName` (S-158) applies to declarations; no rule covers a second `Store` of the same name in one scope. No example depends on the answer: 07b no longer binds inside the iteration (R-35). | Pre-existing gap. Attempt retry does **not** raise it: a retried unit is an `actionStmt`, and `Store` is a Binding, not an Action (S-174), so a `Store` can never be inside a retried unit. **Blocking for 1.0.** |
| Q-038 | Unit words are plural only (`days`, `seconds`), so `1 day` is not a quantity literal even though S-511's prose uses it. | A singular time unit does not derive; the canonical form is a plural unit (`2 days`, `24 hours`) or a variable. | Pre-existing lexical gap, discovered while specifying the retry wait. Fixing it changes the closed unit registry (S-179) and must not be smuggled into a semantic patch; example 06 was rewritten to a derivable plural unit rather than fixing the registry. |
| Q-042 | Which error types can an attempted action raise? 0.5 gives a task no error-surface declaration, so the feasibility judgement of S-565 has no enumerated input. | S-705 decides feasibility only where a rule states the complete raisable set; otherwise the test is treated as possible and no `ImpossibleErrorTest` is reported. A type that cannot be an error at all is still `ImpossibleErrorTest`. | Deciding this needs a declaration surface for a task's errors, which is a language change beyond a closure patch. It limits the reach of `ImpossibleErrorTest` but does not change any accepted program. Non-blocking for 0.5.1; blocking for a 1.0 diagnostic contract. |
| Q-044 | How can a program observe that two error references are the same error? | No expression does: `is the same as` compares entity identity (S-234), `is equal to` is defined by type (S-235), and an error is neither an entity nor a type with declared equality. Identity is therefore normative (S-562, S-704) but not observable. | Adding error identity comparison is a type-system addition. Non-blocking for 0.5.1; T-170 records the limitation instead of asserting an observable. |
| Q-045 | What is the surface and the canonical name of an unnamed rule? S-478 described one but the grammar never had a production for its sentence, and the canonicalisation did not say what name it would take. | Deferred: S-478 now states that 0.5.1 has no unnamed-rule surface, that the sentence is `UnclassifiableStatement`, and that every rule is written with a `Rule:` header. Example 05 no longer uses the form. | Deciding it needs a rule-body production for `X passes when Y` that does not exist in any part, plus a naming scheme for positional identity. Non-blocking for 0.5.1; blocking for any 1.0 promise of unnamed rules. |
| Q-046 | Does a top-level statement that changes state require an `Effects:` block, and on what declaration? S-583 binds an effect block to a declaration; a module may carry one, but no rule says a module-level `Set` or `Create` needs it. | Unstated and unused: no example now changes state at module level. Examples 01 and 03 put their transitions in a task that declares `State modification` (R-35), and S-511 states that advancing a declared clock needs no entry (R-34). | The answer decides whether a top-level `Set` or `Create` is `UndeclaredEffect`, and it needs a statement of what the module-level execution context is — a semantics addition. Non-blocking for 0.5.1 because no example depends on it; blocking for 1.0. |
| Q-047 | Is there an effect-entry operation word for `Raise`? S-482 places raising in the `Notifications` category, but S-585's closed operation list has no `raise`, so a program cannot name the capability it uses. | Unstated, and no example now raises an event: 05 declares a `send` capability only for the notifications it really sends, and its occurrence-triggered event is declared but never raised (R-35). | Adding `raise` to S-585 is a closed-registry change. Non-blocking for 0.5.1 because no example depends on it; blocking for a precise effect contract and for any example that raises an occurrence event. |
| Q-050 | Does the canonical grammar keep deriving tier-2 surfaces (`set`, `increase`/`decrease`, `the P of N`, the symbols `+ - * /`, `run X`, `, whose …`, `find any`)? | Yes; they are unambiguous at their position (no FIRST overlap, no precedence conflict), so they cannot produce two parses — they only blur the tier boundary. `List` was removed because it did compete (R-40). | Removing the rest is a tier-boundary decision that changes which tier owns a form, not a determinism fix. Deferred; recorded in the Deterministic Parsing Audit report §10. Non-blocking for 0.5.1. |
| Q-051 | Is S-673 (unique derivation) proven? | No. The audit establishes no left recursion, no unit cycle, stated precedence, and a rule for every known FIRST overlap; it does not prove that no other ambiguity exists. | A proof or an exhaustive search is a separate undertaking, and no parser exists to test against. **Blocking for any claim of deterministic parsing**; non-blocking for the specification, which does not claim it. |
| Q-052 | Does a bare `nothing` in `cmpRhs` position mean the Null state test (S-287) or the null literal value (S-164)? | **Closed (S-712, R-42, D-106).** A bare `nothing` in any `cmpRhs`-accepting position is the Null state test (S-287); a null literal comparison is `is equal to nothing` (S-164); in `pattern` position, `nothing` is the explicit null pattern (S-396). | Found by the Phase 2 determinism investigation (`Parser_Phase_2_Report.md` §2). Resolution approved by the user (D-P28, Option C) and implemented as S-712 with §7.1 rows and tests T-216 … T-221. Evidence in `Q052_Resolution_Report.md`. |

## C. Reserved for a future version (declared out of scope)

| ID | Question | Rule stating the reservation |
|---|---|---|
| Q-020 | Recursive Tasks with declared termination conditions (anticipated by S-32). | S-328 |
| Q-021 | Recursive Rules (anticipated by S-28). | S-465 |
| Q-022 | Dynamic module loading, plugins, hot reload. | S-632 |
| Q-023 | State restoration and state migration. | S-277 |
| Q-024 | Multi-key and distributed transactions. | S-577 |
| Q-025 | Lenses and structural updates for nested state. | S-271 |
| Q-026 | User-defined unit dimensions. | S-179 |
| Q-027 | Incremental and delta rule evaluation at scale. | S-468 |
| Q-028 | Hex, octal, binary, and exponent numeric literals. | S-161 |
| Q-029 | Text interpolation. | S-165 |
| Q-030 | Variadic parameters. | S-293 |
| Q-031 | Multiple inheritance. | S-200 |
| Q-032 | Runtime event subscription and unsubscription. | S-496 |
| Q-033 | Historical and as-of queries over state. | S-520 |
| Q-034 | Persisted caches across runs. | S-318 |
| Q-035 | Handler retry: the execution model of a bounded retry policy on an event handler — which snapshot a repeated attempt observes, whether handler locals are re-created, whether handler writes roll back, whether external effects repeat, how a repeat is recognised, and whether a retry wait blocks the event queue. | S-489 (withdrawn) |

## D. Closed by this design pass

Kept for traceability. These were open in 0.4 (its §41 listed fifteen) and are now answered normatively.

| 0.4 item | Resolution |
|---|---|
| 1. Collection grammar and canonical surface forms | S-329 … S-385, plus the formal grammar |
| 2. Canonical grammar for every declaration and variant | S-189, S-193, and `grammar/Approved_Variant_Registry.md` |
| 3. Formal definition of "same semantic level" | S-541 |
| 4. Local type declarations | Q-010 (reserved), S-201 (hoisting rule) |
| 5. `Missing`, `Null`, empty text, empty collection | S-164, S-172, S-287 |
| 6. Parameter grammar and optional/default interaction | S-283 … S-298 |
| 7. Cache keys, invalidation, lifetime | S-313 … S-319 |
| 8. Effect taxonomy, capabilities, enforcement | S-583 … S-599 |
| 9. Transaction boundaries and rollback | S-572 … S-578 |
| 10. Error types, matching, propagation, recovery grammar | S-560 … S-582 |
| 11. Concurrency guarantees and effect ordering | S-600 … S-612 |
| 12. Formal grammar, parser behaviour, conformance suite | `grammar/` and `tests/` |
| 13. `Find any`, set-operation ordering, empty aggregates | S-337, S-353, S-356 … S-358 |
| 14. Mutation atomicity, lazy failure/cancellation, limits | S-98 of 0.4 preserved, plus S-362, S-374, S-375, S-381 |
| 15. `Before commit` transactional guarantees | S-469, S-574 |

## E. Closed by the 0.5.1 semantic patch

| Item | Resolution |
|---|---|
| A-1 — what a `Use` clause binds | Closed by withdrawal: `Use` is removed (D-078, S-568 and S-695 withdrawn). No replacement keyword and no binding. |
| Retry — do the event and attempt positions share one semantics? | Closed by separation: attempt retry is completed (S-696 … S-701), handler retry is withdrawn (D-079, S-489). |
| `Expect`/`Retry` classification against the closed word lists | Closed: clause heads are a third closed category (S-702, D-082); S-156 and S-157 are unchanged. |
| Registry status for a rule withdrawn before release | Closed: `Withdrawn` (D-081). |
| S-493 promised `the firing identity`, which no production expresses | Closed by amendment (R-19): the promise is removed with handler retry; a firing is delivered once and a failure is reported. |

## F. Closed by the 0.5.1 closure patch

| Item | Resolution |
|---|---|
| Q-039 — is `ImpossibleErrorTest` or `IncompleteErrorHandling` reported when both could apply? | Closed by S-705 (D-085): feasibility is decided first, an impossible test handles nothing, the findings are independent and both are reported, ordered by S-582. |
| Q-040 — is binding `the error of the attempt` a conversion under S-311/S-563? | Closed by S-703 and S-704 (D-084): the reference and the binding denote the error object; neither converts it, copies it, nor makes it a result. |
| Q-041 — is the retry count slot a numeric-literal position? | Closed by S-706 (D-086): yes, so `Retry -1 times` is one literal and is `NegativeRetry`. |
| P-01 — `tryStmt` required a second line terminator | Closed by the grammar amendment (R-20, D-088) and by `check_grammar.ps1` check [9]. |
| P-05 — the `waiting` phrase read as mandatory in S-567/S-694 but optional in S-701 | Closed by one wording in all three rules (R-24, D-087). |
| `Return an error explaining the problem.` in the error illustration | Closed in the reference and in example 06: the line named an undeclared symbol, so the illustration now records the error it bound and notifies. Constructing an error remains U-04 and is unchanged. |

## G. Closed by the 0.5.1 normative consistency closure

| Item | Resolution |
|---|---|
| Q-043 — is a name bound by a `Store` inside one branch visible after the branch? | Closed by S-707 (R-27): the conditional is one control block, the name is visible from its line to the end marker of the enclosing control block, and it is never assumed initialised on a path where the binding branch did not run. |
| Q-042 (partial) — the grammar accepted more than the rules defined | The `attemptExpr` over-generation is closed (R-25): only `the attempt` is an attempt expression. Q-042 itself, the missing error surface, stays open. |
| Grammar accepted `the ⟨name⟩` only in some reference slots | Closed by `nameRef`/`genericRef` (R-26) and the §7 rows that state the article rule already implied by S-155. |
| A query or collection action result had no binding form | Closed by S-300 (R-28), which extends the handle to every statement whose rule defines a result. |
| The identity-key member could not state its type | Closed by S-236 and the `keyMember` production (R-30). |
| The unnamed-rule surface had no production | Closed by narrowing S-478 to the accepted form (R-29); the unanswered part is Q-045. |
| `check_grammar.ps1` check [9] ignored grouping and optionality, and had no negative test | Closed by the rewritten check [9], the new check [10], and `tools/test_grammar_checker.ps1` (R-31). |
| Q-048 — S-297 contradicted its own examples | Closed by the corrected sentence (R-32): a separator may precede a named parameter but never becomes part of it, which is what S-296 and both examples already showed. |
| Q-049 — is `Increase` on a `Shared` value permitted in a parallel branch? | Closed as **not a gap**: S-602 permits the write through a declared `Shared` container and S-603 names `Increase the counter by 1.` on a `Shared` value as one linearizable operation. The earlier audit entry was wrong and is corrected (R-33); no rule changed and no permission widened. |
| Example 01, 03, 05, 07b depending on unstated effect or binding rules | Closed by example repair (R-35): 01 and 03 attribute `State modification` to a task, 05 drops a `Raise` whose capability cannot be declared, 07b no longer depends on rebinding. The underlying design questions stay open as Q-036, Q-046 and Q-047. |
