# Revised Decision Requests — v0.1

保留原 DR-1 至 DR-10 的所有编号。所有选项都未经批准。

## DR-1 核心范围

**问题：** P-001 至 P-007 哪些进入核心？

**推荐：** P-001、P-002、P-003、P-004、P-005、P-006、P-007 均作为样本来源，但只有可确定语义的构造进入核心：P-006 需独立合规版本，P-003 需纯变换 Sort，P-005 需调用语法批准。

**复杂度：** 中等。P-008/P-009/P-010 保持 exploratory。

**影响：** 不修改原始十个样本；只建立新的 conformance 候选。

## DR-2 Let/Set

**推荐：** Let 固定绑定类型，Set 只能重赋相同类型。类型可推导，不允许改变类型。

**其他方案：**
- 不限制类型：简单，但损害静态验证。
- 静态不可变 binding：更安全，但 P-004 必须改写。

**维护成本：** 固定类型最高可静态验证；类型推导规则必须清晰。

## DR-3 Null 模型

**推荐：** 保留 nothing、absent field、empty List、missing result、execution error 五态区分。

**关键：** missing result 保持 OPEN，不能批准为 empty/error 单一默认。

**影响：** P-007 可进入部分合规；P-008 不进入。

## DR-4 Result/try/permission

**推荐：** Result 与 try 为初始核心候选；try 是表达式；error 可向函数和程序传播；permission 在 effect 前检查。

**必须同时批准：**
- error 提取语法
- missing search
- function boundary
- program exit code

**其他方案：** exception 会让 SM 隐藏控制流，维护成本更高；旧式 sentinel 会丧失明确性。

**重大问题：** 若不批准提取规则，就不能声称用户可处理 error 值，仍只能捕获/检查分支。

## DR-5 Number 与输出

**推荐：** binary64、最短 round-trip、整数省略 `.0`、负零输出 `0`、特殊值不能进入普通成功值。

**代价：** 不依赖传统语言浮点文本格式能完全一致；需要独立输出 conformance 测试。

## DR-6 Sort

**推荐修订：** pure transform，不是 in-place statement。

```natura
Let sortedAdults be Sort adults by age in ascending order
```

**替代方案：**
- in-place：保持 P-003 但制造副作用和别名；
- expression with explicit pure result：推荐；
- both：拒绝，语法不唯一。

**对 SM：** 显式 operation(input, key, direction, result, stable=true, mutates=false)。

## DR-7 the results

**推荐修订：** 不进入核心，改为显式结果 binding。

**理由：** 隐式上下文违反显式数据流，两个中间结果可能被混淆，原生编译器难以复用。

**替代方案：**
- 限定性历史绑定：维护成本高；
- pipeline operator：新增语法和控制流；需独立需求。

## DR-8 P-010 类型声明

**推荐：** 原始 P-010 保留 exploratory。去掉 `Define a type` 后，可把过滤与循环部分作为独立 conformance 倩候选。

**替代方案：**
- 立即采用 Record type declarations：新增语法和静态类型系统；
- 在值上支持行内字段类型：仍属于结构化类型，证据不足。

**结论：** 不建议在本核心批准任何自定义类型。

## DR-9 函数调用语法

**推荐：** 保留现有样本中的 `name from arg` 作为最小语法候选，但要求一个无歧义 parse 规则：`Define` 后带冒号只用于定义。

**替代方案：**
- 使用 parentheses：更传统、低歧义，代价是修改 P-005；
- 强制 `Call` 前缀：冗余。

**结论：** 当前证据足以批准只一种调用形式，但需用户选择。

## DR-10 P-006 CSV

**推荐修订：** 原始 P-006 不修改；建立独立合规版本，显式 Schema 和显式中间 binding。

**替代方案：**
- 隐式字段类型：违背无猜测原则；
- 全部按 Text + 显式转换：可更简单，但增加转换语法；
- 自动推导并报告：依赖 Agent，不适合原生编译器。

**结论：** 推荐显式 CSV Schema。
