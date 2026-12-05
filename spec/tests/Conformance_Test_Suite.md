# Natura Conformance Test Suite 0.5

**Purpose:** demonstrate that every normative rule in `../Natura_Language_Specification_0.5.md` and
`../grammar/Natura_Formal_Grammar.md` behaves as specified.
**Requirement:** S-676 — every testable rule has at least one test; untested rules are a release blocker.
**Execution:** each test is a `.natura` fragment compiled (and, where marked, executed) by a conforming
implementation. No test requires an assistant (S-679).

## How to read a test

| Field | Meaning |
|---|---|
| **Rule** | the rule identifier(s) the test exercises |
| **Input** | the program fragment, in canonical syntax unless the test is about a variant |
| **Expect** | `accept` (+ the observable result), or `reject : CODE` |
| **Kind** | valid · invalid · ambiguous · type · scope · reference · runtime · equivalent · determinism · ai-independent |

---

## Part I — Lexical structure

### T-001 — optional terminator · S-149, S-150 · equivalent
```natura
Tom's age is 18
```
```natura
Tom's age is 18.
```
**Expect:** both `accept`, identical IR (AX-3).

### T-002 — multi-line statement · S-142, S-145 · valid
```natura
The average is the total divided by
    the number of scores.
```
**Expect:** `accept`; one statement.

### T-003 — comment is not a statement · S-168, S-170 · valid
```natura
# a comment
The total is 1 plus 2.  # trailing comment
```
**Expect:** `accept`; two logical lines.

### T-004 — hash inside text · S-170 · valid
```natura
The label is "issue #42".
```
**Expect:** `accept`; text value `issue #42`.

### T-005 — unterminated text · S-165 · invalid
```natura
The label is "unterminated.
```
**Expect:** `reject : UnterminatedText`.

### T-006 — bad escape · S-165 · invalid
```natura
The label is "a\qb".
```
**Expect:** `reject : InvalidEscape`.

### T-007 — name too long · S-153 · invalid
```natura
The a b c d e f g h i j k l m is 1.
```
**Expect:** `reject : NameTooLong`.

### T-008 — case-insensitive name identity · S-158, S-159 · invalid
```natura
The Temperature is 25 degrees.
The temperature is 26 degrees.
```
**Expect:** `reject : DuplicateDeclaration`.

### T-009 — `scores` and `score` are different names · S-159 · valid
```natura
The scores are [1, 2].
The score is 3.
```
**Expect:** `accept`.

### T-010 — unknown unit · S-179 · invalid
```natura
The length is 3 furlongs.
```
**Expect:** `reject : UnknownUnit`.

### T-011 — `degrees` is an angle, not a temperature · S-180 · type
```natura
The temperature is 25 degrees Celsius.
The angle is 25 degrees.
The sum is the temperature plus the angle.
```
**Expect:** `reject : DimensionMismatch`.

### T-012 — no implicit unit conversion · S-182 · type
```natura
The distance is 1 metre.
The other distance is 100 centimetres.
The total distance is the distance plus the other distance.
```
**Expect:** `accept` (same dimension, common unit) ; but
```natura
The distance is 1 metre.
The distance in centimetres is the distance converted to centimetres.
```
**Expect:** `accept`; the form without `converted to` is `reject : UnitMismatch`.

### T-013 — arbitrary prose is not executable · S-174, S-175 · invalid
```natura
Please make the report look nicer.
```
**Expect:** `reject : UnclassifiableStatement`.

### T-014 — description block where none is expected · S-145 · invalid
```natura
The total is 5:
    a stray item
```
**Expect:** `reject : UnexpectedDescriptionBlock`.

---

## Part II — Declarations

### T-020 — canonical type declaration · S-196, S-197 · valid
```natura
A Student is a person with:
    a name, which is Text
    a score between 0 and 100, which may change
```
**Expect:** `accept`; members `name` (Text, immutable), `score` (Integer, 0..100, mutable).

### T-021 — duplicate declaration across categories · S-195 · invalid
```natura
A Student is a person with:
    a name, which is Text

Task: Student

The result is 1.
```
**Expect:** `reject : DuplicateDeclaration`.

### T-022 — entity of an undeclared type · S-202 · invalid
```natura
Tom is a Wibble.
```
**Expect:** `reject : UnknownType`.

### T-023 — entity declaration inside a body · S-204 · invalid
```natura
Task: Register

Jerry is a Student.

The result is 1.
```
**Expect:** `reject : EntityDeclarationInBody`.

### T-024 — forward reference · S-230 · valid
```natura
The summary is the total of the scores.

The scores are [1, 2, 3].
```
**Expect:** `accept`.

### T-025 — initialization cycle · S-229 · invalid
```natura
The a is the b plus 1.
The b is the a plus 1.
```
**Expect:** `reject : InitializationCycle`.

### T-026 — no implicit declaration repair · S-231 · invalid
```natura
The total is the sum of the scroes.
```
**Expect:** `reject : UnresolvedReference` (plus a *suggestion*, never an automatic fix).

### T-027 — derived property cannot be assigned · S-212 · invalid
```natura
A Student is a person with:
    a score, which is an Integer
    a grade, which is derived from the score divided by 10

Tom is a Student.
Tom's score is 85.
Set Tom's grade to 9.
```
**Expect:** `reject : DerivedProperty`.

### T-028 — constant cannot be transitioned · S-219 · invalid
```natura
The passing score is a constant 60.
Set the passing score to 70.
```
**Expect:** `reject : ConstantAssignment`.

### T-030 — immutable property cannot be re-stated with a new value · S-241 · invalid
```natura
A Student is a person with:
    a name, which is Text

Tom is a Student.
Tom's name is "Tom".
Tom's name is "Thomas".
```
**Expect:** `reject : ImmutableProperty`.

### T-031 — restating an equal fact is a no-op · S-241 · valid
```natura
Tom's score is 95.
Tom's score is 95.
```
**Expect:** `accept`; one committed change.

### T-032 — mutable property needs a transition · S-241, S-242 · invalid
```natura
A Student is a person with:
    a score between 0 and 100, which may change

Tom is a Student.
Tom's score is 50.
Tom's score is 90.
```
**Expect:** `reject : ImplicitAssignment`.

### T-033 — identity versus equality · S-234, S-235 · valid
```natura
Tom is a Student.
Ada is a Student.
Tom's age is 18.
Ada's age is 18.
The same person is Tom is the same as Ada.
The equal person is Tom is equal to Ada.
```
**Expect:** `accept`; `the same person` is `false`; `Tom is equal to Ada` is `reject : NoEqualityForType`
because no identity key is declared.

### T-034 — dangling reference · S-249 · runtime
```natura
Tom is a Student.
Delete Tom.
The name is Tom's name.
```
**Expect:** `reject : DanglingReference` at run time.

### T-035 — invariant violation rejects the transition · S-251 · runtime
```natura
A Student is a person with:
    a score between 0 and 100, which may change

Tom is a Student.
Tom's score is 50.
Set Tom's score to 500.
```
**Expect:** `reject : InvariantViolation`; `Tom's score` remains `50`.

---

## Parts IV–V — state and tasks

### T-040 — second declaration of a variable · S-186, S-195 · invalid
```natura
The age is 18.
The age is 19.
```
**Expect:** `reject : DuplicateDeclaration`.

### T-041 — transition is not a declaration · S-259 · valid
```natura
The age is 18.
The age becomes 19.
```
**Expect:** `accept`; `age` is `19`.

### T-042 — uninitialized read · S-221, S-258 · invalid
```natura
The age is an Integer.
The next age is the age plus 1.
```
**Expect:** `reject : UninitializedRead`.

### T-043 — optional argument, missing versus null · S-284, S-286, S-287 · valid
```natura
Task: Create a profile

The input includes:
    a name, which is Text
    a nickname, which is Text, which may be omitted
    a biography, which is Text, which may be omitted and may be empty

The result is 1.

Run the task Create a profile with "Ada".
Run the task Create a profile with "Ada" and nickname: nothing.
```
**Expect:** first call `accept` with `nickname` = `Missing`; second `reject : InvalidArgument` because
`nickname` is not nullable.

### T-044 — default does not replace an explicit null · S-75, S-288 · valid
```natura
Task: Format a title

The input includes:
    a format, which is Text, which is "PDF" by default

The result is the format.

Run the task Format a title with nothing.
```
**Expect:** `reject : InvalidArgument` (the parameter is not nullable); supplying the default requires
omission, not `nothing`.

### T-045 — mixed binding, duplicate binding · S-298 · invalid
```natura
Task: Add two numbers

The input includes:
    a first, which is Integer
    a second, which is Integer

The result is the first plus the second.

Run the task Add two numbers with 1 and first: 2.
```
**Expect:** `reject : DuplicateBinding`.

### T-046 — unknown parameter · S-298 · invalid
```natura
Run the task Add two numbers with first: 1 and third: 3.
```
**Expect:** `reject : UnknownParameter`.

### T-047 — missing required argument · S-298 · invalid
```natura
Run the task Add two numbers with 1.
```
**Expect:** `reject : MissingArgument`.

### T-048 — no implicit invocation · S-295 · valid
```natura
Task: Calculate the average

The input is a collection of Integers.

The result is the total of the input divided by the count of the input.

The average task is referenced here but nothing runs.
```
**Expect:** `reject : UnclassifiableStatement` — mentioning a task is not a statement of any category.

### T-049 — task recursion rejected · S-328 · invalid
```natura
Task: Count down

The input is an Integer.

Run the task Count down with the input minus 1.

The result is the input.
```
**Expect:** `reject : RecursiveTask`.

### T-050 — caching requires purity · S-316, S-319 · invalid
```natura
Task: Save a report

The result is 1.

The result may be cached.

Effects:
    File access:
        Create files in the reports folder.
```
**Expect:** `reject : UncacheableTask`.

### T-051 — parameter-local mutation is invisible to the caller · S-290, S-366 · runtime
```natura
Task: Add a mark

The input is a collection of Integers.

Add 99 to the input.

The result is the input.

The marks are [1, 2].
Run the task Add a mark with the marks.
Store the result as the changed marks.
The first mark is the first element of the changed marks.
```
**Expect:** `accept`; `the marks` unchanged (`[1,2]`), `changed marks` is `[1,2,99]`, `first mark` is `1`.

---

## Part VI — collections

### T-060 — `Find any` is deterministic · S-337 · determinism
```natura
The scores are [85, 92, 76, 92].
Find any score whose is greater than 90.
Store the result as the chosen score.
```
**Expect:** `accept`; `chosen score` is `92` (the first match) on every run, never the second `92`.

### T-061 — empty aggregate fails, optional aggregate yields nothing · S-357, S-358 · runtime
```natura
The scores are [].
The best is the maximum of the scores.
```
**Expect:** `reject : EmptyAggregate` at run time.
```natura
The scores are [].
The best is the maximum of the scores, or nothing.
```
**Expect:** `accept`; `best` is `nothing`.

### T-062 — count and total of empty · S-357 · valid
```natura
The scores are [].
The how many is the count of the scores.
The total is the total of the scores.
```
**Expect:** `accept`; `how many` is `0`, `total` is `0`.

### T-063 — set operation order from the left operand · S-353 · determinism
```natura
The a is [3, 1, 2].
The b is [2, 4].
The union is the union of the a and the b.
The common is the elements common to the a and the b.
The only is the a without the b.
```
**Expect:** union `[3, 1, 2, 4]`, common `[2]`, only `[3, 1]`.

### T-064 — mutation atomicity · S-362 · runtime
```natura
A Bucket is a container with:
    some scores, which are many Integer between 0 and 100

The bucket is a Bucket.
Add 50 to the bucket's scores.
Remove every score in the bucket's scores that is greater than 100.
The count is the count of the bucket's scores.
```
**Expect:** `accept`; the removal matches nothing and the count is `1`.

### T-065 — mutation is not inferred from mention · S-361 · valid
```natura
The scores are [1, 2].
The report is the count of the scores.
```
**Expect:** `accept`; `scores` remains `[1, 2]`.

### T-066 — unbounded materialization rejected · S-376, S-377 · type
```natura
The naturals are an infinite collection beginning at 1, increasing by 1.
Materialize the naturals as a collection.
```
**Expect:** `reject : UnboundedMaterialization`.

### T-067 — lazy failure presents no partial result · S-374 · runtime
```natura
Task: Fail on five

The input is an Integer.

If the input is equal to 5
    Return an error explaining the problem.
The condition ends.

The result is the input.

The numbers are [1, 2, 3, 4, 5, 6].
The mapped are a lazy collection containing the result of the task Fail on five for each number in the numbers.
Materialize the mapped as a collection.
```
**Expect:** `reject : <user error>`; no partial collection is bound.

### T-068 — concurrent modification rejected · S-421 · invalid
```natura
The scores are [1, 2].
For each score in the scores
    Add 0 to the scores.
The iteration ends.
```
**Expect:** `reject : ConcurrentModification`.

---

## Parts VII–IX — control flow, iteration, expressions

### T-070 — `otherwise` binds to the nearest open conditional · S-387 · ambiguous
```natura
If the score is at least 60
    If the score is at least 90
        Store "excellent" as the grade.
    Otherwise
        Store "passing" as the grade.
The condition ends.
The condition ends.
```
**Expect:** `accept`; the `Otherwise` belongs to the inner conditional (documented reading, not a guess).

### T-071 — `otherwise` with no conditional · S-387 · invalid
```natura
Otherwise
    Store "x" as the grade.
The condition ends.
```
**Expect:** `reject : MisplacedOtherwise`.

### T-072 — missing end marker · S-392 · invalid
```natura
If the score is at least 60
    Store "passing" as the grade.
```
**Expect:** `reject : UnclosedStructure`.

### T-073 — no truthiness · S-391 · type
```natura
The scores are [1].
If the scores
    Store 1 as the flag.
The condition ends.
```
**Expect:** `reject : NotBoolean`.

### T-074 — chained comparison rejected · S-442 · invalid
```natura
The ok is 1 is less than 2 is less than 3.
```
**Expect:** `reject : ChainedComparison`.

### T-075 — `between` consumes the first `and` · S-451 · valid
```natura
The ok is 5 is between 1 and 10 and 3 is equal to 3.
```
**Expect:** `accept`; parses as `(5 is between 1 and 10) and (3 is equal to 3)`.

### T-076 — non-exhaustive match · S-397 · type
```natura
Match the status against:
    when "active"
        Store 1 as the flag.
The condition ends.
```
**Expect:** `reject : NonExhaustiveMatch`.

### T-077 — division is not truncating · S-435 · runtime
```natura
The half is 7 divided by 2.
The whole is the quotient of 7 and 2.
```
**Expect:** `accept`; `half` is `3.5` (`Decimal`), `whole` is `3`.

### T-078 — division by zero · S-436 · runtime
```natura
The bad is 1 divided by 0.
```
**Expect:** `reject : DivisionByZero`.

### T-079 — iteration variable is immutable · S-410 · invalid
```natura
For each score in [1, 2]
    Set the score to 0.
The iteration ends.
```
**Expect:** `reject : ImmutableBinding`.

### T-080 — `repeat 0 times` is legal · S-412 · valid
```natura
Repeat 0 times
    Store 1 as the flag.
The iteration ends.
```
**Expect:** `accept`; the body never runs.

### T-081 — unbounded iteration over an infinite collection · S-419 · type
```natura
The naturals are an infinite collection beginning at 1, increasing by 1.
For each number in the naturals
    Store the number as the last number.
The iteration ends.
```
**Expect:** `reject : UnboundedIteration`.

---

## Parts X–XII — rules, events, time

### T-090 — quantifier over an empty collection · S-461 · runtime
```natura
Rule: Every score is valid

Every score in the scores must be between 0 and 100.

Check the rule Every score is valid.
Store the result as the status.

The scores are [].
```
**Expect:** `accept`; `status` is `holds` (vacuously true).

### T-091 — before-commit rule rejects a change · S-469, S-574 · runtime
```natura
Rule: Valid scores

Every score in the scores must be between 0 and 100.

Evaluate before commit.

The scores are [50].
Begin a transaction
    Add 500 to the scores.
The transaction ends.
```
**Expect:** `reject : RuleRejected`; `scores` remains `[50]`.

### T-092 — rule violation is a status, not an error · S-472 · valid
```natura
The scores are [500].
Check the rule Valid scores.
Store the result as the status.
```
**Expect:** `accept`; `status` is `violated`, no exception.

### T-093 — rule body may not act · S-473 · invalid
```natura
Rule: Repair the scores

Every score in the scores must be between 0 and 100.

Add 0 to the scores.
```
**Expect:** `reject : ImpureRuleBody`.

### T-094 — rule cycle rejected · S-465 · invalid
```natura
Rule: A

This rule also requires B.

Evaluate on demand.

Rule: B

This rule also requires A.

Evaluate on demand.
```
**Expect:** `reject : RuleCycle`.

### T-095 — change trigger fires after commit, once per change set · S-481, S-493 · runtime
```natura
Event: Score changed

Whenever a student's score changes

Increase the change count by 1.

A Student is a person with:
    a score, which is an Integer, which may change

Tom is a Student.
Tom's score is 50.
Begin a transaction
    Set Tom's score to 60.
    Set Tom's score to 70.
The transaction ends.
```
**Expect:** `accept`; `change count` is `1`.

### T-096 — state change alone raises no event · S-483 · runtime
```natura
Event: Registration completed

Whenever Registration completed is raised

Increase the notification count by 1.

Tom is a Student.
Tom's score is 50.
```
**Expect:** `accept`; `notification count` is `0`.

### T-097 — handler effect must be declared · S-486 · invalid
```natura
Event: Score changed

Whenever a student's score changes

Send a notification to the teacher with "changed".
```
**Expect:** `reject : UndeclaredEffect`.

### T-098 — schedule without a zone · S-503, S-514 · invalid
```natura
Event: Morning report

Every day at 09:00

Run the task Generate a report.
```
**Expect:** `reject : ZoneRequired`.

### T-099 — ambiguous local time without a policy · S-507 · runtime
```natura
The meeting is 2026-10-25T02:30 in the Europe/Berlin zone.
```
**Expect:** `reject : AmbiguousLocalTime`; with `the earlier occurrence` it is `accept`.

### T-100 — logical clock is reproducible · S-511, S-515 · determinism
```natura
The test clock is a logical clock.

Task: Simulate

Use the clock the test clock.

Store the current instant as the start.
Advance the test clock by 1 day.
Store the current instant as the end.
Store the end minus the start as the elapsed.

Run the task Simulate.
```
**Expect:** `accept`; `elapsed` is exactly `1 day` on every run.

---

## Parts XIII–XIX — types, scope, errors, effects, concurrency, modules

### T-110 — nominal typing · S-529 · type
```natura
A Score is an Integer between 0 and 100.
A Mark is an Integer between 0 and 100.

The my score is a Score, initially 50.
The my mark is a Mark, initially 50.
Set the my score to the my mark.
```
**Expect:** `reject : TypeMismatch`.

### T-111 — optional must be unwrapped · S-523 · type
```natura
The found is the first element of [].
The value is the found plus 1.
```
**Expect:** `reject : UnwrappedOptional`.

### T-112 — no implicit text-to-number · S-530 · type
```natura
The age is "18" plus 1.
```
**Expect:** `reject : TypeMismatch`.

### T-113 — explicit conversion can fail · S-531 · runtime
```natura
The age is "eighteen" converted to Integer.
```
**Expect:** `reject : ConversionFailed` at run time.

### T-114 — shadowing is permitted locally · S-547, S-548 · valid
```natura
The score is 10.
Task: Local shadow

The score is 20.

The result is the score.

Run the task Local shadow.
Store the result as the inner score.
The outer score is the score.
```
**Expect:** `accept`; `inner score` is `20`, `outer score` is `10`.

### T-115 — pronoun ambiguity · S-552 · ambiguous
```natura
Tom is a Student.
Ada is a Student.
Their score is 90.
```
**Expect:** `reject : AmbiguousPronoun`.

### T-116 — pronoun under a quantifier · S-555 · valid
```natura
For each student in the students
    Set their enrollment status to "checked".
The iteration ends.
```
**Expect:** `accept`; `their` is the iteration variable.

### T-117 — an error is not a value · S-563 · type
```natura
Task: Fail

Return an error explaining the problem.

The result of the task Fail is 1.
```
**Expect:** `reject : TypeMismatch` — a failing task yields no value.

### T-118 — undeclared effect · S-588 · type
```natura
Task: Peek

Run the task Read a file from Files with "secret.txt".

The result is 1.
```
**Expect:** `reject : UndeclaredEffect`.

### T-119 — capability scope is narrow · S-586 · type
```natura
Task: Peek

Effects:
    File access:
        Read files from the reports folder.

Run the task Read a file from Files with "../config/secret.txt".

The result is 1.
```
**Expect:** `reject : PermissionDenied` — statically, because the literal escapes the declared scope.

### T-120 — unbounded capability rejected · S-586 · invalid
```natura
Task: Peek

Effects:
    File access:
        Read files.

The result is 1.
```
**Expect:** `reject : UnboundedCapability`.

### T-121 — a parallel branch may not write program state · S-602 · type
```natura
The total is 0.

In parallel
    Set the total to 1.
The block ends.
```
**Expect:** `reject : UnsafeSharedAccess`.

### T-122 — parallel results merge in written order · S-606, S-610 · determinism
```natura
The doubled is [].

In parallel
    Store the result of applying the task Double to each number in [1, 2, 3] as the doubled.
The block ends.
```
**Expect:** `accept`; `doubled` is `[2, 4, 6]` on every run.

### T-123 — circular modules rejected · S-630 · invalid
```natura
Module: A

Uses: B
```
```natura
Module: B

Uses: A
```
**Expect:** `reject : CircularModuleDependency`.

### T-124 — an unexported name is not visible · S-627, S-628 · reference
```natura
Module: Reports

Task: Generate a report

The result is 1.
```
```natura
Module: Main

Uses: Reports

Run the task Generate a report.
```
**Expect:** `reject : UnresolvedReference` — the task was not exported.

---

## Part XXV — Semantic patch 0.5.1 (S-489, S-568, S-695, S-567, S-694, S-696 … S-702)

These tests exercise the 0.5.1 semantic patch: the removal of `Use`, the withdrawal of handler retry, and the
completed attempt-retry model. They also close the previously untested `Try` / failure-branch area.

### T-130 — `Use` is not a statement · S-695 · invalid
```natura
Use 1.
```
**Expect:** `reject : UnclassifiableStatement` — 0.5.1 has no `useClause`, and this line is not the clock
directive.

### T-131 — a fallback clause in a failure branch is rejected · S-568, S-695 · invalid
```natura
Task: Average

The input is scores, which is a collection of Integers.

The result is the average of the scores.

Try to run the task Average with [1, 2].

If the attempt fails
    Use 0.
The condition ends.

The attempt ends.
```
**Expect:** `reject : UnclassifiableStatement` — the failure branch is ordinary `statement*`, and `Use 0.` is not
a statement.

### T-132 — the clock directive is unaffected by the removal · S-512, S-695 · valid
```natura
The test clock is a logical clock.

Task: Read the clock once

Use the clock the test clock.

The result is 1.
```
**Expect:** `accept`; the third line is `clockDirective` (S-512), and no fallback value exists.

### T-133 — the clock directive still parses inside a failure branch · S-512, S-695 · valid
```natura
The test clock is a logical clock.

Task: Average

The input is scores, which is a collection of Integers.

The result is the average of the scores.

Task: Pin the clock on failure

Use the clock the test clock.

Try to run the task Average with [1, 2].

If the attempt fails
    Use the clock the test clock.
The condition ends.

The attempt ends.
```
**Expect:** `accept`; the directive resolves to `clockDirective`, not to a clause. This is the position where
the former `Use`/directive collision existed, and the removal must not change the reading.

### T-134 — a retry clause after an event trigger is rejected · S-489, S-694, S-702 · invalid
```natura
The notification count is 0.

A Student is a person with:
    a score, which is an Integer, which may change

Event: Score changed

Whenever a student's score changes

Retry 2 times.

Effects:
    State modification:
        Modify the program state.

Increase the notification count by 1.
```
**Expect:** `reject : MisplacedClause` — handler retry is withdrawn (S-489); `Retry` is a clause head and this is
its event position, which no longer exists.

### T-135 — a retry clause outside a `Try` is misplaced · S-694, S-702 · invalid
```natura
Retry 2 times.
```
**Expect:** `reject : MisplacedClause` — the only owner of `retryClause` is `tryStmt`.

### T-136 — ordinary event handling is unchanged · S-479, S-481, S-485 · valid
```natura
The audit count is 0.

A Student is a person with:
    a score, which is an Integer, which may change

Event: Score changed

Whenever a student's score changes

Effects:
    State modification:
        Modify the program state.

Increase the audit count by 1.
```
**Expect:** `accept` — removing the retry clause must not disturb `eventDecl`.

### T-137 — event delivery is unchanged · S-491, S-492, S-493 · runtime
```natura
The change count is 0.

A Student is a person with:
    a score, which is an Integer, which may change

Event: Score changed

Whenever a student's score changes

Effects:
    State modification:
        Modify the program state.

Increase the change count by 1.

Tom is a Student.
Tom's score is 50.

Task: Change the score twice

Effects:
    State modification:
        Modify the program state.

Begin a transaction
    Set Tom's score to 60.
The transaction ends.

Begin a transaction
    Set Tom's score to 70.
The transaction ends.

Run the task Change the score twice.
```
**Expect:** `accept`; `change count` is `2` — one firing per committed change set, as before.

### T-140 — `Retry 0 times` performs one attempt · S-697 · runtime
```natura
The attempts is 0.

Task: Fail once

Effects:
    State modification:
        Modify the program state.

Increase the attempts by 1.

The result is 10 divided by 0.

Task: Retry no times

Effects:
    State modification:
        Modify the program state.

Try to run the task Fail once.
Retry 0 times.

If the attempt fails
    Store the error of the attempt as the observed error.
The condition ends.

The attempt ends.

Run the task Retry no times.
```
**Expect:** `accept`; `attempts` is `1`; the failure branch runs.

### T-141 — `Retry 1 times` succeeds on the second attempt · S-696, S-697, S-698 · runtime
```natura
The divisor is 1.

Task: Divide after adjusting

Effects:
    State modification:
        Modify the program state.

Set the divisor to the divisor minus 1.

The result is 10 divided by the divisor.

Task: Retry once

Effects:
    State modification:
        Modify the program state.

Try to run the task Divide after adjusting.
Retry 1 times.

If the attempt fails
    Store the error of the attempt as the observed error.
Otherwise
    Store the result of the attempt as the observed value.
The condition ends.

The attempt ends.

Run the task Retry once.
```
**Expect:** `accept`; the first attempt fails with a division error and the second produces `-10`. The
`Otherwise` branch is taken, `observed value` is `-10`, and the failure branch is not executed (S-698 stops the
sequence at the first success). The second attempt observes `divisor` as `0`, written by the failed first
attempt, so the state change survives the retry (S-699).

### T-142 — retries exhaust and the last attempt's error is observable · S-698, S-700 · runtime
```natura
The attempts is 0.

Task: Fail every time

Effects:
    State modification:
        Modify the program state.

Increase the attempts by 1.

The result is 10 divided by 0.

Task: Retry to exhaustion

Effects:
    State modification:
        Modify the program state.

Try to run the task Fail every time.
Retry 1 times.

If the attempt fails
    Store the error of the attempt as the observed error.
Otherwise
    Store the result of the attempt as the observed value.
The condition ends.

The attempt ends.

Run the task Retry to exhaustion.
```
**Expect:** `accept`; `attempts` is `2`; the failure branch runs; `observed error` is the error raised by the
second and final attempt. The first attempt's error is neither aggregated nor observable (S-698).

### T-143 — only the attempted action is repeated · S-696, S-700 · runtime
```natura
The attempts is 0.
The between count is 0.
The branch count is 0.

Task: Counted failure

Effects:
    State modification:
        Modify the program state.

Increase the attempts by 1.

The result is 10 divided by 0.

Task: Retry three attempts

Effects:
    State modification:
        Modify the program state.

Try to run the task Counted failure.
Retry 2 times.

Increase the between count by 1.

If the attempt fails
    Increase the branch count by 1.
The condition ends.

The attempt ends.

Run the task Retry three attempts.
```
**Expect:** `accept`; `attempts` is `3` (one initial attempt plus two retries), `between count` is `1`, and
`branch count` is `1`. The statement between the action and the failure branch and the branch itself are outside
the retried unit (S-696) and the branch runs once (S-700).

### T-144 — an external effect is repeated and never undone · S-699, S-323 · runtime
```natura
The attempts is 0.

Task: Notify and fail

Effects:
    Notifications:
        Send a notification to the teacher.
    State modification:
        Modify the program state.

Increase the attempts by 1.

Send a notification to the teacher with "attempt".

The result is 10 divided by 0.

Task: Retry the notification

Effects:
    Notifications:
        Send a notification to the teacher.
    State modification:
        Modify the program state.

Try to run the task Notify and fail.
Retry 1 times.

If the attempt fails
    Store the error of the attempt as the observed error.
The condition ends.

The attempt ends.

Run the task Retry the notification.
```
**Expect:** `accept`; `attempts` is `2` and **two** notifications were delivered. Retry is not a transaction, so
the first attempt's notification is not withdrawn (S-323, S-576, S-699).

### T-145 — cancellation is not retried · S-569, S-698, S-700 · runtime
```natura
The cancellation count is 0.

The test clock is a logical clock.

Task: Wait and fail

Effects:
    Time:
        Read the clock.
    State modification:
        Modify the program state.

Start a timer for 5 seconds, called the nap.

Wait for the nap.

The result is 10 divided by 0.

Task: Retry the wait

Effects:
    Time:
        Read the clock.
    State modification:
        Modify the program state.

Use the clock the test clock.

Try to run the task Wait and fail.
Retry 3 times.

If the attempt was cancelled
    Increase the cancellation count by 1.
Otherwise, if the attempt fails
    Store 1 as the failure seen.
The condition ends.

The attempt ends.

Run the task Retry the wait.
```
**Expect:** `accept`; the harness cancels the run during the first attempt's wait. `cancellation count` is `1`,
no retry occurs (S-698, S-700), and `failure seen` is never bound because cancellation is not failure (S-322,
S-569). The timer fires once, which is observable as a single cancellation point.

### T-146 — a retry wait requires the `Time` effect · S-701, S-486 · invalid
```natura
Task: Flaky

The result is 10 divided by 0.

Task: Wait without the effect

Try to run the task Flaky.
Retry 1 times, waiting 2 seconds.

If the attempt fails
    Store the error of the attempt as the observed error.
The condition ends.

The attempt ends.
```
**Expect:** `reject : UndeclaredEffect` — a wait is a timed operation and needs `Time` unless the declaration pins
a logical clock (S-701).

### T-147 — a declared wait with `Time` is accepted · S-701 · valid
```natura
The test clock is a logical clock.

Task: Flaky

The result is 10 divided by 0.

Task: Wait with the effect

Effects:
    Time:
        Read the clock.

Use the clock the test clock.

Try to run the task Flaky.
Retry 1 times, waiting 2 seconds.

If the attempt fails
    Store the error of the attempt as the observed error.
The condition ends.

The attempt ends.
```
**Expect:** `accept`; the wait suspends the attempt and does not advance the logical clock by itself (S-701,
S-511), so the harness must advance `the test clock` by `2 seconds` for the retry to proceed.

### T-148 — a wait must be an exact `Duration` · S-701 · type
```natura
The test clock is a logical clock.

Task: Flaky

The result is 10 divided by 0.

Task: Numeric wait

Use the clock the test clock.

Try to run the task Flaky.
Retry 1 times, waiting 5.

If the attempt fails
    Store the error of the attempt as the observed error.
The condition ends.

The attempt ends.
```
**Expect:** `reject : TypeMismatch` — `5` is an `Integer`, not a `Duration`.

### T-149 — a calendar duration cannot be a retry wait · S-701, S-184 · type
```natura
The test clock is a logical clock.

Task: Flaky

The result is 10 divided by 0.

Task: Calendar wait

Use the clock the test clock.

Try to run the task Flaky.
Retry 1 times, waiting 2 months.

If the attempt fails
    Store the error of the attempt as the observed error.
The condition ends.

The attempt ends.
```
**Expect:** `reject : CalendarContextRequired` — `months` is a calendar duration, and a wait has no reference
instant (S-184, S-701).

### T-150 — a negative retry count is rejected · S-697 · invalid
```natura
The test clock is a logical clock.

Task: Flaky

The result is 10 divided by 0.

Task: Negative count

Use the clock the test clock.

Try to run the task Flaky.
Retry -1 times.

If the attempt fails
    Store the error of the attempt as the observed error.
The condition ends.

The attempt ends.
```
**Expect:** `reject : NegativeRetry` — the count is an `intLit` (S-161), so the sign lexes with it and the count is
rejected by S-697.

### T-151 — a retry count that is not a literal does not derive · S-694, S-697, S-702 · invalid
```natura
Task: Flaky

The result is 10 divided by 0.

Task: Non-literal count

Try to run the task Flaky.
Retry two times.

If the attempt fails
    Store the error of the attempt as the observed error.
The condition ends.

The attempt ends.
```
**Expect:** `reject : UnclassifiableStatement` — inside the owning `Try`, a clause head whose remainder does not
derive as `retryClause` is `UnclassifiableStatement` (S-702); the count must be an integer literal (S-697).

### T-155 — a `Try` without a failure branch is rejected · S-310 · invalid
```natura
Task: Something

The result is 1.

Try to run the task Something.

The attempt ends.
```
**Expect:** `reject : UnhandledAttempt`.

### T-156 — the result of a failed attempt is unavailable · S-309 · reference
```natura
Task: Something

The result is 1.

Try to run the task Something.

If the attempt fails
    Store the result of the attempt as the observed.
The condition ends.

The attempt ends.
```
**Expect:** `reject : ResultNotAvailable`.

### T-157 — the error of a successful attempt is unavailable · S-309 · reference
```natura
Task: Something

The result is 1.

Try to run the task Something.

If the attempt fails
    Store 1 as the flag.
Otherwise
    Store the error of the attempt as the observed.
The condition ends.

The attempt ends.
```
**Expect:** `reject : ResultNotAvailable`.

### T-158 — a narrowing branch needs a fallthrough · S-566 · invalid
```natura
Task: Something

The result is 1.

Try to run the task Something.

If the attempt fails with a NotFoundError
    Store 1 as the not found seen.
The condition ends.

The attempt ends.
```
**Expect:** `reject : IncompleteErrorHandling` — the remaining error types are not handled and there is no general
branch.

### T-159 — catching cancellation as an error is rejected · S-569 · invalid
```natura
Task: Something

The result is 1.

Try to run the task Something.

If the attempt fails with a Cancelled
    Store 1 as the flag.
Otherwise
    Store 0 as the flag.
The condition ends.

The attempt ends.
```
**Expect:** `reject : CancellationMisuse`.

### T-160 — `Expect` inside a test declaration is accepted · S-649, S-693 · valid
```natura
Test: one equals one

Expect 1 is equal to 1, otherwise "one equals one".
```
**Expect:** `accept`; the clause binds no name and changes no program state.

### T-161 — `Expect` outside a test declaration is misplaced · S-693, S-702 · invalid
```natura
Expect 1 is equal to 1, otherwise "not in a test".
```
**Expect:** `reject : MisplacedClause`.

---

## 93. Equivalence tests (S-677)

Each pair must produce identical IR. The registry entries are in `../grammar/Approved_Variant_Registry.md`.

| Test | Variant | Canonical | Registry entry |
|---|---|---|---|
| T-V001 | `the score of Tom is 95.` | `Tom's score is 95.` | V-001 |
| T-V003 | `Increase the total by 5.` | `the total becomes the total plus 5.` | V-003 |
| T-V005 | `Set the age to 19.` | `the age becomes 19.` | V-005 |
| T-V006 | `Run Calculate the average with [1, 2].` | `Run the task Calculate the average with [1, 2].` | V-006 |
| T-V007 | `Find every score whose is greater than 60.` | `Find all score whose is greater than 60.` | V-007 |
| T-V008 | `Find any score whose is greater than 60.` | `Find the first score whose is greater than 60.` | V-008 |
| T-V009 | `The total is a number, which may be nothing.` | `The total is an optional number.` | V-009 |
| T-V011 | `The scores are a List of Integers.` | `The scores are a collection of Integers.` | V-011 |
| T-V013 | `The all is the a union the b.` | `The all is the union of the a and the b.` | V-013 |
| T-V017 | `The total is 1 + 2 * 3.` | `The total is 1 plus 2 multiplied by 3.` | V-017 |
| T-V019 | `Tom is 18 years old.` | `Tom's age is 18 years.` | V-019 |

## 94. Determinism tests (S-678)

| Test | Program | Assertion |
|---|---|---|
| T-D01 | `examples/04_collections.natura` with the set-operation block repeated 1000× | identical output every run |
| T-D02 | `examples/07b_module_main.natura` | branch merge order is `[January, February, March]` on every run |
| T-D03 | `T-063` | union / intersection / difference orders identical every run |
| T-D04 | `T-060` | `Find any` returns the same element every run |
| T-D05 | `T-100` | logical-clock elapsed is identical every run |
| T-D06 | floating-point aggregation over 10 000 decimals | identical sum every run (no tree reduction) |

## 95. AI-independence tests (S-679)

| Test | Procedure | Assertion |
|---|---|---|
| T-A01 | compile and run all `examples/*.natura` with the assistant subsystem removed | identical results |
| T-A02 | compile `T-026` | the unresolved name produces a diagnostic with a *suggestion*, and no automatic repair |
| T-A03 | compile a program containing an unregistered phrasing | `reject : UnclassifiableStatement`; no model is consulted |

---

## 96. Coverage table (S-676)

| Part | Rules | Tests | Status |
|---|---|---|---|
| I — Lexical | S-138 … S-187 | T-001 … T-014 | covered |
| II — Declarations | S-188 … S-231 | T-020 … T-028 | covered |
| III — Semantic core | S-232 … S-254 | T-030 … T-035 | covered |
| IV — State | S-255 … S-277 | T-040 … T-042, T-051 | covered |
| V — Tasks | S-278 … S-328 | T-043 … T-051 | covered |
| VI — Collections | S-329 … S-385 | T-060 … T-068 | covered |
| VII — Conditions | S-386 … S-408 | T-070 … T-076 | covered |
| VIII — Iteration | S-409 … S-427 | T-079 … T-081 | covered |
| IX — Expressions | S-428 … S-457 | T-074, T-075, T-077, T-078 | covered |
| X — Rules | S-458 … S-478 | T-090 … T-094 | covered |
| XI — Events | S-479 … S-500 | T-095 … T-097, T-134, T-136, T-137 | covered |
| XII — Time | S-501 … S-520 | T-098 … T-100 | covered |
| XIII — Types | S-521 … S-538 | T-110 … T-113 | covered |
| XIV — Scope | S-539 … S-559 | T-114 … T-116 | covered |
| XV — Errors | S-560 … S-582 | T-117, T-091, T-061, T-130 … T-133, T-140 … T-151, T-155 … T-159 | covered |
| XVI — Effects | S-583 … S-599 | T-118 … T-120 | covered |
| XVII — Concurrency | S-600 … S-612 | T-121, T-122 | covered |
| XVIII — Memory | S-613 … S-623 | T-051 (borrow semantics), T-034 (lifetime) | partial |
| XIX — Modules | S-624 … S-637 | T-123, T-124 | covered |
| XX — Library | S-638 … S-650 | exercised indirectly by examples 06–08 | partial |
| XXI — AI | S-651 … S-659 | T-A01 … T-A03 | covered |
| XXII — Compiler | S-660 … S-670 | T-D01 … T-D06, T-A01 | covered |
| XXIII — Conformance | S-671 … S-680 | this suite | covered |
| XXIV — Versioning | S-681 … S-691 | requires two compiler versions | deferred |
| XXV — Semantic patch 0.5.1 | S-489, S-567, S-568, S-692 … S-702 | T-130 … T-161 | covered |

**Untested and therefore blocking for a 1.0 release** (recorded per S-676): S-613 … S-623 in full
(no allocator-level observable exists yet), S-638 … S-650 (library surface is specified but not enumerated),
S-681 … S-691 (needs a second released version to test compatibility against), and S-324, S-325 and S-570 (a
resource limit has no surface form in 0.5, so `ResourceExhausted` cannot be triggered deterministically).





