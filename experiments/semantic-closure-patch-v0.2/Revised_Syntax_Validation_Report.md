# Syntax Validation Report — Patch v0.2

**Status: Proposed grammar analysis; no Natura parser was run. DR-1/DR-9/DR-10 remain unapproved.**

## 1. Call syntax decision candidate

Definitions retain `Define name from parameters:`. Calls use `name(arguments)`. The older `name from expression` call is not in this candidate grammar because nested multi-argument expressions have unresolved comma/precedence attachment. Zero-argument calls are deliberately excluded; forward calls are allowed by program-level declaration collection. See §4.

## 2. Core grammar sketch

This EBNF is a targeted grammar sketch, not a complete lexer specification or frozen parser schema:

```ebnf
program          = { file_permission_decl }, { function_def | statement } ;
file_permission_decl = "Require" "permission" capability ;

function_def     = "Define" identifier "from" parameter_list ":" function_block ;
parameter_list   = identifier { "," identifier } ;
block            = INDENT { statement } DEDENT ;
function_block   = INDENT { permission_decl }, { statement } DEDENT ;

statement        = binding | assignment | display | conditional | loop
                 | return_stmt | read_stmt | save_stmt ;
binding          = "Let" identifier "be" expression ;
assignment       = "Set" identifier "to" expression ;
display          = "Show" expression ;
conditional      = "If" expression ":" block
                   [ "Otherwise" ":" block ] ;
loop             = "For" "each" identifier "in" expression ":" block ;
return_stmt      = "Return" expression ;
permission_decl  = "Require" "permission" capability ;
read_stmt        = "Read" identifier "from" path_expr "as" schema ;
save_stmt        = "Save" expression "to" path_expr "as" schema ;
path_expr        = expression ;
schema           = "{" schema_field { "," schema_field } "}" ;
schema_field     = identifier ":" ("Text" | "Number" | "Boolean") ;
capability       = identifier ;

expression       = or_expr ;
or_expr          = and_expr { "or" and_expr } ;
and_expr         = not_expr { "and" not_expr } ;
not_expr         = "not" not_expr | comparison ;
comparison       = additive [ comparison_op additive ] ;
comparison_op    = "is greater than or equal to"
                 | "is greater than" | "is less than or equal to"
                 | "is less than" | "is equal to" | "is not equal to"
                 | "is nothing" | "is ok" | "is error" ;
additive         = multiplicative { ("+" | "-") multiplicative } ;
multiplicative   = unary { ("*" | "/") unary } ;
unary            = "-" unary | primary ;
primary          = atom { "." identifier } ;
atom             = number | string | boolean | "nothing" | call | identifier
                 | list_literal | record_literal | "(" expression ")"
                 | "count" "of" expression | "try" primary
                 | sort_expr | extraction ;
call             = identifier "(" expression { "," expression } ")" ;
extraction       = "error" "value" "of" identifier
                 | "success" "value" "of" identifier ;
sort_expr        = "Sort" expression "by" field_ref "in" order "order" ;
field_ref        = identifier { "." identifier } ;
order            = "ascending" | "descending" ;
list_literal     = "[" [ expression { "," expression } ] "]" ;
record_literal   = "{" [ record_field { "," record_field } ] "}" ;
record_field     = identifier ":" expression ;
```

File permission declarations occur only before all function definitions and executable statements. Function permission declarations occur only at the start of the function body; the production allows zero or more declarations followed by statements, not interspersed declarations. Duplicate declarations are canonicalized as a set.

The schema braces are parsed in Read/Save statement context; record braces are primary expressions. Parser uses the surrounding production and statement position, never a guess based on data. `path_expr` is parsed as the expression immediately preceding the reserved `as schema` clause; `as` is not an expression operator. In Save, path expression begins after reserved `to` and terminates at the top-level `as`. Nested parentheses/calls parse normally. At primary-expression level, an identifier immediately followed by `(` is a call; otherwise it is a variable reference.

## 3. Lexical and precedence constraints

- Decimal number token: `[0-9]+(\.[0-9]+)?([eE][+-]?[0-9]+)?`. Decimal-to-binary conversion is exact and not delegated to host parsing; a token that rounds to infinity is static `number_literal_out_of_range`, while underflow is correctly rounded, including to signed zero. A token spelling `NaN` or `Infinity` is reserved as a special numeric token and rejected with `unsupported_numeric_literal`, not accepted as an identifier.
- Text uses double quotes and only `\\`, `\"`, `\n`, `\r`, `\t`; invalid/unknown escape is a Parse Error.
- Natura source is UTF-8 without BOM; malformed UTF-8 or a source BOM is a Parse Error. Text values are Unicode scalar sequences without normalization.
- Identifier grammar is `[A-Za-z_][A-Za-z0-9_]*`; keywords are reserved in keyword positions.
- Keywords and identifiers are case-sensitive; keyword spellings/capitalization are exactly those shown in this grammar and examples.
- `ok` and `error` are reserved built-in constructor identifiers in all positions. Defining or binding either name is static `reserved_builtin_name`; `ok(expr)` and `error(expr)` always construct ResultValue.
- Calls have at least one argument; parser rejects `f()` as `zero_argument_call`.
- Precedence lowest to highest: `or`, `and`, `not`, comparison, `+ -`, `* /`, unary `-`, primary. Binary operators associate left; comparison chaining is rejected unless parenthesized.
- Calls/field access bind as primary. In `outer(inner(a,b), c)` commas belong to the directly enclosing parentheses; there is no English `from` call form.
- `try` consumes one primary; a compound expression must be parenthesized, e.g. `try (1 / 0)`.

## 4. Function collection and name resolution

At program start, parser collects each top-level Define header (nonempty parameter list). Duplicate function name or a variable binding using a function name at any scope is static `duplicate_binding`. Defining/binding reserved constructor names `ok` or `error` is static `reserved_builtin_name`. All collected functions are visible to all function bodies and entry statements, including definitions written later: forward calls are valid.

After collection, resolve every call target from the complete function table. Unknown target is static `undefined_function`. Construct a directed call graph; any cycle/self-edge is `unsupported_recursion`. Thus forward call is supported while recursion is explicitly excluded.

## 5. CSV path expression grammar

The expression after `from`/`to` is not limited to a string literal:

```natura
Require permission file_read
Require permission file_write
Let path be "users.csv"
Read users from path as { name: Text }
Save users to path as { name: Text }
```

`path` must statically type as Text. A Number path is a Static Type Error `path_type_mismatch`. If a Text expression has a runtime EvaluationError, it propagates before path policy resolution or permission check. Runtime root and sandbox are host inputs. Text concatenation is not assumed by this grammar or added by this patch.

## 6. DR-9 verification cases

| Case | Candidate result | Status |
|---|---|---|
| One argument `f(x)` | Single call AST with one argument | Grammar-defined; no parser run |
| Multiple args `f(x,y)` | Two args; comma belongs to call delimiters | Grammar-defined; no parser run |
| Nested `f(g(x,y),z)` | Outer has two args; inner has two | Grammar-defined; no parser run |
| Call in expression `f(1) + g(2)` | Call primaries, then addition | Grammar-defined; no parser run |
| `f` variable vs `f(1)` | Bare identifier vs Call production | Grammar-defined; name collision rejected statically |
| Define vs call | Define only statement header; call only parenthesized expression | Grammar-defined |
| Zero-arg `f()` | `zero_argument_call` Parse Error | Required rejection test |
| Forward call | Accepted if function declared anywhere in program | Static resolution rule |
| Undefined function | `undefined_function` Static Error | Required rejection test |
| Duplicate definition | `duplicate_binding` Static Error | Required rejection test |
| Recursive call | `unsupported_recursion` Static Error | Required rejection test |

## 7. Result-related parse limits

`ok(expr)` and `error(expr)` are ordinary Result constructors parsed as built-in calls. `try expr`, `is ok`, `is error`, and fixed payload extraction have productions above. Whether a payload extraction is semantically legal is a Result static type rule, not a parser decision.

## 8. Scope and status

This closes the v0.1 grammar omissions P3/P5/P8 as a proposal. It does not claim successful parse execution. Full statement indentation, numeric lexical edge conditions, precedence and SM serialization still require a formal grammar document/version after user approval.
