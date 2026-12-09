# Semantic Closure Tests

**状态：** 测试规格草案。全部新增用例 `not_run`；本仓库没有 Natura parser/runtime 可供本轮执行。不能将预期结果表述为通过。

## 1. 约定

测试用 `S(...)` 表示候选 Semantic Representation 要点，而非冻结 JSON Schema。评估错误以 `EvaluationError(code, context)` 表示。字节输出按 UTF-8 编码、LF；省略字段不得由实现自行补默认值。所有负例须在静态阶段或运行时按指定阶段失败，不得生成成功形状 fallback。

## 2. 核心闭合测试

| ID | Natura 源代码 | 预期 Semantic Representation | 结果与输出/错误 | 规则 | 核心合规 |
|---|---|---|---|---|---|
| SC-R-01 | `Let r be ok(3)`<br>`Show r` | `Binding(r, Result.ok, payload=Number(3))` | 成功；r 是普通 Result 值，Show 为 `ok(3)\n` | R-01 | 是 |
| SC-R-02 | `Let r be error("bad")`<br>`Show r` | `Binding(r, Result.error, payload=Text("bad"))` | 成功；普通值，输出 `error("bad")\n`，不触发程序失败 | R-01 | 是 |
| SC-R-03 | `Let x be 1 / 0` | `Expression(divide) -> EvaluationError(division_by_zero)` | 失败；stderr `NaturaError: division_by_zero\n` 一次，非零退出；具体码候选 1 待批准 | R-02/R-08 | 是 |
| SC-R-04 | `Let r be try (1 / 0)` | `Try(divide)` 捕获 EvaluationError，构造普通 `Result.error` | 成功；`r is error` 为 true | R-03 | 是 |
| SC-R-05 | `Let inner be ok(2)`<br>`Let outer be try inner`<br>`Show outer` | `Try` 正常值为 Result；输出 `Result.ok(Result.ok(2))` | 成功；输出 `ok(ok(2))\n`，不自动解包 | R-03 | 是 |
| SC-R-06 | `Define fail from x:`<br>`Return 1 / x`<br>`Let r be try fail(0)` | Function error propagation edge 被 `Try` 捕获 | 成功；r 为 `error(division_by_zero)` | R-03/R-04 | 是 |
| SC-R-07 | `Let r be error("bad")`<br>`If r is error:`<br>`    Show error value of r` | Result check + error-branch narrowing + extraction(payload=Text("bad")) | 成功；精确输出 `bad\n` | R-05/R-06 | 是 |
| SC-R-08 | `Let r be ok(3)`<br>`Show success value of r` | Extraction 无支配检查 | 静态失败 `unchecked_result_extraction` | R-05 | 是 |
| SC-R-09 | `Let x be nothing`<br>`Show x` | `Binding(x, Nothing)` | 成功；精确输出 `nothing\n` | T-01 | 是 |
| SC-R-10 | `Let xs be [nothing]` | `List<Nothing>` literal | 静态失败 `nothing_not_list_element` | T-02 | 是 |
| SC-R-11 | `Let x be 1`<br>`Set x to "one"` | 不兼容 Set | 静态失败 `binding_type_mismatch` | B-02 | 是 |
| SC-R-12 | `Let a be [1, 2]`<br>`Let b be a`<br>`Set b to [9]`<br>`Show a` | Value-semantic Set; a untouched | 成功；字节 `[1, 2]\n` | B-04 | 是 |
| SC-R-13 | `Let a be [{x: 2}, {x: 1}]`<br>`Let b be Sort a by x in ascending order`<br>`Show a`<br>`Show b` | Sort node 含 input=a、key=x、ascending、result=b、stable=true、mutates=false | 成功；a 顺序不变；b 为 `{x: 1}`、`{x: 2}` 顺序 | S-01/S-02 | 是 |
| SC-R-14 | `Define loadUsers from tag:`<br>`    Require permission file_read`<br>`    Read rows from "x.csv" as {name: Text}`<br>`    Return rows`<br>`Define wrapper from tag:`<br>`    Require permission file_read`<br>`    Return loadUsers(tag)`<br>`Let rows be wrapper("unused")` | 调用图 effect closure: wrapper → loadUsers → file_read | 静态失败 `undeclared_effect(file_read)`；不执行 Read | P-01/P-02 | 是 |
| SC-R-15 | `Define loadUsers from tag:`<br>`    Require permission file_read`<br>`    Read rows from "x.csv" as {name: Text}`<br>`    Return rows`<br>`Define wrapper from tag:`<br>`    Require permission file_read`<br>`    Return loadUsers(tag)`<br>`Require permission file_read`<br>`Let r be try wrapper("unused")`<br>`Let s be try wrapper("unused")`<br>`If r is error and s is error:`<br>`    Show "denied"` | 静态间接 effect 合法；runtime permission check precedes each Read; Try catches each denial | 环境未 grant 时输出 `denied\n`；两次均 `permission_denied`；文件均未被打开/创建 | P-03 | 是 |
| SC-R-16 | `Require permission file_read`<br>`Read users from "users.csv" as {name: Text, age: Number}`；fixture header `name,city` | CSV read Schema mismatch | 失败 `csv_schema_error(row=1, field=age, reason=missing_field)`；不返回部分 List | C-02/C-03 | 是 |
| SC-R-17 | `Require permission file_read`<br>`Read users from "users.csv" as {name: Text, age: Number}`；fixture: header `name,age`, row 2 `A,1`, row 3 `B,nope` | 转换失败节点含 row=3、field=age | 失败 `csv_conversion_error(row=3, field=age)` | C-04 | 是 |
| SC-R-18 | `Define inc from x:`<br>`Return x + 1`<br>`Show inc(41)` | Call(name=inc,args=[41]) | 成功，精确输出 `42\n` | F-01/SY-01 | 是 |
| SC-R-19 | `Show outer from inner from x, y`（旧候选语法） | Grammar 有多种参数归属 | 解析失败 `invalid_call_syntax`；不得任取 AST | SY-02 | 是 |
| SC-R-20 | `Define add from x, y:`<br>`    Return x + y`<br>`Show add(1, 2)` | Call 2 args；定义由 Define 解析、调用由括号解析 | 成功，精确输出 `3\n` | SY-01 | 是 |
| SC-R-21 | `Let r be {a: 1}`<br>`Let x be try r.missing` | Field access 生成 absent_field EvaluationError；Try 捕获 | 成功；x 为 Result.error(absent_field) | R-02/R-03 | 是 |
| SC-R-22 | `Require permission file_read`<br>`Read texts from "t.csv" as {value: Text}`；fixture `value` + `""`；另测同声明下 `Read nums from "n.csv" as {value: Number}`；fixture `value` + `""` | Text empty string vs Number conversion | 前者正常空 Text；后者 `csv_conversion_error`，不变 Nothing | C-04 | 是 |
| SC-R-23 | `Let a be 0`<br>`If a is ok:`<br>`    Show "no"` | `is ok` operand static Number | 静态失败 `result_test_requires_result` | R-05 | 是 |
| SC-R-24 | `Let a be [{k: 2}, {k: 1}]`<br>`Let b be Sort a by k in ascending order`，计数 key 求值 | Sort key node + 每个元素一次 | 成功；key 求值次数恰为 2，source unchanged | S-02 | 是 |
| SC-R-25 | `Let n be nothing`<br>`If n is nothing:`<br>`    Show "yes"` | Nothing comparison | 成功；字节 `yes\n` | T-01 | 是 |
| SC-R-26 | `Let e be []` | 无法确定元素 T | 静态失败 `ambiguous_empty_list_type` | T-02 | 是 |
| SC-R-27 | `Define empty from x:`<br>`    Let ignored be x`<br>`Show empty(1)` | Function has no Return; call value Nothing | 成功；输出 `nothing\n` | F-02 | 是 |
| SC-R-28 | `Define multiply from x, y:`<br>`    Return x * y`<br>`Define add from x, y:`<br>`    Return x + y`<br>`Show add(1, multiply(2, 3))` | Nested Call AST; args preserved by parentheses | 成功；精确输出 `7\n` | SY-01 | 是 |
| SC-R-29 | `Define inc from x:`<br>`    Return x + 1`<br>`Show inc(41) * 2` | Call primary inside multiply expression | 成功；精确输出 `84\n` | SY-01 | 是 |
| SC-R-30 | `Define inc from x:`<br>`    Return x + 1`<br>`Let inc be 90` | Function and variable share one namespace | 静态失败 `duplicate_binding`；不得因调用括号另建隐式 namespace | SY-03 | 是 |
| SC-R-31 | `Define add from x, y:`<br>`    Return x + y`<br>`Show add(1, 2)` | `Define` parses declaration; `add(...)` parses ordinary call | 成功；精确输出 `3\n` | SY-01 | 是 |
| SC-R-32 | `Define wrap from x:`<br>`    Return ok(x)`<br>`Let r be wrap(3)`<br>`If r is ok:`<br>`    Show success value of r` | Function returns ordinary Result; no implicit extraction at call boundary | 成功；r variant is ok, output `3\n` | R-01/R-04 | 是 |
| SC-R-33 | `Let r be try (1 / 0)`<br>`If r is error:`<br>`    Show (error value of r).code` | EvaluationError 捕获后成为 Result.error(errorSnapshot Record)；受控提取后读 code 字段 | 成功；精确输出 `division_by_zero\n` | R-03/R-05/R-06 | 是 |
| SC-R-34 | `Require permission file_read`<br>`Read users from "missing.csv" as {name: Text}`；环境 grant file_read，fixture path 不存在 | Read effect + file capability | 运行时 `file_not_found(path="missing.csv")`；不得返回空 List | C-01 | 是 |
| SC-R-35 | `Require permission file_read`<br>`Read users from "users.csv" as {name: Text}`；环境 grant file_read，fixture header `name,city` | Header 有 extra field | `csv_schema_error(row=1, field=city, reason=unexpected_field)` | C-02 | 是 |
| SC-R-36 | `Require permission file_read`<br>`Read users from "users.csv" as {name: Text}`；环境 grant file_read，fixture 使用 CRLF 记录分隔符 | CSV line-ending validation | `csv_line_ending_error`；不返回数据 | C-01 | 是 |
| SC-R-37 | `Let rows be [{k: 1}, {k: "two"}]`<br>`Let sorted be Sort rows by k in ascending order` | List element structural type mismatch before Sort | 静态失败 `list_element_type_mismatch`；不得 coercion 后排序 | S-02/T-03 | 是 |
| SC-R-38 | `Let rows be [{id: "A", k: 1}, {id: "B", k: 1}, {id: "C", k: 0}]`<br>`Let sorted be Sort rows by k in ascending order`<br>`Show sorted` | Sort stable=true; ties retain input order | 成功；输出 `[{ id: "C", k: 0 }, { id: "A", k: 1 }, { id: "B", k: 1 }]\n` | S-01/S-02 | 是 |
| SC-R-39 | `Define replace from xs:`<br>`    Set xs to [9]`<br>`Let source be [1]`<br>`Let ignored be replace(source)`<br>`Show source` | Function parameter is logical value; local Set not visible to caller | 成功；输出 `[1]\n` | B-04/F-03 | 是 |
| SC-R-40 | `Let a be {x: 1}`<br>`Let b be a`<br>`Set b to {x: 2}`<br>`Show a` | Record binding reassign preserves source value | 成功；输出 `{ x: 1 }\n` | B-04 | 是 |

## 3. 字节输出测试要求

以下也必须纳入执行版 suite；目前皆 `not_run`：

| ID | Natura 源代码 / 输入 | 预期 Semantic Representation | 预期字节/错误 | 规则 | 核心合规 |
|---|---|---|---|---|---|
| SC-O-01 | `Show 324.0`<br>`Show -0.0` | Number binary64 values + canonical renderer | `324\n0\n` | O-01 | 是 |
| SC-O-02 | `Show "Adult"` | Top-level Text direct rendering | UTF-8 bytes `Adult` then `0A` | O-02 | 是 |
| SC-O-03 | `Show ["A", "B"]` | List with nested Text values | `["A", "B"]\n`；Text 带引号 | O-03 | 是 |
| SC-O-04 | `Show {name: "A", age: 22}` | Ordered Record fields name, age | `{ name: "A", age: 22 }\n` | O-03 | 是 |
| SC-O-05 | `Show "é"` | Text Unicode scalar sequence | UTF-8 `C3 A9 0A` | O-04 | 是 |
| SC-O-06 | `Show ["a\nb", "q\"x", "c\\d"]` | List nested Text with canonical escapes | `["a\\nb", "q\\\"x", "c\\\\d"]\n` | O-03 | 是 |
| SC-O-07 | `Show error("bad")` | Ordinary Result.error, not EvaluationError | `error("bad")\n`; exit success | R-01/O-03 | 是 |
| SC-O-08 | `Let x be 1 / 0` | EvaluationError, no normal renderer value | stderr `NaturaError: division_by_zero\n`; no Result serialization; nonzero exit | R-08 | 是 |
| SC-O-09 | `Let x be NaN`；另测 `Let y be Infinity` | Unsupported number token (not a Number literal) | Parse/static rejection `unsupported_numeric_literal`；no stdout | O-01 | 是 |
| SC-O-10 | `Require permission file_write`<br>`Let rows be [{name: "a,b"}, {name: "q\"x"}]`<br>`Save rows to "out.csv" as {name: Text}`；环境 grant file_write | CSV encode, ordered field | `name\n"a,b"\n"q""x"\n` UTF-8 bytes | C-05 | 是 |
| SC-O-11 | `Require permission file_write`<br>`Let rows be [{age: 7, name: "A"}]`<br>`Save rows to "out.csv" as {name: Text, age: Number}`；环境 grant file_write | Record fields reserialized in explicit Schema order | `name,age\nA,7\n` UTF-8 bytes | C-05 | 是 |
| SC-O-12 | `Show "A\nB"` | Top-level Text contains an LF scalar | UTF-8 bytes `41 0A 42 0A` | O-02 | 是 |
| SC-O-13 | `Show 1 / 1000000`<br>`Show 1 / 10000000` | Finite Number values at notation boundary | `0.000001\n1e-7\n` | O-01 | 是 |
| SC-O-14 | `Show 10000000000000000000000` | Finite binary64 with magnitude ≥ 1e21 | `1e+22\n` | O-01 | 是 |

Show writes raw top-level Text characters; embedded LF is an actual LF. Nested Text uses `\"`, `\\`, `\n`, `\r`, `\t`; other U+0000–U+001F characters use lowercase `\u00xx`. Each Show then appends one LF. This top-level/raw versus nested/escaped distinction is a proposed output rule, not yet approved.

## 4. 执行报告

| 项目 | 状态 |
|---|---|
| 本文 SC-R-01…SC-R-40、SC-O-01…SC-O-14 | **not_run**（规范测试要求，不是执行结果） |
| 本轮新增 parser/SM/runtime 测试 | 未执行；没有对应 Natura 执行器 |
| 历史实验 Python 测试 | 13 passed, 2 xfailed（仅历史 Generated Python，不能证明本候选） |
| 当前测试通过数 | 不适用；不宣称通过 |

只有在 DR 决策后、独立 parser/runtime 或验证器实现后才可运行；执行时须保留原始 stdout/stderr/exit code 与输入 fixture，且不得用 Agent 自己生成的预期值代替 oracle。
