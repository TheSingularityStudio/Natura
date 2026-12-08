# Design Issues — Natura 1.0 Feasibility v0.1

Every issue below was found by attempting to translate P-001…P-010 without inventing
semantics. `Requires user approval` means the fix changes the language or the approved
direction; it is not something an Agent may decide.

Severity: **Blocker** = a sample cannot be interpreted at all · **Major** = sample only
interpretable under assumptions · **Minor** = cosmetic or local.

---

## DI-001 — No grammar exists at all
- **Affected:** all samples
- **Severity:** Blocker
- **Problem:** The materials contain no lexical or syntactic grammar. Every construct
  (`Let … be`, `If … Otherwise:`, `For each … in`, `Define … from`, `where`, `Sort … by`)
  is known only from examples. There is no way to decide whether a given token sequence is
  a valid Natura program.
- **Why it matters:** Without a grammar, "deterministic interpretation" is unachievable;
  two Agents can both be "reasonable" and disagree.
- **Possible solutions:** (a) write a minimal EBNF for the constructs used by P-001…P-010;
  (b) adopt an existing expression grammar and extend it; (c) defer grammar and accept
  Agent-only parsing for Phase 1.
- **Recommended:** (a), scoped strictly to the constructs the ten samples exercise.
- **Requires user approval:** Yes — it fixes the shape of the language.

## DI-002 — `Let` vs `Set` semantics unresolved
- **Affected:** P-004 (and every program with a loop accumulator)
- **Severity:** Blocker
- **Problem:** The materials explicitly refuse to decide ("不得擅自认定 Let 或 Set 的最终语义").
  P-004 cannot be interpreted without choosing.
- **Why it matters:** Every accumulator, counter, and state machine depends on this.
- **Possible solutions:** (a) `Let` = immutable, `Set` = mutable rebinding of an existing
  `Let`; (b) all bindings mutable, `Set` is sugar; (c) `Let` immutable, no `Set`, use
  explicit `Accumulate`/`Fold`.
- **Recommended:** (a) — it matches the surface reading of the two keywords and keeps
  immutability as the default.
- **Requires user approval:** Yes.

## DI-003 — Numeric rendering and typing undefined
- **Affected:** P-001, P-004, P-005
- **Severity:** Major
- **Problem:** `120 * 3 * 0.9` yields `324.0` in IEEE-754, but the documented expected
  output is `324`. No rule states integer vs float typing, promotion, or how a Number is
  printed.
- **Why it matters:** Every numeric program's output is unverifiable byte-for-byte.
- **Possible solutions:** (a) all Numbers are IEEE-754 doubles, rendering trims a trailing
  `.0`; (b) integers and floats are distinct types with explicit promotion; (c) decimal
  arithmetic.
- **Recommended:** (a) for Phase 1, documented explicitly; revisit if money is a use case.
- **Requires user approval:** Yes (it changes observable output).

## DI-004 — Comparison and boolean vocabulary undefined
- **Affected:** P-002, P-003, P-006, P-007, P-009, P-010
- **Severity:** Major
- **Problem:** `is greater than or equal to`, `is equal to`, `and`, `true`, `false` are
  used but never enumerated. No precedence, no `not`, no `or`.
- **Why it matters:** Every conditional in the corpus depends on this.
- **Possible solutions:** (a) fixed keyword table + precedence climbing; (b) symbolic
  operators (`>=`, `==`) with words as aliases; (c) defer and forbid compound conditions.
- **Recommended:** (a) with an explicit precedence table.
- **Requires user approval:** Yes.

## DI-005 — `where` clause and implicit `current_item`
- **Affected:** P-003, P-006, P-009, P-010
- **Severity:** Major
- **Problem:** `where age is greater than or equal to 18` uses a bare field name with no
  explicit element variable. The binding rule for the implicit element is undefined.
- **Why it matters:** Every filter in the corpus depends on it; nested filters are
  ambiguous without it.
- **Possible solutions:** (a) implicit `it`/`current_item` with defined scope; (b) require
  an explicit binder (`where each u satisfies u.age >= 18`); (c) forbid bare field names.
- **Recommended:** (a) for readability, with (b) as the explicit escape hatch.
- **Requires user approval:** Yes.

## DI-006 — `Sort … by … in ascending order`: statement vs expression, mutation vs rebinding
- **Affected:** P-003, P-006, P-009
- **Severity:** Major
- **Problem:** The SM's own pipeline sketch (§4.4) shows `sort` producing a *new* value;
  the sample uses `Sort adults by …` as a statement with no result binding. These are
  contradictory.
- **Why it matters:** Determines whether `adults` after the call is the same list or a new
  one; affects aliasing and the SM's data-flow edges.
- **Possible solutions:** (a) `Sort` is a statement that mutates in place; (b) `Sort` is an
  expression and the sample is rewritten; (c) both, distinguished by syntax.
- **Recommended:** (b) — expressions compose better and match §4.4; but this changes the
  sample, so it needs approval.
- **Requires user approval:** Yes.

## DI-007 — Anaphoric `the results`
- **Affected:** P-006, P-009
- **Severity:** Major
- **Problem:** `the results` refers to the previous operation's output. §4.4 forbids the SM
  from depending on "上下文记忆", yet the source language requires it.
- **Why it matters:** Either the source language allows anaphora (and the SM must model a
  "last result" slot) or it does not (and the samples are invalid).
- **Possible solutions:** (a) implicit `it`/`the results` bound to the previous operation,
  modelled as a well-known binding; (b) require explicit names everywhere; (c) allow
  anaphora only in a pipeline form (`Find … |> Sort … |> Save …`).
- **Recommended:** (c) long-term, (a) for Phase 1 compatibility with the samples.
- **Requires user approval:** Yes.

## DI-008 — No null / missing-value model
- **Affected:** P-007, P-008
- **Severity:** Blocker
- **Problem:** The materials demand distinguishing "field absent", "field null", "empty
  collection", "no query result", and "operation failed" — but define no literal, no type,
  no test, and no SM node for any of them.
- **Why it matters:** P-007 is the only sample exercising this, and it is the one most
  likely to appear in real programs.
- **Possible solutions:** (a) single `nothing` + `is nothing` test; (b) `Optional<T>` with
  explicit `Some`/`None`; (c) result type `Ok`/`Err` for operations plus `nothing` for data.
- **Recommended:** (a) for Phase 1, with (c) deferred to the error-model decision (DI-009).
- **Requires user approval:** Yes.

## DI-009 — No error model and no permission model
- **Affected:** P-006, P-008, P-009
- **Severity:** Blocker
- **Problem:** P-008 requires three distinct failure behaviours (network error, schema
  error, permission denied). The materials mention permissions and effects but define no
  error type, no propagation rule, no permission-check construct, and no SM node for any of
  them.
- **Why it matters:** Without this, every effectful program is unverifiable and the
  "Execution Environment checks authorization" promise in §2.3 is unenforceable.
- **Possible solutions:** (a) `Result<T, E>` with `try`/`on error`; (b) exceptions with
  declared effect sets; (c) capability tokens passed explicitly.
- **Recommended:** (a) — it is the only option that keeps errors visible in the SM.
- **Requires user approval:** Yes.

## DI-010 — No grouping or aggregation construct
- **Affected:** P-009
- **Severity:** Major
- **Problem:** `Group the results by customerId` and `Calculate the total amount for each
  group` have no syntax, no SM node, and no defined output shape. `total amount` (with a
  space) is not a valid identifier.
- **Why it matters:** Aggregation is the single most common data-processing operation; its
  absence means the "data processing" story of Natura is unproven.
- **Possible solutions:** (a) `Group … by …` + `Aggregate … using sum(…) as …`;
  (b) pipeline with `group_by`/`sum` stages; (c) defer aggregation out of Phase 1.
- **Recommended:** (c) for Phase 1 core; (a) as the first extension, driven by a real need.
- **Requires user approval:** Yes.

## DI-011 — Type declarations are inert and undefined
- **Affected:** P-010
- **Severity:** Major
- **Problem:** `Define a type User:` appears in a sample but in no rule. The declared type
  is never applied to a value, so it has no effect. Boolean literals, `and`, and `+` on
  Text are also undefined.
- **Why it matters:** Either types are part of Natura or they are not; a sample that
  declares an unused type teaches the wrong lesson.
- **Possible solutions:** (a) remove the type block from P-010; (b) define record types and
  require `as User` at binding sites; (c) keep types as documentation only.
- **Recommended:** (a) for Phase 1; (b) when the type system is designed.
- **Requires user approval:** Yes (it edits a sample).

## DI-012 — Function definition and call syntax collide
- **Affected:** P-005
- **Severity:** Major
- **Problem:** `Define calculateDiscount from price:` and `calculateDiscount from 200`
  share the `<name> from <x>` shape. Disambiguation requires lookahead to `Define`.
- **Why it matters:** Fragile for both humans and parsers; invites mis-parse.
- **Possible solutions:** (a) call with parentheses `calculateDiscount(200)`;
  (b) keep `from` but require `call`; (c) keep as-is and document the lookahead.
- **Recommended:** (a) — parentheses are unambiguous and universally understood.
- **Requires user approval:** Yes.

## DI-013 — `Show` rendering is unspecified
- **Affected:** P-001, P-003, P-004, P-005, P-007, P-010
- **Severity:** Major
- **Problem:** No rule for how a Number, a list, a record, or `nothing` is rendered, nor
  whether a trailing newline is emitted, nor which stream is used.
- **Why it matters:** No test can be byte-exact; every "expected output" in the materials
  is illustrative.
- **Possible solutions:** (a) specify a canonical rendering per type; (b) declare `Show`
  implementation-defined and test only on parsed values; (c) split `Show` (human) from
  `Emit` (machine).
- **Recommended:** (b) for Phase 1, (a) before any conformance suite exists.
- **Requires user approval:** Yes.

## DI-014 — CSV/data-source handling undefined
- **Affected:** P-006, P-009
- **Severity:** Major
- **Problem:** No schema declaration, no type coercion rule (`age` arrives as Text), no
  header rule, no quoting/encoding rule, no path-resolution rule.
- **Why it matters:** Every file-backed sample depends on it; silent coercion is exactly
  the "silent guessing" the design forbids.
- **Possible solutions:** (a) explicit schema in the `Read` statement; (b) schema inferred
  with a mandatory report; (c) all fields Text, explicit `as Number` conversion.
- **Recommended:** (c) — explicit, no guessing, minimal machinery.
- **Requires user approval:** Yes.

## DI-015 — Semantic Model cannot express several required meanings
- **Affected:** P-004, P-007, P-008, P-009, P-010
- **Severity:** Major
- **Problem:** The SM has no node for: mutable accumulator across iterations; optionality /
  nullability; error channel; permission check; group-by; aggregate; type declaration;
  in-place vs producing sort. §4.2 lists six element kinds and says not to add more "just
  for classification", but these are not classifications — they are missing semantics.
- **Why it matters:** The SM is the contract between Agent and future compiler. If it
  cannot express the samples, it cannot serve as that contract.
- **Possible solutions:** (a) extend the SM with the missing nodes, each justified by a
  sample; (b) restrict Phase 1 to the subset the SM can express; (c) both.
- **Recommended:** (c) — extend minimally (loop-carried binding, optional, error, group,
  aggregate) and explicitly defer the rest.
- **Requires user approval:** Yes.

## DI-016 — Agent Protocol does not prevent the failures observed here
- **Affected:** all
- **Severity:** Major
- **Problem:** AG-001…AG-007 are necessary but not sufficient. They say "report ambiguity"
  but define no *format* for the report, no *threshold* for stopping, and no *checklist*
  mapping a sample to required decisions. In this experiment the Agent still had to invent
  ~25 assumptions to make 9 of 10 samples run.
- **Why it matters:** The protocol's value is measured by whether two independent Agents
  produce the same output. Nothing in AG-001…AG-007 ensures that.
- **Possible solutions:** (a) add a mandatory "Assumptions Register" to the Agent output
  contract; (b) add a conformance checklist per language feature; (c) require a second
  Agent to review the first's assumptions.
- **Recommended:** (a) and (b); (c) is expensive and can come later.
- **Requires user approval:** Yes.

## DI-017 — Expected outputs are not oracles
- **Affected:** P-001, P-003, P-004, P-005, P-006, P-009
- **Severity:** Minor
- **Problem:** Documented expected outputs are illustrative (`324`, pretty-printed lists,
  prose for P-009). None is byte-exact or machine-checkable as written.
- **Why it matters:** "Tests pass" is currently unfalsifiable.
- **Possible solutions:** (a) annotate each expected output as `exact` or `illustrative`;
  (b) provide fixtures and byte-exact oracles; (c) property-based tests.
- **Recommended:** (a) immediately, (b) before Phase 2.
- **Requires user approval:** No (documentation-only), but the fixtures need a decision.

## DI-018 — `Show` vs return value vs exit code
- **Affected:** all
- **Severity:** Minor
- **Problem:** No rule for what a Natura program *returns* to its host. `Show` writes to
  stdout; there is no exit-code or result-value convention.
- **Why it matters:** Needed for any embedding or CI use.
- **Possible solutions:** (a) exit 0 on success, non-zero on unhandled error; (b) explicit
  `Exit <code>`; (c) defer.
- **Recommended:** (a) for Phase 1.
- **Requires user approval:** Yes.

## DI-019 — No module, import, or multi-file story
- **Affected:** none of the samples, but blocks any real program
- **Severity:** Minor (for this experiment) / Blocker (for Phase 2)
- **Problem:** Not exercised by the samples; noted for completeness.
- **Recommended:** Defer explicitly; do not let it creep into Phase 1.
- **Requires user approval:** No.

## DI-020 — Samples are not a conformance suite
- **Affected:** all
- **Severity:** Minor
- **Problem:** The ten samples were written to *explore*, not to *verify*. They contain
  deliberate gaps (P-008) and inert constructs (P-010). Treating them as a pass/fail gate
  would be a category error.
- **Recommended:** Keep them as exploratory probes; build a separate conformance suite once
  DI-001…DI-015 are resolved.
- **Requires user approval:** No.

---

## Summary

| Severity | Count | IDs |
|---|---|---|
| Blocker | 4 | DI-001, DI-002, DI-008, DI-009 |
| Major | 11 | DI-003…DI-007, DI-010…DI-016 |
| Minor | 5 | DI-017…DI-020 (and DI-019) |

**15 of 20 issues require user approval** because they change the language, the samples, or
the approved direction. None of them may be resolved by an Agent unilaterally.
