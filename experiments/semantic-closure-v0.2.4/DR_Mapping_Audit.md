# DR Mapping Audit — DR-3, Nothing, and O-20

**Conclusion: The canonical materials unambiguously place Nothing/nullability and absent-field semantics together under DR-3 as one grouped Null-model decision. O-20 does not require a new DR number. No approval is implied.**

## Primary-source evidence

| Canonical material | DR-3 text/scope | Finding |
|---|---|---|
| `experiments/core-definition-v0.1/Decision_Requests.md`, “DR-3 — Null model (DI-008)” | The question explicitly asks how to distinguish `nothing`, absent fields, empty collections, missing results, and errors. Its recommendation combines one `nothing` literal with absent-field error behavior and empty collection distinction. | DR-3 includes both Nothing and absent-field behavior in one decision request. |
| `experiments/core-definition-audit-v0.1/Revised_Decision_Requests.md`, “DR-3 Null 模型” | Recommends retaining the distinction among nothing, absent field, empty List, missing result, and execution error. | Revised wording retains the same grouped scope. |
| `experiments/integrated-semantic-closure-v0.1/Final_Approval_Sheet.md`, “DR-3 — Null / Nothing 模型” | The original question lists Nothing, absent field, empty List, missing search, and execution error; its recommendation covers independent Nothing and absent-field error semantics. | The approval artifact also treats both as one DR-3 row. |
| `experiments/semantic-closure-patch-v0.2/Revised_Final_Approval_Sheet.md`, DR-3 row | The original question again lists Nothing and absent field together. The candidate row separately states independent Nothing/no nullable and asks whether missing closed-Record fields reject statically or require dynamic records. | The v0.2 candidate explicitly places O-20's field-access choice within DR-3. |

## Current reference audit

| Reference location | Observed wording | v0.2.4 correction |
|---|---|---|
| v0.2.1 `Updated_Open_Issues.md`, O-04 and O-20 | O-04 says approval is needed for Nothing/nullability and the O-20 rule; O-20 says the user choice is under DR-3. | Preserve one grouped DR-3 decision in the new Open Issues copy; do not create or imply a separate O-20 DR. |
| v0.2.2 `O20_Record_Field_Resolution.md` and `Contract_Patch_Set.md` | O-20 says DR-3 approval is required; the patch asks the user to accept/reject the static-field recommendation under DR-3. | Consistent with the canonical mapping. |
| v0.2.3 `Updated_Open_Issues.md`, O-04 and O-20 | O-04 groups Nothing/nullability and O-20 in its question; O-20 row itself omits an explicit `/ DR-3` label. | The new Open Issues copy names both under the same DR-3 grouped decision, eliminating the reference gap. |
| v0.2.2 `Revised_Final_Approval_Sheet.md`, DR-3 | Single DR-3 row includes both independent Nothing/no-nullable and the static-vs-dynamic missing-field choice. | Updated Approval Sheet retains one DR-3 row and labels the grouping explicitly. |

## Change in recommendation versus DR identity

The original DR-3 recommendation describes absent-field access as an error. O-20 later recommends static rejection when a closed Record type proves the field absent, reserving runtime `absent_field` for a future dynamic-Record feature. This is a refinement/change to the **candidate resolution within DR-3**, not evidence for a new decision request. The recommended static treatment remains Proposed and requires user approval together with the grouped Null/Nothing model.

DR-3 concerns the taxonomy/distinction among Nothing, absent fields, empty collections, missing results, and execution errors. DR-4 separately governs the operational Result/try/permission mechanisms. Recognizing the DR-3 grouping does not merge DR-3 with DR-4 or transfer DR-4 mechanics into DR-3.

## Audit result

- Mapping is unambiguous: **DR-3 covers both Nothing/nullability and O-20 field-access semantics as one grouped decision.**
- Canonical numbering remains DR-1…DR-10. No DR is renumbered, split, merged, or newly invented.
- DR-3 remains Proposed and unapproved.

