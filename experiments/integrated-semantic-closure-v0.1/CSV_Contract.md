# CSV Contract — Explicit Schema Candidate

**状态：** Proposed；DR-10 待批准。原始 P-006 保持原样且仍为 exploratory。

## 1. 操作形式和 Schema

```natura
Read users from "users.csv" as { name: Text, age: Number }
Save adults to "adults.csv" as { name: Text, age: Number }
```

Read 与 Save 均必须声明非空、字段名唯一的有序 Schema。1.0 CSV 字段类型限 Text、Number、Boolean。禁止 Agent 推断字段类型；不接受 Nothing、List、Record、Result 等字段类型。Schema 顺序成为 Record 顺序及输出 header 顺序。

输入和输出路径的基准目录、路径沙箱和符号链接策略属于 Execution Environment 配置，必须明确提供；不得由 Agent 隐式假设当前工作目录。本提案只确定数据解析和授权语义。

## 2. 输入文件与编码

- 文件不存在：EvaluationError `file_not_found`，带路径。
- 文件必须是有效 UTF-8；UTF-8 BOM 不接受，报告 `csv_encoding_error`。
- CSV 记录分隔符必须为 LF；CRLF/单独 CR 作为记录分隔符拒绝为 `csv_line_ending_error`。字段中的换行按 quoted-field 规则处理。
- 第一条记录是 header；空文件、缺 header、重复 header 产生 `csv_schema_error`。
- 输入必须满足逗号分隔、双引号引用、引号内双写转义；非法 quote 位置报 `csv_syntax_error`。
- 空文件错误不等同于零数据行；只有 header 的文件是合法空数据表。

## 3. Header 与行结构

- Header 字段集合必须与 Schema 完全相同，区分大小写；字段顺序可不同，读入后规范化为 Schema 顺序。
- Header 缺少 Schema 字段或包含额外未声明字段均为 `csv_schema_error`；重复/空 header 名称同样失败。
- 同一 header 有多处问题时，错误选择顺序固定：先按 Schema 声明顺序报告第一个缺字段；无缺字段时按 header 顺序报告第一个额外字段；之后检查重复/空名（按首次出现位置）。数据行先检查列数，再按 Schema 顺序转换首个失败 cell。
- 每个数据行的列数必须与 header 相同；少列/多列为 `csv_schema_error`。
- 行号一基：header 行为 1，首条数据行为 2；错误包含行号和字段名（若可定位）。多行 quoted 字段使用其起始物理行作为记录行号，并另带解析位置。
- 无部分成功：任一行失败，Read 整体失败，不返回部分 List。

## 4. 单元格转换

| Schema 类型 | 规则 |
|---|---|
| Text | 原样解码 Unicode 字符串；空 cell 是空 Text `""`，不是 Nothing。 |
| Number | 十进制语法 `-?(0|[1-9][0-9]*)(\.[0-9]+)?([eE][+-]?[0-9]+)?`，必须完整匹配并转换为有限 binary64；空白/空值、溢出及非语法尾随字符失败。 |
| Boolean | 仅接受精确小写 `true` 或 `false`；空值/大小写变体失败。 |

任何失败均产生 `csv_conversion_error`，含 path、数据行号、字段名和稳定原因码；不做 trim、locale 解析、特殊值输入、布尔宽松解析或推断。CSV 不能表达 Nothing；空值不代表缺失。

## 5. 输出

- Save 输入必须是 List<Record>；每个 Record 的字段集合及类型都必须与显式 Schema 完全相同，未知/缺失字段不能猜。Record 原始字段顺序可不同，输出严格按 Save Schema 顺序。
- 输出编码 UTF-8，无 BOM；所有记录以 LF 终止，最后一条记录也写 LF。
- Header 只写一次。输出字段按 Schema 顺序。
- RFC 风格最小 quoting：字段含逗号、双引号、CR、LF 时加双引号；字段内每个 `"` 写成 `""`。不强制引用其它字段；实现必须同一规范化输出。
- 空 Text 输出为空 cell；Nothing 不允许作为 CSV 字段值。
- 目标文件存在时整体覆盖，不追加。写失败为 EvaluationError `io_error`；授权必须在创建/截断前检查。
- Save 不修改输入 List 或记录；缺少 Save Schema 为静态错误。

## 6. 本轮明示的旧材料冲突

- 原始样本 P-006 缺 Read Schema 和 Save Schema；按本候选不可直接合规。不能编辑原样本，只可另建独立 conformance variant。
- 旧样本审计假设 age 自动 coercion，本合同明确禁止。
- 旧 Generated Code 假设当前工作目录相对路径，本合同把路径基准留给显式 Execution Environment，避免跨平台猜测。
- 历史 CT-ERR-05 使用 `not_found`；本候选统一 `file_not_found`。两者并非同一已批准错误码。
- 旧输出规则说 UTF-8/LF，但未确定多余 header 字段和空单元格；本合同采用严格拒绝。

## 7. 错误表示示例

```text
csv_schema_error(path="users.csv", row=1, field="age", reason="missing_field")
csv_conversion_error(path="users.csv", row=3, field="age", reason="invalid_number")
```

以上是字段要求，不是冻结文本格式；测试比较稳定结构和执行错误类型。
