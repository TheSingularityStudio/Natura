# Natura 1.0 — Integrated Semantic Closure Review

**状态：** 综合审查报告与候选语义；不是规范冻结，也不是用户批准。  
**审阅日期：** 2026-12-08  
**范围：** 三份必审材料、旧版语义/语法提案、Decision Requests、Issue Matrix、输出与测试材料、可行性审计及语义模型样例。原始十个样本和既有报告均未修改。

## 1. 总体结论

现有材料提供了一个方向正确的最小核心候选，但还不能称为“已经确定性闭合的 Natura 1.0 协议”。本报告把相互冲突的提案压缩为一套可供用户审批的**单一候选**，并把待批准决定、实现前置条件和安全延期分开记录。

| 问题 | 审查结论 |
|---|---|
| 1.0 最小核心目前是否已有确定性语义？ | **尚未。** 有可形成确定语义的候选，但均未批准；语法、类型规则、效果检查和 SM 序列化也未成为规范。 |
| 哪些语义方向已闭合？ | 候选已一致采用普通 Result 值与 Evaluation Error 分离、`try` 显式捕获、结构值语义、纯 Sort、显式绑定、无 nullable、严格 CSV Schema、拒绝未定义程序。 |
| 哪些事项阻碍 1.0？ | DR-1 至 DR-10 的批准；Result 的静态类型规则；有限、无歧义的调用语法；可执行的完整语法和 SM 契约；权限效果闭包；符合字节级契约的 conformance 验证。 |
| 哪些 OPEN 可以延期？ | missing search 的业务含义（操作必须拒绝或由操作契约定义）；递归；nullable 字段；通用 pass-by-reference；特殊浮点源输入；模块/导入；分组聚合与自定义类型。延期必须明确拒绝相关程序，不能由 Agent 猜测。 |
| 哪些 DR 需用户批准？ | **DR-1 至 DR-10 全部仍是 Proposed，全部需要批准。** |
| 是否过度复杂？ | 有若干不必要复杂度：`the results`、双重 Sort 行为、自然语言 `from` 调用、过度通用错误/权限模型、对十个实验样本全部兼容的压力。应保持特例很少，延期样本不反向扩张核心。 |
| 独立 Agent 能否无需猜测转换？ | **当前不能。** 按本候选完成批准、解析器规则、SM 字段约定和字节级测试后，才可要求另一个 Agent/原生工具做确定性转换。 |
| 是否可进入最终用户决策阶段？ | **可以，建议进入。** 这是推荐方案供决策，不是冻结；未解决的问题均可在审批表中选择、拒绝或延期。 |

## 2. 输入核对与关键矛盾

必审输入：

1. `experiments/core-definition-audit-v0.1/Revised_Core_Definition_Proposal.md`
2. `experiments/core-definition-audit-v0.1/Revised_Decision_Requests.md`
3. `experiments/core-definition-audit-v0.1/Semantic_Consistency_Report.md`

并核对了旧版 `Issue_Resolution_Matrix.md`、`Minimal_Syntax_Proposal.md`、`Semantic_Contract_Proposal.md`、`Observable_Output_Contract.md`、`Sample_Compatibility_Matrix.md`、`Required_Test_Changes.md`、`Design_Issues.md`、`Sample_Audit.md`、`Feasibility_Report.md`、实验 SM/测试记录及总设计材料。

| 冲突 | 证据 | 本轮建议 |
|---|---|---|
| Issue 总数 | `Issue_Resolution_Matrix.md` 声称 14 + 3 + 1 = 18；其 REQUIRED 列表实际为 DI-001…009（9）+ DI-012…017（6）+ DI-020（1）= **16**。原始 `Design_Issues.md` 和 `Sample_Audit.md` 均记 20。 | 保留全部 20 个 ID；采用 16 + 3 + 1 = 20。逐项见追溯矩阵。 |
| Let/Set | 原始 `Design_Issues.md` 提及“Let immutable + Set mutable existing Let”，语义自相矛盾；原始样本注释不作决定；修订 RR-2 / Revised DR-2 倾向 mutable Let。 | 推荐 Let 固定推导类型且可由 Set 重绑定；Set 类型一致。仍需 DR-2 批准。 |
| Sort | 旧 `Semantic_Contract_Proposal.md` §6.2、旧 DR-6 与 DI-006 倾向原地；SM §4.4、DI-006 的另一方案、RR-3、审计报告与 Revised DR-6 倾向新值。 | 只保留纯变换；显式新 binding，来源不变。 |
| 结果 anaphora | 旧 DR-7 和语法提案容许 `the results`；SM §4.4 禁止依赖上下文记忆；RR-4 / Revised DR-7 移除。 | 不进入核心，使用 Let 命名中间结果。 |
| Result/try | 旧语义契约 §5 说 `try` 解包 Result 并传播；修订定义在“返回 Result”与“传播错误”之间摇摆；一致性报告又说普通 Result 不自动解包。 | 将计算分为 Value 与 EvaluationError；`try e` 仅捕获 EvaluationError，并返回 `Result.ok(value)`；正常 Result 值可以嵌套。 |
| Result 节点 | 一致性报告指出不得混淆 Error 与 Result；旧 SM 只有概念性节点，实验 P-006 只留下合成结果 binding。 | SM 必须分别表达普通 `ResultValue` 与 `EvaluationError` 完成状态。不得把 Result.error 编成 throw/error-control 节点。 |
| Function 参数语义 | 修订提案推荐按值；旧 `Semantic_Contract_Proposal.md` §4.1 留有“Record/List 按引用且修改可见”的 OPEN 说明。 | 候选规定可观察的逻辑值传递；核心无结构原地修改，不存在共享别名副作用。 |
| `Nothing` 与 P-007 | RR-1 同时允许 List<T> 同类元素；RR-5 说 nothing 独立；旧 Sample Matrix 称 P-007 可直接兼容。但 P-007 列表的 email 字段一项是 Text、一项是 Nothing；无 nullable/联合类型时结构元素类型不一致。 | 保留原样本为 exploratory；该原文不是无修改的核心合规样本。拒绝隐式 Text-or-Nothing 联合类型。 |
| 函数调用 | DR-9 倾向 `name from arg`；Minimal Syntax 的 `argument_list = expression { "," expression }` 在嵌套调用多参数时允许逗号归属歧义。 | 候选用 `name(args)`；定义仍可保留 `Define name from params:`。见 DR-9 报告。 |
| CSV 错误命名 | 旧 CT-ERR-05 期待 `not_found`，Result 审计要求具体路径/位置，CSV 材料未给缺文件 code。 | 候选统一 `file_not_found`，并记录这是与旧测试标识的明确差异；不是既有批准规则。 |
| Number/输出 | 输出提案说最短 round-trip、整数去 `.0`、负零为 `0`，但具体指数格式和 Show 顶层 Text 与嵌套 Text 规则不完全统一。 | 拆分内部 binary64、规范渲染；给出确定的科学记数格式和顶层/嵌套 Text 规则，等待 DR-5 批准。 |
| stdout permission | 旧 `Semantic_Contract_Proposal.md` §7.1/7.2 把 Show 列为 effect 并配置 `stdout_write` capability；若要求每个 caller 声明，所有输出样本都需新增权限声明。修订材料未澄清。 | 仍把 `stdout_write` 记录为 effect，但候选把它定义为 protocol-guaranteed ambient effect；只有文件权限需声明与 runtime grant。此项需 DR-4 批准。 |

## 3. 候选核心概述

维持四层架构：**Natura Language → Natura Protocol → Agent Toolchain → Execution Environment**。核心仅覆盖 P-001…P-007 所需的明确子集；原始样本仍是探索材料，特别是 P-003、P-005、P-006、P-007 需独立合规版本或修改后候选。P-008 网络、P-009 分组聚合、P-010 自定义类型不进入核心。

语义关键点：

- `ok(v)` / `error(e)` 构造普通、可存储、可返回的 Result 值；它们不改变求值控制流。
- 表达式求值结果为 `Value(v)` 或独立的 `EvaluationError(e)`。后者向外传播，除非被 `try` 捕获。
- `try expr` 对正常求值返回 `ok(value)`；正常返回的 Result 保持嵌套；求值错误转换为 `error(e)`。捕获 permission_denied 不授予权限。
- `is ok` / `is error` 仅作用于静态类型为 Result 的值；分支内缩小 variant 并允许对应 payload extraction。
- Nothing 是独立单例类型；无 nullable/union。List<Nothing>、Nothing 元素、Nothing 普通参数不支持；无上下文的 `[]` 类型不确定时拒绝。字段值可明确为 Nothing，但不是 nullable。
- Let 创建固定类型 binding，Set 重绑定同类型值。List/Record 是结构值；Set 不修改共享结构；按值传递的语义不允许调用者观察到其他 binding 的变化。
- Sort 是稳定纯变换：key 每个元素恰好求值一次，键限 Number/Text/Boolean，方向必填，返回新 List binding。
- 权限分为静态效果闭包检查与运行时授权；静态通过不代表已授权。
- CSV 输入/输出显式 Schema、严格字段集合、UTF-8/LF、无类型推断，错误带一基行号和字段名。

完整候选见 [Final_Core_Semantic_Proposal.md](Final_Core_Semantic_Proposal.md) 及其子契约。

## 4. Issue 计数复核

原始账本共 **20** 项，分类总和必须为 20：

| 分类 | 数量 | ID |
|---|---:|---|
| REQUIRED_FOR_CORE（仍是提案/实现门槛，不代表已解决） | 16 | DI-001…009、DI-012…017、DI-020 |
| REQUIRED_FOR_LATER_VERSION（核心必须拒绝） | 3 | DI-010、DI-011、DI-019 |
| OPTIONAL（可以延期） | 1 | DI-018 |
| **总计** | **20** | **DI-001…DI-020** |

15 个需批准的结论来自原始可行性报告；它不等于任一方案已批准。本轮保留 DR-1…DR-10 编号和状态。

## 5. OPEN 项与延期策略

| OPEN 项 | 对确定性的影响 | 是否触及原核心样本 | 是否可安全延期 | 延期时核心必须如何处理 | 用户决定 |
|---|---|---|---|---|---|
| missing search 是空 List 还是 not_found | 会改变结果/控制行为；不能有全局默认 | 原 P-006 的 Find 有数据；空数据边界未测 | 可以 | 1.0 候选移除 anaphoric Find；未定义搜索契约的 Find/search 静态拒绝 | DR-1/DR-3 确认该操作不在核心；未来按操作审批 |
| NaN/Infinity 输入边界 | 若输入值可存在，会影响排序、比较和渲染 | 无样本需要 | 可以 | 保留为明确拒绝的特殊数字词素，报 `unsupported_numeric_literal`；运算产生非有限值为 EvaluationError | DR-5 批准 finite-only 核心；无需单独扩展决策 |
| function pass-by-reference | 若可观察会产生别名副作用 | 无样本修改 List/Record 内部 | 可以 | 逻辑按值；核心无结构内原地修改，相关语法静态拒绝 | DR-1/DR-2 批准值语义；reference feature 延期 |
| recursion | 可确定解析但可能不终止，影响静态 effect closure | 无 | 可以 | 函数调用图环/自身调用静态拒绝 `unsupported_recursion` | DR-1 批准核心排除 |
| explicit error extraction | 不提取就无法读取 payload；若规则不定，错误处理不完整 | P-008 不进核心；Result 新核心 API 受影响 | **不可无条件延期** | 本轮给定 `error value of r`/`success value of r`，仅允许匹配的 `is error`/`is ok` 分支；未检查提取静态拒绝 | DR-4 必须批准 |
| nullable fields | 会扩张 Nothing/Record 类型及兼容性 | 原 P-007 依赖混合 Text/Nothing 的异构字段 | 可以，但样本须不合规 | 无 nullable/union；不兼容 List/Record 形状静态拒绝；原 P-007 不改 | DR-3 批准排除 |
| break/continue | 若出现需定义循环控制和 error/return 优先级 | 无 | 可以 | grammar 不包含该语法，Parse/Validator 明确拒绝 | 可延期，无独立 DR |
| Group/Aggregate、用户自定义类型 | 需要额外数据形状与类型语义 | P-009/P-010 | 可以 | `unsupported_construct`，不得降级成 Agent 代码 | DR-1/DR-8 批准排除 |
| Module/import | 链接、名字解析与 effect 边界未定 | 无 | 可以 | syntax unsupported；不得自动加载文件 | 可延期；DI-019 |
| 输出退出码确切值 | 不影响语言表达式值，但影响宿主测试 | 无 | 可延期至 Execution Environment 合同 | 成功 0、未捕获错误非零；精确值暂不做字节合规门槛 | DR-4 若要固定数值 |
| 文件路径基准/沙箱策略 | 外部行为会因运行环境而异 | P-006 使用相对路径 | 可从语言延期但不能由 Agent 猜 | Execution Environment 必须给出 root/policy；缺配置则执行前拒绝 | DR-10/环境合同确认配置义务 |

Other still-proposed rules—Result payload type inference, permission declaration syntax, full grammar, SM serialization and byte-exact renderer—are not “safe OPEN defaults”; they block a compliant 1.0 implementation until approved and written down.

## 6. 验证状态与限制

- **本轮没有 Natura Parser/Runtime 可执行。** 测试文档中的新增用例均是规范要求及预期语义，不是本轮执行结果。
- 历史 `feasibility-v0.1/Tests/test_results.txt` 记录旧 Python 实验为 **13 passed, 2 xfailed**；这不是对本候选或本轮测试的验证。历史结果也带实验假设，不能视为 Natura 合规通过。
- 本轮尝试使用 shell 查找文件，但 shell 命令无法启动：沙箱 Bubblewrap 网络初始化失败（iptables legacy / xtables 锁限制）。审查通过工作区只读文件视图完成；未重试 shell、未改变沙箱设置。
- `Semantic_Closure_Tests.md` 中实际状态统一标记 `not_run`；不会把未执行测试写成通过。

## 7. 进入决策阶段的建议

用户决策应先确定 DR-1、DR-2、DR-3、DR-4、DR-6、DR-9、DR-10 的候选方向；DR-5、DR-7、DR-8 同样保留批准权。批准后仍须产出正式语法/类型/SM 契约和可执行字节级测试，才能称为“确定性协议”或开始冻结。

本交付不修改原始材料，不改写原始样本，不创建批准记录，不将任何 Proposed 状态升级为 Approved。
