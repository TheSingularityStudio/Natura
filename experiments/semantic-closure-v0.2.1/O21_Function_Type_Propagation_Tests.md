# O-21 — Function Type Propagation Tests

**Specification only. All tests are `not_run`; no Natura parser or type checker was run.**

For unresolved-parameter diagnostics, the expected ordering is function declaration order, then parameter order. All static failures occur before execution; stdout shown for successful cases is an expected oracle, not an observed result.

| ID | Natura source | Expected result | Rule |
|---|---|---|---|
| O21-01 Direct anchor | `Show echo(1)`<br>`Define echo from x:`<br>`    Return x` | Static pass; `echo.x = Number`; expected stdout `1\n`. Forward declaration collection permits the call before the definition. | O21-1/2 |
| O21-02 Indirect propagation | `Show outer(1)`<br>`Define outer from x:`<br>`    Return relay(x)`<br>`Define relay from y:`<br>`    Return y` | Static pass; `outer.x = Number`, then `relay.y = Number`; expected stdout `1\n`. | O21-2/3 |
| O21-03 Several equal entry sites | `Show echo(1)`<br>`Show echo(2)`<br>`Define echo from x:`<br>`    Return x` | Static pass; both constraints are exactly Number; expected stdout `1\n2\n`. | O21-1/3 |
| O21-04 Direct conflicting sites | `Show echo(1)`<br>`Show echo("one")`<br>`Define echo from x:`<br>`    Return x` | Static `parameter_type_mismatch` for `echo.x`; no execution. | O21-1/3 |
| O21-05 No call site | `Define unused from x:`<br>`    Return x` | Static `unresolved_parameter_type` for `unused.x`; no execution. | O21-2/3 |
| O21-06 Unanchored chain | `Define first from x:`<br>`    Return second(x)`<br>`Define second from y:`<br>`    Return y` | Static unresolved diagnostics for `first.x`, then `second.y`; no body operation or call chain supplies an entry type. | O21-2/3 |
| O21-07 Calls only in unreachable definition | `Define orphan from x:`<br>`    Return target(1)`<br>`Define target from y:`<br>`    Return y`<br>`Show 0` | Static unresolved diagnostics for `orphan.x`, then `target.y`. `target(1)` is in a definition outside the constraint-reachable set and is not an anchor. | O21-2/3 |
| O21-08 Dead branch in reachable entry | `If false:`<br>`    Show echo("dead")`<br>`Show echo(1)`<br>`Define echo from x:`<br>`    Return x` | Static `parameter_type_mismatch` for `echo.x`: both syntactic call sites constrain it despite the first branch being unreachable. | O21-2/3 |
| O21-09 Dead branch in reachable function | `Show outer(1)`<br>`Define outer from x:`<br>`    If false:`<br>`        Show sink("dead")`<br>`    Return sink(x)`<br>`Define sink from y:`<br>`    Return y` | Static `parameter_type_mismatch` for `sink.y`; calls in all branches of reachable `outer` participate. | O21-2/3 |
| O21-10 Conflicting indirect paths | `Show left(1)`<br>`Show right("s")`<br>`Define left from x:`<br>`    Return sink(x)`<br>`Define right from z:`<br>`    Return sink(z)`<br>`Define sink from p:`<br>`    Return p` | Static `parameter_type_mismatch` for `sink.p` from Number and Text constraints; no execution. | O21-3/4 |
| O21-11 No inference from operator use | `Define plusOne from x:`<br>`    Return x + 1` | Static `unresolved_parameter_type` for `plusOne.x`; `+ 1` does not infer a type from intended use. | O21-1/3 |
| O21-12 Anchoring through a call result | `Show pass(1)`<br>`Define pass from x:`<br>`    Return relay(source(x))`<br>`Define relay from y:`<br>`    Return y`<br>`Define source from z:`<br>`    Return z` | Static pass; `pass.x`, `source.z`, and `relay.y` become Number through fixed-point propagation; expected stdout `1\n`. | O21-3 |
| O21-13 Recursive component even if uncalled | `Define loop from x:`<br>`    Return loop(x)`<br>`Show 0` | Static `unsupported_recursion` before parameter resolution; no execution. | O21-2 |
| O21-14 Closed Record missing field (O-20) | `Let r be {name: "Ada"}`<br>`Show r.email` | Static `unknown_record_field`; no runtime `absent_field` and no execution. | O20-1 |

## Coverage summary

The cases distinguish direct and indirect anchoring, equality and conflict, no-site parameters, an unanchored chain, uncalled definitions, unreachable branches, inaccessible function bodies, multiple propagation paths, operation-based non-inference, call-result propagation, and recursion rejection. O21-01…O21-13 are O-21 test specifications; O21-14 is the focused O-20 regression. All are `not_run`.

