# Natura 0.5.1 — Semantic Closure Review

**Scope:** adjudication of A-1 (`Use`) and of Retry as used after an event trigger and after a `Try`'s
attempted action.
**Nature of this document:** review report only. **No** rule, grammar production, registry row, example,
reference section, or conformance test was modified. The only file created by this round is this report.
**Method:** every claim below is read from the current working tree, not from earlier agent reports. Where a
claim is an inference from stated rules it is tagged `[DERIVED]`; where it is stated text it is tagged
`[TEXT]`; where no rule exists it is tagged `[NEW]` or `UNSPECIFIED`.

---

## 1. Executive Summary

### 1.1 A-1 — `Use`

`Use ⟨expression⟩.` is currently **accepted, confined, and inert**:

- S-568 (spec:2459) introduces it as "ordinary conditional machinery" and simultaneously denies the existence
  of "a separate fallback operator".
- S-695 (spec:3064) confines it to a failure branch, at most once, forbids a binding, forbids a transition, and
  states in its own last sentence: *"No construct in 0.5 consumes a branch's fallback value, so an accepted
  `Use` clause has no observable effect."*
- S-692 (spec:3039) says a body clause "introduces no name"; S-174 (spec:302) says clauses are not statements.
- Grammar: `useClause = 'use' expr` (grammar:428), reachable only through `attemptBranch` (grammar:352).

The clause therefore has **no consumer, no type, no binding, no result, and no defined evaluation point**.
The decisive question is not "what does it bind" but "is its expression evaluated at all": S-695 does not say,
and the two readings differ observably (an expression such as `the average of []` fails with `EmptyAggregate`
if evaluated, and cannot fail if skipped). An accepted program can therefore have two behaviours. That is a
defect under AX-1/AX-2, not merely an omission.

Two internal contradictions were confirmed:

1. **S-568 denies the construct it defines.** The rule says there is no separate fallback operator *because the
   branch is already where the decision is written*, then introduces `Use` — a separate fallback form whose only
   possible function is the one the rule denies.
2. **`Use` is untyped and unnamed.** S-695 forbids a name; with no expected type, `Use 18.` falls under S-167
   (spec:262) and is `AmbiguousLiteral`; the value, if evaluated, can be observed by nothing.

**Recommendation: delete `Use` (Option A).** Cost: zero. The shipped 0.5 grammar never derived `Use`
(§2.3), so no released program can contain it. The failure branch keeps `Store`, which S-174 already registers
as the Binding category.

### 1.2 Retry

Two positions exist (S-694, spec:3056): immediately after an event trigger, "where it governs the handler"
(S-489), and immediately after the attempted action of a `Try`, "where it governs the attempt" (S-567).

What the two positions genuinely share is much less than the shared spelling suggests:

- **Shared `[TEXT]`:** the surface `Retry ⟨n⟩ times[, waiting ⟨duration⟩]`; the policy is a clause, not an
  operation (S-694); the count is fixed at entry and the loop terminates (S-489, S-567 — S-567 says only that
  *this termination rule* is the same for handlers).
- **Not shared `[TEXT]`:** everything about execution. S-489 says nothing about what is re-executed, what
  rolls back, or what happens to effects. S-567 says the attempt is retried and nothing else.

The event position is blocked by four rules that would have to be amended, not merely supplemented:

| Blocker | Rule | What it conflicts with |
|---|---|---|
| Which snapshot a retried attempt observes | S-481 (spec:2020) fires "against the post-commit snapshot" | a second attempt either re-reads (contradicts S-481) or is frozen (retry cannot observe the repaired state) |
| Whether handler names are rebound per attempt | S-485 (spec:2040) "local to one firing"; S-493 keeps one firing identity | on attempt 2 a `The x is …` inside the handler is a duplicate declaration |
| Whether handler writes roll back | S-488 (spec:2050), S-576 (spec:2490) | nothing states it; only transactions roll back |
| Ability to detect a duplicate | S-493 (spec:2071) offers "`the firing identity`" | no grammar production for `the firing identity` (grammar:504-523); an undeclared name is `UnresolvedName` |

The attempt position is blocked by only three additive items (wait model, error identity after exhaustion,
argument re-evaluation) and by **no** scope or snapshot amendment, because the governed unit is a single
`actionStmt` that introduces no names and observes no event snapshot.

**Recommendation: separate the two, complete Attempt Retry, defer Event Retry** (Option B for execution,
Option D for the event position, with a deliberately narrow shared policy for the clause itself).

One shared gap dominates both: **the wait has no defined meaning.** `waiting ⟨duration⟩` is the only
duration-waiting surface in the language (S-518 defines named timers, not a duration wait), it is spelled
`expr` in the grammar rather than `Duration`, and under a logical clock (S-511) nobody advances the clock, so
the wait either deadlocks or must itself advance the clock — which no rule says.

### 1.3 Dependency between the two issues

A dependency exists, is one-directional, and is entirely mediated by `the error of the attempt`:

- `[TEXT]` On failure the only attempt-derived value available is `the error of the attempt` (S-309,
  spec:1078). `Use`'s expression may read it.
- `[DERIVED]` Retry makes "the outcome" the final outcome, so it decides *which* error `Use` would see.
  Which error that is, is `UNSPECIFIED`.
- `[DERIVED]` The reverse direction does not exist: `Use` lives in the failure branch, and the failure branch
  is a statement *after* the `actionStmt` to which `retryClause` is attached (grammar:364). The branch is
  therefore outside the retried unit and cannot be re-entered.
- `[NEW]` Nothing says whether a `Use` expression is evaluated once, per attempt, or never.

Deleting `Use` removes half of this dependency; defining "last attempt's error" removes the other half.

### 1.4 Overall conclusion

Neither issue is closed by the current text, and neither can be closed by the text as it stands:

- A-1 is **decidable and should be closed by deletion**.
- Event Retry is **not decidable within a patch** without amending the event model; it should be withdrawn to
  `Reserved` for 0.5.1.
- Attempt Retry is **decidable** with three additive clauses and no amendment to scope, transaction, or event
  rules.
- Both are **unreleased syntax**: the shipped 0.5 grammar derives neither `Retry` nor `Use`, so every
  recommendation here has no compatibility cost against a released program.

---

## 2. Source Traceability

### 2.1 Rules read for this review

| Rule | Location | What it fixes | Used for |
|---|---|---|---|
| S-145 | spec:120 | description blocks are not scopes | clause scope |
| S-167 | spec:262 | literal typed by context; else `AmbiguousLiteral` | `Use 18.` has no context |
| S-174 | spec:302 | closed eight-category registry; clauses scoped out | A-1, R-03 |
| S-242 | spec:734 | transition is the only mutation | R-01/R-02 "no silent state change" |
| S-259, S-260 | spec:815 | transition forms and evaluation order | attempt re-execution |
| S-264 | spec:842 | failed transition leaves no trace | attempt rollback |
| S-305 | spec:1063 | results available only on success | A-1 (no result to fall back from) |
| S-309 | spec:1078 | recovery form; `the attempt`, `the result/error of the attempt` | both |
| S-310 | spec:1098 | recovery is program text; `UnhandledAttempt` | both |
| S-322, S-323 | spec:1148, 1152 | cancellation is not failure; effects never roll back | retry trigger predicate |
| S-358 | spec:1357 | `, or nothing` optional aggregate | Use alternatives |
| S-362 | spec:1384 | collection mutation atomicity | attempt rollback |
| S-400 | spec:1592 | `⟨a⟩, or ⟨b⟩` value fallback | Use alternatives |
| S-410 | spec:1645 | per-step immutable binding (iteration) | precedent for per-attempt scope |
| S-429 | spec:1740 | query must bind its result | `Store` is the binding mechanism |
| S-481 | spec:2020 | change triggers observe commits, post-commit snapshot | R-01 blocker |
| S-485, S-486 | spec:2040, 2043 | handler body is a block scope; handler effects must be declared | R-01 blocker; wait effect |
| S-488 | spec:2050 | handler failure goes to the event error channel | final failure destination |
| S-489 | spec:2054 | Retry policy (handler) | R-01 |
| S-491, S-492, S-493, S-495 | spec:2063-2079 | at-least-once delivery, ordering, duplicate suppression, sequential handlers | R-01 |
| S-509, S-511, S-512 | spec:2159-2170 | clock reads are statements; logical clock; pinned clock | wait model |
| S-517, S-518 | spec:2197, 2201 | delay, deadline, timer; timed statements are effectful | wait model |
| S-523 | spec:2225 | optional type; no implicit unwrapping | Use alternatives |
| S-539, S-540, S-542 | spec:2314-2326 | scopes; five scope kinds; `Try` is a nested control block | both |
| S-565 | spec:2448 | failure branch may narrow `the error of the attempt` | error identity |
| S-567 | spec:2456 | Retry (attempt) | R-02 |
| S-568 | spec:2459 | Fallback | A-1 |
| S-569 | spec:2463 | cancellation is not an error | retry trigger predicate |
| S-570 | spec:2466 | resource exhaustion may be retried per library docs | retry trigger predicate |
| S-571 | spec:2470 | partial results discarded | attempt rollback |
| S-576 | spec:2490 | only transactions roll back; effects never do | both |
| S-589, S-590 | spec:2562-2566 | least privilege; enforcement time | wait effect |
| S-680 | spec:2983 | four requirements for a grammar change | §7, §10 |
| S-683…S-686 | spec:3001-3012 | compatibility, reserved-head growth, deprecation | §3.4, §6 |
| S-690, S-691 | spec:3025, 3029 | no reliance on undefined behaviour; no silent semantic change | §6 |
| S-692, S-693, S-694, S-695 | spec:3039-3064 | body clauses; Expect; Retry policy; Fallback value | both |

### 2.2 Grammar productions read

| Production | Location | Note |
|---|---|---|
| `eventDecl = … trigger retryClause?` | grammar:240 | position 1 of Retry |
| clause table (`Expect`/`Retry`/`Use`) | grammar:306-314 | three clauses, not statements |
| `ifStmt` attempt-test alternative | grammar:347-351 | owner of the failure branch |
| `attemptBranch = statement* ( useClause statement* )?` | grammar:352 | at most one `Use` |
| `tryStmt = 'try' 'to' actionStmt retryClause?` | grammar:364 | position 2 of Retry; branch is outside the retried unit |
| `useClause`, `retryClause` | grammar:428-430 | `expr` for the delay, not `Duration` |
| statement notes 7, 9, 10 | grammar:460-474 | clause confinement |
| `attemptExpr`, `attemptTest` | grammar:525, 571-573 | `the attempt` |
| closed word sets | grammar:611-624 | S-156 reserved heads: no `Retry`, no `Expect`, no `Use` |
| disambiguation row `Use the clock` | grammar:656 | clause/directive collision |
| rejection `MisplacedClause` | grammar:671 | clause confinement diagnostic |

### 2.3 Negative evidence (what the repository proves)

The grammar first enters the repository at commit `cc614c7`. That version contains **no occurrence of
`retry`, `retryStmt`, `useClause`, or `'use'`** (verified with `git show cc614c7:spec/grammar/…`).
`retryStmt` is introduced by the closure pass (`7fcaae5`) and replaced by `retryClause` in `c9ef336`;
`useClause` appears only in `c9ef336`.

Consequence, used throughout §3 and §6: **no released grammar accepts `Retry` or `Use`.** Both are unreleased
syntax of the in-progress 0.5.1 revision, so withdrawing or redefining them costs no compatibility
(`S-683`, `S-684` are not engaged). `S-680` still applies: rule identifier, compatibility classification,
conformance test, revision entry.

### 2.4 Documents and examples read

| Artifact | Finding relevant to this review |
|---|---|
| `Canonical_Syntax_Reference.md` §19 | contains `Use the previous average.` inside a failure branch — the only `Use` usage in the repository. `the previous average` is **not declared anywhere**, so the line is also an unresolved reference. |
| `Canonical_Syntax_Reference.md` §17-18 | event examples use no `Retry`; §19 uses no `Retry`. |
| `examples/06_effects_errors_time.natura` | `Try to run the task …` with a failure branch and **no** `Retry`; `Use the clock the test clock.` is the S-512 directive, not a `Use` clause. |
| `examples/05_rules_events.natura`, `08_full_program.natura` | no `Retry`; `Try` with failure branches; `Return an error explaining the problem.` (independent gap U-04). |
| `examples/03_control_flow.natura` | `the retry count` is an ordinary variable incremented by `Repeat`; unrelated to `Retry`. |
| `tests/Conformance_Test_Suite.md` | **zero** tests reference S-309, S-310, S-489, S-567, S-568, S-692, S-693, S-694, S-695. Coverage table (tests:937) stops at S-691. |
| `registry/Semantic_Rules_Registry.md` | R-09 records S-692…S-695 as new; R-10 records `retryStmt` removal; no revision entry exists for a semantic change to S-489 or S-567. |
| `reports/Grammar_Closure_Report.md` §11.6, §11.10 | A-1 recorded Open; recommends "remove `Use`"; states a parser cannot implement a clause whose consumer does not exist. |
| `DESIGN_DECISION_LOG.md` D-012, D-030, D-052, D-068, D-072 | no expression statements; closed categories; clock reads are statements; only transactions roll back. |
| `OPEN_QUESTIONS_REGISTER.md` | contains **no** entry for A-1 or for retry semantics — the two are tracked only inside the closure report. |

---

## 3. Use Semantic Analysis

### 3.1 The current semantic chain, step by step

| # | Question | Answer from the current text | Tag |
|---|---|---|---|
| 1 | What does the expression represent? | An ordinary Natura `expr`, evaluated in the failure branch's lexical context; it must be effect-free (S-695). | `[TEXT]` |
| 2 | Does it reference an existing value? | Yes, it may read any name in scope, including `the error of the attempt` (S-309); it may **not** read `the result of the attempt` (S-309, S-695). | `[TEXT]` |
| 3 | Does it select a fallback value? | S-695 calls it "the fallback value of a failure branch", but nothing names, stores, or returns that value. Selection has no destination. | `[TEXT]` + gap |
| 4 | Does it create a binding? | No. Explicitly: "It is neither a binding nor a transition: it creates no name" (S-695); S-692 repeats "introduces no name". | `[TEXT]` |
| 5 | Does it affect the attempt's result? | No. "It does not make `the result of the attempt` available on failure (S-309 is unchanged)" (S-695). | `[TEXT]` |
| 6 | Scope of the clause | The failure branch that owns it — an attempt branch of `ifStmt` (S-695, grammar:352). The clause creates no scope of its own (S-692, S-145). Its expression is resolved in the enclosing control-block scope (S-539/S-540). | `[TEXT]` |
| 7 | How is it referenced later? | It cannot be. There is no `the value of the branch`, no `the fallback`, and no production that yields a branch value (grammar §5 has no block-valued conditional). | `[TEXT]` (absence) |
| 8 | Observable effect if state does not change? | **`UNSPECIFIED`** whether the expression is evaluated. If evaluated, a pure but partial expression can fail (`EmptyAggregate`, division by zero, `ResultNotAvailable`) and the resulting failure path is undefined. If not evaluated, the clause is dead text. | gap |
| 9 | Is it therefore redundant syntax? | Yes under either reading: nothing can observe it, and the branch already accepts any statement, including `Store`. | `[DERIVED]` |
| 10 | Does it duplicate existing mechanisms? | Yes, in three separate ways — see §3.2. | `[DERIVED]` |

### 3.2 Duplication against the existing mechanisms

| Existing mechanism | Rule | Relationship to `Use` |
|---|---|---|
| Binding (`Store ⟨expr⟩ as the ⟨name⟩`) | S-174 category 3, S-300, S-303, S-429 | Binds a value to a name inside any block, *including* the failure branch. It is the mechanism `Use` would need in order to be observable. `Use` adds nothing except the absence of a name. |
| Value fallback (`⟨a⟩, or ⟨b⟩`) | S-400 | A conditional expression whose condition is "`a` is present". It operates on **optionals**, and it produces a value; the failure of an attempt is not an optional (S-305, S-563), so it does not apply to attempt failure. |
| Optional aggregate (`…, or nothing`) | S-358 | The sanctioned way to obtain a no-value result from an aggregate. Unrelated to failure branches. |
| Optional type / presence handling | S-523 | `Use` does not produce an optional, does not unwrap one, and does not participate in presence handling. |
| Recovery (`Try` + failure branch) | S-309, S-310 | The branch already is "where the decision is written" — S-568's own justification. |

`Use` therefore occupies the only gap left between these mechanisms, and that gap is *not* a gap: it is the
space between "bind this value" (Store) and "do nothing" (no clause).

### 3.3 The four options

#### Option A — delete `Use`

- **Equivalent existing mechanism?** Yes, and the equivalence is total for every conceivable use of `Use`:
  - to keep a value → `Store ⟨expr⟩ as the ⟨name⟩` (the branch is an ordinary block; S-174 category 3 is legal
    there);
  - to choose between a present and absent value → `⟨a⟩, or ⟨b⟩` (S-400) or `, or nothing` (S-358);
  - to react to the error → the branch itself, plus `the error of the attempt` (S-309).
- **Must S-568 change?** Yes: its second sentence defines `Use`. It is replaced by "a fallback value is
  expressed with an ordinary `Store` binding inside the failure branch". The *argument* in S-568 survives
  unchanged and becomes stronger, because the rule's own premise ("the branch is already where the decision is
  written") is exactly what `Store` exploits.
- **Does it break examples or promises?** No released program (see §2.3). The two in-repository occurrences are
  S-309's illustration and reference §19, both of which must be edited anyway (both are also independently
  underivable: `Record the error of the attempt.` and `Return an error explaining the problem.` have no
  statement production — U-14/U-04). The replacement line is
  `Store the previous average as the average score.`, and `the previous average` must be declared in the
  surrounding task for the illustration to resolve.
- **Does it add grammatical complexity?** No, it removes `attemptBranch`'s only reason to exist, removes one
  clause from the closed set, removes one row from the disambiguation table, and removes one collision
  (`Use the clock ⟨NAME⟩.` vs `useClause`, grammar:656).
- **Residual risk:** a reader who liked the sentence loses a phrasing. That is a style cost, not a semantic one.

#### Option B — `Use` as a local value binding

A complete version must state: target, name origin, scope, lifetime, how it is referenced, and relation to
S-174 category 3. The only coherent formulation is `Use ⟨expr⟩ as the ⟨name⟩`. Then:

| Requirement | Consequence |
|---|---|
| Name origin | Must be written, because S-692 forbids an implicit name and S-154 forbids guessing |
| Scope | The failure branch (a control block, S-540) |
| Lifetime | To the end of the branch (S-544) |
| Reference | `the ⟨name⟩` (grammar:507) |
| Relation to Binding | **Identity.** `Store ⟨expr⟩ as the ⟨name⟩` is already exactly that, in exactly that scope. |

`[DERIVED]` Option B is not a new mechanism; it is `Store` under a second head word. It fails the
minimal-mechanism criterion by construction and would additionally create an AX-3 obligation (two surface
forms with the same meaning must compile to the same IR) for no benefit. It also collides with the existing
`Use the clock ⟨NAME⟩.` directive head in a way the current disambiguation row only patches.

#### Option C — `Use` as fallback-value selection

A complete version must state where the selected value is stored, how it is accessed, whether it changes the
attempt result, what happens when no fallback is supplied, and its relation to optional values. There is no
destination: Natura has **no block-valued conditional**. Conditionals are statements (`ifStmt`, S-174
category 8, D-012), and the conditional *expression* of S-399 cannot contain a block. A consumer would require:

1. a new expression form (`the value of the condition` or similar);
2. a rule that a conditional with a `Use` yields that value and one without it yields nothing;
3. typing rules for the branch value and for the no-`Use` case;
4. an evaluation-order rule for a value that is produced by a statement construct.

That is a real language feature: a minor version (`S-682`), with its own rule, its own error codes, and its
own conformance tests. It cannot be introduced inside a patch, and it would create a second way to produce a
value from a conditional, duplicating `Store`.

The option also fails the stated constraint "must not let a failed attempt become usable": any branch-value
mechanism makes the failure *produce* a value, which is precisely the boundary S-305 and S-695 were written to
protect.

#### Option D — `Use` as dedicated syntax for an existing mechanism

The only candidates are `Store` (binding) and `, or` (value fallback). Neither is *semantically* equivalent:

| Candidate | Why equivalence fails |
|---|---|
| `Store ⟨expr⟩ as the ⟨name⟩` | `Store` is a statement in S-174 category 3 and creates a name; S-692 and S-695 forbid a clause from doing either. Mapping `Use` onto `Store` is therefore a reclassification, not a rewrite: it changes the construct's category, its effect on the name space, and its diagnostics (`MisplacedClause` vs `DuplicateName`). |
| `⟨a⟩, or ⟨b⟩` (S-400) | Requires an optional left operand and produces a value; attempt failure yields no optional (S-305, S-563) and no value destination. Not equivalent — not even well-typed. |

Option D therefore reduces to Option A with extra words: the existing mechanism that subsumes `Use` is the
*statement* `Store`, which already exists everywhere the clause is legal.

### 3.4 Evaluation matrix

| Criterion | A — delete | B — local binding | C — fallback selection | D — map to existing |
|---|---|---|---|---|
| Semantic completeness | **met** (nothing left to define) | met only if identical to `Store` | not met without a new expression form | not met (mapping is a reclassification) |
| Determinism | **met** | met | met only after an evaluation-order rule | not met |
| Minimal mechanism | **met** (removes one) | not met (duplicates `Store`) | not met (adds an expression form) | not met (duplicates one of two forms) |
| Static scope | **met** (n/a) | met (branch scope) | not met (value outlives the branch?) | not met |
| Type safety | **met** (n/a) | met (same as `Store`) | needs new typing rules | not met |
| Failure semantics | **met** (S-309/S-310 untouched) | met | violates the S-305 boundary | not met |
| Compatibility | **met** (never derived in a shipped grammar) | met (additive) | not met for a patch (new feature) | met only as a rewrite of A |
| Testability | **met** (one rejection test) | met (positive + duplicate-name test) | met only after §7's new rules | met only as A |

### 3.5 Recommended option

**Option A — delete `Use`.**

Why the others are worse:

- B is `Store` with a second spelling; it satisfies every criterion only by being the mechanism it was meant
  to avoid, and it adds an AX-3 obligation and a head collision.
- C is the only option that gives the clause a *purpose*, but the purpose requires a block-valued conditional,
  which the language deliberately does not have (D-012), and it would make a failed attempt produce a value —
  the exact boundary S-305/S-695 protect. It is a minor-version feature, not a closure decision.
- D fails the required proof of complete equivalence; the closest mechanism (`Store`) differs in category,
  in name-space effect, and in diagnostics.

Why A is safe:

1. **No consumer exists and none can exist without C.**
2. **No released grammar derives it** (§2.3), so deletion is not a compatibility event.
3. **`Store` already covers the branch.**
4. **It removes four separate defects at once:** the inert clause, the S-568 self-contradiction, the
   `Use`/`clockDirective` collision, and the S-692 "introduces no name" tension.
5. **The illustration's replacement is shorter than the current line** and makes the two branches symmetric,
   which is what S-568 says the branch is for.

### 3.6 Compatibility impact of Option A

| Impact area | Assessment |
|---|---|
| Released syntax | none — `Use` was never derivable (`cc614c7`, `7fcaae5` grammars) |
| Rules to amend | S-568 (sentence replaced), S-695 (withdrawn), S-692 + S-174 (set shrinks to two), S-694 (unchanged) |
| Grammar | remove `useClause`; `attemptBranch` loses its only content and can become `statement*` |
| Reference §19, S-309 illustration | one line each; both examples already require repair for U-04/U-14 |
| Registry | R-09 must be amended; a status for "withdrawn before release" does not exist — see Q-S3 in §9 |
| Conformance | one rejection test; the four S-680 tests of the closure report lose one item |
| Reserved-head pressure | `Use` never has to enter S-156's closed list (S-685), so a future major-version change is avoided |

---

## 4. Retry Semantic Analysis

### 4.1 Event Retry — model as written

Position: immediately after the event's trigger (grammar:240). Owner: the handler (S-694). Governing rule:
S-489.

| # | Question | Answer | Tag |
|---|---|---|---|
| 1 | Retry subject | the **handler body** of one firing | `[TEXT]` S-694 "governs the handler" |
| 2 | Event, handler, or an internal operation? | the handler body as a whole, not the event and not one operation inside it | `[DERIVED]` from 1 + S-493 |
| 3 | Whole handler re-executed each time? | yes by (2); but whether the handler's local declarations are re-created per attempt is **`UNSPECIFIED`** (S-485 says "local to one firing"; S-493 keeps one firing identity across retries) | `[DERIVED]` + gap |
| 4 | Are state changes rolled back? | **`UNSPECIFIED`.** Guaranteed only that the *triggering* commit is not undone (S-481, S-488). The handler's own transitions are not covered by S-264 (per transition) or S-576 (transactions only). | gap |
| 5 | Can external effects repeat? | **`UNSPECIFIED`.** S-493 presupposes duplicates exist ("Duplicates arising from retries"), but no rule says effects repeat, and no idempotency mechanism exists. | gap |
| 6 | Is the event re-delivered? | Not as a new firing. The same firing is re-delivered: S-491 at-least-once delivery, S-493 same firing identity. | `[DERIVED]` |
| 7 | How is the count computed? | `n` fixed at entry (S-489). Whether `n` counts retries (total `n+1` attempts) or total attempts is **`UNSPECIFIED`** for this position; S-567's explicit "retries up to `n` times" is stated for the attempt, and S-567's cross-reference to S-489 is limited to the termination property. | `[TEXT]` + gap |
| 8 | After the count is exhausted? | **`UNSPECIFIED` in S-489.** `[DERIVED]` S-488 applies: the error goes to the event's error channel and remaining handlers continue unless the event declares `stop on failure`. | gap |
| 9 | Interval / backoff? | A delay may be declared and is deterministic (S-489); an exact delay "uses the logical clock". **`UNSPECIFIED`:** whether no delay means immediate retry; whether the wait precedes every attempt or only the retries; whether the delay must be `Duration` (the grammar accepts any `expr`); whether a calendar duration is allowed; whether the wait requires the `Time` effect (S-486, S-518 imply it, no rule states it); what a logical-clock wait does when nobody advances the clock (S-511). | gap |
| 10 | Does it affect other events? | **`UNSPECIFIED`.** S-495 makes handlers of one event sequential; whether a retry wait blocks that queue or runs beside it is not stated, which also decides whether the retry result is a function of the program (AX-2). | gap |

**Model summary.** The only executable content of Event Retry is "the handler is run again, up to a bounded
number of times, with a possible wait". Every property that would make that repeat safe or testable —
rebinding, rollback, effect duplication, snapshot, error destination, queue interaction — is absent.

### 4.2 Attempt Retry — model as written

Position: immediately after the attempted action of a `Try` (grammar:364). Owner: the attempt (S-694).
Governing rule: S-567.

| # | Question | Answer | Tag |
|---|---|---|---|
| 1 | Retry subject | the **attempt** | `[TEXT]` S-567, S-694 |
| 2 | Whole invocation or one action? | **One Action statement** — the `actionStmt` the clause is attached to. Not the whole `Try`, not the enclosing task. | `[TEXT]` S-694 "the attempted action of a `Try`"; `[TEXT]` grammar:364 |
| 3 | Whole attempted action re-executed? | Yes, "retries the attempt". Whether the action's argument expressions are re-evaluated per attempt is **`UNSPECIFIED`**. | `[TEXT]` + gap |
| 4 | Is argument binding recomputed? | **`UNSPECIFIED`.** S-298 is a static binding procedure; nothing states when the argument *expressions* are evaluated relative to attempts. | gap |
| 5 | Local state restored? | The action introduces no names, and S-410's per-step binding is the only precedent. Local state of a *called* task is per-invocation (S-268, S-320), so `[DERIVED]` each attempt gets a fresh callee frame. No rule states this for retry. | gap |
| 6 | External effects of earlier attempts? | **`UNSPECIFIED` for retry.** `[DERIVED]` S-323 and S-576 establish that effects never roll back and that rollback is a transaction property; no transaction surrounds an action, so effects repeat. | gap + `[DERIVED]` |
| 7 | How is the count computed? | `n` retries, therefore at most `n+1` executions; count fixed at entry; the loop terminates (S-567). `Retry 0 times` is derivable and its meaning is `UNSPECIFIED` (S-412's `Repeat 0 times` precedent suggests "one attempt"). The count is an `intLit`, whose lexical form admits a leading `-`, and **no rule states that a count must be non-negative** — compare S-412, which states `NegativeRepeat` explicitly. Whether the `-` lexes as part of the literal in clause position depends on lexical note 4 (grammar:88-89), which is phrased for operand positions; either way the range check is missing. | `[TEXT]` + gap |
| 8 | After exhaustion? | `[DERIVED]` the attempt fails; S-310 requires a failure branch; the branch then runs. **`UNSPECIFIED`:** which error it observes. | gap |
| 9 | Relation to S-310's failure branch? | `[DERIVED]` The branch is a **later statement** in `tryStmt`, outside the `actionStmt` that the clause governs (grammar:364). It therefore runs once, after the retried unit finishes — but no rule says so, and "once versus per attempt" is not stated anywhere. | `[DERIVED]` + gap |
| 10 | Does retry mask the original error? | **`UNSPECIFIED`.** `the error of the attempt` (S-309) after exhaustion is either the first, the last, or an aggregate; no aggregate error type exists (S-561). S-565 narrowing therefore selects a branch based on an undefined choice. | gap |

**Model summary.** Attempt Retry has a well-defined *unit* (a single Action) and a well-defined *count*. It
lacks a wait model, an error-identity rule, and a sentence that puts the failure branch after the retried unit.
All three are additive; none requires amending scope, snapshot, transaction, or event rules.

**Additional structural fact.** `[TEXT]` `tryStmt` takes `actionStmt`, and a transaction is a `controlStmt`
(S-174 category 8), not an `actionStmt`. `Try to begin a transaction` is therefore underivable, and a retried
unit cannot be made transactional. Retry can never be combined with rollback in 0.5.1.

### 4.3 Comparison table

| Dimension | Event Retry | Attempt Retry |
|---|---|---|
| **Retry subject** | the handler body (S-694) | the attempted `actionStmt` (S-694, grammar:364) |
| **Execution boundary** | whole handler, one firing identity (S-493) | one action statement inside `Try`; branch and surrounding statements excluded (grammar:364) `[DERIVED]` |
| **Count computation** | `n` fixed at entry (S-489); retries vs attempts `UNSPECIFIED` | `n` retries ⇒ ≤ `n+1` executions; fixed at entry (S-567) |
| **State rollback** | `UNSPECIFIED` (only the triggering commit is guaranteed not to roll back, S-481/S-488) | `UNSPECIFIED` for retry; single-transition and single-mutation atomicity apply per attempt (S-264, S-362); no transaction ⇒ no rollback (S-576) `[DERIVED]` |
| **External side effects** | `UNSPECIFIED`; duplicates anticipated by S-493; no idempotency mechanism | `UNSPECIFIED` for retry; never rolled back (S-323, S-576) ⇒ repeat on each attempt `[DERIVED]` |
| **Argument/payload handling** | payload fixed per firing `[DERIVED]`; whether handler names are rebound `UNSPECIFIED` | argument re-evaluation per attempt `UNSPECIFIED`; callee frame fresh per invocation (S-268, S-320) `[DERIVED]` |
| **Termination condition** | success of the handler; count fixed at entry (S-489) | success of the action; count fixed at entry (S-567) |
| **Failure result** | `UNSPECIFIED` in S-489; S-488's error channel `[DERIVED]` | `UNSPECIFIED` error identity; failure branch required by S-310 `[DERIVED]` |
| **Scope** | handler is a block scope / firing step (S-485, S-540); whether an attempt is a new step `UNSPECIFIED` | `Try` is a control block (S-542); the action creates no names, so no scope question arises |
| **Retry trigger predicate** | `UNSPECIFIED` (any error? which classes? S-570 only hints) | `UNSPECIFIED` (any error? cancellation excluded by S-322/S-569) `[DERIVED]` |
| **Wait** | `UNSPECIFIED`: effect, blocking, clock behaviour | `UNSPECIFIED`: same three |

`UNSPECIFIED` appears in **8 of 10** event dimensions and **6 of 10** attempt dimensions.

### 4.4 Undefined behaviour register (consolidated)

| ID | Undefined item | Affects | Consequence if left open |
|---|---|---|---|
| U-R1 | Is `n` the number of retries or the number of attempts? | event | an implementation may run one attempt fewer or more |
| U-R2 | Is the failure branch executed once or once per attempt? | attempt | two different program meanings; per-attempt execution would make retry useless |
| U-R3 | Which error does `the error of the attempt` denote after exhaustion? | attempt (and therefore `Use`) | S-565 narrowing selects an undefined branch |
| U-R4 | Are the action's argument expressions re-evaluated per attempt? | attempt | observable difference for pure-but-changing arguments |
| U-R5 | Are state changes from a previous attempt undone? | both | double application of transitions |
| U-R6 | Are external effects from a previous attempt repeated? | both | duplicate notifications, files, messages |
| U-R7 | Is the wait effectful (`Time`)? | both | S-486/S-589 enforcement cannot be decided |
| U-R8 | What does the wait do under a logical clock? | both | deadlock, or an implicit clock advance contradicting S-511 |
| U-R9 | Must the wait be a `Duration`, and may it be a calendar duration? | both | `waiting "soon"` is syntactically accepted |
| U-R10 | Is a negative count rejected? | both | `intLit` admits a leading `-` and no range rule exists (S-412's `NegativeRepeat` has no retry counterpart) |
| U-R11 | Does a retry occur on `Cancelled`? | both | cancellation semantics (S-322) silently reinterpreted |
| U-R12 | Does a retry wait block the event queue? | event | non-determinism under AX-2 |
| U-R13 | Which snapshot does attempt *k* observe? | event | contradicts S-481 or defeats repair |
| U-R14 | Are handler declarations re-created per attempt? | event | `DuplicateName` on attempt 2 |
| U-R15 | Is `UnboundedRetry` reachable? | both | `retryClause` requires `intLit`; the diagnostic is dead |

### 4.5 The four options

#### Option A — unified retry semantics

Feasibility without changing existing rules: **no.** Unification would require one rule to state, for both
positions, the governed unit, the count, the branch/error destination, rollback, effect duplication, and the
wait. Existing rules supply only the count and the termination property. Moreover the two units are not
interchangeable: the handler unit is a multi-statement block with effects and an event snapshot; the attempt
unit is a single statement with no scope and no snapshot. A single model either

- imposes handler-block semantics (rollback, snapshot, firing identity) on a single Action — importing
  questions the Action cannot have; or
- imposes statement semantics on a handler — leaving the handler's rollback, effect, and snapshot questions
  unanswered, which is the current state with a shared name.

Unification is *possible* as a design, but only as new normative content (§4.6, R-03), and it must not be
confused with "the same policy clause": the clause is already shared by S-694 and the grammar.

#### Option B — two independent retry mechanisms

This is the honest description of the text today. Cost: two complete models, two failure destinations, two
test families, and a standing risk that a reader assumes the shared spelling implies shared behaviour. It is
acceptable **only** if the two models are stateable at comparable cost — and they are not (§4.1 vs §4.2:
four rule amendments versus three additive clauses).

#### Option C — keep only one

Which one to remove?

- Removing **Event Retry** loses: a declared bounded policy for flaky handlers. No example uses it; no rule
  defines its execution; the only 0.5 promise is S-489's declaration form. Loss is nominal.
- Removing **Attempt Retry** loses: bounded repetition of a single action inside `Try`, which is the one place
  the language already has a complete failure model (S-309/S-310). Loss is real and the replacement (a
  `Repeat` loop with a nested `Try`) is neither shorter nor equivalent: `Repeat` counts iterations, not
  failures, and the loop would need an explicit success flag and `Stop`.

Compatibility: neither removal is a compatibility event against a released grammar (§2.3), but both are
semantic changes to normative 0.5 rules and therefore need a revision entry and release notes (S-691).

#### Option D — defer one

Deferring means the deferred form must not be *accepted* (S-690: a program must not depend on behaviour the
specification leaves undefined; S-632's `Reserved` model). Accepting a clause whose execution model is
undefined is precisely what A-1 condemns. So deferral is implemented as: remove the clause from the grammar
position, mark the capability `Reserved`, add a rejection test, and record the question.

Deferring Event Retry is justified because completing it requires amending S-481 (snapshot), S-485
(per-firing names), and S-493 (firing identity is not expressible), plus the shared wait — four changes to the
event model for a patch release.

### 4.6 Recommended option

**Separate the mechanisms; complete Attempt Retry; defer Event Retry; share only the clause-level policy.**

Concretely (R-01/R-02/R-03 in §6):

- **R-01 Event Retry → `Reserved` for 0.5.1.** Remove `retryClause?` from `eventDecl` (grammar:240), amend
  S-489 by revision entry, remove the event position from S-694. Justification: the four amendments above are
  a feature, not a defect fix.
- **R-02 Attempt Retry → keep and complete.** Three additive clauses:
  1. the governed unit is the attached `actionStmt`; it is executed again per attempt, with its arguments
     re-evaluated; the failure branch runs once, after the last attempt, and `the attempt` denotes the final
     outcome; `the error of the attempt` is the error of the last attempt;
  2. a failed attempt's state changes are discarded only as far as S-264/S-362/S-571 already discard them;
     retry never implies transactional rollback, and external effects are never undone (by reference to
     S-323/S-576);
  3. cancellation is not retried (S-322/S-569); a negative count is `NegativeRetry`; `Retry 0 times` runs the
     action once.
- **R-03 Shared policy.** One rule covers the clause itself, for every legal position: `n` counts retries;
  the count is fixed at entry; the clause never converts a failure into a success; the wait occurs only
  between attempts; the wait must be an exact `Duration` (a calendar duration is rejected, consistent with
  S-184/S-505); the wait is effectful (`Time`) and cancellation-aware (S-518, S-321); under a logical clock the
  wait advances that clock by the given duration (the only reading that is both deterministic and testable,
  and it needs one clarifying sentence in S-511); a wait is never implied when the clause omits it.

Why unification (A) is worse: it answers the attempt's questions by importing handler questions that the
attempt cannot have, and it still leaves S-481/S-485/S-493 untouched — so it would *look* closed while
remaining undefined. Why two fully independent models (B) is worse: it pays for a complete handler model that
no example or test exercises, inside a patch release. Why C (keep one) is worse than D: C discards a
capability that is cheap to complete (attempt) or silently keeps an expensive one (event); D keeps the cheap
one and parks the expensive one without deleting its 0.5 rule.

### 4.7 Classification of the conclusions

| Conclusion | Status |
|---|---|
| The two retry positions share the surface, the policy-clause classification, and the fixed-at-entry termination rule | **supported by existing text** (S-489, S-567, S-694) |
| The two positions do **not** share an execution model, and the attempt model is far closer to complete | **derived** (§4.1-4.2 question tables) |
| The failure branch is outside the retried unit, therefore runs once | **derived** (grammar:364) |
| Event Retry cannot be completed without amending S-481, S-485, S-493 | **derived** (rule text conflicts) |
| `the error of the attempt` after exhaustion should be the last attempt's error | **requires new specification text** |
| The wait advances a logical clock | **requires new specification text** (and a one-sentence clarification of S-511) |
| `Retry n` counts retries, not attempts, in both positions | **requires new specification text** for the event position; **already stated** for the attempt |

---

## 5. Cross-Mechanism Analysis

| # | Question | Finding | Tag |
|---|---|---|---|
| 1 | Does `Use` depend on Retry's final result? | Yes, indirectly and only through `the error of the attempt`: it is the one attempt-derived value readable on failure (S-309), and retry decides which error that is (undefined). | `[TEXT]` + gap |
| 2 | Does Retry re-enter the failure branch where `Use` lives? | No for Attempt Retry: the branch is a later statement in `tryStmt`, and `retryClause` is attached to the `actionStmt` (grammar:364), so the branch is outside the governed unit. For Event Retry the question cannot arise, because S-695 confines `Use` to attempt branches. | `[DERIVED]` |
| 3 | Are `Use`'s local values preserved across retries? | Vacuous today: `Use` creates none (S-695). Under Option B (binding) it would become a live question — does the value survive into the fallback branch and across attempts? That would be a new scope/lifetime rule, and it is one more reason not to adopt B. | `[TEXT]` + implication |
| 4 | Does Retry change `Use`'s scope? | No. Retry governs the action; the clause creates no scope (S-692) and its branch keeps the control-block scope (S-540). | `[TEXT]` |
| 5 | Do both affect the Attempt Result? | Retry does: it determines which attempt's outcome *is* "the attempt". `Use` explicitly does not (S-695, S-309). There is no conflict, but there is a one-way dependency: the value `Use` would read is the value Retry leaves undefined. | `[TEXT]` + `[DERIVED]` |
| 6 | Do they change atomicity or rollback guarantees? | Neither weakens S-264 (single transition) or S-576 (transactions). But repeated execution of a non-atomic unit (a task invocation) can apply state changes `n+1` times, and no rule says otherwise; `Retry` therefore relies on the *absence* of a rollback promise outside transactions. That absence should be stated, not assumed. | `[DERIVED]` |

**Dependency verdict.** The two issues are dependent, but the dependency is removable rather than mutual:

- deleting `Use` removes the only consumer of the undefined error identity;
- fixing the error identity removes the remaining ambiguity for any future consumer;
- neither issue requires the other to be resolved first. Either order is sound.

**Recorded as undefined, not decided here:** whether a retried action observes intermediate state written by
its own failed attempt; whether a handler's local declarations survive an attempt; whether a retry wait
interleaves with event delivery.

---

## 6. Recommended Decisions

| ID | Issue | Recommended Decision | Reason | Impact |
|---|---|---|---|---|
| **A-1** | `Use` semantics | **Delete `Use`.** Withdraw S-695; amend S-568 to state that a fallback value is an ordinary `Store` binding in the failure branch; shrink S-692's closed set to `Expect` and `Retry`; remove `useClause` and `attemptBranch`'s optional element from the grammar. | No consumer exists or can exist without a block-valued conditional (D-012); S-695 itself declares the clause observationally inert; S-568 denies the construct it defines; `Store` (S-174 cat. 3) already operates in that branch; never derivable in a shipped grammar, so the cost is zero. | Removes one clause, one grammar production, one disambiguation row, one head collision. Two example lines change. One rejection test required (S-680). |
| **R-01** | Event Retry | **Defer to `Reserved`** in 0.5.1. Remove `retryClause?` from `eventDecl`; amend S-489 by revision entry; remove the event position from S-694; add a register entry describing the missing handler re-execution model. | Completion requires amending S-481 (snapshot), S-485 (per-firing names), S-493 (firing identity not expressible) plus the shared wait — four event-model changes. No example or test exercises it. S-690 forbids accepting a construct whose behaviour is undefined. | 0.5.1 loses handler retry; no released program is affected. `UnboundedRetry` stays with the remaining position. |
| **R-02** | Attempt Retry | **Keep and complete.** State: governed unit = the attached `actionStmt`, re-executed per attempt with arguments re-evaluated; the failure branch runs once after the last attempt; `the attempt` is the final outcome; `the error of the attempt` is the last attempt's error; no transactional rollback implied; effects never undone; cancellation not retried; negative count rejected; `Retry 0 times` = one attempt. | This is the one position with a complete surrounding failure model (S-309/S-310) and a single-statement unit that introduces no names and observes no event snapshot. All requirements are additive. | Three new/extended rules plus one clarification sentence in S-511; revised S-567; conformance family of ~8 tests. |
| **R-03** | Shared retry semantics | **Share the policy clause, not the execution.** One rule for all legal positions: `n` counts retries; fixed at entry; never converts failure into success; wait only between attempts; wait must be an exact `Duration`; wait is effectful (`Time`) and cancellation-aware; under a logical clock the wait advances that clock; no implicit wait when omitted. | These are the only properties that are genuinely common and can be stated without importing a handler model into a statement. | S-694 keeps one clause with two policy statements, one position; S-489 rewritten as deferred; `Retry`'s type and effect surface becomes testable. |
| R-04 (derived) | `NegativeRetry`, unreachable `UnboundedRetry` | Introduce `NegativeRetry` for a negative count; either give `UnboundedRetry` a surface form or mark the diagnostic unreachable. | The count is an `intLit`, whose lexical form admits a leading `-`, and no rule states a non-negative range (S-412 does for `Repeat`); and `retryClause` requires `intLit`, so no unbounded form exists, making S-489's diagnostic unreachable. | Two small rule statements; one rejection test. |
| R-05 (derived) | `the firing identity` | Record as a separate specification gap: S-493 promises a value the grammar cannot express. | `primary` has no production for it; `the firing identity` parses as a definite reference and is `UnresolvedName`. This is additional evidence that the event retry model was never completed, but it is not caused by retry. | Register entry; no change to this round's recommendations. |
| R-06 (derived) | Clause heads vs closed word sets | Decide whether `Expect`/`Retry` are contextual clause heads or reserved heads. | S-156's reserved-head list is closed and excludes both; S-157's contextual list is also closed and excludes them; S-685 makes reserved-head growth a major change. One of the two lists must change, or a third category must be stated. | One sentence in S-156 or S-157; compatibility classification required. Not a retry-semantics change. |

---

## 7. Required Specification Changes

**Nothing in this section was applied.** It is the change plan that follows from §3 and §6.

### 7.1 If A-1 (delete `Use`) is adopted

| Artifact | Change |
|---|---|
| S-568 | Replace the `Use ⟨expression⟩.` sentence with: a fallback value is expressed by an ordinary `Store ⟨expression⟩ as the ⟨name⟩` inside the failure branch. Keep the "no separate fallback operator" argument. |
| S-695 | Withdraw. The number is not reused; the registry needs a status for "withdrawn before release" (Q-S3). |
| S-692 | Closed set becomes `Expect`, `Retry`. Remove `Use` from the definition and from S-174's scoping sentence (spec:316-318). |
| S-174 | Remove the `Use (S-695)` mention in the scoping sentence. |
| Grammar | Delete `useClause` (grammar:428). `attemptBranch` has no remaining content: either delete it and use `statement*` in `ifStmt` (grammar:347-351), or keep it as a named production equal to `statement*`. Delete the `Use` row from the clause table (grammar:314), statement note 10 (grammar:469), the `useClause` reference in the `conditionExpr` comment (grammar:570), expression note 8's `useClause` mention (grammar:599), and the `Use the clock` disambiguation row (grammar:656). |
| S-309 illustration | Replace `Use the previous average.` with `Store the previous average as the average score.`, and declare `the previous average` in the surrounding task so the line resolves. (S-309's illustration also needs the U-14/U-04 repair; that is out of scope here.) |
| Reference §19 | Same replacement. |
| Registry | Amend R-09; add a revision entry for the withdrawal. |
| Tests | One rejection test: `Use …` inside a failure branch → the diagnostic for an unknown head (`UnclassifiableStatement`) — or, if `Use` is to be recognized and rejected explicitly, a dedicated code (requires a rule, therefore not recommended). |
| Closure report | Close A-1 with this decision; drop the `Use` item from the four S-680 tests and keep three. |

### 7.2 If R-01 (defer Event Retry) is adopted

| Artifact | Change |
|---|---|
| S-489 | Rewrite as a `Reserved` statement: handler retry is out of scope for 0.5.1 pending a defined handler re-execution model; keep the count/termination sentence only insofar as it is quoted by S-567. Add a revision entry. |
| S-694 | Legal positions drop to one (immediately after the attempted action of a `Try`); remove the event-trigger sentence. |
| Grammar | `eventDecl` (grammar:240) drops `retryClause?`. Statement note 9 (grammar:465) updated. |
| Open Questions Register | New `RESERVED` entry: handler retry execution model (snapshot, rebinding, rollback, effect duplication, queue interaction). |
| Tests | Rejection test: `Retry` immediately after a trigger → `MisplacedClause` (or the reserved-form diagnostic, if one is introduced). |
| Closure report | Record that the handler position was withdrawn and why; keep the "Retry is legal only after a `Try`" verification check with inverted expectation. |

### 7.3 If R-02 / R-03 (complete Attempt Retry, shared policy) are adopted

| Artifact | Change |
|---|---|
| S-567 | Extend: governed unit; `n` = retries; ≤ `n+1` executions; re-execution includes argument evaluation; branch runs once after the last attempt; `the error of the attempt` = last attempt's error; no rollback beyond S-264/S-362/S-571; effects never undone; cancellation not retried; negative count is `NegativeRetry`; `Retry 0 times` = one attempt. |
| New rule (identifier to be assigned) | The shared policy clause: wait only between attempts; exact `Duration`; effectful `Time`; cancellation-aware; logical-clock behaviour; no implicit wait. |
| S-511 | One clarifying sentence: a declared wait under a logical clock advances that clock by the wait duration. |
| S-511 / S-518 reference | State that the wait is a timed operation and therefore requires `Time`, consistent with S-518. |
| S-694 | Point at the new rule for the policy, and keep the clause-not-operation classification. |
| Grammar | Restrict the delay to a duration expression (for example a `durationExpr` restricted to quantities of the time dimension, or keep `expr` and make the type rule explicit in S-567 — the second is smaller but leaves the error at type-checking rather than parse time). |
| Registry | Revision entries for S-567, S-694, S-511; new rule row. |
| Tests | See §8. |

### 7.4 Process items that block any of the above

1. **Registry status for a withdrawn, never-released rule.** The vocabulary has `Deprecated` ("still
   functional, removed in a major version") and `Reserved`. Neither describes "withdrawn before release".
   Using `Deprecated` would imply S-686's one-minor-version retention, which is wrong for a rule that never
   shipped. **Needs a decision (Q-S3).**
2. **`S-680` requires a conformance test for every grammar change.** The suite currently has **no** test for
   S-309/S-310 either, so a retry test would be the first test of the `Try` construct at all. Adding only
   retry tests would leave the surrounding failure model untested; this report recommends both, but the
   ordering is a project decision.
3. **Two example files and the reference already require repair** for U-04/U-14. Editing them for `Use` alone
   would touch the same lines twice; the two repairs should be scheduled together.

---

## 8. Conformance Test Implications

Proposals only; no test file was modified. Each test follows the suite's existing format
(`### T-nnn — title · rules · kind`) and references rule identifiers as S-676 requires.

### 8.1 For A-1 (deletion)

| ID | Kind | Input | Expected |
|---|---|---|---|
| T-A1-1 | invalid | `Use 1.` at top level | `reject : UnclassifiableStatement` (no `Use` head) |
| T-A1-2 | invalid | `Use the previous average.` inside `If the attempt fails` | `reject : UnclassifiableStatement` |
| T-A1-3 | valid (equivalence) | failure branch with `Store the previous average as the average score.` | `accept`; the binding is visible after `The condition ends.`? **No** — control-block scope (S-544); the test must read the name inside the branch, or the example must hoist the declaration. |
| T-A1-4 | valid | `Use the clock the test clock.` inside a task | `accept` as `clockDirective` (S-512); proves the directive was never the clause |
| T-A1-5 | invalid | `Use the clock the test clock.` inside a failure branch | `accept` as the directive — the disambiguation row is removed with the clause and must be verified not to break the directive |
| T-A1-6 | scope | read the branch-bound name after the branch ends | `reject : UnresolvedReference` (S-544) — pins the scope the deleted clause would have had |

### 8.2 For R-01 (Event Retry withdrawn)

| ID | Kind | Input | Expected |
|---|---|---|---|
| T-R1-1 | invalid | event whose trigger line is followed by `Retry 3 times.` | `reject : MisplacedClause` |
| T-R1-2 | invalid | `Retry 3 times.` as a standalone line | `reject : UnclassifiableStatement` or `MisplacedClause` (decision needed, §9 Q-S1) |
| T-R1-3 | valid (regression) | event with a trigger and a normal handler | `accept` — the production removal must not disturb `eventDecl` |
| T-R1-4 | registration | the reserved entry exists and the diagnostic names the deferred capability | metadata assertion |

### 8.3 For R-02 / R-03 (Attempt Retry completed)

| ID | Kind | Input sketch | Expected |
|---|---|---|---|
| T-R2-1 | runtime (positive) | action fails once, succeeds on attempt 2 | `accept`; `Store the result of the attempt as …` binds the second result |
| T-R2-2 | runtime (exhaustion) | action always fails, `Retry 2 times` | `accept`; the failure branch runs **once**; `the error of the attempt` is the third attempt's error |
| T-R2-3 | boundary | `Retry 0 times` with a failing action | the action runs once; the branch runs once |
| T-R2-4 | invalid | `Retry -1 times` | `reject : NegativeRetry` |
| T-R2-5 | type | `Retry 3 times, waiting "soon".` | `reject : TypeMismatch` (delay is not a `Duration`) |
| T-R2-6 | type | `Retry 3 times, waiting 1 month.` | `reject` — calendar duration not permitted for a wait (decision needed, §9 Q-S4) |
| T-R2-7 | effect | task with no `Time` effect whose `Try` waits | `reject : UndeclaredEffect` |
| T-R2-8 | runtime (cancellation) | attempt cancelled, `Retry 3 times` | not retried; `If the attempt was cancelled` branch runs (S-322/S-569) |
| T-R2-9 | runtime (no rollback) | attempted task performs a transition, then fails; retried | the transition is applied on every attempt; document the count as the expected result |
| T-R2-10 | determinism | retry with a logical clock and a wait | identical output on every run; the logical clock advanced by exactly `attempts × delay` |
| T-R2-11 | invalid | `Try to begin a transaction` | `reject : UnclassifiableStatement` — records that a retried unit cannot be transactional |
| T-R2-12 | scope | handler-local declaration does not exist for attempt 2 | only meaningful once R-01 is revisited; keep as a deferred test |

### 8.4 Coverage-table implications

The suite's coverage table (tests:937) stops at S-691. Adopting any change here requires the table to gain a
row for the amended range, and the following rules become **newly testable and currently untested**:
S-309, S-310, S-489, S-567, S-568, S-692, S-694, S-695. Per S-676 these are release blockers today,
independently of this review.

---

## 9. Open Questions

| ID | Question | Why it cannot be decided from the current text | Who decides |
|---|---|---|---|
| Q-S1 | Should a `Retry` outside a legal position be `MisplacedClause` (a clause that is misplaced) or `UnclassifiableStatement` (a head that no longer exists)? | S-692 defines `MisplacedClause` for a clause outside its owner; if `Retry` no longer has an event owner, "misplaced" is a category error. Both readings are defensible. | Design agent may adopt `MisplacedClause` as default: it preserves the clause classification of S-694 and produces the more precise diagnostic. |
| Q-S2 | After retries exhaust, is `the error of the attempt` the first, the last, or an aggregate of the attempt errors? | No rule; S-561 defines no aggregate error type; S-565 narrowing depends on the answer. | **User** — it changes which recovery branch runs. Recommended default: last error. |
| Q-S3 | Which registry status applies to a rule withdrawn before it ever shipped? | The vocabulary has only `Deprecated` (one minor version of retention, S-686) and `Reserved`. | **User** — this is a process decision, not a language decision. |
| Q-S4 | May a wait be a calendar duration (`1 month`)? | S-489/S-567 say `⟨duration⟩`; S-184 separates exact and calendar durations; S-505 allows calendar arithmetic only against a reference instant. | Design agent may adopt "exact only", consistent with S-505. |
| Q-S5 | Does the retry wait advance a logical clock, suspend, or fail? | S-511 says a logical clock advances only when the program advances it; S-489 says an exact delay uses the logical clock. Under a strict reading, a wait can never complete in a test. | **User** (observable semantics). Recommended default: the wait advances the logical clock. |
| Q-S6 | Is a handler body a "computation" for S-571, so that a failed handler attempt's partial state changes are discarded? | S-571 speaks of "a computation"; S-485 calls the handler a block scope; S-576 reserves rollback to transactions. | **User**, if Event Retry is ever revisited. |
| Q-S7 | Is `UnboundedRetry` dead, or is there an intended unbounded surface form? | `retryClause` requires `intLit`, so no unbounded form derives. | Design agent may record it as unreachable and keep the code for a future form. |
| Q-S8 | Do `Expect` and `Retry` belong to S-156's reserved heads or to S-157's contextual words? | Both lists are declared exhaustive and both exclude them; S-685 makes reserved-head growth a major change. | **User** (compatibility classification). |
| Q-S9 | Does `Store ⟨expr⟩ as the ⟨name⟩` re-bind an existing name or re-declare it? | No rule states it; it decides whether any repeated block (including a retried unit) may bind the same name twice. | **User** — it is a pre-existing gap that retry makes visible. |
| Q-S10 | Should `the firing identity` become an expression, or should S-493 stop promising it? | S-493 promises the value; the grammar has no production; no rule declares the implicit name. | **User**, tied to the handler-retry model. |

---

## 10. Final Recommendation

1. **Should `Use` be kept, redefined, or deleted?**
   **Deleted.** It has no consumer, no type, no name, and no defined evaluation point; S-695 says so itself.
   Redefining it as a binding duplicates `Store`; redefining it as a fallback value requires a block-valued
   conditional, which the language deliberately lacks and which would breach the S-305 boundary. Deletion has
   zero compatibility cost because no shipped grammar derives it.

2. **Should Event Retry and Attempt Retry be unified or separated?**
   **Separated.** They share only the clause surface and the fixed-at-entry termination property; their
   execution models differ in unit, scope, failure destination, and in every rollback/effect dimension.
   Unification would answer the attempt's questions with handler questions the attempt cannot have, while
   leaving S-481/S-485/S-493 untouched.
   Concretely: **complete Attempt Retry; defer Event Retry to `Reserved`; share one policy clause** (count,
   wait, termination, effect, cancellation) and no execution model.

3. **Which questions need user confirmation?**
   - **Q-S2** — which attempt error is reported after exhaustion (it decides which recovery branch runs).
   - **Q-S3** — the registry status for a rule withdrawn before release (process, not semantics).
   - **Q-S5** — whether a retry wait advances a logical clock (observable, and it decides testability).
   - **Q-S8** — whether clause heads join S-156 or S-157 (compatibility classification).
   - **Q-S9** — whether `Store … as …` may re-bind, because it gates every repeated block, not only retry.
   - **R-01 as a whole** — withdrawing a declared 0.5 capability is a product decision even when no program
     can use it.

4. **Which questions may the design agent adopt by default?**
   - `Use` is deleted, not deprecated (never released, so S-686's retention period does not apply).
   - `n` counts retries in both positions; total attempts ≤ `n+1`; `Retry 0 times` = one attempt; a negative
     count is `NegativeRetry`.
   - The failure branch runs once, after the last attempt; `the attempt` denotes the final outcome.
   - The reported error is the **last** attempt's error (Q-S2's recommended default; the alternative is
     equally arguable but the last error is the only one consistent with "the attempt" as a final outcome).
   - The wait is exact-`Duration`-only, effectful (`Time`), cancellation-aware, and never implicit.
   - Cancellation is never retried (S-322, S-569).
   - A misplaced `Retry` is `MisplacedClause` (Q-S1).
   - `the firing identity` is recorded as a specification gap, not implemented in this round.

5. **Is the project ready for Acceptance Completion?**
   **No.** Four independent blockers remain, and this round resolves none of them by itself:
   1. **A-1 is still Open** until the deletion is applied to S-568/S-692/S-695, the grammar, the two example
      lines, and a rejection test.
   2. **The four (now three) S-680 tests do not exist.** The suite's coverage table stops at S-691, so the
      0.5.1 revision cannot ship under S-680 regardless of this report.
   3. **The `Try` / failure-branch area has no conformance test at all** (S-309, S-310, S-565…S-571 are
      untested), which means a retry test would be the first test of its own foundation.
   4. **Event Retry has no model and cannot get one inside a patch** without amending the event snapshot,
      handler-scope, and firing-identity rules.

   This report is therefore an input to adjudication, not a completion. No file other than
   `spec/reports/Semantic_Closure_Review.md` was created or modified.
