# Semantic Closure Tests — Patch v0.2

**Status: Test specification only. Every test below is `not_run`; no Natura parser/runtime was available or executed for this patch.** Expected outputs are oracles to be used after approval, not claims of passing behavior.

`Static pass` means parse/type/effect analysis succeeds. `Static reject` identifies a pre-execution error. `Runtime error` is an EvaluationError. `Unreachable` is a successfully parsed and statically recognized dead branch; no runtime output comes from it. A normal Result.error value is not a runtime failure.

All cases are proposed core compliance tests unless explicitly marked as a seeded static-checker/renderer fixture. Each row's SM/representation column describes the required semantic node or value; its outcome column is the expected success/failure and output/error. An omitted rejection means Static pass. Every case remains `not_run`.

## 1. Result variant typing and control flow (P1, P7)

| ID | Natura source / setup | Expected Semantic Representation | Expected outcome | Rule |
|---|---|---|---|---|
| RST-01 | `Let r be ok(3)`<br>`Show r` | `ResultValue(variants={ok}, ok=Known(Number), error=Unknown)` | Static pass; stdout `ok(3)\n`; exit success | RES-1 |
| RST-02 | `Let r be error("failed")`<br>`Show r` | `ResultValue({error}, ok=Unknown, error=Known(Text))` | Static pass; stdout `error("failed")\n`; exit success, not EvaluationError | RES-1 |
| RST-03 | `Let r be ok(3)`<br>`If r is error:`<br>`    Show "impossible"`<br>`Otherwise:`<br>`    Show success value of r` | Test refines known `{ok}`; error branch unreachable | Static pass; error branch marked unreachable/not emitted; stdout `3\n` | RES-2 |
| RST-04 | `Let r be error("failed")`<br>`If r is ok:`<br>`    Show "impossible"`<br>`Otherwise:`<br>`    Show error value of r` | Test refines known `{error}`; ok branch unreachable | Static pass; ok branch marked unreachable/not emitted; stdout `failed\n` | RES-2 |
| RST-05 | `Let r be ok(3)`<br>`If r is error:`<br>`    Show error value of r` | Error branch unreachable; no error payload exists | Static reject `unreachable_result_extraction`; no generated execution | RES-2 |
| RST-06 | `Let r be error("failed")`<br>`If r is ok:`<br>`    Show success value of r` | Ok branch unreachable | Static reject `unreachable_result_extraction` | RES-2 |
| RST-07 | `Define load from flag:`<br>`    If flag:`<br>`        Return ok(3)`<br>`    Otherwise:`<br>`        Return error("failed")`<br>`Let r be load(true)`<br>`If r is ok:`<br>`    Show success value of r`<br>`Otherwise:`<br>`    Show error value of r` | Function result type `{ok:Number,error:Text}`; call tag unknown statically | Static pass; runtime selects ok; stdout `3\n` | RES-3/4 |
| RST-08 | Same `load` function, call `load(false)` and branch | Same joined Result type | Static pass; runtime selects error; stdout `failed\n` | RES-3/4 |
| RST-09 | `Define bad from flag:`<br>`    If flag:`<br>`        Return ok(3)`<br>`    Otherwise:`<br>`        Return ok("three")` | Same tag receives Number and Text | Static reject `result_payload_type_mismatch`; no execution | RES-4 |
| RST-10 | `Define good from flag:`<br>`    If flag:`<br>`        Return ok(3)`<br>`    Otherwise:`<br>`        Return error("failed")`<br>`Let r be good(false)`<br>`If r is error:`<br>`    Show error value of r`<br>`Otherwise:`<br>`    Show success value of r` | Different tags have independently Known payloads | Static pass; stdout `failed\n` | RES-3/4 |
| RST-11 | `Let r be ok(3)`<br>`If r is ok:`<br>`    Show error value of r` | Reachable ok branch, wrong extraction | Static reject `result_variant_mismatch` | RES-2 |
| RST-12 | `Let r be ok(3)`<br>`Show success value of r` | No dominating variant check | Static reject `unchecked_result_extraction` | RES-2 |
| RST-13 | `Let r be try (1 / 0)`<br>`If r is error:`<br>`    Show (error value of r).code` | Type `{ok:Number,error:ErrorSnapshot}` | Static pass; stdout `division_by_zero\n`; original EvalError captured | RES-5 |
| RST-14 | `Let r be try ok(3)`<br>`Show r` | Type `{ok:Result({ok:Number}),error:ErrorSnapshot}` | Static pass; stdout `ok(ok(3))\n` | RES-5 |
| RST-15 | `Define get from flag:`<br>`    If flag:`<br>`        Return ok(3)`<br>`    Otherwise:`<br>`        Return error("failed")`<br>`Let r be get(false)`<br>`If r is error:`<br>`    Show error value of r` | Function returns ordinary Result; no call-boundary unwrap | Static pass; stdout `failed\n`; exit success | RES-3/4 |
| RST-16 | `Let r be 3`<br>`If r is ok:`<br>`    Show "x"` | Result test on Number | Static reject `result_test_requires_result` | RES-2 |
| RST-17 | Two reachable Return paths `ok({x:1})` and `ok({x:"s"})` | Same tag payload Record types differ | Static reject `result_payload_type_mismatch` | RES-4 |
| RST-18 | Result copy `Let s be r`; test r; extract from s | Refinement does not transfer to alias | Static reject `unchecked_result_extraction` on s | RES-2 |
| RST-19 | Test r then `Set r to error("new")` then extract using old narrowing | Set invalidates refinement | Static reject without a new guard | RES-2 |
| RST-20 | Function with one Return `ok(1)` and another reachable path falling through | Return/fallthrough merge | Static reject `incomplete_return` | RES-4 |
| RST-21 | `Define noReturn from x:`<br>`    Let ignored be x`<br>`Let r be noReturn(1)`<br>`Show r` | Function return Nothing | Static pass; stdout `nothing\n` | RES-4 |
| RST-22 | `Let r be error("failed")`<br>`Show r` | Normal Result.error value | Static pass; stdout `error("failed")\n`, exit 0 | RES-1 |
| RST-23 | **Static-checker fixture:** seed visible binding `r` with `ResultType(variants={ok,error}, ok=Unknown, error=Unknown)`; source:<br>`If r is ok:`<br>`    Show success value of r`<br>`Otherwise:`<br>`    Show error value of r` | Both tags reachable; each payload remains Unknown in its narrowed branch | Static reject `unknown_result_payload` in either extracted branch; this fixture tests a type state not constructible by closed Natura 1.0 source | RES-2/3 |
| RST-24 | `Define divide from n:`<br>`    Return 1 / n`<br>`Let r be try divide(0)`<br>`If r is error:`<br>`    Show (error value of r).code` | EvaluationError from function body propagates through call and is captured by try | Static pass; stdout `division_by_zero\n`; no uncaught error | RES-5 |

### Required P1 case verdicts

- Known-tag constructors: opposite test branch is `Unreachable`, not a dynamic error.
- A runtime-unknown tag with both known payloads: both matching branch extractions pass.
- A runtime-unknown tag with Unknown payload for the chosen variant: static `unknown_result_payload`; Unknown is not Any.
- Return joins combine tags independently, require exact type equality per same tag.
- `try` type is `{ok:type(expr),error:ErrorSnapshot}`, with nested Result preserved inside ok.
- A function Result return is a normal value; the caller must test and extract explicitly.

## 2. Number deterministic semantics and bytes (P2, P10)

Number oracle algorithm: exact decimal literal conversion to finite binary64 using nearest/ties-even; each arithmetic op rounds to binary64 nearest/ties-even with no fused contraction/reassociation; canonical shortest decimal as defined in Revised Core §10; if the absolute value of the shortest decimal is in `[10^-6,10^21)`, use fixed notation, otherwise scientific; lowercase `e`, positive exponent `+`, no exponent leading zeros, no `.0`, either zero sign prints `0`.

| ID | Source value/expression | Expected binary64 / behavior | Expected UTF-8 bytes from Show | Rule |
|---|---|---|---|---|
| NUM-01 | `Show 324` | finite exactly 324 | `324\n` | NUM-1 |
| NUM-02 | `Show 87.2` | correctly rounded binary64 | `87.2\n` | NUM-1 |
| NUM-03 | `Show (0.1 + 0.2)` | `0x1.3333333333334p-2` | `0.30000000000000004\n` | NUM-2 |
| NUM-04 | `Show 9007199254740993` | rounds to `2^53` (tie, even) | `9007199254740992\n` | NUM-1 |
| NUM-05 | `Show 9007199254740995` | rounds to `9007199254740996` | `9007199254740996\n` | NUM-1 |
| NUM-06 | `Show 0.000001` | shortest decimal equals lower fixed-notation threshold | `0.000001\n` | NUM-3 |
| NUM-07 | `Show 9.999999999999997e-7` | shortest decimal below 1e-6 | `9.999999999999997e-7\n` | NUM-3 |
| NUM-08 | `Show 1.0000000000000002e-6` | shortest decimal above 1e-6 | `0.0000010000000000000002\n` | NUM-3 |
| NUM-09 | `Show 0.0000001` | magnitude < 1e-6 | `1e-7\n` | NUM-3 |
| NUM-10 | `Show 999999999999999900000` | shortest decimal below 1e21; fixed notation expands shortest decimal | `999999999999999900000\n` | NUM-3 |
| NUM-11 | `Show 1e21` | shortest decimal equals upper threshold; scientific | `1e+21\n` | NUM-3 |
| NUM-12 | `Show 1.0000000000000001e21` | above threshold | `1.0000000000000001e+21\n` | NUM-3 |
| NUM-13 | `Show 4.9406564584124654e-324` | smallest positive subnormal, rounds to 5e-324 | `5e-324\n` | NUM-4 |
| NUM-14 | `Show 2.4703282292062327e-324` | exact decimal rounds to +0 | `0\n` | NUM-4 |
| NUM-15 | `Show 2.2250738585072014e-308` | smallest positive normal | `2.2250738585072014e-308\n` | NUM-4 |
| NUM-16 | `Show -0.0` | negative zero preserved internally, canonicalized for output | `0\n` | NUM-5 |
| NUM-17 | `Show 1.7976931348623157e308` | maximum finite binary64 | `1.7976931348623157e+308\n` | NUM-4 |
| NUM-18 | `Let x be 1.7976931348623159e308` | decimal literal rounds to infinity | Static reject `number_literal_out_of_range`; no stdout | NUM-4 |
| NUM-19 | `Let x be 1e308 * 2` | arithmetic overflows | Runtime `EvaluationError(non_finite_number)`; stderr `NaturaError: non_finite_number\n` | NUM-4 |
| NUM-20 | `Let x be 1 / 0` | division by zero | Runtime `EvaluationError(division_by_zero)` | NUM-4 |
| NUM-21 | `Show NaN` and `Show Infinity` | special tokens are unsupported | Parse error `unsupported_numeric_literal`; no stdout | NUM-4 |
| NUM-22 | `Show -12.5` | Negative finite value; preserve sign, omit `.0` | `-12.5\n` | NUM-5 |
| NUM-23 | `Show -1e-7` | Negative value in scientific notation; preserve sign | `-1e-7\n` | NUM-5 |

Every implementation in each target language must run the same exact source/vector fixture and compare stdout bytes, stderr bytes, exit status, and resulting binary64 bit patterns. A host default formatter is nonconforming. The vector expected values above were checked as binary64 conversions during authoring; the Natura tests themselves remain `not_run`.

## 2a. Observable value rendering and UTF-8 (P2 cross-check)

| ID | Source / setup | Expected exact stdout bytes | Rule |
|---|---|---|---|
| OUT-01 | `Show [1, 2]` | `[1, 2]\n` | OUT-1 |
| OUT-02 | `Show {name: "A", age: 7}` | `{name: "A", age: 7}\n` | OUT-1 |
| OUT-03 | `Show ["a\nb"]` (source contains the two-character escape `\n`) | `["a\nb"]\n` | OUT-1 |
| OUT-04 | `Show "a\nb"` | bytes `61 0A 62 0A` (the Text LF is raw, followed by Show LF) | OUT-1 |
| OUT-05 | `Require permission file_read`<br>`Read rows from "nul.csv" as {text: Text}`<br>`Show rows`; fixture bytes are `74 65 78 74 0A 22 00 22 0A` | Nested Text U+0000 is escaped in the rendered Record | `[{text: "\u{0}"}]\n` in ASCII bytes | OUT-1 |
| OUT-06 | `Show nothing` | `nothing\n` | OUT-1 |
| OUT-07 | `Show true` | `true\n` | OUT-1 |
| OUT-08 | `Show ["a\"b"]` (source contains `\"`) | `["a\"b"]\n` | OUT-1 |
| OUT-09 | `Show ["a\\b"]` (source contains `\\`) | `["a\\b"]\n` | OUT-1 |
| OUT-10 | `Show "é"` | UTF-8 bytes `C3 A9 0A` | OUT-1 |

`OUT-05` supplies U+0000 through a valid UTF-8 CSV cell (NUL is a Unicode scalar and is not a record delimiter). The restricted source string grammar cannot spell it directly. Every output byte test is `not_run`.

## 2b. Binding, Nothing and logical value semantics

| ID | Natura source / setup | Expected Semantic Representation | Expected result | Rule |
|---|---|---|---|---|
| BIND-01 | `Let x be 1`<br>`Set x to "one"` | x has fixed type Number | Static reject `set_type_mismatch`; no execution | BIND-1 |
| BIND-02 | `Let first be [1, 2]`<br>`Let second be first`<br>`Set first to [3, 4]`<br>`Show second` | Rebinding first cannot mutate second's List value | Static pass; stdout `[1, 2]\n` | BIND-3 |
| BIND-03 | `Let a be {count: 1}`<br>`Let b be a`<br>`Set a to {count: 2}`<br>`Show b` | Rebinding a cannot mutate b's Record value | Static pass; stdout `{count: 1}\n` | BIND-3 |
| BIND-04 | `Let values be [nothing]` | Nothing is not a collection element | Static reject `nothing_collection_element` | BIND-2 |
| BIND-05 | `Let values be []` without an expected List<T> type | Empty collection type is ambiguous | Static reject `ambiguous_empty_list_type` | BIND-2 |
| BIND-06 | `Define replace from xs:`<br>`    Set xs to [9]`<br>`    Return xs`<br>`Let original be [1]`<br>`Let changed be replace(original)`<br>`Show original` | Parameter is a logical value; callee Set is local | Static pass; stdout `[1]\n` | BIND-3 |

## 2c. Sort purity and ordering (P6)

| ID | Natura source / setup | Expected Semantic Representation | Expected result | Rule |
|---|---|---|---|---|
| SORT-01 | `Let source be [{age: 3}, {age: 1}, {age: 2}]`<br>`Let sorted be Sort source by age in ascending order`<br>`Show source`<br>`Show sorted` | Sort node records `input=source`, `key=age`, `direction=ascending`, `output=sorted`, `stable=true`, `mutates=false`; one key evaluation per element in input order | Static pass; stdout `[{age: 3}, {age: 1}, {age: 2}]\n[{age: 1}, {age: 2}, {age: 3}]\n` | SORT-1 |
| SORT-02 | `Let source be [{age: 2, name: "A"}, {age: 1, name: "B"}, {age: 2, name: "C"}]`<br>`Let sorted be Sort source by age in ascending order`<br>`Show sorted` | Stable; ties preserve A before C | Static pass; stdout `[{age: 1, name: "B"}, {age: 2, name: "A"}, {age: 2, name: "C"}]\n` | SORT-1 |
| SORT-03 | `Let source be [{age: 1}, {age: 3}, {age: 2}]`<br>`Let sorted be Sort source by age in descending order`<br>`Show sorted` | Direction explicitly descending; stable pure output | Static pass; stdout `[{age: 3}, {age: 2}, {age: 1}]\n` | SORT-1 |

## 2d. Operator types and evaluation (DI-004)

| ID | Natura source | Expected Semantic Representation | Expected result | Rule |
|---|---|---|---|---|
| OP-01 | `Show 1 + 2 * 3` | Number operations; multiplication binds more tightly | Static pass; stdout `7\n` | OP-1 |
| OP-02 | `Show false and (1 / 0 is equal to 0)` | Boolean `and` short-circuits after false; right operand still statically typed | Static pass; stdout `false\n`; no EvaluationError | OP-1 |
| OP-03 | `If "b" is greater than "a":`<br>`    Show true`<br>`Otherwise:`<br>`    Show false` | Text comparison by Unicode scalar-value order | Static pass; stdout `true\n` | OP-1 |
| OP-04 | `Show 1 is equal to "1"` | Equality operands have incompatible static types | Static reject `comparison_type_mismatch` | OP-1 |
| OP-05 | `Show {x: 1} is equal to {x: 1}` | Same-typed Records compare structurally | Static pass; stdout `true\n` | OP-1 |

## 3. CSV path, schema, and ordering (P3, P6, P8)

| ID | Source and environment | Expected SM / result | Expected output/error | Rule |
|---|---|---|---|---|
| CSV-01 | `Require permission file_read`<br>`Read users from "u.csv" as {name: Text}`; env has root/policy and grant | Literal path expression Text; effect file_read | Read fixture successfully | CSV-1/PERM-2 |
| CSV-02 | `Require permission file_read`<br>`Let p be "u.csv"`<br>`Read users from p as {name: Text}`; grant | Path expression is Variable(p):Text | Same semantics/output as CSV-01 | CSV-1 |
| CSV-03 | `Require permission file_read`<br>`Let p be 3`<br>`Read users from p as {name: Text}` | path expression inferred Number | Static `path_type_mismatch`; no effect | CSV-1 |
| CSV-04 | `Require permission file_read`<br>`Define pathOf from n:`<br>`    Return "u.csv"`<br>`Read users from pathOf(1 / 0) as {name: Text}` | Path call result statically Text, argument fails while evaluating the Read path | Runtime `division_by_zero`; no path resolution/auth/file effect | CSV-1 |
| CSV-05 | `Require permission file_read`<br>`Let p be "u.csv"`; runtime grant exists, but no Execution Environment path root/policy | Text path but no configured policy | Runtime `path_policy_error`; no file effect | CSV-1 |
| CSV-06 | `Require permission file_write`<br>`Let users be [{age: 7, name: "A"}]`<br>`Let outputPath be "out.csv"`<br>`Save users to outputPath as {name: Text, age: Number}`; runtime grant and destination policy configured | List Records have identical structural type/order `{age, name}`; Save schema order is independent | Static pass; CSV bytes `name,age\nA,7\n` | CSV-2/CSV-6 |
| CSV-07 | List `[ {name:"A",age:7}, {age:8,name:"B"} ]` | Different Record field order within same List | Static `list_element_type_mismatch` | BIND-2 |
| CSV-08 | `Require permission file_read`<br>`Read users from "u.csv" as {name: Text, age: Number}`; fixture header `name,city` | Schema missing age and extra city; deterministic precedence picks missing Schema field first | `csv_schema_error(row=1,field=age,reason=missing_field)` | CSV-4 |
| CSV-09 | `Require permission file_read`<br>`Read users from "u.csv" as {name: Text, age: Number}`; fixture `name,age\nA,1\nB,2\nC,bad\n`; grant/policy configured | Conversion after authorization; data row starts at row 2 | `csv_conversion_error(row=4,field=age)`; no partial List | CSV-4/CSV-5 |
| CSV-10 | `Require permission file_read`<br>`Let p be ok("u.csv")`<br>`Read users from p as {name: Text}` | Path type Result, not Text | Static `path_type_mismatch` | CSV-1 |
| CSV-11 | `Require permission file_write`<br>`Let users be [{name: "A"}]`<br>`Save users to "out.csv" as {name: Text}`; runtime grant/policy configured | Literal path is Text expression | Static pass; bytes `name\nA\n` | CSV-1/CSV-6 |
| CSV-12 | `Require permission file_write`<br>`Let p be 3`<br>`Save [{name: "A"}] to p as {name: Text}` | Save path is Number | Static `path_type_mismatch`; no destination effect | CSV-1 |
| CSV-13 | `Require permission file_write`<br>`Let rows be [{age: "7"}]`<br>`Save rows to "out.csv" as {age: Number}` | Record field type disagrees with Save Schema | Static `save_schema_mismatch`; no path evaluation or destination effect | CSV-2/CSV-6 |
| CSV-14 | `Require permission file_write`<br>`Save [] to "out.csv" as {name: Text}`; runtime grant/policy configured | Save Schema supplies the expected empty `List<Record>` type | Static pass; output bytes `name\n` | CSV-2/CSV-6 |
| CSV-15 | `Require permission file_read`<br>`Read users from "u.csv" as {name: Text, age: Number}`<br>`Show users`; fixture `age,name\n7,A\n` | Header cells map by name; Read Record order follows Schema | Static pass; stdout `[{name: "A", age: 7}]\n` | CSV-2 |
| CSV-16 | `Require permission file_read`<br>`Read users from "u.csv" as {name: Text}`<br>`Show users`; fixture `name\n""\n` | Empty cell is empty Text, not Nothing | Static pass; stdout `[{name: ""}]\n` | CSV-5 |
| CSV-17 | `Require permission file_read`<br>`Read users from "u.csv" as {age: Number}`; fixture `age\n""\n` | Empty Number cell cannot convert | Runtime `csv_conversion_error(row=2,field=age,reason=empty_number)`; no partial List | CSV-5 |
| CSV-18 | `Require permission file_read`<br>`Read users from "u.csv" as {name: Text}`; fixture starts with UTF-8 BOM | Leading BOM is rejected before CSV parse | Runtime `csv_encoding_error`; no partial List | CSV-3 |
| CSV-19 | `Require permission file_read`<br>`Read users from "u.csv" as {name: Text}`; fixture uses CRLF between records | Record delimiter violates LF-only rule | Runtime `csv_line_ending_error` | CSV-3 |
| CSV-20 | `Require permission file_write`<br>`Let rows be [{name: "A,\"B\nC"}]`<br>`Save rows to "out.csv" as {name: Text}`; runtime grant/policy configured | Comma, quote and LF trigger quoting; embedded quote doubles | Output bytes `name\n"A,""B\nC"\n` | CSV-6 |
| CSV-21 | `Require permission file_read`<br>`Read users from "u.csv" as {name: Text}`; fixture contains an unclosed quoted field | Malformed CSV quoting is detected in lexical scan | Runtime `csv_syntax_error`; no partial List | CSV-3 |

## 4. Permission and ambient effect (P4, P9)

| ID | Source/environment | Expected SM | Expected result | Rule |
|---|---|---|---|---|
| PERM-01 | `Show "hi"`; no permission declaration | Effect Set contains `{kind:stdout_write,class:Ambient}` | Static pass; stdout `hi\n` | PERM-1 |
| PERM-02 | `Show "hi"` plus `Require permission stdout_write` | Unknown/invalid permission declaration | Static `ambient_effect_has_no_permission` | PERM-1 |
| PERM-03 | `Read users from "u.csv" as {name: Text}`; no permission declaration | Capability-gated `file_read` | Static `missing_permission_declaration` before execution; no file touched | PERM-2 |
| PERM-04 | `Require permission file_read`<br>`Read users from "link.csv" as {name: Text}`; path policy configured, grant absent, target is a symlink | Effect Set file_read; runtime grant missing | Runtime `permission_denied` before filesystem metadata access or symlink resolution | PERM-3 |
| PERM-05 | `Require permission file_write`<br>`Let users be [{name: "A"}]`<br>`Save users to "existing.csv" as {name: Text}`; path policy configured, grant absent, destination preloaded with bytes | Effect Set file_write | Runtime `permission_denied`; destination bytes unchanged and no filesystem metadata access (no truncate/create) | PERM-3 |
| PERM-06 | `Require permission file_read`<br>`Require permission file_write`<br>`Read users from "in.csv" as {name: Text}`<br>`Save users to "out.csv" as {name: Text}`; both grants and path policy configured | Both static declarations and runtime grants present | Read then Save; normal result or specific I/O error | PERM-3 |
| PERM-07 | `Require permission file_read`<br>`Define load from p:`<br>`    Require permission file_read`<br>`    Read users from p as {name: Text}`<br>`    Return users`<br>`Let r be try load("u.csv")`<br>`If r is error:`<br>`    Show 1 + 2`; policy configured, runtime grant absent | Try captures file `permission_denied` as ordinary Result.error; branch performs pure arithmetic and ambient Show | Static pass; runtime stdout `3\n`; no file opened | PERM-4 |
| PERM-08 | Same `load` function and caught denial as PERM-07, followed by `Read again from "u.csv" as {name: Text}`; policy configured, no runtime grant | Second effect is independently capability-gated | Runtime second `permission_denied`; no file effect | PERM-4 |
| PERM-09 | `Show "hi"`; host injects a stdout stream that fails on write | Ambient stdout_write, no capability check | `EvaluationError(io_error)`, never `permission_denied` | PERM-1/3 |
| PERM-10 | `Require permission file_read`<br>`Define helper from p:`<br>`    Require permission file_read`<br>`    Read rows from p as {name: Text}`<br>`    Return rows`<br>`Define caller from p:`<br>`    Return helper(p)`<br>`Let result be caller("u.csv")` | Effect closure of caller includes file_read via helper | Static `missing_permission_declaration` on caller, before execution | PERM-2 |

## 5. Function boundary and grammar (P5, P8)

| ID | Source | Expected parse/SM | Expected result |
|---|---|---|---|
| FN-01 | `Define f from x:`<br>`    Return x`<br>`Show f()` | Call AST has zero args, prohibited | Parse error `zero_argument_call` |
| FN-02 | `Show later(2)`<br>`Define later from x:`<br>`    Return x + 1` | Program-wide function collection resolves forward call | Static pass; stdout `3\n` |
| FN-03 | `Show absent(2)` | No target in program function table | Static `undefined_function` |
| FN-04 | `Define f from x:`<br>`    Return x`<br>`Define f from y:`<br>`    Return y` | Duplicate program-level name | Static `duplicate_binding` |
| FN-05 | `Define f from x:`<br>`    Return f(x)` | Call graph self-cycle | Static `unsupported_recursion` |
| FN-06 | `Define even from x:`<br>`    Return odd(x)`<br>`Define odd from x:`<br>`    Return even(x)` | Forward references resolve; graph cycle detected | Static `unsupported_recursion` |
| FN-07 | `Define add from x, y:`<br>`    Return x + y`<br>`Show add(1,2)` | Call with 2 args | Static pass; stdout `3\n` |
| FN-08 | `Define mul from x, y:`<br>`    Return x*y`<br>`Define add from x,y:`<br>`    Return x+y`<br>`Show add(1,mul(2,3))` | Nested call AST, commas owned by parentheses | Static pass; stdout `7\n` |
| FN-09 | `Define inc from x:`<br>`    Return x+1`<br>`Show inc(2)*3` | Call result participates in expression | Static pass; stdout `9\n` |
| FN-10 | `Require permission file_read`<br>`Let p be "a.csv"`<br>`Read users from p as {name: Text}` | Path Variable expression has Text type | Static path type pass |
| FN-11 | `Require permission file_read`<br>`Read users from 3 as {name: Text}` | Path expression Number | Static `path_type_mismatch` |
| FN-12 | `Require permission file_read`<br>`Define pathOf from n:`<br>`    Return "u.csv"`<br>`Read users from pathOf(1 / 0) as {name: Text}` | Path expression typed Text; argument failure occurs during path evaluation | Runtime `division_by_zero` before policy/grant/access |
| FN-13 | `Define f from x:`<br>`    Return x`<br>`Let f be 1` | Function and binding names share one namespace | Static `duplicate_binding` |
| FN-14 | `Define ok from x:`<br>`    Return x` | `ok` is a reserved constructor identifier | Static `reserved_builtin_name` |
| FN-15 | `Define empty from:`<br>`    Return nothing` | Function header has zero parameters | Parse Error `zero_parameter_function` |
| FN-16 | `Return 1` at program level | Return has no containing function | Static `return_outside_function` |
| FN-17 | `Define f from x:`<br>`    Return x`<br>`Show f(1, 2)` | Call argument count differs from arity | Static `call_arity_mismatch` |
| FN-18 | `Define identity from x:`<br>`    Return x`<br>`Show identity(1)`<br>`Show identity("one")` | One parameter receives incompatible call-site types | Static `parameter_type_mismatch` |
| FN-19 | `Define unused from x:`<br>`    Return x` | No call site supplies a concrete parameter type | Static `unresolved_parameter_type` |

## 6. Error-category distinctions

| Example | Category | Must not be reported as |
|---|---|---|
| `f()` | Parse Error | Static type error or runtime error |
| `If 1 is ok:` | Static Type Error | Runtime Result.error |
| Known `{ok}` checked for error | Unreachable branch | EvaluationError |
| `1 / 0` | EvaluationError | Ordinary Result.error unless captured by `try` |
| `error("failed")` | Ordinary Result.error value | Program failure |
| `try (1/0)` | Successful evaluation yielding Result.error(ErrorSnapshot) | Uncaught EvaluationError |

## 7. Execution status

All IDs **RST-01…RST-24, NUM-01…NUM-23, OUT-01…OUT-10, BIND-01…BIND-06, SORT-01…SORT-03, OP-01…OP-05, CSV-01…CSV-21, PERM-01…PERM-10 and FN-01…FN-19 are `not_run`**. No parser, runtime, permission harness, CSV executable, or byte-level target implementation was run for v0.2. The exact vector conversions were calculated with an available binary64 tool only; that is vector authoring, not running Natura tests.
