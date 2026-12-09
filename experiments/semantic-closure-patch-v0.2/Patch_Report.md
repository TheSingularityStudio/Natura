# Natura 1.0 — Targeted Semantic Closure Patch v0.2

**Status:** Review patch only. Not a redesign, not a freeze, and not approval of any Decision Request.

## 1. Preparation and source verification

All ten requested v0.1 files were present and read:

1. `Integrated_Review_Report.md`
2. `Final_Core_Semantic_Proposal.md`
3. `Result_and_Error_Contract.md`
4. `Binding_and_Type_Contract.md`
5. `Permission_Effect_Contract.md`
6. `CSV_Contract.md`
7. `Syntax_Validation_Report.md`
8. `Semantic_Closure_Tests.md`
9. `Issue_Traceability_Matrix.md`
10. `Final_Approval_Sheet.md`

Also read the older `Minimal_Syntax_Proposal.md`, `Semantic_Contract_Proposal.md`, `Decision_Requests.md`, revised DR requests, `Observable_Output_Contract.md`, feasibility `Design_Issues.md`, `Sample_Audit.md`, P-006 experimental SM and historical `test_results.txt`. No requested or referenced input was missing. No historical file or original P-001…P-010 source was changed.

## 2. P1–P10 disposition

| Problem | v0.1 state | v0.2 revision | Status |
|---|---|---|---|
| **P1 Result variant types** | Result payload fields were partly known/unknown without a full rule for reachable tags, Return joins, or incompatible paths. | Defined finite `VariantSet` and per-tag `Known(Type)|Unknown`; exact merge; branch reachability/narrowing; extraction legality/error codes; function Return joins; seven required example outcomes. | **Closed as Proposed candidate; DR-4 approval and parser/typechecker validation remain gates.** |
| **P2 Number rendering** | “Shortest round-trip” lacked deterministic candidate tie-break/notation and complete boundaries. | Exact decimal conversion and arithmetic rounding, no contraction, unique shortest significand selection, tie-break, notation thresholds, exponent syntax/sign, integer/negative-zero, overflow/underflow and finite-only behavior; 23 exact vectors. | **Closed as Proposed candidate; DR-5 approval and cross-target execution remain gates.** No Natura tests were run. |
| **P3 CSV path parameters** | Contracts/examples alternated literal-only path grammar and variable paths; path-error order was underspecified. | Read/Save take any Text expression; static type check, evaluate once before path resolution/grant/effect; EvaluationError propagates. Host root/sandbox is explicit; no cwd assumption. | **Closed as Proposed candidate; DR-10 and host interface remain gates.** |
| **P4 Ambient vs capability effects** | Runtime rule “check before every effect” incorrectly covered stdout. | SM records `stdout_write` as Ambient; no declaration/grant. `file_read`/`file_write` are CapabilityGated; static closure/declarations and runtime grant distinct. Stdout failure is `io_error`; try may catch denial but cannot grant. | **Closed as Proposed candidate; DR-4 approval remains.** |
| **P5 Function boundaries** | Zero arguments and forward references were unsettled; prior text conflicted on namespace. | No zero-arg functions; all definitions collected program-wide for forward calls; unified names; unknown/duplicate/cycle/arity/type errors rejected; parameter inference constraints specified. | **Closed as Proposed candidate; DR-9/DI-001 approval and parser tests remain.** |
| **P6 Record vs Schema order** | Record structural identity and Save order were partly conflated. | List<Record> requires identical structure including field order; Record retains own order; Save Schema may differ and exclusively orders CSV columns. | **Closed as Proposed candidate; tests included.** |
| **P7 Result tests** | Existing tests omitted most variant/type outcomes and conflated error kinds in examples. | Added RST-01…RST-24 for normal Result, EvalError, known/unseen tags, unreachable branch, exact joins, mismatch, try, nested Result and function error propagation. Explicit category table separates Parse/Static/Unreachable/Eval/normal Result.error. | **Specified, all `not_run`.** |
| **P8 Function/path syntax tests** | Missing zero-arg, forward/undefined/duplicate/recursion, path literal/variable/type/error coverage. | Added FN-01…FN-19 and CSV path cases covering zero-arg definition/call, forward/undefined/duplicate/recursive calls, arity/type inference and Text path cases. | **Specified, all `not_run`.** |
| **P9 Permission tests** | No robust separation for Show vs file effects, early denial, retries, stdout write failure. | Added PERM-01…PERM-10, testing effect classification, declarations, runtime pre-effect check, try/retry and io_error. | **Specified, all `not_run`.** |
| **P10 Number tests** | No independent rendering boundary vectors or multi-target criterion. | Added NUM-01…NUM-23: integral/fractional, adjacent threshold values, exponents/sign, binary64 precision, subnormal/underflow/overflow, special values and byte comparison requirement. | **Specified; vectors independently calculated, Natura tests `not_run`.** |

## 3. New contradictions found and resolved in the candidate

1. **Schema ordering vs Record structural type:** v0.1 said List Records need field order consistency and also that Save can choose output order, but did not explicitly distinguish intrinsic Record order from serialization order. v0.2 does: list homogeneity includes order; Save schema independently determines output order.
2. **Read/Save schema mismatch:** prior CSV example required a Schema on Read but did not require a Save Schema in the actual syntax; v0.2 requires both, and tests provide both.
3. **Function argument inference:** calls could be forward, but parameter types were inferred “from call sites” without stating what happens for an unused function or mixed call sites. v0.2 requires exact consistent call-site inference (including unreachable call nodes); no-site parameter is `unresolved_parameter_type`.
4. **Function/variable namespace vs shadowing:** previous proposal allowed lexical shadowing while saying one shared function namespace, leaving local name conflicts unclear. v0.2 forbids bindings using any function name; ordinary variable shadowing remains.
5. **CSV error order and authorization:** multiple schema errors could yield different first error; filesystem-backed symlink resolution before grant could inspect a protected path. v0.2 defines deterministic CSV precedence and requires grants before filesystem metadata/symlink resolution.
6. **Numeric vector validation status:** prior output algorithm had no vector-backed proof. This patch supplies values checked with binary64 tooling, but explicitly does not report Natura tests as passed.
7. **ErrorSnapshot type:** now explicitly described as an ordinary ordered Record payload; the caught EvaluationError control completion terminates. The underlying error registry's exhaustive context schemas remain open (O-14).
8. **Historical DR conflicts:** original and revised DR-6/7/9 recommendations disagree (in-place vs pure Sort; implicit vs explicit results; `from` vs parentheses). The candidate follows revised recommendations but preserves all options as Proposed.
9. **Absent-field reachability:** closed structural Record types make a missing member statically knowable, while the carried-forward runtime `absent_field` rule needs a dynamic Record source. This does not silently expand the core; O-20/DR-3 records the minimum user choice.

## 4. Decision and Issue traceability

- All original **DR-1…DR-10** remain Proposed in `Revised_Final_Approval_Sheet.md`; none was approved here.
- All original **DI-001…DI-020** appear once in `Revised_Issue_Traceability_Matrix.md`.
- Historical classification arithmetic remains 16 + 3 + 1 = 20; the old “14 + 3 + 1 = 18” error is documented, not erased.
- DI-001 full normative grammar, DI-015 SM serialization, DI-016 Agent report protocol, DI-017/020 executed conformance, DI-018 exact host exit status are not presented as resolved.

## 5. Completion and blockers

All 12 requested v0.2 deliverables are created. P1–P10 have explicit proposed rules and linked tests. They are **not all Approved or implementation-verified**.

Still blocking a claim of final Natura 1.0 protocol:

- user approval of DR-1…DR-10, particularly the new DR-4 and DR-9 subchoices;
- a complete approved grammar/SM schema, not just sketches;
- normative error-context registry and Execution Environment path interface;
- execution of parser/type/effect/CSV/runtime tests, and byte comparisons on each target;
- host decision for precise error exit code if required.

See `Open_Issues.md` for BLOCKED vs safely deferred items and the exact minimal decision questions. `Cross_Document_Consistency_Report.md` audits all candidate cross-references.

## 6. Validation status

No Natura parser/runtime or target implementation was executed. Every test in the new suite remains `not_run`. The Number vectors were generated/checked as binary64 values using available tooling while writing this patch; that is not a Natura compliance run. No `not_run` test is reported as passed.
