# Natura Formal Grammar 0.5

**Status:** Normative for syntax (S-672). Semantics are normative in
`../Natura_Language_Specification_0.5.md`.
**Scope:** Tier 1 (canonical syntax) only. Tier 2 (approved variants) is defined by
`Approved_Variant_Registry.md`, which rewrites text into the forms below before this grammar runs.

---

## 0. Conventions

- EBNF: `⟨x⟩` nonterminal · `x?` optional · `x*` zero or more · `x+` one or more · `x | y` alternative ·
  `( x )` grouping · `'x'` terminal word or symbol · `⟦CONT⟧` marks a production that **cannot terminate at a
  newline** (S-144).
- Terminals written in lower case are *contextual* words matched case-insensitively (S-157, S-158).
- `⟨NAME⟩` is a multi-word name (S-152) and may be any sequence of words that does not violate S-155.
  `NAME` and `⟨NAME⟩` denote the same nonterminal (§1).
- `descBlock(⟨item⟩)` is a **production template**, not a scope (S-145, S-540). It is defined once in §3 and
  expands to one or more `⟨item⟩` lines, each begun on its own logical line at an indentation deeper than the
  opening line.
- `NEWLINE` is a logical-line boundary (S-141). It is significant only where the grammar shows it.
- `zoneName` is an IANA time zone identifier (S-504); it is a single token, not a `⟨NAME⟩`.
- Every production is unambiguous by construction (S-673): for each token sequence there is at most one
  derivation. Where a natural-language collision is unavoidable, §7 states the rule that resolves it, which is
  the mechanism S-673 requires.

## 1. Lexical grammar

```
program        = module? topDecl* EOF
module         = 'module' ':' ⟨NAME⟩ NEWLINE

(* Every logical line reduces to exactly one statement (S-174). A statement is
   either a declaration or one of the seven non-declaration categories. A
   declaration body may also be closed by an explicit end marker (S-191). *)
topDecl        = statement | endMarker | docComment
statement      = declaration | topStatement
declaration    = typeDecl | entityDecl | aliasDecl | taskDecl | ruleDecl | eventDecl
               | testDecl | constantDecl | varDecl | usesDecl | exportsDecl
topStatement   = transition | binding | fact | queryStmt | actionStmt | directive | controlStmt

(* ---- characters ---- *)
letter         = ? Unicode general category L* ?
digit          = '0'..'9'
hex            = '0'..'9' | 'a'..'f' | 'A'..'F'
wordChar       = letter | digit | '_' | ( '-' / (? next char is letter or digit ?) )
word           = ( letter | '_' ) wordChar*
NAME           = word ( ' ' word )*                 (* ≤ 12 words, ≤ 120 chars, S-153 *)

(* ---- literals ---- *)
intLit         = '-'? digit ( '_'? digit )*
decLit         = '-'? digit ( '_'? digit )* '.' digit ( '_'? digit )+
textLit        = '"' textChar* '"'
textChar       = ? any char except '"', '\', or NEWLINE ? | escape
escape         = '\"' | '\\' | '\n' | '\t' | '\r' | '\u{' hex{1,6} '}' | '\{' | '\}'
boolLit        = 'true' | 'false'
nullLit        = 'nothing'
unitWord       = 'millimetres' | 'centimetres' | 'metres' | 'kilometres'
               | 'milligrams' | 'grams' | 'kilograms'
               | 'seconds' | 'minutes' | 'hours' | 'days' | 'weeks' | 'months' | 'years'
               | 'degrees' 'celsius' | 'degrees' 'fahrenheit' | 'degrees' | 'radians'
quantityLit    = ( intLit | decLit ) ( unitWord | '%' )
dateLit        = digit{4} '-' digit{2} '-' digit{2}
timeLit        = digit{2} ':' digit{2} ( ':' digit{2} ( '.' digit+ )? )?
instantLit     = dateLit 'T' timeLit ( 'Z' | ('+'|'-') digit{2} ':' digit{2} )
collectionLit  = '[' ( expr ( ',' expr )* )? ']'
zoneName       = ? IANA time zone identifier, S-504 ?      (* e.g. Europe/Berlin *)

(* ---- comments ---- *)
comment        = '#' ? any char except NEWLINE ?*
docComment     = '##' ? any char except NEWLINE ?*     (* attaches to next declaration, S-169 *)
```

**Lexical notes.**

1. A comment or `docComment` is removed before parsing; `docComment` is retained as metadata.
2. `dateLit`, `timeLit`, `instantLit` are recognized before `intLit`/`decLit` by longest match, and only when
   the full shape is present; otherwise the input is lexed as numbers and will not parse as a date.
3. A quantity literal requires the unit word to follow immediately after one space.
4. `-` is part of a numeric literal only when it directly precedes a digit and is in operand position;
   otherwise it is the subtraction operator (S-452).
5. `_` separators may not be adjacent and may not end a literal; violations are `InvalidNumber`.

## 2. Types

```
typeExpr       = simpleType
               | compoundType
               | ( 'a' | 'an' ) ( simpleType | compoundType )   (* S-189, S-329 *)
               | 'an' 'optional' typeExpr                       (* S-523 *)
               | 'optional' typeExpr                            (* S-329 element form *)
               | typeExpr 'or' typeExpr                         (* union, S-524 *)
               | 'either' typeExpr 'or' typeExpr
               | '(' typeExpr ')'

simpleType     = 'Integer' | 'Decimal' | 'Text' | 'Boolean' | 'Quantity'
               | 'Duration' | 'Date' | 'TimeOfDay' | 'Instant' | 'TimeZone' | 'Interval'
               | 'Unvalidated' 'Text'                           (* S-536 *)
               | ⟨NAME⟩                                         (* declared type *)

compoundType   = collectionType
               | 'secret' 'text'                                (* S-594 *)
               | 'stream' 'of' typeExpr                         (* S-621 *)
               | 'shared' typeExpr                              (* S-270 *)
               | 'channel' 'carrying' typeExpr                  (* S-605 *)
               | 'logical' 'clock'                              (* S-511 *)

collectionType = ( 'collection' | 'List' | 'Set' | 'lazy collection' | 'infinite collection' )
                 'of' elementType cardinalityClause? elementConstraint?
elementType    = 'optional' typeExpr                            (* S-329, S-523 *)
               | typeExpr
cardinalityClause = 'containing' ( 'exactly' intLit 'elements'
                                 | 'at least' intLit 'elements'
                                 | 'at most' intLit 'elements'
                                 | 'between' intLit 'and' intLit 'elements'
                                 | 'one or more elements' | 'no more than' intLit 'elements' )
elementConstraint = ( 'between' bound 'and' bound | 'which is' constraint )
constraint     = 'positive' | 'non-negative' | 'non-empty' | 'between' bound 'and' bound
               | 'at least' bound | 'at most' bound | 'matching' textLit
bound          = expr
```

The article is carried once, by `typeExpr`; `simpleType` and `compoundType` are article-free so that
`an Integer`, `a Text`, `a shared Integer`, `a collection of Integers` and `an optional Integer` each have one
derivation. Type-expression precedence and associativity are deliberately left as they were; that repair is a
later stage.

## 3. Declarations

`descBlock(⟨item⟩)` denotes a description block (S-145) and is a production template, not a nonterminal:

```
descBlock(⟨item⟩) = ⟨item⟩+      (* each item begins on its own logical line, indented deeper than the
                                    opening line; the block ends at the opening indentation, an end
                                    marker, a new declaration head, or end of file. It creates no scope
                                    (S-145, S-540). *)
```

The instantiations used below are `descBlock(member)`, `descBlock(param)`, `descBlock(resultItem)`,
`descBlock(effectGroup)`, `descBlock(effectEntry)` and `descBlock(exportItem)`.

```
(* ---- modules ---- *)
usesDecl       = 'uses' ':' ⟨NAME⟩ ( ',' ⟨NAME⟩ )* '.'? NEWLINE                 (* S-628 *)
exportsDecl    = 'exports' ':' descBlock(exportItem)                            (* S-627 *)
exportItem     = exportTarget NEWLINE
exportTarget   = ( 'the' ( 'task' | 'rule' | 'event' | 'type' | 'module'
                         | 'constant' | 'variable' ) )? ⟨NAME⟩ ( 'from' ⟨NAME⟩ )?

(* ---- type ---- *)
typeDecl       = ( 'a' | 'an' ) ⟨NAME⟩ 'is' ( 'a' | 'an' ) nounPhrase 'with' ':'
                 descBlock(member) endMarker?                                   (* S-196, S-191 *)
nounPhrase     = ⟨NAME⟩                                   (* e.g. 'person' *)
member         = propertyMember | relationshipMember | keyMember                (* S-197 *)

propertyMember = ( 'a' | 'an' ) ⟨NAME⟩
                 ( constraint )?
                 ( ',' 'which' 'is' typeExpr )?
                 ( ',' 'in' unitWord )?
                 ( ',' 'which' 'may' 'change' )?
                 NEWLINE
relationshipMember
               = ( 'a' | 'an' ) ⟨NAME⟩ ',' 'which' 'is' cardWord typeExpr NEWLINE
               | ( 'some' | 'a' ) ⟨NAME⟩ ',' 'which' 'are' cardWord typeExpr NEWLINE
cardWord       = 'one' | 'one or no' | 'many' | 'at least one'
               | 'at most' intLit | 'no more than' intLit                      (* S-209 *)
keyMember      = ( 'a' | 'an' ) ⟨NAME⟩ ',' 'which' 'is' 'the' 'identity' 'key' NEWLINE

(* ---- alias ---- *)
aliasDecl      = ( 'a' | 'an' ) ⟨NAME⟩ 'is' typeExpr constraint? '.'? NEWLINE   (* S-526 *)

(* ---- entity ---- *)
entityDecl     = ⟨NAME⟩ 'is' ( 'a' | 'an' ) typeExpr
                 ( ',' 'whose' ⟨NAME⟩ 'is' expr )? '.'? NEWLINE                 (* S-202, S-205 *)

(* ---- task ---- *)
taskDecl       = 'task' ':' ⟨NAME⟩ NEWLINE taskBodyItem* endMarker?            (* S-214, S-278 *)
taskBodyItem   = paramSection | resultSection | effectsSection | statement

paramSection   = 'the' 'input' 'is' param
               | 'the' 'input' 'includes' ':' descBlock(param)                 (* S-279 *)
param          = ( 'a' | 'an' )? ⟨NAME⟩ ',' 'which' 'is' typeExpr paramMods '.'? NEWLINE   (* named *)
               | ( 'a' | 'an' ) ⟨NAME⟩ 'in' unitWord '.'? NEWLINE              (* S-283: 'an age in years' *)
               | ( 'a' | 'an' ) typeExpr paramMods '.'? NEWLINE                (* anonymous, "the input" *)
paramMods      = ( ',' 'which' 'may' 'be' ( 'omitted' | 'empty' )
                   ( 'and' 'may' 'be' ( 'omitted' | 'empty' ) )? )?
                 ( ',' 'which' 'is' expr 'by' 'default' )?                     (* S-283, S-284 *)
                 ( 'in' unitWord )?
resultSection  = 'the' 'result' 'is' expr '.'? NEWLINE                          (* S-280 *)
               | 'results' ':' descBlock(resultItem)
resultItem     = 'the' ⟨NAME⟩ 'is' expr '.'? NEWLINE

effectsSection = 'effects' ':' descBlock(effectGroup)                           (* S-583 *)
effectGroup    = effectCategory ':' descBlock(effectEntry)
effectCategory = 'file' 'access' | 'network' 'access' | 'database' 'access'
               | 'process' 'execution' | 'device' 'access' | 'state' 'modification'
               | 'notifications' | 'external' 'events' | 'time' | 'secret' 'access'
effectEntry    = effectOp effectPhrase '.'? NEWLINE
effectOp       = 'read' | 'create' | 'write' | 'delete' | 'list' | 'send' | 'receive'
               | 'execute' | 'connect' | 'open' | 'acquire'                    (* S-585, closed *)
effectPhrase   = ? words up to end of line, containing at most one scope preposition
                   from | to | in | on | at, whose following phrase is the scope;
                   all other words are documentation for tools and carry no semantics ?

(* ---- test ---- *)
testDecl       = 'test' ':' ⟨NAME⟩ NEWLINE ( expectStmt | statement )* endMarker?   (* S-649 *)
expectStmt     = 'expect' expr ','? 'otherwise' expr '.'? NEWLINE


(* ---- rule ---- *)
ruleDecl       = 'rule' ':' ⟨NAME⟩ NEWLINE ( condition | ruleRef | statement )* endMarker?   (* S-215, S-458 *)
condition      = quantifiedCondition | aggregateCondition | relationalCondition
quantifiedCondition
               = ( 'every' | 'some' | 'no' ) ⟨NAME⟩ 'in' postfix
                 ( 'must' | 'may' ) comparison '.'? NEWLINE                    (* S-459 *)
               | ( 'every' | 'no' ) typeExpr ( 'must' | 'may' ) comparison '.'? NEWLINE
aggregateCondition
               = 'the' aggregate 'of' postfix 'must' comparison '.'? NEWLINE
relationalCondition
               = expr 'must' comparison '.'? NEWLINE
comparison     = 'be'? conditionPhrase                                          (* S-459 *)
conditionPhrase
               = expr
               | cmpRhs
               | ( 'is' | 'are' ) cmpRhs
               | ( 'has' | 'have' ) ⟨NAME⟩ ( cmpOp addExpr | cmpRhs | 'equal' 'to' addExpr )
               | ( 'exist' | 'exists' ) 'in' postfix
aggregate      = 'count' | 'total' | 'average' | 'minimum' | 'maximum'         (* S-356, closed *)
ruleRef        = 'this' 'rule' 'also' 'requires' ⟨NAME⟩ '.'? NEWLINE           (* S-463 *)

(* ---- event ---- *)
eventDecl      = 'event' ':' ⟨NAME⟩ NEWLINE trigger
                 ( effectsSection | statement )* endMarker?                    (* S-216, S-479 *)
trigger        = occurrenceTrigger | changeTrigger | scheduleTrigger           (* S-480, exactly three kinds *)
occurrenceTrigger
               = 'whenever' ⟨NAME⟩ 'is' 'raised' payloadClause? '.'? NEWLINE
changeTrigger  = 'whenever' ⟨NAME⟩ '''s' ⟨NAME⟩
                 ( 'changes' | 'change' | 'becomes' expr ) payloadClause? '.'? NEWLINE
               | 'whenever' ⟨NAME⟩
                 ( 'changes' | 'change' | 'becomes' expr ) payloadClause? '.'? NEWLINE
scheduleTrigger
               = 'every' recurrence '.'? NEWLINE
               | 'at' expr '.'? NEWLINE
payloadClause  = ',' 'carrying' ⟨NAME⟩ ( 'and' ⟨NAME⟩ )*                      (* S-484 *)
recurrence     = recurrencePeriod ( 'at' timeLit )? ( 'in' 'the' zoneName 'zone' )?
                 ( ',' ( 'skipping' 'missed' 'firings'
                       | 'catching' 'up' 'on' 'missed' 'firings' ) )?          (* S-514, S-516 *)
recurrencePeriod
               = 'second' | 'minute' | 'hour' | 'day' | 'week' | 'month' | 'year'
               | intLit ( 'seconds' | 'minutes' | 'hours' | 'days' | 'weeks'
                        | 'months' | 'years' )

(* ---- constants and variables ---- *)
constantDecl   = 'the' ⟨NAME⟩ 'is' 'a' 'constant' expr '.'? NEWLINE
varDecl        = 'the' ⟨NAME⟩ 'is' expr '.'? NEWLINE
               | 'the' ⟨NAME⟩ 'is' typeExpr ',' 'initially' expr '.'? NEWLINE
               | 'the' ⟨NAME⟩ 'is' typeExpr '.'? NEWLINE
```

## 4. Statements

A logical line that is not a declaration begins with a **statement head**. The head determines the production;
no line matches two heads (S-190, S-673).

| Head | Production | Category |
|---|---|---|
| `A … is a … with:` | `typeDecl` | declaration |
| `⟨NAME⟩ is a ⟨Type⟩` | `entityDecl` | declaration |
| `A ⟨NAME⟩ is ⟨type⟩` | `aliasDecl` | declaration |
| `Task:` / `Rule:` / `Event:` / `Test:` | `taskDecl` / `ruleDecl` / `eventDecl` / `testDecl` | declaration |
| `The ⟨NAME⟩ is a constant …` | `constantDecl` | declaration |
| `The ⟨NAME⟩ is …` | `varDecl` | declaration |
| `⟨target⟩ becomes expr` | `transition` | transition |
| `set ⟨target⟩ to expr` | `transition` | transition |
| `increase`/`decrease ⟨target⟩ by expr` | `transition` | transition |
| `store expr as the ⟨NAME⟩` | `binding` | binding |
| `⟨NAME⟩'s ⟨NAME⟩ is expr` | `fact` | fact |
| `find …` | `findStmt` | query |
| `which … has …` | `whichStmt` | query |
| `how many …` | `howManyStmt` | query |
| `what is …` | `whatIsStmt` | query |
| `is …` | `isStmt` | query |
| `check the rule ⟨NAME⟩` | `checkRuleStmt` | query |
| `check whether …` | `checkWhetherStmt` | query |
| `run the task ⟨NAME⟩ …` / `run ⟨NAME⟩ …` | `invocation` | action |
| `create a new ⟨Type⟩ …` / `create a collection containing …` | `creation` | action |
| `add`/`insert`/`remove`/`replace`/`clear …` | `mutation` | action |
| `delete ⟨NAME⟩` | `deletion` | action |
| `send …` / `raise ⟨NAME⟩ …` / `open …` / `close …` / `receive …` | `effectAction` | action |
| `validate expr as ⟨Type⟩` | `validation` | action |
| `apply`/`sort`/`combine`/`flatten`/`group`/`partition`/`materialize …` | `collectionAction` | action |
| `advance …` / `start a timer …` / `wait for …` | `clockAction` | action |
| `cancel the task ⟨NAME⟩` | `taskControl` | action |
| `retry …` | `retryStmt` | action |
| `export …` / `evaluate …` / `the result may be cached` / `use the clock …` / `the cached result expires after …` | `directive` | directive |
| `if …` / `otherwise …` / `match …` / `for each …` / `repeat …` / `while …` / `until …` / `try …` / `return …` / `stop …` / `skip …` / `begin a transaction` / `abort the transaction` / `in parallel` | `controlStmt` | control flow |
| `the ⟨structure⟩ ends` | `endMarker` | control flow (closure only; not a statement) |

```
(* ---- transition (category 2) ---- *)
transition     = target 'becomes' expr '.'? NEWLINE                            (* S-259 *)
               | 'set' target 'to' expr '.'? NEWLINE                            (* S-259, V-005 *)
               | ( 'increase' | 'decrease' ) target 'by' expr '.'? NEWLINE      (* S-262, V-003/V-004 *)
target         = ( 'the' )? ⟨NAME⟩ ( '''s' ⟨NAME⟩ )?                           (* S-207 *)

(* ---- binding (category 3) ---- *)
binding        = 'store' expr 'as' 'the' ⟨NAME⟩ '.'? NEWLINE                    (* S-300, S-303 *)
               | 'store' 'all' elementPredicate 'as' 'the' ⟨NAME⟩ '.'? NEWLINE  (* S-339 *)

(* ---- fact / assertion (category 4) ---- *)
fact           = ( 'the' )? ⟨NAME⟩ '''s' ⟨NAME⟩ 'is' expr '.'? NEWLINE          (* S-239 *)

(* ---- query (category 5) ---- *)
queryStmt      = findStmt | whichStmt | howManyStmt | whatIsStmt | isStmt
               | checkRuleStmt | checkWhetherStmt                              (* S-428 *)
findStmt       = 'find' ( 'all' | 'the' 'first' | 'none' ) ⟨NAME⟩ 'whose' elementPredicate '.'? NEWLINE
whichStmt      = 'which' ⟨NAME⟩ 'has' 'the' ( 'highest' | 'lowest' )? ⟨NAME⟩ '.'? NEWLINE
howManyStmt    = 'how' 'many' ⟨NAME⟩ conditionPhrase '.'? NEWLINE
whatIsStmt     = 'what' 'is' aggregateExpr '.'? NEWLINE
isStmt         = 'is' expr cmpRhs '.'? NEWLINE
checkRuleStmt  = 'check' 'the' 'rule' ⟨NAME⟩ '.'? NEWLINE                      (* S-467 *)
checkWhetherStmt = 'check' 'whether' expr '.'? NEWLINE                          (* S-336 *)

(* ---- control flow (category 8) ---- *)
controlStmt    = ifStmt | matchExpr | iterationStmt | tryStmt | returnStmt
               | stopStmt | skipStmt | txStmt | parallelStmt                   (* S-174 *)
ifStmt         = 'if' conditionExpr NEWLINE statement*
                 ( 'otherwise' ','? 'if' conditionExpr NEWLINE statement* )*
                 ( 'otherwise' NEWLINE statement* )?
                 endMarker                                                      (* S-386, S-388 *)
matchExpr      = 'match' expr 'against' ':' NEWLINE
                 ( caseClause )+ endMarker                                      (* S-395, S-398 *)
caseClause     = 'when' pattern NEWLINE statement*
               | 'otherwise' NEWLINE statement*
pattern        = literal | ⟨NAME⟩ | ( 'a' | 'an' ) typeExpr | 'nothing'         (* S-396 *)
iterationStmt  = 'for' 'each' ⟨NAME⟩ ( 'at' 'position' ⟨NAME⟩ )? 'in' expr
                 ( ',' 'called' ⟨NAME⟩ )? ( 'in' 'parallel' )? NEWLINE
                 statement* endMarker                                          (* S-409, S-416, S-420 *)
               | 'repeat' expr 'times' NEWLINE statement* endMarker             (* S-412 *)
               | 'while' conditionExpr NEWLINE statement* endMarker             (* S-413 *)
               | 'repeat' 'until' conditionExpr NEWLINE statement* endMarker    (* S-413 *)
tryStmt        = 'try' 'to' actionStmt statement* endMarker                     (* S-309, S-310 *)
               | 'try' NEWLINE statement* endMarker
returnStmt     = 'return' expr? '.'? NEWLINE                                    (* S-402 *)
stopStmt       = 'stop' 'the' ⟨NAME⟩ '.'? NEWLINE                               (* S-403 *)
skipStmt       = 'skip' 'to' 'the' 'next' ⟨NAME⟩ '.'? NEWLINE                   (* S-415 *)
txStmt         = 'begin' 'a' 'transaction' NEWLINE statement* endMarker         (* S-572 *)
               | 'abort' 'the' 'transaction' '.'? NEWLINE                       (* S-573 *)
parallelStmt   = 'in' 'parallel' NEWLINE statement* endMarker                   (* S-601 *)
endMarker      = 'the' structure 'ends' '.'? NEWLINE                            (* S-192 *)
structure      = 'task' | 'rule' | 'event' | 'module' | 'type' | 'condition'
               | 'iteration' | 'attempt' | 'transaction' | 'block'

(* ---- action (category 6) ---- *)
actionStmt     = invocation | creation | mutation | deletion | effectAction
               | validation | collectionAction | clockAction | taskControl | retryStmt

invocation     = 'run' ( 'the' 'task' )? ⟨NAME⟩ ( 'from' ⟨NAME⟩ )? ( 'with' argList )? '.'? NEWLINE   (* S-294, S-629 *)
argList        = arg ( ( ',' | 'and' | NEWLINE ) arg )*                        (* S-296 *)
arg            = ⟨NAME⟩ ':' expr            (* named *)
               | expr                       (* positional *)
creation       = 'create' 'a' 'new' ⟨NAME⟩ ( 'named' ⟨NAME⟩ )?
                 ( 'with' field ( 'and' field )* )? '.'? NEWLINE               (* S-245 *)
               | 'create' 'a' 'collection' 'containing' expr
                 'for' 'each' ⟨NAME⟩ 'in' postfix '.'? NEWLINE                 (* S-343 *)
field          = ⟨NAME⟩ ':' expr
deletion       = 'delete' ⟨NAME⟩ '.'? NEWLINE                                   (* S-248 *)
mutation       = 'add' expr 'to' ⟨NAME⟩ '.'? NEWLINE                            (* S-361 *)
               | 'insert' expr 'at' 'position' expr 'of' ⟨NAME⟩ '.'? NEWLINE
               | 'remove' expr 'from' ⟨NAME⟩ '.'? NEWLINE
               | 'remove' 'every' ⟨NAME⟩ 'in' ⟨NAME⟩ 'that' predicate '.'? NEWLINE
               | 'replace' replaceTarget 'in' ⟨NAME⟩ 'with' expr '.'? NEWLINE
               | 'clear' ⟨NAME⟩ '.'? NEWLINE
replaceTarget  = 'the' 'first' ⟨NAME⟩
               | 'the' 'element' 'at' 'position' expr
               | 'every' ⟨NAME⟩ 'that' predicate                                (* S-364 *)
               | target
effectAction   = notification | raiseStmt | channelSend | channelReceive
               | openStmt | closeStmt                                           (* S-482, S-605, S-618 *)
notification   = 'send' 'a' 'notification' 'to' ⟨NAME⟩ ( 'with' expr )? '.'? NEWLINE
raiseStmt      = 'raise' ( 'the' )? ⟨NAME⟩ ( 'with' expr ( 'and' expr )* )? '.'? NEWLINE
channelSend    = 'send' expr 'to' ⟨NAME⟩ '.'? NEWLINE
channelReceive = 'receive' 'from' ⟨NAME⟩ '.'? NEWLINE
openStmt       = 'open' ⟨NAME⟩ '.'? NEWLINE
closeStmt      = 'close' ⟨NAME⟩ '.'? NEWLINE
validation     = 'validate' expr 'as' typeExpr '.'? NEWLINE                     (* S-536 *)
collectionAction
               = applyStmt | sortStmt | combineStmt | flattenStmt | groupStmt
               | partitionStmt | materializeStmt
applyStmt      = 'apply' ⟨NAME⟩ 'to' 'each' ⟨NAME⟩ 'in' postfix '.'? NEWLINE    (* S-343 *)
sortStmt       = 'sort' postfix
                 ( 'from' ( 'lowest' | 'highest' ) 'to' ( 'lowest' | 'highest' ) )?
                 ( 'by' expr )? '.'? NEWLINE                                    (* S-346 *)
combineStmt    = 'combine' postfix 'and' postfix '.'? NEWLINE                   (* S-348 *)
flattenStmt    = 'flatten' postfix '.'? NEWLINE                                 (* S-349 *)
groupStmt      = 'group' postfix 'by' expr '.'? NEWLINE                         (* S-350 *)
partitionStmt  = 'partition' postfix 'by' conditionPhrase '.'? NEWLINE          (* S-351 *)
materializeStmt= 'materialize' expr 'as' 'a' 'collection' '.'? NEWLINE          (* S-376 *)
clockAction    = advanceStmt | timerStmt | waitStmt
advanceStmt    = 'advance' ⟨NAME⟩ 'by' expr '.'? NEWLINE                        (* S-511 *)
timerStmt      = 'start' 'a' 'timer' 'for' expr ',' 'called' ⟨NAME⟩ '.'? NEWLINE (* S-518 *)
waitStmt       = 'wait' 'for' ⟨NAME⟩ '.'? NEWLINE                               (* S-518 *)
taskControl    = cancelStmt
cancelStmt     = 'cancel' 'the' 'task' ⟨NAME⟩ '.'? NEWLINE                      (* S-321 *)
retryStmt      = 'retry' expr 'times'
                 ( ',' 'waiting' expr ( 'between' 'attempts' )? )? '.'? NEWLINE (* S-489, S-567 *)

(* ---- directive (category 7) ---- *)
directive      = exportDirective | cacheDirective | evaluateDirective
               | clockDirective | cacheExpiryDirective                          (* S-225, closed *)
exportDirective      = 'export' exportTarget '.'? NEWLINE                       (* S-225, S-627 *)
cacheDirective       = 'the' 'result' 'may' 'be' 'cached' '.'? NEWLINE          (* S-313 *)
evaluateDirective    = 'evaluate' ( 'before' 'commit' | 'on' 'change' | 'on' 'demand' ) '.'? NEWLINE
clockDirective       = 'use' 'the' 'clock' ⟨NAME⟩ '.'? NEWLINE                  (* S-512 *)
cacheExpiryDirective = 'the' 'cached' 'result' 'expires' 'after' expr '.'? NEWLINE   (* S-315 *)
```

**Statement notes.**

1. `endMarker` is required for every control construct (S-392, S-417, S-542) and optional for declaration
   bodies (S-191). It is a closure, not a statement; that is why `statement` does not contain it. A marker at a
   position where no structure is open is still parsed (`topDecl`) so that the semantic layer can report
   `MisplacedEndMarker` (S-192) rather than `UnclassifiableStatement`.
2. `otherwise` is a continuation of the nearest open `if` (S-387); it is not a statement that can start a block.
3. `try` requires at least one `if the attempt fails` branch inside it (S-310). The grammar accepts the block
   without one; the requirement is semantic.
4. `arg` is `⟨NAME⟩ ':' expr` only when the words before `:` resolve to a declared parameter; the two forms are
   distinguished by the presence of `:` and are therefore unambiguous (S-296, S-297). The rule of S-297 — a
   separator never immediately precedes a named argument's parameter name — is what keeps `and` from being read
   as a logical operator there.
5. `stop`/`skip` name their target, so nesting is never ambiguous (S-403, S-416).
6. Deliberately, the eight categories of S-174 are exactly the eight category-level alternatives of `statement`
   and `topStatement` (`declaration`, `transition`, `binding`, `fact`, `queryStmt`, `actionStmt`, `directive`,
   `controlStmt`). No other category exists: an end marker and a description block are closers of those
   categories, not categories of their own.
7. `expectStmt` is a clause of a test declaration (S-649), not a statement; it is accordingly reachable only
   from `testDecl`. S-174 leaves it unclassified; that is recorded as an open issue in the closure report.
8. `retryStmt` is classified under Action because it causes the repeated performance of an attempt; S-174 does
   not name a head for it. The assignment is recorded in the closure report.
9. `openStmt` and `closeStmt` take a declared handle name (S-618). `close` follows the form S-618 states;
   `open` has no canonical form beyond the head table, which is recorded as an open issue.
10. `matchExpr` is one construct with two uses (S-395 as a statement, S-398 as a value). It is the single
    production for the surface `Match …`, so no line has two derivations.

## 5. Expressions

The ladder below is the S-448 precedence table in grammar form; level 6 is non-associative.

```
expr        = condExpr
condExpr    = orExpr ( 'if' orExpr ','? 'otherwise' condExpr )?            (* right assoc *)
orExpr      = andExpr ( 'or' andExpr )*
andExpr     = notExpr ( 'and' notExpr )*
notExpr     = 'not' notExpr | cmpExpr
cmpExpr     = addExpr ( cmpOp addExpr )?                                   (* non-assoc, S-450 *)
            | addExpr 'is' 'in' addExpr                                    (* membership, S-341 *)
            | addExpr 'is' 'not' 'in' addExpr
            | addExpr 'is' 'between' addExpr 'and' addExpr                 (* S-440, S-451 *)
cmpOp       = 'is' 'equal' 'to' | 'is' 'not' 'equal' 'to'
            | 'is' 'greater' 'than' | 'is' 'less' 'than'
            | 'is' 'at' 'least' | 'is' 'at' 'most'
            | 'is' 'the' 'same' 'as' | 'is' 'not' 'the' 'same' 'as'
            | 'is' 'a' typeExpr
            | 'is' ( 'present' | 'missing' | 'nothing' )
            | 'is' ruleStatusLit                                    (* S-471, S-472 *)
addExpr     = mulExpr ( ( 'plus' | 'minus' | 'followed' 'by' | '+' | '-' ) mulExpr )*
mulExpr     = unaryExpr ( ( 'multiplied' 'by' | 'divided' 'by' | '*' | '/' ) unaryExpr )*
unaryExpr   = ( '-' | 'negative' ) unaryExpr | postfix
postfix     = primary ( ',' 'or' 'nothing' | 'converted' 'to' typeExpr )*
primary     = literal
            | ⟨NAME⟩
            | ⟨NAME⟩ '''s' ⟨NAME⟩
            | 'the' ⟨NAME⟩
            | 'the' ⟨NAME⟩ 'of' postfix
            | '(' expr ')'
            | aggregateExpr
            | collectionExpr
            | queryExpr
            | matchExpr
            | attemptExpr
            | timeExpr
            | qualifiedRef
            | 'a' 'copy' 'of' postfix

literal     = intLit | decLit | textLit | boolLit | nullLit | quantityLit
            | dateLit | timeLit | instantLit | collectionLit
            | ruleStatusLit

ruleStatusLit = 'holds' | 'violated' | 'not evaluated'      (* S-471 *)

attemptExpr  = 'the' ( 'result' | 'error' ) 'of' 'the' ( 'attempt' | 'task' )   (* S-300, S-309 *)
timeExpr     = 'the' 'current' 'instant'                                        (* S-509 *)
             | 'the' 'date' 'of' postfix 'in' 'the' zoneName 'zone'             (* S-503 *)
             | 'the' 'time' 'of' postfix 'in' 'the' zoneName 'zone'
qualifiedRef = 'the' ( 'task' | 'constant' | 'rule' | 'event' | 'type' )
               ⟨NAME⟩ 'from' ⟨NAME⟩                                             (* S-629 *)

aggregateExpr = 'the' ( 'count' | 'total' | 'average' | 'minimum' | 'maximum' ) 'of' postfix
              | ( 'any' | 'all' ) predicate 'in' postfix
              | 'the' 'quotient' 'of' addExpr 'and' addExpr
              | 'the' 'remainder' 'of' addExpr 'divided' 'by' addExpr
              | ('the' 'first' | 'the' 'last') addExpr 'of' postfix
              | ('the' 'first' | 'the' 'last') 'element' 'of' postfix
              | 'the' 'element' 'at' 'position' addExpr 'of' postfix
              | 'the' 'elements' 'of' postfix 'from' 'position' addExpr 'to' addExpr
              | 'the' 'distinct' 'elements' 'of' postfix

collectionExpr
              = 'the' 'union' 'of' postfix 'and' postfix                       (* S-352 *)
              | 'the' 'elements' 'common' 'to' postfix 'and' postfix
              | 'the' 'elements' 'of' postfix 'that' 'are' 'not' 'in' postfix
              | 'the' 'range' 'from' addExpr 'to' addExpr ( 'by' addExpr )?     (* S-367 *)
              | 'an' 'infinite' 'collection' 'beginning' 'at' expr
                ( ',' 'increasing' 'by' expr )?                                 (* S-377 *)
              | 'a' 'lazy' 'collection' 'containing' elementPredicate           (* S-371 *)

queryExpr   = 'find' ( 'all' | 'the' 'first' | 'any' | 'none' ) ⟨NAME⟩ 'whose' elementPredicate
            | 'the' ⟨NAME⟩ ( 'that' | 'which' | 'who' ) elementPredicate
            | 'the' ⟨NAME⟩ 'whose' ⟨NAME⟩ ( 'is' | 'are' ) cmpRhs
            | 'the' ⟨NAME⟩ 'of' 'each' 'of' postfix

(* An element predicate refers to the current element as 'it' (S-555). *)
elementPredicate = expr
                 | ( 'is' | 'are' ) cmpRhs
                 | ( 'has' | 'have' ) ⟨NAME⟩ cmpOp addExpr
cmpRhs      = ( 'equal' 'to' | 'not' 'equal' 'to' ) addExpr
            | ( 'greater' 'than' | 'less' 'than' ) addExpr
            | ( 'at' 'least' | 'at' 'most' ) addExpr
            | 'between' addExpr 'and' addExpr
            | 'in' addExpr
            | 'present' | 'missing' | 'nothing'
            | addExpr                                   (* a plain value, S-336, S-428 *)

(* A condition position accepts the attempt tests of S-309, S-569 as well as an
   ordinary Boolean expression. *)
conditionExpr = attemptTest | expr
attemptTest = 'the' 'attempt' ( 'fails' ( 'with' ( 'a' | 'an' ) typeExpr )?       (* S-565 *)
                              | 'was' 'cancelled' )                              (* S-569 *)

predicate   = expr                                  (* must have type Boolean, S-391 *)
            | ( 'be' | 'exist' ) 'in' postfix        (* entity membership, S-459 *)
```

**Expression notes.**

1. `'is' 'between' addExpr 'and' addExpr` consumes the first `and`; a following `and` is the logical operator
   (S-451).
2. `-` is a literal sign only in operand position with no intervening space (Lexical note 4); otherwise it is
   the subtraction operator.
3. `'the' ⟨NAME⟩ 'of' postfix` is the property-access variant of `⟨NAME⟩'s ⟨NAME⟩` (S-207).
4. `'is' 'a' typeExpr` in expression position is the kind test (S-237), never an entity declaration; the
   declaration form occurs only at statement start with a name subject (S-202).
5. `, or nothing` has postfix precedence, so `the average of C, or nothing` parses as
   `(the average of C), or nothing` (S-358).
6. `'the' ⟨NAME⟩` is a definite reference to a declared name (`the scores`, `the student`). Where a line could
   also start an aggregate (`the average of C`) the longer aggregate production wins, so `the average of C` is
   always an aggregate and a name literally called `average` must be referenced without the article.
7. `cmpRhs` accepts a plain value (`the ⟨NAME⟩ whose ⟨NAME⟩ is ⟨value⟩`, S-336). In that one position a bare
   `present`, `missing`, or `nothing` is the presence test, not a name reference; a declared name with that
   spelling is written with `the`. This is the S-673 disambiguation rule for that collision, stated rather than
   left to a guess.
8. `conditionExpr` exists so that `If the attempt fails`, `If the attempt fails with an ⟨Error⟩` and
   `If the attempt was cancelled` (S-309, S-565, S-569) are derivable without widening `expr`. An attempt test
   is not a value and may not appear outside a condition position.
9. `timeExpr` and `qualifiedRef` cover the two value forms the specification states literally: a zoned calendar
   conversion (S-503) and a module-qualified foreign declaration (S-629).
10. Pronouns (S-551) are resolved semantically; they are not yet a production of `primary`. That gap is recorded
    in the closure report.
11. `is in`, `is not in`, and `is between … and …` take two operands, so they are alternatives of `cmpExpr`
    rather than of `cmpOp`. Written inside `cmpOp` they made their own canonical forms underivable
    (`x is between 1 and 10` left the final `addExpr` of `cmpExpr` unfilled). The precedence table (S-448) is
    unchanged: every form remains at level 6 and non-associative.

## 6. Closed word sets

These sets are exhaustive; each is normative and each has a test.

| Set | Members |
|---|---|
| Reserved heads (S-156) | `Type` `Entity` `Task` `Rule` `Event` `Module` `If` `Otherwise` `For` `Repeat` `While` `Until` `Try` `Return` `Run` `Store` `Set` `Add` `Remove` `Replace` `Create` `Delete` `Raise` `Export` `Uses` `Effects` `Results` `Trigger` |
| Continuation openers (S-146) | `and` `or` `beginning` `starting` `increasing` `decreasing` `sorted` `ordered` `which` `whose` `where` `containing` `including` `excluding` `unless` `by` `from` |
| End-marker nouns (S-192) | `task` `rule` `event` `module` `type` `condition` `iteration` `attempt` `transaction` `block` |
| Unit words (S-179) | `millimetres` `centimetres` `metres` `kilometres` `milligrams` `grams` `kilograms` `seconds` `minutes` `hours` `days` `weeks` `months` `years` `degrees` `celsius` `fahrenheit` `radians` `%` |
| Effect categories (S-584) | `file access` `network access` `database access` `process execution` `device access` `state modification` `notifications` `external events` `time` `secret access` |
| Effect operations (S-585) | `read` `create` `write` `delete` `list` `send` `receive` `execute` `connect` `open` `acquire` |
| Cardinality words (S-209, S-330) | `one` `one or no` `many` `at least one` `at most one` `exactly` `at least` `at most` `between` `no more than` |
| Pronoun set (S-551) | `it` `its` `they` `them` `their` `he` `him` `his` `she` `her` `hers` |
| Modifiers (S-224) | `which may change` `may be omitted` `may be empty` `by default` `may be cached` `in parallel` `lazy` `which is the identity key` `which is ordered` |

## 7. Parser behaviour

**Algorithm.** For each logical line: (1) lex and normalize terminators; (2) apply the variant registry
(tier 2) to produce canonical tokens; (3) dispatch on the head word; (4) parse the selected production; (5) if
the line cannot reduce, take a continuation per S-142 and repeat from the previous step; (6) if two reductions
are possible at a newline, the terminating one wins (S-142), and if that leads to a later failure the program is
rejected rather than re-parsed with the other reading (S-143).

**Name matching.** Names are matched by S-154: the longest sequence the grammar permits that resolves to a
declared symbol. A tie is `AmbiguousName`; no frequency or context heuristic is applied.

**Stated disambiguation rules (S-673).** The grammar is unambiguous by construction except at the collisions
that natural-language surface makes unavoidable. Each such collision is resolved by one rule, applied before
any parse is committed:

| Collision | Rule | Trace |
|---|---|---|
| A line starts with `A`/`An` | It is `aliasDecl` or `typeDecl`; `entityDecl` never takes a subject beginning with an article. | S-189, S-190 |
| `The ⟨NAME⟩ is X.` | One declaration production. During declaration discovery X is fixed as a type (typed declaration, S-221) when it names a declared or built-in type, and as a value otherwise (inferred declaration, S-220). The grammar does not choose by wording. | S-220, S-221, S-154 |
| A case pattern `a`/`an` X | It is a type test, not a name beginning with an article. | S-396 |
| `The input is …` / `The input includes:` inside a task body | Parameter section, not `varDecl`. | S-279 |
| `The result is …` inside a task body | Result section, not `varDecl`. | S-280 |
| `The result may be cached.` | Directive, never a declaration. | S-225, S-313 |
| `Store all …` | Filtering binding; a name beginning with `all` is referenced without it. | S-339 |
| A leading `the` before a name | It is the definite article, not part of the name, unless the name was declared with it (S-155); `the ⟨NAME⟩` therefore never also matches as a name beginning with `the`. | S-152, S-155, S-207 |
| A word that could continue a clause (`with`, `from`, `and`, `at`, `by`, `named`, `called`) after a name | The name is the longest prefix that resolves to a declared symbol; otherwise the word begins the next clause. | S-154 |
| `the ⟨NAME⟩` where a longer aggregate/set/query production matches | The longer production wins (existing note 6). | S-354, S-673 |
| `present` / `missing` / `nothing` after a comparison head | Presence test, not a name reference (expression note 7). | S-287, S-673 |
| A line begins with `find` or `match` | Query statement / control statement by head; the same surface in value position is `queryExpr` / `matchExpr`. | S-190, S-428, S-433 |
| An end marker in a block | It closes the innermost open structure; it is never a statement. | S-192, S-392 |

No other rule exists. A line for which two rules above both apply is a defect in this table, not a licence to
guess (S-674).

**Rejections.** The parser rejects with the listed code:

| Situation | Code |
|---|---|
| No production matches the head | `UnclassifiableStatement` |
| Two productions match the head | `AmbiguousStatement` |
| A control construct is not closed | `UnclosedStructure` |
| An end marker names the wrong structure | `MisplacedEndMarker` |
| `otherwise` with no open conditional | `MisplacedOtherwise` |
| A name exceeds S-153 | `NameTooLong` |
| Two resolutions tie | `AmbiguousName` |
| A trailing `,` in a literal | `TrailingComma` |
| A text literal is unterminated | `UnterminatedText` |
| An escape is not in S-165 | `InvalidEscape` |
| A quantity uses an unknown unit | `UnknownUnit` |
| A description block appears where none is expected | `UnexpectedDescriptionBlock` |

**No recovery by guessing.** The parser never inserts a missing token, re-reads a line under a different head,
or falls back to a permissive mode. Recovery is limited to skipping one logical line so that further independent
errors can be reported (S-580).

**Tier boundary.** Text that matches no production and no variant is rejected. It is never passed to a model for
interpretation inside the compiler (S-671, S-679).

**Recorded, not repaired here.** This revision closes the grammar's structure: every nonterminal it mentions is
defined, the entry chain reaches `EOF`, and the eight statement categories have productions. It deliberately does
**not** repair the items listed as later-stage work in the specification's own audit, and it does not remove the
tier-2 forms that the canonical grammar still contains (`set`, `increase`/`decrease`, `either … or`, `List`,
`the ⟨property⟩ of ⟨name⟩`, the operator symbols, `run ⟨name⟩`, `, whose …`, and `find any`). Both groups,
together with every specification surface that cannot be derived, are enumerated and traced in
`../reports/Grammar_Closure_Report.md`; none is silently changed.



