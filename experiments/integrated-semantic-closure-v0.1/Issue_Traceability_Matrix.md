# Issue Traceability Matrix — DI-001…DI-020

**来源账本：** `experiments/feasibility-v0.1/Design_Issues.md`。此表每个原始 Issue ID 恰列一次；Proposed/Deferred 不表示 Approved 或 Resolved。

| Issue ID | 原始问题 | 本轮候选处理 / 状态 | 分类 | 需用户批准 | 语义规则 / DR | 测试 |
|---|---|---|---|---|---|---|
| DI-001 | 无语法，合法程序不可判定 | 提出有限 EBNF 方向；实际完整 grammar/Parser 仍未定，**OPEN/阻塞** | REQUIRED_FOR_CORE | 是 | Final Core §1, §12；DR-1 | SC-R-18…20 |
| DI-002 | Let/Set 语义未定 | 固定类型可重绑定候选；与原始 immutable 文字冲突，**PROPOSED** | REQUIRED_FOR_CORE | 是 | Binding §1；DR-2 | SC-R-11 |
| DI-003 | Number 类型与输出不定 | binary64 + canonical shortest round-trip 候选，具体格式未批准，**PROPOSED** | REQUIRED_FOR_CORE | 是 | Final Core §11；DR-5 | 输出测试 |
| DI-004 | 比较/布尔词汇和优先级缺失 | 候选采用固定词汇/优先级；须入 grammar，**PROPOSED** | REQUIRED_FOR_CORE | 是 | Final Core §1/7；DR-1 | SC-R-13、SC-R-25 |
| DI-005 | where 的 current item 绑定缺失 | `it` 条件局部、bare field = it.field 候选，**PROPOSED** | REQUIRED_FOR_CORE | 是 | Final Core §7；DR-1 | SC-R-13 |
| DI-006 | Sort 原地/表达式冲突 | 唯一建议：稳定纯变换、显式新 binding，**PROPOSED** | REQUIRED_FOR_CORE | 是 | Final Core §7；DR-6 | SC-R-13、24 |
| DI-007 | `the results` anaphora 与显式数据流冲突 | 移出核心，必须显式命名；旧兼容策略作废，**PROPOSED** | REQUIRED_FOR_CORE | 是 | Final Core §1；DR-7 | CSV 两阶段绑定测试 |
| DI-008 | Null/missing 区分未定义 | 独立 Nothing、absent_field error、无 nullable 候选，**PROPOSED** | REQUIRED_FOR_CORE | 是 | Binding §3/4；DR-3 | SC-R-09/10/21/22/25/26 |
| DI-009 | Error 与 permission 模型缺失 | Result 值与 EvaluationError 分离、try 捕获、两阶段权限候选，**PROPOSED** | REQUIRED_FOR_CORE | 是 | Result/Permission 合同；DR-4 | SC-R-01…08、14/15 |
| DI-010 | Group/Aggregate 无语法/SM | 1.0 不支持；输入即明确拒绝，后续版本再决，**DEFERRED** | REQUIRED_FOR_LATER_VERSION | DR-1 范围审批 | Core §12；DR-1 | 负向 unsupported test |
| DI-011 | `Define a type` inert | 用户自定义类型不进入核心，保留原 P-010 为探索材料，**DEFERRED** | REQUIRED_FOR_LATER_VERSION | DR-8 | Core §12；DR-8 | 负向 unsupported test |
| DI-012 | 函数定义/调用形状冲突 | 定义保留 `Define ... from ...:`；调用建议括号；DR-9 未批准，**PROPOSED** | REQUIRED_FOR_CORE | 是 | Syntax Report；DR-9 | SC-R-18…20 |
| DI-013 | Show rendering 未定义 | 给出分层 Text、容器、Number、UTF-8/LF 候选，格式仍须 DR 批准，**PROPOSED** | REQUIRED_FOR_CORE | 是 | Core §11；DR-5 | 字节输出测试 |
| DI-014 | CSV Schema/转换/编码缺失 | 显式 Schema + strict header/type conversion 候选，**PROPOSED** | REQUIRED_FOR_CORE | 是 | CSV Contract；DR-10 | SC-R-16/17/22 |
| DI-015 | SM 无法表达状态/Error/权限/Sort | 要求区分 ResultValue/EvaluationError，Sort 记录 input/key/direction/output/stable/mutates；序列化 Schema 未冻结，**OPEN/门槛** | REQUIRED_FOR_CORE | 需纳入 DR-1/4/6/10 批准 | Core 与各合同 Semantic Representation 小节 | SC-R-05/07/13/14 |
| DI-016 | Agent Protocol 无阻断猜测的报告协议 | 要求假设/unsupported/错误位置/静态与执行状态的报告；尚无批准 Agent 输出 Schema，**OPEN/门槛** | REQUIRED_FOR_CORE | 是（DR-1 范围） | Core §1/12；DR-1 | 报告合规测试（待建立） |
| DI-017 | 测试输出非 byte oracle | 本报告列 byte-level oracle 要求；Natura runner 未执行，**TEST GATE** | REQUIRED_FOR_CORE | DR-5 规则批准 | Semantic Closure Tests §3 | 输出测试 |
| DI-018 | Show/返回值/exit code 不清 | 成功 0、未捕获错误非零；精确失败码 1 候选可延期到 Host contract，**OPTIONAL/OPEN** | OPTIONAL | DR-4 若要冻结具体码 | Result Contract §6 | SC-R-03 |
| DI-019 | Module/import 未定义 | 不属于样本核心；出现时拒绝，**DEFERRED** | REQUIRED_FOR_LATER_VERSION | 否，可安全延期 | Core §12 | unsupported construct test |
| DI-020 | 十样本不是 conformance suite | 原始样本继续 exploratory；独立 suite 必须以批准规则为 oracle，本文测试尚未运行，**TEST GATE** | REQUIRED_FOR_CORE | 用户批准语义后实施 | Semantic Closure Tests | 全部 SC 用例 |

## 分类统计复核

- REQUIRED_FOR_CORE：**16** 项（DI-001…009、DI-012…017、DI-020）
- REQUIRED_FOR_LATER_VERSION：**3** 项（DI-010、DI-011、DI-019）
- OPTIONAL：**1** 项（DI-018）
- 总数：**16 + 3 + 1 = 20**

旧矩阵的 14 项数字与其列出的 ID 不一致，且与总数 20 不符；正确数是 16。没有删除或合并任何原始问题。

## DR 追溯

| DR | 主要 Issue ID | 候选规则 |
|---|---|---|
| DR-1 | DI-001、004、005、015、016、020 | 核心子集/语法/SM/Agent 输出 |
| DR-2 | DI-002 | 固定类型 Let/Set |
| DR-3 | DI-008 | Nothing、absent、empty、missing、error 区分 |
| DR-4 | DI-009、015、018 | Result/Error、permission、退出状态 |
| DR-5 | DI-003、013、017 | Number 与 byte output |
| DR-6 | DI-006、015 | pure Sort 与 SM 字段 |
| DR-7 | DI-007 | 移除隐式结果 |
| DR-8 | DI-011 | 自定义类型延期 |
| DR-9 | DI-012 | 函数调用语法 |
| DR-10 | DI-014、015 | CSV Schema 与 I/O |
