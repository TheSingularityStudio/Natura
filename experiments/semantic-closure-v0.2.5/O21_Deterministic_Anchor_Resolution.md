# O-21 — Deterministic Parameter Anchor Resolution

**Status: Proposed algorithm clarification; DR-9 remains Proposed. No type checker was executed.**

## 1. Problem and invariant

An argument's type may become known only after several propagation passes. Therefore, a later source call may become type-known before an earlier call. Assigning `Known(T)` on first discovery makes the result depend on scheduling and can permanently choose the wrong anchor.

The invariant is:

> No parameter anchor is committed during discovery. Once discovery stabilizes, the earliest source-order eligible call-site constraint selects the anchor. Worklist order never selects or changes it.

The successful-program parameter type remains `Unresolved | Known(T)`. The internal ledger below is analysis state, not a Natura type, union type, or Semantic Representation value.

## 2. Source-indexed constraint ledger

Assign every call argument a stable source key:

```text
(compilation-unit source offset, call-expression ordinal, argument ordinal)
```

For each constraint-reachable parameter, maintain a ledger keyed by eligible call-site source key. Each entry has an analysis state:

```text
Pending
CandidateTypes({T1, ...})
```

`CandidateTypes` is a finite set of possible inferred types for analysis only. It is not a source-level union. A site with exactly one final candidate is a uniquely typed eligible constraint. A site with no type remains pending; a site with multiple candidate types is not a unique anchor. All call arguments and dependent expressions are revisited when new facts arrive.

Do not write a parameter's semantic state as `Known(T)` while its ledger can still acquire an earlier or conflicting source constraint. In particular, a later site's immediately known type is provisional evidence, not an anchor.

## 3. Deterministic closure and anchor choice

1. Build the whole-program expression/call graph and preserve the existing constraint-reachability boundary. Only top-level call sites and calls in constraint-reachable function bodies contribute anchor constraints. All other calls remain statically checked under v0.2.4 rules.
2. Initialize the source-indexed ledger and expression type facts. Process eligible call arguments, function return facts, and dependent expressions using a fair worklist. The worklist may visit nodes in any order.
3. Add type facts to their source-keyed entries; do not overwrite or discard a fact because another fact was discovered first. Propagate candidate types through dependent expressions and calls. Do not select one candidate from a multi-type set.
4. Continue until a complete pass adds no new expression type candidate, call-site ledger fact, parameter constraint, or function-return candidate. Only then derive each parameter's ordered eligible constraint sequence by sorting source keys.
5. The anchor for a parameter with at least one uniquely typed eligible site is the type at the minimum source key. All uniquely typed eligible call sites are compared against it. Equal constraints are consistent; every differing site is a conflict. The selected anchor is therefore the earliest eligible source-order constraint, even if it became known last.
6. If a call site's candidate set remains non-singleton, it cannot silently choose an anchor. Its alternatives remain analysis facts for dependent checking. If no uniquely typed eligible constraint exists for a parameter, it remains unresolved and is reported under the existing unresolved-parameter rule unless the site's facts resolve in a later closure round.
7. If a newly resolved expression adds a source-earlier eligible constraint, recompute the minimum and all dependent anchor/recovery results before final diagnostics. Never retain a downstream fact derived solely from an obsolete anchor.

Anchor ordering is based on source keys, not discovery times. For diagnostic order, retain v0.2.4 ordering: function declaration order, parameter declaration order, then conflicting call-site source order.

## 4. Conflict handling and downstream propagation

For an inconsistent parameter:

- The minimum source-order constraint remains its **diagnostic anchor**.
- Every later uniquely typed differing constraint produces `parameter_type_mismatch`; the anchor is not replaced.
- The parameter is marked conflicted for the current static analysis and the program is rejected. It is not a valid semantic `Known(T)`.
- To continue deterministic diagnostics, run a final diagnostic-recovery pass with the stable anchor map. A conflicted parameter uses its anchor type only in this recovery pass. Later conflicting constraints do not flow into downstream types or overwrite the recovery type.
- Derive dependent parameter facts and function Return types from that same frozen recovery map. These are deterministic diagnostic-recovery results, not valid types for code generation.
- Validate all call sites against the target's recovery type when available; report downstream `parameter_type_mismatch` at the conflicting call argument. If no unique recovery anchor exists, retain the unresolved obligation and report the existing unresolved diagnostic.
- Report a Return-path mismatch only under the existing final-join rules; a conflict in one parameter does not itself become `return_type_mismatch`.

For a consistent parameter, all eligible constraints agree with the anchor and the final semantic state is `Known(T)`. Its downstream types are derived from that type as before.

## 5. Termination

The analysis state is finite and monotone:

- The program has finitely many expression nodes, call-argument source keys, formal parameters, and Return nodes.
- Type terms are interned against those syntax nodes and the existing finite constructor structure. The solver stores references to terms rather than repeatedly expanding nested types. Recursive type equations are not introduced; an unresolved cyclic type dependency remains unresolved and is rejected under the existing `unresolved_parameter_type` behavior.
- Each ledger/candidate fact is added at most once. Candidate sets only grow.
- At finalization, each source site can move only through finitely many states (`Pending` → one candidate → multiple candidates). A newly discovered earlier eligible source key can change the selected minimum only finitely many times because the key set is finite.
- The final anchor/recovery pass is repeated only when closure adds a new fact or changes eligibility. With no new facts, the sorted anchor map and downstream replay are identical.

Thus scheduling can affect processing time but not the fixed point, anchor, recovery types, or diagnostics.

## 6. Alternatives considered

1. **Chosen — source-indexed ledger with deferred commitment.** Preserves `Unresolved | Known(T)` as the successful semantic type state; uses candidate facts and a final recovery replay internally. It directly addresses delayed earlier constraints without first-discovery commitment.
2. **Transactional rollback.** Assign a tentative anchor, then invalidate/recompute every dependent fact whenever an earlier call becomes eligible. This can be made deterministic, but needs dependency invalidation and risks stale facts if any edge is missed.
3. **Full symbolic constraint solver.** Solve all expression/formal equations simultaneously, then impose source-priority diagnostics. This is viable but broader than necessary for the current patch and would require a separately approved constraint-language specification.

The literal eager monotone rule `Unresolved -> Known(T)` cannot safely serve as the *discovery* state: once a later call assigns T, a newly known earlier call of type U cannot replace it without rollback. The chosen ledger avoids that conflict while retaining the existing final semantic representation.

## 7. O-21 status

This is an algorithm clarification only. It does not change call syntax, the call graph, constraint reachability, Result/Return semantics, O-20, Number behavior, or DR mapping. DR-9 remains Proposed.

