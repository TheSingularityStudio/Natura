# Natura 1.0 — Approval Sheet, Patch v0.2

**Decision draft only. No DR is Approved.** Original DR numbers and decision authority remain unchanged.

| DR | Original question / recommendation | v0.2 candidate recommendation | Status / approval | Rules and tests | Compatibility |
|---|---|---|---|---|---|
| DR-1 | **Original recommendation:** P-001…P-007 constructs as sample sources, but only determinable constructs in core; P-006 needs a compliant rewrite; P-003 pure Sort and P-005 approved call syntax; P-008…P-010 exploratory. | Keep the small deterministic core; unsupported API/grouping/custom types/modules are rejected. Original samples are not all conformance-ready. | **Proposed; user approval required** | Core §§1/11; all test suite | No original sample changed |
| DR-2 | **Original recommendation:** mutable Let; Set reassigns an existing binding; unbound Set and same-scope duplicate Let are errors. | Let fixes inferred type; Set same-type rebind only; structural values not mutated through aliases. | **Proposed; user approval required** | Binding §§1/4; binding tests | P-004 can fit candidate; no approval implied |
| DR-3 | **Original recommendation:** distinguish Nothing, absent field, empty List, missing search and execution error; leave missing-search behavior OPEN. | Independent Nothing, no nullable, empty typed List; decide whether closed-record missing fields reject statically (candidate recommendation) or require dynamic records for runtime `absent_field`; missing-search behavior remains explicit unsupported/OPEN. | **Proposed; user approval required** | Binding §3; Open O-20 |
| DR-4 | **Original recommendation:** Result<T,E> with ok/error, try, is ok/is error, Require permission, environment grant/deny; matching-branch extraction syntax, search, function boundary and exit behavior require companion decisions. | Finite Result tag/payload type state; matching-branch success/error extraction; EvaluationError separate; try captures into ErrorSnapshot; static permission closure separate from runtime grant; ambient stdout has no capability. | **Proposed; user approval required** | Result/Permission contracts; RST/PERM |
| DR-5 | **Original recommendation:** IEEE-754 binary64, shortest round-trip, trim integer `.0`. | Exact binary64 conversion and arithmetic; unique shortest-decimal selection plus fixed notation algorithm and bytes. | **Proposed; user approval required** | Core §10; NUM suite |
| DR-6 | **Original recommendations conflict:** initial DR-6 recommended stable in-place Sort; revised DR-6 recommended pure transform with explicit result binding. | Pure stable transform, key once per element, explicit output binding. | **Proposed; user approval required** | Core §7; Sort suite |
| DR-7 | **Original recommendations conflict:** initial DR-7 proposed a previous-operation implicit binding; revised DR-7 recommends explicit result bindings. | Remove anaphora from core; name each intermediate explicitly. | **Proposed; user approval required** | Core §9; CSV suite |
| DR-8 | **Original recommendation:** defer user-defined types; retain P-010 as exploratory and do not approve custom types in core. | Defer; core rejects `Define a type`. | **Proposed; user approval required** | Core §1; unsupported test |
| DR-9 | **Original recommendations conflict:** initial DR-9 recommended `name from args` with `Define` disambiguation; revised DR-9 presents parentheses as the clearer alternative and the v0.1 approval draft recommends it. | Use parentheses; require >=1 parameter; support program-wide forward calls; reject unknown, duplicate, recursive, wrong-arity and incompatible call-site type cases; parameter types are inferred only from consistent concrete call sites. | **Proposed; user approval required** | Syntax §2/4; FN suite |
| DR-10 | **Original recommendation:** explicit Schema in Read, no implicit coercion; original P-006 remains unchanged. | Strict explicit Schema; Text path expressions; environment-supplied path root/policy; Save Schema controls output column order. | **Proposed; user approval required** | CSV contract; CSV suite |

## Approval limitations

- Approval of this candidate does not itself freeze a grammar, SM serialization schema, error registry or host protocol.
- DR-4 includes choices that were not explicit in the prior requests: ErrorSnapshot payload shape, `stdout_write` as Ambient Effect, finite Result inference, and file permission behavior. These must be accepted or changed explicitly.
- DR-5 includes a shortest-decimal tie-break and scientific notation threshold. The provided vectors are static expectations; all conformance tests remain `not_run`.
- DR-9 adds program-wide forward calls, rejects zero-argument functions/recursion, and infers parameter types from call sites (rejecting an uncalled parameterized function). These are part of the recommendation, not approved by writing them here.
- DI-018's exact nonzero exit code can be decided in the Execution Environment contract; it must not be left to an Agent implementation choice.

All existing DRs remain Proposed pending the user. No implied consent or default approval.
