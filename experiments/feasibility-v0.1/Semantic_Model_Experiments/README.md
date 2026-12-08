# Semantic Model Experiments — Natura 1.0 Feasibility v0.1

Each file in this directory is a **proposed** Semantic Model (SM) representation for one
sample program. None of these files is a frozen schema. The design materials explicitly
state that the JSON shown in §4.3 of `Natura_1.0_Design_Materials_v0.1.md` is a
*conceptual example*, not a frozen serialization.

## Conventions used here

- `model_version`: `"0.1-experimental"` — deliberately distinct from any future frozen version.
- `sample`: the sample identifier (`P-001` … `P-010`).
- `source`: the **verbatim** Natura source from the design materials. Never edited.
- `status`: one of
  - `translated_and_executed` — SM produced, Python generated, tests run and compared.
  - `analyzed_not_executed` — SM produced, but execution was not possible/meaningful.
  - `partial` — SM produced only under explicit assumptions; meaning not fully determined.
  - `not_interpretable` — no reliable SM can be produced without inventing semantics.
- `assumptions`: list of `EXPERIMENTAL_ASSUMPTION` entries. These are **not** Natura rules.
- `gaps`: list of `{category, description}` where category is one of
  `LANGUAGE_GAP | SEMANTIC_GAP | MODEL_GAP | AGENT_GAP | TEST_GAP | ENVIRONMENT_GAP`.
- `program`: the proposed SM. Field names follow the conceptual example in §4.3/§4.4/§4.6/§4.7
  of the design materials. Where the materials are silent, the extension is marked
  `"extension": true` and listed under `gaps` as `MODEL_GAP`.

## What these files are not

- Not a JSON Schema.
- Not an approved serialization format.
- Not evidence that the SM is sufficient — see `../Feasibility_Report.md` for the assessment.
