# O-21 and Record Field Regression Tests — v0.2.2

**Specification only. All 14 test cases are `not_run`; no Natura parser or type checker was run.**

O-21 test IDs remain `O21-01`…`O21-13`. The closed-Record regression is `REC-01`, not an O21 test ID. Static failures occur before execution; expected output is an oracle, not observed output.

| ID | Natura source | Expected result | Rule |
|---|---|---|---|
| O21-01 Direct anchor | `Show echo(1)`<br>`Define echo from x:`<br>`    Return x` | Static pass; `echo.x = Number`; expected stdout `1\n`. Forward declaration collection permits the call before the definition. | O21-1/2 |
| O21-02 Indirect propagation | `Show outer(1)`<br>`Define outer from x:`<br>`    Return relay(x)`<br>`Define relay from y:`<br>`    Return y` | Static pass; `outer.x = Number`, then `relay.y = Number`; expected stdout `1\n`. | O21-2/3 |
| O21-03 Several equal entry sites | `Show echo(1)`<br>`Show echo(2)`<br>`Define echo from x:`<br>`    Return x` | Static pass; both constraints are exactly Number; expected stdout `1\n2\n`. | O21-1/3 |
| O21-04 Direct conflicting sites | `Show echo(1)`<br>`Show echo("one")`<br>`Define echo from x:`<br>`    Return x` | Static `parameter_type_mismatch` for `echo.x`, attached to the later conflicting call argument; no execution. | O21-1/3 |
| O21-05 No call site | `Define unused from x:`<br>`    Return x` | Static `unresolved_parameter_type` for `unused.x`; no execution. | O21-2/3 |
| O21-06 Unanchored chain | `Define first from x:`<br>`    Return second(x)`<br>`Define second from y:`<br>`    Return y` | Static unresolved diagnostics for `first.x`, then `second.y`; no body operation or call chain supplies an entry type. | O21-2/3 |
| O21-07 Unreachable body is still checked | `Define orphan from x:`<br>`    Let r be {name: "Ada"}`<br>`    Show r.email`<br>`    Show true + 1`<br>`    Let known be ok(1)`<br>`    If known is error:`<br>`        Show error value of known`<br>`    Let ignored be target(1)`<br>`    If x:`<br>`        Return 1`<br>`    Otherwise:`<br>`        Return "wrong"`<br>`Define target from y:`<br>`    Return y`<br>`Show target("anchor")` | Static rejection. `target.y` is anchored as Text by the entry call; the `target(1)` call in unreachable `orphan` is checked against that known type and reports `parameter_type_mismatch`, but is not an anchor. Also report `unknown_record_field` for `r.email`, the existing Number-only `+` operand type error, `unreachable_result_extraction`, `return_type_mismatch` for the two possible function-local Return paths, and `unresolved_parameter_type` for `orphan.x`. No execution. | O21-2/3; O20-1 |
| O21-08 Dead branch in reachable entry | `If false:`<br>`    Show echo("dead")`<br>`Show echo(1)`<br>`Define echo from x:`<br>`    Return x` | Static `parameter_type_mismatch` for `echo.x`: both syntactic call sites constrain it despite the first branch being unreachable. | O21-2/3 |
| O21-09 Dead branch in reachable function | `Show outer(1)`<br>`Define outer from x:`<br>`    If false:`<br>`        Show sink("dead")`<br>`    Return sink(x)`<br>`Define sink from y:`<br>`    Return y` | Static `parameter_type_mismatch` for `sink.y`; calls in all branches of reachable `outer` participate. | O21-2/3 |
| O21-10 Conflicting indirect paths | `Show left(1)`<br>`Show right("s")`<br>`Define left from x:`<br>`    Return sink(x)`<br>`Define right from z:`<br>`    Return sink(z)`<br>`Define sink from p:`<br>`    Return p` | Static `parameter_type_mismatch` for `sink.p` from Number and Text constraints. It is ordered by `sink` declaration, `p` parameter, then the source order of the conflicting call arguments. No execution. | O21-3/4 |
| O21-11 No inference from operator use | `Define plusOne from x:`<br>`    Return x + 1` | Static `unresolved_parameter_type` for `plusOne.x`; `+ 1` does not infer a type from intended use. The dependent operator obligation is not silently accepted. | O21-1/3 |
| O21-12 Anchoring through a call result | `Show pass(1)`<br>`Define pass from x:`<br>`    Return relay(source(x))`<br>`Define relay from y:`<br>`    Return y`<br>`Define source from z:`<br>`    Return z` | Static pass; `pass.x`, `source.z`, and `relay.y` become Number through fixed-point propagation; expected stdout `1\n`. | O21-3 |
| O21-13 Recursive component even if uncalled | `Define loop from x:`<br>`    Return loop(x)`<br>`Show 0` | Whole-program static `unsupported_recursion` before parameter resolution; no execution. | O21-2 |
| REC-01 Closed Record missing field (O-20) | `Let r be {name: "Ada"}`<br>`Show r.email` | Static `unknown_record_field`; no runtime `absent_field` and no execution. | O20-1 |

## Coverage and status

There are exactly 14 cases: 13 O-21 cases plus the single O-20 `REC-01` regression. O21-07 checks that unreachable bodies still receive operator, Record field, Result extraction, Return-join, call, and unresolved-parameter checks while remaining excluded as parameter anchors; a call in that body is checked against a known target parameter without becoming a constraint. O21-04/O21-10 exercise deterministic parameter-conflict reporting. All 14 are `not_run`.

