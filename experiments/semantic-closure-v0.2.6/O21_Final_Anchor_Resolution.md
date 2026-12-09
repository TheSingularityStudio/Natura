# O-21 — Final Anchor Resolution Clarification

**Status: Proposed algorithm clarification; DR-9 remains Proposed. No type checker was executed.**

## 1. Scope and invariant

This patch resolves whether a later uniquely typed call can replace an earlier eligible call whose argument remains ambiguous. It cannot.

> The anchor is determined by the earliest eligible source-order call-site constraint. That site establishes an anchor only if its final candidate domain contains exactly one type. An unresolved or ambiguous earlier site blocks anchor selection; later sites never silently replace it.

The successful-program parameter type remains `Unresolved | Known(T)`. Candidate domains, evidence ledgers, and recovery facts are analysis state only. They are not Natura types, union types, or Semantic Representation values.

## 2. Eligible sites and stable order

An eligible site is a call argument to the parameter that is within O-21's existing constraint-reachability boundary: top-level calls and calls in constraint-reachable function bodies. Unreachable function bodies remain statically checked but do not provide anchor constraints. Calls in unreachable branches of a constraint-reachable body follow the existing O-21 rule and participate in constraints.

Assign each call argument a stable key:

```text
(compilation-unit source offset, call-expression ordinal, argument ordinal)
```

For each parameter, keep every eligible site in this order, including sites currently pending or having multiple candidate types. Do not define eligibility as “already uniquely typed”; doing so would incorrectly permit skipping the earliest unresolved constraint.

## 3. Evidence and viable candidate domains

The v0.2.5 wording that candidate sets only grow cannot also permit an ambiguous set to become unique. This patch separates two kinds of solver state:

- **Constraint evidence:** a finite, append-only record of type facts and exact type equations already discovered at source nodes and call sites.
- **Viable type domain:** the finite set of type terms still consistent with all currently available equations for a node. A domain can only narrow; no removed type is reintroduced.

The finite type-term universe is formed from types derivable from this finite program's literals, constructors, declared/builtin types, and existing expression-typing rules. The non-recursive function-call graph and finite expression tree bound the constructor structure. This is an internal solver domain, not a Natura union type.

The checker propagates only constraints already licensed by the Natura typing rules. It does not infer a parameter type from an operator's intended use, natural-language intent, arbitrary expected-type guessing, or an Agent decision. Exact call/return equations may narrow a dependent expression's domain when their other side becomes known. They do not authorize choosing an arbitrary member of a remaining multi-type domain.

At each fair propagation step:

1. Add newly discovered evidence to the ledger.
2. Apply the existing exact type equations to the affected finite domains.
3. Remove domain members that have no support under those equations.
4. Revisit dependent expressions and call sites whose domains changed.
5. Never commit `Known(T)` during this process.

At fixed point, an expression/domain is resolved only when it has exactly one viable type. Multiple members remain ambiguous. An empty domain is an independently inconsistent typing obligation and is diagnosed by the applicable existing static type rule; it is not repaired by choosing a candidate.

## 4. Anchor selection after closure

After evidence and viable domains reach fixed point:

1. Sort **all** eligible call-site constraints for each parameter by stable source key.
2. Inspect the first site; do not skip it.
3. If its argument domain is a singleton `{T}`, `T` is the parameter's anchor.
4. If its domain is pending/empty or has more than one member, no anchor is available. Report `unresolved_parameter_type` for the parameter. In particular, do not select a later uniquely typed site.
5. If an anchor exists, compare later eligible constraints under the existing exact-match rule. A differing later singleton produces `parameter_type_mismatch` at that argument. Propagate the selected anchor downstream as in v0.2.5.
6. If no anchor exists, do not propagate any candidate from the earliest site or a later site into the parameter, dependent function bodies, or Return types. Independently decidable errors remain reportable.

Later uniquely typed sites may be used for independent checks that do not require a parameter anchor (for example, errors internal to their argument expressions). They cannot create a substitute parameter type, define a recovery type for dependent bodies, or select a Return type. When there is no anchor, do not report `parameter_type_mismatch` merely by choosing one of the later sites as a baseline.

When an anchor exists, conflicting-parameter diagnostic recovery continues to use the stable anchor map from v0.2.5. That recovery is diagnostic-only, not a valid semantic type for code generation.

## 5. Diagnostic classification

Use the existing `unresolved_parameter_type` for both:

- a parameter with no eligible call-site type anchor; and
- a parameter whose earliest eligible site remains ambiguous after fixed-point closure.

These are two causes of the same normative condition: the parameter has no uniquely determined type under the supported inference rules. Preserve one diagnostic code. The diagnostic subject is the formal parameter; include the earliest blocking call-site source location and its final candidate count/types as diagnostic context when the report schema supports that context. Do not add a new diagnostic code or treat the candidates as a union type.

If an empty domain is caused by a separately identifiable static type contradiction, report that existing contradiction too; do not relabel or hide it as successful inference.

## 6. Determinism and termination

The constraint-evidence ledger grows over a finite set of program nodes, source keys, and exact equations. Each viable-type domain is a subset of a finite type-term universe and only shrinks. Therefore, the combined state can change only finitely many times: evidence additions are finite, and each domain member can be removed at most once.

Fair worklist schedules reach the same closure because the checker applies the same deterministic exact constraints until none can add evidence or remove a viable type. Anchor selection is a stable source-order scan over final domains. Diagnostic sorting remains: function declaration order, parameter declaration order, then conflicting call-site source order.

This replaces v0.2.5's overly broad “candidate sets only grow” claim with a finite descending-domain argument. It does not change successful-program types, permit recursion, add union/generic/Any types, or change the O-21 call graph and constraint-reachability boundary.

## 7. Required outcomes

| Final state for earliest eligible site | Later site | Parameter outcome |
|---|---|---|
| Exactly one candidate `{T}` | Any | Anchor is `T`; later constraints are checked against it. |
| Multiple candidates `{T1, T2, ...}` | One candidate `{U}` | No anchor; do not skip the earliest site; report `unresolved_parameter_type`. Do not propagate any candidate downstream. |
| Multiple candidates initially, narrowed to `{T}` before fixed point | One candidate `{U}` | Anchor is `T`; check later site against `T`, reporting `parameter_type_mismatch` if incompatible. |
| Pending or empty domain at fixed point | One candidate `{U}` | No anchor; report `unresolved_parameter_type`; no substitute from the later site. |
| No eligible site | None | Report `unresolved_parameter_type`. |

