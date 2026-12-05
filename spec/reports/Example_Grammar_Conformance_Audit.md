# Example Grammar Conformance Audit — Natura 0.5.1

**Scope:** every tracked `.natura` file under `spec/examples/`, audited after the 0.5.1 normative consistency
closure. **Method:** each logical line is attributed to a grammar production in
`../grammar/Natura_Formal_Grammar.md`, after the Tier-2 rewrites of `../grammar/Approved_Variant_Registry.md`
(S-193, S-671). Comments and blank lines are not statements and are not attributed.

**This audit is a manual reading, not a machine parse.** No parser exists in 0.5.1, so no line was accepted by a
program. A line marked *Derivable* means that a production was identified that generates its token sequence and
that every name in it resolves to a declaration in the same file (or to a declared parameter, member, or payload
name). Where that could not be shown, the line is not marked Derivable.

**Categories**

| Category | Meaning |
|---|---|
| **Derivable** | A production generates the line and every name resolves to a declaration. |
| **Not Derivable** | No production generates the line. |
| **Semantically Undefined** | The line derives, but no rule gives it a meaning, so its behaviour cannot be determined. |
| **Requires Further Evidence** | The line derives and a meaning is plausible, but a rule needed to confirm it is missing or contradicts itself. |

**Result.** 9 examples, 455 physical lines of which 258 are statements, members, or directive entries. **9 of 9
files are Derivable.** No line is Not Derivable. 12 lines are Requires Further Evidence, all for the same three
open questions (Q-046, Q-036/Q-049, Q-048); none is Semantically Undefined.

---

## 1. `01_basics.natura` — 37 lines

| Line(s) | Content | Production | Status |
|---|---|---|---|
| 5–9 | `A Student is a person with:` + 4 member lines | `typeDecl`, `propertyMember` ×4 (`constraint` at 8, `(',', 'in', unitWord)` at 7) | Derivable |
| 11–13 | `A Class is a group with:` + `a teacher, which is Text` + `some students, which are many Student` | `typeDecl`, `propertyMember`, `relationshipMember` (`cardWord` = `many`) | Derivable |
| 15–16 | `A Graduate is a Student with:` + member | `typeDecl` (S-200 inheritance), `propertyMember` | Derivable |
| 18–19 | `Tom is a Student.` / `Ada is a Student.` | `entityDecl` | Derivable |
| 20 | `Tom's age is 18 years.` | `fact`; `quantityLit` = `intLit` + `unitWord` | Derivable |
| 21 | `Tom's score is 95.` | `fact` | Derivable |
| 22 | `Set Tom's enrollment status to "active".` | `transition` (`'set' target 'to' expr`) | Derivable (see note 1) |
| 24–26 | `Ada's age …` / `Ada's score …` / `Ada's enrollment status becomes …` | `fact`, `fact`, `transition` (`'becomes'`) | Derivable (see note 1) |
| 28 | `Tom's score becomes 97.` | `transition` | Derivable (see note 1) |
| 30 | `The passing score is a constant 60.` | `constantDecl` | Derivable |
| 32 | `The failing score is the passing score minus 1.` | `varDecl` (`is expr`), `addExpr` (`minus`) | Derivable |
| 36 | `Tom's score is 97.` | `fact` | Derivable |
| 37 | `Tom's score becomes 97.` | `transition` | Derivable (see note 1) |

**Note 1 (Q-046).** Lines 22, 26, 28 and 37 change state at module level. S-583 binds an `Effects:` block to a
*declaration*; no rule states whether a top-level statement belongs to the module's effect set or whether the
module must declare one. The lines are **Requires Further Evidence** for that reason only — the syntax derives
and no stated rule rejects them.

## 2. `02_tasks.natura` — 36 lines

| Line(s) | Content | Production | Status |
|---|---|---|---|
| 5 | `A Score is an Integer between 0 and 100.` | `aliasDecl` + `constraint` | Derivable |
| 7 | `Task: Calculate the average` | `taskDecl` | Derivable |
| 9 | `The input is a collection of Integers.` | `paramSection` → `param` (anonymous `typeExpr`) | Derivable |
| 11 | `The result is the total of the input divided by the count of the input.` | `resultSection`; `aggregateExpr` ×2 inside `mulExpr` | Derivable |
| 13 | `The result may be cached.` | `cacheDirective` | Derivable |
| 15 | `Task: Generate a report` | `taskDecl` | Derivable |
| 17–20 | `The input includes:` + 3 parameter lines | `paramSection` → `descBlock(param)`; `param`, `paramMods` (default, `cardinalityClause`) | Derivable |
| 22–25 | `Results:` + 3 result lines | `resultSection` → `descBlock(resultItem)`; `aggregateExpr` | Derivable |
| 28 | `Run the task Calculate the average with [85, 92, 76].` | `invocation`, `argList`, `collectionLit` | Derivable |
| 29 | `Store the result as the class average.` | `binding`; S-300 handle | Derivable |
| 32 | `Run the task Generate a report with "December" and scores: [85, 92, 76].` | `invocation`, `argList` (`and` separator, named `arg`) | Derivable (see note 2) |
| 33 | `Store the average as the report average.` | `binding`; S-303 named-result binding | Derivable |
| 36 | `Run the task Generate a report with "December", scores: [85, 92, 76].` | `invocation`, `argList` (`,` separator) | Derivable (see note 2) |

**Note 2 (Q-048).** S-297 says a separator "may not immediately precede a named argument's parameter name", but
both of its own examples — and lines 32 and 36 here — do exactly that. The grammar and S-296/S-298 agree with the
examples, so the lines are Derivable; the sentence in S-297 is the defect, recorded as Q-048.

## 3. `03_control_flow.natura` — 51 lines

| Line(s) | Content | Production | Status |
|---|---|---|---|
| 5 | `The retry count is an Integer, initially 0.` | `varDecl` (typed, `initially`) | Derivable |
| 7–8 | `The queue …` / `The backlog …` | `varDecl` (typed, `initially`), `collectionLit` | Derivable |
| 10 | `Task: Grade the students` | `taskDecl` | Derivable |
| 12–14 | `The input includes:` + 2 parameters | `paramSection` → `descBlock(param)`; `paramMods` default | Derivable |
| 16 | `For each student at position rank in students` | `iterationStmt` (position clause) | Derivable |
| 17 | `If rank is greater than 100` | `ifStmt` (`expr` alternative) | Derivable |
| 18 | `Stop the iteration.` | `stopStmt` | Derivable |
| 19 | `Otherwise, if the student's score is equal to 0` | `ifStmt` continuation (`'otherwise' ','? 'if'`) | Derivable |
| 20 | `Skip to the next student.` | `skipStmt` (S-415; target is the iteration variable) | Derivable |
| 21 | `The condition ends.` | `endMarker` (`structure` = `condition`) | Derivable |
| 23 | `If the student's score is at least the pass mark` | `ifStmt` | Derivable |
| 24 | `Set the student's enrollment status to "passed".` | `transition` | Derivable (see note 1) |
| 25 | `Otherwise, if … (the pass mark minus 10)` | `ifStmt`; `'(' expr ')'` | Derivable |
| 26–28 | `Set …` / `Otherwise` / `Set …` | `transition`, `ifStmt` continuation, `transition` | Derivable (see note 1) |
| 29–30 | `The condition ends.` / `The iteration ends.` | `endMarker` ×2 | Derivable |
| 32–37 | `Match … against:` + `when 60` + `Store …` + `otherwise` + `Store …` + end | `matchExpr`, `caseClause`, `pattern` = `literal`, `binding` | Derivable |
| 40–42 | `Repeat 3 times` + `Increase the retry count by 1.` + end | `iterationStmt` (fixed), `transition` (`increase … by`) | Derivable |
| 45–47 | `While the count of the queue is greater than 0` + body + end | `iterationStmt` (`conditionExpr`), `mutation` (`'remove' expr 'from' nameRef`) | Derivable (see note 1) |
| 49–51 | `Repeat until the count of the backlog is equal to 0` + body + end | `iterationStmt`, `mutation` | Derivable (see note 1) |

## 4. `04_collections.natura` — 61 lines

| Line(s) | Content | Production | Status |
|---|---|---|---|
| 6 | `A Score is an Integer between 0 and 100.` | `aliasDecl` | Derivable |
| 8 | `The scores are [85, 92, 76, 58, 95].` | `varDecl` (`'are'` alternative, S-220) | Derivable |
| 10 | `The passing scores are the scores that are at least 60.` | `varDecl`; `queryExpr` (`'the' ⟨NAME⟩ 'that' elementPredicate`) | Derivable |
| 12 | `The excellent score count is the count of the scores that are greater than 90.` | `varDecl`; `aggregateExpr` with `queryExpr` argument | Derivable |
| 15 | `Find any score whose is greater than 90.` | V-008 → `Find the first …`; `findStmt`, `elementPredicate` (`'is' cmpRhs`) | Derivable |
| 16 | `Store the result as the first excellent score.` | `binding`; S-300/S-429 query handle | Derivable |
| 18–19 | `Find none score …` / `Store the result …` | `findStmt`, `binding` | Derivable |
| 22–23 | `Find all score …` / `Store the result …` | `findStmt`, `binding` | Derivable |
| 26–28 | `The best score is …` / `The worst score is …` / `The typical score is …` | `varDecl`; `aggregateExpr`; `postfix` (`, or nothing`) | Derivable |
| 30 | `Sort the scores from highest to lowest.` | `sortStmt` | Derivable |
| 31 | `Store the result as the ranked scores.` | `binding`; S-300 handle for a collection action | Derivable |
| 33–35 | `The first score is …` / `The top three scores are …` / `The middle scores are …` | `varDecl`; `aggregateExpr` (first/last element, first N, elements from … to …) | Derivable |
| 38–42 | `Task: Calculate square` + input + result | `taskDecl`, `paramSection`, `resultSection` | Derivable |
| 44–45 | `Apply Calculate square to each number in [2, 3, 4].` / `Store the result …` | `applyStmt`, `binding` | Derivable |
| 48–49 | `The class a students are …` / `The class b students are …` | `varDecl` (`'are'`) | Derivable |
| 51–53 | `The both classes are …` / `The either class is …` / `The only class a is … without …` | `varDecl`; `collectionExpr`; V-015 → `the elements of … that are not in …` | Derivable |
| 56 | `The lazy passing scores are a lazy collection containing …` | `varDecl` (`'are'`); `collectionExpr` (`'a' 'lazy' 'collection' 'containing'`) | Derivable |
| 58 | `The natural numbers are an infinite collection beginning at 1, increasing by 1.` | `varDecl` (`'are'`); `collectionExpr` (`'an' 'infinite' 'collection' …`) | Derivable |
| 60–61 | `Materialize the first 100 …` / `Store the result …` | `materializeStmt`, `binding` | Derivable |

## 5. `05_rules_events.natura` — 88 lines

| Line(s) | Content | Production | Status |
|---|---|---|---|
| 6 | `A Score is an Integer between 0 and 100.` | `aliasDecl` | Derivable |
| 8–10 | `A Student is a person with:` + 2 members | `typeDecl`, `propertyMember` | Derivable |
| 12–13 | `A Teacher is a person with:` + member | `typeDecl`, `propertyMember` | Derivable |
| 15–16 | `Tom is a Student.` / `Tom's score is 95.` | `entityDecl`, `fact` | Derivable |
| 18 | `Ms Chen is a Teacher.` | `entityDecl` | Derivable |
| 20–22 | `The scores are [95].` / `The enrolled students are [Tom].` / `The registered students are [Tom].` | `varDecl` (`'are'`) | Derivable |
| 25 | `Rule: Valid scores` | `ruleDecl` | Derivable |
| 27 | `Every score in the scores must be between 0 and 100.` | `quantifiedCondition`; `conditionPhrase` → `cmpRhs` | Derivable |
| 29 | `Evaluate before commit.` | `evaluateDirective` | Derivable |
| 32 | `Rule: Consistent enrollment` | `ruleDecl` | Derivable |
| 34 | `Every student in the enrolled students must exist in the registered students.` | `quantifiedCondition`; `conditionPhrase` (`'exist' 'in' postfix`) | Derivable |
| 36 | `Evaluate on change.` | `evaluateDirective` | Derivable |
| 39 | `Rule: Passing threshold` | `ruleDecl` | Derivable |
| 41 | `Every Student must have a score at least 60.` | `quantifiedCondition` (type form); `conditionPhrase` → `'have' genericRef cmpRhs` | Derivable |
| 44 | `Task: Inspect the rules` | `taskDecl` | Derivable |
| 46–48 | `Effects:` + `Notifications:` + one entry | `effectsSection`, `effectGroup`, `effectEntry` (`effectOp` = `send`) | Derivable |
| 50 | `Check the rule Valid scores.` | `checkRuleStmt` | Derivable |
| 51 | `Store the result as the score rule status.` | `binding`; S-300/S-429 query handle | Derivable |
| 53 | `If the score rule status is the same as violated` | `ifStmt`; `cmpOp` (`is the same as`), `ruleStatusLit` | Derivable |
| 54 | `Send a notification to Ms Chen with "…".` | `notification` (`nameRef` recipient) | Derivable |
| 55 | `The condition ends.` | `endMarker` | Derivable |
| 57 | `The result is the score rule status.` | `resultSection` | Derivable |
| 60 | `Event: Score changed` | `eventDecl` | Derivable |
| 62 | `Whenever a student's score changes, carrying the student and the old value and the new value` | `changeTrigger` (`genericRef` subject); `payloadClause` with `nameRef` names | Derivable |
| 64–66 | `Effects:` + `Notifications:` + entry | `effectsSection`, `effectGroup`, `effectEntry` | Derivable |
| 68 | `Send a notification to Ms Chen with "…".` | `notification` | Derivable |
| 71 | `Event: Audit requested` | `eventDecl` | Derivable |
| 73 | `Whenever Audit requested is raised, carrying the reason` | `occurrenceTrigger`; `payloadClause` | Derivable |
| 75–77 | `Effects:` + `Notifications:` + entry | `effectsSection` etc. | Derivable |
| 79 | `Send a notification to Ms Chen with "…".` | `notification` | Derivable |
| 82 | `Task: Request an audit` | `taskDecl` | Derivable |
| 84–86 | `Effects:` + `Notifications:` + entry | `effectsSection` etc. | Derivable |
| 88 | `Raise Audit requested with "The score rule is violated".` | `raiseStmt` | Derivable (see note 3) |

**Note 3 (Q-047).** S-482 places raising in the `Notifications` category, but S-585's closed operation list has
no `raise`, so the declared entry names `send`. The line derives and its category is right; the operation word is
the gap, recorded as Q-047. Status: Derivable for the statement, Requires Further Evidence for the effect entry
pair (line 86 with line 88).

## 6. `06_effects_errors_time.natura` — 88 lines

| Line(s) | Content | Production | Status |
|---|---|---|---|
| 6 | `Uses: Files` | `usesDecl` | Derivable |
| 8–10 | `A Student is a person with:` + 2 members | `typeDecl`, `propertyMember` | Derivable |
| 12 | `Task: Generate a report` | `taskDecl` | Derivable |
| 14–17 | `The input includes:` + 3 parameters | `paramSection`, `descBlock(param)`, `param` | Derivable |
| 19–26 | `Effects:` + 3 groups and 4 entries | `effectsSection`, `effectGroup` ×3, `effectEntry` ×4 | Derivable |
| 28 | `Try to run the task Calculate the average with the scores.` | `tryStmt` → `actionStmt` → `invocation` | Derivable |
| 29 | `Retry 2 times, waiting 2 seconds.` | `retryClause` (`intLit`, `expr` = `quantityLit`) | Derivable |
| 31 | `If the attempt fails` | `ifStmt` (attempt-test alternative) | Derivable |
| 32 | `Store the error of the attempt as the failure reason.` | `binding`; `attemptExpr` (`error`), S-703/S-704 | Derivable |
| 33 | `Send a notification to the report owner with "…".` | `notification` (`nameRef` to the parameter) | Derivable |
| 34 | `Otherwise` | `ifStmt` continuation | Derivable |
| 35 | `Store the result of the attempt as the report average.` | `binding`; `attemptExpr` (`result`) | Derivable |
| 36 | `The condition ends.` | `endMarker` | Derivable |
| 38–39 | `Run the task Create a file from Files …` / `Store the result …` | `invocation` (`from` module), `binding` | Derivable |
| 41 | `Run the task Write to a file from Files with …` | `invocation` | Derivable |
| 43 | `Run the task Close a file from Files with …` | `invocation` | Derivable |
| 45 | `The attempt ends.` | `endMarker` (`attempt`) | Derivable |
| 47 | `Task: Transfer a score` | `taskDecl` | Derivable |
| 49–51 | `The input includes:` + 2 parameters | `paramSection`, `param` | Derivable |
| 53–55 | `Effects:` + `State modification:` + entry | `effectsSection` etc. | Derivable |
| 57–59 | `Begin a transaction` + `Set …` + end | `txStmt`, `transition`, `endMarker` | Derivable |
| 62 | `Event: Morning report` | `eventDecl` | Derivable |
| 64 | `Every day at 09:00 in the Europe/Berlin zone` | `scheduleTrigger` → `recurrence` (`recurrencePeriod`, `timeLit`, `zoneName`) | Derivable |
| 66–72 | `Effects:` + 3 groups and 3 entries | `effectsSection` etc. | Derivable |
| 74 | `Run the task Generate a report with "Daily report" and scores: [1, 2, 3] and report owner: "the board".` | `invocation`, `argList`, `collectionLit` | Derivable (see note 2) |
| 76 | `The test clock is a logical clock.` | `varDecl` (typed form, `compoundType` = `logical clock`) | Derivable |
| 78 | `Task: Simulate a morning` | `taskDecl` | Derivable |
| 80 | `Use the clock the test clock.` | `clockDirective` (`nameRef`) | Derivable |
| 82 | `Advance the test clock by 24 hours.` | `advanceStmt` (`nameRef`, `quantityLit`) | Derivable (see note 4) |
| 84 | `Task: Calculate the average` | `taskDecl` | Derivable |
| 86 | `The input is scores, which is a collection of Integers.` | `paramSection` → `param` (named, `typeExpr`) | Derivable |
| 88 | `The result is the average of the scores.` | `resultSection`; `aggregateExpr` | Derivable |

**Note 4.** Line 82 advances a pinned logical clock inside a task that declares no `Effects:` block. S-512 pins
the clock; whether `Advance` on a pinned clock still needs the `Time` effect is not stated. The line derives;
the effect question is **Requires Further Evidence** and is recorded with Q-046.

## 7. `07a_module_reports.natura` — 41 lines

| Line(s) | Content | Production | Status |
|---|---|---|---|
| 4 | `Module: Reports` | `module` | Derivable |
| 6 | `Uses: Files` | `usesDecl` | Derivable |
| 8–10 | `Exports:` + 2 export items | `exportsDecl` → `descBlock(exportItem)`; `exportItem`, `exportTarget` | Derivable |
| 12 | `Task: Calculate the average` | `taskDecl` | Derivable |
| 14 | `The input is a collection of Integers.` | `paramSection` → `param` | Derivable |
| 16 | `The result is the total of the input divided by the count of the input.` | `resultSection`; `aggregateExpr` | Derivable |
| 18 | `The result may be cached.` | `cacheDirective` | Derivable |
| 20 | `Task: Generate a report` | `taskDecl` | Derivable |
| 22–24 | `The input includes:` + 2 parameters | `paramSection`, `param` | Derivable |
| 26–28 | `Effects:` + `File access:` + entry | `effectsSection` etc. | Derivable |
| 30 | `Run the task Calculate the average with scores.` | `invocation` | Derivable |
| 32 | `Store the result as the report average.` | `binding` | Derivable |
| 34–35 | `Run the task Create a file from Files …` / `Store the result …` | `invocation`, `binding` | Derivable |
| 37 | `Run the task Write to a file from Files with …` | `invocation` | Derivable |
| 39 | `Run the task Close a file from Files with …` | `invocation` | Derivable |
| 41 | `The result is the report average.` | `resultSection` | Derivable |

## 8. `07b_module_main.natura` — 40 lines

| Line(s) | Content | Production | Status |
|---|---|---|---|
| 5 | `Module: Main` | `module` | Derivable |
| 7 | `Uses: Reports, Files, Testing` | `usesDecl` | Derivable |
| 9 | `The total reports is a shared Integer, initially 0.` | `varDecl` (typed, `compoundType` = `shared`) | Derivable |
| 11 | `The results channel is a channel carrying Decimals.` | `varDecl` (typed, `compoundType` = `channel carrying`) | Derivable |
| 13 | `Task: Build all reports` | `taskDecl` | Derivable |
| 15 | `The input is a collection of Text.` | `paramSection` → `param` | Derivable |
| 17–19 | `Effects:` + `File access:` + entry | `effectsSection` etc. | Derivable |
| 21 | `In parallel` | `parallelStmt` | Derivable |
| 22 | `For each title in the input` | `iterationStmt` | Derivable |
| 23 | `Run the task Generate a report from Reports with the title and scores: [70, 80, 90].` | `invocation` (`from` module), `argList` | Derivable |
| 24 | `Store the result as the report average.` | `binding` | Requires Further Evidence (see note 5) |
| 26 | `Increase the total reports by 1.` | `transition` (`increase … by`) | Requires Further Evidence (see note 6) |
| 27–28 | `The iteration ends.` / `The block ends.` | `endMarker` ×2 | Derivable |
| 30 | `The result is the total reports.` | `resultSection` | Derivable |
| 32–33 | `Run the task Build all reports with […]` / `Store the result as …` | `invocation`, `binding` | Derivable |
| 35 | `Test: building three reports succeeds` | `testDecl` | Derivable |
| 37–38 | `Run the task Build all reports with […]` / `Store the result as …` | `invocation`, `binding` | Derivable |
| 40 | `Expect the report count is equal to 3, otherwise "…".` | `expectClause` | Derivable |

**Note 5 (Q-036).** Line 24 is inside a `For each` inside `In parallel`, so it binds `report average` on every
dependency iteration. No rule states whether a second `Store` of the same name re-binds or re-declares (Q-036);
S-158 covers declarations only. The line derives; the binding semantics are unstated.

**Note 6 (Q-049).** Line 26 writes program state inside a parallel branch. S-602 forbids that unless the write is
a `Shared` operation (S-603), and no rule or production says whether `Increase … by` on a `shared` container is
that operation. The line derives; the permission is unstated. This is the only line in the examples that a stated
rule may reject.

## 9. `08_full_program.natura` — 85 lines

| Line(s) | Content | Production | Status |
|---|---|---|---|
| 5 | `Module: Registration` | `module` | Derivable |
| 7 | `Uses: Reports, Files` | `usesDecl` | Derivable |
| 9 | `A Score is an Integer between 0 and 100.` | `aliasDecl` | Derivable |
| 11–15 | `A Student is a person with:` + 4 members | `typeDecl`; `propertyMember` ×3, `keyMember` (typed form, S-236) | Derivable |
| 17–18 | `A Registrar is a person with:` + member | `typeDecl`, `propertyMember` | Derivable |
| 20 | `Ms Chen is a Registrar.` | `entityDecl` | Derivable |
| 22 | `The student records are [].` | `varDecl` (`'are'`), `collectionLit` | Derivable |
| 24 | `The passing score is a constant 60.` | `constantDecl` | Derivable |
| 26 | `Rule: Valid registration` | `ruleDecl` | Derivable |
| 28 | `Every student in the student records must have a score between 0 and 100.` | `quantifiedCondition`; `conditionPhrase` → `'have' genericRef cmpRhs` | Derivable |
| 30 | `Evaluate before commit.` | `evaluateDirective` | Derivable |
| 32 | `Rule: Consistent passing status` | `ruleDecl` | Derivable |
| 34 | `Every student in the student records whose score is at least the passing score must have an enrollment status equal to "active".` | `quantifiedCondition`; `queryExpr` argument; `conditionPhrase` (`'equal' 'to' addExpr`) | Derivable |
| 36 | `Evaluate on change.` | `evaluateDirective` | Derivable |
| 38 | `Task: Register a student` | `taskDecl` | Derivable |
| 40–42 | `The input includes:` + 2 parameters | `paramSection`, `param` | Derivable |
| 44–46 | `Effects:` + `State modification:` + entry | `effectsSection` etc. | Derivable |
| 50 | `Create a new Student named the new student with name: … and …` | `creation` (`'named' nameRef`, `field` ×4) | Derivable |
| 52–54 | `Begin a transaction` + `Add …` + end | `txStmt`, `mutation` (`'add' expr 'to' nameRef`), `endMarker` | Derivable |
| 56 | `The result is the new student.` | `resultSection` | Derivable |
| 58 | `Task: Report the class` | `taskDecl` | Derivable |
| 60–66 | `Effects:` + 3 groups and 3 entries | `effectsSection` etc. | Derivable |
| 68 | `Find all student whose enrollment status is equal to "active".` | `findStmt`, `elementPredicate` → `expr` (`cmpOp`) | Derivable |
| 69 | `Store the result as the active students.` | `binding`; S-300/S-429 query handle | Derivable |
| 71 | `The report title is "Active students".` | `varDecl` | Derivable |
| 73 | `Run the task Generate a report from Reports with the report title and scores: [the count of the active students].` | `invocation`; `argList`; `collectionLit`; `aggregateExpr` | Derivable |
| 75 | `Store the result as the report average.` | `binding` | Derivable |
| 77 | `Event: Registration completed` | `eventDecl` | Derivable |
| 79 | `Whenever the student records changes` | `changeTrigger` (`genericRef` subject, `'changes'`) | Derivable |
| 81–83 | `Effects:` + `Notifications:` + entry | `effectsSection` etc. | Derivable |
| 85 | `Send a notification to Ms Chen with "A student was registered".` | `notification` | Derivable |

---

## 10. Summary and residual issues

| Example | Lines attributed | Not Derivable | Semantically Undefined | Requires Further Evidence |
|---|---|---|---|---|
| 01_basics | 27 | 0 | 0 | 4 — Q-046 (22, 26, 28, 37) |
| 02_tasks | 22 | 0 | 0 | 0 — see Q-048 note |
| 03_control_flow | 30 | 0 | 0 | 3 — Q-046 (24, 26, 28) |
| 04_collections | 38 | 0 | 0 | 0 |
| 05_rules_events | 33 | 0 | 0 | 2 — Q-047 (86, 88) |
| 06_effects_errors_time | 33 | 0 | 0 | 1 — Q-046 (82); see Q-048 note for 74 |
| 07a_module_reports | 17 | 0 | 0 | 0 |
| 07b_module_main | 20 | 0 | 0 | 2 — Q-036 (24), Q-049 (26) |
| 08_full_program | 38 | 0 | 0 | 0 |
| **Total** | **258** | **0** | **0** | **12 line instances** |

Every attributed line derives. The 12 Requires Further Evidence instances reduce to five distinct questions:

| Question | Lines | Nature |
|---|---|---|
| Q-046 — module-level and pinned-clock effect declarations | 01:22, 26, 28, 37 · 03:24, 26, 28 · 06:82 | A rule is missing; the syntax is not in doubt |
| Q-047 — no `raise` operation word for an effect entry | 05:86 with 05:88 | A closed-registry gap |
| Q-036 — `Store` rebinding of a repeatedly executed name | 07b:24 | A pre-existing semantic gap |
| Q-049 — `Increase` on a shared container inside a parallel branch | 07b:26 | The only line a stated rule may reject (S-602) |
| Q-048 — S-297 contradicts its own examples | 02:32, 36 · 06:74 (note only, not counted) | A rule-text defect, not a syntax problem |

Collection literals in declarations (04:8, 48, 49, 56, 58; 05:20–22; 08:22) are not counted as effects: S-583
classifies declarations by the operations they perform, and initialising a variable is not one of the listed
capabilities.

**Nothing in this audit was executed.** The tables record a reading of the grammar against the files; a compiler
must still accept these programs, and four of the nine files depend on a question that is open (Q-036, Q-046,
Q-047, Q-049).

---

## 11. Changes that made this audit possible

The audit was performed after the following example repairs, which removed every line that was Not Derivable in
the earlier review extract (E.4):

| Example | Removed or rewritten | Why |
|---|---|---|
| 03 | added `The queue …` and `The backlog …`; `Skip to the next job.` → `Skip to the next student.`; added a `Skip` branch in the `For each`; `Repeat until` now drains `the backlog` | `queue` and `job` were undeclared; `Skip` must name the iteration variable (S-415) |
| 04 | second `passing scores` declaration renamed `the lazy passing scores` | two declarations of one name are `DuplicateDeclaration` (S-195) |
| 05 | unnamed rule replaced by `Rule: Passing threshold`; `Return an error …` replaced by a notification; `the teacher` replaced by a declared `Ms Chen`; `Effects:` blocks added to both tasks and both events; the nested `Raise` replaced by two independent events plus an audit-request task | S-478 has no production; `Return an error` has no production and no error construction (U-04); the recipient was undeclared; a handler effect must be declared (S-486) |
| 06 | `Uses: Files` added; `a report owner` parameter added; `A Student` type added; `Effects:` added to the event | the module reference and the names were undeclared; the handler's callee needs a declared effect set (S-587) |
| 07a | `Uses: Files` added | `from Files` needs the import |
| 07b | `Store the result of the task as …` → `Store the result as …` | `the result of the task` is not an attempt expression (R-25); S-300's form is `Store the result as` |
| 08 | unnamed rule replaced; identity key now states `Text`; `are` declarations; `must have a …`; `unique` rule removed; `Try`/`Return an error` removed and the error left to propagate; `named the new student`; `Add … to the student records`; change trigger on `the student records`; declared `Ms Chen`; `Effects:` on the event | each line either had no production or depended on a rule that does not exist; identity-key uniqueness is an invariant (S-251), so the rule was redundant |

