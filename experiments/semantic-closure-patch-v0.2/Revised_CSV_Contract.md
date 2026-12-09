# CSV Contract — Patch v0.2

**Status: Proposed; DR-10 approval required. Original P-006 remains unchanged and exploratory.**

## 1. Uniform path-expression rule

Read and Save take a Natura **Text expression**:

```natura
Require permission file_read
Require permission file_write
Let inputPath be "users.csv"
Read users from inputPath as { name: Text, age: Number }
Save users to "out.csv" as { name: Text, age: Number }
```

- A string literal and a Text-valued binding are both valid.
- The path expression must statically type as Text; Number, Nothing, Result, List and Record are static `path_type_mismatch`.
- Read evaluates its path expression once. Save evaluates its data expression first, then its path expression once, left-to-right. Any EvaluationError propagates before the Save filesystem operation.
- Execution Environment supplies the allowed root, sandboxing, relative-path base, lexical normalization and symlink policy. Missing configuration or a lexically invalid path is `path_policy_error`; neither Agent nor source interpretation invents a current working directory.
- After expression evaluation and pure lexical policy checks, Read requires `file_read`; Save requires `file_write`. Denial occurs before filesystem metadata access, symlink resolution, open/read/create/truncate/write. After grant, physical resolution and sandbox/symlink validation occur before opening or modifying the target. See Permission §4.
- A successful `Read name ...` creates a new binding named `name` in the current lexical scope, with type `List<Record<Schema>>` and Record field order equal to Schema order. A same-scope existing binding is `duplicate_binding`. A failed Read creates no binding and returns no partial List. Save creates no binding.
- Semantic Representation records `path_expression`, inferred `path_type=Text`, ordered Schema, `effect` (`file_read` or `file_write`), and evaluation order. Read records the output binding; Save records the data expression and Schema-defined output column order.

## 2. Schema

Read and Save each require a nonempty, ordered Schema with unique field names and field types Text, Number or Boolean. No inference and no Nothing/nullable/optional fields. Input header order may differ from Schema order; Read maps each cell by its header name and creates Records in Schema order. Schema order determines:

- order of fields in Records produced by Read;
- output header and output columns for Save.

The order of a Record value does not need to equal Save Schema order. Save verifies field names and types structurally, then emits in the explicit Schema order. This is separate from the rule that Records within a List have consistent structural type, including field order.

## 3. Encoding and CSV syntax

- Input/output encoding is UTF-8. Invalid input UTF-8 or a leading UTF-8 BOM is `csv_encoding_error`. U+FEFF inside a field is ordinary Text data. Output files have no leading BOM.
- Record separators must be LF. CRLF or bare CR as a record separator is `csv_line_ending_error`. CR and LF inside a quoted field are field data and belong to that cell.
- CSV uses comma separators and double-quote quoting; an embedded `"` is represented as `""`. Quotes may only enclose an entire field; malformed quoting is `csv_syntax_error`.
- First record is the header. Empty file, absent header, empty header name or duplicate header is `csv_schema_error`.
- Header matching is case-sensitive.
- After UTF-8/BOM validation, scan CSV bytes left-to-right. The earliest lexical violation wins: a CRLF/bare CR outside a quoted field is `csv_line_ending_error`; malformed quote placement is `csv_syntax_error`. If both occur at different offsets, report the earlier one. This scan precedes header/schema validation.

## 4. Deterministic validation/error precedence

After UTF-8/line-ending/CSV lexical validation:

1. Empty header name or duplicate header: `csv_schema_error`, choose the earliest header position (left-to-right; for duplicate, the second occurrence).
2. Missing Schema fields: choose the first missing field in Schema order.
3. Unexpected header fields: choose the first unexpected name in header order.
4. For each data record in file order: validate field count first. If wrong, report `csv_schema_error` for that record. Otherwise convert fields in Schema order and report the first failed conversion.

Rows are numbered from 1. Header is row 1; first data record is row 2. A quoted multi-line record is attributed to its starting physical line, with parser offset included in context. Any error rejects the entire Read; no partial List is returned.

## 5. Cell conversion

| Declared type | Accepted content |
|---|---|
| Text | Any valid decoded Unicode cell, unchanged. Empty cell represents empty Text, never Nothing. |
| Number | Entire cell must match `-?(0|[1-9][0-9]*)(\.[0-9]+)?([eE][+-]?[0-9]+)?`; convert to finite binary64 using decimal-to-binary nearest, ties-to-even. No trim, locale rules or trailing characters. |
| Boolean | Exactly `true` or `false` (lowercase). |

Empty Number/Boolean cell, malformed number, overflow to infinity, or any mismatch yields `csv_conversion_error` with path, row, field and reason. Underflow follows binary64 gradual underflow/rounding and may become signed zero; conversion is not guessed. CSV has no representation for Nothing.

## 6. Save output

- The data expression must statically type as List<Record> whose field set and field types exactly match the Save Schema; otherwise static `save_schema_mismatch`. Record field order may differ. The Save Schema supplies the expected `List<Record<Schema>>` type for an empty-list expression.
- Every row must have exactly the Schema field names and types; order may differ.
- Header fields and cell values are emitted in Save Schema order.
- Output UTF-8, no BOM, LF after header and every data row (including final row).
- Canonical quoting: quote a cell iff it is empty or contains comma, quote, CR or LF. Inside quotes, double every `"`; do not otherwise transform text.
- Text empty cell is emitted as `""`. Number uses canonical Natura Number rendering (without surrounding quotes). Boolean is `true`/`false`. Nothing is not an allowed CSV field value.
- Existing destination is replaced as a whole; no append. The authorization check precedes physical resolution that accesses filesystem metadata and all create/truncate/write operations. Failure after authorization is `io_error` except sandbox/path-policy violations, which are `path_policy_error`. Save does not mutate input bindings or records.

## 7. Error codes

`file_not_found`, `path_policy_error`, `permission_denied`, `io_error`, `csv_encoding_error`, `csv_line_ending_error`, `csv_syntax_error`, `csv_schema_error`, `csv_conversion_error`.

Error context fields include the resolved (or original, if unresolved) path, row when applicable, field when applicable, and a stable reason code. Host exception text is not part of the protocol.

## 8. Prior-material conflicts

- Original P-006 has no Schema and uses implicit `the results`; it remains untouched but is not a v1.0 conformance source.
- Historical P-006 experiments inferred/coerced `age`; this contract explicitly prohibits inference.
- Prior feasibility code assumed process-working-directory path resolution; v0.2 requires an Execution Environment policy.
- Historical CT-ERR-05 used `not_found`; the proposed stable code is `file_not_found`. This remains a DR-10/DR-4 approval choice, not a silent historical rewrite.
