# Natura Language Specification 0.4
## A Descriptive Programming Language

**Version:** 0.4 Draft  
**Status:** Evolving Draft — Semantic Scope, Task Semantics, and Collection Semantics Partially Specified  
**Language:** English  
**Design Philosophy:** Describe what should happen.

---

# Part I — Language Philosophy

## 1. Introduction

Natura is a descriptive, general-purpose programming language designed to express computational logic through natural English.

Rather than requiring programmers to write a sequence of rigid commands, Natura allows them to describe entities, properties, relationships, rules, and actions.

The language aims to combine:

- Natural English expressions
- Deterministic program execution
- Flexible syntax
- Strong semantic analysis
- Hybrid type inference
- AI-assisted development
- Platform-independent execution

## 2. Fundamental Principles

### 2.1 Descriptive Expression

Programs should describe what exists, what is expected, and what should happen.

### 2.2 Semantic Precision

Every valid program must have a deterministic interpretation.

Natural language flexibility must never introduce unpredictable execution.

### 2.3 Flexible Syntax

Multiple approved English expressions may represent the same semantic operation.

### 2.4 Deterministic Execution

AI assistance may help interpret source code, but executable programs must be represented in a deterministic intermediate form.

### 2.5 Gradual Explicitness

Programmers may rely on automatic inference or provide explicit declarations whenever precision is necessary.

---

# Part II — Basic Syntax

## 3. Source Code Structure

Natura source code consists of semantic statements and declarations.

Punctuation is optional where sentence boundaries remain unambiguous.

Example:

    The temperature is 25 degrees

    The humidity is 60%

    The air conditioner is turned off

Blank lines improve readability but do not independently terminate semantic scopes.

## 4. Identifiers

Identifiers represent entities, variables, properties, tasks, and other named elements.

Examples:

    temperature
    student
    student records
    highest score
    registration date

Names may contain multiple words.

A name must be distinguishable from ordinary descriptive text through its syntactic role and semantic context.

## 5. Literals

Natura supports the following fundamental values:

| Type | Example |
|---|---|
| Integer | 18 |
| Decimal | 25.5 |
| Text | "Hello, world!" |
| Boolean | true / false |
| Null | nothing |
| List | [10, 20, 30] |

Additional literal types may include dates, times, durations, and structured values.

## 6. Statements

Statements describe facts, declarations, assignments, queries, or operations.

Examples:

    Tom is 18 years old.

    The temperature is 25 degrees.

    The system is currently active.

A statement must be semantically interpretable without relying on arbitrary assumptions.

---

# Part III — Semantic Core

## 7. Entities

An Entity represents an identifiable thing.

Entities may represent:

- People
- Objects
- Places
- Organizations
- Events
- Abstract concepts
- Software resources

Example:

    Tom is a student.

    The school is an organization.

    Registration is an event.

An entity may have a unique identity independent of its properties.

## 8. Properties

Properties describe characteristics or values associated with entities.

Example:

    Tom's age is 18.

    Tom's score is 95.

    The school's name is "Central High School".

Properties may be mutable or immutable.

A property can be explicitly declared:

    Tom's age is an Integer.

    Tom's age cannot be changed after registration.

## 9. Relationships

Relationships describe connections between entities.

Example:

    Tom belongs to Class A.

    Class A belongs to the school.

    Every student belongs to a class.

Relationships may be one-to-one, one-to-many, or many-to-many.

## 10. Rules

Rules describe conditions under which facts are considered true.

Example:

    A student passes when their score is at least 60.

    A student receives an award when their score is above 95.

Rules are distinct from actions.

A rule does not automatically imply that an external operation should occur.

## 11. Actions

Actions describe operations that change state or interact with the external environment.

Example:

    Create a new student account.

    Send a welcome message.

    Save the registration date.

Actions may have side effects and must be distinguishable from ordinary factual descriptions.

## 12. Constraints

Constraints define conditions that must remain satisfied.

Example:

    A student's score must be between 0 and 100.

    Every student must have a unique identification number.

    A bank account cannot have a negative balance.

Constraints may be checked during compilation, execution, or both.

---

# Part IV — Language Constructs

## 13. Variable Declaration and Assignment

Natura supports implicit declarations.

    The age is 18.

    The name is "Tom".

Explicit declarations are also supported.

    The age is an Integer, initially 18.

Assignments to existing properties use expressions such as:

    Set the age to 19.

    The age becomes 19.

The exact distinction between initialization, assignment, and state transition is enforced by semantic analysis.

## 14. Conditions

Conditions may be expressed descriptively.

    A student passes when their score is at least 60.

    A student fails when their score is below 60.

Conditional actions:

    If the student passes
        Add them to the successful students list.

    Otherwise
        Record the failure.

The conditional scope is determined by semantic structure, not indentation alone.

## 15. Tasks

Tasks represent reusable computational operations.

Example:

    Task: Calculate the average score

    The input is a collection of scores.

    The result is the total score divided by
    the number of scores.

Task invocation must be explicit:

    Run the task Calculate the average score with scores: [85, 92, 76].

A Task declaration defines an operation; it does not execute the operation. Mentioning or referencing a Task does not invoke it. Tasks may accept multiple inputs and return one or more results.

## 16. Queries

Queries retrieve information from the program's data model.

Examples:

    Find all students whose scores are above 90.

    Which student has the highest score?

    How many students passed?

    Find the average score of Class A.

Queries should return typed values or collections.

## 17. Collections

Natura supports common collection types.

Example:

    The students are [Tom, Alice, Jack].

    The scores are [85, 92, 76].

Collection operations:

    Find every student who passed.

    Add Alice to the students list.

    Remove Jack from the students list.

    Sort the scores from highest to lowest.

## 18. Iteration

Iteration describes repeated operations.

    For every student in the class

        Calculate their final score.

        Record their result.

Other supported forms:

    Repeat 10 times.

    Continue until the task is complete.

The precise iteration behavior must be defined by the semantic representation.

## 19. Events

Events describe behavior triggered by occurrences.

Example:

    Whenever a new student registers

        Create a student account.

        Record the registration date.

        Send a welcome message.

Event handlers must define their trigger, execution scope, and error behavior.

## 20. Time and Scheduling

Natura should support time-based descriptions.

Example:

    The report is generated every morning.

    Send a reminder three days before the deadline.

    Run the cleanup task at midnight.

Scheduling expressions must resolve to explicit time and timezone semantics.

---

# Part V — Type System

## 21. Type Inference

Types are inferred whenever sufficient information is available.

    The age is 18.

    The name is "Tom".

    The scores are [85, 92, 76].

## 22. Explicit Types

Programmers may explicitly specify types.

    The age is an Integer.

    The name is Text.

    The scores are a List of Integers.

## 23. Custom Types

Custom types describe structured entities.

    A Student is a person with:

        a name
        an age
        a score
        an enrollment status

## 24. Type Constraints

Types may include restrictions.

    The score is an Integer between 0 and 100.

    The age is a positive Integer.

Invalid values must be rejected or handled according to the declared error policy.

## 25. Type Conversion

Safe conversions may occur implicitly.

Ambiguous or potentially lossy conversions require explicit expressions.

Example:

    Convert the age into Text.

---

# Part VI — Scope and References

## 26. Semantic Scope

Semantic scopes define which declarations, variables, and statements belong together.

Scopes may be introduced by:

- Task declarations
- Entity definitions
- Event handlers
- Conditional structures
- Collection operations
- Explicitly defined blocks

A scope must have a determinable boundary.

Indentation is primarily a readability convention and must not be the sole source of semantic meaning.

## 27. Contextual References

Natura supports contextual references.

Example:

    Tom is a student.

    He is 18 years old.

    His score is 95.

Pronouns must resolve to an unambiguous entity.

If multiple possible references exist, the compiler must request clarification or report an error.

## 28. Explicit References

Programmers may always use explicit entity names.

    Tom's score is 95.

Explicit references take precedence over inferred references.

---

# Part VII — Expressions and Logic

## 29. Arithmetic

Natura supports:

    The total is the price plus the tax.

    The difference is the final score minus the initial score.

    The area is the length multiplied by the width.

    The average is the total divided by the count.

Standard mathematical notation may also be used where appropriate.

## 30. Comparisons

Supported comparisons include:

- Equal to
- Not equal to
- Greater than
- Less than
- At least
- At most
- Between

Example:

    The score is at least 60 and at most 100.

## 31. Logical Operations

Natura supports:

- AND
- OR
- NOT

Example:

    A student qualifies when their score is above 90
    and their attendance is above 95%.

Operator precedence must be explicitly defined.

Parentheses may be used to eliminate ambiguity.

---

# Part VIII — Errors and Safety

## 32. Compilation Errors

The compiler must identify:

- Undefined references
- Ambiguous expressions
- Invalid types
- Unresolved scopes
- Invalid operations
- Unsatisfied compile-time constraints

## 33. Runtime Errors

Runtime errors include:

- Missing resources
- Invalid external responses
- Division by zero
- Failed operations
- Unexpected state changes

## 34. Error Handling

Natura should support descriptive error handling.

Proposed syntax:

    Try to retrieve the weather information.

    If the request fails

        Record the error.

        Use the previously saved weather information.

The final exception-handling syntax remains subject to further specification.

---

# Part IX — AI Assistance

## 35. AI Assistant Responsibilities

The AI assistant may:

- Interpret non-standard expressions
- Suggest equivalent syntax
- Detect possible ambiguities
- Explain compiler errors
- Suggest corrections
- Help generate standard Natura code

## 36. Execution Restrictions

The AI assistant must not silently alter executable program semantics.

AI-generated interpretations must be validated and converted into deterministic program representations.

Previously validated programs must remain executable without an AI connection.

---

# Part X — Compiler Architecture

## 37. Compilation Pipeline

The proposed architecture is:

1. Source Code Processing
2. AI-assisted Interpretation
3. Lexical and Syntactic Analysis
4. Semantic Analysis
5. Scope and Reference Resolution
6. Type Checking
7. Intermediate Representation Generation
8. Execution or Compilation

## 38. Intermediate Representation

All accepted surface expressions must map to a unified internal representation.

Different natural English expressions with equivalent meanings should produce equivalent semantic structures.

## 39. Runtime Independence

The runtime must not require an AI model to interpret already validated program instructions.

---

# Part XI — Design Principles and Open Questions

The following areas require additional specifications before Natura 1.0:

1. Exact semantic scope boundaries.
2. Temporal semantics and historical states.
3. Mutability and immutable values.
4. Function composition and return semantics.
5. Concurrency and asynchronous execution.
6. Memory and resource management.
7. Module and package systems.
8. Security and permissions.
9. Standard library design.
10. Formal grammar and parser implementation.
11. AI interpretation protocols.
12. Backward compatibility and versioning.

These are recognized design areas, not yet finalized language features.

---

# Appendix A — Complete Example

    A Student is a person with:
        a name
        an age
        a score between 0 and 100

    A student passes when their score is at least 60.

    A student receives an award when their score is above 95.

    Task: Register a new student

    The input is a student's name and age.

    A new student is created with an initial score of 0.

    Their enrollment status is active.

    The new student is added to the student records.

    The result is the newly created student.

    Task: Generate a class report

    The input is a collection of students.

    The report contains:
        the total number of students
        the average score
        the highest score
        the number of students who passed

    The report is returned to the caller.

    Whenever a student's score changes

    Their result is recalculated.

    If the student passes
        Their status is recorded as passed.

    If the student receives an award
        They are added to the award list.

---

**Natura 0.3 — End of Draft Specification**

*Describe the world. Define its rules. Let computation follow.*


---

# Part XII — Natura 0.4 Semantic Scope and Task Semantics

**Status:** Confirmed design decisions for the 0.4 draft.  
**Note:** This part records decisions made during the 0.4 design process. It does not claim that every surface form shown here is already part of a finalized formal grammar. Where exact syntax is still under discussion, the examples are illustrative.

## 40. Semantic Scope

### 40.1 Scope Principles

Natura uses semantic boundaries rather than indentation alone to determine scope. Indentation remains a readability convention.

The following rules govern scope boundaries:

- **S-01 — Same-Level Declaration Termination:** A new declaration at the same semantic level terminates the preceding same-level structure.
- **S-02 — Cross-Category Same-Level Termination:** The same-level termination rule applies even when the new declaration belongs to a different structural category.
- **S-03 — Ordinary Statements Do Not Terminate Scope:** Properties, calculations, descriptions, and behavior statements do not independently terminate the current structure.
- **S-04 — Return to Parent Scope:** When a nested structure is explicitly closed, semantic parsing returns to its parent scope.
- **S-05 — Nested Scope Protection:** A new declaration must not cross an unclosed nested scope to terminate a parent structure. If its intended scope cannot be determined, an explicit closure is required.
- **S-06 — Optional Explicit Closure:** Explicit end markers are an optional disambiguation mechanism for top-level structures. Top-level structures may also end implicitly.
- **S-07 — Strict Closure Order:** Nested structures must close in last-opened, first-closed order. An outer structure cannot be closed while an inner structure remains open.
- **S-08 — Nested Structures Require Explicit Closure:** Blank lines, ordinary statements, and new top-level or same-level declarations do not implicitly close a nested structure. An unclosed nested structure at end of file is a compilation error.
- **S-09 — Canonical End Marker:** The canonical explicit closure form is `The [structure] ends.`, such as `The condition ends.` or `The task ends.`
- **S-10 — Required Article in End Marker:** The canonical form requires `The`. Forms such as `Condition ends.` and `End condition.` are not accepted as canonical Natura 0.4 forms.
- **S-11 — Top-Level Termination:** A top-level structure may end through a new same-level declaration, an explicit end marker, or the end of the source file.

These rules must be interpreted together with declaration categories and parent-scope relationships. “Same level” is a semantic relationship, not merely a visual indentation comparison.

### 40.2 Declaration Registry and Forms

- **S-12 — Structural Declaration Registry:** The language implementation maintains a registry of structural declaration categories and their recognized forms.
- **S-13 — Canonical Declaration Forms:** Each structural category has a canonical declaration form. Candidate forms include `Task: ...`, `Rule: ...`, `Whenever ...`, `If ...`, `For each ...`, and `Type: ...`. The complete registry and exact forms remain subject to formal grammar work.
- **S-14 — Approved Declaration Variants:** Approved natural-language variants may map to the same semantic declaration. For example, `Task: Calculate the average` and `Create a task that calculates the average` may represent the same declaration when both forms are explicitly approved.
- **S-15 — Natural Declaration Flexibility:** Natural-language expressions such as `I want a task to calculate the average` may be accepted only through a defined mapping mechanism. Arbitrary English prose is not automatically executable code.
- **S-16 — AI Interpretation Authority:** AI may suggest transformations, explain candidate meanings, and detect ambiguity. AI must not independently choose an ambiguous program intention, change program behavior, or silently insert an uncertain structure into a program. Any accepted transformation must pass deterministic parsing, semantic analysis, and type checking.
- **S-17 — Semantic Declaration Classification:** Declaration categories must be classified explicitly. An ordinary statement must not be promoted to a structural declaration merely because its wording resembles one. Ambiguous classification must be resolved by deterministic grammar and context; otherwise compilation must fail or clarification must be requested.
- **S-18 — Independent Declaration Categories:** Different declaration categories may have different scope rules. `Type` is an independent declaration category and does not become a child structure of a `Task` merely because it appears textually inside a Task body. Types belong to the declaration-level region by default. Local type declarations, if desired, require a separately specified mechanism.
- **S-19 — Declaration Region:** The declaration region contains declarations such as `Type`, `Entity`, `Task`, `Rule`, and `Event`. Declarations may appear in any order unless a declared dependency imposes an ordering constraint.
- **S-20 — Multi-Pass Semantic Analysis:** The proposed semantic pipeline consists of:
  1. Declaration discovery.
  2. Symbol registration.
  3. Reference resolution.
  4. Semantic and type checking.
  5. Generation of validated intermediate representation (IR).
- **S-21 — Declaration Order Independence:** Declaration order does not affect program meaning when no semantic ordering dependency exists. All references must still resolve successfully.

## 41. Declaration Dependencies

- **S-22 — Declaration Dependencies:** Dependencies between declarations are permitted and must be represented explicitly in the compiler's dependency model.
- **S-23 — Forward References:** Forward references are permitted. They are resolved after declaration discovery and symbol registration.
- **S-24 — Self-Reference:** A type may refer to itself, such as a `Person` type whose `parent` property is also of type `Person`.
- **S-25 — Mutual References:** Types may refer to one another. Mutual type references are not automatically treated as errors.
- **S-26 — Unresolved References:** A reference to a nonexistent declaration is an error. The compiler or AI assistant must not silently invent a type or declaration to satisfy it.
- **S-27 — Dependency Categories:** The dependency model distinguishes at least Type Reference, Entity Relationship, Task Dependency, Rule Dependency, and Initialization Dependency.
- **S-28 — Rule Dependency Layers:** Ordinary Standard Rules must not contain circular dependencies. A future, separately specified Recursive Rules mechanism may permit selected forms of recursion. That mechanism is reserved for future design and is not implied to be implemented in 0.4.
- **S-29 — Dependency Graph:** The compiler constructs a dependency graph for declarations and executable relationships.
- **S-30 — Circular Rule Detection:** The compiler detects circular dependencies among ordinary Rules, reports the cycle path, and rejects the invalid dependency structure.
- **S-31 — Deterministic Rule Evaluation:** Ordinary Rule evaluation is deterministic. Given the same program, inputs, state, and declared environment, evaluation must produce the same result. It must not depend on AI discretion, unspecified evaluation order, undeclared external state, or hidden dependencies.
- **S-32 — Task Dependency Layers:** Ordinary Standard Tasks must not have circular execution dependencies. A future Recursive Tasks mechanism may support explicitly declared recursion conditions, termination conditions, and execution semantics. This is reserved for future design.
- **S-33 — Task Dependency Graph:** The compiler constructs a Task dependency graph and uses it to determine execution dependencies.
- **S-34 — Circular Task Detection:** The compiler detects circular execution dependencies among ordinary Tasks, reports the complete cycle path, and prevents generation of an executable program.
- **S-35 — Deterministic Task Scheduling:** Task execution order is determined by dependencies and explicit execution rules. Independent Tasks may run concurrently only when concurrency does not change the program's defined observable semantics.

## 42. Task Definition, Invocation, and Execution

- **S-36 — Task Definition and Invocation Separation:** Defining a Task does not execute it. Task definition, invocation, and execution are distinct semantic stages.
- **S-37 — No Implicit Invocation:** Mentioning a Task, referring to its name or result, declaring a dependency on it, or describing its purpose does not invoke it. Execution requires an explicit invocation form.
- **S-38 — Invocation Result Identity:** An invocation produces a result identity that can be explicitly bound to a name or used by a subsequent operation. Invocation and result binding are distinct operations.

Canonical illustrative example:

```text
Task: Calculate the average

The input is a collection of scores.

The result is the total divided by the number of scores.

Run the task Calculate the average with scores: [80, 90, 100].

Store the result as the average score.
```

The declaration defines the Task. The `Run` statement invokes it. The `Store` statement binds the produced result. Exact invocation grammar remains subject to formalization.

## 43. Task Caching

- **S-39 — Explicit Task Caching:** Task results are not cached by default. A Task may explicitly declare that its result is eligible for caching. Permission to cache does not require an implementation to cache.
- **S-40 — Cache Validity:** A cached result may be reused only when all inputs and relevant dependencies or state are equivalent under a defined cache-validity model. Textual similarity between calls is not sufficient.
- **S-41 — Caching Must Preserve Semantics:** Caching must not change observable program behavior or skip required side effects. Effectful Tasks are not cacheable by default unless a future specification defines safe caching semantics for the relevant effects.

Illustrative declaration:

```text
Task: Calculate the average

The input is a collection of scores.

The result is the total divided by the number of scores.

The result may be cached.
```

## 44. Task Effects

- **S-42 — Task Effect Classification:** Tasks are classified as either `Pure` or `Effectful`.
  - A Pure Task performs computation without modifying external state or interacting with external systems.
  - An Effectful Task may modify state or interact with external systems.
- **S-43 — Explicit Effect Declaration:** An Effectful Task must explicitly declare its effects.
- **S-44 — Pure Task Restrictions:** A Pure Task must not modify external state, write files, send network requests or notifications, or perform other undeclared external operations.
- **S-45 — Effectful Task Restrictions:** An Effectful Task's actual operations must remain within its declared effects.
- **S-46 — Effect-Aware Optimization:** The compiler must account for effects before caching, parallelizing, reordering, or otherwise optimizing Task execution.

### 44.1 Hybrid Effect Declarations

- **S-47 — Hybrid Effect Declaration:** An Effectful Task declares both effect categories and the specific permitted operations within each category.
- **S-48 — Effect Category Registry:** Natura maintains an extensible effect-category registry. Initial categories include File Access, Network Access, State Modification, Notifications, Process Execution, Device Access, and Database Access.
- **S-49 — Effect Specification:** Each specific effect must map to a checkable permission or capability. For example, permission to read files from a named reports folder does not imply permission to read the entire file system.
- **S-50 — Effect Declaration Enforcement:** Runtime enforcement rejects undeclared operations and operations outside the declared scope. An unclear effect declaration must be clarified or rejected.
- **S-51 — Effect Propagation:** If a Task invokes another Task with effects, the caller's effect model must account for those effects. Calling another Task must not bypass effect declarations or permissions.

Illustrative example:

```text
Task: Generate a report

Effects:
    File access:
        Read files from the reports folder.
        Create files in the reports folder.

    Notifications:
        Send a notification when the report is ready.
```

The effect categories and operation descriptions above are illustrative. Their exact permission representation and runtime enforcement model require further specification.

## 45. Task Error Handling

- **S-52 — Default Failure Behavior:** An unhandled error stops the current Task's remaining operations and is reported to the caller. The Task must not be represented as successful.
- **S-53 — Explicit Recovery Strategy:** A developer may define an explicit recovery strategy using approved descriptive constructs. Recovery behavior is part of the program and must not be improvised by an AI model at runtime.
- **S-54 — Error Propagation:** An unhandled error in a called Task propagates to its caller. The caller stops by default but may define an explicit handling strategy.
- **S-55 — Error and Result Separation:** Successful results and errors have distinct semantic identities. An error must not be treated as a normal result unless the program explicitly defines a conversion or representation.
- **S-56 — Recovery Determinism:** Recovery behavior must be deterministic under the same error, inputs, program, and relevant state.

Illustrative example:

```text
Task: Generate a report

Read the source data.

If calculating the average fails
    Return an error explaining the problem.
Otherwise
    Save the report.
```

This example illustrates intent only. The exact error-handling grammar, including branch closure, remains governed by the structural scope rules and future grammar formalization.

## 46. Task Return Values

- **S-57 — Default Single Result:** A Task returns one result by default. The result is identified by the Task's result declaration.
- **S-58 — Named Multiple Results:** A Task may explicitly declare multiple named results. Each result is independently addressable by its declared name.
- **S-59 — Result Identity:** Every returned result has a distinct semantic identity. Similar names do not make two results identical.
- **S-60 — Result Availability:** Normal results become available only after successful Task completion. Failed Tasks propagate errors according to the error-handling rules.
- **S-61 — Result Type Consistency:** Every result must have a determinable type. If control-flow paths could produce different types, explicit type declarations or deterministic type inference must resolve the difference.

Illustrative example:

```text
Task: Analyze the scores

The input is a collection of scores.

Results:
    The average is the total divided by the number of scores.
    The highest score is the largest score.
    The lowest score is the smallest score.
```

## 47. Task Parameters and Argument Binding

- **S-62 — Hybrid Parameter Model:** Task invocation supports positional arguments, named arguments, or a combination of both.
- **S-63 — Positional Arguments:** Positional arguments bind to parameters according to the parameter declaration order.
- **S-64 — Named Arguments:** Named arguments bind by parameter name and do not depend on declaration order.
- **S-65 — Mixed Argument Binding:** Positional and named arguments may be combined subject to deterministic binding:
  - Positional arguments precede named arguments.
  - A parameter cannot receive more than one argument.
  - An argument cannot bind to an undeclared parameter.
  - All required parameters must be supplied.
  - Ambiguous binding is a compilation error.
- **S-66 — Parameter Type Consistency:** Each argument must satisfy the type of its bound parameter. An ambiguous or unsafe conversion must not be invented by the AI assistant.

Illustrative calls:

```text
Run Calculate the average with [80, 90, 100].

Run Calculate the average with scores: [80, 90, 100].

Run Generate a report with "December" and format: "PDF".
```

## 48. Default Parameter Values

- **S-67 — Required Parameters by Default:** Parameters are required unless explicitly declared otherwise.
- **S-68 — Explicit Default Values:** A parameter may declare a default value. A parameter with a default may be omitted from an invocation.
- **S-69 — Default Value Type Consistency:** A default value must satisfy the declared or inferred parameter type.
- **S-70 — Explicit Argument Overrides:** When an argument is supplied, it takes precedence over the parameter's default value.
- **S-71 — Default Value Determinism:** Default values must be deterministic. They must not implicitly depend on current time, randomness, or undeclared external state.

Illustrative declaration:

```text
Task: Generate a report

The input includes:
    a title
    a format, which is PDF by default.
```

## 49. Parameter Optionality and Nullability

- **S-72 — Parameter Optionality:** Whether an argument may be omitted is independent of whether its value may be empty. Parameters are required by default unless omission is explicitly permitted.
- **S-73 — Parameter Nullability:** Whether a parameter accepts an explicit null value is independent of optionality. Parameters do not accept null by default.
- **S-74 — Missing and Empty Distinction:** Natura distinguishes at least:
  - `Missing`: no argument was supplied.
  - `Null`: an argument was supplied with an explicit absence-of-value marker.
  - `Value`: an argument was supplied with a non-null value.

  These states must not be conflated. The exact canonical surface spelling for `Null` remains subject to literal and type-system specification.
- **S-75 — Default Value Interaction:** A default value is used when an argument is missing and the parameter has a default. An explicitly supplied `Null` must not be replaced by the default; it must instead be accepted or rejected according to the parameter's nullability.

Illustrative declaration:

```text
Task: Create a user profile

The input includes:
    a name, which is required.
    a nickname, which may be omitted.
    a biography, which may be empty.
    a secondary email, which may be omitted and may be empty.
```

In this example, “may be empty” denotes nullability, not an empty text string. A separate distinction between null and an empty string or empty collection must be specified by the relevant types and literal rules.

---

# Part XIII — Open Questions for Future Specification

The following topics remain unresolved and must not be treated as finalized 0.4 features:

1. Formal collection grammar and canonical surface forms. The core collection semantics, cardinality constraints, and operation families are recorded in Part XIV; exact parser grammar and some edge-case policies remain open.
2. Exact canonical grammar for every structural declaration and approved natural-language variant.
3. Formal definition of “same semantic level” and its interaction with independent declaration categories.
4. Exact syntax and semantics for local type declarations, if supported.
5. Formal `Missing`, `Null`, empty text, and empty collection type representations.
6. Complete parameter declaration grammar and the interaction between optional parameters and default values.
7. Cache keys, dependency invalidation, and cache lifetime.
8. Full effect taxonomy, capability representation, permission inheritance, and runtime enforcement.
9. Transaction boundaries and rollback behavior for Effectful Tasks.
10. Exact error types, error matching, propagation, and recovery grammar.
11. Concurrency guarantees and ordering of observable effects.
12. Formal grammar, parser behavior, and a conformance test suite for scope, Task, and collection rules.
13. Exact selection semantics for `Find any`, deterministic ordering of Set-operation results, and precise empty-aggregate result types.
14. Detailed semantics for collection mutation atomicity, lazy evaluation failure/cancellation, and resource-limit interaction.
15. Transactional guarantees for `Before commit` Rule evaluation and cross-collection consistency.

These questions require explicit design decisions before they can be considered normative language features.

---


---

# Part XIV — Natura 0.4 Collection Semantics

**Status:** Assistant-selected design decisions adopted as the current 0.4 design draft.  
**Note:** The rules below record the collection model developed after the initial 0.4 specification. Examples are illustrative; exact canonical grammar, parser productions, and unresolved edge-case policies remain subject to formalization.

## 50. Collection Parameters and Cardinality

- **S-76 — Variable-Length Collections:** A collection parameter is variable-length by default. Unless constrained otherwise, it may contain zero, one, or more elements.
- **S-77 — Collection Cardinality Constraints:** A collection may declare an exact element count, a minimum count, a maximum count, or a range. These constraints are independent of the element type.
- **S-78 — Empty Collection Semantics:** An empty collection is a valid collection value unless a cardinality constraint excludes it. An empty collection is distinct from `Missing` and `Null`.
- **S-79 — Element Type Consistency:** A collection is homogeneous by default. Every element must satisfy the declared element type. Mixed types require an explicit union or other explicitly declared element type.
- **S-80 — Element Constraints:** A collection may impose constraints on every element. Element constraints are independent of collection cardinality constraints.
- **S-81 — Collection Element Nullability:** Collection nullability and element nullability are independent. A collection does not accept `Null` by default, and its elements do not accept `Null` by default. Each must be explicitly declared nullable when needed.

Illustrative declarations:

```text
Task: Analyze examination results

The input includes:
    scores, which is a collection of Integers
        containing between 1 and 100 elements.

Every score must be between 0 and 100.
```

A nullable element type does not make the collection itself nullable:

```text
The input is a collection of nullable Integers.
```

## 51. Collection Structure and Identity

- **S-82 — Ordered Collection Default:** The ordinary collection type preserves element order. Traversal follows the collection's defined order.
- **S-83 — Duplicate Element Policy:** Ordinary ordered collections permit duplicate elements. A `Set` does not contain duplicate elements, with uniqueness determined by the element type's equality semantics. Removing elements by a condition removes all matching elements by default unless a narrower removal target is specified.
- **S-84 — Nested Collections:** Collections may contain other collections. Nesting depth is not fixed by the language, but remains subject to type checking and runtime resource limits.
- **S-85 — Homogeneous Collection Default:** Collection elements must share the declared element type. A collection that permits multiple types must declare the permitted union or common type explicitly.
- **S-86 — Deterministic Set Iteration:** Set equality is independent of element order and Set elements are unique. For deterministic traversal, the current design preserves first-insertion order. Removing and then re-adding an element places it at the end of that iteration order.

Illustrative values:

```text
The scores are [80, 90, 80, 100].

The unique scores are a Set of [80, 90, 80, 100].

The class scores are:
    [80, 90, 85]
    [76, 88, 92]
    [95, 91, 87]
```

The Set's equality semantics do not depend on order, even though its deterministic traversal uses first-insertion order.

## 52. Basic Collection Operations

- **S-87 — Adding Elements:** Adding an element to an ordered collection places it at the end by default. Set insertion preserves uniqueness.
- **S-88 — Removing Elements:** Removal may identify an element directly or use a predicate. Predicate-based removal removes every matching element by default.
- **S-89 — Replacing Elements:** Replacement must identify its target by an unambiguous element identity, index, or predicate with a defined selection rule. An ambiguous target is an error.
- **S-90 — Filtering:** Filtering produces a new collection by default and does not mutate the source collection.
- **S-91 — Finding:** Collection queries distinguish `Find all`, `Find the first`, `Find any`, and `Find none`. `Find all` returns all matching elements; `Find the first` returns the first matching element in the collection's traversal order; `Find any` requests one matching element without promising which matching element is selected; `Find none` checks that no matching element exists. The exact selection policy for `Find any` must be formalized so that it does not violate deterministic execution.
- **S-92 — Membership:** Membership checks whether an element belongs to a collection and returns a Boolean result.

Illustrative operations:

```text
Add 95 to the scores.

Remove every score below 60 from the scores.

Replace the first score with 100.

Store all scores above 90 as excellent scores.

Check whether 95 is in the scores.
```

## 53. Transformation, Ordering, and Set Operations

- **S-93 — Mapping:** Mapping applies a transformation to each element and produces a new collection. The source collection remains unchanged.
- **S-94 — Transformation Type:** The resulting collection's element type is determined by the transformation expression and must be statically or otherwise deterministically established.
- **S-95 — Sorting:** Sorting produces a new ordered collection by default. Ascending and descending order are supported. Elements with equal sort keys retain their original relative order.
- **S-96 — Combining Collections:** Combining ordered collections preserves the order of the first collection followed by the order of the second collection.
- **S-97 — Set Operations:** Sets support union, intersection, and difference. These operations follow Set equality semantics. The deterministic traversal order of their resulting Sets remains subject to formal specification.

Illustrative expressions:

```text
Create a collection containing twice each score.

Sort the scores from lowest to highest.

Combine the scores from Class A and Class B.

Find the students who belong to both Class A and Class B.
```

## 54. Aggregation

- **S-98 — Aggregation:** Collections support `Count`, `Sum`, `Average`, `Minimum`, `Maximum`, and logical aggregation operations such as `Any` and `All`. Each operation has a defined input and result type. An operation whose mathematical or logical result is undefined for an empty collection must produce an explicit error or an explicitly typed no-value result; it must not silently substitute an arbitrary value such as zero. Exact empty-aggregate result types remain subject to formalization.

## 55. Mutation and Determinism

- **S-99 — Non-Mutating Operations by Default:** Collection transformations, filtering, mapping, sorting, and other result-producing operations create new collections by default.
- **S-100 — Explicit Mutation:** Mutating a collection must be expressed as an explicit operation. Mutation is not inferred merely because an expression mentions a collection.
- **S-101 — Deterministic Collection Operations:** Given the same program, input values, relevant state, and execution environment, collection operations must produce the same observable result. Any operation whose selection or ordering policy is not yet fully specified must be resolved before it is treated as a fully normative feature.

## 56. Advanced Collection Evaluation

- **S-102 — Composable Collection Expressions:** Multiple collection operations may be composed into one expression. The compiler must resolve the operation sequence and its types deterministically.
- **S-103 — Expression Equivalence:** A composed collection expression and an equivalent sequence of intermediate operations must produce the same observable result, provided their operation order and semantics are identical.
- **S-104 — Eager Evaluation:** Ordinary collection expressions use eager evaluation by default.
- **S-105 — Explicit Lazy Evaluation:** Lazy evaluation must be explicitly requested. A lazy collection represents a deferred computation rather than an already materialized collection.
- **S-106 — Lazy Evaluation Semantics:** Lazy collection computations are pure by default. They must not repeat undeclared side effects, and their replay behavior and dependencies must be defined.
- **S-107 — Explicit Infinite Collections:** Infinite collections may be declared explicitly. They must be represented lazily and must not be eagerly materialized in full.
- **S-108 — Finite Consumption of Infinite Collections:** An infinite collection may be consumed through operations with a finite bound, such as taking the first 100 elements.
- **S-109 — Termination Requirements:** An operation that requires exhausting an infinite collection is not guaranteed to terminate. The runtime must support execution limits and cancellation, and the compiler may warn when non-termination is evident.
- **S-110 — Explicit Parallel Processing:** Parallel collection processing must be requested explicitly. It is an execution strategy and must not change the logical result.
- **S-111 — Parallel Determinism:** Parallel processing of an ordered collection must preserve its defined result order, regardless of the order in which individual computations finish.
- **S-112 — Parallel Effect Restrictions:** Pure computations may be parallelized under the declared rules. Effectful operations require explicit concurrency-safety semantics and must not be assumed safe merely because parallel execution was requested.
- **S-113 — Lazy Collection Replayability:** A lazy collection is replayable by default. Repeated traversal must produce the same logical sequence. Pure computations may be recomputed; implementations may cache intermediate values when doing so does not change observable semantics.
- **S-114 — Collection Materialization:** A lazy collection may be explicitly materialized into an eager collection. Materializing an infinite collection requires a finite bound. Materialization is subject to runtime resource limits.
- **S-115 — Collection Resource Limits:** Collection processing is subject to runtime limits, including element count, memory use, computation time, and nesting depth. Exceeding a limit must produce an explicit failure rather than silently returning an incomplete result.
- **S-116 — Collection Cancellation:** Collection computations may be explicitly cancelled. Cancellation must not present partial output as a complete result. Already-performed external effects are not automatically rolled back by cancellation.

Illustrative expressions:

```text
The passing scores are:
    all scores above 60,
    sorted from highest to lowest.

The passing scores are a lazy collection
    containing all scores above 60.

The natural numbers are an infinite collection
    beginning at 1,
    increasing by 1.

Take the first 100 natural numbers.

Process each score in parallel
    by calculating its square.

Materialize the first 100 passing scores
    as a collection.
```

## 57. Collections and Tasks

- **S-117 — Collection Task Parameters:** Tasks may accept collection parameters. The parameter's element type, cardinality, nullability, and element constraints apply to the supplied collection.
- **S-118 — Collection Task Results:** Tasks may return collections. The result must have a determinable collection type and element type.
- **S-119 — Immutable Value Semantics:** A collection passed to a Task has immutable value semantics by default. The Task observes the logical input value and cannot mutate the caller's collection through that parameter. Implementations may use sharing or copy-on-write if observable behavior remains equivalent.
- **S-120 — Collection Result Validation:** A returned collection must satisfy its declared type, cardinality, nullability, and element constraints before it is accepted as a successful result.
- **S-121 — Empty Collection Results:** An empty collection is a valid Task result unless the result's declared cardinality constraint excludes it. Empty collection, `Null`, and Task failure remain distinct.
- **S-122 — Lazy Collection Results:** A Task may return a lazy collection only when this is explicitly declared. Lazy results are restricted to pure computation by default.
- **S-123 — Lazy Result Lifetime:** A lazy result's dependencies must remain valid for the entire period in which the result may be used. It must not silently depend on expired local values, temporary resources, or undeclared external access.
- **S-124 — Collection Forwarding:** Passing a collection from one Task to another preserves its type, element type, cardinality constraints, nullability, and ordering semantics.
- **S-125 — No Implicit Flattening:** Nested collections preserve their nesting structure when passed between Tasks. Flattening requires an explicit operation.
- **S-126 — Task-Based Collection Mapping:** A Task may be applied to each element of a collection. The resulting collection preserves the input order, and its element type is determined by the Task result type. If any element-level invocation fails, the overall mapping operation fails by default; failed elements must not be silently discarded.
- **S-127 — Parallel Task Mapping:** A pure Task may be applied to collection elements in parallel when explicitly requested. The resulting collection must preserve the same logical order and result semantics as sequential mapping. Effectful Tasks require separately defined concurrency-safety rules.

Illustrative example:

```text
Task: Calculate square

The input is an Integer.

The result is the input multiplied by itself.

Apply Calculate square to each number in [2, 3, 4].
```

The result is `[4, 9, 16]`. A parallel invocation must produce the same ordered result.

## 58. Collections and Rules

- **S-128 — Collection Constraints in Rules:** Rules may refer to collections and impose deterministic constraints on their elements or structure. A Rule evaluates a condition; it does not modify the collection.
- **S-129 — Universal Quantification:** `Every` expresses that all elements in a collection satisfy a condition.
- **S-130 — Existential Quantification:** `At least one` expresses that one or more elements satisfy a condition.
- **S-131 — Negative Quantification:** `No` expresses that no elements satisfy a condition.
- **S-132 — Quantification over Empty Collections:** Under standard logical semantics, `Every` over an empty collection is true; `At least one` is false; and `No` is true. A separate cardinality constraint is required when the collection must be non-empty.
- **S-133 — Rule Evaluation Snapshot:** Each Rule evaluation observes one consistent data-state snapshot. Changes occurring during evaluation do not alter that evaluation's snapshot. A later evaluation may observe a later state.
- **S-134 — Rule Re-evaluation:** Rules support three evaluation modes: `On demand`, `On change`, and `Before commit`. `On demand` is the default. `On change` reevaluates when relevant dependencies change. `Before commit` validates relevant constraints before a data change is committed.
- **S-135 — Cross-Collection Constraints:** Rules may express deterministic relationships between collections, including membership, cardinality, correspondence, containment, and equality.
- **S-136 — Pure Rule Evaluation:** Rule evaluation is pure. A Rule cannot directly mutate collections, perform external effects, or invoke an Effectful Task. A separate Task must perform any required repair or action.
- **S-137 — Rule Violation Handling:** A failed Rule evaluation produces an explicit violation result. In `On demand` mode, the result is reported to the caller. In `On change` mode, the Rule's status is updated and the violation is reported. In `Before commit` mode, the proposed change is rejected if the Rule is not satisfied.

Illustrative rules:

```text
Rule: Valid examination scores

Every score in scores must be between 0 and 100.

Evaluate before commit.
```

```text
Rule: Matching student records

Every student in enrolled students must exist in registered students.

Every student in registered students must exist in enrolled students.
```

A Rule remains a declarative constraint. It does not automatically repair invalid data.

---

# Appendix B — 0.4 Task Semantics Example

The following example combines several confirmed 0.4 concepts. It is illustrative and does not claim to settle the still-open formal grammar.

```text
Task: Analyze the scores

The input includes:
    scores, which is a collection of numbers.

The result is the average of the scores.

The result may be cached.

Run the task Analyze the scores with scores: [80, 90, 100].

Store the result as the score analysis.
```

The Task declaration defines the operation but does not execute it. The explicit `Run` statement invokes it. The result is bound separately. Caching is permitted only because the Task explicitly allows it and only when the cache-validity rules are satisfied.

---

**Natura 0.4 — Draft Specification**

*Describe the world. Define its rules. Let computation follow.*
