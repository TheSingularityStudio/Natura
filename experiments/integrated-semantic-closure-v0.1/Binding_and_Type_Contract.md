# Binding, Type, Value and Function Contract

**状态：** Proposed；DR-2/DR-3 与 DR-1 待批准。

## 1. Binding

| 语句 | 候选规则 |
|---|---|
| `Let x be e` | e 成功求值后在当前作用域新建 x；推导并固定静态类型。 |
| `Set x to e` | x 必须在当前可见作用域绑定；e 的静态类型必须与 x 完全一致；只重绑定，不改变其他 binding。 |
| 重复 Let | 同作用域重复声明为静态错误。 |
| Shadowing | 嵌套块可遮蔽外层；退出块后外层 binding 恢复可见。 |
| 函数参数 | 函数局部 binding，函数体内 Set 不影响调用方。 |
| Loop variable | 每轮赋予当前元素值，只在循环体可见；不能在外层读取。 |

类型转换不隐式执行；即使值可无损转换，也须有核心定义的显式转换操作，否则拒绝。

## 2. 类型推导与结构

- Number、Text、Boolean、Nothing 为标量；List<T> 元素同类型；Record 是有序结构值；Result<T,E> 是内置特殊封装，不代表完整泛型系统。
- List 中的 Record 必须具有相同字段集合、字段类型及字段顺序；异构 shape/field type 的列表拒绝。字段顺序也决定输出顺序。
- Record 字段访问在静态已知缺失时可静态拒绝；运行时数据来源导致缺失时产生 EvaluationError(absent_field)。
- 没有 Any、union、nullable、隐式字段补齐或行类型开放。

## 3. Nothing

`nothing` 是仅有一个值的独立类型，而不是“任何类型均可缺失”的空指针。

| 用法 | 候选 |
|---|---|
| `Let n be nothing` | 合法，n 类型是 Nothing。 |
| 对 Nothing binding 执行 `Set n to nothing` | 合法。 |
| 对 Nothing binding Set Text/Number | 静态类型错误。 |
| `List<Nothing>` / `[nothing]` | 不允许；Nothing 不是通用集合元素/占位。 |
| 无上下文 `Let xs be []` | 拒绝，无法推导元素类型；已知 List<T> 上下文中的空 List 合法。 |
| Record literal `{x: nothing}` | x 推导为确切 Nothing 字段；只接受 nothing，不 nullable。 |
| Record 类型字段声明为 Nothing | 1.0 不提供自定义类型声明或字段类型声明；Schema 不接受 Nothing。 |
| 函数普通参数 Nothing | 不支持；调用点静态拒绝 Nothing 参数。 |
| 函数无 Return | 返回 Nothing；可作为结果值，但不能转成任意类型。 |

这保留单独 Nothing 值，同时避免把 Nothing 当成可填充任意缺值的 placeholder。

## 4. 空、缺失与错误

- 空 List 是长度为 0 的 `List<T>`，需要 T 可确定。
- 空 Text 是长度为 0 的 Text；不等于 Nothing。
- absent field 是 EvaluationError(absent_field)；不等于 Nothing。
- missing search 没有全局默认值；未在操作契约规定的 Search 不支持/拒绝。
- 执行失败是 EvaluationError；Result.error 是普通值。
- nullable fields 完全不在 1.0；不能用 `nothing` 值偷偷实现 nullable。

## 5. List / Record 逻辑值语义

List 和 Record 具有结构值语义。赋值、传参和返回在可观察上表现为值；共享物理存储或 copy-on-write 属实现细节。核心没有 `list[index] = ...`、`record.field = ...` 等内部变更操作。`Set binding to newValue` 仅改变该 binding 的引用/值，不可影响其它 binding 的观察结果。

例：`Let b be a` 后 `Set b to [9]` 不改变 a。无论实现采用深复制、持久化结构或共享不可变存储，行为必须相同。

## 6. 函数

- 核心候选保留 `Define f from x, y:` 定义结构，但调用建议改 `f(x, y)`，避免定义/调用 token 形状碰撞。
- 形参按值传递；List/Record 也按逻辑值传递。没有 pass-by-reference 或可观察共享修改。
- 函数返回普通值；返回 Result 时不自动解包；EvaluationError 按调用传播。
- 函数体没有任何 Return 时，函数值为 Nothing。
- 有 Return 的函数必须所有可达退出路径 Return，且 Return 类型一致。混合 fall-through 和有值 Return 静态拒绝。
- 递归不支持；自调用为 unsupported/static error。该限制也使 effect set 可以用有限调用图闭包计算。
- 函数参数类型由调用点推导；如果一个函数多次调用推导出不兼容参数类型，则程序静态错误。Result 是唯一可保留尚未构造另一 variant payload 类型的内置类型；不能把该未知类型当作通用 Any 使用。

## 7. 类型缩小与 alias

`is ok`/`is error` 只缩小被检查的 Result binding，且只在对应分支中生效。把值复制到另一 binding 不自动继承分支事实；本候选禁止依靠未定义 alias 分析。若想提取，直接检查并提取同一 binding；Set 后事实失效。

## 8. 明确不引入的类型复杂度

不引入通用泛型语法、用户定义类型、nullable/optional/union、隐式 Any、结构子类型、可变集合 alias、按引用参数或完整模式匹配。Result 是唯一特殊泛型构造；每个已构造 variant 的 payload 类型须局部推导，未构造 variant 的类型可以保持内部未定但不得用于值操作或 extraction。
