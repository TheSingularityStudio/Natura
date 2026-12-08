# Natura 1.0 Design Materials
## Consolidated Design Handoff — v0.1 (Exploratory Draft)

**文档状态：** 探索性设计材料，供可行性实验使用  
**适用范围：** Natura 1.0 Protocol-first 方向  
**重要声明：** 本文整理当前设计讨论中的架构提案、协议提案、语义模型草案和示例程序。除明确标记为“已确认方向”的内容外，其余均不是冻结规范。Agent 不得把示例、假设或推荐默认值擅自升级为正式语言规则。

---

# 0. 项目定位

Natura 1.0 的第一阶段不以开发独立编译器为前提，而是先作为一套面向人类与 AI Agent 协作的**确定性编程协议**发展。

目标是在 Vibe Coding 场景中取得平衡：

- 比传统编程语言更易读、更容易编写和维护；
- 比普通 AI 提示词更精确、更可靠；
- 人类能够理解程序表达的意图；
- 机器和 Agent 能够按照明确规则解析、转换和验证；
- 程序执行不依赖 AI 临场猜测；
- 未来可以逐步增加 Parser、静态分析器、编译器和独立运行时。

Natura 不应成为“任何自然语言都能被 AI 猜成程序”的系统。它应当采用有限、明确、可验证的表达形式。

## 0.1 已确认的方向

**D-001：混合式语言（Hybrid Natural-Structured Language）**

语言风格采用混合式设计：

- 简单操作尽量接近日常英语；
- 多条件操作使用更明确的结构；
- 复杂控制流程使用明确控制结构和代码块；
- 高风险或有外部副作用的操作显式表达关键行为。

这不意味着任意英语句子都能成为 Natura 程序。语言只接受有明确规则、可以稳定映射到语义模型的表达形式。

## 0.2 核心设计原则

1. **Human readability：** 源程序应便于人类阅读和维护。
2. **Deterministic semantics：** 每个合法程序应有确定的含义。
3. **No silent guessing：** 未定义或有歧义时必须报告，不能静默猜测。
4. **AI-assisted, not AI-dependent execution：** AI 可以辅助编写和转换，运行时不应依赖 AI 在线解释程序。
5. **Verifiability：** 转换结果应能通过结构检查、测试和行为比较验证。
6. **Portability：** 语言语义不绑定某个 Agent、模型或目标编程语言。
7. **Small core first：** 先建立最小可用核心，通过真实程序推动扩展，避免过早堆积规则。

---

# 1. Natura 发展阶段

## Phase 1 — Natura Protocol

当前阶段。

目标：定义语言和 Agent 可共同遵守的协议，不要求自研编译器。

主要工作：

- 定义最小语言核心；
- 定义语法与语义；
- 定义 Agent 输入、输出和转换约束；
- 定义语义表示模型；
- 定义执行、错误和权限约定；
- 使用真实程序检验设计；
- 允许 Agent 将 Natura 转换为 Python、C# 等目标代码。

## Phase 2 — Natura Toolchain

目标：减少对 Agent 自由解析的依赖。

可能包括：

- 语法检查器；
- 结构化解析器；
- 静态类型检查；
- 语义模型验证器；
- 转换报告验证；
- 自动化一致性测试。

## Phase 3 — Natura Runtime

目标：逐步形成独立语言基础设施。

可能包括：

- 原生 Parser；
- AST 与 Semantic IR；
- 编译器或解释器；
- 标准库；
- 运行时；
- 独立执行和部署能力。

阶段之间不要求一次性完成。后续原生工具应尽可能复用第一阶段建立的语义契约和测试集。

---

# 2. Protocol Architecture v0.1

## 2.1 四层架构

### Layer 1 — Natura Language

人类编写的 Natura 源程序。

负责表达：

- 数据读取与处理；
- 变量和表达式；
- 条件与循环；
- 函数；
- 文件、网络等外部操作。

### Layer 2 — Natura Protocol

语言规范与语义契约。

负责定义：

- 合法语法；
- 语义含义；
- 类型规则；
- 操作模型；
- 错误模型；
- 权限和副作用；
- Agent 转换要求。

### Layer 3 — Agent Toolchain

AI Agent 或未来的确定性工具。

负责：

- 读取源程序；
- 分析语法与语义；
- 生成 Semantic Model；
- 生成目标代码；
- 生成映射报告；
- 执行验证；
- 报告不支持或无法确定的部分。

### Layer 4 — Execution Environment

实际执行环境。

负责：

- 运行生成的目标代码；
- 提供文件、网络、数据库等能力；
- 检查授权；
- 管理输入、输出和运行状态；
- 报告执行错误。

**边界原则：**

- Protocol 是规则；
- Agent 是转换和辅助工具；
- Execution Environment 是执行者。

Agent 不拥有 Natura 语义的最终解释权。执行环境也不能把 Agent 的猜测当作语言规范。

## 2.2 生命周期

建议采用以下流程：

1. Receive Natura Source
2. Validate Protocol Version
3. Analyze Complete Program
4. Resolve Syntax and Semantics
5. Build Semantic Representation
6. Validate Semantic Representation
7. Generate Target Code
8. Validate Generated Code
9. Produce Execution Package
10. Check Execution Permissions
11. Execute
12. Return Results

若语义无法确定，流程应在代码生成前停止并报告问题。

## 2.3 关键架构约束

- 不得把“成功生成代码”等同于“程序正确”。
- 未通过验证的程序不得标记为合规。
- 相同源程序、协议版本、输入和相同外部条件应产生相同的可观察行为；时间、随机数和外部服务等非确定因素必须明确。
- Build Phase 不应自动获得 Execution Phase 的权限。
- 外部操作必须受执行环境的权限控制。
- 未来 Parser/Compiler 应能够复用相同语义定义和测试，而不是重新发明语义。

---

# 3. Agent Protocol v0.1

## 3.1 定位

Agent Protocol 不是一段鼓励 AI 自由发挥的提示词，而是任何 Natura Agent 实现都必须遵守的工作协议。

## 3.2 七项基本规则

- **AG-001 — Protocol Compliance：** 遵守指定的 Natura 语言与协议版本。
- **AG-002 — No Semantic Invention：** 不得创造规范未定义的语义。
- **AG-003 — No Silent Guessing：** 遇到歧义、缺失定义或不支持的功能时必须报告。
- **AG-004 — Complete Analysis：** 代码生成前分析完整程序及其依赖关系。
- **AG-005 — Traceable Generation：** 重要目标代码行为必须能追溯到 Natura 源位置和语义表示。
- **AG-006 — Explicit Limitations：** 明确列出不支持的功能、假设和警告。
- **AG-007 — Validation Required：** 必须区分分析、生成、验证和执行状态。

## 3.3 建议转换流程

### Step A — Source Intake

读取完整 Natura 源程序、语言版本和相关环境声明。

### Step B — Analysis

识别：

- 声明与绑定；
- 标识符及作用域；
- 表达式；
- 操作；
- 数据依赖；
- 控制流程；
- 类型；
- 外部副作用；
- 权限需求。

### Step C — Semantic Representation

先生成目标语言无关的语义表示，不要直接从自然语言源代码跳到 Python。

### Step D — Semantic Validation

检查：

- 所有标识符是否有定义；
- 所有引用是否有效；
- 操作输入输出是否匹配；
- 类型是否兼容；
- 控制流程是否明确；
- 外部效果是否已声明；
- 是否存在未解决的语义歧义。

### Step E — Target Code Generation

将经过验证的语义表示转换为指定目标语言。

### Step F — Validation

运行结构检查、静态检查和可执行测试。未执行的测试必须标记为 `not_run`。

### Step G — Packaging

输出完整的转换交付物。

## 3.4 状态值

报告状态统一采用：

- `passed`
- `failed`
- `incomplete`
- `not_run`

不得把 `not_run` 或 `incomplete` 解释成 `passed`。

## 3.5 错误分类

建议使用以下分类：

- `LANGUAGE_GAP`：语言规则缺失或有歧义。
- `SEMANTIC_GAP`：程序意图或语义不足以确定。
- `MODEL_GAP`：语义模型无法表达某个已明确的含义。
- `AGENT_GAP`：Agent 分析或转换实现问题。
- `TEST_GAP`：缺少足够的预期行为或测试。
- `ENVIRONMENT_GAP`：运行环境、依赖或外部能力不足。

不得将所有失败都归因于语言设计。

## 3.6 问题处理

例如：

```natura
Find the best users
```

如果 `best` 没有定义排名依据，Agent 必须停止可靠转换，并报告：

- 未定义表达式；
- 源代码位置；
- 无法确定的含义；
- 为什么无法继续；
- 需要补充的信息。

Agent 可以提出候选修改，但不得静默修改源程序并继续执行。

---

# 4. Semantic Model v0.1

## 4.1 定位

Semantic Model（SM）是 Natura 源程序经过分析后的目标语言无关表示。

它应当：

1. 能表达 Natura 程序的含义；
2. 不依赖 Python、C# 等目标语言；
3. 可以被工具进行结构检查；
4. 能作为 Agent 和未来原生编译器的共同接口。

语法结构回答“用户写了什么”；语义结构回答“程序意味着什么”。

## 4.2 第一版候选组成

建议先检验六种基本元素：

| 元素 | 作用 |
|---|---|
| Program | 完整程序 |
| Binding | 命名、声明与绑定 |
| Expression | 值、运算和条件 |
| Operation | 读取、筛选、排序、显示等操作 |
| Control Flow | 条件、循环、函数调用等执行结构 |
| Effect | 文件、网络、数据库等外部影响 |

类型、源位置、错误信息、权限需求可以作为结构属性或关联信息。不要仅为了分类而创建大量顶层节点。

## 4.3 示例

源程序：

```natura
Let users be all users

Find users where age is greater than 18

Show the first 10 results
```

概念性语义表示：

```json
{
  "model_version": "0.1",
  "program": {
    "bindings": [
      {
        "name": "users",
        "value": {
          "kind": "data_source",
          "source": "users"
        }
      }
    ],
    "operations": [
      {
        "kind": "filter",
        "input": "users",
        "condition": {
          "kind": "comparison",
          "left": {
            "kind": "field_access",
            "object": "current_item",
            "field": "age"
          },
          "operator": "greater_than",
          "right": {
            "kind": "literal",
            "value": 18,
            "type": "Number"
          }
        },
        "result": "filtered_users"
      },
      {
        "kind": "take",
        "input": "filtered_users",
        "count": 10,
        "result": "first_users"
      },
      {
        "kind": "display",
        "input": "first_users"
      }
    ]
  }
}
```

**重要：** 上述 JSON 只是概念示例，不是已冻结的 JSON Schema、AST 或正式序列化规范。

## 4.4 数据流

建议语义模型明确表达操作之间的数据依赖。

例如：

```text
users
  -> filter(age > 18)
  -> filtered_users
  -> sort(age ascending)
  -> sorted_users
  -> take(10)
  -> first_users
  -> display
```

源代码可以在经过严格定义后使用简洁上下文引用，但语义模型不能依赖模糊的上下文记忆。每个操作的输入和输出必须能够明确识别。

## 4.5 类型信息

候选基础类型：

- `Number`
- `Text`
- `Boolean`
- `Date`
- `Time`
- `DateTime`
- `List<T>`
- `Record`
- `Nothing`

需要记录类型来源、实际类型、可空性、集合元素类型和类型转换。

类型系统的具体规则尚未冻结。尤其需要区分空值、空集合、未找到结果和执行错误。

## 4.6 控制流程

条件、循环和函数应当在语义模型中有明确结构，而不是仅被当作普通文本操作。

例如条件结构应包含：

- condition
- then branch
- otherwise branch（若存在）

循环应明确迭代对象、循环变量、作用域和执行规则。

函数应明确参数、返回类型、返回行为和副作用约束。

## 4.7 Effect 与权限

外部操作应在语义模型中显式声明效果，例如：

- 文件读取或写入；
- 网络访问；
- 数据库访问；
- 邮件发送；
- 其他外部状态变化。

语义模型声明所需能力，不代表程序自动获得授权。授权由执行环境决定。

## 4.8 暂缓功能

第一版暂缓：

- 复杂并发；
- 宏；
- 复杂泛型；
- 继承体系；
- 自我修改程序；
- 依赖 AI 运行时猜测的语义。

只有真实样本证明必要时才考虑扩展。

---

# 5. Core Sample Programs v0.1

以下十个程序是探索性测试样本，不是正式语法规范。它们用于发现语言、语义模型和 Agent 协议的不足。

## P-001 — Basic Calculator

```natura
Let price be 120
Let quantity be 3
Let discount be 0.9

Let total be price * quantity * discount

Show total
```

预期输出：

```text
324
```

检验：变量、数字类型推导、算术表达式、输出。

## P-002 — Age Classification

```natura
Let age be 20

If age is greater than or equal to 18:
    Show "Adult"
Otherwise:
    Show "Minor"
```

预期输出：

```text
Adult
```

检验：比较运算、布尔表达式、分支与代码块。

## P-003 — User Filtering

```natura
Let users be [
    { name: "Alice", age: 22 },
    { name: "Bob", age: 16 },
    { name: "Charlie", age: 30 },
    { name: "David", age: 19 }
]

Let adults be users
    where age is greater than or equal to 18

Sort adults by age in ascending order

Show adults
```

预期结果：

```text
[
    { name: "David", age: 19 },
    { name: "Alice", age: 22 },
    { name: "Charlie", age: 30 }
]
```

检验：列表、记录、字段访问、过滤、排序、数据依赖。

## P-004 — Score Statistics

```natura
Let scores be [85, 92, 76, 88, 95]

Let total be 0

For each score in scores:
    Set total to total + score

Let average be total / count of scores

Show average
```

预期输出：

```text
87.2
```

检验：循环、循环变量作用域、可变状态、累加、集合长度、数值运算。

注意：此样本暴露了不可变绑定与累加更新之间的设计问题。不得擅自认定 `Let` 或 `Set` 的最终语义。

## P-005 — Discount Function

```natura
Define calculateDiscount from price:
    Return price * 0.9

Let finalPrice be calculateDiscount from 200

Show finalPrice
```

预期输出：

```text
180
```

检验：函数定义、参数、返回值、函数调用、作用域。

## P-006 — CSV Processing

```natura
Read users from "users.csv"

Find users where age is greater than or equal to 18

Sort the results by age in descending order

Save the results to "adults.csv"
```

输入：

```csv
name,age
Alice,22
Bob,16
Charlie,30
David,19
```

预期输出文件：

```csv
name,age
Charlie,30
Alice,22
David,19
```

检验：文件读取、数据格式、数据源、过滤、排序、文件写入、权限和错误处理。

## P-007 — Missing Data

```natura
Let users be [
    { name: "Alice", email: "alice@example.com" },
    { name: "Bob", email: nothing }
]

For each user in users:
    If user.email is nothing:
        Show "Missing email"
    Otherwise:
        Show user.email
```

预期输出：

```text
alice@example.com
Missing email
```

检验：可空类型、空值判断、属性访问和类型安全。

必须区分：字段无值、对象不存在、查询无结果、操作执行失败。

## P-008 — API Data Retrieval

```natura
Read weatherData from an API endpoint

Let temperature be weatherData.temperature

If temperature is greater than 30:
    Show "Hot"
Otherwise:
    Show "Not hot"
```

预期行为：

- 成功获取数据时，按温度分类；
- 网络失败时报告网络错误；
- 缺少 `temperature` 字段时报告数据结构错误；
- 未获得网络权限时不执行请求。

检验：API 数据源、外部效果、结构验证、权限和错误模型。

此样本没有指定真实 API。Agent 不得自行绑定到某个真实服务并将其当成规范要求。

## P-009 — Multi-step Data Processing

```natura
Read orders from "orders.csv"

Find orders where status is equal to "completed"

Group the results by customerId

Calculate the total amount for each group

Sort the results by total amount in descending order

Show the first 5 results
```

预期行为：从已完成订单中计算每位客户的消费总额，并展示总额最高的五位客户。

检验：数据流、分组、聚合、排序、类型变化和中间结果。

## P-010 — User Management Mini-program

```natura
Define a type User:
    name as Text
    age as Number
    active as Boolean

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

预期输出：

```text
Welcome, Alice
```

检验：记录类型、集合过滤、复合条件、循环、字符串拼接和综合语义。

---

# 6. Feasibility Experiment 要求

## 6.1 实验目标

判断当前设计能否支撑一组有实际意义的程序，而不是强迫所有样本通过。

## 6.2 样本审查

对 P-001 至 P-010 逐项检查：

1. 程序意图是否清楚；
2. 语法是否能得到确定解释；
3. 语义是否充分定义；
4. Semantic Model 是否能够表达；
5. 是否能在不发明语义的前提下转换为 Python；
6. 预期结果是否正确且充分。

## 6.3 受控转换

只转换语义足够明确的样本。

每个样本需要：

1. 保留原始 Natura 源代码；
2. 生成候选 Semantic Model；
3. 解释重要语义映射；
4. 生成 Python；
5. 编写可执行测试；
6. 在环境允许时实际运行测试；
7. 比较实际结果与预期结果。

如果需要临时假设，必须标记为 `EXPERIMENTAL_ASSUMPTION`，不得伪装成正式语言规则。

## 6.4 禁止事项

实验期间 Agent 不得：

- 重写语言规范；
- 擅自修改原始十个样本；
- 把示例写法升级为已批准语法；
- 静默补齐未定义语义；
- 静默忽略类型问题或错误；
- 声称未执行的测试已经通过；
- 为了让样本通过而擅自扩大语言范围。

## 6.5 必需交付物

建议输出：

```text
Natura/
├── design/
│   ├── Natura_1.0_Design_Materials_v0.1.md
│   ├── Protocol_Architecture_v0.1.md
│   ├── Agent_Protocol_v0.1.md
│   └── Semantic_Model_v0.1.md
│
├── examples/
│   └── core/
│       ├── P-001_Basic_Calculator.natura
│       ├── P-002_Age_Classification.natura
│       ├── P-003_User_Filtering.natura
│       ├── P-004_Score_Statistics.natura
│       ├── P-005_Discount_Function.natura
│       ├── P-006_CSV_Processing.natura
│       ├── P-007_Missing_Data.natura
│       ├── P-008_API_Data_Retrieval.natura
│       ├── P-009_Multi_step_Processing.natura
│       └── P-010_User_Management.natura
│
└── experiments/
    └── feasibility-v0.1/
        ├── Feasibility_Report.md
        ├── Sample_Audit.md
        ├── Design_Issues.md
        ├── Semantic_Model_Experiments/
        ├── Generated_Code/
        └── Tests/
```

文件布局仅为推荐组织方式，不要求 Agent 在没有用户授权的情况下修改现有项目目录。

## 6.6 验收标准

实验完成的条件：

- 十个样本全部经过审查；
- 每个问题均有分类；
- 所有适合转换的样本都进行了实验；
- 环境允许的测试已实际执行；
- 预期结果与实际结果已比较；
- 设计缺口得到记录；
- 没有引入未经批准的语言变更。

最终报告必须区分：

- 已成功转换并执行；
- 已分析但未执行；
- 仅部分理解；
- 当前无法可靠解释。

---

# 7. 当前决策状态

| 编号 | 内容 | 状态 |
|---|---|---|
| D-001 | 混合式语言（Hybrid Natural-Structured Language） | 用户已选择 |
| A-001 | 第一阶段先作为编程协议发展 | 用户提出的方向 |
| A-002 | 采用四层架构 | 助手推荐，待实验 |
| A-003 | 第一阶段允许 Agent 解析与转换 | 助手推荐，待实验 |
| A-004 | 执行阶段不依赖 AI 在线解释 | 助手推荐，待确认 |
| A-005 | 采用标准化 Execution Package | 助手推荐，待实验 |
| AG-001…AG-007 | Agent 工作约束 | 协议提案 |
| SM-001…SM-007 | Semantic Model 设计方向 | 原型提案 |
| P-001…P-010 | 核心示例程序 | 探索性测试样本 |

## 状态标签的含义

- **用户已选择 / 已确认：** 用户明确表达的方向。
- **推荐默认 / 提案：** 助手提出的建议，尚未自动成为正式规范。
- **待实验：** 需要通过样本、转换和测试验证。
- **冻结：** 只有用户明确批准或项目治理流程正式接受后才可使用。

---

# 8. 给后续 Agent 的总指令

你正在协助设计 Natura 1.0。

请把本文视为当前设计讨论的合并材料，而不是已经完成的正式语言规范。

你的首要任务是帮助验证设计，而不是扩大设计。

必须遵守：

1. 不得把示例当成规范。
2. 不得把助手推荐自动视为用户批准。
3. 不得自行发明未定义语义。
4. 不得为了让程序通过而静默修改源代码。
5. 区分语言缺陷、语义模型缺陷、Agent 实现缺陷、测试缺陷和执行环境缺陷。
6. 对不确定之处提出明确问题和备选方案。
7. 优先推荐简单、可验证、容易维护的方案。
8. 只有重大且难以逆转的架构决定才暂停等待用户批准；其他低风险事项可以提出推荐默认值，但必须标记其状态。
9. 先用真实程序和测试验证，再扩展规范。
10. 不要以文档数量、规则数量或代码行数衡量设计进度。

Natura 的核心目标是：

**让人类能够自然地表达程序，让机器能够确定地理解程序，让 AI 能够可靠地协助实现程序。**
