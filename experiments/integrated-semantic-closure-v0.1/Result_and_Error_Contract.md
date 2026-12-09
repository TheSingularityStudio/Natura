# Result and Evaluation Error Contract

**状态：** Proposed；DR-4 待批准。

## 1. 两种不同的语义对象

```text
Value(Result.ok(v))       普通 Result 值
Value(Result.error(e))    普通 Result 值
EvaluationError(e)        求值控制状态，不是普通 Natura 值
```

不得把 `Result.error` 表示为异常/求值错误，也不得把 EvaluationError 编码为某个普通 Result 然后继续执行。调用、字段访问、算术、I/O 和权限检查可以产生 EvaluationError；Result 构造器只产生普通值。

## 2. 构造与函数返回

- `ok(value)` 和 `error(e)` 是普通值构造器；它们的参数按普通求值顺序求值。
- `Let r be error("bad")` 正常完成，`r` 是普通 Result.error 值；程序未失败。
- `Return r` 返回普通 Result；函数调用者接收到 Result，不自动解包。
- 构造器产生带 variant tag 的内置 Result 值。`ok(v)` 推导成功 payload 类型为 type(v)，`error(e)` 推导错误 payload 类型为 type(e)；未构造的另一 variant 可保留内部未定类型，不允许把该未知类型用于普通值运算。该规则只针对 Result 的两个 payload，不开放通用泛型或 `Any`。
- 在已检查的 variant 分支内，只有该 variant 实际 payload 类型可确定时才允许 extraction；未知 payload 类型的 extraction 为静态错误。
- Result 可以嵌套、传参、存储和显示。若 `x` 已是 Result，`try x` 的成功值为 `ok(x)`，不是 `x`。
- Result payload 类型来自已构造 variant；例如 `Let r be ok(3)` 可确认为 Result 的 ok(Number) variant，未构造的 error payload 类型不阻止它作为普通值传递或显示。跨分支合并若无法确定某 payload 类型，则对应提取静态拒绝。

## 3. Evaluation Error 传播

求值遇错时，当前表达式终止；错误沿外围表达式、块及函数调用边界传播。参数错误时函数体不运行；函数 Return 上的错误也传播。只有最近词法/动态包围该求值的 `try` 会捕获；没有 `try` 时传播至程序边界。

最小错误集合候选：

| 错误码 | 触发时机 |
|---|---|
| `division_by_zero` | 除数为 +0 或 -0 |
| `non_finite_number` | 运算产生 NaN 或无穷 |
| `absent_field` | Record 中无被访问字段 |
| `permission_denied` | 执行环境在 effect 前拒绝授权 |
| `file_not_found` | 输入文件不存在 |
| `csv_schema_error` | header/行结构不匹配 |
| `csv_conversion_error` | 字段无法解析为 Schema 类型 |
| `csv_encoding_error` | 输入不是有效 UTF-8 或含 BOM |
| `csv_line_ending_error` | CSV 记录使用 CRLF 或单独 CR |
| `csv_syntax_error` | quote/字段语法不合法 |
| `io_error` | 其余确定可诊断的文件系统错误 |

EvaluationError 节点含稳定 code 与相关上下文；不把宿主语言异常文本作为协议输出。`try` 将该求值状态快照成普通 Result.error 的 payload Record：`{code: Text, context: List<{name: Text, value: Text}>}`。context entries 按错误码定义顺序排列；value 是确定的规范文本值。捕获后，SM 中原 EvaluationError 控制状态终止，ResultValue 节点持有普通 Record payload，两种节点不可合并。

## 4. `try`

```natura
Let caught be try expression
```

语义：

```text
Value(v)            -> Value(ok(v))
EvaluationError(e)  -> Value(error({code: e.code, context: e.context}))
```

`expression` 的求值上下文包含函数调用；被调用函数传播来的 EvaluationError 会被该 `try` 捕获。正常返回 Result 的函数调用不产生 EvaluationError，因此 `try` 会把 Result 包在外层 ok 中。try 捕获 permission_denied 不会改变 Environment 的授权集。

没有 on-error 子句，也没有异常 catch 语法。

## 5. Result 检查和提取

- `r is ok` / `r is error` 要求 r 的静态类型是 Result<T,E>，否则静态错误；它们是 Boolean 检查，不解包 payload。
- 在 `If r is error:` then 分支，r 被缩小为 error variant；该分支内允许 `error value of r`。
- 在 `If r is ok:` then 分支，r 被缩小为 ok variant；该分支内允许 `success value of r`。
- `If r is error:` 的 Otherwise 分支视作 ok；`If r is ok:` 的 Otherwise 分支视作 error。分支结束恢复原类型。
- 未检查的 extraction、错误分支中 success extraction、success 分支中 error extraction、或脱离支配分支后的提取均为静态错误。
- 类型缩小不传播到对 `r` 重新 Set 的路径；Set 后必须重新检查。
- 不引入完整模式匹配、自动解包、`on error`、`unwrap` 或默认 payload。

最小用法：

```natura
Let r be try readOne()
If r is error:
    Show error value of r
Otherwise:
    Show success value of r
```

## 6. 函数、程序边界与权限

函数体 EvaluationError 直接传播至调用点；普通 Result 返回保持普通值。程序边界未捕获错误仅报告一次至 stderr，候选精确字节为 `NaturaError: <code>\n`，上下文通过 Execution Environment 的结构化执行结果提供，不写入 stdout；状态失败、退出码非零（候选 1，准确码须批准）。成功为 0。

try 可以捕获 permission_denied 并走错误分支，但这不绕过静态效果检查或运行时授权。尝试再次执行同一未授权 effect 仍产生 permission_denied，effect 不发生。

## 7. Semantic Representation 最低要求

普通 Result 与求值错误必须分开建模。例如：

```json
{ "kind": "result_value", "variant": "error", "payload": { "kind": "record_value", "fields": { "code": "bad", "context": [] } } }
```

与：

```json
{ "kind": "evaluation_error", "code": "absent_field", "context": [{ "name": "field", "value": "email" }] }
```

`try` 节点需记录捕获边界、表达式、成功包装策略和错误包装策略；函数调用需记录其传播 EvaluationError 的控制边。此示例表达候选信息结构，不是冻结 JSON Schema。
