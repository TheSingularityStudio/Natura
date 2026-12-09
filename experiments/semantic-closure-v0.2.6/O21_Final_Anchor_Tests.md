# O-21 Final Anchor Regression Specifications — v0.2.6

**Specifications only. ANCHOR-04…ANCHOR-06 are `not_run`; no Parser/type checker/Runtime was executed.**

These specifications supplement, and do not replace or alter, O21-01…O21-13, REC-01, or ANCHOR-01…ANCHOR-03. All 14 earlier specifications and all three v0.2.5 anchor specifications remain `not_run`.

## ANCHOR-04 — ambiguous earliest constraint blocks later anchor

### Natura source

```natura
Define maybe from flag:
    If flag:
        Return 1
    Otherwise:
        Return "text"

Define target from value:
    Return value

Show target(maybe(true))
Show target(2)
```

### Expected analysis

- `maybe.flag` is anchored as Boolean by `maybe(true)`.
- `maybe` has incompatible Number/Text Return paths. Report its existing `return_type_mismatch`; the possible result types are internal analysis facts, not a Natura union type.
- The first eligible constraint for `target.value` is `target(maybe(true))`, whose final argument domain remains `{Number, Text}`. The later `target(2)` argument has the unique type Number.
- Do not skip the first site and do not select Number from the later call. Do not propagate Number or Text from the ambiguous first site into `target`'s body or Return type.
- Report `unresolved_parameter_type` for `target.value`, with the first call site as the blocking context. The program is rejected before execution.
- Do not report `parameter_type_mismatch` for `target(2)` by comparing it against an arbitrarily selected candidate or later-site baseline.

This case intentionally contains an independent Return-path error in `maybe`; that error must not cause the checker to invent a type for `target.value`.

**Outcome:** Static rejection; `return_type_mismatch` for `maybe` and `unresolved_parameter_type` for `target.value`; no execution. `not_run`.

## ANCHOR-05 — later propagation resolves the earliest constraint

This is a fixed-point solver regression specification. The analysis fixture represents an expression whose candidate domain is initially `{Number, Text}` and whose existing exact type-equation dependency later becomes `Known(Number)`. The later fact is from the dependency's own eligible source constraint, not from operator-use guessing or arbitrary expected-type coercion.

### Constraint fixture

| Source key | Eligible argument expression | Initial domain | Fact arriving before closure | Final domain |
|---|---|---|---|---|
| earlier | `forward(dependent)` | `{Number, Text}` | `forward`'s dependent return/type equation resolves to Number | `{Number}` |
| later | `target("later")` | `{Text}` | Already known | `{Text}` |

`target` is the parameter whose first row is its earliest eligible call-site constraint. `forward` and `dependent` are ordinary non-recursive functions in the fixture; the Number fact is independently anchored within their constraint-reachable call graph. This is an algorithm-level O-21 specification, not a claim that a parser/runtime has executed the fixture.

### Expected analysis

- Before fixed point, do not commit an anchor from either the initial multi-candidate domain or the later Text site.
- After the independent Number fact propagates, the earliest site's domain is exactly `{Number}` and it establishes the anchor.
- The later Text constraint conflicts with that anchor and reports `parameter_type_mismatch` at the later call argument.
- Downstream diagnostic recovery uses Number for `target` and its dependent expressions/Return analysis; it does not use Text.
- Do not report `unresolved_parameter_type` for `target.value`, because the earliest site resolved to a singleton.

**Outcome:** Static rejection for the later mismatch; stable anchor Number and downstream recovery Number. `not_run`.

## ANCHOR-06 — scheduling independence

Run the ANCHOR-04 and ANCHOR-05 specifications with:

1. source-order FIFO worklist;
2. reverse-source-order LIFO worklist; and
3. a fair schedule that delays the fact resolving the earliest site until the final propagation round.

Expected across schedules:

- identical final evidence ledgers and viable candidate domains;
- identical anchor availability (ANCHOR-04: unavailable; ANCHOR-05: Number);
- identical downstream recovery facts (ANCHOR-04: no candidate-derived type; ANCHOR-05: Number);
- identical diagnostic codes, source locations, and required diagnostic ordering.

This is a specification comparison only. No schedule was actually run.

## Preserved test and approval status

- O21-01…O21-13 and REC-01 retain their IDs and expected outcomes.
- ANCHOR-01…ANCHOR-03 retain their IDs and expected outcomes.
- The prior 14 tests and the prior three anchor tests remain `not_run`.
- ANCHOR-04…ANCHOR-06 are additional `not_run` specifications.
- DR-1…DR-10 remain Proposed. No Parser, type-checker, or Runtime test has been executed.
