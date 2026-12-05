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
- `NEWLINE` is a logical-line boundary (S-141). It is significant only where the grammar shows it.
- Every production is unambiguous by construction (S-673): for each token sequence there is at most one
  derivation.

## 1. Lexical grammar

```
program        = module? topDecl* EOF
module         = 'module' ':' ⟨NAME⟩ NEWLINE

topDecl        = typeDecl | entityDecl | aliasDecl | taskDecl | ruleDecl | eventDecl
               | constantDecl | varDecl | topStatement | docComment

(* ---- characters ---- *)
letter         = ? Unicode general category L* ?
digit          = '0'..'9'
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
               | 'an' 'optional' typeExpr                      (* S-523 *)
               | typeExpr 'or' typeExpr                        (* union, S-524 *)
               | 'either' typeExpr 'or' typeExpr
               | '(' typeExpr ')'

simpleType     = 'Integer' | 'Decimal' | 'Text' | 'Boolean' | 'Quantity'
               | 'Duration' | 'Date' | 'TimeOfDay' | 'Instant' | 'TimeZone' | 'Interval'
               | 'a' 'secret' 'text'                           (* S-594 *)
               | 'a' 'stream' 'of' typeExpr                    (* S-621 *)
               | collectionType
               | 'a' 'shared' typeExpr                         (* S-270 *)
               | 'Unvalidated' 'Text'                          (* S-536 *)
               | ⟨NAME⟩                                        (* declared type *)

collectionType = ('a'|'an') ('collection'|'List'|'Set'|'lazy collection'|'infinite collection')
                 'of' typeExpr cardinalityClause? elementConstraint?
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

## 3. Declarations

`descBlock(⟨item⟩)` denotes a description block (S-145): a `NEWLINE`, then one or more lines indented deeper
than the opening line, each matching `⟨item⟩`.

```
(* ---- type ---- *)
typeDecl       = 'a' ⟨NAME⟩ 'is' 'a' nounPhrase 'with' ':' descBlock(member)
nounPhrase     = ⟨NAME⟩                                   (* e.g. 'person' *)
member         = propertyMember | relationshipMember | keyMember

propertyMember = ('a'|'an') ⟨NAME⟩
                 ( constraint )?
                 ( ',' 'which' 'is' typeExpr )?
                 ( ',' 'in' unitWord )?
                 ( ',' 'which' 'may' 'change' )?
                 NEWLINE
relationshipMember
               = ('a'|'an') ⟨NAME⟩ ',' 'which' 'is' cardWord typeExpr NEWLINE
               | ('some'|'a') ⟨NAME⟩ ',' 'which' 'are' cardWord typeExpr NEWLINE
cardWord       = 'one' | 'one or no' | 'many' | 'at least one' | 'no more than' intLit
keyMember      = ('a'|'an') ⟨NAME⟩ ',' 'which' 'is' 'the' 'identity' 'key' NEWLINE

(* ---- alias ---- *)
aliasDecl      = 'a' ⟨NAME⟩ 'is' typeExpr constraint? '.'? NEWLINE

(* ---- entity ---- *)
entityDecl     = ⟨NAME⟩ 'is' 'a' typeExpr
                 ( ',' 'whose' ⟨NAME⟩ 'is' expr )? '.'? NEWLINE

(* ---- task ---- *)
taskDecl       = 'task' ':' ⟨NAME⟩ NEWLINE taskMember* statement*
taskMember     = paramSection | resultSection | effectsSection | directive NEWLINE

paramSection   = 'the' 'input' 'is' param '.'? NEWLINE
               | 'the' 'input' 'includes' ':' descBlock(param)
param          = ('a'|'an')? ⟨NAME⟩ ',' 'which' 'is' typeExpr paramMods      (* named *)
               | ('a'|'an') typeExpr paramMods                               (* anonymous, "the input" *)
paramMods      = ( ',' 'which' 'may' 'be' ( 'omitted' | 'empty' ) )*
                 ( ',' 'which' 'is' expr 'by' 'default' )?
                 ( 'in' unitWord )? '.'?
resultSection  = 'the' 'result' 'is' expr '.'? NEWLINE
               | 'results' ':' descBlock(resultItem)
resultItem     = 'the' ⟨NAME⟩ 'is' expr '.'? NEWLINE

effectsSection = 'effects' ':' descBlock(effectGroup)
effectGroup    = effectCategory ':' descBlock(effectEntry)
effectCategory = 'file' 'access' | 'network' 'access' | 'database' 'access'
               | 'process' 'execution' | 'device' 'access' | 'state' 'modification'
               | 'notifications' | 'external' 'events' | 'time' | 'secret' 'access' NEWLINE
effectEntry    = effectOp effectPhrase '.'? NEWLINE
effectOp       = 'read' | 'create' | 'write' | 'delete' | 'list' | 'send' | 'receive'
               | 'execute' | 'connect' | 'open' | 'acquire'
effectPhrase   = ? words up to end of line, containing at most one scope preposition
                   from | to | in | on | at, whose following phrase is the scope;
                   all other words are documentation for tools and carry no semantics ?


(* ---- rule ---- *)
ruleDecl       = 'rule' ':' ⟨NAME⟩ NEWLINE condition* ruleRef* directive? 
condition      = quantifiedCondition | aggregateCondition | relationalCondition
quantifiedCondition
               = ('every'|'some'|'no') ⟨NAME⟩ 'in' ⟨NAME⟩ ('must'|'may') predicate '.'? NEWLINE
               | ('every'|'no') typeExpr ('must'|'may') predicate '.'? NEWLINE
aggregateCondition
               = 'the' aggregate 'of' ⟨NAME⟩ 'must' comparison '.'? NEWLINE
relationalCondition
               = expr 'must' comparison '.'? NEWLINE
ruleRef        = 'this' 'rule' 'also' 'requires' ⟨NAME⟩ '.'? NEWLINE

(* ---- event ---- *)
eventDecl      = 'event' ':' ⟨NAME⟩ NEWLINE trigger effectsSection? statement*
trigger        = 'whenever' ⟨NAME⟩ 'is' 'raised' payloadClause? NEWLINE
               | 'whenever' ⟨NAME⟩ '''s' ⟨NAME⟩ ( 'changes' | 'becomes' expr ) NEWLINE
               | 'whenever' patternTimePhrase NEWLINE
               | 'every' recurrence NEWLINE
               | 'at' expr NEWLINE
payloadClause  = ',' 'carrying' ⟨NAME⟩ ( 'and' ⟨NAME⟩ )*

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
| `the ⟨NAME⟩ is …` | `varDecl` | declaration |
| `the ⟨NAME⟩ becomes expr` | transition | transition |
| `set the ⟨NAME⟩ to expr` | transition | transition |
| `increase/decrease the ⟨NAME⟩ by expr` | transition | transition |
| `store expr as the ⟨NAME⟩` | binding | binding |
| `⟨NAME⟩'s ⟨NAME⟩ is expr` | fact | fact |
| `find …` / `which …?` / `how many …?` / `what is …?` / `is …?` | query | query |
| `check the rule ⟨NAME⟩` | query | query |
| `run the task ⟨NAME⟩ …` / `run ⟨NAME⟩ …` | invocation | action |
| `create a new ⟨T⟩ …` | creation | action |
| `add/insert/remove/replace/clear …` | mutation | action |
| `delete ⟨NAME⟩` | deletion | action |
| `send …` / `raise ⟨NAME⟩ …` / `open …` / `close …` | effect action | action |
| `validate expr as ⟨T⟩` | validation | action |
| `convert expr into ⟨T⟩` | conversion | action |
| `export …` / `evaluate …` / `the result may be cached` / `use the clock …` | directive | directive |
| `if …` / `otherwise …` / `match …` / `for each …` / `repeat …` / `while …` / `until …` / `try …` / `return …` / `stop …` / `skip …` / `begin a transaction` / `abort the transaction` / `in parallel` | control | control flow |
| `the ⟨structure⟩ ends` | end marker | closure |

```
(* ---- transitions and bindings ---- *)
transition     = 'the' target 'becomes' expr '.'? NEWLINE
               | 'set' target 'to' expr '.'? NEWLINE
               | ( 'increase' | 'decrease' ) target 'by' expr '.'? NEWLINE
target         = ⟨NAME⟩ | ⟨NAME⟩ '''s' ⟨NAME⟩
binding        = 'store' expr 'as' 'the' ⟨NAME⟩ '.'? NEWLINE
fact           = target 'is' expr '.'? NEWLINE

(* ---- control ---- *)
ifStmt         = 'if' expr NEWLINE statement*
                 ( 'otherwise' ','? 'if' expr NEWLINE statement* )*
                 ( 'otherwise' NEWLINE statement* )?
                 endMarker
matchStmt      = 'match' expr 'against' ':' NEWLINE
                 ( caseClause )+ endMarker
caseClause     = 'when' pattern NEWLINE statement*
               | 'otherwise' NEWLINE statement*
pattern        = literal | ⟨NAME⟩ | ('a'|'an') typeExpr | 'nothing'
iterationStmt  = 'for' 'each' ⟨NAME⟩ ( 'at' 'position' ⟨NAME⟩ )? 'in' expr
                 ( ',' 'called' 'the' ⟨NAME⟩ )? ( 'in parallel' )? NEWLINE statement* endMarker
               | 'repeat' expr 'times' NEWLINE statement* endMarker
               | 'while' expr NEWLINE statement* endMarker
               | 'repeat' 'until' expr NEWLINE statement* endMarker
tryStmt        = 'try' 'to' actionClause '.'? NEWLINE statement* endMarker
               | 'try' NEWLINE statement* endMarker
returnStmt     = 'return' expr? '.'? NEWLINE
stopStmt       = 'stop' 'the' ⟨NAME⟩ '.'? NEWLINE
skipStmt       = 'skip' 'to' 'the' 'next' ⟨NAME⟩ '.'? NEWLINE
txStmt         = 'begin' 'a' 'transaction' NEWLINE statement* endMarker
               | 'abort' 'the' 'transaction' '.'? NEWLINE
parallelStmt   = 'in' 'parallel' NEWLINE statement* endMarker
raiseStmt      = 'raise' ( 'the' )? ⟨NAME⟩ ( 'with' expr ( 'and' expr )* )? '.'? NEWLINE
notification   = 'send' 'a' 'notification' 'to' ⟨NAME⟩ ( 'with' expr )? '.'? NEWLINE
endMarker      = 'the' structure 'ends' '.'? NEWLINE
structure      = 'task' | 'rule' | 'event' | 'module' | 'type' | 'condition'
               | 'iteration' | 'attempt' | 'transaction' | 'block'

(* ---- actions ---- *)
invocation     = 'run' ( 'the' 'task' )? ⟨NAME⟩ ( 'with' argList )? '.'? NEWLINE
argList        = arg ( ( ',' | 'and' | NEWLINE ) arg )*
arg            = ⟨NAME⟩ ':' expr            (* named *)
               | expr                       (* positional *)
creation       = 'create' 'a' 'new' ⟨T⟩ ( 'named' ⟨NAME⟩ )? ( 'with' field ( 'and' field )* )? '.'? NEWLINE
field          = ⟨NAME⟩ ':' expr
mutation       = 'add' expr 'to' ⟨NAME⟩ '.'? NEWLINE
               | 'insert' expr 'at' 'position' expr 'of' ⟨NAME⟩ '.'? NEWLINE
               | 'remove' expr 'from' ⟨NAME⟩ '.'? NEWLINE
               | 'remove' 'every' ⟨NAME⟩ 'in' ⟨NAME⟩ 'that' predicate '.'? NEWLINE
               | 'replace' target 'in' ⟨NAME⟩ 'with' expr '.'? NEWLINE
               | 'clear' ⟨NAME⟩ '.'? NEWLINE
```

**Statement notes.**

1. `endMarker` is required for every control construct (S-392, S-417, S-542) and optional for declaration
   bodies (S-191).
2. `otherwise` is a continuation of the nearest open `if` (S-387); it is not a statement that can start a block.
3. `try` requires at least one `if the attempt fails` branch inside it (S-310).
4. `arg` is `⟨NAME⟩ ':' expr` only when the words before `:` resolve to a declared parameter; the two forms are
   distinguished by the presence of `:` and are therefore unambiguous.
5. `stop`/`skip` name their target, so nesting is never ambiguous (S-403, S-416).

## 5. Expressions

The ladder below is the S-448 precedence table in grammar form; level 6 is non-associative.

```
expr        = condExpr
condExpr    = orExpr ( 'if' orExpr ','? 'otherwise' condExpr )?            (* right assoc *)
orExpr      = andExpr ( 'or' andExpr )*
andExpr     = notExpr ( 'and' notExpr )*
notExpr     = 'not' notExpr | cmpExpr
cmpExpr     = addExpr ( cmpOp addExpr )?                                   (* non-assoc, S-450 *)
cmpOp       = 'is' 'equal' 'to' | 'is' 'not' 'equal' 'to'
            | 'is' 'greater' 'than' | 'is' 'less' 'than'
            | 'is' 'at' 'least' | 'is' 'at' 'most'
            | 'is' 'the' 'same' 'as' | 'is' 'not' 'the' 'same' 'as'
            | 'is' 'a' typeExpr
            | 'is' 'in' addExpr
            | 'is' 'not' 'in' addExpr
            | 'is' 'between' addExpr 'and' addExpr
            | 'is' ( 'present' | 'missing' | 'nothing' )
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
            | queryExpr
            | matchExpr
            | 'the' ( 'result' | 'error' ) 'of' 'the' 'attempt'
            | 'a' 'copy' 'of' postfix

literal     = intLit | decLit | textLit | boolLit | nullLit | quantityLit
            | dateLit | timeLit | instantLit | collectionLit
            | ruleStatusLit

ruleStatusLit = 'holds' | 'violated' | 'not evaluated'      (* S-471 *)

aggregateExpr = 'the' ( 'count' | 'total' | 'average' | 'minimum' | 'maximum' ) 'of' postfix
              | ( 'any' | 'all' ) predicate 'in' postfix
              | 'the' 'quotient' 'of' addExpr 'and' addExpr
              | 'the' 'remainder' 'of' addExpr 'divided' 'by' addExpr
              | ('the' 'first' | 'the' 'last') addExpr 'of' postfix
              | ('the' 'first' | 'the' 'last') 'element' 'of' postfix
              | 'the' 'element' 'at' 'position' addExpr 'of' postfix
              | 'the' 'elements' 'of' postfix 'from' 'position' addExpr 'to' addExpr
              | 'the' 'distinct' 'elements' 'of' postfix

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



