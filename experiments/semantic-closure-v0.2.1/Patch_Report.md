# Natura 1.0 — Semantic Closure Patch v0.2.1

**Status: targeted review patch. No Decision Request is approved; no Parser or Runtime conformance is claimed.**

## Scope and preservation

This patch resolves the proposed treatment of O-20, specifies a deterministic function-parameter constraint algorithm for O-21, and independently checks the mathematical expectations of NUM-01…NUM-23. The v0.2 directory, historical issue records, samples, and approval states were not modified. The accompanying `Contract_Patch_Set.md` supplies exact replacement/addition clauses for carrying this proposal into a future revision.

## Results

| Work item | Previous state | v0.2.1 treatment | Status |
|---|---|---|---|
| O-20 — Record field access | Closed Records conflicted with a runtime `absent_field` error for a statically missing field. | Recommend static rejection (`unknown_record_field`) for a field absent from a closed Record type; dynamic Records are excluded from 1.0. `absent_field` is reserved for a future dynamic-Record contract and is not a 1.0 EvaluationError. | **Semantically resolved as a proposal; DR-3 approval still required.** |
| O-21 — Parameter constraints | “Infer from call sites” did not specify interprocedural propagation, reachability, or unanchored chains. | Define a whole-program call graph, entry-reachable constraint region, deterministic monotone type-fact propagation, exact-match conflict handling, and unresolved-parameter reporting. | **Algorithm specified as a proposal; DR-9 approval and implementation validation remain required.** |
| NUM-01…NUM-23 | v0.2 vectors were authored using an available binary64 tool, not independently checked using exact decimal arithmetic. | Independently parsed decimal tokens as exact rationals, rounded with integer quotient/remainder and ties-to-even, reconstructed binary64 values, searched shortest round-tripping decimal candidates, and compared the resulting bytes against every vector. | **23/23 mathematical expectations agree with the v0.2 table. This is not Natura Runtime conformance.** |

## Number verification outcome

- **Differences:** none found.
- **Unverifiable vectors:** none for the mathematical/source-level expectation. NUM-20 and NUM-21 intentionally have no resulting Number value because the specified outcome is a division error or parse error.
- **Natura Runtime confirmation:** all 23 remain `not_run`; no Natura parser, runtime, or target-language implementation was executed.
- **Notable checks:** NUM-14 is below the exact halfway threshold and rounds to positive zero; NUM-18 rounds to positive infinity and therefore is correctly rejected as a literal; NUM-19 overflows during arithmetic and maps to `non_finite_number`; NUM-16 preserves the negative-zero bit internally while rendering `0\n`.

## Decisions and remaining work

- DR-1…DR-10 remain **Proposed**. In particular, O-20 is a recommendation under DR-3, not an approval.
- O-21's algorithm is a proposed clarification under DR-9. Full grammar, parser, type checker, and execution tests remain pending.
- The complete 121-test v0.2 suite remains `not_run`; this patch does not change those statuses.
- Natura 1.0 is not frozen. The materials may proceed to user decision review, but not to a conformance claim.

