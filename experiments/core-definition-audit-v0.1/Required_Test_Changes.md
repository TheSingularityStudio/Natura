# Required Test Changes — Audit v0.1

旧版的 43 项测试需求需要修订；它们不能直接作为批准后的 conformance suite。

## 1. 必须新增或修改的测试

| Test ID | 类型 | 要求 |
|---|---|---|
| TC-R1 | 正向 | P-001 计算 `324`；边界 `1 / 0` 为 execution error |
| TC-R2 | 正向/反向 | `Let x be 1`; `Set x to "s"` 应拒绝或明确允许；不能保持 OPEN |
| TC-R3 | 正向 | P-004 累加得到 `436 / 5 = 87.2` |
| TC-R4 | 反向 | `Set y to 1` 时 y 未绑定，必须 compile-time error |
| TC-R5 | 反向 | absent Record field 返回 `error(absent_field)` |
| TC-R6 | 正向 | present-but-null：`{ email: nothing }.email is nothing == true` |
| TC-R7 | 正向/反向 | empty List 与 nothing 与 error 为三个可区分值 |
| TC-R8 | 正向 | Result 构造 `ok(3)`；提取成功值 |
| TC-R9 | 反向 | `error(e)` 不作为普通值被隐式提取 |
| TC-R10 | 正向 | `try` 捕获作用域内 error 并继续 |
| TC-R11 | 正向 | 未捕获 error 在函数边界传播到调用者 |
| TC-R12 | 正向 | 未捕获 program error 只输出一次规范错误表示并退出非零 |
| TC-R13 | 正向 | field absent 在表达式位置产生 Result error |
| TC-R14 | 正向/反向 | permission declared + granted/denied 均在 effect 前判定 |
| TC-R15 | 正向 | Filter 不修改源 List |
| TC-R16 | 正向 | pure Sort 不修改源 binding |
| TC-R17 | 正向 | Sort stable；相同 key 保持原序 |
| TC-R18 | 反向 | Sort key 为 List/Record 或类型不支持时拒绝 |
| TC-R19 | 正向 | CSV Schema 记录字段类型固定 |
| TC-R20 | 反向 | CSV `age="nope"` 在读取或转换时报告数据结构错误，不隐式猜测 |
| TC-R21 | 正向 | P-006 conforming 版本显式结果命名 |
| TC-R22 | 正向 | P-010 conforming 版本不包含类型声明且可通过核心过滤 |
| TC-O1 | 输出正向 | Number `324.0 -> 324`，负零 -> `0` |
| TC-O2 | 输出正向 | Text 转义、LF、UTF-8 |
| TC-O3 | 输出正向 | nested List/Record 字段顺序与字符串引号 |
| TC-O4 | 输出反向 | 平台原始 CRLF 不得替代 LF 输出契约 |
| TC-O5 | 输出反向 | NaN/Infinity 不得被显示为普通成功值 |

## 2. 移除或降级的旧测试

- 移除旧版将 P-006 原始源当作可直接合规的假设。
- 移除旧版 P-010 作为用户自定义类型存在性证据的假设。
- 移除“P-009 现有源可在未来 core 中直接运行”的要求。
- P-008 保持为环境/错误模型 later-version 测试，不进入初始 core。

## 3. 统计修订

旧版测试需求报告把 P-001 到 P-010 统一计为 43 项区域测试，但原始可执行记录只有：

- 六个实际执行样本：P-001、P-002、P-003、P-005、P-006、P-007。
- 三个部分理解：P-004、P-009、P-010。
- 一个未执行：P-008。

所以修订后的测试套件必须至少包含原始可执行证据的回归集、扩展边界集和明确 later-version 集。
