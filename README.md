# Natura Language Specification 0.3
## A Descriptive Programming Language

**Version:** 0.3 Draft  
**Status:** Initial Language Specification  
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

Task invocation:

    Calculate the average score using these scores.

Tasks may accept multiple inputs and return one or more results.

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
