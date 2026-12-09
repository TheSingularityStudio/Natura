# Permission and Effect Contract

**状态：** Proposed；DR-4 待批准。静态效果检查与运行时授权是两个独立阶段。

## 1. 效果集合

初始核心效果：

| 操作 | 效果 |
|---|---|
| Read CSV | `file_read` |
| Save CSV | `file_write` |
| Show | `stdout_write` |

效果是语义属性，不等于授权。`stdout_write` 记录在 SM 的 Effect Set 中，但在 1.0 候选中属于协议保证的 ambient effect：无需 `Require permission`，Execution Environment 必须提供标准输出；写入失败仍可产生 `io_error`。只有 `file_read` 和 `file_write` 是本核心的显式授权 capability。未来 capability-gated effects 需遵守同一声明规则。

Function 的完整 Effect Set 是其直接效果与被调用函数传递效果的并集；`required_permissions` 是其中 capability-gated 子集。程序 Required Effect Set 是入口调用图可达效果的并集；文件/函数声明覆盖其 `required_permissions`，不要求声明 ambient `stdout_write`。

## 2. 声明位置候选

- 文件级 `Require permission cap` 声明程序请求的 capability 集合。
- 函数体开头的 `Require permission cap` 声明该函数所需 capability 集合；只允许位于函数体声明区，不视为运行时语句。
- 每个函数声明须包含其直接及间接 capability-gated effects。若调用有未声明 permission，静态错误。
- 文件级声明须包含入口程序及其全部间接调用所需 capability；缺少声明为静态错误。
- 多余声明允许但不会自动授予能力；如欲最小化，Validator 可报告 warning，不可更改语义。

建议语法通过函数体开始的 `Require permission` 声明表达函数作用域；正式 EBNF 必须明确声明区边界及重复/冲突规则。

## 3. 静态效果闭包算法

1. 为每个语句/表达式收集直接 effects 和 capability-gated permissions。
2. 对每个函数 F 计算 `DirectEffects(F) ∪ ⋃ Effects(callee)`，同时独立计算 permission 子集。
3. 将 permission 闭包与函数声明比较；声明不足即静态失败。
4. 对文件入口计算可达 permission 闭包，并与文件级声明比较。
5. 递归在核心拒绝，故闭包不需要固定点处理。
6. 错误需含调用链、effect 名称和最小修复建议；不得以 Agent 默默加声明继续。

这是编译/转换前验证，不检查实际授权；无论 runtime 是否已授予，静态声明缺失仍是错误。

## 4. Runtime 授权

- 执行环境单独提供已授权能力集。
- 每个 effect 执行前核对对应 capability；拒绝时生成 EvaluationError(`permission_denied`)。
- 检查必须先于文件打开/读取/创建/覆盖、stdout 写入等实际操作；拒绝时 effect 不发生。
- 静态通过不等于授权，也不允许 Agent Toolchain 在 Build 阶段获取 Execution 阶段能力。
- `try` 可捕获 permission_denied 并选择非效果分支，但不能扩大授权集；之后每次未授权 effect 都会再次失败。
- 不支持在 `try` 后继续“模拟成功”或用 Result.error 覆盖授权失败。

## 5. 效果传播例

```natura
Define readAdults from path:
    Require permission file_read
    Read users from path as { name: Text, age: Number }
    Return users where age is greater than or equal to 18

Require permission file_read
Let adults be readAdults("users.csv")
```

该示例仅展示 effect 传播意图；路径参数的类型和完整函数返回类型仍需纳入批准后的正式语法。未声明 file_read 的调用者是静态错误；已声明但环境未授权则在 Read 前产生 permission_denied。

## 6. Semantic Representation 字段

每个操作记录 `direct_effects`、`required_permissions`、`declaring_scope`；函数记录完整 `inferred_effects`、`inferred_permissions`、`declared_permissions`、`call_edges`；程序记录 `transitive_effects`、`required_permissions`、`declared_permissions`。运行时授权结果属于执行记录，不并入源程序含义。

## 7. 未覆盖项

Network、database、environment variable、clock/random、subprocess、dynamic loading 不在核心；使用即报告 unsupported effect。具体授权 token 格式由 Execution Environment 提供，不由语言/Agent 决定。
