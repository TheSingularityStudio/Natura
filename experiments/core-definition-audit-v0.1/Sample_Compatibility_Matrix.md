# Sample Compatibility Matrix — Audit v0.1

**原始十个样本不得修改。** 下表区分 Exploratory Samples 与新建议的 Core Conformance Samples。

## 1. 分类

- **Exploratory（原始）**：保留为设计探索证据，允许含有未决语义。
- **Core Conformance（修订候选）**：只保留足以由核心语义确定的内容；不得写成对原始源的语义修改。

## 2. Compatibility Matrix

| Sample | 原始角色 | 核心兼容性 | 修订候选状态 | 原因 |
|---|---|---|---|---|
| P-001 | Exploratory | 可直接兼容 | Core Conformance 候选 | 算术、binding、Show；只需批准数值和输出规则 |
| P-002 | Exploratory | 可直接兼容 | Core Conformance 候选 | 条件、比较、块作用域 |
| P-003 | Exploratory | 需修订 Sort/DataFlow | Core Conformance 候选（非原样） | 推荐 `Let sorted be Sort adults...` 或纯函数 `sortedAdults`；原始命令式 Sort 的副作用需批准 |
| P-004 | Exploratory | 需批准状态模型 | Core Conformance 候选（非原样） | `Let/Set` 的不变性和循环累积必须明确；原始可保留若批准 mutable binding |
| P-005 | Exploratory | 需指定函数语法 | Core Conformance 候选（非原样） | 推荐保留现源或采用显式可解析调用，需 DR-9 选择 |
| P-006 | Exploratory | 需不修改原源且增加合规版本 | 不直接生成合规源 | 原始无 Schema；新合规版本应显式增加 CSV Schema 和 Result/error 权限声明 |
| P-007 | Exploratory | 可直接兼容，需补 absent-field 边界 | Core Conformance 候选 | `nothing` 和 present-but-null 可确定；missing field 为 error |
| P-008 | Exploratory | 当前不兼容核心 | Exploratory only | API endpoint、网络错误、权限和结构错误未由核心定义 |
| P-009 | Exploratory | 不兼容核心 | Exploratory only | 分组、聚合、字段名和隐式结果均未定义 |
| P-010 | Exploratory | 可部分兼容，类型声明不可纳入核心 | Exploratory only；不保留 `Define a type` 为合规语法 | 删除类型声明后，剩余过滤/循环部分可成为未来合规候选 |

## 3. P-006 约束

DR-10 不能通过修改原始 P-006 来解决。原始 P-006 必须保留为历史 Exploratory Sample。

修订后的合规版本只能作为独立 Core Conformance 版本，例如：

```natura
Read users from "users.csv" as { name: Text, age: Number }
Let adults be users where age is greater than or equal to 18
Let sortedAdults be Sort adults by age in descending order
Save sortedAdults to "adults.csv"
```

该例是概念草案，不是对原始 P-006 的批准替换。只有用户批准后才可成为规范或 conformance source。

## 4. P-010 约束

原始 P-010 的 `Define a type User` 属于 Exploratory 构造，不得进入核心。

可使用下列合规候选（不宣称替代原始源）：

```natura
Let users be [
    { name: "Alice", age: 22, active: true },
    { name: "Bob", age: 16, active: true },
    { name: "Charlie", age: 30, active: false }
]

Let eligibleUsers be users
    where age is greater than or equal to 18
    and active is true

For each user in eligibleUsers:
    Show "Welcome, " + user.name
```

此候选仍需 Record 字段类型推导规则、字符串拼接和布尔 precedence 通过批准。
