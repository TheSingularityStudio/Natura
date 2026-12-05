# Natura Operator Precedence and Associativity — 0.5.1

**Status:** derived from S-448 … S-452 and S-708, and from the grammar's expression ladder in
`../grammar/Natura_Formal_Grammar.md` §5. Normative. Every tree below is the single reading the grammar and the
rules require; where a reading needs parentheses it is shown.

---

## 1. Expression operators

Tightest (1) to loosest (9). "Form" is the canonical spelling; the symbol, where one exists, is a tier-2 variant
(V-017) and is listed for completeness.

| Level | Operator | Associativity | Operand kinds | Nests? | Can repeat? | Form(s) |
|---|---|---|---|---|---|---|
| 1 | primary: literal, name, `X's P`, `the P of X`, `(expr)`, aggregate, collection, query, match, attempt, time, qualified, `a copy of X` | — | any | yes, via `()` | no | — |
| 2 | postfix: `converted to ⟨atomType⟩` | left | value → value | yes | yes | `converted to` |
| 2 | postfix: `, or nothing` | left | optional-producing | yes | no (idempotent) | `, or nothing` |
| 3 | unary: `not` | right | Boolean | yes | yes (`not not x`) | `not` |
| 3 | unary: `minus`, `negative` | right | numeric | yes | yes (`- -x`, `negative negative x`) | `-` / `negative` |
| 4 | `multiplied by` | left | numeric, quantity | yes, via `()` | yes | `multiplied by` / `*` |
| 4 | `divided by` | left | numeric, quantity | yes, via `()` | yes | `divided by` / `/` |
| 4 | `the quotient of … and …` | n/a (prefix, two operands) | Integer | operands are `addExpr` | no | `the quotient of ⟨a⟩ and ⟨b⟩` |
| 4 | `the remainder of … divided by …` | n/a (prefix, two operands) | Integer | operands are `addExpr` | no | `the remainder of ⟨a⟩ divided by ⟨b⟩` |
| 5 | `plus` | left | numeric, quantity, Text (concat per S-435) | yes, via `()` | yes | `plus` / `+` |
| 5 | `minus` | left | numeric, quantity | yes, via `()` | yes | `minus` / `-` |
| 5 | `followed by` | left | collections | yes, via `()` | yes | `followed by` |
| 6 | comparisons: `is equal to`, `is not equal to`, `is greater than`, `is less than`, `is at least`, `is at most`, `is the same as`, `is not the same as` | **non-associative** (S-450) | comparable | yes, via `()` | **no** — `ChainedComparison` | as listed |
| 6 | kind test `is a ⟨atomType⟩` | non-associative | entity → Boolean | yes, via `()` | no | `is a T` |
| 6 | membership `is in`, `is not in` | non-associative | element, collection | yes, via `()` | no | `is in` / `is not in` |
| 6 | range `is between ⟨a⟩ and ⟨b⟩` | non-associative | ordered | bounds are `addExpr` | no | `is between … and …` |
| 6 | presence `is present` / `is missing` / `is nothing` | non-associative | optional | yes | no | as listed |
| 6 | rule status `is holds` / `is violated` / `is not evaluated` | non-associative | rule status | yes | no | as listed |
| 7 | `and` | left | Boolean | yes, via `()` | yes | `and` |
| 8 | `or` | left | Boolean | yes, via `()` | yes | `or` |
| 9 | conditional `… if …, otherwise …` | right | Boolean condition, unified branches | yes, right | yes | `if … otherwise …` |

Notes:

- **Level 6 is one level.** Every comparison form sits at the same level and is non-associative, so
  `a is less than b is less than c` is a syntax error, not a fold (S-442, S-450).
- **`between … and …` owns its `and`** (S-451). `x is between 1 and 10 and y is 5` is
  `(x is between 1 and 10) and (y is 5)`.
- **`, or nothing` is postfix, not `or`.** `the average of C, or nothing` is `(the average of C), or nothing`
  (expression note 5). The comma is what distinguishes it from the logical `or` at level 8.
- **`converted to` takes one atom**, so `x converted to A or B` is `(x converted to A) or B` (S-708).

## 2. Type-expression operators

| Level | Operator | Associativity | Form |
|---|---|---|---|
| T1 | atom: `simpleType`, `compoundType`, `a`/`an` atom, `optional ⟨atom⟩`, `( ⟨type⟩ )` | — | `Integer`, `a Text`, `an optional Integer`, `(A or B)` |
| T2 | article `a`/`an` | prefix, binds to the atom | `a collection of Integers` |
| T3 | `optional` | prefix, binds tighter than `or` | `an optional Integer`, `optional Integer` |
| T4 | `or` | **left** | `Integer or Text or Boolean` = `(Integer or Text) or Boolean` |
| T4 | `either … or …` | flat prefix of the same union, does not nest | `either Integer or Text` |

A union appears where a type is expected. Where the same position also accepts the logical `or` — the target of
`is a` and of `converted to` — the union must be parenthesised (S-708).

## 3. Parse trees for the stated readings

### 3.1 Arithmetic: `1 + 2 * 3`

```
addExpr
├── mulExpr ── unaryExpr ── primary ── intLit 1
├── '+'
└── mulExpr
    ├── unaryExpr ── primary ── intLit 2
    ├── '*'
    └── unaryExpr ── primary ── intLit 3
```

Value: `1 + (2 * 3) = 7`. Right-associating or left-flattening this would give a different value or a different
tree; the grammar admits neither.

### 3.2 Left-associative subtraction: `10 - 3 - 2`

```
addExpr
├── addExpr
│   ├── mulExpr ── 10
│   ├── '-'
│   └── mulExpr ── 3
├── '-'
└── mulExpr ── 2
```

Value: `(10 - 3) - 2 = 5`. The tree is left-nested, which is what "level 5, left" means.

### 3.3 Right-associative unary: `- -5`

```
unaryExpr
├── '-'
└── unaryExpr
    ├── '-'
    └── postfix ── primary ── intLit 5
```

Unary minus is right-associative (S-448 level 3). `a --b` with no space is `AmbiguousMinus` (S-452); written
`a - -b` it is `a - (-b)`.

### 3.4 `between … and …` vs the logical `and`

Input: `x is between 1 and 10 and y is 5`

```
andExpr
├── cmpExpr
│   ├── addExpr ── x
│   ├── 'is' 'between'
│   ├── addExpr ── 1
│   ├── 'and'            ← owned by the range operator (S-451)
│   └── addExpr ── 10
├── 'and'                ← logical conjunction
└── cmpExpr
    ├── addExpr ── y
    ├── 'is'
    └── addExpr ── 5
```

The alternative tree `x is between 1 and (10 and y …)` is **not** derivable, because a range bound is an
`addExpr` and `and` is not an `addExpr` operator (S-451, S-708). `x is between 1 and (10 and y)` is written with
parentheses and is a type error only if the bound is not Boolean.

### 3.5 Non-associative comparison

Input: `a is less than b is less than c`

```
cmpExpr
├── addExpr ── a
├── 'is' 'less' 'than'
└── addExpr ── b
            ← 'is less than c' has no production here
```

Rejected: `ChainedComparison` (S-442, S-450). There is no second `cmpOp` in the production, so the tree cannot
be built.

### 3.6 Conditional expression

Input: `a if b otherwise c if d otherwise e`

```
condExpr
├── orExpr ── a
├── 'if'
├── orExpr ── b
├── 'otherwise'
└── condExpr                       ← right-associative
    ├── orExpr ── c
    ├── 'if'
    ├── orExpr ── d
    ├── 'otherwise'
    └── condExpr ── e
```

### 3.7 Kind test vs logical `or`

Input: `the value is an Integer or the flag is true`

```
orExpr
├── andExpr ── cmpExpr
│   ├── addExpr ── the value
│   ├── 'is' 'a'
│   └── atomType ── Integer          ← one atom, stops here (S-708)
├── 'or'
└── andExpr ── cmpExpr ── the flag is true
```

The reading `the value is a (Integer or the flag is true)` is not derivable: a union is a **type** expression, and
`the flag is true` is not a type.

### 3.8 Union type

Input: `an optional Integer or a Text`

```
typeExpr
├── atomType ── 'an' 'optional' atomType ── Integer      ← optional binds tighter
├── 'or'
└── atomType ── 'a' Text
```

Type: `(optional Integer) or Text`. `optional (Integer or Text)` requires parentheses.

### 3.9 Postfix `, or nothing`

Input: `the average of the scores, or nothing`

```
postfix
├── primary ── aggregateExpr ── the average of the scores
└── ',' 'or' 'nothing'
```

Not `the average of (the scores, or nothing)`, because `, or nothing` is a postfix of the whole aggregate
(expression note 5, S-358).

## 4. What this table does and does not establish

- It **does** state one reading per operator and one associativity per level, and every tree above follows from
  the grammar as written.
- It **does not** prove that no token sequence has two trees. That proof is S-673, which remains open
  (`Deterministic_Parsing_Final_Audit.md` §2).
- Where a symbol form exists (`+`, `-`, `*`, `/`), it is a tier-2 variant (V-017) that rewrites to the word; the
  precedence is the word's precedence, and the symbol inherits it.
