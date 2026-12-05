# Natura Approved Variant Registry 0.5

**Status:** Normative. This registry is tier 2 of the three input tiers (S-671).
**Mechanism:** an entry is an *ordered, deterministic textual rewrite*. The rewriter runs before the canonical
grammar (S-661) and must produce text that parses under `Natura_Formal_Grammar.md`.
**Governing rules:** S-193 (rewriting happens before parsing), S-194 (a variant may apply only when its rewrite is
unambiguous), AX-3 (a variant and its canonical form compile to identical IR).

---

## 0. Rewriter contract

1. **Line-local.** Every rewrite applies within one logical line and preserves the number of logical lines,
   except for the entries explicitly marked *multi-line* (V-015, V-020).
2. **Ordered.** Entries are applied in ascending `V` order. A line is rewritten by the first entry whose pattern
   matches. The registry must therefore be constructed so that no two entries can match the same line
   (S-194); this property is checked by a conformance test (S-677).
3. **Total or failing.** If a pattern partially matches but the rewrite would be ambiguous (two possible
   bindings for a placeholder), the rewriter does **not** rewrite and reports `AmbiguousVariant`.
4. **No meaning.** The rewriter has no semantic model. It does not know types, scopes, or effects, and it cannot
   invent a name, a value, or a declaration.
5. **Idempotent.** Rewriting canonical text produces that same text (S-711). An entry whose pattern matches the
   text an entry produces is a defect, so each pattern excludes its own output. The one place this needs saying
   is V-006: its `⟨name⟩` excludes a name beginning with `the task`, so `Run the task ⟨name⟩ with …` is
   canonical and left alone.
6. **One pass.** Entries are applied once, in ascending order, first match wins. A rewrite therefore cannot loop
   (S-711); re-running the registry on its own output would be a second, independent application, and idempotence
   is the statement that it changes nothing.
7. **Observable in diagnostics.** Diagnostics on rewritten text report the *original* source range, with the
   canonical form shown as context.

## 1. Notation

`⟨x⟩` is a placeholder matched by the grammar fragment named in the entry. A placeholder binds once and must be
used consistently on both sides. `⇒` means "rewrite to".

## 2. Accepted variants

| ID | Variant (accepted) | Canonical form | Rule | Test |
|---|---|---|---|---|
| V-001 | `the ⟨p⟩ of ⟨e⟩` | `⟨e⟩'s ⟨p⟩` | S-207 | T-V001 |
| V-002 | `⟨e⟩ is not in ⟨c⟩` | `not (⟨e⟩ is in ⟨c⟩)` | S-341 | T-V002 |
| V-003 | `Increase ⟨t⟩ by ⟨n⟩.` | `⟨t⟩ becomes ⟨t⟩ plus ⟨n⟩.` | S-262 | T-V003 |
| V-004 | `Decrease ⟨t⟩ by ⟨n⟩.` | `⟨t⟩ becomes ⟨t⟩ minus ⟨n⟩.` | S-262 | T-V004 |
| V-005 | `Set ⟨t⟩ to ⟨v⟩.` | `⟨t⟩ becomes ⟨v⟩.` | S-259 | T-V005 |
| V-006 | `Run ⟨name⟩ with …` where `⟨name⟩` does not begin with `the task` | `Run the task ⟨name⟩ with …` | S-294 | T-V006 |
| V-007 | `Find every ⟨x⟩ whose ⟨p⟩.` | `Find all ⟨x⟩ whose ⟨p⟩.` | S-336 | T-V007 |
| V-008 | `Find any ⟨x⟩ whose ⟨p⟩.` | `Find the first ⟨x⟩ whose ⟨p⟩.` | S-337 | T-V008 |
| V-009 | `a ⟨T⟩, which may be nothing` | `an optional ⟨T⟩` | S-523 | T-V009 |
| V-010 | `a collection of nullable ⟨T⟩` | `a collection of optional ⟨T⟩` | S-329 | T-V010 |
| V-011 | `a List of ⟨T⟩` | `a collection of ⟨T⟩` | S-329 | T-V011 |
| V-012 | `either ⟨T⟩ or ⟨U⟩` | `a ⟨T⟩ or a ⟨U⟩` | S-524 | T-V012 |
| V-013 | `⟨A⟩ union ⟨B⟩` | `the union of ⟨A⟩ and ⟨B⟩` | S-352 | T-V013 |
| V-014 | `⟨A⟩ intersect ⟨B⟩` | `the elements common to ⟨A⟩ and ⟨B⟩` | S-352 | T-V014 |
| V-015 | `⟨A⟩ without ⟨B⟩` | `the elements of ⟨A⟩ that are not in ⟨B⟩` | S-352 | T-V015 |
| V-016 | `Otherwise if ⟨c⟩` | `Otherwise, if ⟨c⟩` | S-388 | T-V016 |
| V-017 | `⟨n⟩ + ⟨m⟩` / `-` / `*` / `/` | `plus` / `minus` / `multiplied by` / `divided by` | S-434 | T-V017 |
| V-018 | *multi-line* `⟨E⟩ is a ⟨T⟩, whose ⟨p⟩ is ⟨v⟩.` | `⟨E⟩ is a ⟨T⟩.` + `⟨E⟩'s ⟨p⟩ is ⟨v⟩.` | S-205 | T-V018 |
| V-019 | *multi-line* `⟨E⟩ is ⟨N⟩ ⟨unit⟩ old.` | `⟨E⟩'s age is ⟨N⟩ ⟨unit⟩.` | S-206 | T-V019 |
| V-020 | *multi-line* `Entity: ⟨E⟩` + `⟨E⟩ is a ⟨T⟩.` | `⟨E⟩ is a ⟨T⟩.` | S-202 | T-V020 |
| V-021 | `If ⟨c⟩, ⟨s⟩.` | `If ⟨c⟩` + `⟨s⟩` + `The condition ends.` | S-393 | T-V021 |
| V-022 | `a T, which may be omitted` + default | unchanged (both clauses are canonical) | S-283 | T-V022 |
| V-023 | `the number of ⟨c⟩` | `the count of ⟨c⟩` | S-356 | T-V023 |
| V-024 | `the sum of ⟨c⟩` | `the total of ⟨c⟩` | S-356 | T-V024 |
| V-025 | `⟨c⟩'s first element` | `the first ⟨1⟩ of ⟨c⟩` | S-368 | T-V025 |

## 3. Rejected forms (explicitly **not** variants)

These appear in the 0.4 baseline or in ordinary English. They are listed so that rejection is a decided,
tested behaviour rather than an accident (S-344, S-15).

| ID | Rejected form | Reason | Correct form |
|---|---|---|---|
| X-001 | `Create a collection containing twice each score.` | Binds no iteration variable; the compiler would have to invent one (AX-4). | `Create a collection containing twice the score for each score in the scores.` |
| X-002 | `Create a task that calculates the average.` | The task's name cannot be derived mechanically from "calculates the average", and two such forms would collide. | `Task: Calculate the average` |
| X-003 | `I want a task to calculate the average.` | A request, not a declaration. Prose never becomes executable (S-15, S-176). | `Task: Calculate the average` |
| X-004 | `The student is failed.` | Passive voice with an implied actor and an implied operation; the subject of the effect is undetermined. | `Set the student's status to failing.` |
| X-005 | `Handle the error.` | Names no operation and no recovery strategy; would require inventing behaviour (S-53, AX-4). | `If the attempt fails with a ⟨E⟩, ⟨explicit recovery⟩.` |
| X-006 | `Do the calculation and also log it and notify the teacher.` | Three effects in one sentence; effect boundaries must be visible per statement (S-583). | Three statements. |
| X-007 | `Tom is 18.` where `Tom` is a declared entity | Classification is not assignment; a bare value cannot classify an entity. | `Tom's age is 18.` |

`Sort the scores.` with neither direction nor key is **accepted**, not rejected: ascending is the defined default
(S-346) and sortability is checked on the element type (S-347). It is recorded here because a reader might expect
it to be rejected for incompleteness.

## 4. Change procedure

Adding an entry requires (S-680): an unused `V` identifier, the canonical form it produces, the rule that
authorizes it, a conformance test establishing that the variant and canonical form produce identical IR
(S-677), and a compatibility classification (S-683). Removing an entry is a major-version change (S-685), because
it invalidates source that used the variant.

The registry is closed by construction: an authoring tool may *propose* a new variant, but a proposal becomes a
variant only through this procedure. An assistant never extends the registry at compile time (S-652).

