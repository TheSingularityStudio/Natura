# Syntax Validation Report — DR-9 and Core Call Grammar

**状态：** 审查结论与推荐语法；DR-9 未批准。未运行 Parser，本报告是文法分析而非执行测试。

## 1. DR-9 候选比较

| 候选 | 可读性 | Parse 风险 | 判断 |
|---|---|---|---|
| `name from arg` | 英语式，P-005 原样可读 | `argument_list = expression { "," expression }` 与嵌套调用可使逗号归属不确定 | 不推荐作为通用调用形式 |
| `name(arg1, arg2)` | 传统且嵌套显式 | 低；需标准括号/逗号 grammar | **推荐** |
| `call name from ...` | 确定 | 增加冗余关键字且仍需界定参数 | 不推荐 |

Function 定义可以保持：

```natura
Define calculateDiscount from price:
    Return price * 0.9
Let finalPrice be calculateDiscount(200)
```

`Define` 只起定义语句作用；圆括号只起调用作用。定义/调用不再共享同一开头。

## 2. `from` 多参数嵌套的歧义

Minimal Syntax Proposal 定义：

```ebnf
call           = identifier "from" argument_list
argument_list  = expression { "," expression }
```

在表达式可以含调用的情况下，`outer from inner from x, y` 至少存在两种合理结构：

```text
outer(argument = inner(x, y))
outer(arguments = [inner(x), y])
```

如果语言另加优先级/逗号归属规则，可以强行选择其一；但原提案没有该规则。添加“最内层优先”或括号约定将是新的语义约束，不能假装现有语法已无歧义。`name from arg` 的简单单参数用例可解析，但不能据此推导一般多参数、嵌套调用都已确定。

另有表达式边界问题：`f from x + g from y` 是 `f(x) + g(y)` 还是 `f(x + g(y))`，必须依赖调用/加法优先级及参数限制。`name(args)` 可以令 Call 成为 primary expression，再按普通优先级解析。

## 3. 推荐最小 EBNF 形状

```ebnf
function_def   = "Define" identifier "from" parameter_list ":" block ;
call           = identifier "(" [ expression { "," expression } ] ")" ;
parameter_list = identifier { "," identifier } ;
primary        = literal | identifier | list_literal | record_literal
               | field_access | call | "(" expression ")"
```

嵌套明确：

```natura
Let total be add(price, multiply(quantity, rate))
Let first be discount(200)
Let combined be add(discount(200), 3)
```

零参数调用若核心不需要，Validator 可拒绝 `f()`，而不是暗中兼容；建议 core 只支持至少一个参数。函数和变量共用名称空间；同名 Let/Define 为静态重复 binding 错误。语法位置仍区分裸变量引用 `f` 与 `f(...)` 函数调用。函数调用结果参与算术、比较或另一个参数表达式，按通常表达式 precedence 解析。

## 4. 定义/变量冲突

`Define f ...` 是声明位置，必须先于调用或允许全程序前向函数声明（需统一）；表达式中的裸 `f` 是变量引用，`f(...)` 是函数调用。相同拼写不能同时绑定变量和函数；跨种类重复名静态拒绝，避免额外命名空间规则。调用未定义函数静态错误。推荐全程序函数声明先收集，但这属于正式语言声明策略，需纳入 DI-001/DR-1 具体 grammar。

## 5. 验证范围与结果

本轮以文法结构推导而非工具解析器运行，故状态为 `not_run`。推荐 DR-9 选择 parentheses；若用户坚持 `from`，必须补充明确的参数 grammar、逗号归属、优先级和嵌套约束，并提供同等解析测试。不能为保留原 P-005 而牺牲确定性；P-005 原文仍保留为探索样本，conformance variant 可单独写 `calculateDiscount(200)`。
