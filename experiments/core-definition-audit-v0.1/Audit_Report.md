# Core Definition Audit & Revision Report — v0.1

**状态：** 审查报告。未冻结规范，未批准旧或修订决策。

## 1. 审查结论

旧版核心提案有方向，但包含三个可能破坏确定性的核心矛盾：

1. 旧版 R21 保留 in-place Sort；这会引入别名和不可见副作用。
2. 旧版仍保留 `the results`，违反显式数据流原则。
3. 旧版把 P-006 的合规化与修改原始 P-006 混为一谈；同时把 P-010 类型声明视为可纳入或可移除特性。

此外，旧版 Result 模型在以下方面不完整：

- try 的具体返回值不明确；
- error 提取语法缺失；
- 字段访问失败与 R25/R27 的关系不明确；
- 函数和程序边界只作概述；
- permission 声明作用域和函数继承未定义。

## 2. 核心修订建议

### 优先采用

1. **Sort = pure transform**
2. **无 `the results`，改显式命名中间结果**
3. **List/Record 默认结构快照；不允许未命名原地别名副作用**
4. **Let 固定推导类型；Set 不改变类型**
5. **Result<T,E> 明确传播，但保守处理 error 提取**
6. **字段访问失败统一为 error(absent_field)**
7. **CSV 只接受显式 Schema**
8. **P-006/P-010 原始文件保留不变，合规版本独立存在**

### 明确保留 OPEN

- missing search 是 empty List 还是 not_found
- 递归
- nullable field
- 函数参数引用语义
- function 级 permission inheritance
- error 值提取语法
- 平台程序边界的具体 exit code

## 3. 原始与合规样本

分为：

- `Exploratory Samples`：P-001 至 P-010 原始历史源；
- `Core Conformance Candidates`：只用于可确定语义的候选；P-001、P-002、P-003、P-004、P-005、P-006、P-007 的修订候选需逐项批准；
- `Later-Version Exploratory`：P-008、P-009、P-010 原始源。

P-006 的新合规版本不能替代原始 P-006。
P-010 的 `Define a type` 不进入核心；可去掉该声明形成独立候选，但仍需批准布尔与字符串规则。

## 4. 统计核对

### 可执行分类

原始可行性报告记载：

- 6 个已执行：P-001、P-002、P-003、P-005、P-006、P-007；
- 3 个仅部分理解：P-004、P-009、P-010；
- 1 个未执行：P-008；
- 0 个完全不可解释。

合计：6 + 3 + 1 = 10。

旧核心提案曾写成“使六个 executed samples 有效”，与原始记录一致。P-001 至 P-007 只是核心候选来源，不等同于七个都已经独立无假设执行成功。

### Issue 分类

原始报告：

- Blocker：4（DI-001、DI-002、DI-008、DI-009）
- Major：11（DI-003 至 DI-007、DI-010 至 DI-016）
- Minor：5（DI-017 至 DI-020）

合计：4 + 11 + 5 = 20。

旧矩阵的 REQUIRED_FOR_CORE 统计为 14，是否合理取决于是否把可测试性、语法和 SM 都纳入核心。修订审查保留该分类，但状态更保守：`PROPOSED/OPEN/DEFERRED` 不等于已解决。

### Decision 对应

| DR | 核心主题 | 当前状态 |
|---|---|---|
| DR-1 | core scope | 修订为 P-001至P-007 候选，不含 P-008至P-010 |
| DR-2 | Let/Set | 推荐固定类型 |
| DR-3 | Null | 保持五态区分 |
| DR-4 | Result/permission | 需补 error 提取和作用域 |
| DR-5 | Number/output | 可形成 Observable Contract |
| DR-6 | Sort | 修订为 pure transform |
| DR-7 | the results | 推荐移出核心 |
| DR-8 | P-010 type | 类型声明不进入核心 |
| DR-9 | calls | 保留或改 parentheses 仍为 DR |
| DR-10 | CSV | 原始不改，合规版本显式 Schema |

## 5. 额外一致性结论

- R36 与 OPEN 项不冲突：OPEN 项必须保持未支持，不能被 Agent 静默猜测。
- 旧 DR-7 的隐式结果没有完整体现在规则中；修订明确移出核心。
- Result、try、函数和错误边界不再循环定义；但 error 提取仍 OPEN。
- R25 absent field 与 R27 采用统一的 error propagation。
- pure Sort 可在 SM 中表示为 `transform` node，并保留稳定排序和 source-preserving。
- Require permission 需要作用域决策；修订中列为未决。
- CSV Schema 与内置类型兼容；缺少转换规则时不得自动猜测。
- 函数参数、Return、scope 可形成最小规则；递归仍 OPEN。

## 6. 最大未解决问题

以下问题存在于现有架构之外或仍需重大批准：

1. Result 的 public error extraction design。
2. 是否允许可选字段；如果允许，如何与 Nothing 区分。
3. List/Record 别名与共享 mutability 是否永远禁止。
4. 程序退出码是否纳入语言或只由环境约定。
5. P-006 API/CSV 外部权限的完整静态效果模型。

这些问题明确保留为后续决策，不由本审查自行批准。
