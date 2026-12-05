# Natura — Open Questions Register

**Purpose:** record *only* genuinely unresolved questions. Ordinary design questions are resolved in the
specification and in `DESIGN_DECISION_LOG.md`; they do not appear here.

**Statuses:** `PENDING` (awaiting the user, blocks dependent work) · `DEFERRED` (a 0.5 rule exists, a better
answer is likely later) · `RESERVED` (intentionally out of scope for the initial specification).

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
| Q-036 | Does `Store ⟨expr⟩ as the ⟨name⟩` re-bind an existing name or re-declare it? | Unstated. `DuplicateName` (S-158) applies to declarations; no rule covers a second `Store` of the same name in one scope. | Pre-existing gap, made visible by any repeated block. Attempt retry does **not** raise it: a retried unit is an `actionStmt`, and `Store` is a Binding, not an Action (S-174), so a `Store` can never be inside a retried unit. |
| Q-038 | Unit words are plural only (`days`, `seconds`), so `1 day` is not a quantity literal even though S-511's and example 06's prose uses it. | A singular time unit does not derive; the canonical form is a plural unit (`2 days`) or a variable. | Pre-existing lexical gap, discovered while specifying the retry wait. Fixing it changes the closed unit registry (S-179) and must not be smuggled into a semantic patch. |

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
