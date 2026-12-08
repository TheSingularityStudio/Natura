# Minimal Syntax Proposal — Natura 1.0 Core Definition v0.1

**Status:** PROPOSAL. Not normative. Derived from the ten samples and the feasibility
experiment. Every rule here is a *recommendation* for the minimal core; nothing is frozen.

**Scope discipline:** This defines only the syntax needed to express the core samples
(P-001…P-007). Constructs used only by deferred samples (P-008 API, P-009 grouping,
P-010 types) are listed under **Unsupported** or **Unresolved**, not silently absorbed.

---

## 1. Classification

| Class | Meaning |
|---|---|
| **Required** | Needed by a core sample; must be in the core. |
| **Optional** | Not needed by any core sample, but cheap and useful; may be included. |
| **Unsupported** | Explicitly excluded from the core; deferred to a later version. |
| **Unresolved** | Cannot be decided from current evidence; marked OPEN. |

---

## 2. Required Syntax

### 2.1 Lexical elements

| Token | Form | Source |
|---|---|---|
| Identifier | `[A-Za-z_][A-Za-z0-9_]*` | all |
| Number | `[0-9]+(\.[0-9]+)?` | P-001 |
| String | `"..."` (double quotes) | P-002 |
| Boolean | `true` / `false` | P-010 |
| Nothing | `nothing` | P-007 |
| Comment | `# ...` to end of line | proposed (no sample uses it) |

### 2.2 Statements

```ebnf
program        = { statement }
statement      = binding | assignment | display | conditional | loop
               | function_def | return_stmt | read | save | sort_stmt
               | find_stmt | require_stmt
binding        = "Let" identifier "be" expression
assignment     = "Set" identifier "to" expression
display        = "Show" expression
conditional    = "If" expression ":" block [ "Otherwise" ":" block ]
loop           = "For" "each" identifier "in" expression ":" block
function_def   = "Define" identifier "from" parameter_list ":" block
return_stmt    = "Return" expression
read           = "Read" identifier "from" string_literal [ "as" schema ]
save           = "Save" expression "to" string_literal
sort_stmt      = "Sort" identifier "by" field_ref "in" order "order"
find_stmt      = "Find" expression "where" expression
require_stmt   = "Require" "permission" identifier
block          = { statement }
parameter_list = identifier { "," identifier }
order          = "ascending" | "descending"
schema         = "{" field_type { "," field_type } "}"
field_type     = identifier ":" type_name
```

### 2.3 Expressions

```ebnf
expression     = or_expr
or_expr        = and_expr { "or" and_expr }
and_expr       = not_expr { "and" not_expr }
not_expr       = "not" not_expr | comparison
comparison     = additive [ comparison_op additive ]
comparison_op  = "is" "greater" "than" "or" "equal" "to"
               | "is" "greater" "than"
               | "is" "less" "than" "or" "equal" "to"
               | "is" "less" "than"
               | "is" "equal" "to"
               | "is" "not" "equal" "to"
               | "is" "nothing"
               | "is" "ok"
               | "is" "error"
additive       = multiplicative { ("+" | "-") multiplicative }
multiplicative = unary { ("*" | "/") unary }
unary          = "-" unary | primary
primary        = number | string | boolean | "nothing" | identifier
               | list_literal | record_literal | field_access | call
               | "(" expression ")" | "count" "of" expression
               | "try" expression
list_literal   = "[" [ expression { "," expression } ] "]"
record_literal = "{" [ field { "," field } ] "}"
field          = identifier ":" expression
field_access   = primary "." identifier
call           = identifier "from" argument_list
argument_list  = expression { "," expression }
```

### 2.4 Filter clause

`where` is a postfix filter on a list expression. It binds an implicit element variable
(`it`) scoped to the condition.

```ebnf
filter_expr    = expression "where" expression
```

`Find <list> where <cond>` is the statement form; it binds the implicit `the results`.

### 2.5 Precedence (lowest → highest)

1. `or`
2. `and`
3. `not`
4. comparison (`is ...`)
5. `+` `-`
6. `*` `/`
7. unary `-`
8. primary (literals, calls, field access, `count of`, `try`)

---

## 3. Optional Syntax

| Construct | Form | Why optional |
|---|---|---|
| `Else if` | `Else if <cond>:` | Not in any sample; natural extension of `If`/`Otherwise`. |
| `or` / `not` | boolean operators | Not in any sample; cheap and expected. |
| `Exit` | `Exit <code>` | Not in any sample; needed for host contract (DI-018). |
| Comments | `# ...` | Not in any sample; needed for maintainability. |

---

## 4. Unsupported Syntax (deferred)

| Construct | Sample | Reason |
|---|---|---|
| `Group ... by ...` | P-009 | No group node in SM; DI-010 defers aggregation. |
| `Calculate ... for each group` | P-009 | Same as above. |
| `Show the first N results` | P-009 | Depends on `take`; deferred with grouping. |
| `Define a type ...` | P-010 | Type declaration is inert; DI-011 defers types. |
| `Read ... from an API endpoint` | P-008 | No endpoint/error/permission model; DI-009. |
| Modules / imports | — | DI-019 defers. |
| Concurrency, macros, generics, inheritance, self-modifying code | — | Already deferred by §4.8 of the design materials. |

---

## 5. Unresolved Syntax (OPEN)

| Construct | Why unresolved |
|---|---|
| `the results` anaphora | Deterministic but a readability/determinism trade-off. Recommended: bind to the previous operation's output, valid only until the next producing operation. Needs approval (DI-007). |
| `Sort ... in ascending order` as statement vs expression | P-003 uses it as a statement; §4.4 shows it as a pipeline stage. Recommended: statement that sorts in place (matches samples). Needs approval (DI-006). |
| Call syntax `name from args` vs `name(args)` | P-005 uses `from`; parentheses are cleaner. Recommended: keep `from` for Phase 1 (samples unchanged), document `Define` as the disambiguator. Needs approval (DI-012). |
| CSV field typing | P-006 compares `age >= 18` with no schema. Recommended: explicit `as { name: Text, age: Number }` schema; P-006 as written relies on inference. Needs approval (DI-014). |

---

## 6. Examples

### Valid (core)

```natura
Let price be 120
Let quantity be 3
Let discount be 0.9
Let total be price * quantity * discount
Show total
```

```natura
Let age be 20
If age is greater than or equal to 18:
    Show "Adult"
Otherwise:
    Show "Minor"
```

```natura
Let users be [
    { name: "Alice", age: 22 },
    { name: "Bob", age: 16 }
]
Let adults be users where age is greater than or equal to 18
Sort adults by age in ascending order
Show adults
```

```natura
Let scores be [85, 92, 76, 88, 95]
Let total be 0
For each score in scores:
    Set total to total + score
Let average be total / count of scores
Show average
```

```natura
Define calculateDiscount from price:
    Return price * 0.9
Let finalPrice be calculateDiscount from 200
Show finalPrice
```

```natura
Read users from "users.csv" as { name: Text, age: Number }
Find users where age is greater than or equal to 18
Sort the results by age in descending order
Save the results to "adults.csv"
```

```natura
Let users be [
    { name: "Alice", email: "[REDACTED]" },
    { name: "Bob", email: nothing }
]
For each user in users:
    If user.email is nothing:
        Show "Missing email"
    Otherwise:
        Show user.email
```

### Invalid / ambiguous (must be rejected)

```natura
Let x be 1
Set y to 2        # ERROR: y is not bound
```

```natura
Let x be 1
Let x be 2        # ERROR: x already bound in this scope
```

```natura
Show 1 +          # ERROR: incomplete expression
```

```natura
Let x be 1
Set x to 2
Set x to 3        # VALID under the recommended model (mutable by default)
```

```natura
Let users be [ { name: "A", age: 22 } ]
Let adults be users where age is greater than or equal to 18
Show adults
# VALID: `where` binds implicit `it`; `age` is `it.age`
```

```natura
Let users be [ { name: "A", age: 22 } ]
Let adults be users where age is greater than or equal to 18 and active is true
# AMBIGUOUS without precedence: is it `(age >= 18) and (active == true)` or
# `age >= (18 and active) == true`? Precedence table resolves it: `and` binds
# looser than comparison, so it is `(age >= 18) and (active == true)`.
```
