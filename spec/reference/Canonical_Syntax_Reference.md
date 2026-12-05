# Natura Canonical Syntax Reference 0.5

One section per construct. **This is the canonical form**: an implementation must accept it and a formatter must
emit it. Approved alternatives are listed only to point at the registry and are never preferred.

Rule identifiers refer to `../Natura_Language_Specification_0.5.md`.

---

## 1. Statements and lines

```
The total is the price plus the tax.
```

- One statement per logical line; the final `.` is canonical but optional (S-149).
- `?` marks a query statement.
- A line continues only when it cannot end (S-142); continuation is not a stylistic choice.
- `#` starts a comment; `##` starts a documentation comment attached to the next declaration.

## 2. Names

```
temperature
student records
Calculate the average
```

Words separated by single spaces; at most 12 words; no capitals required; identity is case-insensitive
(S-152 … S-159).

## 3. Literals

| Kind | Canonical |
|---|---|
| Integer | `18` · `-3` · `1_000` |
| Decimal | `25.5` · `-0.125` |
| Text | `"Hello, world!"` with escapes `\" \\ \n \t \r \u{1F600}` |
| Boolean | `true` · `false` |
| Null | `nothing` |
| Quantity | `25 degrees Celsius` · `60%` · `3 days` · `18 years` |
| Date | `2026-12-04` |
| Time of day | `09:00` · `09:00:30.5` |
| Instant | `2026-12-04T09:00Z` · `2026-12-04T09:00+01:00` |
| Collection | `[10, 20, 30]` · `[]` |
| Rule status | `holds` · `violated` · `not evaluated` |

There is **no** hex, octal, binary, exponent, or interpolated text in 0.5.

## 4. Types

```
Integer   Decimal   Text   Boolean
Quantity   Duration   Date   TimeOfDay   Instant   TimeZone   Interval
a collection of Integers
a Set of Text
a collection of Integers containing between 1 and 100 elements
a collection of optional Text
an optional Integer
a Text or an Integer
a shared Integer
a secret text
a stream of Text
Unvalidated Text
```

- `optional` and `or` express absence and choice; there is no `Null` type and no `Any`.
- `optional` binds tighter than `or`: `an optional Integer or a Text` is `(optional Integer) or Text` (S-708).
  A union where a single type is expected — after `is a` or `converted to` — must be parenthesised:
  `the value is a (Integer or Text)` (S-708).
- Aliases: `A Score is an Integer between 0 and 100.` (constrained) · `A Title is Text.` (plain).

## 5. Type declaration

```natura
A Student is a person with:
    a name, which is Text
    an age, which is an Integer, in years
    a score between 0 and 100, which may change
    some courses, which are many Course
    a student number, which is Text, which is the identity key
```

Members are immutable unless `which may change`; a unit is declared with `, in ⟨unit⟩`; `A Graduate is a Student
with:` extends one type.

## 6. Entity declaration and facts

```natura
Tom is a Student.
Tom's age is 18 years.
Tom's score is 95.
Set Tom's score to 97.
```

The declaration introduces the entity, facts record values, transitions change them. Re-stating an unchanged
immutable fact is a no-op; re-stating a *changed* one is an error (S-241).

## 7. Variables and constants

```natura
The temperature is 25 degrees Celsius.
The age is an Integer, initially 18.
The name is a Text.
The passing score is a constant 60.
The student records are [].
```

`is` declares; `becomes` and `Set … to` transition (S-259). A plural subject may be written `are`; it declares
exactly the same variable (S-220). A variable without an initializer must be assigned on every path before a
read (S-221).

## 8. Task declaration

```natura
Task: Calculate the average

The input includes:
    scores, which is a collection of Integers
    a format, which is Text, which is "PDF" by default
    a nickname, which is Text, which may be omitted

Results:
    the average is the total of the scores divided by the count of the scores
    the highest score is the maximum of the scores

The result may be cached.
```

One anonymous input: `The input is an Integer.`, referred to as `the input`. One result: `The result is ⟨expr⟩.`;
several: a `Results:` block. No `Effects:` block means pure (S-282).

## 9. Invocation and binding

```natura
Run the task Calculate the average with [80, 90, 100].
Store the result as the class average.

Run the task Generate a report with "December" and scores: [85, 92, 76].
Store the average as the report average.
```

Positional arguments come before named ones (S-298). Separators are `,`, `and`, or a line break (S-296), and the three forms are equivalent (S-297). A separator may stand immediately before a named parameter, as in `with "December" and format: "PDF"`; it is punctuation and never becomes part of the parameter name.

## 10. Effects

```natura
Effects:
    File access:
        Read files from the reports folder.
        Create files in the reports folder.
    Network access:
        Send requests to api.example.com over HTTPS.
    Notifications:
        Send a notification to the teacher.
    State modification:
        Write to the program state.
```

A scope is mandatory: `Read files.` is rejected (S-586). The caller must declare everything a callee needs
(S-587, S-588).

## 11. Conditions

```natura
If the score is at least 90
    Store "excellent" as the grade.
Otherwise, if the score is at least 60
    Store "passing" as the grade.
Otherwise
    Store "failing" as the grade.
The condition ends.
```

One end marker closes the whole chain (S-388). A condition must be `Boolean`; there is no truthiness (S-391).

## 12. Matching

```natura
Match the status against:
    when "active"
        Store 1 as the flag.
    otherwise
        Store 0 as the flag.
The condition ends.
```

Either exhaustive or ending in `otherwise`, otherwise rejected (S-397).

## 13. Iteration

```natura
For each student at position rank in the students
    Set the student's enrollment status to "checked".
The iteration ends.

Repeat 3 times
    Increase the retry count by 1.
The iteration ends.

While the count of the queue is greater than 0
    Remove the first element of the queue from the queue.
The iteration ends.

Repeat until the count of the queue is equal to 0
    Remove the first element of the queue from the queue.
The iteration ends.

For each student in students
    If the student's score is equal to 0
        Skip to the next student.
    The condition ends.
The iteration ends.
```

`Stop the iteration.` exits the innermost loop; `Stop the ⟨name⟩ loop.` names an outer one (S-416);
`Skip to the next ⟨element⟩.` continues, naming the iteration variable of the enclosing `For each`.

## 14. Queries and aggregation

```natura
Find all score whose is at least 60.
Store the result as the passing scores.

Find the first score whose is greater than 90.
Store the result as the best score.

Find none score whose is greater than 100.
Store the result as the out of range check.

Check the rule Valid scores.
Store the result as the rule status.

The how many is the count of the scores.
The total is the total of the scores.
The best is the maximum of the scores, or nothing.
The average score is the average of the scores.
```

`Find any` is an approved synonym of `Find the first` (S-337), never an arbitrary choice. Every statement whose rule gives it a result — an invocation (S-294), a query (S-428), or a collection action (S-343, S-346) — is bound by the immediately following `Store the result as ⟨name⟩` (S-300, S-429).

## 15. Collection operations

```natura
Add 95 to the scores.
Insert 70 at position 2 of the scores.
Remove every score in the scores that is less than 60.
Replace the first score in the scores with 100.
Clear the scores.

The passing scores are the scores that are at least 60.
Sort the scores from highest to lowest.
Create a collection containing twice the score for each score in the scores.
Apply Calculate square to each number in [2, 3, 4].
Group the students by their enrollment status.
Partition the scores by is at least 60.
Materialize the first 100 of the naturals as a collection.
```

## 16. Rules

```natura
Rule: Valid examination scores

Every score in the scores must be between 0 and 100.

Every student in the enrolled students must exist in the registered students.

Evaluate before commit.
```

Modes: `Evaluate on demand.` (default) · `Evaluate on change.` · `Evaluate before commit.` (S-466).

## 17. Events

```natura
Event: Score changed

Whenever a student's score changes, carrying the student and the old value and the new value

Raise Score adjusted with the student and the new value.

Event: Score adjusted

Whenever Score adjusted is raised

Effects:
    Notifications:
        Send a notification to the teacher.

Send a notification to the teacher with "A score was adjusted".
```

Exactly three trigger kinds: change · occurrence · schedule (S-480). A state change alone raises nothing (S-483).

## 18. Time and scheduling

```natura
Event: Morning report

Every day at 09:00 in the Europe/Berlin zone

Run the task Generate a report with "Daily report" and scores: [1, 2, 3].

Store the current instant as the start.
Advance the test clock by 1 day.
The meeting is 2026-10-25T02:30 in the Europe/Berlin zone, the earlier occurrence.
```

Every local time names a zone; ambiguous or nonexistent local times need an explicit policy (S-503, S-507).

## 19. Errors

```natura
Try to run the task Calculate the average with the scores.
Retry 2 times, waiting 2 seconds.

If the attempt fails with a NotFoundError
    Store the error of the attempt as the failure reason.
    Send a notification to the operator with "A score was not found".
Otherwise, if the attempt fails
    Send a notification to the operator with "The average could not be computed".
Otherwise
    Store the result of the attempt as the average score.
The condition ends.

The attempt ends.
```

`Retry` is a clause of the attempted action and is legal only immediately after the `Try to` line (S-694). Its
`waiting` phrase is optional: `Retry ⟨n⟩ times.` and `Retry ⟨n⟩ times, waiting ⟨duration⟩.` are the two canonical
forms, and omitting the phrase means no pause, not a default one (S-567, S-701). `n` counts additional attempts,
so `Retry 2 times` permits three executions in total, and `Retry 0 times` performs the action once (S-697). The
count is an integer literal; `Retry -1 times` is `NegativeRetry`, and a count that is not an integer literal does
not derive (S-694, S-706). Each attempt re-executes only that one action (S-696). The failure branch runs once,
after the last attempt, and `the error of the attempt` is the error of the last attempt (S-698, S-700).

`the error of the attempt` is a read-only reference to the error object: it keeps the error's type, identity, and
payload, and it is not a conversion to a value (S-703). `Store the error of the attempt as the ⟨name⟩.` binds that
object, not a copy and not a converted value (S-704). The error object can be passed to a parameter declared with
its error type; it can never become a task result and is never converted to `Text` implicitly (S-563).

A narrowing chain is checked in a fixed order: feasibility first, so a branch naming a type the action cannot
raise is `ImpossibleErrorTest`, then exhaustiveness, so a narrowing chain with no general failure branch is
`IncompleteErrorHandling` (S-565, S-566, S-705). A wait is an exact `Duration` and requires the `Time` effect
(S-701). There is no fallback clause: a value produced on failure is an ordinary statement of the branch (S-568 is
withdrawn).

`Cancelled` is not an error; it is tested with `If the attempt was cancelled` (S-569) and never causes a retry
(S-698). A `Try` without a failure branch is rejected (S-310). Retry is not available to event handlers
(S-489 is withdrawn).

## 20. Transactions

```natura
Begin a transaction
    Set Tom's score to 97.
    Add Tom to the enrolled students.
The transaction ends.

Abort the transaction.
```

State rolls back; external effects do not (S-576). Nested transactions are rejected (S-577).

## 21. Concurrency

```natura
The total reports is a shared Integer, initially 0.
The results channel is a channel carrying Decimals.

In parallel
    Run the task Build a report with "January".
    Run the task Build a report with "February".
The block ends.
```

No locks and no `async`/`await`; `Shared` containers and channels are the whole model (S-604, S-612).

## 22. Modules

```natura
Module: Reports

Uses: Files, Formatting

Exports:
    the task Generate a report

Task: Generate a report

The result is 1.
```

Qualified reference: `the task Generate a report from Reports` (S-629).

## 23. Tests

```natura
Test: building three reports succeeds

Run the task Build all reports with ["January", "February", "March"].
Store the result as the report count.

Expect the report count is equal to 3, otherwise "three reports should be built".
```

## 24. What does **not** exist in 0.5

`null` · `None` · `nil` · truthiness · implicit conversions beyond S-530 · operator overloading · variadics ·
generics · `async`/`await` · locks · `goto` · `try`/`catch` keywords · `class`/`interface` · decorators ·
string interpolation · dynamic loading · reflection · implicit unit conversion · implicit task invocation ·
implicit event creation · implicit mutation · a fallback clause (`Use`, withdrawn in 0.5.1) · handler retry
(withdrawn in 0.5.1) · block-level retry · an implicit wait between attempts · an implicit error-to-value
conversion · `the result of the task` · `the error of the task` · an unnamed rule surface.

`Retry` exists in exactly one place: the clause of an attempted action inside `Try` (§19). `the error of the
attempt` is a reference to the error object, never a value converted from it (§19). `the result of the attempt`
and `the error of the attempt` are the only two attempt expressions; a task's result is bound with
`Store the result as ⟨name⟩` (§9) and its error is reached through a failure branch (§19). A rule is always
written with a `Rule:` header (§16); a condition sentence without one does not derive (S-478).


