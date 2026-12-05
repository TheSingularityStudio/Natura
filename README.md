# Natura

A descriptive programming language. You describe what should happen; the language makes it
precise, checkable, and executable.

*Describe the world. Define its rules. Let computation follow.*

---

## Repository layout

| Path | Contents |
|---|---|
| `Natura_Language_Specification_0.4_Collection_Update.md` | Historic 0.4 baseline (frozen; source of rules S-01…S-137) |
| `spec/00_Audit_and_Coverage_Matrix.md` | Audit of 0.4: defects, contradictions, coverage matrix, decision brief |
| `spec/Natura_Language_Specification_0.5.md` | Current language specification (normative) |
| `spec/grammar/Natura_Formal_Grammar.md` | Formal lexical and syntactic specification |
| `spec/grammar/Approved_Variant_Registry.md` | Closed registry of approved variants → canonical form |
| `spec/registry/Semantic_Rules_Registry.md` | Complete numbered registry of normative rules |
| `spec/reference/Canonical_Syntax_Reference.md` | Canonical syntax reference, one section per construct |
| `spec/examples/` | Complete example programs (`*.natura`) |
| `spec/tests/Conformance_Test_Suite.md` | Valid, invalid, ambiguous, and edge-case programs |
| `spec/DESIGN_DECISION_LOG.md` | Every significant decision, rationale, and status |
| `spec/OPEN_QUESTIONS_REGISTER.md` | Genuinely unresolved questions only |
| `tools/build_registry.ps1` | Regenerates the semantic rules registry from the normative text |

## Current state (0.5)

| Item | Value |
|---|---|
| Normative rules | **691** — S-01 … S-691, no gaps, no duplicates |
| Confirmed (0.4) | S-01 … S-75 |
| Adopted (0.4 collections) | S-76 … S-137 |
| Added by 0.5 | S-138 … S-691 |
| Input tiers | canonical grammar · closed variant registry · everything else rejected |
| Pending architectural decisions | none |
| Reserved areas | generics, recursion (tasks/rules), dynamic loading, state migration, and 12 more listed in the register |

## Status vocabulary

| Label | Meaning |
|---|---|
| **Confirmed** | Established by the user or by the accepted 0.4 baseline (S-01…S-75). |
| **Recommended and adopted** | Selected under delegated design authority (S-76…S-137 and most of 0.5). |
| **Pending user decision** | Major architectural decision awaiting the user. |
| **Reserved for future version** | Explicitly out of scope for the initial specification. |
| **Illustrative only** | Example carrying no normative force. |

## Non-negotiable properties

1. Every accepted program has exactly one interpretation.
2. Compilation is deterministic and AI-free; the runtime never consults a model.
3. Different approved phrasings of one operation compile to one semantic representation.
4. Behaviour that would change program meaning is never invented by tooling.
5. Effects are declared, checked, and enforced — never inherited implicitly.
