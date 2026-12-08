# Decision Requests — Natura 1.0 Core Definition v0.1

**Status:** PROPOSAL. Only genuinely consequential decisions that require user approval are
listed here. Each request states the architectural question, why it is consequential, the
recommended choice, and the alternatives with trade-offs.

**Nothing here is approved.** These are questions for the user, not decisions made by an
Agent. The Agent's recommendations are marked `RECOMMENDED` and are not binding.

---

## DR-1 — Scope of the minimal core

**Question:** Which constructs belong in the initial normative core?

**Why consequential:** Determines what "Natura 1.0" means. Adding too much makes the core
unverifiable; adding too little makes it useless.

**Recommended:** The core is exactly the constructs needed by P-001…P-007:
`Let`/`Set`, arithmetic, comparison, boolean, `If`/`Otherwise`, `For each`, `Define`/`Return`,
list/record literals, field access, `where`, `Sort`, `count of`, `Show`, `Read`/`Save` (CSV),
`nothing`/`is nothing`, `try`/`Result`, `Require permission`.

**Alternatives:**
- (a) **Narrower** — drop `Read`/`Save`/`Require permission` (no I/O in core). Trade-off:
  P-006 becomes non-core; the core is pure computation.
- (b) **Wider** — include grouping/aggregation and types. Trade-off: DI-010/DI-011 are
  unresolved; the core becomes unverifiable.

**Recommendation:** The recommended scope. It is the smallest set that makes all six
executed samples (P-001…P-007) valid without inventing semantics.

---

## DR-2 — `Let` vs `Set` semantics (DI-002)

**Question:** Is `Let` immutable or mutable? Does `Set` rebind or is it sugar?

**Why consequential:** Every accumulator, counter, and state machine depends on it. It is
the single most-used decision in the corpus.

**Recommended:** `Let` creates a mutable binding; `Set` reassigns an existing one. `Set` on
an unbound name and `Let` on a duplicate name in the same scope are compile-time errors.

**Alternatives:**
- (a) **Immutable by default** — `Let` is immutable; `Set` only on `Let mutable` bindings.
  Trade-off: more principled, but P-004's `Let total be 0` + `Set total to ...` becomes an
  error and must be rewritten.
- (b) **All mutable** — `Let` and `Set` are both just assignment. Trade-off: loses the
  distinction entirely; no immutability guarantee.

**Recommendation:** The recommended option. It is the smallest change that makes P-004
valid and matches the surface reading of the two keywords.

---

## DR-3 — Null model (DI-008)

**Question:** How are `nothing`, absent fields, empty collections, missing results, and
errors distinguished?

**Why consequential:** The design explicitly demands this distinction ("必须区分：字段无值、
对象不存在、查询无结果、操作执行失败"). Collapsing them is the classic null bug.

**Recommended:** Single `nothing` literal + `is nothing` test. Absent field access is an
error, not `nothing`. Empty collection is a `List` with `count 0`. Missing search result is
`ok(empty_list)` or `error(not_found)` (OPEN — depends on the operation).

**Alternatives:**
- (a) **`Optional<T>`** — `Some`/`None` with explicit unwrapping. Trade-off: more verbose,
  but type-safe.
- (b) **Single null** — `nothing` is the only missing value; absent field returns `nothing`.
  Trade-off: simpler, but loses the absent-vs-null distinction the design demands.

**Recommendation:** The recommended option. It keeps the four-way distinction without
adding a full `Optional` type to the core.

---

## DR-4 — Error and permission model (DI-009)

**Question:** How are errors propagated and how is authorization separated from semantics?

**Why consequential:** Without it, every effectful program is unverifiable and the
"Execution Environment checks authorization" promise is unenforceable.

**Recommended:** `Result<T, E>` with `ok`/`error`, `try` for propagation, `is ok`/`is error`
tests. `Require permission <cap>` declares a capability; the Execution Environment grants or
denies it. Authorization is separate from semantics.

**Alternatives:**
- (a) **Exceptions** — `try`/`catch` with declared effect sets. Trade-off: errors become
  invisible in the SM (control flow is implicit).
- (b) **Capability tokens** — capabilities passed explicitly as arguments. Trade-off: most
  principled, but verbose and changes every effectful call.

**Recommendation:** The recommended option. `Result` keeps errors visible in the SM, which
is what the Agent↔compiler contract needs.

---

## DR-5 — Numeric rendering (DI-003)

**Question:** How is a `Number` rendered by `Show`?

**Why consequential:** Determines whether documented outputs (`324`, `180`) are byte-exact.

**Recommended:** All `Number`s are IEEE-754 doubles. Rendering is the shortest round-trip
decimal with a trailing `.0` trimmed. So `324.0` → `324`, `87.2` → `87.2`.

**Alternatives:**
- (a) **Always show `.0`** — `324.0`. Trade-off: matches Python, but contradicts the
  documented expected outputs.
- (b) **Distinct int/float types** — integers and floats are separate. Trade-off: more
  type rules; P-001's `120 * 3 * 0.9` needs a promotion rule.

**Recommendation:** The recommended option. It makes P-001 and P-005 byte-exact.

---

## DR-6 — `Sort` semantics (DI-006)

**Question:** Is `Sort` a statement that mutates in place, or an expression that produces a
new list?

**Why consequential:** Determines aliasing and the SM's data-flow edges. §4.4 of the design
materials contradicts P-003.

**Recommended:** `Sort` is a statement that sorts the named binding in place, stable.
Matches P-003 and P-006.

**Alternatives:**
- (a) **Expression** — `Sort` produces a new list; P-003 must be rewritten to
  `Let sorted be Sort adults by ...`. Trade-off: composes better and matches §4.4, but
  changes a sample.
- (b) **Both** — distinguished by syntax. Trade-off: more rules, more ambiguity.

**Recommendation:** The recommended option. It preserves the samples as written.

---

## DR-7 — Anaphoric `the results` (DI-007)

**Question:** Is `the results` a valid reference to the previous operation's output?

**Why consequential:** §4.4 forbids the SM from depending on context memory, yet P-006 and
P-009 rely on it at the source level.

**Recommended:** `the results` binds to the previous producing operation's output, valid
until the next producing operation. The SM models it as a well-known binding.

**Alternatives:**
- (a) **Explicit names only** — every intermediate result must be named. Trade-off: more
  verbose, but no context memory.
- (b) **Pipeline form** — `Find ... |> Sort ... |> Save ...`. Trade-off: cleanest, but
  changes the samples and adds a new operator.

**Recommendation:** The recommended option. It keeps the samples readable while giving the
SM a deterministic binding.

---

## DR-8 — Type declarations (DI-011)

**Question:** Should `Define a type` be in the core?

**Why consequential:** P-010 declares a type that is never applied — it is inert. Including
it would teach the wrong lesson.

**Recommended:** Remove the type block from P-010; design record types in a later version.

**Alternatives:**
- (a) **Define record types now** — require `as User` at binding sites. Trade-off: adds a
  type system to the core before the core is verified.
- (b) **Keep as documentation only** — types are comments. Trade-off: misleading.

**Recommendation:** The recommended option. The core should not contain a construct that
does nothing.

---

## DR-9 — Function call syntax (DI-012)

**Question:** Is `name from args` or `name(args)` the call syntax?

**Why consequential:** `name from args` is lexically identical to the definition header
`Define name from params`. It requires lookahead to disambiguate.

**Recommended:** Keep `from` for Phase 1 (samples unchanged); document `Define` as the
disambiguator. Revisit parentheses in a later version.

**Alternatives:**
- (a) **Parentheses** — `calculateDiscount(200)`. Trade-off: unambiguous and universal, but
  changes P-005.
- (b) **`call` keyword** — `call calculateDiscount from 200`. Trade-off: verbose.

**Recommendation:** The recommended option. It preserves the samples; the ambiguity is
resolvable by a deterministic rule (a `Define` header is always followed by `:`).

---

## DR-10 — CSV field typing (DI-014)

**Question:** How are CSV fields typed?

**Why consequential:** P-006 compares `age >= 18` with no schema. Silent coercion is exactly
the "silent guessing" the design forbids.

**Recommended:** Explicit `as { field: Type }` schema in `Read`; no implicit coercion. P-006
as written relies on inference and must be updated to declare the schema.

**Alternatives:**
- (a) **Infer with report** — infer types and emit a mandatory report. Trade-off: still
  guessing, just reported.
- (b) **All Text** — every field is Text; explicit `as Number` conversion. Trade-off: more
  verbose, but zero guessing.

**Recommendation:** The recommended option. Explicit schema is the only option with no
guessing.

---

## Summary

| DR | Issue | Decision | Recommended | Requires approval |
|---|---|---|---|---|
| DR-1 | — | Core scope | P-001…P-007 constructs | Yes |
| DR-2 | DI-002 | Let/Set | Mutable by default | Yes |
| DR-3 | DI-008 | Null model | Single `nothing` + 4-way distinction | Yes |
| DR-4 | DI-009 | Error/permission | `Result` + `Require permission` | Yes |
| DR-5 | DI-003 | Numeric rendering | Trim `.0` | Yes |
| DR-6 | DI-006 | Sort | In-place statement | Yes |
| DR-7 | DI-007 | `the results` | Well-known binding | Yes |
| DR-8 | DI-011 | Types | Remove from core | Yes |
| DR-9 | DI-012 | Call syntax | Keep `from` | Yes |
| DR-10 | DI-014 | CSV typing | Explicit schema | Yes |

**All 10 decision requests require user approval.** None may be resolved by an Agent
unilaterally. The remaining 10 issues (DI-004, DI-005, DI-010, DI-013, DI-015…DI-020) are
either resolved by the recommended proposals without a consequential architectural choice,
or are explicitly deferred.
