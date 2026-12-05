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

**Result.** 9 examples, 533 physical lines of which 313 are statements, members, or directive entries. **9 of 9
files are Derivable.** No line is Not Derivable, none is Semantically Undefined, and none is Requires Further
Evidence: every question that once bound an example is now either answered by an existing rule or no longer used.

---

## 1. `01_basics.natura` — 45 lines

| Line(s) | Content | Production | Status |
|---|---|---|---|
| 5–9 | `A Student is a person with:` + 4 member lines | `typeDecl`, `propertyMember` ×4 (`constraint` at 8, `(',', 'in', unitWord)` at 7) | Derivable |
| 11–13 | `A Class is a group with:` + `a teacher, which is Text` + `some students, which are many Student` | `typeDecl`, `propertyMember`, `relationshipMember` (`cardWord` = `many`) | Derivable |
| 15–16 | `A Graduate is a Student with:` + member | `typeDecl` (S-200 inheritance), `propertyMember` | Derivable |
| 18–19 | `Tom is a Student.` / `Ada is a Student.` | `entityDecl` | Derivable |
| 20–21 | `Tom's age is 18 years.` / `Tom's score is 95.` | `fact`; `quantityLit` = `intLit` + `unitWord` | Derivable |
| 23–24 | `Ada's age is 20 years.` / `Ada's score is 58.` | `fact` | Derivable |
| 26 | `The passing score is a constant 60.` | `constantDecl` | Derivable |
| 28 | `The failing score is the passing score minus 1.` | `varDecl` (`is expr`), `addExpr` (`minus`) | Derivable |
| 31 | `Task: Record the changes` | `taskDecl` | Derivable |
| 33–35 | `Effects:` + `State modification:` + entry | `effectsSection`, `effectGroup`, `effectEntry` (`effectPhrase` is the scope phrase, S-585) | Derivable |
| 37–38 | `Set Tom's enrollment status to "active".` / `Ada's enrollment status becomes "probation".` | `transition` ×2 | Derivable — the task declares `State modification` (S-583) |
| 40 | `Tom's score becomes 97.` | `transition` | Derivable — same declaration |
| 44–45 | `Tom's score is 97.` / `Tom's score becomes 97.` | `fact`, `transition` | Derivable |

**Note 1 (Q-046, repaired).** The transitions were at module level, where no declaration exists to carry an
`Effects:` block. They now sit in `Task: Record the changes`, which declares `State modification` (R-35). The
module-level question itself stays open as Q-046, and no example depends on it any more.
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

## 3. `03_control_flow.natura` — 55 lines

| Line(s) | Content | Production | Status |
|---|---|---|---|
| 5 | `The retry count is an Integer, initially 0.` | `varDecl` (typed, `initially`) | Derivable |
| 7–8 | `The queue …` / `The backlog …` | `varDecl` (typed, `initially`), `collectionLit` | Derivable |
| 10 | `Task: Grade the students` | `taskDecl` | Derivable |
| 12–14 | `The input includes:` + 2 parameters | `paramSection` → `descBlock(param)`; `paramMods` default | Derivable |
| 16–18 | `Effects:` + `State modification:` + entry | `effectsSection`, `effectGroup`, `effectEntry` (`write`, scope `the program state`) | Derivable |
| 20 | `For each student at position rank in students` | `iterationStmt` (position clause) | Derivable |
| 21–25 | `If rank is greater than 100` … `The condition ends.` | `ifStmt`, `stopStmt`, `skipStmt`, `endMarker` | Derivable |
| 27–33 | score branch chain with three `Set` statements | `ifStmt` chain, `transition` ×3 | Derivable — the task declares `State modification` (S-583) |
| 34 | `The iteration ends.` | `endMarker` | Derivable |
| 36–41 | `Match … against:` + `when 60` + `Store` + `otherwise` + `Store` + end | `matchExpr`, `caseClause`, `pattern` = `literal`, `binding` | Derivable |
| 44–46 | `Repeat 3 times` + `Increase the retry count by 1.` + end | `iterationStmt` (fixed), `transition` (`increase … by`) | Derivable |
| 49–51 | `While the count of the queue is greater than 0` + body + end | `iterationStmt` (`conditionExpr`), `mutation` (`'remove' expr 'from' nameRef`) | Derivable |
| 53–55 | `Repeat until the count of the backlog is equal to 0` + body + end | `iterationStmt`, `mutation` | Derivable |

**Note 2 (Q-046, repaired).** The task performs state modification and now declares it (R-35). Before the
repair it declared no `Effects:` block, so S-583 made its transitions unattributed.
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

## 5. `05_rules_events.natura` — 81 lines

| Line(s) | Content | Production | Status |
|---|---|---|---|
| 6 | `A Score is an Integer between 0 and 100.` | `aliasDecl` | Derivable |
| 8–10, 12–13 | two `typeDecl` blocks | `typeDecl`, `propertyMember` | Derivable |
| 15–16 | `Tom is a Student.` / `Tom's score is 95.` | `entityDecl`, `fact` | Derivable |
| 18 | `Ms Chen is a Teacher.` | `entityDecl` | Derivable |
| 20–22 | three `are` declarations | `varDecl` (`'are'` alternative, S-220) | Derivable |
| 25, 32, 39 | three `Rule:` headers | `ruleDecl` | Derivable |
| 27 | `Every score in the scores must be between 0 and 100.` | `quantifiedCondition`, `cmpRhs` | Derivable |
| 34 | `Every student in the enrolled students must exist in the registered students.` | `quantifiedCondition`, `conditionPhrase` (`'exist' 'in' postfix`) | Derivable |
| 41 | `Every Student must have a score at least 60.` | `quantifiedCondition` (type form), `conditionPhrase` (`'have' genericRef cmpRhs`) | Derivable |
| 29, 36 | `Evaluate before commit.` / `Evaluate on change.` | `evaluateDirective` | Derivable |
| 44 | `Task: Inspect the rules` | `taskDecl` | Derivable |
| 46–48 | `Effects:` + `Notifications:` + `Send a notification to Ms Chen.` | `effectsSection` etc. (`send`, scope `Ms Chen`) | Derivable |
| 50–51 | `Check the rule Valid scores.` / `Store the result as …` | `checkRuleStmt`, `binding` (S-300, S-429) | Derivable |
| 53–55 | `If the score rule status is the same as violated` + body + end | `ifStmt`, `cmpOp` (`is the same as`), `ruleStatusLit`, `notification` | Derivable |
| 57 | `The result is the score rule status.` | `resultSection` | Derivable |
| 60–68 | change-triggered event, its `Effects:` block and body | `eventDecl`, `changeTrigger` (`genericRef`), `payloadClause`, `effectsSection`, `notification` | Derivable |
| 73–81 | occurrence-triggered event, its `Effects:` block and body | `eventDecl`, `occurrenceTrigger`, `payloadClause`, `effectsSection`, `notification` | Derivable |

**Note 3 (Q-047, repaired).** The example used to contain `Raise Audit requested with …` in a task whose
`Effects:` block declared `send`. S-482 makes raising a `Notifications` effect, but S-585 has no operation word
for it, so no entry could state it truthfully. The task was removed (R-35); the occurrence event stays declared
and is simply never raised here. Q-047 stays open as a language gap.
## 6. `06_effects_errors_time.natura` — 88 lines

| Line(s) | Content | Production | Status |
|---|---|---|---|
| 6 | `Uses: Files` | `usesDecl` | Derivable |
| 8–10 | `A Student is a person with:` + 2 members | `typeDecl`, `propertyMember` | Derivable |
| 12–17 | task header and three parameters | `taskDecl`, `paramSection`, `param` | Derivable |
| 19–26 | `Effects:` + three groups and four entries | `effectsSection`, `effectGroup` ×3, `effectEntry` ×4 | Derivable |
| 28–29 | `Try to run …` / `Retry 2 times, waiting 2 seconds.` | `tryStmt` → `actionStmt` → `invocation`; `retryClause` | Derivable |
| 31–36 | attempt conditional with both branches | `ifStmt` (attempt alternative), `binding` with `attemptExpr`, `notification`, `endMarker` | Derivable |
| 38–39 | create-file invocation and its binding | `invocation` (`from` module), `binding` | Derivable |
| 41, 43 | write-file and close-file invocations | `invocation` | Derivable |
| 45 | `The attempt ends.` | `endMarker` (`attempt`) | Derivable |
| 47–55 | transfer task, parameters, effects | `taskDecl`, `paramSection`, `effectsSection` (`write`, scope `the program state`) | Derivable |
| 57–59 | transaction block | `txStmt`, `transition`, `endMarker` | Derivable |
| 62–64 | `Event: Morning report` / schedule trigger | `eventDecl`, `scheduleTrigger` → `recurrence` | Derivable |
| 66–72 | the event's `Effects:` block | `effectsSection` etc. | Derivable |
| 74 | `Run the task Generate a report with … and report owner: …` | `invocation`, `argList` | Derivable |
| 76 | `The test clock is a logical clock.` | `varDecl` (`compoundType` = `logical clock`) | Derivable |
| 78–82 | simulate task, clock directive, advance | `taskDecl`, `clockDirective`, `advanceStmt` | Derivable — S-511 states an advance needs no effect entry (R-34) |
| 84–88 | average task, parameter, result | `taskDecl`, `paramSection`, `resultSection`, `aggregateExpr` | Derivable |

**Note 4 (Q-046, repaired).** `Advance the test clock by 24 hours.` sits in a task with no `Effects:` block,
which was the open question: S-585 has no operation word for advancing, so no entry could declare it. S-511 now
states that advancing a declared clock is not a capability (R-34), so the line is fully attributed.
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

## 8. `07b_module_main.natura` — 41 lines

| Line(s) | Content | Production | Status |
|---|---|---|---|
| 5 | `Module: Main` | `module` | Derivable |
| 7 | `Uses: Reports, Files, Testing` | `usesDecl` | Derivable |
| 9 | `The total reports is a shared Integer, initially 0.` | `varDecl` (typed, `compoundType` = `shared`) | Derivable |
| 11 | `The results channel is a channel carrying Decimals.` | `varDecl` (typed, `compoundType` = `channel carrying`) | Derivable |
| 13–21 | task header, input, `Effects:` with `File access` and `State modification` | `taskDecl`, `paramSection`, `effectsSection`, `effectEntry` (`create`, `write`) | Derivable |
| 23–29 | `In parallel` → `For each` → invocation → `Increase` → two end markers | `parallelStmt`, `iterationStmt`, `invocation`, `transition` (`increase … by`), `endMarker` ×2 | Derivable — S-602 permits a branch write through a declared `Shared` container, S-603 names this exact form, and the task declares `State modification` (R-33) |
| 31 | `The result is the count of the input.` | `resultSection`, `aggregateExpr` | Derivable |
| 33–34 | invocation and binding | `invocation`, `binding` | Derivable |
| 36–39 | test declaration, invocation, binding | `testDecl`, `invocation`, `binding` | Derivable |
| 41 | `Expect the report count is equal to 3, otherwise "…".` | `expectClause` | Derivable |

**Note 5 (Q-036, repaired).** The loop used to contain `Store the result as the report average.`, which would
bind the same name on every iteration — a case no rule decides. The binding was removed (R-35), so the example
does not depend on rebinding; Q-036 stays open.

**Note 6 (Q-049, withdrawn).** The earlier audit called the `Increase` undefined. That was wrong: S-602 permits
a branch write through a declared `Shared` container, and S-603 names `Increase the counter by 1.` on a `Shared`
value as one linearizable operation. No rule was changed and no permission widened (R-33). The task now also
declares `State modification`, because it does modify program state.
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
| 44–46 | `Effects:` + `State modification:` + `Write to the program state.` | `effectsSection`, `effectGroup`, `effectEntry` (`write`, scope `the program state`) | Derivable |
| 50 | `Create a new Student named the new student with name: … and …` | `creation` (`'named' nameRef`, `field` ×4) | Derivable |
| 52–54 | `Begin a transaction` + `Add …` + end | `txStmt`, `mutation` (`'add' expr 'to' nameRef`), `endMarker` | Derivable |
| 56 | `The result is the new student.` | `resultSection` | Derivable |
| 58 | `Task: Report the class` | `taskDecl` | Derivable |
| 60–66 | `Effects:` + 3 groups and 3 entries | `effectsSection` etc. (`send`, `read`, `write`) | Derivable |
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

**Metric.** An *attributable line* is a non-blank, non-comment physical line of the example. Sections 1–9 group
several attributable lines under one production row where they form one construct.

| Example | Attributable lines | Derivable | Not Derivable | Semantically Undefined | Requires Further Evidence |
|---|---|---|---|---|---|
| `01_basics.natura` | 27 | 27 | 0 | 0 | 0 |
| `02_tasks.natura` | 19 | 19 | 0 | 0 | 0 |
| `03_control_flow.natura` | 39 | 39 | 0 | 0 | 0 |
| `04_collections.natura` | 32 | 32 | 0 | 0 | 0 |
| `05_rules_events.natura` | 42 | 42 | 0 | 0 | 0 |
| `06_effects_errors_time.natura` | 57 | 57 | 0 | 0 | 0 |
| `07a_module_reports.natura` | 23 | 23 | 0 | 0 | 0 |
| `07b_module_main.natura` | 24 | 24 | 0 | 0 | 0 |
| `08_full_program.natura` | 50 | 50 | 0 | 0 | 0 |
| **Total** | **313** | **313** | **0** | **0** | **0** |

Every attributable line of every tracked example derives from a production, and every name in it resolves to a
declaration, a declared member, a parameter, or a payload name. No line is left depending on a question that the
specification does not answer.

**Questions that no longer bind any example.**

| Question | Was | Now |
|---|---|---|
| Q-036 — `Store` rebinding | 07b bound a name inside the iteration | the binding was removed (R-35); the question stays open |
| Q-046 — module-level and pinned-clock effects | 10 lines across 01, 03, 06 | 01 and 03 attribute the effect to a task; S-511 states that an advance needs no entry (R-34) |
| Q-047 — no operation word for `Raise` | 05 declared `send` for a raise | the raise was removed (R-35); the question stays open |
| Q-048 — S-297 contradicted its examples | 02 and 06 relied on the reading | S-297 corrected (R-32); closed |
| Q-049 — `Shared` write in a parallel branch | 07b:25 called undefined | S-602 and S-603 already permitted it; the audit entry was wrong (R-33); closed |
| `Modify the program state.` | 4 examples and the reference used a word no production accepts | replaced by `Write to the program state.` and stated in S-585 (R-36) |

**Nothing in this audit was executed.** The tables record a reading of the grammar against the files. A compiler
must still accept these programs; this audit cannot substitute for that.

---

## 11. Repairs that made this audit possible

| Example | Removed or rewritten | Why |
|---|---|---|
| 01 | transitions moved into `Task: Record the changes`, which declares `State modification` | a top-level transition has no declaration to carry an effect block (Q-046) |
| 01, 03, 06, 08 | `Modify the program state.` → `Write to the program state.` | `Modify` is not an operation word (S-585, R-36) |
| 03 | added `The queue …` and `The backlog …`; `Skip to the next job.` → `Skip to the next student.`; added a `Skip` branch; `Repeat until` drains `the backlog`; added `Effects:` | undeclared names; `Skip` must name the iteration variable (S-415); the task changed state without declaring it (S-583) |
| 04 | second `passing scores` declaration renamed `the lazy passing scores` | two declarations of one name are `DuplicateDeclaration` (S-195) |
| 05 | unnamed rule → `Rule: Passing threshold`; `Return an error …` → a notification; `the teacher` → declared `Ms Chen`; `Effects:` blocks added; the `Raise` task removed | S-478 has no production; `Return an error` has no production and no error construction (U-04); the recipient was undeclared; a handler effect must be declared (S-486); raising has no operation word (Q-047) |
| 06 | `Uses: Files`; `a report owner` parameter; `A Student` type; event `Effects:` | the module reference and names were undeclared; a handler's callee needs a declared effect set (S-587) |
| 07a | `Uses: Files` | `from Files` needs the import |
| 07b | `Store the result of the task as …` → `Store the result as …`; the in-loop `Store` removed; result computed from the input | `the result of the task` is not an attempt expression (R-25); the loop binding depended on Q-036 |
| 08 | unnamed rule replaced; identity key states `Text`; `are` declarations; `must have a …`; the `unique` rule removed; `Try`/`Return an error` removed and the error left to propagate; `named the new student`; `Add … to the student records`; change trigger on `the student records`; declared `Ms Chen`; event `Effects:` | each line either had no production or depended on a rule that does not exist; identity-key uniqueness is an invariant (S-251), so the rule was redundant |
