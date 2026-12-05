# Natura 0.5.1 — Grammar Closure Report

**Task:** Step 1 of the 0.5.1 revision — *Grammar Closure*.
**Object of the change:** `spec/grammar/Natura_Formal_Grammar.md`.
**Normative basis:** `spec/Natura_Language_Specification_0.5.md` (S-01 … S-691) and
`spec/reference/Canonical_Syntax_Reference.md`.
**Status:** structural closure achieved; a closed list of specification-level questions remains
open and is enumerated in §7. No semantic rule was changed.
**Round 2 (Acceptance Fix):** the six findings of the independent review are resolved in §11 —
five issues closed, one (`Use` binding) carried as adjudication item A-1, and the effect phrase
diagnosed without being refactored.

**What "closure" means here, and what it does not mean.** Closure is a property of the
reference graph: every nonterminal a production mentions is defined, every production is
reachable from `program`, `program` reaches `EOF`, no name is defined twice, and the eight
statement categories of S-174 each have a production. It does **not** mean that a parser was
built or that every illustrative sentence in the specification is derivable. No parser was
written in this stage, and none of the results below are parser results.

---

## 1. Original defects

The defects below were found by comparing the 0.5 grammar against the specification. Each is
stated as a defect, not as a preference.

### 1.1 Referenced but undefined nonterminals

| # | Symbol | Referenced from | Consequence |
|---|---|---|---|
| P-01 | `statement` | `taskDecl`, `eventDecl`, every control production | No task or control body could derive any statement. |
| P-02 | `topStatement` | `topDecl` | The program entry chain stopped at an undefined symbol. |
| P-03 | `directive` | `taskMember`, `ruleDecl` | Caching, evaluation mode, export and clock pinning had no production. |
| P-04 | `actionClause` | `tryStmt` | `Try to …` could not derive. |
| P-05 | `patternTimePhrase` | `trigger` | An event trigger had an undefined alternative. |
| P-06 | `recurrence` | `trigger` | `Every …` scheduling had no production. |
| P-07 | `aggregate` | `aggregateCondition` | Aggregate rule conditions could not derive. |
| P-08 | `comparison` | all three rule conditions | Rule conditions could not derive at all. |
| P-09 | `T` | `creation` | Entity creation could not derive. |

Two further undefined references of the same class were found during this pass:

| # | Symbol | Referenced from | Consequence |
|---|---|---|---|
| P-10 | `matchExpr` | `primary` | `Match …` in value position (S-398) was unreachable. |
| P-11 | `hex` | `escape` | `\u{…}` (S-165) was undefined at the lexical level. |

### 1.2 Structural defects in the entry chain

| # | Defect |
|---|---|
| P-12 | `descBlock(⟨item⟩)` was used as if it were a nonterminal but was only described in prose. |
| P-13 | `program = module? topDecl* EOF` reached only declarations; top-level statements (S-139, example 07b) had no path, and `Uses:`, `Exports:` and `Export …` had no production at all (S-627, S-628). |
| P-14 | `topDecl` had no way to parse an end marker at a position where no structure is open, so a stray `The task ends.` would have been `UnclassifiableStatement` instead of `MisplacedEndMarker` (S-192). |

### 1.3 Defects in the statement layer

| # | Defect |
|---|---|
| P-15 | The statement table listed `delete`, `validate`, `convert … into`, query heads, effect actions (`send`/`open`/`close`), and the collection and clock actions with **no production** for them. |
| P-16 | The table's `closure` row made end markers a **ninth category**, contradicting the closed registry of S-174. |
| P-17 | `fact` was `target 'is' expr`, which overlaps `varDecl` (`The … is …`); S-174 and S-239 make the fact head possessive. |
| P-18 | `target` could not derive `the student's enrollment status`, which the canonical reference (§11) and example 03 use with `Set`. |
| P-19 | `tryStmt` required an undefined `actionClause`; S-309's illustrative wording is a bare verb phrase. |
| P-20 | `endMarker` was missing the optional sentence terminator, and `endMarker` was reachable as an ordinary statement, making `The condition ends.` ambiguous between closing an `if` and being a nested statement. |

### 1.4 Defects in declarations

| # | Defect |
|---|---|
| P-21 | `entityDecl` could not derive the canonical `Tom is a Student.` : the article before the type was missing. |
| P-22 | `typeExpr` could not derive the canonical typed variable `The age is an Integer, initially 18.` or `The name is a Text.` (S-189): no article before a simple type. |
| P-23 | `paramMods` could not derive S-283's `which may be omitted and may be empty`. |
| P-24 | `paramSection` and `descBlock(param)` both supplied a `NEWLINE`, so a parameter line could not end exactly once. |
| P-25 | `effectCategory` attached its `NEWLINE` only to the last alternative, so every other category was followed immediately by `:`. |
| P-26 | `taskDecl` required all sections before all statements and `ruleDecl` forced a trailing directive, contradicting the order freedom of S-228 and S-278. Declaration bodies also had no optional end marker (S-191). |
| P-27 | `trigger` had five alternatives: one undefined, two outside S-480's closed set of three kinds, and no `zoneName` token for S-504's IANA identifiers. |
| P-28 | Test declarations and `Expect …` (S-649) had no production. |

### 1.5 Defects in expressions

| # | Defect |
|---|---|
| P-29 | `cmpOp` contained `'is' 'in' addExpr` and `'is' 'between' addExpr 'and' addExpr`, so `cmpExpr = addExpr (cmpOp addExpr)?` demanded a second right operand: the canonical forms of S-341 and S-440 were **underivable**. |
| P-30 | `cmpRhs` had no plain-value alternative, so `the X whose score is 5` (S-336) was underivable. |
| P-31 | `If the attempt fails`, `If the attempt fails with an E`, and `If the attempt was cancelled` (S-309, S-565, S-569) were underivable. |
| P-32 | `the result of the task`, `the current instant`, zoned calendar conversion (S-503) and module-qualified references (S-629) had no value production. |
| P-33 | Set operations (`the union of`, `the elements common to`, `the elements of … that are not in`, S-352), ranges (S-367), infinite collections (S-377) and lazy collections (S-371) had no value production. |

### 1.6 Consequential defect

| # | Defect |
|---|---|
| P-34 | Because every statement body was unreachable, the eight-category classification of S-174 existed only in a table. It is now expressed by the grammar itself (§5). |

---

## 2. Disposition of every previously undefined nonterminal

| Symbol | Decision | Production supplied | Rule |
|---|---|---|---|
| `statement` | **Kept, defined.** It is the single classification point required by S-174. | `statement = declaration \| topStatement` | S-174, S-175, S-190 |
| `topStatement` | **Kept, defined.** It names the seven non-declaration categories at top level. | `topStatement = transition \| binding \| fact \| queryStmt \| actionStmt \| directive \| controlStmt` | S-174 |
| `directive` | **Kept, defined as a closed set.** S-225 is a closed registry. | five alternatives (`exportDirective`, `cacheDirective`, `evaluateDirective`, `clockDirective`, `cacheExpiryDirective`) | S-225, S-313, S-315, S-466, S-512, S-627 |
| `actionClause` | **Removed.** The name was a stand-in for "the action attempted". `tryStmt` now uses the real Action production. | `tryStmt = 'try' 'to' actionStmt statement* endMarker` | S-309 |
| `patternTimePhrase` | **Removed.** It has no basis in S-480 and duplicated the schedule trigger; the schedule trigger now uses `recurrence`. | `scheduleTrigger = 'every' recurrence \| 'at' expr` | S-480, S-514 |
| `recurrence` | **Kept, defined.** Scheduling is a listed construct (S-514, S-516). | `recurrence`, `recurrencePeriod` | S-514, S-516 |
| `aggregate` | **Kept, defined as a closed set.** S-356 is a closed registry. | `aggregate = 'count' \| 'total' \| 'average' \| 'minimum' \| 'maximum'` | S-356 |
| `comparison` | **Kept, defined.** S-459 names it but does not spell it out; the production follows the S-459 examples and S-440's operator set. | `comparison`, `conditionPhrase` | S-459, S-440 |
| `T` | **Renamed.** A creation names a declared type, which is a `⟨NAME⟩` (S-245). | `creation = 'create' 'a' 'new' ⟨NAME⟩ …` | S-245 |
| `matchExpr` (newly found) | **Kept, defined once.** One surface, used as statement or value. | `matchExpr` | S-395, S-398 |
| `hex` (newly found) | **Defined.** | `hex = '0'..'9' \| 'a'..'f' \| 'A'..'F'` | S-165 |

No undefined reference remains. The static check in §9 reports zero.

---

## 3. Productions added and modified

### 3.1 Entry and top level

```
program        = module? topDecl* EOF
topDecl        = statement | endMarker | docComment
statement      = declaration | topStatement
declaration    = typeDecl | entityDecl | aliasDecl | taskDecl | ruleDecl | eventDecl
               | testDecl | constantDecl | varDecl | usesDecl | exportsDecl
topStatement   = transition | binding | fact | queryStmt | actionStmt | directive | controlStmt
usesDecl       = 'uses' ':' ⟨NAME⟩ ( ',' ⟨NAME⟩ )* '.'? NEWLINE
exportsDecl    = 'exports' ':' descBlock(exportItem)
exportItem     = exportTarget NEWLINE
exportTarget   = ('the' ('task'|'rule'|'event'|'type'|'module'|'constant'|'variable'))? ⟨NAME⟩ ('from' ⟨NAME⟩)?
```

`program` now reaches `EOF` through one chain: `program → topDecl → statement → declaration |
topStatement → … → terminal`. `usesDecl` and `exportsDecl` close S-628 and S-627; the
`Export ⟨name⟩.` form is the Directive statement of S-225/S-627, which is why it appears once,
not twice.

### 3.2 Types

`simpleType` and the collection forms are now article-free; `typeExpr` carries the article once.
This closes P-21 and P-22 without changing any type's meaning and without touching precedence.

```
typeExpr       = simpleType
               | compoundType
               | ( 'a' | 'an' ) ( simpleType | compoundType )
               | 'an' 'optional' typeExpr
               | 'optional' typeExpr
               | typeExpr 'or' typeExpr
               | 'either' typeExpr 'or' typeExpr
               | '(' typeExpr ')'
simpleType     = 'Integer' | … | 'Unvalidated' 'Text' | ⟨NAME⟩
compoundType   = collectionType | 'secret' 'text' | 'stream' 'of' typeExpr
               | 'shared' typeExpr | 'channel' 'carrying' typeExpr | 'logical' 'clock'
collectionType = ('collection'|'List'|'Set'|'lazy collection'|'infinite collection')
                 'of' elementType cardinalityClause? elementConstraint?
elementType    = 'optional' typeExpr | typeExpr
```

`compoundType` gains `a channel carrying T` (S-605) and `a logical clock` (S-510, S-511), which
the canonical reference and example 06/07b use. `List` and `either … or` remain present: they
are tier-2 forms whose removal is a separate tier-alignment change (§7, U-11).

### 3.3 Declarations

| Area | Change | Basis |
|---|---|---|
| Description blocks | Formalised as a template `descBlock(⟨item⟩) = ⟨item⟩+`, with S-145's extent rule and an explicit statement that it creates no scope. | S-145, S-148, S-540 |
| Type, alias, entity | Article alternation; `entityDecl` now requires the article before the type; `endMarker?` on `typeDecl`. | S-196, S-197, S-202, S-526, S-191 |
| Members | `cardWord` gains `at most ⟨n⟩` (S-209's explicit maximum); articles read `a`/`an`. | S-197, S-209 |
| Task | Body is `( paramSection \| resultSection \| effectsSection \| statement )* endMarker?`, so S-278's order freedom is expressible. `taskMember` is removed. | S-214, S-278, S-191 |
| Parameter | `an age in years` (S-283) is derivable; `paramMods` derives `which may be omitted and may be empty`; each `param` line ends exactly once. | S-283, S-284 |
| Effect block | `effectCategory` is article-free and `:` follows it; the closed operation set is unchanged. | S-583, S-584, S-585 |
| Test | `testDecl` and `expectStmt` added. | S-649 |
| Rule | Body is `( condition \| ruleRef \| statement )* endMarker?`; conditions use `postfix`, `comparison`, `conditionPhrase`, `aggregate`. | S-215, S-458, S-459, S-463 |
| Event | Body is `trigger ( effectsSection \| statement )* endMarker?`; trigger has exactly S-480's three kinds; `recurrence` and `payloadClause` complete the schedule and payload forms. | S-216, S-479, S-480, S-484, S-514 |

### 3.4 Statements

The eight categories are now the only categories (P-16), and each table row resolves to a
production:

```
declaration  : typeDecl entityDecl aliasDecl taskDecl ruleDecl eventDecl testDecl
               constantDecl varDecl usesDecl exportsDecl
transition   : transition
binding      : binding
fact         : fact
queryStmt    : findStmt whichStmt howManyStmt whatIsStmt isStmt checkRuleStmt checkWhetherStmt
actionStmt   : invocation creation mutation deletion effectAction validation
               collectionAction clockAction taskControl retryStmt
directive    : exportDirective cacheDirective evaluateDirective clockDirective
               cacheExpiryDirective
controlStmt  : ifStmt matchExpr iterationStmt tryStmt returnStmt stopStmt skipStmt
               txStmt parallelStmt
```

Other statement-layer repairs:

* `transition` no longer writes its own leading `the`; `target` carries it exactly once, so
  `The age becomes 19` and `Tom's score becomes 95` each have one derivation.
* `fact` is possessive-only, which is what separates it from `varDecl` (S-239, S-240).
* `endMarker` is a closer, not a statement: `statement` excludes it, so an end marker inside a
  block closes the innermost structure (S-192, S-392). A stray marker at top level is still
  parsed, for `MisplacedEndMarker`.
* `matchStmt` is removed in favour of `matchExpr`, so the `Match …` surface has exactly one
  production (S-395, S-398).
* `tryStmt` uses `actionStmt`; `actionClause` is gone.
* New actions: `delete`, `validate`, `raise`/`send`/`receive`/`open`/`close`, `apply`, `sort`,
  `combine`, `flatten`, `group`, `partition`, `materialize`, `advance`, `start a timer`,
  `wait for`, `cancel the task`, `retry`.
* `invocation` accepts the module qualifier `from ⟨Module⟩` (S-629) and keeps positional and
  named arguments (S-296 … S-298).
* `creation` accepts S-245's `named … with …` and S-343's collection-producing form.

### 3.5 Expressions

```
cmpExpr     = addExpr ( cmpOp addExpr )?
            | addExpr 'is' 'in' addExpr
            | addExpr 'is' 'not' 'in' addExpr
            | addExpr 'is' 'between' addExpr 'and' addExpr
cmpOp       = … (no longer contains a right operand)
cmpRhs      = … | addExpr
primary     = … | collectionExpr | attemptExpr | timeExpr | qualifiedRef
conditionExpr = attemptTest | expr
```

* The `is in` / `is between … and …` forms move from `cmpOp` to `cmpExpr`, which is what makes
  them derivable (P-29). They remain at precedence level 6 and non-associative (S-448, S-450).
* `cmpRhs` accepts a plain value, closing `the X whose score is 5` (P-30); the
  `present`/`missing`/`nothing` collision is resolved by a stated rule (expression note 7).
* `conditionExpr` and `attemptTest` close the attempt tests (P-31) without widening `expr`: an
  attempt test is not a value.
* `attemptExpr`, `timeExpr`, `qualifiedRef`, `collectionExpr` close P-32 and P-33:
  `the result of the task`, `the current instant`, zoned date/time conversion, qualified
  references, set operations, ranges, infinite and lazy collections.

### 3.6 Parser section

Two additions in §7, both required by S-673's "stated rule" mechanism:

1. A disambiguation table that names the thirteen collisions that natural language forces and the
   single rule that decides each.
2. A paragraph recording that tier-2 forms are still present in the canonical grammar and that
   their removal, together with the specification gaps of §7, is not part of this stage.

---

## 4. Production tracking table

`Verified` means the production's references were checked (automated graph check plus manual
inspection of every alternative). `Pending` means the production is structurally closed but its
surface or its category assignment awaits a specification decision listed in §7.

Status in this table is the Round-1 status. Three `Pending` rows (`expectStmt`, `openStmt`,
`retryStmt`) were resolved in Round 2: see §11.1 and the Round-2 rows at the end of the table.

| Grammar Production | Related Rule | Change Type | Status |
|---|---|---|---|
| `program` | S-138, S-139 | Modified (chain closed) | Verified |
| `module` | S-217, S-624 | Unchanged | Verified |
| `topDecl` | S-139, S-191, S-192 | Modified | Verified |
| `statement` | S-174, S-175 | Added (was undefined) | Verified |
| `declaration` | S-174, S-189 | Added | Verified |
| `topStatement` | S-174 | Added (was undefined) | Verified |
| `docComment` | S-169 | Unchanged | Verified |
| `hex` | S-165 | Added (was undefined) | Verified |
| `zoneName` | S-504 | Added | Verified |
| `typeExpr` | S-189, S-329, S-523, S-524 | Modified | Verified |
| `simpleType` | S-521, S-536 | Modified | Verified |
| `compoundType` | S-270, S-510, S-594, S-605, S-621 | Added | Verified |
| `collectionType` | S-329 | Modified | Verified |
| `elementType` | S-329, S-523 | Added | Verified |
| `descBlock` | S-145, S-540 | Modified (template formalised) | Verified |
| `usesDecl` | S-628 | Added | Verified |
| `exportsDecl` | S-627 | Added | Verified |
| `exportItem` | S-627 | Added | Verified |
| `exportTarget` | S-627, S-629 | Added | Verified |
| `typeDecl` | S-191, S-196 | Modified | Verified |
| `propertyMember` | S-197 | Modified | Verified |
| `relationshipMember` | S-197, S-209 | Modified | Verified |
| `cardWord` | S-209 | Modified | Verified |
| `keyMember` | S-197 | Modified | Verified (six-member completeness deferred, §7 U-13) |
| `aliasDecl` | S-526 | Modified | Verified |
| `entityDecl` | S-202, S-205 | Modified | Verified |
| `taskDecl` | S-191, S-214, S-278 | Modified | Verified |
| `taskBodyItem` | S-278 | Added (replaces `taskMember`) | Verified |
| `paramSection` | S-279 | Modified | Verified |
| `param` | S-283 | Modified | Verified |
| `paramMods` | S-283, S-284 | Modified | Verified |
| `resultSection` | S-280 | Modified | Verified |
| `effectsSection` | S-583 | Unchanged | Verified |
| `effectCategory` | S-584 | Modified | Verified |
| `effectOp` | S-585 | Unchanged (closed set preserved) | Verified |
| `testDecl` | S-649 | Added | Verified |
| `expectStmt` | S-649 | Added | Pending (category, U-02) |
| `ruleDecl` | S-191, S-215, S-458 | Modified | Verified |
| `quantifiedCondition` | S-459 | Modified | Verified |
| `aggregateCondition` | S-459 | Modified | Verified |
| `relationalCondition` | S-459 | Modified | Verified |
| `comparison` | S-440, S-459 | Added (was undefined) | Verified |
| `conditionPhrase` | S-428, S-459 | Added | Verified |
| `aggregate` | S-356 | Added (was undefined) | Verified |
| `ruleRef` | S-463 | Unchanged | Verified |
| `eventDecl` | S-191, S-216, S-479 | Modified | Verified |
| `trigger` | S-480 | Modified (exactly three kinds) | Verified |
| `occurrenceTrigger` | S-480, S-482 | Added | Verified |
| `changeTrigger` | S-480, S-481, S-498 | Added | Verified |
| `scheduleTrigger` | S-480, S-514 | Added | Verified |
| `recurrence` | S-514, S-516 | Added (was undefined) | Verified |
| `recurrencePeriod` | S-514 | Added | Verified |
| `payloadClause` | S-484 | Modified | Verified |
| `constantDecl` | S-219 | Unchanged | Verified |
| `varDecl` | S-220, S-221 | Modified (article-carrying `typeExpr`, one line each) | Verified |
| `transition` | S-259, S-262 | Modified | Verified |
| `target` | S-207, S-259 | Modified | Verified |
| `binding` | S-300, S-303, S-339 | Modified | Verified |
| `fact` | S-239, S-240 | Modified (possessive only) | Verified |
| `queryStmt` | S-428 | Added | Verified |
| `findStmt` | S-336, S-428 | Added | Verified |
| `whichStmt` | S-428, S-432 | Added | Verified |
| `howManyStmt` | S-428 | Added | Verified |
| `whatIsStmt` | S-428 | Added | Verified |
| `isStmt` | S-428 | Added | Verified |
| `checkRuleStmt` | S-467 | Added | Verified |
| `checkWhetherStmt` | S-336 | Added | Verified |
| `controlStmt` | S-174 | Added | Verified |
| `ifStmt` | S-386, S-388 | Modified | Verified |
| `matchExpr` | S-395, S-398 | Modified (was undefined; replaces `matchStmt`) | Verified |
| `caseClause` | S-395 | Modified | Verified |
| `pattern` | S-396 | Modified | Verified |
| `iterationStmt` | S-409, S-412, S-413, S-416, S-420 | Modified | Verified |
| `tryStmt` | S-309, S-310 | Modified (uses `actionStmt`) | Verified |
| `returnStmt` | S-402 | Unchanged | Verified |
| `stopStmt` | S-403 | Unchanged | Verified |
| `skipStmt` | S-415 | Unchanged | Verified |
| `txStmt` | S-572, S-573 | Unchanged | Verified |
| `parallelStmt` | S-601 | Unchanged | Verified |
| `endMarker` | S-192 | Modified (terminator; not a statement) | Verified |
| `structure` | S-192 | Unchanged | Verified |
| `actionStmt` | S-174 | Added | Verified |
| `invocation` | S-294, S-629 | Modified | Verified |
| `argList`, `arg` | S-296, S-297 | Unchanged | Verified |
| `creation` | S-245, S-343 | Modified (`⟨NAME⟩` for `T`; collection form) | Verified |
| `deletion` | S-248 | Added | Verified |
| `mutation` | S-361, S-364 | Modified | Verified |
| `replaceTarget` | S-364 | Added | Verified |
| `effectAction` | S-482, S-605, S-618 | Added | Verified |
| `notification` | S-485 | Unchanged | Verified |
| `raiseStmt` | S-482 | Unchanged (terminator added) | Verified |
| `channelSend` | S-605 | Added | Verified |
| `channelReceive` | S-605 | Added | Verified |
| `openStmt` | head table only | Added | Pending (no canonical form, U-10) |
| `closeStmt` | S-618 | Added | Verified |
| `validation` | S-536 | Added | Verified |
| `collectionAction` | S-343, S-346, S-348 … S-351, S-376 | Added | Verified |
| `applyStmt` | S-343 | Added | Verified |
| `sortStmt` | S-346 | Added | Verified |
| `combineStmt` | S-348 | Added | Verified |
| `flattenStmt` | S-349 | Added | Verified |
| `groupStmt` | S-350 | Added | Verified |
| `partitionStmt` | S-351 | Added | Verified |
| `materializeStmt` | S-376 | Added | Verified |
| `clockAction` | S-509, S-511, S-518 | Added | Verified |
| `advanceStmt` | S-511 | Added | Verified |
| `timerStmt` | S-518 | Added | Verified |
| `waitStmt` | S-518 | Added | Verified |
| `taskControl` | S-321 | Added | Verified |
| `cancelStmt` | S-321 | Added | Verified |
| `retryStmt` | S-489, S-567 | Added | Pending (category, U-19) |
| `directive` | S-225 | Added (was undefined) | Verified |
| `exportDirective` | S-225, S-627 | Added | Verified |
| `cacheDirective` | S-225, S-313 | Added | Verified |
| `evaluateDirective` | S-225, S-466 | Added | Verified |
| `clockDirective` | S-225, S-512 | Added | Verified |
| `cacheExpiryDirective` | S-315 | Added | Verified |
| `cmpExpr` | S-440, S-450, S-451 | Modified | Verified |
| `cmpOp` | S-440 | Modified | Verified |
| `primary` | S-448 | Modified | Verified |
| `attemptExpr` | S-300, S-309 | Added | Verified |
| `timeExpr` | S-503, S-509 | Added | Verified |
| `qualifiedRef` | S-629 | Added | Verified |
| `collectionExpr` | S-352, S-367, S-371, S-377 | Added | Verified |
| `cmpRhs` | S-336, S-428 | Modified | Verified |
| `conditionExpr` | S-309, S-569 | Added | Verified |
| `attemptTest` | S-565, S-569 | Added | Verified |
| `matchExpr` (reference in `primary`) | S-398 | Modified | Verified |
| `predicate` | S-391, S-459 | Unchanged | Verified |
| `testDecl` | S-649, S-692, S-693 | Modified (Round 2: `expectClause`) | Verified |
| `expectClause` | S-649, S-693 | Renamed from `expectStmt` (Round 2) | Verified |
| `eventDecl` | S-216, S-479, S-489 | Modified (Round 2: retry clause) | Verified |
| `ifStmt` | S-386, S-388, S-309, S-565, S-566, S-568 | Modified (Round 2: attempt-test alternative) | Verified |
| `attemptBranch` | S-568, S-695 | Added (Round 2) | Verified |
| `tryStmt` | S-309, S-310, S-567 | Modified (Round 2: retry clause; bare `Try` removed) | Verified |
| `useClause` | S-568, S-695 | Added (Round 2) | Verified |
| `retryClause` | S-489, S-567, S-694 | Added (Round 2) | Verified |
| `actionStmt` | S-174, S-694 | Modified (Round 2: `retryStmt` removed) | Verified |
| `effectAction` | S-482, S-605, S-618 | Modified (Round 2: `openStmt` removed) | Verified |
| `openStmt` | — | Removed (Round 2; no rule states an opening form) | Verified (absent) |
| `retryStmt` | — | Removed (Round 2; see S-694) | Verified (absent) |

Productions not listed are unchanged and already had valid references.

---

## 5. The eight statement categories, checked one by one

| Category (S-174) | Production(s) | Uniquely reachable? | Notes |
|---|---|---|---|
| 1. Declaration | `typeDecl`, `entityDecl`, `aliasDecl`, `taskDecl`, `ruleDecl`, `eventDecl`, `testDecl`, `constantDecl`, `varDecl`, `usesDecl`, `exportsDecl` | Yes | An entity declaration inside a body is grammatically reachable and is diagnosed `EntityDeclarationInBody` (S-204); a local type is hoisted (S-543). |
| 2. Transition | `transition` | Yes | `target` carries the article; `increase`/`decrease` remain the S-262 forms. |
| 3. Binding | `binding` | Yes | Value binding and S-339 filtering. |
| 4. Fact / assertion | `fact` | Yes | Possessive only, which is exactly what distinguishes it from a declaration (S-240). |
| 5. Query | `findStmt`, `whichStmt`, `howManyStmt`, `whatIsStmt`, `isStmt`, `checkRuleStmt`, `checkWhetherStmt` | Yes | A `find` at statement position is a query; the same surface in a value position is `queryExpr` (S-433). |
| 6. Action | `invocation`, `creation`, `mutation`, `deletion`, `effectAction`, `validation`, `collectionAction`, `clockAction`, `taskControl` | Yes | `retryStmt` was removed in Round 2: `Retry` is a policy clause (S-694), not an action (U-19). |
| 7. Directive | `exportDirective`, `cacheDirective`, `evaluateDirective`, `clockDirective`, `cacheExpiryDirective` | Yes | Closed to S-225 plus S-315. |
| 8. Control flow | `ifStmt`, `matchExpr`, `iterationStmt`, `tryStmt`, `returnStmt`, `stopStmt`, `skipStmt`, `txStmt`, `parallelStmt` | Yes | `endMarker` is a closer of this category, not a category. |

No production belongs to two categories. `testDecl` is a declaration; `expectStmt` is a test
clause, not a statement, because S-174 has no category for it (U-02).

---

## 6. Coverage of the canonical reference and the examples

Every construct of `spec/reference/Canonical_Syntax_Reference.md` was checked against the
grammar. The following are now **derivable**:

| Reference section | Construct | Production |
|---|---|---|
| §5–7 | type, entity, fact, transition, variable, constant, typed variable | `typeDecl`, `entityDecl`, `fact`, `transition`, `varDecl`, `constantDecl` |
| §8 | `Task:`, `The input includes:`, `The input is …`, `Results:`, `The result may be cached.` | `taskDecl`, `paramSection`, `resultSection`, `directive` |
| §9 | `Run the task … with …`, `Store … as …` | `invocation`, `argList`, `binding` |
| §10 | `Effects:` block with the closed categories and operations | `effectsSection`, `effectGroup`, `effectEntry` |
| §11–13 | `If`/`Otherwise`, `Match`, `For each … at position`, `Repeat`, `While`, `Repeat until`, `Stop`, `Skip` | `ifStmt`, `matchExpr`, `iterationStmt`, `stopStmt`, `skipStmt` |
| §14 | `Find all/the first/none … whose …`, `Check the rule …`, aggregates | `findStmt`, `checkRuleStmt`, `aggregateExpr` |
| §15 | `Add`, `Insert`, `Remove every`, `Replace the first`, `Clear`, `Sort`, `Create a collection containing … for each`, `Apply`, `Group`, `Partition`, `Materialize` | `mutation`, `sortStmt`, `creation`, `applyStmt`, `groupStmt`, `partitionStmt`, `materializeStmt` |
| §16 | `Rule:` with quantified conditions and `Evaluate …` | `ruleDecl`, `quantifiedCondition`, `evaluateDirective` |
| §17 | `Event:`, change and occurrence triggers, payload, `Raise`, effects | `eventDecl`, `changeTrigger`, `occurrenceTrigger`, `payloadClause`, `raiseStmt` |
| §18 | `Every day at 09:00 in the … zone` | `scheduleTrigger`, `recurrence` |
| §19 | `Try to run the task … with …`, `If the attempt fails`, `If the attempt fails with a ⟨Type⟩`, `Otherwise, if the attempt fails`, `Use ⟨expression⟩`, `Store the result of the attempt as …`, `The condition ends.`, `The attempt ends.` | `tryStmt`, `ifStmt` (attempt alternative), `attemptBranch`, `attemptTest`, `useClause`, `endMarker` |
| §20 | `Begin a transaction` / `Abort the transaction` | `txStmt` |
| §21 | `In parallel`, `a shared Integer`, `a channel carrying Decimals` | `parallelStmt`, `compoundType` |
| §22 | `Module:`, `Uses:`, `Exports:`, `Export the task …`, `the task … from Module` | `module`, `usesDecl`, `exportsDecl`, `exportDirective`, `qualifiedRef` |
| §23 | `Test:`, `Expect … otherwise …` | `testDecl`, `expectClause` |

The following reference or example constructs are **not derivable**, and are deliberately not
"fixed" by broadening the grammar. Each is recorded in §7:

| Construct | Source | Why not derivable | Issue |
|---|---|---|---|
| `A student passes when their score is at least 60.` | S-478; example 05 | No category among S-174's eight; S-478 itself says the canonical form is a named `Rule:` | U-06 |
| `Return an error explaining the problem.` | reference §19; examples 05, 06, 08 | No expression form constructs an error value | U-04 |
| `Try to calculate the average of the scores.` | S-309; reference §19 (Round-1 text) | `calculate the average of the scores` is a bare verb phrase, not an action production. **Removed in Round 2:** all three occurrences now read `Try to run the task Calculate the average with the scores.`, which is derivable (`tryStmt` → `actionStmt` → `invocation`). | U-05 (closed) |
| `Use the previous average.` | S-568; reference §19 | No production and no category. **Closed in Round 2:** `useClause`, reachable only from a failure branch (S-695); the value-binding question is A-1. | U-03 (syntax closed) |
| `Modify the program state.` | reference §10; examples 06, 08 | `modify` is not in the closed operation set of S-585 | U-01 |
| `a student number, which is Text, which is the identity key` | S-236; example 08 | Type-member completeness is a later stage | U-13 |
| `must have a unique student number` | example 08 | S-459 does not define the syntax of `⟨condition⟩` for this form | U-08 |
| `Whenever a student is added` | example 08 | Not one of S-480's three trigger kinds | U-07 |
| `Whenever the message queue delivers a message` | S-497 | External trigger surface is not one of S-480's three kinds | U-07 |
| `Record the failure.`, `Record the attendance.`, `Calculate the student's final score.`, `Record the change in the audit log.` | S-387, S-395, S-409, S-479 | Bare imperative; no production and no category | U-14 |
| `their enrollment status` (and other pronouns) | S-551; reference §15 | Pronouns are not a production of `primary` | U-09 |
| `Process each score in parallel by calculating its square.` | S-378 | No production | U-15 |
| `The meeting is 2026-10-25T02:30 in the Europe/Berlin zone, the earlier occurrence.` | reference §18 | Local instants and S-507 policies have no production | U-16 |
| `Create a collection containing twice the score for each score in the scores.` | S-344 | `twice ⟨expr⟩` is not an arithmetic form of S-434 | U-17 |

A separate, non-grammar defect remains in the examples: `a collection of Integers` and
`a channel carrying Decimals` **do** parse (a declared type is a `⟨NAME⟩`), but `Integers` and
`Decimals` are not the primitive type names, and S-159 forbids inflection folding. They are
semantic example defects (U-12), not grammar gaps.

---

## 7. Unresolved issues (for adjudication)

Each item states the conflict, the options, and a recommendation. None was decided
unilaterally, because each would either add a language mechanism or change a published rule.

**U-01 — `modify` is outside the closed effect-operation set.**
S-585 lists `read create write delete list send receive execute connect open acquire` and says
the set is closed. The canonical reference §10 and examples 06 and 08 write
`Modify the program state.` The grammar keeps S-585's set, so that entry is not derivable.
*Options:* (a) add `modify` to S-585 by a recorded revision and a conformance test (S-680);
(b) change the canonical reference and examples to a permitted operation (`write`).
*Recommendation:* (b), because S-598 already describes the capability as what "may be
modified" and `write` covers it without growing a closed vocabulary. This requires the user's
decision; the task brief explicitly forbids adding `modify` here.

**U-02 — `Expect …` has no category.**
S-174 says every logical line reduces to exactly one of eight categories. `Expect ⟨condition⟩,
otherwise ⟨message⟩.` (S-649) is executed by a test harness and belongs to none. The grammar
makes it a clause of `testDecl`, not a statement, so the eight-category closure is preserved.
*Options:* (a) treat `Expect` as a Directive (a non-executable assertion about a test);
(b) declare test clauses outside S-174.
*Recommendation:* (b) with one sentence added to S-174 or S-649.
**Resolved in Round 2 — option (b):** S-174 is now scoped to statements, and S-692/S-693 make
`Expect` a body clause of `testDecl` only. See §11.1.

**U-03 — `Use ⟨expression⟩.` (S-568) has no production or category.**
S-568 says a fallback value is expressed "with ordinary conditional machinery" and shows
`Use ⟨expression⟩.`, but the statement is neither bound nor returned, and no category names it.
*Options:* (a) remove the sentence and express fallback with `Store … as …` inside the branch;
(b) define `Use` as a binding variant.
*Recommendation:* (a); S-568's own argument ("the branch is already where the decision is
written") supports a binding.
**Resolved in Round 2 — neither option:** `Use` is now a failure-branch clause (S-695) with no
state change and no binding; the value-flow question is carried as adjudication item A-1. See
§11.4.

**U-04 — There is no error-construction expression.**
S-311/S-561 require explicit construction of an error value, and the canonical reference writes
`Return an error explaining the problem.`, but no production yields an error value. The only
error syntax defined is a declaration (`A NotFoundError is an error with: …`).
*Recommendation:* specify an error-construction expression in Part XV (for example
`an ⟨ErrorType⟩ with …`), or change the reference example. This is a specification gap, not a
grammar gap.

**U-05 — `Try to` + bare verb phrase.**
S-309 shows `Try to calculate the average of the scores.` The grammar accepts any Action after
`try to` (`tryStmt = 'try' 'to' actionStmt …`), which covers `Try to create a new Student …`
(example 08) but not a bare verb phrase.
*Recommendation:* canonicalise S-309's illustration to
`Try to run the task Calculate the average with the scores.`; no grammar change.
**Resolved in Round 2:** the illustration in S-309 and reference §19, and example 06, now use
`Try to run the task …`. The grammar keeps the closed Action set after `try to` and was **not**
narrowed to invocations only; the reasons are in §11.5. Requiring a failure branch stays a
semantic requirement (S-310), so the `UnhandledAttempt` diagnostic is still reachable.

**U-06 — Unnamed rules.**
S-478 allows a condition sentence outside a `Rule:` header and then says its canonical form is a
named `Rule:`. Such a line belongs to no S-174 category, so it cannot be a statement without
opening a ninth category.
*Recommendation:* make the named `Rule:` the only accepted form and record the unnamed form as
non-canonical. This is a specification decision.

**U-07 — Event-trigger coverage.**
S-480 fixes three trigger kinds. S-479 mentions leading words `When` and `After`; S-497 defines
an external trigger `Whenever the message queue delivers a message`; example 08 writes
`Whenever a student is added`, which is neither a property change nor an occurrence.
The grammar implements exactly the three S-480 kinds.
*Recommendation:* decide whether external and membership triggers are Occurrence triggers with
a defined surface, or a documented gap. Explicitly deferred by the task brief.

**U-08 — The body of `⟨condition⟩` in S-459 and S-428 is prose.**
`conditionPhrase` supplies the structural shapes that the S-459 examples use
(`be between … and …`, `have ⟨name⟩ …`, `equal to …`, `exist in …`), but forms such as
`must have a unique student number` are outside it. The production is deliberately narrow, not a
wildcard.
*Recommendation:* enumerate the condition forms in S-459. Until then, the grammar's shape is the
narrowest one that derives the specification's own examples.

**U-09 — Pronouns are not productions.**
S-551's pronoun set is normative, and the reference uses `their enrollment status`, but
`primary` has no pronoun alternative. Adding one would also require deciding the
possessive-without-`'s` form (`their ⟨property⟩`).
*Recommendation:* specify the pronoun surface forms together with S-552's resolution rule.

**U-10 — `open` has no canonical form.**
The grammar's statement table lists `open …` and S-618 defines `Close ⟨handle⟩.`, but no rule
states the opening form. The production `openStmt = 'open' ⟨NAME⟩` is therefore provisional.
*Recommendation:* state the opened-handle form in S-618 (for example `Open ⟨name⟩ as ⟨handle⟩.`).
**Resolved in Round 2:** `openStmt` was removed, because no rule states an opening form and
inventing one would add a mechanism. `closeStmt` stays (S-618). The missing library-call surface
is carried as U-22. See §11.3.

**U-11 — Tier-2 forms still present in the canonical grammar.**
The canonical grammar contains `set`, `increase`/`decrease`, `either … or`, `List`,
`the ⟨property⟩ of ⟨name⟩`, the operator symbols (`+ - * /`), `run ⟨name⟩` (without
`the task`), the `, whose ⟨property⟩ is ⟨value⟩` suffix of `entityDecl`, and `find any` in
`queryExpr`. Each is a registry entry (V-001, V-003 … V-006, V-008, V-011, V-012, V-017, V-018)
and a correct tier-1 grammar should not contain it, because the rewriter produces the canonical
form first. Removing them would narrow what this grammar accepts, so it was left to a dedicated
tier-alignment change rather than mixed into closure.
*Recommendation:* a separate, tested change that removes each form and re-runs the variant
conformance tests (S-677).

**U-12 — Plural primitive type names in the examples.**
`a collection of Integers`, `a channel carrying Decimals`, and similar forms parse, because a
declared type is a `⟨NAME⟩`. But `Integers` is not `Integer`, and S-159 says inflection is not
folded. Either the examples name an undeclared type (a semantic error) or S-159 gains a
primitive-type plural rule (a language change).
*Recommendation:* correct the examples to the singular type names. This is an example defect,
not a grammar defect.

**U-13 — Type-member completeness.**
S-197 lists six member forms; `member` still has three productions. `which is derived from …`
(S-212) and the identity key with a type clause (S-236) are not derivable. The task brief defers
this repair.
*Recommendation:* next stage; the grammar's `member` production is the place to extend.

**U-14 — Bare imperative sentences in normative examples.**
`Record the failure.` (S-387), `Record the attendance.` (S-395), `Calculate the student's final
score.` (S-409), and `Record the change in the audit log.` (S-479) are illustrative bodies. They
are not invocations (S-294 requires `Run`), not creations, and not any other action. The grammar
does not accept them, which is consistent with S-177 and S-176.
*Recommendation:* mark these as schematic in the specification, or write them as task
invocations.

**U-15 — `Process each … in parallel by …`.**
S-378 states this form; it has no production. Parallel iteration is expressible as
`For each … in parallel`, and parallel regions as `In parallel`.
*Recommendation:* decide whether S-378's form is canonical or illustrative.

**U-16 — Local instants and clock policies.**
`The meeting is 2026-10-25T02:30 in the Europe/Berlin zone, the earlier occurrence.` uses a
local time plus a zone plus an S-507 policy. `instantLit` requires an offset, and no production
combines a local time with a zone or a policy.
*Recommendation:* specify the form in Part XII; it is adjacent to the deferred time work.

**U-17 — `twice ⟨expression⟩`.**
S-344's example uses `twice the score`; S-434 has no `twice` operator (only `multiplied by`).
*Recommendation:* change the example to `the score multiplied by 2`.

**U-18 — Declaration-versus-value in `The ⟨NAME⟩ is X.`**
S-189 lists both the inferred variable and the typed variable with that surface, and
`The name is Text.` matches either. The grammar resolves it by a stated rule: declaration
discovery fixes X as a type when it resolves to a type (S-221) and as a value otherwise (S-220),
by the S-154 mechanism. This keeps one derivation per token sequence in the sense of
"longest match that resolves", but the choice needs the symbol table, so the parse tree must keep
a neutral `declarator` node until discovery. That is a deterministic-parsing obligation, not a
grammar choice.
*Recommendation:* record it as an input to Step 2; no grammar change.

**U-19 — `retryStmt`'s category.**
S-489/S-567 define `Retry …` but S-174 names no head for it. It is classified as an Action
because it causes repeated performance of an attempt.
*Recommendation:* confirm the assignment or name it in S-174.
**Resolved in Round 2:** `Retry` is not an Action and not a statement. S-694 makes it a bounded
policy clause, legal only after an event trigger (S-489) or after the attempted action of a `Try`
(S-567). See §11.2.

**U-20 — `the result of the task`.**
Examples 07b and 08 bind `Store the result of the task as …`. S-300 defines the result handle
but does not spell the surface. The grammar accepts both `the result/error of the attempt`
(S-309) and `… of the task`.
*Recommendation:* confirm the surface in S-300, or change the examples to
`Store the result as …`.

**U-21 — Library operations have no surface form.** *(added in Round 2)*
S-643 (`keyed by`, `zip`, `chunked into ⟨n⟩`, `windowed over ⟨n⟩`), S-645 (`Open`, `read all`,
`write`, `append`), S-647 and S-650 name standard-library operations, but 0.5 defines no
production for calling one. Every such operation is reachable only through a declared task
wrapper. Removing `openStmt` in Round 2 (U-10) exposed this gap; it did not create it.
*Recommendation:* specify the library-call form in Part XX, or state explicitly that a library
operation is reachable only through a declared task. This is a specification decision, not a
grammar repair, and it is the reason no `Open` statement was invented.

---

## 8. Dependencies on later stages

Recorded, not acted on (the task brief defers them):

| Later item | Dependency on this stage |
|---|---|
| `⟦CONT⟧` annotation and continuation verification (S-144) | The convention is declared but no production is annotated. `argList` contains `NEWLINE` as a separator, and `In parallel` at line start collides with S-146's continuation opener `in`. Closure does not decide either. |
| Type-expression precedence and associativity | `typeExpr = … \| typeExpr 'or' typeExpr` is left-recursive and therefore ambiguous for three or more members; unchanged, as required. |
| Decimal lexical rules | `decLit` unchanged. |
| Type-member six forms | `member` still has three alternatives (U-13). |
| Event-trigger coverage | `trigger` is closed to S-480's three kinds; the missing forms are U-07. |
| Test independence and fixtures | `testDecl`/`expectClause` added; fixture semantics untouched. |
| Rule-by-rule coverage table | The production tracking table (§4) is a grammar trace, not the rule-coverage table of S-676. |
| Lexer and parser | Not started. The grammar is a specification, not an implementation. |

---

## 9. Static verification

### 9.1 Automated check

A checker was added at `tools/check_grammar.ps1`. It checks:

1. every nonterminal reference is defined (comments and prose segments removed; quoted terminals
   and `NEWLINE`/`EOF` excluded; `descBlock` and its `item` parameter treated as a template);
2. no production name is defined twice;
3. `program` exists and its right-hand side contains `EOF`;
4. every production is reachable from `program` (with `comment` exempt as pre-lexical, S-168);
5. the eight S-174 categories are reachable from `statement`;
6. every production has balanced parentheses;
7. each body clause of S-692 (`expectClause`, `retryClause`, `useClause`) is defined and referenced
   only from the productions that own it, and the removed productions (`openStmt`, `retryStmt`) are
   neither defined nor referenced;
8. the grammar does not assert a determinism result it has not established
   (no `unambiguous by construction` claim, no `proves`, no `has passed S-673`), and it does keep
   `S-673 remains in force` and an explicit non-claim.

Command and result (executed on 2026-12-05, PowerShell 7):

```
> pwsh -NoProfile -File tools\check_grammar.ps1
Grammar: D:\22739\Documents\Developing\Natura\spec\grammar\Natura_Formal_Grammar.md
Productions: 175

[1] Undefined nonterminal references: 0
[2] Duplicate production definitions: 0
[3] program defined: True; program reaches EOF: True
[4] Unreachable productions from program: 0
[5] Statement categories reachable from `statement`:
    - declaration  ok
    - transition   ok
    - binding      ok
    - fact         ok
    - queryStmt    ok
    - actionStmt   ok
    - directive    ok
    - controlStmt  ok
[6] Productions with unbalanced parentheses: 0
[7] Body-clause confinement problems: 0
[8] Determinism-claim problems: 0

RESULT: reference graph closed (static check only).
```

Checks 7 and 8 were exercised on a deliberately broken copy of the grammar (a `useClause`
reference added to `statement`, an `openStmt` reference added, and the old
`Every production is unambiguous by construction` sentence restored). The run reported five
issues — `openStmt` unresolved, `useClause` referenced from `statement`, `openStmt` still
referenced, and two overstated determinism claims — and exited 1. The checks are therefore not
vacuous.

The checker is a reference-graph check. It does **not** prove that the grammar is unambiguous,
that a given sentence derives, or that the token-level rules are implementable. Those are marked
as manual below.

### 9.2 Manual checks

| Check | Method | Result |
|---|---|---|
| Every alternative of every added or modified production was read against its rule | Manual read of §1–§5 | Done; the trace is the table in §4. |
| Right-hand sides now derive the forms the specification writes literally (`Tom is a Student.`, `The age is an Integer, initially 18.`, `The name is a Text.`, `x is between 1 and 10`, `If the attempt fails`, `Every day at 09:00 in the Europe/Berlin zone`, `Uses: Reports, Files`, `Export the task Calculate the average.`, `Run the task Generate a report from Reports with …`) | Manual derivation, one per form | Done and recorded in §6. |
| Ambiguity review | Manual comparison of alternatives that can start with the same token; thirteen collisions found and resolved by stated rules in §7 of the grammar | Done; no collision is left undecided. |
| Eight-category exclusivity | Manual check that no production is reachable under two category roots | Done (§5). |
| Unresolvable specification surfaces | Manual comparison against the reference and the eight examples | Done; listed in §6 and §7. |

**Not verified, and not claimed:** tokenization, precedence implementation, continuation
behaviour, description-block indentation handling in a real lexer, and any parser behaviour.
No parser exists in this repository.

---

## 10. Conclusion

Grammar closure is achieved for the structural criteria: zero undefined nonterminals, zero
unreachable productions, a closed `program → … → EOF` chain, a defined top-level declaration and
statement chain, eight and only eight statement categories with production support, and every
added or modified production traced to a rule. No semantic rule was changed, and no new language
mechanism was introduced: the closed registries of S-174, S-480 and S-585 are preserved exactly.

Closure is **not** a claim of implementability. Twenty-one specification-level questions are listed
in §7 — one of them (U-01, `modify`) is the explicitly protected case — and the deferred items of
§8 must be resolved before a deterministic parser can be written. Round 2 (§11) closed five of the
twenty-one (U-02, U-03, U-05, U-10, U-19); the other sixteen, plus the new U-21 and the adjudication
item A-1, remain open.

---

## 11. Acceptance Fix — Round 2

**Scope.** This round resolved the six acceptance findings of the independent review of Round 1. It
did not restructure the grammar, did not open a ninth statement category, did not touch the closed
registries of S-584/S-585 or S-480, did not change the meaning of any published rule, and did not
start the Deterministic Parsing stage.

**One mechanism was added, not three.** The review's six items reduce to a single missing concept.
S-174 says every logical line is a statement in one of eight categories. Three specification lines
are legal only inside a construct and are none of the eight: `Expect` (S-649), `Retry` (S-489,
S-567), and `Use` (S-568). Instead of opening a ninth category, or inventing three unrelated
answers, Round 2 adds one closed concept — the **body clause** (S-692) — with exactly three
members, each confined by grammar to its owner. S-174 is scoped to statements in one added
sentence. That single change is what answers U-02, U-19 and U-03.

### 11.1 Resolution table

| Issue | Original Problem | Resolution | Rule Reference | Status |
|---|---|---|---|---|
| U-02 | `Expect` was reachable only from `testDecl`, but the report described it as "unclassified by S-174", and S-174 says *every* logical line is one of eight categories — so the grammar and the rule contradicted each other. | `Expect` is a body clause of `testDecl` and of nothing else. S-174 now excludes body clauses explicitly; S-692 defines the class; S-693 states the five properties the review required (test-only, not a program line, never outside `Test:`, no state change, failure affects only the test result). The grammar keeps it reachable only from `testDecl`; a misplaced one is `MisplacedClause`. | S-174, S-649, S-692, S-693 | **Closed** |
| U-10 | `openStmt = 'open' ⟨NAME⟩` existed, but no rule states an opening form. S-618 defines only release by `Close ⟨handle⟩.`; S-645 names `Open` as a *library operation*. Keeping the production would have made the grammar normative for a form with no semantics (S-672). | Production removed, with its references in `effectAction` and in the head table. `closeStmt` is kept (S-618). No `Open` semantics was invented. `open` remains an effect-operation
word (S-585), which is a different position. The underlying gap — library operations have no surface
form — is recorded as U-21. | S-618, S-645, S-585 | **Closed** (production removed) |
| U-19 | `retryStmt` was classified as Action "because it causes a repeated attempt". S-489 calls `Retry …` a *declared policy* with a count fixed at entry; S-567 speaks of the attempt being retried. Neither names an operation, and neither has a subject the way `Cancel the task X` does. The Action assignment was inferred from the English verb form. | `Retry` is a bounded policy clause, not an action (S-694). The production is `retryClause`, confined to exactly two positions: immediately after an event trigger (S-489) and immediately after the attempted action of a `Try` (S-567). `retryStmt` is removed from `actionStmt`. The count is `intLit`, because S-567 fixes it at entry. `UnboundedRetry` (S-489) is preserved. | S-489, S-567, S-174, S-694 | **Closed** |
| U-03 | S-568 states `Use ⟨expression⟩.` "inside a failure branch", but the grammar had no production and no category for it, so the form was not derivable at all. | `useClause` is defined and reachable only through `attemptBranch`, which is reachable only from the attempt-test alternative of `ifStmt`; at most one per branch. S-695 fixes placement, forbids binding and state change, forbids using it to make `the result of the attempt` available on failure (S-309 unchanged), and requires an effect-free expression. | S-568, S-309, S-565, S-569, S-695 | **Closed for syntax and confinement**; value binding **Open** as A-1 |
| U-05 | S-309's illustration `Try to calculate the average of the scores.` was not derivable, because `calculate …` is not an Action — there is no implicit task invocation (§24 of the reference). The grammar accepted any Action after `try to`. | The reviewed option A (restrict `try to` to task invocation) was **rejected** with reasons (§11.5). The grammar keeps the closed Action set; S-309, reference §19 and example 06 now use `Try to run the task Calculate the average with the scores.`; example 06 declares that task. Requiring a failure branch stays semantic (S-310), so `UnhandledAttempt` remains reachable. | S-309, S-310, S-245, S-300, S-174 | **Closed** |
| S-673 | The grammar opened with "Every production is unambiguous by construction", which asserts a result no stage has established. | Replaced by a statement of **structural closure** that names what is and is not established, keeps S-673 in force unchanged, and points at the deferred precedence/continuation review. §7's introduction no longer says the grammar *is* unambiguous; it says closure is not determinism. Checker check [8] now fails the build if the old claim returns or if the non-claim is removed. | S-673, S-691 | **Closed** |

### 11.2 Specification revisions

No rule was renumbered, and no existing rule's meaning changed.

| Change | Rule | Kind |
|---|---|---|
| Scoping sentence added after the category table: a body clause is not a statement and is not classified by S-174; the clauses are `Expect`, `Retry`, `Use`. | S-174 | Amended (addition only) |
| Illustration canonicalised; one sentence added stating that the attempted action is an Action of the closed S-174 set. | S-309 | Amended (illustration + clarification) |
| `S-692 — Body clauses`: definition, closed membership, no category, no scope, `MisplacedClause`, S-680 applies to additions. | new §94 | Added |
| `S-693 — Test assertion`: the five properties required by the review. | new §94 | Added |
| `S-694 — Retry policy`: policy not operation; two legal positions; not Action; `intLit` count; `UnboundedRetry`; `MisplacedClause`. | new §94 | Added |
| `S-695 — Fallback value`: failure-branch only, at most once; not a binding, not a transition; not `the result of the attempt`; effect-free; consumer undefined in 0.5 → A-1. | new §94 | Added |

Placement note: the four new rules sit in a new `## 94. Statement categories and body clauses` at
the end of Part XXIV, because Part XXIII precedes S-681 and rule numbers must stay in document
order. The section states this in one sentence so the placement is not mistaken for a topic claim.

Registry: `tools/build_registry.ps1` now derives the upper bound from the specification instead of
hard-coding `S-691`, and records revision entries R-07 … R-11. The registry was regenerated:
S-138 … S-695, 558 rules. No hand edit was made to the generated file.

### 11.3 Grammar revisions

| Production | Change | Rule | Note |
|---|---|---|---|
| `attemptBranch` | **Added** | S-568, S-695 | `statement* ( useClause statement* )?` — at most one `Use`, grammar-enforced. |
| `useClause` | **Added** | S-568, S-695 | `'use' expr` — reachable only from `attemptBranch`. |
| `retryClause` | **Added** | S-489, S-567, S-694 | `'retry' intLit 'times' ( ',' 'waiting' expr ( 'between' 'attempts' )? )?` — covers both S-489 and S-567 forms. |
| `expectClause` | **Renamed** from `expectStmt` | S-649, S-693 | The name no longer suggests a statement. |
| `ifStmt` | **Modified** | S-386, S-388, S-309, S-565, S-566, S-568 | Two alternatives: ordinary conditions take `expr`; attempt tests take `attemptTest` and an `attemptBranch` body. The heads are disjoint (`attemptTest` always begins `the attempt`, and `expr` cannot consume the trailing `fails`), so the fork adds no collision. |
| `tryStmt` | **Modified** | S-309, S-310, S-567 | Keeps `'try' 'to' actionStmt`; adds an optional `retryClause`; the unspecified bare `'try' NEWLINE` alternative was removed. |
| `eventDecl` | **Modified** | S-216, S-479, S-489 | Optional `retryClause` immediately after the trigger. |
| `testDecl` | **Modified** | S-649, S-692, S-693 | Body is `( expectClause \| statement )*`. |
| `actionStmt` | **Modified** | S-174, S-694 | `retryStmt` removed from the set. |
| `effectAction` | **Modified** | S-482, S-605, S-618 | `openStmt` removed from the set. |
| `openStmt` | **Removed** | S-618, S-645 | No rule states an opening form. |
| `retryStmt` | **Removed** | S-694 | Replaced by `retryClause`. |
| §0 conventions | **Modified** | S-673, S-691 | Status paragraph: structural closure stated, S-673 not claimed, S-673 kept in force. |
| §4 head table + new clause table | **Modified** | S-692 | `open …` and `retry …` rows removed; a separate table lists the three clauses as non-statements. |
| §4 statement notes 6–12 | **Modified** | S-692 … S-695 | Clause confinement, the `open` removal, and the `intLit` count. |
| §7 disambiguation table | **Modified** | S-309, S-565, S-569, S-512, S-568 | Two rows added: attempt-test branches; `Use the clock ⟨NAME⟩.` is the clock directive, never a fallback. |
| §7 rejections | **Modified** | S-692 | `MisplacedClause` added. |
| §5 expression note 8, `conditionExpr` comment | **Modified** | S-309, S-569 | Attempt tests are loop conditions and conditional branches, not values. |

The count moved from 174 to 175 productions: three added, two removed, one renamed.

### 11.4 Effect phrase — review only (not repaired)

`effectPhrase` is still

```
effectEntry    = effectOp effectPhrase '.'? NEWLINE
effectPhrase   = ? words up to end of line, containing at most one scope preposition
                   from | to | in | on | at, whose following phrase is the scope;
                   all other words are documentation for tools and carry no semantics ?
```

Findings, in the order the review asked for them:

1. **Acceptance is not closed.** The right-hand side is prose, not a production: it admits any
   number of words to the end of the line. No conformance test can enumerate it (S-676) and no
   compiler can decide a capability statically (S-590), because "documentation for tools" is not a
   syntax class.
2. **Category, operation and scope are not distinguished.** `effectCategory` supplies the category
   and `effectOp` the operation, but the scope exists only inside the free text. So S-585's
   three-part definition (category, operation, scope) has no structural counterpart, and S-586's
   `UnboundedCapability` — a scope that names no location — is not detectable: `Read files.` and
   `Read files from the reports folder.` are syntactically indistinguishable.
3. **A second operation word is silently absorbed.** `Read the report and write the archive.`
   parses with `read` as the operation and `write` as documentation, so one entry can name two
   operations while the grammar claims one capability.
4. **S-585's scope literal has no lexical class.** "a folder path, a host, a table, a device, a
   notification target, or `the program state`" needs `pathLit`/`hostLit`-style terminals; none
   exists.
5. **The specification's own examples do not agree on the shape.** S-583 writes `Send a
   notification when the report is ready.` (no scope preposition), S-586 writes `Read files from
   the reports folder.`, S-597 writes `Send requests to api.example.com over HTTPS.` (`over`, not
   in the current list), and S-598 writes `Modify the program state.` (the scope *is* the object).

Suggested repair direction, **not applied**, because it would change accepted syntax (S-683) and
needs a decision on whether a missing scope is a syntax error or the `UnboundedCapability`
semantic error of S-586:

```
effectEntry      = effectOp capabilityObject ( scopeLink scopeLiteral )? '.'? NEWLINE
capabilityObject = ⟨NAME⟩+                     (* the object of the operation *)
scopeLink        = 'from' | 'to' | 'in' | 'on' | 'at' | 'over'
scopeLiteral     = pathLit | hostLit | textLit | 'the' 'program' 'state' | 'the' ⟨NAME⟩ 'folder'
```

This belongs to the same change as U-01 (`modify`) and U-21 (library surface), and must not be
done as part of grammar closure.

### 11.5 Why the grammar was *not* narrowed to `try to ⟨invocation⟩`

The reviewed option A was to allow only a task invocation after `try to`, on the ground that it
adds the least mechanism. It was rejected for three reasons, and option B (the closed Action set)
was kept:

1. **S-245 gives creation a result.** "It returns a reference to the new entity." Example 08 writes
   `Try to create a new Student named the new student with …`, and `the result of the attempt` is
   then well defined. Narrowing to invocation would make that program underivable.
2. **The Actions are not result-less.** S-300 gives an invocation a result handle, S-245 gives a
   creation a reference, and S-595's `Validate` yields a validated value — exactly what
   `the result of the attempt` needs. Narrowing to invocation would not make that better defined;
   it would only remove defined behaviour from a patch release (S-682, S-683).
3. **No arbitrary verb phrase enters under option B.** `actionStmt` is a closed set of nine
   productions, not an open verb slot. `calculate the average of the scores` never derives — which
   is the actual defect in S-309's illustration, and it was fixed in the illustration, not by
   widening the grammar.

What the review was right about is the *illustration*: a bare verb phrase is not Natura. It is now
`Try to run the task Calculate the average with the scores.` in S-309, in the reference, and in
example 06, and S-309 states in prose that the attempted thing is an Action of the closed set.

### 11.6 Adjudication item A-1 — what a `Use` clause binds

S-568 says only: "A fallback value is expressed with ordinary conditional machinery:
`Use ⟨expression⟩.` inside a failure branch. There is no separate fallback operator, because the
branch is already where the decision is written." The specification therefore fixes the *position*
and the *absence of an operator*, but not the *consumer*:

- the failure branch in the reference writes `Use the previous average.`;
- the success branch writes `Store the result of the attempt as the average score.`;
- nothing reads a branch value, and `the result of the attempt` is unavailable on failure (S-309);
- the grammar has no block-valued conditional and no `the value of the condition`.

Round 2 did **not** invent a binding. S-695 fixes what can be fixed without one: placement, at most
one per branch, no name created, no state changed, effect-free expression, and no effect on S-309.
An accepted `Use` clause is consequently well defined but observationally inert — it is not
undefined behaviour, and it is not a silent state change.

Options for the owner of the specification:

| Option | Consequence |
|---|---|
| (a) Remove `Use`; write the failure branch as `Store the previous average as the average score.` **Recommended.** | No new mechanism; the two branches become symmetric; U-03 closes completely. Loses nothing the current text defines. |
| (b) Define a block-valued conditional: `If … Otherwise …` yields a value and `Use` supplies the branch value, consumable by an explicit form. | A real language mechanism, requires its own rule, its own precedence, and a conformance test; belongs to a minor version, not a patch. |
| (c) Make `Use` bind the failed attempt, so `the result of the attempt` becomes available after it. | Contradicts S-309 and S-305; **not recommended**. |

Until (a) or (b) is decided, the construct is accepted, confined, and inert. This is recorded as
**Open** in §11.9 and must be resolved before the deterministic parser is asked to give `Use` a
meaning.

### 11.7 What was deliberately **not** done

- No ninth statement category; the eight S-174 categories are unchanged.
- No change to S-584's ten categories or S-585's eleven operations (no `modify`).
- No fourth event trigger (S-480 untouched).
- No new implicit conversion, no AI runtime semantics, no second grammar.
- No library-call production, no error-construction expression (U-04), no `Open` semantics (U-21).
- Effect phrase diagnosed, not refactored (§11.4).
- No type-expression precedence, `⟦CONT⟧`, decimal-lexing, or type-member work (§8 stands).
- No parser, and no claim that one exists.
- **No conformance test was written for S-692 … S-695.** S-680 requires four things for a grammar
  change: a rule identifier, a compatibility classification, a conformance test, and a revision
  entry. Round 2 supplies three of the four (rules S-692 … S-695; classification in R-10/R-11;
  revision entries R-07 … R-11). The tests are missing, and the coverage table in
  `spec/tests/Conformance_Test_Suite.md` still stops at S-691. Under S-680 this revision therefore
  does **not** ship yet — see §11.10 and the entry conditions below.

### 11.8 Automated verification (executed)

Command and full result are pasted in §9.1. Summary:

| Check | Result |
|---|---|
| **[1]** undefined nonterminal references | 0 |
| **[2]** duplicate productions | 0 |
| **[3]** `program` defined and reaches `EOF` | true |
| **[4]** unreachable productions from `program` | 0 |
| **[5]** eight S-174 categories reachable from `statement` | 8/8 |
| **[6]** unbalanced parentheses | 0 |
| **[7]** clause confinement; `openStmt`/`retryStmt` absent | 0 problems |
| **[8]** no unperformed determinism claim; S-673 in force | 0 problems |
| **Production count** | 175 |

Negative test: the same script run against a deliberately broken copy reported five issues and
exited 1, so checks 7 and 8 are not vacuous. The script is a *reference-graph and statement* check.
It is **not** a S-673 verifier, and it is not used as one.

### 11.9 Manual verification (not automatable)

| Check | Method | Result |
|---|---|---|
| `Expect` is reachable only from `testDecl` | Read of `testDecl`, `statement`, `topDecl` | Confirmed; no other path exists. |
| `Retry` is legal exactly after an event trigger or after a `Try`'s attempted action | Read of `eventDecl`, `tryStmt`; comparison with S-489 and S-567 | Confirmed. No other production references `retryClause`. |
| `Use` is legal only in a failure branch | Read of `attemptBranch` → `ifStmt` attempt alternative; comparison with S-568 | Confirmed. Also checked that `Use the clock ⟨NAME⟩.` still resolves to `clockDirective`. |
| `Try to ⟨action⟩` is derivable and `Try to calculate …` is not | Derivation by hand of the S-309, reference §19 and example-06 lines | Confirmed: the new line derives; the old one cannot, and that is the intended rejection. |
| The `ifStmt` fork adds no ambiguity | Hand comparison of the two heads (`the attempt fails` vs `expr` ending at `the attempt`) | Confirmed: `expr` cannot consume the trailing `fails`, so the ordinary alternative cannot match. |
| Every new or amended rule is consistent with what it governs | Read of S-174, S-309, S-692 … S-695 against S-175, S-176, S-305, S-310, S-489, S-567, S-568, S-649 | No contradiction found. S-695 explicitly preserves S-309. |
| Registry regenerated, not hand-edited | `tools/build_registry.ps1` run; diff inspected | Confirmed: only the range, count, revision rows, and S-692 … S-695 rows differ. |

### 11.10 Open items after Round 2

Nothing in this list is reported as Closed.

| Item | State | Blocker for |
|---|---|---|
| **A-1** — what a `Use` clause binds | Open (adjudication) | Any 'deterministic' treatment of `Use`; recommend option (a) |
| **U-01** — `modify` outside S-585 | Open (adjudication) | Effect-phrase repair, examples 06 and 08 |
| **U-04** — no error-construction expression | Open (specification gap) | `Return an error explaining the problem.` in S-309, S-387 and example 06 |
| **U-06** — unnamed rules | Open (specification decision) | Top-level classification of a bare condition line |
| **U-07** — external and membership triggers | Open (deferred by the brief) | Event-trigger coverage |
| **U-08** — prose `⟨condition⟩` | Open | Rule bodies |
| **U-09** — pronouns | Open | `their enrollment status` |
| **U-11** — tier-2 forms in the canonical grammar | Open (separate change) | S-677 equivalence tests |
| **U-12** — plural primitive type names | Open (example defect) | Examples |
| **U-13** — type-member completeness | Open (deferred) | Type declarations |
| **U-14** — bare imperatives in normative examples | Open (example defect) | S-309, S-387, S-395, S-409, S-479 |
| **U-15** — `Process each … in parallel by …` | Open | Iteration |
| **U-16** — local instant + zone + policy | Open (deferred) | Time |
| **U-17** — `twice ⟨expression⟩` | Open (example defect) | Arithmetic examples |
| **U-18** — `The ⟨NAME⟩ is X.` needs the symbol table | Open (Step-2 obligation) | Deterministic declaration discovery |
| **U-20** — `the result of the task` | Open (specification surface) | Examples 07b and 08 |
| **U-21** — no library-call surface | Open (specification gap) | `Open`, `read all`, `keyed by`, `zip` |
| **Effect phrase** | Open (diagnosed in §11.4) | S-585 conformance, static capability checks |
| **S-680 conformance tests for S-692 … S-695** | Open (blocking) | The 0.5.1 revision cannot ship: S-680 requires a test per change. Four tests are needed — `Expect` accepted inside `Test:` and rejected elsewhere, `Retry` accepted after a trigger/attempt and rejected as a statement, `Use` accepted only in a failure branch, and a rejection test for `open`/bare `Try`. The suite's coverage table must then gain a row for S-692 … S-695. |

### 11.11 Entry conditions for the Deterministic Parsing stage

Before the next stage may start, the following must be true. They are listed because each one
would otherwise be decided by the parser by accident.

1. **A-1 resolved** — either `Use` is removed (recommended) or branch values are defined. A parser
   cannot implement a clause whose consumer does not exist.
2. **U-01, U-21 and the effect phrase decided** (or explicitly deferred to a later version) — a
   capability grammar cannot be written while `modify`, `Open` and the scope literal are unstated.
3. **The four S-680 tests added** and the coverage table extended to S-695.
4. **U-04 and U-06 decided** — error construction and unnamed conditions are whole statement
   shapes, not local details.
5. **U-18 accepted as a parsing obligation** — the parse tree must keep a neutral `declarator` node
   so that declaration discovery, not the parser, chooses S-220 versus S-221.
6. **The deferred grammar work of §8 finished or explicitly scheduled** — `⟦CONT⟧` and continuation,
   type-expression precedence and associativity, decimal lexing, the six type-member forms. S-673
   cannot be assessed while these are open.

Round 2 does not start any of them.
