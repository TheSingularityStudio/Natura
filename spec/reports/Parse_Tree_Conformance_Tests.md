# Parse Tree Conformance Tests — Natura 0.5.1

Fixtures for the Deterministic Parsing stage. Each case gives the source, the canonical text, the tree, the
semantic structure, and the expected outcome. **None has been executed**: there is no parser. They are the
specification a parser is checked against, not a report of results.

Status values follow `Example_Grammar_Conformance_Audit.md`: `Derivable`, `Not Derivable`,
`Semantically Undefined`, `Requires Further Evidence`.

---

## A. Positive — precedence and associativity

### P-01 — multiplication binds tighter than addition

```natura
The total is 1 plus 2 multiplied by 3.
```

**Canonical:** unchanged (already canonical).

```
addExpr
├── mulExpr ── unaryExpr ── primary ── intLit 1
├── 'plus'
└── mulExpr
    ├── unaryExpr ── primary ── intLit 2
    ├── 'multiplied' 'by'
    └── unaryExpr ── primary ── intLit 3
```

**Semantic:** `total = 1 + (2 × 3) = 7`.
**Expect:** `accept`; the value is `7`.

### P-02 — addition is left-associative

```natura
The total is 10 minus 3 minus 2.
```

```
addExpr
├── addExpr
│   ├── mulExpr ── 10
│   ├── 'minus'
│   └── mulExpr ── 3
├── 'minus'
└── mulExpr ── 2
```

**Semantic:** `(10 − 3) − 2 = 5`. **Expect:** `accept`; value `5`.

### P-03 — unary minus is right-associative

```natura
The value is negative negative 5.
```

**Semantic:** `-(-5) = 5`. **Expect:** `accept`; value `5`.

### P-04 — parentheses override

```natura
The total is (1 plus 2) multiplied by 3.
```

**Semantic:** `(1 + 2) × 3 = 9`. **Expect:** `accept`; value `9`.

### P-05 — conditional is right-associative

```natura
The grade is "high" if the score is at least 90 otherwise "middle" if the score is at least 60 otherwise "low".
```

```
condExpr
├── orExpr ── "high"
├── 'if' ── the score is at least 90
├── 'otherwise'
└── condExpr
    ├── orExpr ── "middle"
    ├── 'if' ── the score is at least 60
    ├── 'otherwise'
    └── condExpr ── "low"
```

**Semantic:** nested right. **Expect:** `accept`.

### P-06 — `and` binds tighter than `or`

```natura
The result is a and b or c.
```

```
orExpr
├── andExpr
│   ├── notExpr ── a
│   ├── 'and'
│   └── notExpr ── b
├── 'or'
└── andExpr ── c
```

**Semantic:** `(a and b) or c`. **Expect:** `accept` (with `a`, `b`, `c` Boolean).

---

## B. Positive — type expressions

### T-01 — union is left-associative and flat

```natura
Task: Accept a union

The input includes:
    a value, which is an Integer or a Text or a Boolean

The result is 1.
```

**Tree:** `typeExpr → atomType(Integer) 'or' atomType(Text) 'or' atomType(Boolean)`, read
`((Integer or Text) or Boolean)`.
**Semantic:** the set `{Integer, Text, Boolean}` (S-524) — the tree shape does not change the type.
**Expect:** `accept`. (T-209)

### T-02 — `optional` binds tighter than `or`

```natura
Task: Accept an optional union

The input includes:
    a value, which is an optional Integer or a Text

The result is 1.
```

**Tree:** `atomType(an optional Integer) 'or' atomType(a Text)`.
**Semantic:** `(optional Integer) or Text`. **Expect:** `accept`. (T-210)

### T-03 — a parenthesised union

```natura
Task: Accept a grouped union

The input includes:
    a value, which is an (Integer or Text), which may be omitted

The result is 1.
```
**Tree:** the `typeExpr` is `( Integer or Text )`, an `atomType`.
**Semantic:** the union, as one member, optional. **Expect:** `accept`.

---

## C. Positive — kind test and conversion

### K-01 — `is a` takes one atom; `or` after it is logical

```natura
Task: Test the kind

The input includes:
    a value, which is an Integer or a Text
    a flag, which is a Boolean

If the value is an Integer or the flag is true
    Store 1 as the matched.
The condition ends.

The result is 1.
```

**Tree:** `orExpr(cmpExpr(the value 'is' 'a' atomType(Integer)), 'or', andExpr(the flag is true))`.
**Expect:** `accept`. (T-211)

### K-02 — a union kind test needs parentheses

```natura
If the value is a (Integer or Text)
    Store 1 as the matched.
The condition ends.
```

**Tree:** `cmpOp → 'is' 'a' atomType('(' typeExpr ')')`.
**Expect:** `accept`. (T-212)

### C-01 — conversion target is one atom

```natura
The raw is "42".

Task: Convert or default

The value is the raw converted to Integer or 0.

The result is the value.
```

**Tree:** `orExpr(postfix(the raw 'converted' 'to' atomType(Integer)), 'or', andExpr(0))`.
**Semantic:** `(the raw converted to Integer) or 0`. **Expect:** `accept`. (T-213)

---

## D. Positive — ranges and comparisons

### R-01 — `between … and …` owns its `and`

```natura
If the score is between 1 and 10 and the flag is true
    Store 1 as the in range.
The condition ends.
```

**Tree:** `andExpr(cmpExpr(score 'is' 'between' 1 'and' 10), 'and', cmpExpr(flag is true))`.
**Expect:** `accept`.

### R-02 — non-associative comparison chains are rejected

```natura
The result is 1 is less than 2 is less than 3.
```
**Expect:** `reject : ChainedComparison` (S-442, S-450). (Negative N-01.)

### R-03 — a parenthesised bound

```natura
A Flag is an Integer between (1 plus 2) and 10.
```

**Tree:** `constraint → 'between' addExpr('(' expr ')') 'and' addExpr(10)`.
**Expect:** `accept`.

---

## E. Positive — postfix and aggregates

### A-01 — aggregate with `, or nothing`

```natura
The best is the maximum of the scores, or nothing.
```

**Tree:** `postfix(aggregateExpr(the maximum of the scores), ',' 'or' 'nothing')`.
**Semantic:** `(the maximum of the scores), or nothing`. **Expect:** `accept`.

### A-02 — `the first N of C`

```natura
The top three are the first 3 of the scores.
```

**Tree:** `aggregateExpr('the' 'first' addExpr(3) 'of' postfix(the scores))`.
**Expect:** `accept`.

### A-03 — `the elements of C from position i to j`

```natura
The middle is the elements of the scores from position 2 to 4.
```

**Tree:** `aggregateExpr('the' 'elements' 'of' postfix 'from' 'position' 2 'to' 4)`.
**Expect:** `accept`.

---

## F. Positive — statements and nesting

### S-01 — all eight categories in one program

```natura
A Score is an Integer between 0 and 100.

Tom is a Student.

The passing score is a constant 60.

Task: Record

Effects:
    State modification:
        Write to the program state.

Set Tom's score to 97.

If Tom's score is at least the passing score
    Store "pass" as the outcome.
The condition ends.
```

| Line | Category | Production |
|---|---|---|
| `A Score is …` | declaration | `aliasDecl` |
| `Tom is a Student.` | declaration | `entityDecl` |
| `The passing score is a constant 60.` | declaration | `constantDecl` |
| `Task: Record` | declaration | `taskDecl` |
| `Effects:` | declaration body | `effectsSection` |
| `Set … to …` | transition | `transition` (via V-005) |
| `If …` / `Store …` / `The condition ends.` | control flow + binding | `ifStmt`, `binding` |

**Expect:** `accept`; the eight categories are reachable (check [5]).

### S-02 — nested end markers close in LIFO order

```natura
Task: Nested

Try to run the task Something.
If the attempt fails
    If 1 is equal to 1
        Store 1 as the inner flag.
    The condition ends.
The condition ends.
The attempt ends.
```

**Tree:** `tryStmt → ifStmt → ifStmt → binding`; three `endMarker`s close inner-first.
**Expect:** `accept` (T-167 pattern).

---

## G. Negative

### N-01 — chained comparison

```natura
The result is 1 is less than 2 is less than 3.
```
**Expect:** `reject : ChainedComparison`.

### N-02 — a bound with a logical `and` and no parentheses

```natura
A Score is an Integer between 1 and 2 and 3.
```
**Expect:** `reject : UnclassifiableStatement` (T-214).

### N-03 — missing right operand

```natura
The total is 1 plus.
```
**Expect:** `reject : UnclassifiableStatement` — `addExpr` requires a `mulExpr` after `plus`; the line cannot
terminate, and continuation finds no operand on the next line.

### N-04 — a union where a single atom is required and no parentheses

```natura
If the value is a Integer or Text
```
**Expect:** the `or` is logical, so `Text` must be a Boolean expression; with `Text` a type name this is
`UnresolvedReference`/`TypeMismatch`, **not** a union kind test (S-708). The union form is `is a (Integer or Text)`.

### N-05 — an unregistered variant

```natura
Create a task that calculates the average.
```
**Expect:** `reject : UnclassifiableStatement` (X-002, S-671).

### N-06 — `List` is no longer tier 1

```natura
The scores are a List of Integers.
```
**Expect:** `accept` **only through the registry** — V-011 rewrites it to `a collection of Integers`. Parsing the
text directly against tier 1 without the registry yields `UnclassifiableStatement`. This is the intended tier
boundary (R-40); T-V011 asserts the rewrite is meaning-preserving.

---

## H. Boundary — continuation

### B-01 — trailing operator continues

```natura
The price is 10.
The tax is 2.

The total is the price plus
    the tax.
```
**Expect:** `accept`; one logical line (S-145, T-215).

### B-02 — a completed statement does not continue

```natura
The total is 10.
The tax is 2.
```
**Expect:** two statements. A following line beginning with `The` starts a new statement, not a continuation
(S-142).

### B-03 — continuation opener starts a new line's contribution

```natura
Store the students who passed as the passing students
    and the failures as the failing students.
```
**Expect:** `accept`; the second line begins with `and`, a continuation opener (S-146), so it continues the
`Store` line.

### B-04 — a comment does not break a continuation

```natura
The total is the price plus
    # the tax was computed earlier
    the tax.
```
**Expect:** `accept`; the comment line is removed before lexing (S-147, lexical note 1).

### B-05 — `Try` body begins on the next line

```natura
Task: Guarded

Try to run the task Something.
If the attempt fails
    Store 1 as the fallback.
The condition ends.
The attempt ends.
```
**Expect:** `accept`; no blank line required (T-162).

---

## I. Variant rewrite fixtures

| Variant input | Expected canonical | Entry |
|---|---|---|
| `the score of Tom` | `Tom's score` | V-001 |
| `5 is not in the scores.` | `not (5 is in the scores).` | V-002 |
| `Increase the total by 5.` | `the total becomes the total plus 5.` | V-003 |
| `Decrease the total by 5.` | `the total becomes the total minus 5.` | V-004 |
| `Set the age to 19.` | `the age becomes 19.` | V-005 |
| `Run Calculate the average with [1].` | `Run the task Calculate the average with [1].` | V-006 |
| `Run the task Calculate the average with [1].` | **unchanged** | — (idempotence, S-711) |
| `Find every score whose is at least 60.` | `Find all score whose is at least 60.` | V-007 |
| `Find any score whose is at least 60.` | `Find the first score whose is at least 60.` | V-008 |
| `a List of Integers` | `a collection of Integers` | V-011 |
| `either Integer or Text` | `an Integer or a Text` | V-012 |
| `the a students intersect the b students` | `the elements common to the a students and the b students` | V-014 |
| `the a students without the b students` | `the elements of the a students that are not in the b students` | V-015 |
| `Otherwise if c` | `Otherwise, if c` | V-016 |
| `1 + 2 * 3` | `1 plus 2 multiplied by 3` | V-017 |
| `the number of the scores` | `the count of the scores` | V-023 |
| `the sum of the scores` | `the total of the scores` | V-024 |

Each row is asserted by the corresponding `T-Vnnn` in the equivalence table (`Conformance_Test_Suite.md` §93).
The idempotence row has no `V` entry because it asserts that **no** entry applies.

---

## J. Coverage of this fixture set

| Area | Cases |
|---|---|
| Arithmetic precedence and associativity | P-01 … P-04 |
| Boolean and conditional | P-05, P-06 |
| Type union and optional | T-01 … T-03 |
| Kind test and conversion | K-01, K-02, C-01 |
| Range and comparison | R-01 … R-03 |
| Postfix and aggregates | A-01 … A-03 |
| Statements and nesting | S-01, S-02 |
| Negative | N-01 … N-06 |
| Continuation | B-01 … B-05 |
| Variant rewrite | 17 rows |

**Not executed.** No parser, compiler or runtime exists; these are normative fixtures.
