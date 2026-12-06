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
The success count is 0.
The failure count is 0.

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
    Increase the failure count by 1.
    Store the error of the attempt as the observed error.
Otherwise
    Increase the success count by 1.
    Store the result of the attempt as the observed value.
The condition ends.

The attempt ends.

Run the task Retry once.
```
**Expect:** `accept`; the first attempt fails with a division error and the second produces `-10`, so `success count` is
`1` and `failure count` is `0`. The `Otherwise` branch is taken and the failure branch is not executed (S-698 stops the
sequence at the first success). The second attempt observes `divisor` as `0`, written by the failed first attempt, so
the state change survives the retry (S-699). The observations are counters at the enclosing scope because a name
bound inside a branch is not read after the branch here (Q-043).

### T-142 — retries exhaust and the failure branch runs once · S-698, S-700 · runtime
```natura
The attempts is 0.
The failures is 0.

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
    Increase the failures by 1.
    Store the error of the attempt as the observed error.
Otherwise
    Store the result of the attempt as the observed value.
The condition ends.

The attempt ends.

Run the task Retry to exhaustion.
```
**Expect:** `accept`; `attempts` is `2`, `failures` is `1`, and the failure branch runs once. `the error of the attempt`
denotes the error raised by the second and final attempt; the first attempt's error is neither aggregated nor
observable (S-698). T-175 observes that fact through type narrowing, because 0.5 has no expression that compares two
errors (Q-044).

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
The failure count is 0.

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
    Increase the failure count by 1.
The condition ends.

The attempt ends.

Run the task Retry the wait.
```
**Expect:** `accept`; the harness cancels the run during the first attempt's wait. `cancellation count` is `1`, no
retry occurs (S-698, S-700), and `failure count` stays `0` because cancellation is not failure (S-322, S-569). The
timer fires once, which is observable as a single cancellation point.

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
A NotFoundError is an error with:
    a key, which is Text

Task: Something

The result is 1.

Try to run the task Something.

If the attempt fails with a NotFoundError
    Store 1 as the not found seen.
The condition ends.

The attempt ends.
```
**Expect:** `reject : IncompleteErrorHandling` — the remaining error types are not handled and there is no general
failure branch. Feasibility is decided before exhaustiveness (S-705): 0.5 declares no error surface for a task, so
`NotFoundError` is not established as impossible, the test is treated as possible, and no `ImpossibleErrorTest` is
reported on incomplete information (S-705, Q-042).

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

## Part XXVI — Semantic and grammar closure patch 0.5.1 (S-309, S-311, S-563, S-565 … S-567, S-694, S-701, S-703 … S-706)

These tests exercise the closure patch: the single line terminator of `tryStmt`, the error object reference and
its binding, the fixed diagnostic order for error tests, the numeric-literal position of the retry count, and the
optional retry wait.

### T-162 — `Try` without `Retry`, body on the next line · S-309, S-567 · valid
```natura
Task: Something

The result is 1.

Task: Guarded

Try to run the task Something.
If the attempt fails
    Store 1 as the fallback.
The condition ends.
The attempt ends.
```
**Expect:** `accept`; the failure branch begins on the line immediately after the attempted action, and no empty
line is required (S-147). Before the closure patch this program did not derive (P-01).

### T-163 — `Try` with `Retry`, body on the next line · S-567, S-696 · valid
```natura
Task: Something

The result is 10 divided by 0.

Task: Guarded with retry

Try to run the task Something.
Retry 1 times.
If the attempt fails
    Store 1 as the fallback.
The condition ends.
The attempt ends.
```
**Expect:** `accept`; the clause ends its own line and the failure branch follows immediately.

### T-164 — `Try` with `Retry` and several body statements · S-567, S-696, S-700 · runtime
```natura
The attempts is 0.

Task: Something

Effects:
    State modification:
        Modify the program state.

Increase the attempts by 1.

The result is 10 divided by 0.

Task: Guarded and counted

Effects:
    State modification:
        Modify the program state.

Try to run the task Something.
Retry 2 times.
Increase the attempts by 10.
If the attempt fails
    Increase the attempts by 100.
The condition ends.
The attempt ends.

Run the task Guarded and counted.
```
**Expect:** `accept`; `attempts` is `113` — three attempts (`3`), the statement after the clause once (`10`), and the
failure branch once (`100`).

### T-165 — a blank line after the attempted action is equivalent · S-147, S-309 · equivalent
```natura
Task: Something

The result is 1.

Task: Guarded

Try to run the task Something.
If the attempt fails
    Store 1 as the fallback.
The condition ends.
The attempt ends.
```
```natura
Task: Something

The result is 1.

Task: Guarded

Try to run the task Something.

If the attempt fails
    Store 1 as the fallback.
The condition ends.
The attempt ends.
```
**Expect:** both `accept`, identical IR — blank lines are insignificant (S-147, AX-3).

### T-166 — no blank line anywhere after the attempted action · S-147, S-567 · valid
```natura
Task: Something
The result is 1.
Task: Guarded
Try to run the task Something.
Retry 0 times.
If the attempt fails
    Store 1 as the fallback.
The condition ends.
The attempt ends.
```
**Expect:** `accept`; the program contains no empty line and no extra line terminator is demanded. This is the exact
regression P-01 removed.

### T-167 — the `Try` body still closes at its own end marker · S-309, S-392 · valid
```natura
Task: Something

The result is 1.

Task: Nested closure

Try to run the task Something.
If the attempt fails
    If 1 is equal to 1
        Store 1 as the inner flag.
    The condition ends.
The condition ends.
The attempt ends.
```
**Expect:** `accept`; the inner end marker closes the nested conditional, the next closes the failure branch's
conditional, and `The attempt ends.` closes the `Try` (S-392).

### T-168 — the current error is bound in the failure branch · S-703, S-704 · valid
```natura
The observed failures is 0.

Task: Might fail

The result is 10 divided by 0.

Task: Observe the failure

Effects:
    State modification:
        Modify the program state.

Try to run the task Might fail.
If the attempt fails
    Store the error of the attempt as the failure reason.
    Increase the observed failures by 1.
The condition ends.
The attempt ends.

Run the task Observe the failure.
```
**Expect:** `accept`; `observed failures` is `1` and `the failure reason` denotes the error object itself (S-704). The
binding is neither a conversion nor a copy.

### T-169 — the bound error keeps its declared type · S-561, S-565, S-704 · type
```natura
A NotFoundError is an error with:
    a key, which is Text

The recorded causes is 0.
The other failures is 0.

Task: Might fail

The result is 10 divided by 0.

Task: Record the cause

The input includes:
    a cause, which is a NotFoundError

Effects:
    State modification:
        Modify the program state.

Increase the recorded causes by 1.

Task: Pass the cause

Effects:
    State modification:
        Modify the program state.

Try to run the task Might fail.
If the attempt fails with a NotFoundError
    Store the error of the attempt as the failure cause.
    Run the task Record the cause with the failure cause.
Otherwise, if the attempt fails
    Increase the other failures by 1.
The condition ends.
The attempt ends.
```
**Expect:** `accept`; the narrowed reference has type `NotFoundError` and is accepted by a parameter of that type
(S-704.2, S-704.3). A value of any other type would be `TypeMismatch`.

### T-170 — two bindings of one error denote one error · S-562, S-704 · valid
```natura
The rebound errors is 0.

Task: Might fail

The result is 10 divided by 0.

Task: Bind twice

Effects:
    State modification:
        Modify the program state.

Try to run the task Might fail.
If the attempt fails
    Store the error of the attempt as the first error.
    Store the error of the attempt as the second error.
    Increase the rebound errors by 1.
The condition ends.
The attempt ends.
```
**Expect:** `accept`; both names denote the one raised error — binding copies nothing and creates no new error
(S-562, S-704.2). 0.5 has no expression that compares two errors, because `is the same as` is defined for entities
(S-234) and an error is not an entity, so identity is stated normatively rather than observed (Q-044).

### T-171 — the error is unavailable in a success branch · S-703 · reference
```natura
Task: Something

The result is 1.

Task: Guarded

Try to run the task Something.
Retry 2 times.
If the attempt fails
    Store 1 as the fallback.
Otherwise
    Store the error of the attempt as the observed error.
The condition ends.
The attempt ends.
```
**Expect:** `reject : ResultNotAvailable` — a success branch has no error (S-703.1), including after a retry sequence.

### T-172 — the error is unavailable in a cancellation branch · S-703 · reference
```natura
Task: Something

The result is 1.

Task: Guarded

Try to run the task Something.
If the attempt was cancelled
    Store the error of the attempt as the cancellation cause.
Otherwise, if the attempt fails
    Store 1 as the fallback.
The condition ends.
The attempt ends.
```
**Expect:** `reject : ResultNotAvailable` — a cancelled attempt has neither a result nor an error (S-322, S-569,
S-703.1).

### T-173 — an ordinary result is not an error · S-563, S-704 · type
```natura
A NotFoundError is an error with:
    a key, which is Text

Task: Something

The result is 1.

Task: Record the cause

The input includes:
    a cause, which is a NotFoundError

The result is 1.

Task: Confuse the result with an error

Try to run the task Something.
If the attempt fails
    Store 1 as the fallback.
Otherwise
    Store the result of the attempt as the cause.
    Run the task Record the cause with the cause.
The condition ends.
The attempt ends.
```
**Expect:** `reject : TypeMismatch` — `the result of the attempt` is an `Integer`, and an ordinary result value is not
an error (S-563).

### T-174 — an error is not implicitly converted to `Text` · S-530, S-703 · type
```natura
A NotFoundError is an error with:
    a key, which is Text

Task: Might fail

The result is 10 divided by 0.

Task: Describe the cause

The input includes:
    a message, which is Text

The result is 1.

Task: Treat the error as text

Try to run the task Might fail.
If the attempt fails with a NotFoundError
    Store the error of the attempt as the failure cause.
    Run the task Describe the cause with the failure cause.
Otherwise, if the attempt fails
    Store 1 as the fallback.
The condition ends.
The attempt ends.
```
**Expect:** `reject : TypeMismatch` — an error is never converted implicitly to `Text` or to any other type
(S-530, S-703.5).

### T-175 — after retries the error is the last attempt's · S-698, S-703 · runtime
```natura
The phase is 1.
The ones is [1].
The first error seen is 0.
The last error seen is 0.
The other error seen is 0.

Task: Fail differently

Effects:
    State modification:
        Modify the program state.

If the phase is equal to 1
    Set the phase to 2.
    Add "not a number" converted to Integer to the ones.
Otherwise
    Add the element at position 99 of [1, 2] to the ones.
The condition ends.

Task: Retry until exhausted

Effects:
    State modification:
        Modify the program state.

Try to run the task Fail differently.
Retry 1 times.

If the attempt fails with a ConversionFailed
    Increase the first error seen by 1.
Otherwise, if the attempt fails with an IndexOutOfBounds
    Increase the last error seen by 1.
Otherwise, if the attempt fails
    Increase the other error seen by 1.
The condition ends.

The attempt ends.

Run the task Retry until exhausted.
```
**Expect:** `accept`; the first attempt fails with `ConversionFailed` after setting `phase`, the second fails with
`IndexOutOfBounds`, and `last error seen` is `1` while `first error seen` and `other error seen` are `0`. Only the
last attempt's error is observable (S-698, S-703). The first attempt's state change survives the retry (S-699).

### T-176 — only `ImpossibleErrorTest` · S-565, S-705 · invalid
```natura
Task: Something

The result is 1.

Task: Guarded

Try to run the task Something.
If the attempt fails with a Text
    Store 1 as the fallback.
Otherwise, if the attempt fails
    Store 0 as the fallback.
The condition ends.
The attempt ends.
```
**Expect:** `reject : ImpossibleErrorTest` — `Text` is not an error type, so the test cannot narrow the error
reference (S-561, S-705.1). It is not `TypeMismatch`, and no `IncompleteErrorHandling` is reported because the chain
ends in a general failure branch (S-566).

### T-177 — only `IncompleteErrorHandling` · S-566, S-705 · invalid
```natura
A NotFoundError is an error with:
    a key, which is Text

Task: Something

The result is 1.

Task: Guarded

Try to run the task Something.
If the attempt fails with a NotFoundError
    Store 1 as the not found flag.
Otherwise, if the attempt fails with a PermissionDenied
    Store 1 as the denied flag.
The condition ends.
The attempt ends.
```
**Expect:** `reject : IncompleteErrorHandling` — both tests name error types, so feasibility is not established as
false (S-705.3), and the chain has no general failure branch (S-566).

### T-178 — both diagnostics on one chain · S-565, S-566, S-705 · invalid
```natura
Task: Something

The result is 1.

Task: Guarded

Try to run the task Something.
If the attempt fails with a Text
    Store 1 as the fallback.
The condition ends.
The attempt ends.
```
**Expect:** `reject : ImpossibleErrorTest and IncompleteErrorHandling` — the impossible test handles nothing, so the
remaining errors are unhandled and there is no general failure branch (S-705.1, S-705.2, S-705.4). The two findings
are independent, not a cascade (S-580), and are ordered by position then code (S-582).

### T-179 — repairing the impossible test leaves `IncompleteErrorHandling` · S-566, S-705 · invalid
```natura
A NotFoundError is an error with:
    a key, which is Text

Task: Something

The result is 1.

Task: Guarded

Try to run the task Something.
If the attempt fails with a NotFoundError
    Store 1 as the fallback.
The condition ends.
The attempt ends.
```
**Expect:** `reject : IncompleteErrorHandling` only — the repaired test is feasible, and the chain still has no
general failure branch (S-705.4).

### T-180 — a complete chain produces neither diagnostic · S-565, S-566, S-705 · valid
```natura
A NotFoundError is an error with:
    a key, which is Text

Task: Something

The result is 1.

Task: Guarded

Try to run the task Something.
If the attempt fails with a NotFoundError
    Store 1 as the not found flag.
Otherwise, if the attempt fails
    Store 1 as the other flag.
The condition ends.
The attempt ends.
```
**Expect:** `accept`; every test is feasible and the chain ends in a general failure branch.

### T-181 — `Retry 12 times` performs thirteen attempts · S-697, S-706 · runtime
```natura
The attempts is 0.
The failures is 0.

Task: Fail always

Effects:
    State modification:
        Modify the program state.

Increase the attempts by 1.

The result is 10 divided by 0.

Task: Retry twelve times

Effects:
    State modification:
        Modify the program state.

Try to run the task Fail always.
Retry 12 times.

If the attempt fails
    Increase the failures by 1.
The condition ends.

The attempt ends.

Run the task Retry twelve times.
```
**Expect:** `accept`; `attempts` is `13` (one initial attempt plus twelve retries) and `failures` is `1` (S-697,
S-706). T-140 covers `Retry 0 times`, T-141 `Retry 1 times`, T-150 `Retry -1 times`, and T-151 a non-literal count.

### T-182 — a non-integer retry count does not derive · S-706 · invalid
```natura
Task: Something

The result is 10 divided by 0.

Task: Guarded

Try to run the task Something.
Retry 1.5 times.

If the attempt fails
    Store 1 as the fallback.
The condition ends.
The attempt ends.
```
**Expect:** `reject : UnclassifiableStatement` — the count slot accepts `intLit` only, and `1.5` is a `decLit`
(S-706.4, S-702).

### T-183 — the sign belongs to the literal, not to a subtraction · S-452, S-706 · invalid
```natura
Task: Something

The result is 10 divided by 0.

Task: Guarded

Try to run the task Something.
Retry 1 - 1 times.

If the attempt fails
    Store 1 as the fallback.
The condition ends.
The attempt ends.
```
**Expect:** `reject : UnclassifiableStatement` — in the count slot the sign attaches only when `-` directly precedes
a digit (S-706.2), so `1 - 1` is not an `intLit` and the clause does not derive (S-706.4). T-150 is the contrast:
`Retry -1 times` is one literal and is rejected as `NegativeRetry`.

### T-184 — no implicit wait · S-511, S-701 · runtime
```natura
The test clock is a logical clock.
The phase is 1.
The ones is [1].
The successes is 0.
The failures is 0.

Task: Fail once then succeed

Effects:
    State modification:
        Modify the program state.

If the phase is equal to 1
    Set the phase to 2.
    Add the element at position 99 of [1, 2] to the ones.
The condition ends.

The result is 1.

Task: Retry without waiting

Effects:
    State modification:
        Modify the program state.

Use the clock the test clock.

Try to run the task Fail once then succeed.
Retry 1 times.

If the attempt fails
    Increase the failures by 1.
Otherwise
    Increase the successes by 1.
The condition ends.

The attempt ends.

Run the task Retry without waiting.
```
**Expect:** `accept`; `successes` is `1`, `failures` is `0`, and the run finishes **without the harness advancing the
clock**. `Retry 1 times.` has no wait (S-567, S-701), so no attempt suspends; a hidden wait would leave the pinned
logical clock unadvanced and the program unfinished (S-511).

### T-185 — the wait occurs exactly between attempts · S-700, S-701 · runtime
```natura
The test clock is a logical clock.
The phase is 1.
The ones is [1].
The successes is 0.
The failures is 0.

Task: Fail twice then succeed

Effects:
    State modification:
        Modify the program state.

If the phase is equal to 1
    Set the phase to 2.
    Add the element at position 99 of [1, 2] to the ones.
Otherwise, if the phase is equal to 2
    Set the phase to 3.
    Add the element at position 99 of [1, 2] to the ones.
The condition ends.

The result is 1.

Task: Retry with waits

Effects:
    Time:
        Read the clock.
    State modification:
        Modify the program state.

Use the clock the test clock.

Try to run the task Fail twice then succeed.
Retry 2 times, waiting 2 seconds.

If the attempt fails
    Increase the failures by 1.
Otherwise
    Increase the successes by 1.
The condition ends.

The attempt ends.

Run the task Retry with waits.
```
**Expect:** `accept`; `successes` is `1` and `failures` is `0`. The sequence requests exactly **two** waits — one
between attempts 1 and 2 and one between attempts 2 and 3 — and never before attempt 1 or after the successful third
attempt (S-700, S-701). The harness advances the pinned clock by `2 seconds` twice; the wait itself never advances it
(S-511).

---

## Part XXVII — Normative consistency and acceptance repair 0.5.1 (S-155, S-207, S-220, S-236, S-300, S-429, S-478, S-480, S-484, S-511, S-583, S-602, S-603, S-707)

These tests are normative expectations, not executed results: 0.5.1 has no parser, compiler, or runtime. Each
one names the rule it exercises, and each is classified `valid`, `invalid`, `type`, `reference`, `runtime`, or
`equivalent` as the earlier parts do.

### T-186 — `the result of the task` has no attempt meaning · S-207, S-300, S-703 · reference
```natura
Task: Something

The result is 1.

Task: Guarded

Try to run the task Something.
If the attempt fails
    Store the result of the task as the observed result.
Otherwise, if the attempt fails
    Store 1 as the fallback.
The condition ends.
The attempt ends.
```
**Expect:** `reject : UnresolvedReference` — `the result of the task` matches the ordinary property access
`the ⟨NAME⟩ of postfix` (S-207), not an attempt expression, so `result` and `task` must resolve as declared
names and neither does. The attempt form is `the result of the attempt` only (S-300, S-703, grammar expression
note 8).

### T-187 — `the error of the task` has no attempt meaning · S-207, S-703 · reference
```natura
Task: Something

The result is 1.

Task: Guarded

Try to run the task Something.
Retry 1 times.
If the attempt fails
    Store the error of the task as the observed error.
Otherwise, if the attempt fails
    Store 1 as the fallback.
The condition ends.
The attempt ends.
```
**Expect:** `reject : UnresolvedReference` — the same property-access reading as T-186. `the error of the
attempt` is the only error reference (S-703).

### T-188 — a query result is bound by the following `Store` · S-300, S-428, S-429 · valid
```natura
The scores are [58, 76, 92].

Task: Pick the best

Find the first score whose is greater than 90.
Store the result as the best score.

The result is the best score.
```
**Expect:** `accept`; the query's optional result is bound by the immediately following `Store the result as`
(S-300, S-429).

### T-189 — an unbound query is `DiscardedQuery` · S-429 · invalid
```natura
The scores are [58, 76, 92].

Task: Discard

Find all score whose is greater than 90.
```
**Expect:** `reject : DiscardedQuery` — the query's result is neither used inline nor bound (S-429).

### T-190 — `are` declares the same variable as `is` · S-220 · equivalent
```natura
The scores are [58, 76, 92].

Task: Count the scores

The result is the count of the scores.
```
```natura
The scores is [58, 76, 92].

Task: Count the scores

The result is the count of the scores.
```
**Expect:** both `accept`, identical IR — `are` is a plural subject form of the same declaration and changes
neither type nor lifetime (S-220, S-682).

### T-191 — `are` with an explicit type and initial value · S-220 · valid
```natura
The scores are a collection of Integers, initially [58, 76, 92].

Task: Count the scores

The result is the count of the scores.
```
**Expect:** `accept` (S-220).

### T-192 — a binding is usable to the end of its control block · S-707 · valid
```natura
The score is 95.

Task: Classify

If the score is at least 90
    Store "excellent" as the grade.

    If the grade is equal to "excellent"
        Store 1 as the confirmed.
    The condition ends.
The condition ends.
```
**Expect:** `accept`; `grade` is introduced at its `Store` line and stays in scope to the end marker of the
enclosing control block, including inside a nested conditional (S-707.1, S-707.2, S-549).

The same name bound in *two* branches of one conditional is deliberately **not** tested here: whether a second
`Store` re-binds or re-declares is Q-036, and a test must not prejudge it.
### T-193 — a binding made in one branch is not assumed initialised · S-707, S-221 · invalid
```natura
The score is 95.

Task: Pick a grade

If the score is at least 90
    Store "excellent" as the grade.
The condition ends.

The result is the grade.
```
**Expect:** `reject : UninitializedRead` — the name is in scope after the conditional (S-707.2) but the branch
that binds it need not have run, so reading it there is `UninitializedRead` (S-221, S-707.3). The diagnostic is
not `UnresolvedReference`; that is what S-707 makes testable.

### T-194 — a binding does not survive its control block · S-544, S-707 · reference
```natura
Task: Something

The result is 1.

Task: Guarded

Try to run the task Something.
If the attempt fails
    Store 1 as the fallback.
The condition ends.
The attempt ends.

The result is the fallback.
```
**Expect:** `reject : UnresolvedReference` — `fallback` is bound inside the `Try`'s control block, which ends at
`The attempt ends.`; leaving the block removes the name (S-544, S-707.2).

### T-195 — the unnamed-rule surface is rejected · S-478 · invalid
```natura
A Student is a person with:
    a name, which is Text

A student passes when their score is at least 60.
```
**Expect:** `reject : UnclassifiableStatement` — 0.5.1 has no production for the unnamed-rule sentence (S-478);
a rule is written with a `Rule:` header (S-215).

### T-196 — the identity key may state its type · S-236 · valid
```natura
A Student is a person with:
    a name, which is Text
    a student number, which is Text, which is the identity key

Tom is a Student.
```
**Expect:** `accept`; `a student number, which is Text, which is the identity key` is one `keyMember` (S-236,
grammar statement note 8). The untyped form `a student number, which is the identity key` remains valid.

### T-197 — article forms in reference slots · S-155, S-207 · valid
```natura
A Teacher is a person with:
    a name, which is Text

Ms Chen is a Teacher.

The scores are [1, 2, 3].
The test clock is a logical clock.

Task: Use the article forms

Effects:
    Notifications:
        Send a notification to Ms Chen.

Use the clock the test clock.

Add 4 to the scores.
Remove the first element of the scores from the scores.
Send a notification to Ms Chen with "The scores changed".
```
**Expect:** `accept`; `the scores` in a mutation target, `the test clock` in the clock directive, and a
notification recipient are all `nameRef` (grammar statement note 6). §7 fixes the reading: a leading `the` is
the article (S-155, S-207).

### T-198 — a generic change-trigger subject and article payload names · S-480, S-484 · valid
```natura
A Student is a person with:
    a name, which is Text
    a score, which is an Integer, which may change

A Teacher is a person with:
    a name, which is Text

Ms Chen is a Teacher.

Event: Score changed

Whenever a student's score changes, carrying the student and the old value and the new value

Effects:
    Notifications:
        Send a notification to Ms Chen.

Send a notification to Ms Chen with "A student's score changed".
```
**Expect:** `accept`; `a student` is a generic subject (`genericRef`, S-480) and the payload names may carry
the article (S-484, grammar statement note 6).

### T-199 — `must have a ⟨property⟩` · S-459 · valid
```natura
A Student is a person with:
    a name, which is Text
    a score between 0 and 100

The students are [].

Rule: Valid scores

Every student in the students must have a score between 0 and 100.

Evaluate before commit.
```
**Expect:** `accept`; the property after `have` is a `genericRef`, so the indefinite article is part of the
reference and not of the name (S-459, grammar statement note 6).

### T-200 — a creation names the new entity with an article-qualified name · S-245 · valid
```natura
A Student is a person with:
    a name, which is Text
    a student number, which is Text, which is the identity key

Task: Register

Effects:
    State modification:
        Modify the program state.

Create a new Student named the new student with name: "Ada" and student number: "S-1".

The result is the new student.
```
**Expect:** `accept`; `named the new student` introduces the name `new student`, and `the new student` is the
definite reference to it (S-245, S-155, §7).

### T-201 — a state-changing task declares the effect · S-583 · valid
```natura
A Student is a person with:
    a name, which is Text
    a score, which is an Integer, which may change

Tom is a Student.
Tom's score is 95.

Task: Record the score

Effects:
    State modification:
        Modify the program state.

Set Tom's score to 97.
```
**Expect:** `accept`; the task changes program state and declares `State modification`, which is the form S-583
requires. A transition with no effect declaration in its enclosing declaration is `UndeclaredEffect` (S-588).

### T-202 — advancing a declared clock needs no effect entry · S-511, S-512 · valid
```natura
The test clock is a logical clock.

Task: Simulate a day

Use the clock the test clock.

Advance the test clock by 24 hours.
```
**Expect:** `accept`; S-511 states that advancing a declared clock is not a capability, because S-585's operation
words name no operation for it, so no `Effects:` entry can state it and none is required (R-34). A clock *read*
in the same task would still need `Time` (S-509).

### T-203 — a `Shared` increment inside a parallel branch · S-602, S-603 · valid
```natura
The total is a shared Integer, initially 0.

Task: Count the items

The input is a collection of Text.

Effects:
    State modification:
        Write to the program state.

In parallel
    For each item in the input
        Increase the total by 1.
    The iteration ends.
The block ends.

The result is the count of the input.
```
**Expect:** `accept`; S-602 permits a branch write through a declared `Shared` container, and S-603 names
`Increase the counter by 1.` on a `Shared` value as one linearizable operation (R-33).

### T-204 — a non-`Shared` write inside a parallel branch · S-602 · invalid
```natura
The total is an Integer, initially 0.

Task: Count the items

The input is a collection of Text.

Effects:
    State modification:
        Modify the program state.

In parallel
    For each item in the input
        Increase the total by 1.
    The iteration ends.
The block ends.

The result is the total.
```
**Expect:** `reject : UnsafeSharedAccess` — the target is not a `Shared` container, so the branch write is not
the operation S-603 permits (S-602). The effect is declared, so `UndeclaredEffect` is not reported; the isolation
rule alone decides the diagnostic.

### T-205 — a `State modification` entry names `write` · S-584, S-585 · valid
```natura
A Student is a person with:
    a name, which is Text
    a score, which is an Integer, which may change

Tom is a Student.
Tom's score is 95.

Task: Record the score

Effects:
    State modification:
        Write to the program state.

Set Tom's score to 97.
```
**Expect:** `accept`; the entry's operation is `write`, one of S-585's canonical operation words, and its scope
is `the program state`. The one-time form `Modify the program state.` is not an effect entry, because `Modify`
is not an operation word (S-585, R-36); the examples and the canonical reference were corrected to `Write`.
### T-206 — the three argument separators are equivalent · S-296, S-297 · equivalent
```natura
Task: Produce

The input includes:
    a title, which is Text
    a format, which is Text, which is "PDF" by default

The result is the title.

Task: Three forms

Run the task Produce with "December", format: "PDF".
Run the task Produce with "December" and format: "PDF".
Run the task Produce with "December"
    and format: "PDF".

The result is 1.
```
**Expect:** all three `accept`, identical IR. `,`, `and`, and a line break are the three separators of `argList`
(S-296), and S-297 makes them equivalent: the separator is punctuation and may stand immediately before a named
parameter, but never becomes part of its name.

### T-207 — a doubled separator does not derive · S-296, S-297 · invalid
```natura
Task: Produce

The input includes:
    a title, which is Text

The result is the title.

Task: Bad separators

Run the task Produce with "December" and , "January".
```
**Expect:** `reject : UnclassifiableStatement` — `argList` permits exactly one separator between two arguments, so
`and ,` matches no production. The rule S-297 states is the boundary between punctuation and name, not a licence
to repeat punctuation.
### T-208 — a creation produces a bindable result handle · S-245, S-300 · valid
```natura
A Student is a person with:
    a name, which is Text

Task: Register one

Effects:
    State modification:
        Write to the program state.

Create a new Student with name: "Ada".
Store the result as the new student.

The result is the name of the new student.
```
**Expect:** `accept`; S-245 says a creation returns a reference to the new entity, so the creation produces a
result handle that the next `Store the result as ⟨name⟩` binds (S-300, R-37). A statement with no result — a
transition, mutation, deletion, effect action, directive or control construct — has no such handle.
## Part XXVIII — Deterministic parsing (S-708, S-709, S-710, S-711)

These tests pin the readings the audit chose. They are normative expectations: no parser exists, so none was run.

### T-209 — a type union is left-associative and flat · S-524, S-708 · valid
```natura
Task: Accept a union

The input includes:
    a value, which is an Integer or a Text or a Boolean

The result is 1.
```
**Expect:** `accept`; `Integer or Text or Boolean` is the union `{Integer, Text, Boolean}` with the reading
`(Integer or Text) or Boolean` (S-524, S-708). Because union members are a set (S-524), the shape of the tree does
not change the type, which is why the left-associative reading is safe to state.

### T-210 — `optional` binds tighter than `or` · S-523, S-708 · valid
```natura
Task: Accept an optional union

The input includes:
    a value, which is an optional Integer or a Text

The result is 1.
```
**Expect:** `accept`; the type is `(optional Integer) or Text`, not `optional (Integer or Text)` (S-708). The
second reading would make `value` present-or-nothing with a union behind the optional; the first makes it either
an optional `Integer` or a `Text`.

### T-211 — a kind test takes one atom, so `or` after it is logical · S-237, S-708 · valid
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
**Expect:** `accept`; the condition is `(the value is an Integer) or (the flag is true)`. `cmpOp`'s `is a`
alternative takes one `atomType` (S-708), so the `or` cannot be read as part of the type.

### T-212 — a union kind test needs parentheses · S-237, S-449, S-708 · valid
```natura
Task: Test a union kind

The input includes:
    a value, which is an Integer or a Text

If the value is a (Integer or Text)
    Store 1 as the matched.
The condition ends.

The result is 1.
```
**Expect:** `accept`; the parentheses make the kind test apply to the whole union (S-449, S-708). Without them the
`or` is logical, as T-211 shows.

### T-213 — a conversion target is one atom · S-530, S-708 · valid
```natura
The raw is "42".

Task: Convert or default

The value is the raw converted to Integer or 0.

The result is the value.
```
**Expect:** `accept`; the expression is `(the raw converted to Integer) or 0`. A union target would be written
`converted to (Integer or Text)` (S-708).

### T-214 — a bound may not contain a logical `and` without parentheses · S-451, S-708 · invalid
```natura
A Score is an Integer between 1 and 2 and 3.
```
**Expect:** `reject : UnclassifiableStatement` — `bound` is an `addExpr`, so `between 1 and 2` is the constraint
and the trailing `and 3` has no production (S-451 requires parentheses for a logical `and` inside a bound, and
S-708 keeps the bound unambiguous).

### T-215 — a trailing operator continues the line · S-142, S-144, S-710 · valid
```natura
The price is 10.
The tax is 2.

The total is the price plus
    the tax.

Task: Report

The result is the total.
```
**Expect:** `accept`; a line ending in a binary operator cannot terminate, so it continues (S-145, S-710). No
production carries `⟦CONT⟧`, and the boundary rule alone decides this case (S-144).

### T-216 — a bare `nothing` in `cmpRhs` is the Null state test · S-287, S-164, S-708 · valid · acceptance + AST interpretation
```natura
Task: Test the null state

The input includes:
    a value, which is an optional Text

If the value is nothing
    Store 1 as the null state.
The condition ends.

The result is 1.
```
**Expect:** `accept`; `the value is nothing` is the Null state test (S-287), not a null literal comparison. A
null literal comparison would be written `the value is equal to nothing` (S-164). This is the Q-052 resolution
(D-P28, Option C).
**Expected AST:** the condition is `NullStateTest(value)`, not `Comparison(value, EqualTo, NullLiteral)`. The
`cmpRhs → 'nothing'` branch is taken; the `cmpRhs → addExpr → nullLit` branch is excluded (S-712).

### T-217 — a bare `nothing` in `conditionPhrase` is the Null state test · S-287, S-164, S-708 · valid · acceptance + AST interpretation + ambiguity regression
```natura
Task: Test the null state in a condition

The input includes:
    a value, which is an optional Text

How many values are nothing.
```
**Expect:** `accept`; `nothing` in `conditionPhrase` position is the Null state test (S-287), not a null literal
value. A null literal comparison would be written `is equal to nothing` (S-164).
**Expected AST:** the predicate is `NullStateTest(value)`, not `NullLiteral`. The `cmpRhs → 'nothing'` branch is
taken; the independent `expr → literal → nullLit` branch is excluded from the canonical parse relation (S-712).
**Ambiguity regression:** this input must produce exactly one canonical parse tree. Two trees (Null test vs null
literal) would be a regression.

### T-218 — a bare `nothing` in `elementPredicate` is the Null state test · S-287, S-164, S-708 · valid · acceptance + AST interpretation + ambiguity regression
```natura
Task: Test the null state in a predicate

The input includes:
    a value, which is an optional Text

Find all values whose is nothing.
```
**Expect:** `accept`; `nothing` in `elementPredicate` position is the Null state test (S-287), not a null literal
value.
**Expected AST:** the predicate is `NullStateTest`, not `NullLiteral`. The `(is|are) cmpRhs → 'nothing'` branch
is taken; the independent `expr → literal → nullLit` branch is excluded (S-712).
**Ambiguity regression:** exactly one canonical parse tree.

### T-219 — a bare `nothing` in `isStmt` is the Null state test · S-287, S-164, S-708 · valid · acceptance + AST interpretation
```natura
Task: Test the null state in a query

The input includes:
    a value, which is an optional Text

Is the value nothing.
```
**Expect:** `accept`; `nothing` in `isStmt`'s `cmpRhs` is the Null state test (S-287), not a null literal value.
**Expected AST:** the query is `NullStateTest(value)`, not `Comparison(value, EqualTo, NullLiteral)`. The
`cmpRhs → 'nothing'` branch is taken; the `cmpRhs → addExpr → nullLit` branch is excluded (S-712).

### T-220 — a bare `nothing` in `queryExpr` is the Null state test · S-287, S-164, S-708 · valid · acceptance + AST interpretation
```natura
Task: Test the null state in a query expression

The input includes:
    a value, which is an optional Text

The value whose state is nothing.
```
**Expect:** `accept`; `nothing` in `queryExpr`'s `cmpRhs` is the Null state test (S-287), not a null literal
value.
**Expected AST:** the query is `NullStateTest(state)`, not `Comparison(state, EqualTo, NullLiteral)`. The
`cmpRhs → 'nothing'` branch is taken; the `cmpRhs → addExpr → nullLit` branch is excluded (S-712).

### T-221 — `nothing` in `pattern` is the explicit null pattern · S-396, S-164, S-708 · valid · acceptance + AST interpretation + ambiguity regression
```natura
Task: Test the null pattern

The input includes:
    a value, which is an optional Text

Match the value against:
    when nothing
        Store 1 as the matched.
    otherwise
        Store 0 as the matched.
The match ends.

The result is the matched.
```
**Expect:** `accept`; `nothing` in `pattern` position is the explicit null pattern (S-396), not the
`literal → nullLit` path. Both would match null, but the explicit form is the single reading (Q-052).
**Expected AST:** the case pattern is `NullPattern`, not `LiteralPattern(NullLiteral)`. The `pattern → 'nothing'`
branch is taken; the `pattern → literal → nullLit` branch is excluded (S-712).
**Ambiguity regression:** this input must produce exactly one canonical parse tree. This is **not** a negative
test — the input is accepted; the regression assertion is that it has one parse tree, not that it is rejected.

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
| T-V002 | `5 is not in the scores.` | `not (5 is in the scores).` | V-002 |
| T-V004 | `Decrease the retry count by 1.` | `the retry count becomes the retry count minus 1.` | V-004 |
| T-V010 | `a collection of nullable Text` | `a collection of optional Text` | V-010 |
| T-V012 | `either Integer or Text` | `an Integer or a Text` | V-012 |
| T-V014 | `the a students intersect the b students` | `the elements common to the a students and the b students` | V-014 |
| T-V015 | `the a students without the b students` | `the elements of the a students that are not in the b students` | V-015 |
| T-V016 | `Otherwise if the score is at least 60` | `Otherwise, if the score is at least 60` | V-016 |
| T-V018 | `Tom is a Student, whose score is 95.` | `Tom is a Student.` + `Tom's score is 95.` | V-018 |
| T-V020 | `Entity: Tom` + `Tom is a Student.` | `Tom is a Student.` | V-020 |
| T-V021 | `If the score is at least 60, Store "passing" as the grade.` | `If the score is at least 60` + `Store "passing" as the grade.` + `The condition ends.` | V-021 |
| T-V022 | `a nickname, which is Text, which may be omitted` | unchanged (both clauses are canonical) | V-022 |
| T-V023 | `the number of the scores` | `the count of the scores` | V-023 |
| T-V024 | `the sum of the scores` | `the total of the scores` | V-024 |
| T-V025 | `the scores's first element` | `the first 1 of the scores` | V-025 |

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
| XV — Errors | S-560 … S-582 | T-117, T-091, T-061, T-130 … T-133, T-140 … T-151, T-155 … T-159, T-168 … T-180 | covered |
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
| XXVI — Semantic and grammar closure patch 0.5.1 | S-147, S-309, S-311, S-452, S-511, S-530, S-561, S-563, S-565 … S-567, S-694, S-701, S-703 … S-706 | T-162 … T-185 | covered |
| XXVII — Normative consistency and acceptance repair 0.5.1 | S-155, S-207, S-220, S-236, S-245, S-296, S-297, S-300, S-428, S-429, S-459, S-478, S-480, S-484, S-511, S-544, S-583, S-584, S-585, S-602, S-603, S-707 | T-186 … T-208 | covered |
| XXVIII — Deterministic parsing 0.5.1 | S-144, S-237, S-449, S-451, S-523, S-524, S-530, S-708, S-709, S-710, S-711 | T-209 … T-215 | covered |
| XXIX — Q-052 null-state disambiguation 0.5.1 | S-164, S-287, S-396, S-708 | T-216 … T-221 | covered |

**Untested and therefore blocking for a 1.0 release** (recorded per S-676): S-613 … S-623 in full
(no allocator-level observable exists yet), S-638 … S-650 (library surface is specified but not enumerated),
S-681 … S-691 (needs a second released version to test compatibility against), and S-324, S-325 and S-570 (a
resource limit has no surface form in 0.5, so `ResourceExhausted` cannot be triggered deterministically).

**Limits of the XXVI tests**, recorded so that no coverage claim is overstated. T-170 states error identity
normatively because no expression compares two errors (Q-044). T-176, T-178 and T-179 decide feasibility only for a
type that cannot be an error, because 0.5 declares no error surface for a task (Q-042). T-141 and T-142 observe
their results through enclosing counters; branch-level visibility of a `Store` is now stated by S-707, so those
tests remain valid but are no longer forced into that shape. None of the gaps is hidden by a test expectation.

**Limits of the XXVII tests.** T-186 and T-187 assert `UnresolvedReference`, not "does not derive": the narrowed
`attemptExpr` leaves `the result of the task` matching the general property access (S-207), so the phrase is
rejected by resolution rather than by syntax. T-192, T-193 and T-194 test the *stated* consequence of S-707; a
compiler must also accept them — none of them has been run, because 0.5.1 has no compiler. Every test in this
part is a normative expectation.





