# Cross-Document Consistency Report — Patch v0.2

**Scope:** the seven revised semantic/test documents, the Issue Traceability Matrix, Final Approval Sheet, Patch Report and Open Issues. This is a document consistency audit, not a normative approval or an executed conformance result.

## 1. Canonical decisions checked

| Concept | Canonical v0.2 candidate rule | Documents checked | Consistency |
|---|---|---|---|
| Result vs EvaluationError | `ResultValue` is an ordinary tagged value; `EvaluationError` is a distinct control completion. Only `try` turns the latter into an ordinary `Result.error(ErrorSnapshot)`. | Core §§2–4; Result §§1,4–7; Binding §5; Tests RST/error categories; Issue DI-009; Approval DR-4 | **Aligned.** No Semantic Representation node conflates them. |
| Result state / Unknown | `ResultType = {variants, ok_payload, error_payload}`; each payload is `Known(Type)|Unknown`. Unknown is not Any. On merge, an absent tag contributes nothing; differing Known types reject; any reachable Unknown input makes that joined payload Unknown. | Core §3; Result §§2–3; Binding §§5,7; RST-01…24; Patch P1/P7 | **Aligned after v0.2 refinement.** RST-23 tests reachable Unknown payloads through a static fixture, not a closed-source constructor. |
| `try` capture and nesting | Evaluate once; Value(v) -> Result.ok(v), EvalError -> Result.error(ErrorSnapshot). A normally returned Result is nested under ok. Function EvaluationError propagates. | Core §§2,4; Result §§1,4–5; Permission §5; RST-13…15, RST-24, PERM-07/08 | **Aligned.** `try` does not unwrap or grant permissions. |
| Extraction and narrowing | Matching reachable branch only; Known payload required; branch-local binding refinement; Set invalidates; alias does not inherit. No full pattern matching. | Core §3; Result §3; Binding §§5,7; RST-03…06,11,12,18,19,23 | **Aligned.** Unreachable and Unknown are distinct errors. |
| Nothing / empty collections / absent field | Nothing is independent; no nullable; no Nothing List element/argument; empty List needs expected List<T>. Runtime `absent_field` is proposed, but closed Record types offer no dynamic missing-field case. | Core §5; Binding §3; CSV §2/5; Issue DI-008; Open O-20 | **BLOCKED edge.** DR-3 must choose static rejection or define dynamic Records. |
| Let / Set / value semantics | Let fixes type; Set same-type rebind; structural logical values, no observable alias mutation; parameter pass-by-value. | Core §5; Binding §§1,4; BIND-01…06; Issue DI-002; Approval DR-2 | **Aligned.** |
| Operator typing | Arithmetic/Boolean operand types; short-circuit; ordered comparisons and exact-type structural equality are explicit. | Core §5a; Binding §2a; Syntax §3; OP-01…05; DI-004 | **Aligned as a candidate.** |
| Sort | Pure, stable transform; key exactly once per element; explicit output binding; Number/Text/Boolean key only; no source mutation. SM records input/key/direction/output/stable/mutates. | Core §7; Patch/Approval DR-6; tests/source matrix | **Aligned at rule level.** Runtime conformance remains not_run; original samples remain untouched. |
| Effects vs permissions | Ambient `stdout_write` is recorded but needs neither declaration nor grant; CapabilityGated file effects need both static closure declarations and runtime grants before effect. | Core §8; Permission §§1–5; Syntax §2; PERM-01…10; Approval DR-4 | **Aligned.** No blanket capability check applies to ambient effects. |
| CSV path expressions | Read and Save accept Text expressions; evaluate before pure lexical policy checks; runtime grant precedes filesystem metadata/symlink resolution and file effects; host supplies path policy. Save evaluates data then path. | Core §9; CSV §1/6; Permission §4; Syntax §5; CSV/FN/PERM tests | **Aligned.** No cwd inference. |
| Record vs Save Schema order | List Record structural compatibility includes same field set/types/order. Read maps header by name into Schema order; Save Schema may reorder and determines output columns. | Core §§5,9; Binding §2; CSV §§2,6; CSV-06/07/15 | **Aligned.** |
| Function boundary | `name(args)`, at least one arg/parameter; arity/type constraints; program-wide forward collection; no recursion; variable/function collisions rejected; `ok`/`error` reserved constructors. | Core §6; Binding §6; Syntax §§1,3–4; FN suite; Approval DR-9 | **Aligned after v0.2 clarification.** All rule tests are `not_run`. |
| Number values vs display | Finite binary64; nearest/ties-even decimal conversion and per-op rounding; nonfinite result error; shortest decimal with tie-break; notation threshold uses shortest-decimal magnitude; negative sign is preserved; signed zeros display `0`. | Core §10; CSV §5–6; Tests NUM-01…23; Approval DR-5; Open O-08 | **Aligned as a proposal.** Cross-target execution is an explicit gate. |
| Observable output | Exact UTF-8/escaping/container delimiters/ordering; Show appends one LF; top-level Text raw, nested Text escaped. | Core §10; Result §6; CSV §6; Tests OUT-01…10 and RST/NUM output rows | **Aligned.** Byte tests are not_run. |
| Error codes / contexts | Candidate runtime code list is stable; context ordering is code-defined; complete per-code context schema still needs a normative registry. | Result §4/6; CSV §4/7; Permission §4; Open O-14; Patch §3 | **Known residual blocker, explicitly recorded.** No Agent is authorized to invent missing context fields. |
| SM serialization | Distinct ResultValue/EvaluationError nodes and required effect/Sort/path attributes are described, not a machine-validated schema. | Core §§3,7,8; Result §7; Permission §2; DI-015 | **Known residual blocker, explicitly recorded.** |

## 2. Test rule-key index

Test rule keys are shorthand references, not new Decision Requests:

| Test key | Meaning |
|---|---|
| RES-1…RES-5 | Result construction; tests/narrowing; return joins; `try`; error propagation/output — Revised Result §§1–5 |
| NUM-1…NUM-5 | Decimal conversion; arithmetic; shortest rendering; special/range behavior; signed zero — Revised Core §10 |
| OUT-1 | UTF-8, Text escaping and exact Show layout — Revised Core §10 |
| SORT-1 | Pure stable Sort behavior and required SM fields — Revised Core §7 |
| CSV-1…CSV-6 | Paths; Schema/Record order; encoding/parser; deterministic errors; conversion; Save output — Revised CSV §§1–6 |
| BIND-1 | Let/Set type rule; same-type assignment only — Revised Binding §1 |
| BIND-2 | Structural type equality, including ordered Record shape — Revised Binding §2 |
| BIND-3 | Logical copy/value behavior; no observable alias mutation — Revised Binding §4 |
| OP-1 | Arithmetic, Boolean, comparison typing/ordering and evaluation — Revised Core §5a |
| PERM-1…PERM-4 | Effect class; static closure; runtime pre-effect authorization; try behavior — Revised Permission §§1–5 |
| FN cases | Function collection, names, arity, calls and path expressions — Revised Syntax §§2–5 |

## 3. Historical conflicts preserved

| Historical source | Conflict with current candidate | Handling |
|---|---|---|
| Older DR-6 and revised DR-6 | Initial DR-6 recommended in-place sorting, while revised DR-6 recommends a pure transform. | Candidate chooses pure transform, but DR-6 remains Proposed; both old materials remain untouched. |
| Older Minimal Syntax / DR-9 wording | English `name from args` vs parenthesized call; initial DR-9 recommended `from`, revised approval sheet proposes parentheses. | Parentheses remain a Proposed DR-9 choice; old material unmodified. |
| Observable Output Contract / DR-5 | Host formatter / underspecified output vs fixed shortest-decimal byte algorithm | Candidate supplies precise algorithm; approval and implementation still required. |
| Original P-006 and feasibility experiment | Implicit `the results`, type inference/coercion, process working directory | Original files untouched; incompatible with candidate Schema/path policy and not conformance evidence. |
| Historical CT-ERR-05 | `not_found` vs candidate `file_not_found` | Conflict remains surfaced; code proposal requires DR-4/10 approval. |
| v0.1 Issue Matrix count | Listed 16 core issues but said 14 + 3 + 1 = 18 | Correct source-ledger count remains 16 + 3 + 1 = 20; issue IDs unchanged. |

## 4. Residual inconsistencies or gates

1. **Normative status:** every contract is a proposal and every DR-1…DR-10 remains Proposed. This is not a semantic disagreement; it is an approval gate.
2. **Grammar completeness:** the syntax document remains a grammar sketch; indentation, full tokenization, all expression precedence/statement conflicts and parser diagnostics require a formal grammar and parser validation. Do not claim deterministic parser implementation from the sketch alone.
3. **SM machine schema:** conceptual nodes/fields align, but no versioned schema or validator exists.
4. **Error context registry:** runtime error names align across the contracts; complete, fixed context-field schemas/order still need a canonical registry (O-14).
5. **Execution Environment path interface:** contracts align that the environment must provide root/sandbox/normalization/symlink policy and no CWD fallback, but interface/config shape is not defined (O-12).
6. **Closed Record and `absent_field`:** candidate behavior names runtime EvaluationError `absent_field`, but all currently constructible Records have statically closed shapes. No 1.0 source can demonstrate a dynamic absent field; see O-20 and DR-3.
7. **Cross-target renderer:** Number and output contracts align textually; target byte equivalence remains unverified (O-08).
8. **Static type fixture:** RST-23 deliberately uses a seeded static type state because closed-source Natura constructors all produce Known payloads. It tests the required Unknown behavior without adding an external function/module feature.
9. **Run status:** all tests are not_run. Historical feasibility `passed`/`xfail` statuses are not carried forward.

## 5. Final consistency verdict

The ten requested cross-document concepts have one consistent candidate meaning in their respective contracts. The earlier Result representation mismatch has been reconciled by including `variants` in the canonical ResultType record. Unknown-payload joins now have one rule across core, Result and Binding contracts. Number thresholds are tested against the shortest decimal, making the `1e-6` boundary unique. A separate DI-008 reachability edge remains BLOCKED in O-20; all other identified gaps are named as blockers or safe deferrals and none is silently delegated to an Agent.
