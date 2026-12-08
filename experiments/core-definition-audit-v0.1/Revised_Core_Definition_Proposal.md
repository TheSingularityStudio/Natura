# Revised Core Definition Proposal — v0.1

**状态：** 审查修订草案；不是规范冻结；不视为已批准。

本修订保留旧提案的最小范围，但消除旧版中四类矛盾：
1. 原始 P-006 不被改写。
2. P-010 的类型声明不进入核心。
3. Sort 推荐纯函数式语义，不在来源 List 上制造隐式副作用。
4. `the results` 推荐从核心移除，改为显式绑定。

## RR-1 最小值集合

| 类型 | 规则 |
|---|---|
| Number | IEEE 754 binary64；不区分整数和浮点；整数与浮点都是 Number |
| Text | UTF-8 内容的 Unicode 文本 |
| Boolean | 只有 true、false |
| Nothing | 只有 nothing |
| List<T> | 有序、同类型元素集合 |
| Record | 命名字段集合；字段集合和字段类型由字面量或 CSV Schema 推导 |
| Result<T,E> | ok(value) 或 error(e) |

`Result<T,E>` 是内置特殊构造，不要求完整泛型系统。

## RR-2 Binding

- `Let` 创建绑定，并固定绑定类型；类型可由初始表达式推导。
- `Set` 重赋现有 binding，不能改变绑定类型。
- `Set` 未绑定名称是静态错误。
- 同一作用域重复 `Let` 是静态错误。
- 跨作用域允许浅重影；函数参数和 loop 变量只在其作用域可见。
- `Let` 推荐可变绑定；不可变性不是核心默认承诺。
- 对于结构值，不允许未定义的共享原地修改；数据变换优先返回新绑定。

## RR-3 Sort 与 List

推荐纯变换形式：

```natura
Let sortedAdults be Sort adults by age in ascending order
```

语义：

- `adults` 不被修改。
- `sortedAdults` 是排序后的新 List binding。
- stable sort。
- ascending/descending 为必选方向。
- key 类型只允许已批准的核心标量类型。
- 相同 key 保持输入顺序。
- 源元素相同引用或结构快照不改变原语义。

## RR-4 隐式结果

初始核心不包含 `the results`。

所有多步数据流必须显式命名：

```natura
Let adults be users where age is greater than or equal to 18
Let sortedAdults be Sort adults by age in ascending order
Save sortedAdults to "adults.csv"
```

这是为了避免隐式上下文状态，与四层架构中的“所有操作输入输出必须显式识别”一致。

## RR-5 Null 与 Result

区分：

1. `nothing`
2. absent field
3. empty List
4. missing result
5. execution error

缺失记录字段是 `error(absent_field)`，不是 `nothing`。
空 List 是 `[]`，不是 `nothing`。
missing result 在当前设计中仍 OPEN；不得被自动解释为 empty 或 error。
execution error 使用 `error(e)`。

## RR-6 Result 与 try

- `try <expr>` 是表达式。
- 成功值转为表达式正常值或可被构造为 `ok(value)`，取决于显式规则；推荐保守语义：`try` 返回 `Result<T,E>`。
- `try` 捕获求值产生的 error，返回 `error(e)` 或继续作为正常携带值。
- `is ok` 和 `is error` 是检查操作。
- error 的显式提取规则仍是需要决策的 OPEN 项。
- 未捕获 error 传播到函数或程序边界；不得静默转换为 Nothing。
- 稽核字段、文件、网络、除零等可能失败操作都只能在语义上产生 Result 或显式传播 error。

## RR-7 Permission

- `Require permission` 声明效果。
- 授权不改变表达式值。
- 未授权 effect 在执行前产生 `error(permission_denied)`。
- 权限声明作用域、函数声明继承和调用方完整效果声明仍需批准。
- 程序语义与执行环境授权保持分离。

## RR-8 CSV

核心 CSV读取要求显式 Schema：

```natura
Read users from "users.csv" as { name: Text, age: Number }
```

- 所有字段类型在读取时固定。
- 无法转换为声明类型时产生数据结构 error。
- 不隐式猜测。
- CSV 输出保存文件时保留列顺序和 UTF-8/LF 约定。

## RR-9 Function

- 参数按值传递；函数作用域内参数不可被调用者重新赋值。
- 参数列表可使用逗号分隔。
- `Return expr` 返回 expr。
- 到达函数尾部且无 Return 时返回 `nothing`。
- 函数中未捕获 error 向调用者传播。
- 递归和参数类型声明仍需进一步证据，不进入此修订。

## RR-10 Observable Output

See `Observable_Output_Contract.md`。核心规则包括：

- LF 换行
- UTF-8
- Number 负零、特殊值、整数显示规则
- Text 转义
- nested List/Record/render
- Record 字段顺序
- Result 可观测表示

## RR-11 确定性状态

以下规则仍为 OPEN，不得被旧提案或 Agent 假设补齐：

- missing search 是否 empty/error
- 数值特殊值是否可由源产生
- 递归
- 函数参数的可变/不可变细节
- 函数级权限继承细节
- error value 提取语法
- nullable field

## RR-12 REVISED Issue handling

本修订保留全部 Issue IDs。处理状态摘要：

- 14 个 REQUIRED_FOR_CORE：部分提案需用户决策，不能视为批准。
- 3 个 REQUIRED_FOR_LATER_VERSION：DI-010、DI-011、DI-019。
- 1 个 OPTIONAL：DI-018。
- 0 个 NOT_JUSTIFIED。
- 所有四个 Blocker 的处理状态仍为 PROPOSED 或 OPEN。
