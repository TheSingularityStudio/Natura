# Semantic Contract Proposal — Natura 1.0 Core Definition v0.1

**Status:** PROPOSAL. Not normative. Defines the *meaning* of each core construct so that
two Agents translate the same source to the same behavior.

**Principle:** Every rule has (1) a precise definition, (2) a valid example, (3) an invalid
or ambiguous example where relevant, (4) a predictable semantic interpretation, and (5) a
corresponding test case. Rules that cannot be justified by current evidence are marked OPEN.

---

## 1. Values and Types

### 1.1 Core types

| Type | Values | Literal | Notes |
|---|---|---|---|
| `Number` | IEEE-754 double | `120`, `0.9` | Single numeric type. No separate int/float. |
| `Text` | Unicode string | `"Adult"` | Double-quoted. |
| `Boolean` | `true` / `false` | `true`, `false` | |
| `Nothing` | `nothing` | `nothing` | The null value. |
| `List<T>` | ordered sequence | `[1, 2, 3]` | Homogeneous element type. |
| `Record` | named fields | `{ name: "A", age: 22 }` | Field access `r.field`. |
| `Result<T, E>` | `ok(value)` / `error(e)` | `try expr` | See §5. |

### 1.2 Numeric semantics

- All `Number`s are IEEE-754 double precision. There is no separate integer type.
- `120 * 3 * 0.9` evaluates to `324.0` (the double nearest to 324).
- **Rendering rule (DI-003):** a `Number` is rendered as its shortest round-trip decimal
  representation, with a trailing `.0` **trimmed** if the value is integral. So `324.0`
  renders as `324`, and `87.2` renders as `87.2`.
  - This makes P-001's documented `324` and P-005's documented `180` correct.
  - **OPEN:** whether to trim `.0` or always show it. Recommended: trim, to match the
    documented expected outputs.

### 1.3 Division

- `/` is floating-point division. `436 / 5 = 87.2`.
- Division by zero is an **execution error** (see §5), not `nothing` and not infinity.

---

## 2. Binding and State (DI-002)

### 2.1 The model

- `Let <name> be <expr>` **creates** a binding in the current scope. The binding is
  **mutable by default** (see 2.2).
- `Set <name> to <expr>` **reassigns** an existing binding in the current scope.
- `Set` on an unbound name is a **compile-time error** (no implicit declaration).
- `Let` on an already-bound name in the same scope is a **compile-time error** (no shadowing
  in the same scope; shadowing in a nested scope is allowed).

### 2.2 Mutability

**Recommended:** bindings are mutable by default, but mutability can be restricted to
explicit locations. Two options:

- **Option A (recommended):** `Let` creates a mutable binding; `Set` reassigns it. Simple,
  matches P-004. Mutability is the default.
- **Option B:** `Let` creates an immutable binding; `Set` is only allowed on bindings
  declared with `Let mutable`. More explicit, but changes P-004's `Let total be 0` +
  `Set total to ...` (which would be an error under Option B).

**Recommendation: Option A.** It is the smallest change that makes P-004 valid, and it
matches the surface reading of the two keywords. Option B is more principled but requires
rewriting P-004 and adds a keyword.

### 2.3 Scope

- A binding is visible from its declaration to the end of the enclosing block.
- Loop body, function body, and `If`/`Otherwise` blocks each introduce a new scope.
- A loop iterator variable is scoped to the loop body and is **not** visible after the loop.
- A function parameter is scoped to the function body.

### 2.4 Loop-carried state

- A binding declared before a loop and reassigned inside the loop body is **loop-carried
  state**. Its value after the loop is its value after the last iteration.
- This is exactly P-004's `total`.

---

## 3. Control Flow

### 3.1 Conditional

- `If <cond>:` evaluates `<cond>`; if `true`, runs the `then` block; if `false`, runs the
  `Otherwise` block if present.
- `<cond>` must be `Boolean`. A non-Boolean condition is a **type error**.
- `Otherwise` is optional. If absent and the condition is `false`, nothing happens.

### 3.2 Loop

- `For each <var> in <list>:` iterates `<list>` in order. `<var>` is bound to each element.
- The loop body runs once per element.
- If `<list>` is empty, the body never runs.
- **OPEN:** whether a `Break`/`Continue` construct exists. Not in any sample; recommended
  deferred.

---

## 4. Functions

### 4.1 Definition and call

- `Define <name> from <params>:` defines a function. `<params>` is a comma-separated list.
- `<name> from <args>` calls it. The call syntax is identical in shape to the definition
  header; `Define` is the disambiguator (DI-012).
- Parameters are passed by value. Records and lists are passed by reference (mutation is
  visible to the caller) — **OPEN**, not exercised by any sample.

### 4.2 Return

- `Return <expr>` returns `<expr>` from the function.
- A function that reaches the end of its body without `Return` returns `nothing`.
- **OPEN:** whether a function must declare a return type. Not in any sample; recommended
  deferred.

---

## 5. Errors and Results (DI-009)

### 5.1 The model

- Every operation that can fail produces a `Result<T, E>`.
- `Result` has two constructors: `ok(value)` and `error(e)`.
- `try <expr>` evaluates `<expr>`; if it is a `Result`, it unwraps to the value on `ok`, or
  **propagates** the error to the enclosing `try`/function boundary on `error`.
- `is ok` / `is error` test a `Result` without unwrapping.

### 5.2 Error propagation

- An unhandled `error` propagates up to the nearest enclosing `try`, then to the function
  boundary, then to the program boundary.
- At the program boundary, an unhandled error is reported and the program exits with a
  non-zero status (DI-018).

### 5.3 Error vs Nothing vs Empty

These are **distinct** and must never be conflated:

| Concept | Type | Meaning |
|---|---|---|
| `nothing` | `Nothing` | A value that is absent/null. |
| Absent record field | `Record` access | Accessing a field not present is an **error**, not `nothing`. |
| Empty collection | `List<T>` | A list with zero elements. `count of []` is `0`. |
| Missing search result | `Result<T, E>` | A query that finds nothing returns `ok(empty_list)` or `error(not_found)` — **OPEN**, depends on the operation. |
| Execution error | `Result<T, E>` | An operation that failed. |

### 5.4 Null model (DI-008)

- `nothing` is the only null literal.
- `x is nothing` tests for `nothing`.
- A record field explicitly set to `nothing` is **present-but-null**, distinct from an
  absent field.
- Accessing an absent field is an **error** (`error(absent_field)`), not `nothing`.
- **OPEN:** whether `nothing` is assignable to any type (nullable) or only to `Nothing`.

---

## 6. Data Operations

### 6.1 Filter

- `<list> where <cond>` produces a new `List` containing the elements for which `<cond>`
  is `true`, in original order.
- `<cond>` is evaluated with the implicit element variable `it` bound to the current element.
- A bare field name in `<cond>` (e.g. `age`) is shorthand for `it.age` (DI-005).
- The source list is unchanged.

### 6.2 Sort

- `Sort <name> by <field> in <order>` sorts the binding `<name>` **in place** (DI-006).
- Sort is **stable** (equal keys preserve original order).
- `<field>` is evaluated per element with `it` bound.
- **OPEN:** whether `Sort` returns the sorted list (expression) or mutates (statement).
  Recommended: statement that mutates, matching P-003.

### 6.3 Count

- `count of <list>` returns the number of elements as a `Number`.

### 6.4 Take

- `Show the first N results` is `take(N)` then display. **Deferred** with grouping (DI-010).

---

## 7. Effects and Permissions (DI-009)

### 7.1 Effects

- `Read <name> from "<path>"` reads a file. It is an **effect**.
- `Save <expr> to "<path>"` writes a file. It is an **effect**.
- `Show <expr>` writes to stdout. It is an **effect**.

### 7.2 Permissions

- Every effect declares a required capability: `file_read`, `file_write`, `stdout_write`.
- `Require permission <capability>` declares that the program needs a capability.
- **Authorization is separate from semantics.** The program declares what it needs; the
  Execution Environment decides whether to grant it. A program that declares a capability
  it is not granted fails with `error(permission_denied)` **before** the effect runs.
- This keeps program semantics independent of runtime authorization (per the design's
  §2.3 boundary principle).

---

## 8. Rendering (DI-013)

- `Show <expr>` renders the value and writes it to stdout followed by a newline.
- Rendering rules:

| Type | Rendering |
|---|---|
| `Number` | shortest round-trip decimal, trailing `.0` trimmed |
| `Text` | the text itself, no quotes |
| `Boolean` | `true` / `false` |
| `Nothing` | `nothing` |
| `List<T>` | `[` + elements joined by `, ` + `]` |
| `Record` | `{ field: value, ... }` |
| `Result` | `ok(value)` / `error(e)` |

- **OPEN:** whether `Show` on a `List<Record>` uses the compact form above or a
  pretty-printed multi-line form (P-003's expected output is multi-line). Recommended:
  compact single-line for the core; pretty-printing is a rendering concern, not semantics.

---

## 9. Determinism Guarantees

- Same source + same inputs + same external conditions ⇒ same observable behavior.
- Non-deterministic sources (time, random, external services) must be declared explicitly.
- No silent guessing: any ambiguity is a compile-time error, not a default.
- Every rule above has a test in `Core_Test_Requirements.md`.
