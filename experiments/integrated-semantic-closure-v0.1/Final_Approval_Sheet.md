# Natura 1.0 — Final Approval Sheet (Decision Draft)

**本表不是批准记录。** 所有原有 DR 编号保留；每项当前状态均为 Proposed，需用户明确批准、改选或拒绝。未答复不自动视为接受。

## DR-1 — 最小核心范围

- **原问题：** 哪些构造进入 1.0，P-001…P-007 是范围还是样本约束？
- **原推荐：** 纳入足以支撑 P-001…P-007 的确定子集；P-008…P-010 exploratory。
- **本轮审查结果：** 支持小核心；不保证所有原样本原样合规。P-003 Sort、P-005 调用、P-006 Schema、P-007 异构 Nothing 字段需要独立合规版本。Group/API/用户类型不进核心。
- **推荐状态：** Proposed，待审批。
- **需要用户批准：** 是。
- **规则/测试：** Core §1/12；SC-R-13…20。
- **兼容性：** 原始十个样本不修改；有样本不能直接作为 conformance source。

## DR-2 — Let / Set

- **原问题：** Let 是 mutable/immutable？Set 是否重绑定？
- **原推荐：** Let 建立 mutable binding；Set 重绑定已存在 binding；同作用域重复 Let 和未绑定 Set 静态错误。
- **本轮审查结果：** 采纳其固定类型变体：Let 推导固定类型，Set 仅赋同型值；可变性仅发生在 binding，不原地修改结构。
- **推荐状态：** Proposed，待审批；原始 Design Issues 的“immutable Let + Set mutable existing Let”文本自相矛盾，不采为规范。
- **需要用户批准：** 是。
- **规则/测试：** Binding §1；SC-R-11/12。
- **兼容性：** P-004 可按候选工作；旧样本不变。

## DR-3 — Null / Nothing 模型

- **原问题：** 如何区分 Nothing、absent field、empty List、missing search、execution error？
- **原推荐：** Nothing 独立值；absent field 是错误；empty collection 是 List；missing search 留 OPEN。
- **本轮审查结果：** 建议独立 Nothing、无 nullable/union；absent_field 为 EvaluationError；空 List 需明确 T；missing search 不设全局默认，未定义操作拒绝。
- **推荐状态：** Proposed，待审批。
- **需要用户批准：** 是。
- **规则/测试：** Binding §3/4；SC-R-09/10/21/22/25/26。
- **兼容性：** 原 P-007 的 `[Text, Nothing]` email 字段不满足同质结构 List 类型；需独立兼容候选，不修改原样本。

## DR-4 — Result / try / Permission

- **原问题：** 如何区分 Result 值与运行求值错误，如何传播/捕获，权限如何声明和授权？
- **原推荐：** Result<T,E>、ok/error、try、is ok/error、Require permission，授权由环境负责。
- **本轮审查结果：** try 只捕获 EvaluationError，不解包普通 Result；成功包装 ok，错误包装 errorSnapshot Record；可产生嵌套 Result；函数 Result 保持普通值；权限 denied 是 EvaluationError，catch 不授权。采用静态效果闭包 + runtime grant 两阶段。Show 的 stdout_write 仍记为 effect，但建议是协议保证的 ambient effect，不要求声明或授权；文件权限仍需声明/授权。
- **推荐状态：** Proposed，待审批。候选仅允许 Result 两个 variant 的局部 payload 推导，未构造 variant 可保留内部未知型且不能用于普通操作；正式 SM 序列化仍需明确。
- **需要用户批准：** 是。
- **规则/测试：** Result Contract；Permission Contract；SC-R-01…08、14/15。
- **兼容性：** 与旧 Semantic Contract §5 “try 解包 Result”以及 §7.2 “stdout_write capability”冲突；以本轮建议作为决策候选，不宣称覆盖旧文档。

## DR-5 — Number 与 Observable Output

- **原问题：** Number 和输出格式是什么？
- **原推荐：** IEEE-754 binary64、最短 round-trip、整数省略 `.0`。
- **本轮审查结果：** 接受为候选内部值规则；增加负零 `0`、非有限值不得进入成功值、确定指数格式、Text 顶层/容器内的不同渲染和 UTF-8/LF。
- **推荐状态：** Proposed，待审批。
- **需要用户批准：** 是。
- **规则/测试：** Core §11；Semantic Closure Tests §3。
- **兼容性：** P-001/P-005 的 `324`、`180` 与候选格式相符；依赖实现使用同一 canonical formatter。

## DR-6 — Sort

- **原问题：** 原地 Sort 还是返回新 List？
- **原推荐：** 修订后推荐 pure transform。
- **本轮审查结果：** 唯一候选：显式目标 binding、源不变、稳定、key 每元素一次、键限 Number/Text/Boolean、方向必写。
- **推荐状态：** Proposed，待审批。
- **需要用户批准：** 是。
- **规则/测试：** Core §7；SC-R-13/24。
- **兼容性：** 与旧 Semantic Contract §6.2/旧 DR-6 in-place 相反；P-003/P-006 源不改，需单独合规写法。

## DR-7 — 移除 `the results`

- **原问题：** 是否保留 anaphoric implicit binding？
- **原推荐：** 旧版留历史绑定；修订版推荐显式命名。
- **本轮审查结果：** 不进核心；每个 Filter/Sort/Save 数据依赖显式绑定。
- **推荐状态：** Proposed，待审批。
- **需要用户批准：** 是。
- **规则/测试：** Core §1/7；显式 CSV 流测试。
- **兼容性：** 原 P-006 保持 exploratory；独立版本用 `Let adults...`。

## DR-8 — 自定义类型

- **原问题：** P-010 `Define a type` 是否进核心？
- **原推荐：** 延期用户定义类型，原样本保持历史。
- **本轮审查结果：** 采纳延期；Record 仅为结构值，不增加声明类型系统。
- **推荐状态：** Proposed，待审批。
- **需要用户批准：** 是。
- **规则/测试：** Core §12；DI-011 unsupported test。
- **兼容性：** 原 P-010 不改；含类型声明的程序由 1.0 拒绝。

## DR-9 — 函数调用语法

- **原问题：** `name from arg` 还是 `name(args)`？
- **原推荐：** 保留 `from` 以保护 P-005。
- **本轮审查结果：** 不采纳无边界的 `from` call；嵌套多参逗号有多种归属。推荐 `name(args)`，定义 `Define name from params:` 不变。
- **推荐状态：** Proposed，待审批；Syntax Report 为文法分析，不是运行测试。
- **需要用户批准：** 是。
- **规则/测试：** Syntax Report §2/3；SC-R-18…20。
- **兼容性：** P-005 原文不变；新合规候选改成括号调用。

## DR-10 — CSV Schema

- **原问题：** CSV 字段类型是否显式声明？
- **原推荐：** 显式 Schema，无推断。
- **本轮审查结果：** 采纳严格 Schema 候选：header 精确字段集合、类型、空值、转换、行号、编码、LF、转义、列序皆固定。
- **推荐状态：** Proposed，待审批。
- **需要用户批准：** 是。
- **规则/测试：** CSV Contract；SC-R-16/17/22。
- **兼容性：** 原 P-006 不改；不含 Schema 的程序拒绝。旧 `not_found` 测试码需按最终决定更新。

## 其他待确认/可延期事项

1. **Result 构造器的 E/T 类型推导：** 本轮建议已构造 variant 的 payload 必须可推导，未构造 variant 可保留内部未定类型；不得把未知类型当作 Any。该简化类型规则属于 DR-4，须明确批准。
2. **程序失败精确退出码：** 0 成功、非零未捕获错误是候选；具体码 1 可由 DR-4 或 Host Contract 决定。可延期，但运行环境必须按明确约定测试。
3. **文件路径根目录/沙箱：** 由 Execution Environment 显式配置；不能默认 process cwd。
4. **missing search：** 业务语义可延期；任何未定义 search 构造须拒绝，不得默认为空/错误。
5. **recursion、nullable、reference semantics、NaN/Infinity literal、modules、Group/Aggregate、user-defined types：** 可安全延期，1.0 必须明确报告 unsupported。

## 用户决策状态

| DR | 推荐 | 当前状态 |
|---|---|---|
| DR-1 | 小而明确核心；不要求原样样本全合规 | Proposed — 待用户批准 |
| DR-2 | 固定类型 Let，可 Set 同型值 | Proposed — 待用户批准 |
| DR-3 | 独立 Nothing，无 nullable；未定义 search 拒绝 | Proposed — 待用户批准 |
| DR-4 | 普通 Result + 独立 EvaluationError + 捕获/权限分层 | Proposed — 待用户批准 |
| DR-5 | binary64 + canonical byte renderer | Proposed — 待用户批准 |
| DR-6 | 纯稳定 Sort | Proposed — 待用户批准 |
| DR-7 | 移除 `the results` | Proposed — 待用户批准 |
| DR-8 | 自定义类型延期 | Proposed — 待用户批准 |
| DR-9 | `name(args)` 调用 | Proposed — 待用户批准 |
| DR-10 | 严格显式 CSV Schema | Proposed — 待用户批准 |

**没有任何一项被本审查标成 Approved。**
