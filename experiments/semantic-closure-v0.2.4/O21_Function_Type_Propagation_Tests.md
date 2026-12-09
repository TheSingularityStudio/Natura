# O-21 and Record Field Regression Tests — v0.2.4

**Specification only. All 14 test cases are `not_run`; no Natura parser or type checker was run.**

O-21 test IDs remain O21-01…O21-13; O-20 remains REC-01. No source, ID, or expected outcome is changed. O21-07's outcome is clarified to distinguish provisional Return analysis from final diagnostics.

| ID | Natura source | Expected result | Rule | Status |
|---|---|---|---|---|
| O21-01 Direct anchor | `Show echo(1)`<br>`Define echo from x:`<br>`    Return x` | Static pass; `echo.x = Number`; expected stdout `1\n`. Forward declaration collection permits the call before the definition. | O21-1/2 | `not_run` |
| O21-02 Indirect propagation | `Show outer(1)`<br>`Define outer from x:`<br>`    Return relay(x)`<br>`Define relay from y:`<br>`    Return y` | Static pass; `outer.x = Number`, then `relay.y = Number`; expected stdout `1\n`. | O21-2/3 | `not_run` |
| O21-03 Several equal entry sites | `Show echo(1)`<br>`Show echo(2)`<br>`Define echo from x:`<br>`    Return x` | Static pass; both constraints are exactly Number; expected stdout `1\n2\n`. | O21-1/3 | `not_run` |
| O21-04 Direct conflicting sites | `Show echo(1)`<br>`Show echo("one")`<br>`Define echo from x:`<br>`    Return x` | Static `parameter_type_mismatch` for `echo.x`, attached to the later conflicting call argument; no execution. | O21-1/3 | `not_run` |
| O21-05 No call site | `Define unused from x:`<br>`    Return x` | Static `unresolved_parameter_type` for `unused.x`; no execution. | O21-2/3 | `not_run` |
| O21-06 Unanchored chain | `Define first from x:`<br>`    Return second(x)`<br>`Define second from y:`<br>`    Return y` | Static unresolved diagnostics for `first.x`, then `second.y`; no body operation or call chain supplies an entry type. | O21-2/3 | `not_run` |
| O21-07 Unresolved condition and unreachable-body checks | `Define orphan from x:`<br>`    Let r be {name: "Ada"}`<br>`    Show r.email`<br>`    Show true + 1`<br>`    Let known be ok(1)`<br>`    If known is error:`<br>`        Show error value of known`<br>`    Let ignored be target(1)`<br>`    If x:`<br>`        Return 1`<br>`    Otherwise:`<br>`        Return "wrong"`<br>`Define target from y:`<br>`    Return y`<br>`Show target("anchor")` | Static rejection. `target.y` is anchored as Text by the entry call; the unreachable `target(1)` call reports `parameter_type_mismatch` but is not an anchor. Existing independent diagnostics remain: `unknown_record_field`, the Number-only `+` operand type error, and `unreachable_result_extraction`. During propagation, the Number/Text Returns form a provisional conflict only; after fixed point `If x` remains unresolved, so both Returns are in the final join and `return_type_mismatch` is emitted. Also report `unresolved_parameter_type` for `orphan.x`. No provisional-only diagnostic is reported; no execution. | O21-2/3; O20-1 | `not_run` |
| O21-08 Dead branch in reachable entry | `If false:`<br>`    Show echo("dead")`<br>`Show echo(1)`<br>`Define echo from x:`<br>`    Return x` | Static `parameter_type_mismatch` for `echo.x`: both syntactic call sites constrain it despite the first branch being unreachable. | O21-2/3 | `not_run` |
| O21-09 Dead branch in reachable function | `Show outer(1)`<br>`Define outer from x:`<br>`    If false:`<br>`        Show sink("dead")`<br>`    Return sink(x)`<br>`Define sink from y:`<br>`    Return y` | Static `parameter_type_mismatch` for `sink.y`; calls in all branches of reachable `outer` participate. | O21-2/3 | `not_run` |
| O21-10 Conflicting indirect paths | `Show left(1)`<br>`Show right("s")`<br>`Define left from x:`<br>`    Return sink(x)`<br>`Define right from z:`<br>`    Return sink(z)`<br>`Define sink from p:`<br>`    Return p` | Static `parameter_type_mismatch` for `sink.p` from Number and Text constraints. It is ordered by `sink` declaration, `p` parameter, then the source order of the conflicting call arguments. No execution. | O21-3/4 | `not_run` |
| O21-11 No inference from operator use | `Define plusOne from x:`<br>`    Return x + 1` | Static `unresolved_parameter_type` for `plusOne.x`; `+ 1` does not infer a type from intended use. The dependent operator obligation is not silently accepted. | O21-1/3 | `not_run` |
| O21-12 Anchoring through a call result | `Show pass(1)`<br>`Define pass from x:`<br>`    Return relay(source(x))`<br>`Define relay from y:`<br>`    Return y`<br>`Define source from z:`<br>`    Return z` | Static pass; `pass.x`, `source.z`, and `relay.y` become Number through fixed-point propagation; expected stdout `1\n`. | O21-3 | `not_run` |
| O21-13 Recursive component even if uncalled | `Define loop from x:`<br>`    Return loop(x)`<br>`Show 0` | Whole-program static `unsupported_recursion` before parameter resolution; no execution. | O21-2 | `not_run` |
| REC-01 Closed Record missing field (O-20) | `Let r be {name: "Ada"}`<br>`Show r.email` | Static `unknown_record_field`; no runtime `absent_field` and no execution. | O20-1 | `not_run` |

## O21-07 diagnostic finalization

The provisional Number/Text conflict is not immediately emitted. Once propagation stabilizes, `x` remains unresolved, so both branches remain potentially reachable in the final join. The final join emits exactly the existing `return_type_mismatch`; independently, unresolved `orphan.x` emits `unresolved_parameter_type`. Neither branch is removed and the program is not executed.

If a later fixed-point fact instead proves a Boolean condition constant and one branch unreachable, recompute the final join without that branch's Returns. Any provisional conflict that depended only on those Returns must not remain as a diagnostic; the dead branch's expressions are still statically checked.

There are exactly 14 specifications: O21-01…O21-13 and REC-01. All remain `not_run`.

