# Cross-Document Consistency Report — Patch v0.2.5

**Scope:** deterministic O-21 anchor selection, downstream propagation, return recovery types, new tests, and unchanged prior semantic/approval statuses.

## Consistency matrix

| Topic | v0.2.5 rule | Documents |
|---|---|---|
| Discovery vs commitment | Call-site facts are source-indexed and accumulated before anchor selection; no arbitrary first-discovered `Known(T)` is committed. | Anchor Resolution §§1–3; Patch Report |
| Earliest anchor | After candidate closure, minimum source-order eligible site selects the anchor, even if it becomes known in a later pass. | Anchor Resolution §3; ANCHOR-01/02 |
| Conflicting constraints | The earliest constraint is the diagnostic anchor; later differences are reported. Conflicted parameters use the anchor only in deterministic diagnostic recovery, not as a valid semantic type. | Anchor Resolution §4; ANCHOR-01 |
| Downstream effects | A frozen anchor map drives downstream parameter diagnostics and recovery return types; later conflicts do not overwrite it. | Anchor Resolution §4; ANCHOR-01/02 |
| Scheduler independence | Candidate facts use stable source identities and monotone set accumulation; anchor selection and diagnostic replay are source-ordered. | Anchor Resolution §§3–5; ANCHOR-02 |
| Termination | Finite syntax nodes, source keys, interned type terms, and monotone facts; finite eligibility transitions and no recursive function graph. | Anchor Resolution §5 |
| Existing type model | Successful programs still finalize parameters to `Known(T)` or remain unresolved. Candidate sets and recovery states are analysis-only; no union type is added. | Anchor Resolution §§1/4/6; Patch Report |
| Test coverage | ANCHOR-01 covers delayed earlier vs immediate later conflicting constraints and downstream diagnostics; ANCHOR-02 reverses schedule; ANCHOR-03 checks consistent resolution. | Anchor Tests |
| Prior tests and design | O21-01…O21-13 and REC-01 keep IDs/outcomes; O-20, DR-3 mapping, and Number rules are unchanged. | Patch Report; Updated Open Issues |
| Status | All prior 14 and three new tests are `not_run`; DR-1…DR-10 remain Proposed; no implementation testing. | Anchor Tests; Updated Open Issues; Patch Report |

## Verification of the required regression

ANCHOR-01 establishes the earlier `choose(passThrough(1))` constraint as Number only after propagation through `passThrough` and `relay`; the later `choose("later")` call is immediately Text. The selected anchor remains the earlier Number call. Downstream, the earlier `sink("seed")` call selects Text for `sink.item`; the later body call `sink(value)` conflicts under `choose.value`'s Number diagnostic-recovery anchor. The expected recovery return types are `sink: Text` and `choose: Text`.

ANCHOR-02 requires this same ledger, anchor map, recovery type map, and ordered diagnostics under opposite worklist schedules. These remain unexecuted specifications, not test results.

## Preserved scope

- O-20 Record semantics and DR-3 mapping are unchanged.
- Number rules and independent verification materials are unchanged and were not rerun.
- Existing O21-01…O21-13 and REC-01 expected outcomes are unchanged.
- No DR approval, Parser/Runtime test, or implementation expansion occurred.

