# Semantic Consistency Report — Audit v0.1

**状态：** 修订审查，不是规范冻结。

## 1. Result<T,E> 与 try

### 推荐语义

- `Result<T,E>` 是内置封装类型，不是普通 Python 异常替代品。
- 构造：
  - `ok(value)` 创建 `Result<T, E>`。
  - `error(e)` 创建 `Result<T, E>`。
- `try` 是表达式：`try <expression>` 捕获表达式求值产生的单个 error 并转为可观察值。
- 推荐更精确地理解为：
  - 普通表达式求值产生值或终止于 `error(e)`。
  - `try expr` 不解除所有函数调用形成的执行上下文；它只把当前表达式中的 error 转换为 `Result<T,E>`。
  - 对 `try expr` 内部已捕获的 error，使用 `is ok` / `is error` 检查。

未捕获 error 从异常点向外传播：表达式 → 当前块 → 函数调用边界 → 调用者块 → 程序边界。不得在中间静默转换。

### 提取错误值

当前证据不足以批准完整错误模式匹配。为避免隐式行为，初始核心只允许：

```text
If result is error:
    ...
If result is ok:
    ...
```

但需要一个明确的 error 值提取规则才能完成处理，例如 `error value` 作为后续表达式。旧提案只说 `is error`，没有给出提取规则，不能成为确定性语义。

推荐新增一个后续决策：在核心中定义固定的 `errorValue` 提取操作；若不批准该操作，未捕获或未检查的 error 只能显示，不能读取内容。

### 函数边界

- 函数参数求值如遇 error，不进入函数体。
- 函数体可使用 `try` 捕获内部错误。
- `Return expr` 遇到 error 时传播该 error，不自动包装成普通 `Nothing`。
- 若函数未执行 `Return`，只能按函数签约返回 `Nothing`；这是一个独立规则，不得与 error 混合。
- 返回的 `Result<T,E>` 是普通返回值，不会被编译器再次自动解包。

### 程序边界

- 未捕获 error 只报告一次。
- 运行状态为失败。
- 正常退出码为 0；未捕获执行错误的退出码为非零。
- 具体退出码数值仍需用户批准。

### 字段访问失败

字段访问必须返回 `Result<RecordField, E>` 的语义还是直接表达式 error？为保持一致性，推荐：字段访问是内置可能失败操作，失败产生 `error(absent_field)`；成功产生字段值。这样 R25 与 R27 可合并为一种传播机制。

`r.email is nothing` 在 `r.email` 成功且值为 Nothing 时为真；若字段不存在，则先传播 absent_field，不再对结果做 `is nothing`。

## 2. List 与 Sort

推荐采用纯数据变换：

- `Let b be Sort a by age in ascending order`
- 源 binding `a` 保持不变。
- 新 binding `b` 是独立的可排序副本。
- 不修改 `a`；不形成隐式别名。

原因：纯变换更容易验证、可追溯、也与 `Filter` 的纯语义一致。原始 P-003 使用命令式 Sort，但只有历史语义，不能自动升级为规范。

### 复制与别名

修订提案：

- 值绑定 `Let` 创建绑定；绑定可重新赋值。
- `List` 和 `Record` 为结构值。
- 默认按不可变快照语义传递给纯数据变换。
- 不允许 Sort 直接修改列表参数或来源 binding。
- 可变状态只通过 `Set`，并且不得借助共享 List 别名制造无结构化记录的副作用。

这里仍需决策：当前类型规则是否允许单独改变结构化值。为减少复杂度，推荐禁止通过记录或列表进行未命名原地修改；所有可变性集中在 binding。

### Sort 细节

- 类型必须支持排序键。
- 初始核心只批准 Number/Text/Boolean 的比较；Record/List 不作为排序键。
- ascending 或 descending 为必选方向。
- Sort stable：相同键保留输入顺序。
- key 求值只读；每个元素一次。
- 键类型不一致是语义或静态类型错误，不进行隐式转换。

### Semantic Representation

Sort 节点应明确：

```text
kind: transform
transform: sort
input_binding: a
key: field(age)
direction: ascending
result_binding: b
preserves_source: true
stable: true
```

不允许表达为裸 statement plus hidden mutation。

## 3. 隐式上下文 `the results`

结论：不推荐进入核心。

冲突：

- 它增加隐式上下文状态。
- SM 中无法可靠区分上一条语句、上一条结果或下一条执行目标。
- 与原始架构的显式数据流原则冲突。
- P-006/P-009 的可读性收益不足以抵消歧义成本。

推荐显式中间命名：

```natura
Let users be Read "users.csv"
Let adults be users where age is greater than or equal to 18
Let sortedAdults be Sort adults by age in descending order
Save sortedAdults to "adults.csv"
```

源 P-006 不修改；上例是独立合规候选。P-009 仍因分组聚合 defer。

## 4. 类型与赋值

推荐：

- `Let` 在首次绑定时固定其静态类型。
- `Set` 不允许改变类型。
- `List<T>` 只接受与 T 相同类型的元素。
- Record 是结构类型候选：初始只允许内联类型推导，不允许声明名类型。
- `Result<T,E>` 是特殊内置泛型构造；不引入完整泛型语法。
- `nothing` 不可赋值给任意类型；不允许存在值即为 Other。
- 如果字段允许没有值，必须使用显式类型或运行时值设计，但这超出 P-007 的现有证据。

CSV schema 的字段类型兼容该核心；例如：

```natura
Read users from "users.csv" as { name: Text, age: Number }
```

CSV 读取过程中若字符串不能转换为声明类型，应产生数据结构错误，而不是自动猜测。

## 5. 函数

推荐固定规则：

- 参数按值传递。
- 参数绑定为函数作用域内不可被调用者重新赋值的局部值。
- 参数与返回类型可由调用处推导，但递归函数需要显式返回约定才能静态检查。
- 递归不依赖现有样本，且不得默认开放；初始版本标记 OPEN。
- 无 Return 的函数返回 `nothing`，与返回 `error(e)` 分离。
- 函数参数可接受 List/Record 快照；禁止裸别名副作用。

## 6. Permission

推荐：

- permission 声明是静态效果声明，不是运行时函数调用。
- 声明作用域：
  - 文件级声明适用于整个程序；
  - 函数级声明可在函数定义中声明；
  - 调用者如未声明全部效果，语义校验失败。
- 执行前检查；未授权时生成 `error(permission_denied)`。
- 未捕获 permission error 按普通 Result error 传播到程序边界。

旧提案未说明声明位置，当前修订将其列为待批准核心决策。

## 7. R36 与 OPEN 项

R36 “不得静默猜测”与所有 OPEN 项不冲突：OPEN 项只表示提案未形成可批准规则，合法执行时必须拒绝或保持未纳入核心。

不得把以下项视为已决：

- missing search 结果是 empty list 还是 error
- numeric special values 的输入边界
- function pass-by-reference
- recursion
- explicit error extraction
- nullable fields

这些项只能标记为不支持或 OPEN，不能由 Agent 任意填充。
