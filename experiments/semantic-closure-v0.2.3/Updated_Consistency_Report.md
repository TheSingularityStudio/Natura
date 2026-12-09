# Cross-Document Consistency Report — Patch v0.2.3

**Scope:** O-21 unresolved-condition Return analysis, O21-07's expected result, the related open issue, and unchanged O-20/Number/approval/test statuses. This is a document audit, not an implementation test.

## Canonical rule alignment

| Topic | v0.2.3 rule | Documents checked |
|---|---|---|
| Unresolved condition type | Keep a pending Boolean obligation; do not infer Boolean, evaluate the condition, or prune either branch. | O-21 algorithm §4; O21-07; Updated Open Issues O-21 |
| Provisional Return join | Include every potentially reachable Return from both branches while condition/type reachability remains unresolved. Missing `Otherwise` preserves possible fallthrough under the existing rule. | O-21 algorithm §4; O21-07 |
| Return conflict | Independently known incompatible Return types produce existing `return_type_mismatch`; unresolved condition does not suppress that conflict. | O-21 algorithm §§3–5; O21-07 |
| Unresolved formal | If still unresolved after propagation, report `unresolved_parameter_type` separately; no execution occurs. | O-21 algorithm §§2/4; O21-07; Updated Open Issues O-21 |
| Known conditions | Existing rules remain: known Boolean constants may establish an unreachable branch; expressions remain statically checked, while proven-dead Returns do not contribute to final Return join. A Boolean with unknown value keeps both branches possible. | O-21 algorithm §4; O21-07 |
| O-20 | Closed Records, static `unknown_record_field`, and no 1.0 runtime `absent_field` are unchanged. | Patch Report; O21 test REC-01; Updated Open Issues O-20 |
| Number | Prior mathematical vector verification is unchanged and was not rerun. No Runtime/cross-target claim. | Patch Report; Updated Open Issues O-08/O-15 |
| IDs/count/status | O21-01…O21-13 and REC-01 remain 14 tests, all `not_run`; DR-1…DR-10 remain Proposed. | O21 test specification; Patch Report; Updated Open Issues |

## O21-07 resolution

The test leaves `orphan.x` without a type anchor. The `If x` condition is therefore unresolved. Both `Return 1` and `Return "wrong"` are provisionally included in the function's Return join. Their known types conflict and the required existing diagnostic is `return_type_mismatch`; `unresolved_parameter_type` for `orphan.x` is also reported. Neither branch may be silently removed or executed.

The other O21-07 expected diagnostics from v0.2.2 remain: static missing Record field, Number-only `+` operand violation, unreachable Result extraction, and mismatch of the unreachable body's `target(1)` call against the entry-anchored Text parameter. No expectation was replaced by this patch.

## Unchanged constraints

- Parameter constraint graph and reachability are unchanged.
- O-20 rule and REC-01 are unchanged.
- Number verification materials were not edited or rerun.
- All 14 test cases are `not_run`.
- No DR was approved; Natura 1.0 is neither frozen nor implementation-conformant.

## Verdict

The unresolved-condition Return rule, O21-07 expectation, and O-21 open-issue description are aligned. The patch is ready for user review only; implementation testing and DR approval remain pending.

