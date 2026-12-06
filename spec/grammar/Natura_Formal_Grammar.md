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
- `⟦CONT⟧` is **not used by any production in this grammar**. Continuation is decided at the logical-line level
  by S-142 and S-145, not per production: a line continues when its accumulated tokens cannot yet form a complete
  statement, when it ends with an unclosed `(` `[` `{`, a trailing `,`, a `:` that opens a description block, a
  trailing binary operator, or when the next line begins with a continuation opener (S-146). The annotation
  exists for a future production whose continuation cannot be expressed that way. `tools/check_grammar.ps1`
  reports any production that carries it, and fails if one both carries it and ends in `NEWLINE`, which would
  contradict S-144.
- `zoneName` is an IANA time zone identifier (S-504); it is a single token, not a `⟨NAME⟩`.

**Status of this grammar.** Structural closure is established and checked mechanically by
`tools/check_grammar.ps1`: every nonterminal a production mentions is defined, every production is reachable
from `program`, `program` reaches `EOF`, and each of the eight S-174 categories has a production.

The Deterministic Parsing audit adds a second, still partial, layer. `tools/analyze_grammar.ps1` establishes
mechanically that the grammar has **no left recursion and no unit-production cycle**, and enumerates every
FIRST-set overlap between alternatives. Each overlap is resolved by exactly one rule in §7.1, keyed by
production. Operator precedence and associativity are stated for expressions (S-448, S-449, S-450, S-451) and
for type expressions (§2, §7.2).

This grammar does **not** claim S-673. FIRST-set analysis is necessary but not sufficient for a single
derivation, and no parser has been built or run. What is established is: no left recursion, no unit cycle, every
known overlap resolved by a stated rule, and every example still derivable. What is not established: that no
unseen overlap exists, that the stated rules are sufficient for every token sequence, and that any implementation
follows them. **S-673 remains in force unchanged (S-691).**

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
4. `-` is part of a numeric literal only when it directly precedes a digit and the position is a
   *numeric-literal position* — an expression operand position or the count slot of `retryClause`
   (S-452, S-706); otherwise it is the subtraction operator. There is one numeric-literal grammar; a
   numeric-literal position does not create a second one.
5. `_` separators may not be adjacent and may not end a literal; violations are `InvalidNumber`.

## 2. Types

```
(* A type expression is a union of atom types. The layer exists so that `or`
   has one reading: it is left-associative and looser than `optional`. Before
   this layering `typeExpr = typeExpr 'or' typeExpr` was directly left-recursive
   and `A or B or C` had two derivations (audit item A-01). *)
typeExpr       = atomType ( 'or' atomType )*                     (* union, S-524; left assoc *)
               | 'either' atomType 'or' atomType ( 'or' atomType )*

atomType       = simpleType
               | compoundType
               | ( 'a' | 'an' ) ( simpleType | compoundType )   (* S-189, S-329 *)
               | 'an' 'optional' atomType                       (* S-523; binds tighter than `or` *)
               | 'optional' atomType                            (* S-329 element form *)
               | '(' typeExpr ')'                               (* explicit grouping, S-449 *)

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

collectionType = ( 'collection' | 'Set' | 'lazy collection' | 'infinite collection' )
                 'of' typeExpr cardinalityClause? elementConstraint?   (* `optional T` is an atomType, S-329, S-523 *)
cardinalityClause = 'containing' ( 'exactly' intLit 'elements'
                                 | 'at least' intLit 'elements'
                                 | 'at most' intLit 'elements'
                                 | 'between' intLit 'and' intLit 'elements'
                                 | 'one or more elements' | 'no more than' intLit 'elements' )
elementConstraint = ( 'between' bound 'and' bound | 'which is' constraint )
constraint     = 'positive' | 'non-negative' | 'non-empty' | 'between' bound 'and' bound
               | 'at least' bound | 'at most' bound | 'matching' textLit
bound          = addExpr                                        (* S-451: a logical `and` in a bound needs parentheses *)
```

The article is carried once, by `atomType`; `simpleType` and `compoundType` are article-free so that
`an Integer`, `a Text`, `a shared Integer`, `a collection of Integers` and `an optional Integer` each have one
derivation. **Type-expression precedence** (S-449, S-524): `optional` binds tighter than `or`; `or` is
left-associative, so `A or B or C` is `(A or B) or C`; `either` is a prefix spelling of the same union and does
not nest, so `either A or B or C` is the union `{A, B, C}`; a parenthesised type expression overrides. A union
target must be parenthesised where a surrounding production could read the `or` differently (§7).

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
keyMember      = ( 'a' | 'an' ) ⟨NAME⟩ ( ',' 'which' 'is' typeExpr )?
                 ',' 'which' 'is' 'the' 'identity' 'key' NEWLINE                (* S-236 *)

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
testDecl       = 'test' ':' ⟨NAME⟩ NEWLINE ( expectClause | statement )* endMarker?   (* S-649, S-692 *)
expectClause   = 'expect' expr ','? 'otherwise' expr '.'? NEWLINE              (* S-649, S-693 *)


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
               | ( 'has' | 'have' ) genericRef ( cmpOp addExpr | cmpRhs | 'equal' 'to' addExpr )
               | ( 'exist' | 'exists' ) 'in' postfix
aggregate      = 'count' | 'total' | 'average' | 'minimum' | 'maximum'         (* S-356, closed *)
ruleRef        = 'this' 'rule' 'also' 'requires' ⟨NAME⟩ '.'? NEWLINE           (* S-463 *)

(* ---- event ---- *)
eventDecl      = 'event' ':' ⟨NAME⟩ NEWLINE trigger
                 ( effectsSection | statement )* endMarker?                    (* S-216, S-479; no retry, S-489 withdrawn *)
trigger        = occurrenceTrigger | changeTrigger | scheduleTrigger           (* S-480, exactly three kinds *)
occurrenceTrigger
               = 'whenever' ⟨NAME⟩ 'is' 'raised' payloadClause? '.'? NEWLINE
changeTrigger  = 'whenever' genericRef '''s' ⟨NAME⟩
                 ( 'changes' | 'change' | 'becomes' expr ) payloadClause? '.'? NEWLINE
               | 'whenever' genericRef
                 ( 'changes' | 'change' | 'becomes' expr ) payloadClause? '.'? NEWLINE
scheduleTrigger
               = 'every' recurrence '.'? NEWLINE
               | 'at' expr '.'? NEWLINE
payloadClause  = ',' 'carrying' nameRef ( 'and' nameRef )*                    (* S-484 *)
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
               | 'the' ⟨NAME⟩ 'are' expr '.'? NEWLINE                           (* S-220; same declaration, plural subject *)
               | 'the' ⟨NAME⟩ 'is' typeExpr ',' 'initially' expr '.'? NEWLINE
               | 'the' ⟨NAME⟩ 'are' typeExpr ',' 'initially' expr '.'? NEWLINE
               | 'the' ⟨NAME⟩ 'is' typeExpr '.'? NEWLINE
               | 'the' ⟨NAME⟩ 'are' typeExpr '.'? NEWLINE
```

## 4. Statements

A logical line that is not a declaration begins with a **statement head**. The head determines the production;
head-level collisions are exactly the ones §7 resolves, and no line is dispatched by a second head (S-190).

| Head | Production | Category |
|---|---|---|
| `A … is a … with:` | `typeDecl` | declaration |
| `⟨NAME⟩ is a ⟨Type⟩` | `entityDecl` | declaration |
| `A ⟨NAME⟩ is ⟨type⟩` | `aliasDecl` | declaration |
| `Task:` / `Rule:` / `Event:` / `Test:` | `taskDecl` / `ruleDecl` / `eventDecl` / `testDecl` | declaration |
| `The ⟨NAME⟩ is a constant …` | `constantDecl` | declaration |
| `The ⟨NAME⟩ is …` / `The ⟨NAME⟩ are …` | `varDecl` | declaration |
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
| `send …` / `raise ⟨NAME⟩ …` / `close …` / `receive …` | `effectAction` | action |
| `validate expr as ⟨Type⟩` | `validation` | action |
| `apply`/`sort`/`combine`/`flatten`/`group`/`partition`/`materialize …` | `collectionAction` | action |
| `advance …` / `start a timer …` / `wait for …` | `clockAction` | action |
| `cancel the task ⟨NAME⟩` | `taskControl` | action |
| `export …` / `evaluate …` / `the result may be cached` / `use the clock …` / `the cached result expires after …` | `directive` | directive |
| `if …` / `otherwise …` / `match …` / `for each …` / `repeat …` / `while …` / `until …` / `try …` / `return …` / `stop …` / `skip …` / `begin a transaction` / `abort the transaction` / `in parallel` | `controlStmt` | control flow |
| `the ⟨structure⟩ ends` | `endMarker` | control flow (closure only; not a statement) |

The two lines below are **clauses, not statements** (S-692). A clause has no S-174 category, is never subject
to S-175 or S-176, creates no scope, and is legal only inside the construct that owns it; anywhere else it is
`MisplacedClause` (S-702). `Use` (S-695) was withdrawn in 0.5.1; no `useClause` production exists.

| Head | Production | Owner | Rule |
|---|---|---|---|
| `Expect …` | `expectClause` | `testDecl` | S-649, S-693 |
| `Retry …` | `retryClause` | `tryStmt` (immediately after the attempted action) | S-567, S-694 |

```
(* ---- transition (category 2) ---- *)
transition     = target 'becomes' expr '.'? NEWLINE                            (* S-259 *)
               | 'set' target 'to' expr '.'? NEWLINE                            (* S-259, V-005 *)
               | ( 'increase' | 'decrease' ) target 'by' expr '.'? NEWLINE      (* S-262, V-003/V-004 *)
target         = ( 'the' )? ⟨NAME⟩ ( '''s' ⟨NAME⟩ )?                           (* S-207 *)
nameRef        = ( 'the' )? ⟨NAME⟩                        (* S-155, S-207; a leading 'the' is the article, §7 *)
genericRef     = ( 'a' | 'an' | 'the' )? ⟨NAME⟩           (* S-459, S-480; generic or definite subject *)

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
ifStmt         = 'if' expr NEWLINE statement*
                 ( 'otherwise' ','? 'if' expr NEWLINE statement* )*
                 ( 'otherwise' NEWLINE statement* )?
                 endMarker                                                      (* S-386, S-388 *)
               | 'if' attemptTest NEWLINE statement*
                 ( 'otherwise' ','? 'if' attemptTest NEWLINE statement* )*
                 ( 'otherwise' NEWLINE statement* )?
                 endMarker                                    (* S-309, S-565, S-566; no Use, S-695 *)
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
tryStmt        = 'try' 'to' actionStmt retryClause? statement* endMarker        (* S-309, S-310, S-567, S-696 *)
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
               | validation | collectionAction | clockAction | taskControl

invocation     = 'run' ( 'the' 'task' )? ⟨NAME⟩ ( 'from' ⟨NAME⟩ )? ( 'with' argList )? '.'? NEWLINE   (* S-294, S-629 *)
argList        = arg ( ( ',' | 'and' | NEWLINE ) arg )*                        (* S-296 *)
arg            = ⟨NAME⟩ ':' expr            (* named *)
               | expr                       (* positional *)
creation       = 'create' 'a' 'new' ⟨NAME⟩ ( 'named' nameRef )?
                 ( 'with' field ( 'and' field )* )? '.'? NEWLINE               (* S-245 *)
               | 'create' 'a' 'collection' 'containing' expr
                 'for' 'each' ⟨NAME⟩ 'in' postfix '.'? NEWLINE                 (* S-343 *)
field          = ⟨NAME⟩ ':' expr
deletion       = 'delete' nameRef '.'? NEWLINE                                  (* S-248 *)
mutation       = 'add' expr 'to' nameRef '.'? NEWLINE                           (* S-361 *)
               | 'insert' expr 'at' 'position' expr 'of' nameRef '.'? NEWLINE
               | 'remove' expr 'from' nameRef '.'? NEWLINE
               | 'remove' 'every' ⟨NAME⟩ 'in' nameRef 'that' predicate '.'? NEWLINE
               | 'replace' replaceTarget 'in' nameRef 'with' expr '.'? NEWLINE
               | 'clear' nameRef '.'? NEWLINE
replaceTarget  = 'the' 'first' ⟨NAME⟩
               | 'the' 'element' 'at' 'position' expr
               | 'every' ⟨NAME⟩ 'that' predicate                                (* S-364 *)
               | target
effectAction   = notification | raiseStmt | channelSend | channelReceive | closeStmt  (* S-482, S-605, S-618 *)
notification   = 'send' 'a' 'notification' 'to' nameRef ( 'with' expr )? '.'? NEWLINE
raiseStmt      = 'raise' ( 'the' )? ⟨NAME⟩ ( 'with' expr ( 'and' expr )* )? '.'? NEWLINE
channelSend    = 'send' expr 'to' nameRef '.'? NEWLINE
channelReceive = 'receive' 'from' nameRef '.'? NEWLINE
closeStmt      = 'close' nameRef '.'? NEWLINE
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
advanceStmt    = 'advance' nameRef 'by' expr '.'? NEWLINE                       (* S-511 *)
timerStmt      = 'start' 'a' 'timer' 'for' expr ',' 'called' ⟨NAME⟩ '.'? NEWLINE (* S-518 *)
waitStmt       = 'wait' 'for' ⟨NAME⟩ '.'? NEWLINE                               (* S-518 *)
taskControl    = cancelStmt
cancelStmt     = 'cancel' 'the' 'task' ⟨NAME⟩ '.'? NEWLINE                      (* S-321 *)

(* ---- clauses (S-692) ----
   A clause is not a statement: it has no S-174 category and is reachable only
   from the construct that owns it. `Use` was withdrawn in 0.5.1 (S-695). *)
retryClause    = 'retry' intLit 'times'
                 ( ',' 'waiting' expr ( 'between' 'attempts' )? )? '.'? NEWLINE  (* S-567, S-694, S-697, S-701, S-706 *)

(* ---- directive (category 7) ---- *)
directive      = exportDirective | cacheDirective | evaluateDirective
               | clockDirective | cacheExpiryDirective                          (* S-225, closed *)
exportDirective      = 'export' exportTarget '.'? NEWLINE                       (* S-225, S-627 *)
cacheDirective       = 'the' 'result' 'may' 'be' 'cached' '.'? NEWLINE          (* S-313 *)
evaluateDirective    = 'evaluate' ( 'before' 'commit' | 'on' 'change' | 'on' 'demand' ) '.'? NEWLINE
clockDirective       = 'use' 'the' 'clock' nameRef '.'? NEWLINE                  (* S-512 *)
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
6. `nameRef` and `genericRef` exist so that the definite article used in the examples — `Add X to the student
   records.`, `Send a notification to the teacher.`, `Use the clock the test clock.` — is parsed by the grammar
   rather than rejected. §7's stated rule already fixes the reading: a leading `the` is the article, never part
   of the name, unless the name was declared with it (S-155). `genericRef` additionally accepts `a`/`an`, only in
   the two slots where a generic subject is the intended reading: after `have`/`has` (S-459) and as the subject
   of a change trigger (S-480, S-484). All three articles are contextual words (S-157) and none is a reserved
   head (S-156).
7. `varDecl` accepts `are` as a plural subject form of the same declaration (S-220). It declares exactly what
   `is` declares; the choice is stylistic and no rule depends on it. No other production begins `the ⟨NAME⟩ are`,
   so the line has one derivation.
8. `keyMember` accepts the member's type before the identity-key phrase (S-236): `a student number, which is
   Text, which is the identity key`. `propertyMember` matches the same prefix and cannot consume the trailing
   `, which is the identity key`, so the whole line has one derivation (§7).
9. Deliberately, the eight categories of S-174 are exactly the eight category-level alternatives of `statement`
   and `topStatement` (`declaration`, `transition`, `binding`, `fact`, `queryStmt`, `actionStmt`, `directive`,
   `controlStmt`). No other category exists: an end marker and a description block are closers of those
   categories, and a body clause (S-692) is a clause of one of them — neither is a category of its own.
10. `Expect` and `Retry` are **clauses**, not statements (S-692, S-702). Each is reachable from exactly one owner
    and from nowhere else, so neither is a ninth statement category and neither is ever classified by S-175 or
    S-176. A clause where its owner is not open is `MisplacedClause`; a line beginning with a clause head is never
    `UnclassifiableStatement` unless its owner is open and the remainder does not derive (S-702).
11. `expectClause` belongs to `testDecl` (S-649, S-693). A test assertion is not a program line: it appears only
   inside a test declaration, it changes no program state, and its failure affects the test result only.
12. `retryClause` belongs to an attempt only: immediately after the attempted action of `tryStmt` (S-567, S-694).
   It declares a bounded policy, not an operation, so it is not classified as Action and S-174 names no `Retry`
   head. The count is `intLit`, because S-697 fixes it at entry, and the count slot is a numeric-literal position
   (S-706), so `-1` lexes as one `intLit` and a negative count is `NegativeRetry`. The `waiting` phrase is
   optional (S-701). A `Retry` after an event trigger is `MisplacedClause`: handler retry is withdrawn (S-489).
   `tryStmt` takes the line terminator of `actionStmt` and of `retryClause` as they are; it does not require a
   second one, so the first body statement may begin on the very next line (S-147).
13. `Use` has no production in 0.5.1 (S-695 withdrawn). `useClause` and `attemptBranch` were removed; a failure
    branch is `statement*`. A line beginning with `use` derives only as the clock directive `Use the clock
    ⟨NAME⟩.` (S-512); any other such line is `UnclassifiableStatement`.
14. `open` has no statement production. No rule states a form for opening a handle: S-618 defines releasing one
    with `Close ⟨handle⟩.`, and S-645 names `Open` as a standard-library operation, but 0.5 specifies no surface
    for library calls. The production was removed rather than kept without a rule; `open` remains an effect
    operation (S-585), which is a different position.
15. `matchExpr` is one construct with two uses (S-395 as a statement, S-398 as a value). It is the single
    production for the surface `Match …`, so no line has two derivations.
16. `retryClause` accepts any `expr` after `waiting`; the value must be an exact `Duration` (S-701). The type
    requirement is semantic so that the delay expression keeps one derivation. The optional phrase
    `between attempts` states the position the wait already has and adds no meaning (S-701).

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
            | 'is' 'a' atomType                                     (* kind test, S-237; no union *)
            | 'is' ( 'present' | 'missing' | 'nothing' )
            | 'is' ruleStatusLit                                    (* S-471, S-472 *)
addExpr     = mulExpr ( ( 'plus' | 'minus' | 'followed' 'by' | '+' | '-' ) mulExpr )*
mulExpr     = unaryExpr ( ( 'multiplied' 'by' | 'divided' 'by' | '*' | '/' ) unaryExpr )*
unaryExpr   = ( '-' | 'negative' ) unaryExpr | postfix
postfix     = primary ( ',' 'or' 'nothing' | 'converted' 'to' atomType )*   (* conversion target is an atom, S-530 *)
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

attemptExpr  = 'the' ( 'result' | 'error' ) 'of' 'the' 'attempt'               (* S-300, S-309, S-703 *)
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

(* A loop-condition position accepts the attempt tests of S-309, S-569 as well as
   an ordinary Boolean expression. The conditional's attempt branches are the
   attempt-test alternative of `ifStmt` (§4); a failure branch is `statement*`. *)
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
7. `cmpRhs` accepts a plain value (`the ⟨NAME⟩ whose ⟨NAME⟩ is ⟨value⟩`, S-336). In every position that accepts
   `cmpRhs` — `cmpRhs` itself, `conditionPhrase`, `elementPredicate`, `isStmt`, and `queryExpr` — a bare
   `present`, `missing`, or `nothing` is the presence/Null state test (S-287), not a name reference and not a
   null literal value; a declared name with that spelling is written with `the`, and a null literal comparison
   is written `is equal to nothing` (S-164). In a position that also accepts `expr` (`conditionPhrase`,
   `elementPredicate`), the independent `expr → literal → nullLit` reading of a bare `nothing` is excluded from
   the canonical parse relation (S-712). This is the Q-052 disambiguation rule (D-P28, Option C), stated rather
   than left to a guess.
8. `conditionExpr` keeps `While the attempt fails` and `Repeat until the attempt fails` derivable inside a
   `Try`, and `ifStmt` has a dedicated attempt-test alternative (§4) so that a failure branch can test the
   attempt. An attempt test is not a value and may not appear in operand position. `attemptExpr` names only the
   `attempt`: `the result of the attempt` and `the error of the attempt` are the two forms the rules define
   (S-309, S-703). `the result of the task` and `the error of the task` carry no attempt meaning — they match
   the ordinary property access `the ⟨NAME⟩ 'of' postfix` (S-207) and must resolve as such, so a program cannot
   use them to reach a task's result or error. A task's result is bound with `Store the result as ⟨name⟩`
   (S-300, S-429) and its error is reached through the failure branch of the `Try` that invoked it (S-564,
   S-703).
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
| Clause heads (S-702) | `Expect` (S-693) `Retry` (S-694). Context-qualified only: a head that begins a line outside its owner is `MisplacedClause`. Not reserved heads (S-156) and not contextual words (S-157); both of those lists are unchanged. |

## 7. Parser behaviour

**Algorithm.** For each logical line: (1) lex and normalize terminators; (2) apply the variant registry
(tier 2) to produce canonical tokens; (3) dispatch on the head word; (4) parse the selected production; (5) if
the line cannot reduce, take a continuation per S-142 and repeat from the previous step; (6) if two reductions
are possible at a newline, the terminating one wins (S-142), and if that leads to a later failure the program is
rejected rather than re-parsed with the other reading (S-143).

**Name matching.** Names are matched by S-154: the longest sequence the grammar permits that resolves to a
declared symbol. A tie is `AmbiguousName`; no frequency or context heuristic is applied.

**Stated disambiguation rules.** The grammar is structurally closed (§0), but closure is not determinism:
S-673 is not yet established for this revision. So that no collision is left to a guess, every collision that is
already known is resolved by one stated rule, applied before any parse is committed. These rules are the
mechanism S-673 requires; they are not evidence that the property already holds.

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
| `⟨article⟩? ⟨NAME⟩` in a `nameRef` slot, or `⟨article⟩? ⟨NAME⟩` with an indefinite article in a `genericRef` slot | The article is the article; the name is the words after it. A name literally beginning with an article word requires a declaration with that spelling, which S-155 forbids for `a` and `an` and allows for `the` only when declared so. | S-155, S-157, S-207, note 6 |
| `A student number, which is Text, which is the identity key` | `keyMember`, because only it consumes the identity-key tail; `propertyMember` matches the prefix and cannot consume it, so the full line has one derivation. | S-236, note 8 |
| `The ⟨NAME⟩ are …` | `varDecl`, the plural subject form of `The ⟨NAME⟩ is …`; no other production begins `the ⟨NAME⟩ are`. | S-220, note 7 |
| `present` / `missing` / `nothing` after a comparison head | Presence test, not a name reference (expression note 7). | S-287, S-673 |
| A line begins with `find` or `match` | Query statement / control statement by head; the same surface in value position is `queryExpr` / `matchExpr`. | S-190, S-428, S-433 |
| `If the attempt fails …` / `If the attempt was cancelled …` | The attempt-test alternative of `ifStmt`, never an ordinary condition; `the attempt` is the outcome of the enclosing `Try`, not a name. | S-309, S-565, S-569 |
| `Use the clock ⟨NAME⟩.` | The clock directive (S-512). `Use` is not a clause head and `useClause` does not exist (S-695); any other line beginning with `use` is `UnclassifiableStatement`. | S-512, S-695 |
| A line whose first word is `Expect` or `Retry` | A clause head (S-702). Inside its owner it derives as `expectClause` / `retryClause`; outside its owner it is `MisplacedClause`, never `UnclassifiableStatement` or `AmbiguousStatement`. | S-692, S-702 |
| An end marker in a block | It closes the innermost open structure; it is never a statement. | S-192, S-392 |

No other rule exists. A line for which two rules above both apply is a defect in this table, not a licence to
guess (S-674).

### 7.1 FIRST-overlap resolutions

`tools/analyze_grammar.ps1` computes FIRST sets for every alternative and reports every pair that shares a first
token. Those pairs are not defects by themselves: each is resolved by exactly one rule below, applied before a
parse is committed. The table is keyed by production and is derived from the analyzer's output, so a new
overlap that no rule covers is visible as a missing row.

| Production | Shared first tokens | Resolution | Lookahead |
|---|---|---|---|
| `cmpOp` | `is` (all 11 alternatives) | The operator is the longest listed spelling: after `is`, compare `not equal to` / `not the same as` before `equal to` / `the same as`; `at least`/`at most` before `a`; `present`/`missing`/`nothing` and a rule status are single words. No two listed spellings share a prefix that is itself a complete spelling. | 1–4 |
| `aggregateExpr` | `the` (9 alternatives) | The longer production wins (expression note 6): `the count of`, `the first … of`, `the elements of … from position` are matched before the shorter `the ⟨NAME⟩ of postfix`. A name that spells an aggregate head is referenced without the article. | 2–3 |
| `varDecl` | `the` (6 alternatives) | `The ⟨NAME⟩ is X` is one declaration. `, initially` makes it the typed form with an initial value; otherwise X is a type when it names a declared or built-in type and a value when it does not (S-220, S-221). `are` replaces `is` in the same shapes. | 2–3 |
| `cmpExpr` | `addExpr` (4 alternatives) | Parse one `addExpr`. If the next token is not `is`, the comparison is the operand itself. If it is `is`, one `cmpOp`/membership/between continuation is taken. Non-associative: a second comparison operator is `ChainedComparison` (S-442). | 1 |
| `collectionExpr` | `the` (6 alternatives) | Longer production wins: `the union of`, `the elements common to`, `the elements of … that are not in`, `the range from`, `the distinct elements of` before `the ⟨NAME⟩ of postfix`. | 2–4 |
| `timeExpr` | `the` (3 alternatives) | The word after `the` decides: `current` → instant; `date` → zoned date; `time` → zoned time. A declared name with one of those spellings is referenced without the article (note 6). | 2 |
| `param` | `a`/`an` (3 alternatives) | Named iff `, which is` or `in ⟨unit⟩` follows the name-like prefix; otherwise the words are an anonymous `typeExpr`. `a nickname, which is Text` is named; `a collection of Integers` is anonymous. | 2–3 |
| `unitWord` | `degrees` (3 alternatives) | Longest match: `degrees celsius` and `degrees fahrenheit` before bare `degrees` (S-179). | 2 |
| `queryExpr` | `the` (3 alternatives) | The word after `the ⟨NAME⟩` decides: `that`/`which`/`who` → filtered collection; `whose` → property condition; `of each of` → element map; otherwise `the ⟨NAME⟩ of postfix` (note 6). | 2 |
| `primary` | `NAME`; `the` (2 pairs) | `⟨NAME⟩ '''s ⟨NAME⟩` is taken when the longest name is followed by `'s`; otherwise the bare name (S-154). `the ⟨NAME⟩ of postfix` is taken when `of` follows; otherwise `the ⟨NAME⟩` (note 6). | 1–2 |
| `changeTrigger` | `whenever` | After `whenever ⟨subject⟩`: `'s` begins a property change; otherwise the verb `changes`/`change`/`becomes` follows directly. | 2 |
| `binding` | `store` | `store all …` is the filtering form; a name beginning with `all` is referenced without it (S-339). | 2 |
| `replaceTarget` | `the` | `the first ⟨NAME⟩` and `the element at position` are matched before the general `target`. | 2 |
| `ifStmt` | `if` | `if the attempt fails` / `if the attempt was cancelled` is the attempt-test alternative; every other `if` takes an ordinary condition (§7, S-309). | 3 |
| `creation` | `create` | `create a new ⟨Type⟩` and `create a collection containing` differ at the second word. | 2 |
| `relationshipMember` | `a` | `which is` marks a singular relationship; `which are` marks a plural one. | 3 |
| `quantifiedCondition` | `every`, `no` | `every ⟨NAME⟩ in ⟨C⟩ must` is the collection form; `every ⟨Type⟩ must` is the type form. The presence of `in` after the subject decides (S-459). | 2–3 |
| `paramSection` | `the` | `the input is` and `the input includes:` differ at the third word. | 3 |
| `mutation` | `remove` | `remove every ⟨NAME⟩ in …` is the filtered form; `remove ⟨value⟩ from …` is the element form. | 2 |
| `iterationStmt` | `repeat` | `repeat until` is conditional; `repeat ⟨count⟩ times` is fixed. After `repeat`, `until` can never begin an expression, so the choice is decided by one token. `in parallel` after the collection is a modifier only when at least one token has been consumed as the collection expression; otherwise `parallel` is the collection's name (`For each x in parallel`). | 1–2 |
| `atomType` | `an` | `an optional ⟨type⟩` and `an ⟨simpleType\|compoundType⟩` differ at the second word. | 2 |
| `cmpRhs` | `nothing` (2 alternatives) | A bare `nothing` is the Null state test (S-287), never a null literal value; a null literal comparison is written `is equal to nothing` (S-164). In a position that also accepts `expr` (`conditionPhrase`, `elementPredicate`), the independent `expr → literal → nullLit` reading is excluded from the canonical parse relation (S-712). This is the Q-052 resolution (D-P28, Option C). | 1 |
| `pattern` | `nothing` (2 alternatives) | `nothing` is the explicit null pattern (S-396); the `literal → nullLit` path is not taken for `nothing` in pattern position. | 1 |
| `hex` | `0`–`9`, `a`–`f` | Not a language production: the analyzer reads `'0'..'9'` as two terminals. Recorded as a tool false positive, not a grammar defect. | — |

A production not listed here has no FIRST overlap that the analyzer found. If a future production is added, a
new row must be added with it: an unlisted overlap is a defect in this table (S-674), and
`tools/analyze_grammar.ps1` prints every overlap so the omission is visible.

### 7.2 Type expressions

Type expressions are parsed by precedence, not by FIRST-set guessing. `optional` binds tighter than `or`; `or`
is left-associative; `either A or B` is the same union as `A or B` and does not nest; parentheses override
(S-449, S-524). A union in a position that also accepts the logical `or` — the target of `is a` and of
`converted to` — must be parenthesised, because both productions otherwise consume the same `or` token:

| Reading of `x is a A or B` | How it is obtained |
|---|---|
| `(x is a A) or B` | the only reading: `cmpOp` takes one `atomType`, so `A` ends the kind test and `or` is logical |
| `x is a (A or B)` | written `x is a (A or B)`; the parentheses are required |
| the same for `x converted to A or B` | `(x converted to A) or B`; a union target is written `converted to (A or B)` |

`atomType` is the layer in §2; `optional` and the article sit inside it, so `an optional A or B` is
`(an optional A) or B`. This is the one place where the layering changes which of two previously competing
readings is chosen, and it is recorded as R-39 (S-680).

**Rejections.** The parser rejects with the listed code:

| Situation | Code |
|---|---|
| No production matches the head | `UnclassifiableStatement` |
| Two productions match the head | `AmbiguousStatement` |
| A control construct is not closed | `UnclosedStructure` |
| An end marker names the wrong structure | `MisplacedEndMarker` |
| `otherwise` with no open conditional | `MisplacedOtherwise` |
| A clause (`Expect`, `Retry`) outside its owning construct | `MisplacedClause` |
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

**Tier-1 residual.** The canonical grammar still also derives some surfaces that the variant registry would
otherwise rewrite: `set`, `increase`/`decrease`, `the ⟨property⟩ of ⟨name⟩`, the operator symbols `+ - * /`,
`run ⟨name⟩`, `, whose …` and `find any`. `List` was removed from `collectionType` by the Deterministic Parsing
audit (R-40): it is a pure registry spelling (V-011) and its tier-1 production competed with `collection` for the
same tokens. `either … or` is retained because S-524 names it, but it is now a flat prefix of the union layer
(§7.2) and no longer nests, so it cannot produce two trees. The remaining surfaces are **unambiguous at their
position** — no FIRST overlap and no precedence conflict — so they cannot produce two parses; they only blur
which tier owns the form. Removing them is a tier-boundary decision, not a determinism fix, and is recorded as a
residual in `../reports/Deterministic_Parsing_Audit_Report.md` rather than done here.



