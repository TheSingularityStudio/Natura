# Natura 1.0 Core Semantic Proposal — Integrated Candidate

**状态：** Proposed only；供 DR 决策，不是冻结规范。此文件整合审查结论，不能覆盖旧提案。

## 1. 边界与架构

Natura 是 Vibe Coding 时代 AI 提示词与传统代码之间的桥梁：人类可读、可写，机器可确定解析，语义不绑定 Agent/模型，Agent 仅分析、转换、验证而不创设语义，目标代码运行不依赖 AI。未定义、不支持或歧义程序必须报告并停止。

保留四层：

1. **Natura Language**：有限源语言。
2. **Natura Protocol**：语法、类型、求值、效果、错误和观察契约。
3. **Agent Toolchain**：解析、静态验证、SM、代码生成和报告。
4. **Execution Environment**：输入、输出、授权、运行时错误和进程状态。

Agent 不能以“合理猜测”补充语言规则；运行环境授权不能被静态声明替代。Core 只纳入明确可验证的表达式、绑定、控制流、函数、List/Record、Filter、Sort、Show、CSV 和 permission 声明。分组、聚合、网络、用户类型、模块等按 Issue Matrix 拒绝或延期。

## 2. 求值模型

表达式唯一求值结果为以下二者之一：

```text
Completion<T> =
    Value(T)
  | EvaluationError(ErrorValue)
```

`EvaluationError` 不是普通 Natura 值，也不是 `Result.error` 节点。它包含确定的错误码及结构化诊断数据。表达式错误按求值栈向外传播：当前表达式 → 当前块/控制流 → 函数调用者 → 程序边界。无中间层可把它静默变成 Nothing 或空集合。

操作数从左到右求值；出现 EvaluationError 后，剩余表达式不求值。函数调用参数先按从左到右求值；任一参数错误时函数体不执行。

## 3. Result 值与异常完成分离

- `Result<T,E>` 是普通 tagged value：`ok(v)` 与 `error(e)` 都产生 `Value(Result(...))`。
- 构造器参数本身若求值失败，外层求值结果是 `EvaluationError`，不构造 Result。
- Result 可绑定、传参、返回、嵌套和 Show；函数返回 Result 不自动解包。
- `try expr` 捕获表达式求值动态范围内的 EvaluationError（包括被调用函数传播出的错误）：成功求值 `v` 返回普通值 `ok(v)`，错误 `e` 转为普通值 `error(errorSnapshot)`。Snapshot 是有序 Record `{code: Text, context: List<{name: Text, value: Text}>}`。若 `v` 本身是 Result，结果是 `ok(v)`，即允许嵌套 Result。
- `try` 只捕获 EvaluationError，不解包或检查已经正常返回的 Result。
- 未捕获 EvaluationError 在程序边界报告一次、运行失败并返回非零退出状态。候选退出码为 1，准确数值仍需 DR-4/DR-1 批准；成功退出码为 0。
- 展示 `error(e)` 普通 Result 是成功显示；未捕获 EvaluationError 则是失败执行。两者状态不同。

## 4. 类型、Record 和字段访问

- 内置标量：Number、Text、Boolean、Nothing；复合：List<T>、有序结构 Record、特殊 Result<T,E>。
- 类型由字面量/表达式推导；不引入完整用户泛型、联合类型、子类型、隐式数值转换。
- Record 字段名唯一，字段顺序是值的一部分并可观察。结构类型由字段及其类型（按出现顺序）决定。
- 字段访问仅对 Record 中存在字段有效；缺失字段产生 `EvaluationError(absent_field)`，含记录来源/字段名。字段值为 Nothing 是正常值，`is nothing` 可判真。
- 无 nullable field、Optional、开放结构兜底或隐式 `Nothing` 合并。未声明/不匹配字段在静态检查或严格输入边界失败。

## 5. Binding 与函数

- Let 在当前作用域首次建立绑定并推导固定类型；同作用域重名静态错误。
- Set 只重绑定当前可见的已存在 binding，右值类型必须与绑定类型一致；未绑定/类型不符为静态错误。
- 嵌套块可 shadow 外层 binding；参数及 loop iterator 是函数/循环局部 binding。函数局部 Set 不改变调用方 binding。
- 无结构内原地修改操作。List/Record 逻辑值语义；物理共享可实现，但任何 binding 更新不能改变另一 binding 所观察到的值。
- 函数参数按值传递；核心没有按引用参数。函数和变量共用一个顶层名称空间；同名定义是静态重复绑定错误。`name(...)` 只在调用语法位置表示函数调用。
- Function 未执行任何 Return 时返回 Nothing。出现 Return 的函数必须在所有可达退出路径返回兼容类型；不一致或部分 fall-through 静态拒绝。此控制流检查需进入正式语法/静态类型契约。
- 函数错误传播为调用表达式的 EvaluationError；普通 Result 返回保持普通值。

## 6. Nothing 与空集合

- `nothing` 是仅有一个值的独立 Nothing 类型；`Let n be nothing` 可建立 Nothing binding，Set 只能赋同类型 Nothing。
- 不允许 Nothing 作为通用 List 元素、普通函数参数、自动占位、Text nullable 值或 Result 以外的泛型占位。
- `List<Nothing>` 不允许。无上下文的 `[]` 因元素类型无法推导而拒绝；在预期 `List<T>` 已确定时，空 List 可使用该 T。
- Record 字段可由显式 literal 推导为确切 Nothing 类型，但不能因此接受其他类型；这不是 nullable 声明。异构字段类型 Record 集合不统一。
- “没有搜索结果”由各操作专属契约定义；未定义时相关操作不属于核心/必须拒绝，不能自动返回 `[]`、Nothing 或错误。

## 7. Filter、Sort 和集合

- `list where condition` 产生新 List，保留原顺序和来源值；条件作用域的 `it` 仅代表当前元素，未声明字段触发 absent_field。
- Sort 必须是纯表达式：`Sort source by key in ascending order` 或 `... descending order`。赋值由调用点显式命名，如 `Let sorted be Sort source by age in ascending order`。
- Sort 记录 source、key、direction、result binding、`stable=true`、`mutates=false`。来源 binding 不变。
- key 每个元素恰好求值一次，先形成键，再执行比较；键错误传播。键静态类型须为一致的 Number、Text 或 Boolean；不做隐式转换。相等键按输入顺序稳定排列。
- 排序比较：Number 按有限 binary64 数值顺序（-0 与 +0 相等）；Text 按 Unicode scalar value 字典序，不做 locale collation 或 normalization；Boolean 中 false < true。descending 反转严格次序但仍保留相等 key 的输入相对顺序。
- 结构值相等、数字特殊值的比较/排序不扩展核心；来源不支持的输入拒绝。
- Count 对 List 返回 Number。

### 7.1 比较与 Boolean

大小比较只接受 Number；`is equal to`/`is not equal to` 只接受同类型 Number、Text、Boolean、Nothing，跨类型及 List/Record/Result 相等比较拒绝。`is nothing` 仅检查 Nothing；`is ok`/`is error` 仅检查 Result。Boolean 运算要求 Boolean，按左到右短路；候选优先级 `not` > comparison > `and` > `or`，算术 precedence 依旧由完整 grammar 明确。

## 8. `is ok` / `is error` 与提取

- 两个检查仅接受静态 Result 类型，否则静态错误。
- `If r is error:` 的 then 分支将 `r` 缩小为 error variant；else 分支缩小为 ok variant。`If r is ok:` 对称处理。分支结束即恢复声明类型。
- `error value of r` 仅在支配该引用的 `is error` 分支中合法；`success value of r` 仅在 `is ok` 分支中合法。未检查处、相反分支、检查后别名失去支配关系时拒绝。
- 不引入完整模式匹配。测试、提取及类型缩小是固定操作；错误/成功 payload 不被自动解包。
- `try` 捕获时 error payload 是上述普通 errorSnapshot Record；其他 `error(e)` 的 payload 为 e。已构造 Result variant 的 payload 类型必须推导；未构造 variant 的 payload 可内部未定，但不得用作普通值或提取。不得将未定型当作 Any。

## 9. Permission 与效果

效果集合在函数图上静态传播：直接效果并集所有被调用函数的传递效果；递归在 1.0 被拒绝，因此效果闭包有限。函数/调用方/文件级声明必须覆盖传递的 capability-gated permissions；缺失声明是静态错误，不是 permission_denied。`stdout_write` 仍记录为 Effect，但本候选视为协议保证的 ambient effect，无需声明或授权；文件读写需显式声明并运行时授权。

执行环境在首次相关 effect 发生前核对实际授权；授权缺失生成 EvaluationError(permission_denied)，效果不得执行。静态通过不代表已授权；运行时拒绝不能由 try 绕过授权：try 可捕获错误继续做纯计算，但同一权限未获授权，后续相关 effect 仍拒绝。详细见 Permission 合同。

## 10. CSV 与 I/O

只接受 `Read name from "path" as { field: Type, ... }` 与 `Save value to "path" as { field: Type, ... }` 显式 Schema。CSV header 与 Schema 字段名及字段集合严格相等；Schema 顺序决定 Record/输出列顺序。缺字段、多字段、重复 header、行宽错误、无效 UTF-8 或转换失败均失败，不猜类型。空 Text cell 是空 Text，不是 Nothing；Number/Boolean 空 cell 转换失败。File read/write 要求权限。

本候选固定 UTF-8、LF、CSV 双引号转义、行号一基（header 为 1，首条数据为 2），并给出缺文件、Schema、转换的区分错误。完整规则见 CSV 合同。

## 11. Observable Output

内部 Number 运算与输出渲染分离。十进制 Number literal 转成最近 binary64；加减乘除每一步按 IEEE-754 binary64 roundTiesToEven。除以正/负零为 `division_by_zero`；任何非有限计算结果为 `non_finite_number`，不作为普通 Number 成功值。Number 比较使用有限数值顺序，-0 与 +0 相等。Text 是 UTF-8 源解码后的 Unicode scalar sequence，不作 normalization。

Number renderer 候选使用最短 round-trip significant digits；`-0` 显示 `0`；当绝对值在 `[1e-6, 1e21)` 时用普通十进制，其余用科学记数；指数使用小写 `e`、正指数带 `+`、不补前导零；有限整数不带 `.0`。这规定显著位数和格式阈值，而非依赖目标语言默认格式。

规范值显示候选：

| 值 | 格式 |
|---|---|
| Number | 上述 canonical decimal |
| Text（Show 顶层） | 原始 Unicode 内容 UTF-8 |
| Boolean / Nothing | `true` / `false` / `nothing` |
| List | `[` + 元素以 `, ` 分隔 + `]` |
| Record | `{ ` + 按字段顺序 `name: value` 以 `, ` 分隔 + ` }`；空 Record 为 `{}` |
| Result | `ok(<value>)` 或 `error(<value>)` |

容器中的 Text 用双引号；`\\`, `\"`, `\n`, `\r`, `\t` 分别转义，其余 U+0000–U+001F 用小写 `\u00xx`。Record 保持字面量/Schema 次序；List 保持元素次序。Show 每次追加一个 LF 字节 0A，输出流编码 UTF-8。顶层 Text 中嵌入的 LF/CR 是数据字符，不会被重新规范化；除 Show 追加的终止符外，原字符按内容写出。

## 12. 不支持/延期项的拒绝方式

递归、nullable、pass-by-reference、NaN/Infinity 字面量输入、missing-search 默认值、Group/Aggregate、自定义类型、modules/imports、网络 I/O 不在核心。NaN/Infinity token 保留为明确拒绝的特殊数字词素，不作为普通标识符。遇到这些语法/语义，Parser/Validator 必须报告 `unsupported_construct` 或具体静态错误，给源位置和所需决定；不得降级、模拟或静默接受。

本节每条均为候选，不会因写入提案而自动成为 Approved。
