# Natura Language Specification 0.5

**Version:** 0.5.1 (semantic patch of 0.5 — see §0.7; closure patch — see §0.8)
**Supersedes:** 0.4 (Collection Update) — see §0.5 for the change summary
**Status:** Normative, with explicitly marked reservations
**Language of the specification:** English
**Design philosophy:** Describe what should happen.

---

## 0. About this document

### 0.1 Scope

This document specifies Natura as an implementable initial language: its lexical rules, its
grammar, its declaration and semantic model, its type system, its execution model, and the
properties an implementation must preserve.

It is normative. Where a rule is not normative it is marked `Illustrative only`. Where a
feature is intentionally absent it is marked `Reserved for future version`.

### 0.2 Rule identifiers and status

Every normative statement has an identifier of the form `S-nnn`. Identifiers are permanent
and never reused. The complete list, with status and revision history, is maintained in
`registry/Semantic_Rules_Registry.md`.

| Label | Meaning |
|---|---|
| **Confirmed** | Established by the user or by the accepted 0.4 baseline. S-01…S-75 are Confirmed. |
| **Recommended and adopted** | Selected under delegated design authority. S-76…S-137 and all rules from S-138 onward are in this class unless stated otherwise. |
| **Pending user decision** | Awaits a user decision. No rule in this document is in this class except where explicitly stated. |
| **Reserved for future version** | Deliberately absent from 0.5. |
| **Withdrawn** | Appeared in a draft of a revision and was withdrawn before that revision was released. The identifier and its text are retained for traceability only: a withdrawn rule is not a current language capability, is not derivable from the grammar, and must not be relied on by any example or test. Introduced in 0.5.1 (D-081); it is used for S-489, S-568 and S-695. |
| **Illustrative only** | Example with no normative force. |

### 0.3 Normative keywords

`must`, `must not`, `shall` are absolute requirements. `should` marks a recommendation an
implementation may deviate from only with a documented reason. `may` marks permission.
Words in `⟨angle brackets⟩` are grammar nonterminals.

### 0.4 Design axioms

These five axioms are the interpretation basis for every rule below. A conflict between a
rule and an axiom is a defect in the specification, not a licence to violate the axiom.

- **AX-1 Uniqueness of meaning.** Every accepted program has exactly one interpretation.
- **AX-2 Determinism.** Compilation and execution are functions of the source text, the
  declared environment, and the inputs — nothing else. No model, clock, random source, or
  scheduling order may influence a defined result.
- **AX-3 Equivalence of phrasing.** Two approved surface forms with the same meaning compile
  to the same semantic representation.
- **AX-4 No silent repair.** Tooling never invents declarations, conversions, or recovery
  behaviour. Unresolvable ambiguity is a diagnostic.
- **AX-5 Effect transparency.** No operation may obtain a capability its declaration does not
  grant.

### 0.5 Change summary from 0.4

| Change | Kind | Detail |
|---|---|---|
| Grammar architecture fixed | Decision | Canonical grammar + closed rewrite registry (D-010). |
| AI removed from the compilation pipeline | Revision R-02 | Compilation is deterministic; AI is authoring-time only. |
| Statement boundary defined | New | S-141…S-146. |
| Scope of S-08 narrowed | Revision R-01 | Only nested control blocks require explicit closure. |
| `nothing` fixed as the null literal | Revision R-03 | S-74's open question closed. |
| `Find any` made deterministic | Revision R-04 | S-91 revised. |
| Set-operation ordering defined | New | Part VI. |
| Empty-aggregate results defined | New | Part VI. |
| Units, quantities, durations defined | New | Part I §11. |
| Events, time, modules, errors, effects, concurrency specified | New | Parts XI, XII, XIX, XV, XVI, XVII. |
| Formal grammar and conformance suite produced | New | Separate documents. |

### 0.6 Reading order

Parts I–II define what a Natura program *is*. Parts III–XII define what it *means*. Parts
XIII–XVIII define what it *guarantees*. Parts XIX–XXIV define how it is *built, shipped, and
maintained*. An implementer should read I, II, XIII, XIV, XXII, XXIII in that order first.

### 0.7 Revision 0.5.1 — semantic patch

0.5.1 is a patch revision (S-682): it removes two constructs whose semantics could not be completed and
completes a third. It adds no statement category and changes no other meaning (S-684, S-691).

| Change | Kind | Detail |
|---|---|---|
| `Use` removed | Withdrawal | S-568 and S-695 are withdrawn; `useClause` and `attemptBranch` are removed. No replacement keyword (D-078, R-12). |
| Handler retry removed | Withdrawal | S-489 is withdrawn and `retryClause` is no longer reachable from `eventDecl`; `UnboundedRetry` is withdrawn with it (D-079, R-13, R-17). |
| Attempt retry completed | New rules | S-696 … S-701 define the retry unit, counting, outcome, state and effects, termination, and the wait (D-080, R-15). |
| Retry policy narrowed | Amendment | S-694 names one legal position (R-14); S-567 counts additional attempts and points at the new rules. |
| Clause set reduced | Amendment | S-174 and S-692 name `Expect` and `Retry` only (R-16). |
| Clause heads classified | New rule | S-702 makes `Expect`/`Retry` a third closed category; S-156 and S-157 are unchanged (D-082, R-18). |
| `Withdrawn` status | Process | A rule withdrawn before release keeps its identifier and is marked `Withdrawn` (§0.2, D-081). |

### 0.8 Revision 0.5.1 — closure patch

The closure patch is the second half of 0.5.1. It resolves five defects found by cross-review of the semantic
patch: a grammar defect (P-01), two semantic gaps (P-02, P-03), a lexical gap (P-04), and an inconsistency
between three rules (P-05). It is a patch revision (S-682): it adds no statement category, changes no other
meaning, and keeps every confirmed decision D-001 … D-083 (S-684, S-691).

| Fix | Change | Kind | Detail |
|---|---|---|---|
| P-01 | Line terminator consumed once | Grammar | `tryStmt` no longer requires a second `NEWLINE` after the attempted action or its `Retry` clause. The first body statement may begin on the next line (S-147, R-20). |
| P-02 | Error object reference and binding | New rules | `the error of the attempt` is a read-only reference to the error object, and a `Store` of it binds that object, not a converted value (S-703, S-704; R-21). S-309, S-311 and S-563 are aligned. |
| P-03 | Diagnostic order | New rule | Feasibility (S-565) is decided before exhaustiveness (S-566); an impossible test handles nothing, so both findings can be reported (S-705; R-22). |
| P-04 | Retry count lexing | New rule | The count slot is a numeric-literal position, so `-1` lexes as one integer literal and reaches `NegativeRetry` (S-706; R-23). |
| P-05 | Retry wait is optional everywhere | Amendment | S-567, S-694 and S-701 state the same policy in the same words: no wait unless written, and no wait outside the gaps between attempts (R-24). |

### 0.9 Revision 0.5.1 — normative consistency closure

The consistency closure aligns the grammar with the rules and the examples after the independent review of the
patch. It is a patch revision (S-682): no statement category is added, no type or concurrency model changes, and
no existing meaning changes (S-684, S-691). Two entries *narrow* what the grammar accepts; S-672 requires such a
disagreement to be fixed in the grammar and in the rules together.

| Fix | Change | Kind | Detail |
|---|---|---|---|
| P-02 | Attempt expression narrowed | Grammar | `attemptExpr` names only `the attempt`. `the result of the task` and `the error of the task` carry no attempt meaning and are read only as the ordinary property access `the ⟨NAME⟩ of postfix` (S-207); a task's result is bound with `Store the result as ⟨name⟩` and its error is reached through a failure branch (S-300, S-429, R-25). |
| P-05 | Reference and article grammar | Grammar | `nameRef` and `genericRef` make the article forms the rules already describe derivable in mutation targets, notification recipients, payloads, change-trigger subjects, `has`/`have`, `named`, and the clock forms. `varDecl` accepts the plural subject `are`; `keyMember` accepts the member type before the identity-key phrase (S-155, S-220, S-236, S-480, R-26). |
| P-03 | Branch-local binding visibility | New rule | S-707 states what S-540 already implies: a `Store` inside one branch of a conditional is a control-block binding, visible from its line to the end marker, and never assumed initialised on another branch. It closes Q-043 without adding a scope kind (R-27). |
| P-08 | Query result binding | Amendment | S-429 names the binding form for a query statement: the immediately following `Store the result as ⟨name⟩`, the same form S-300 gives an invocation (R-28). |
| P-04 | Unnamed-rule surface deferred | Amendment | S-478 keeps the concept but states that 0.5.1 has no production for the unnamed sentence form and that a line of that shape is `UnclassifiableStatement`; the grammar is not extended by guesswork (R-29). |
| P-08 | Identity-key member form | Amendment | S-197 and S-236 state that the identity-key member may carry its type before the key phrase, matching the grammar and the canonical reference (R-30). |

### 0.10 Revision 0.5.1 — final acceptance repair

This repair removes the last places where an example depended on a rule the specification does not state. It
adds no language feature, widens no permission, and changes no accepted meaning (S-682, S-684, S-691).

| Item | Change | Kind | Detail |
|---|---|---|---|
| Q-036 | Example avoids implicit rebinding | Examples | `07b` no longer binds a name inside the iteration; the invocation's result is not bound at all. `Store` rebinding stays undefined and is Q-036 (R-32). |
| Q-049 | Shared update confirmed, not widened | Examination only | S-602 already permits a branch write through a declared `Shared` container, and S-603 names `Increase the counter by 1.` on a `Shared` value as one linearizable operation. The earlier audit entry was wrong; it is corrected and the question is closed (R-33). No rule changed. |
| Q-046 | Example effect attribution repaired | Examples + amendment | `01`'s transitions moved into a task declaring `State modification`; `03`'s task declares it; S-511 now states that advancing a declared clock is not a capability, so no entry is required (R-34). Module-level effect attribution remains Q-046. |
| Q-047 | No false capability in an example | Examples | `05`'s `Raise` task is removed, because raising has no effect-entry operation word to declare. The occurrence event stays declared and unraised; Q-047 remains open (R-35). |
| Q-048 | Separator sentence corrected | Amendment | S-297 said a separator may not precede a named argument while both of its examples did exactly that. The sentence now matches S-296 and the examples (R-32). |

---

# Part I — Lexical Structure and Basic Syntax

## 1. Source files

**S-138 — Source unit.** A Natura program is a sequence of one or more source files. Each
file is a sequence of *logical lines* (§2). A file must be valid UTF-8; a byte-order mark is
permitted and ignored. No other encoding is accepted.

**S-139 — Source structure.** A source file consists of an optional module declaration
(Part XIX) followed by a sequence of declarations and top-level statements. No construct may
precede the module declaration of a file, if one is present.

**S-140 — File extension.** Natura source files use the extension `.natura`. The extension
carries no semantics.

## 2. Logical lines and statement boundaries

The hardest lexical question in a descriptive language is where a sentence ends. Natura
answers it with one rule and one preference.

**S-141 — Logical line.** A *logical line* is the unit to which one statement is assigned. It
begins at the first non-blank character of a physical line and ends at a line terminator,
unless the statement continues (S-144).

**S-142 — Termination preference.** A newline terminates the current statement whenever a
complete statement can be recognized at that point. Continuation is taken **only when
termination is grammatically impossible**.

**S-143 — Determinism of the preference.** Because S-142 is a total order over the two
possible parses (terminate, continue), the statement boundary is a deterministic function of
the token sequence. An implementation must not apply a different heuristic, a length limit, or
a lookahead budget that changes the result.

**S-144 — Declared continuation.** A production that cannot terminate at a newline may declare that fact with
the annotation `⟦CONT⟧`; a production without the annotation may always be terminated. In 0.5.1 **no production
carries the annotation**, because continuation is decided at the logical-line level by S-142 and S-145 and is
never a per-production decision: the conditions that force a continuation are all visible at the line boundary
(an unclosed bracket, a trailing `,`, a trailing `:`, a trailing binary operator, or a continuation opener on the
next line), and each of them already makes termination grammatically impossible. The annotation therefore says
nothing extra while no production needs it. It remains available for a future production whose continuation
cannot be expressed that way. Implementers derive continuation behaviour from S-142, S-145 and S-146, and do not
maintain a separate keyword list.

**S-145 — Description blocks and structural continuation.** A logical line ending in `:` opens a
*description block*: every following physical line whose first character is indented deeper than the opening
line belongs to the block, until a line at the opening line's indentation, an end marker, a new declaration
head, or end of file. A description block does not create a scope (S-540); it supplies a *list of items* to its
opening construct — member lines of a type, parameters of a task, results, effect entries, exports, or
collection elements. Items are separated by line breaks and may also be separated by `,` on one line. A
description block is legal only where the opening construct expects one; elsewhere it is
`UnexpectedDescriptionBlock`. Because the block is delimited by indentation *relative to its own opening line*,
S-148 remains true: indentation never determines scope, only the extent of a list that the construct already
requires.

The following always continue a logical line, because no complete statement can end there: an unclosed `(`,
`[`, or `{`; a trailing `,`; a trailing `:` that opens a description block; a trailing binary operator word; a
line whose first word is a continuation opener (S-146).

**S-146 — Continuation openers (closed set).** A physical line beginning with one of `and`,
`or`, `beginning`, `starting`, `increasing`, `decreasing`, `sorted`, `ordered`, `which`,
`whose`, `where`, `containing`, `including`, `excluding`, `unless`, `by`, `from` continues the
preceding logical line. The set is closed; adding to it is a language change.

**S-147 — Blank lines.** Blank lines and comment-only lines are insignificant. They never
terminate or create a scope (S-03, S-08).

**S-148 — Indentation.** Indentation has no semantic effect. An implementation may report
indentation inconsistent with the semantic scope structure, and a formatter must emit
indentation matching that structure; neither changes meaning.

**S-149 — Statement terminators.** `.` and `?` are optional terminators. A sentence ending in
`?` is a *query statement*; a sentence ending in `.` or in nothing is a declarative or
imperative statement.

**S-150 — Terminator normalization.** The lexer removes one trailing `.` or `?` from a
logical line and records whether it was `?`. No other punctuation is normalized. A non-final
period (as in `25.5`) is part of the token.

Illustrative — the following denote the same statement:

```natura
Tom's age is 18
Tom's age is 18.
```

A continued statement, where the first line cannot terminate because the division still needs
a right operand (S-142):

```natura
The average is the total divided by
    the number of scores.
```

## 3. Words, names, and identifiers

**S-151 — Word.** A *word* is a maximal sequence of letters, digits, `_`, and `-` that begins
with a letter or `_`. A word may not begin with a digit. A hyphen is a word character only
when immediately followed by a letter or digit, so `high-score` is one word but `a - b` is not.

**S-152 — Name.** A *name* is a non-empty sequence of words separated by single spaces. Names
are the identifiers of Natura: `temperature`, `student`, `student records`, `highest score`,
`registration date`, `Calculate the average`. There is no separate short-identifier syntax.

**S-153 — Name length.** A name may contain at most 12 words and 120 characters. The limit
bounds name matching; exceeding it is the lexical error `NameTooLong`.

**S-154 — Longest-match with grammatical constraint.** When the parser reads a name it
consumes the longest word sequence that (a) the grammar permits at that position and (b)
resolves to a declared symbol. If several candidates remain, the longest wins; a remaining tie
is the error `AmbiguousName`. Implementations must not resolve names by frequency, textual
proximity, or model preference.

**S-155 — Connector words inside names.** `of`, `in`, `on`, `for`, `to`, `with`, `by`, `from`,
`and`, `the`, `a`, `an`, `is` may appear inside a name only when the name was declared with
them. Such a name must be written in full and may not be abbreviated.

**S-156 — Reserved structural heads.** The words `Type`, `Entity`, `Task`, `Rule`, `Event`,
`Module`, `If`, `Otherwise`, `For`, `Repeat`, `While`, `Until`, `Try`, `Return`, `Run`,
`Store`, `Set`, `Add`, `Remove`, `Replace`, `Create`, `Delete`, `Raise`, `Export`, `Uses`,
`Effects`, `Results`, `Trigger` are reserved **as the first word of a logical line**. A
logical line beginning with one of them is parsed by that head. In every other position the
same words are ordinary words (S-157).

**S-157 — Contextual words.** `the`, `a`, `an`, `is`, `are`, `becomes`, `must`, `may`,
`every`, `all`, `any`, `no`, `some`, `each`, `when`, `whenever`, `if`, `unless`, `otherwise`,
`then`, `and`, `or`, `not`, `with`, `as`, `into`, `from`, `of`, `in`, `by`, `per`, `at`,
`before`, `after`, `within`, `minus`, `plus` are contextual. They act as operators only where
the grammar permits and may otherwise occur inside names.

**S-158 — Case handling.** Reserved heads and contextual words compare case-insensitively.
Declared names compare case-insensitively under Unicode simple case folding. Declared spelling
is preserved verbatim for diagnostics, formatting, and documentation. Two names differing only
in case are the same name, so redeclaring one is `DuplicateName`.

**S-159 — Identity of names.** Two names are the same if and only if their word sequences are
equal after case folding and after collapsing whitespace runs to one space. Inflection is not
folded: `scores` and `score` are different names. Plural coordination between a name and the
entity set it denotes is never inferred.

## 4. Literals

**S-160 — Closed literal registry.** Natura has exactly seven literal forms in Part I: integer,
decimal, text, boolean, null, quantity, and collection. Duration values are quantities in the time
dimension (§8). Calendar dates, times of day, and instants have their own literal forms, defined in
Part XII §67. No other literal form exists; attempting one is `UnknownLiteral`.

| Form | Examples | Type produced |
|---|---|---|
| Integer | `18`, `0`, `-3`, `1_000` | `Integer` |
| Decimal | `25.5`, `-0.125`, `1_000.0` | `Decimal` |
| Text | `"Hello, world!"` | `Text` |
| Boolean | `true`, `false` | `Boolean` |
| Null | `nothing` | an optional type fixed by context (Part XIII) |
| Quantity | `25 degrees`, `60%`, `3 days`, `18 years` | `Quantity` or `Duration` (§8) |
| Collection | `[10, 20, 30]` | a collection type fixed by context (Part VI) |

**S-161 — Integer format.** An integer literal is an optional `-`, one or more decimal digits,
and optional `_` separators between digits. Leading zeros are permitted and not significant.
There is no hexadecimal, octal, binary, or exponent notation in 0.5 (`Reserved`). The value
range is implementation-defined but must include at least −2⁶³ … 2⁶³−1; an out-of-range
literal is `LiteralOutOfRange`.

**S-162 — Decimal format.** A decimal literal is an optional `-`, digits, `.`, and one or more
digits, with optional `_` separators. A bare trailing `.` is not a decimal: `3.` is the
integer `3` followed by a statement terminator. Decimal is binary floating point with at least
IEEE-754 binary64 precision. Equality of decimals is exact value equality; no tolerance is
applied.

**S-163 — Boolean literal.** The literals are `true` and `false`, case-insensitive. There is
no implicit numeric coercion to or from `Boolean`.

**S-164 — Null literal.** The null literal is `nothing`, case-insensitive. It denotes the
absence of a value, never an empty text and never an empty collection (S-172).

**S-165 — Text literal and escaping.** A text literal is delimited by `"`. The escape
sequences are exactly `\"`, `\\`, `\n`, `\t`, `\r`, `\u{HEX}` (1–6 hex digits denoting a
Unicode scalar value), and `\{` / `\}` for literal braces. Any other escape is
`InvalidEscape`. A raw line break inside a text literal is `UnterminatedText`. Text has no
interpolation syntax in 0.5; composition uses the text-concatenation operator (Part IX).
Multiline text uses `\n`.

**S-166 — Collection literal.** A collection literal is `[` element `,` … `]`, with line
breaks permitted after `[`, after `,`, and before `]`. An empty literal is `[]`. All elements
must satisfy one element type (Part VI). A trailing comma is `TrailingComma`.

**S-167 — Literal typing by context.** A literal that could satisfy several types is typed by
its context, and the context must determine the type uniquely: against a declared `Decimal`
target `18` is a decimal; against a `Duration` target `3 days` is a duration; against an
optional type `nothing` is a null of that type. If no unique type is determined, the program
is `AmbiguousLiteral`. A literal type is never guessed from a later use.

## 5. Comments and documentation

**S-168 — Comment.** `#` begins a comment that ends at the end of the physical line. A comment
may follow code on the same line and then does not affect the statement. Comments are removed
before parsing and never contribute to meaning.

**S-169 — Documentation comment.** A line beginning with `##` is a documentation comment. A
run of documentation comments immediately preceding a declaration, with no blank line between,
attaches to that declaration and is available to tools. Documentation comments are metadata:
they never affect compilation, execution, or type checking.

**S-170 — Comment termination.** A comment never continues a logical line (S-145). A `#`
inside a text literal is text, not a comment.

## 6. Unicode and international text

**S-171 — Normalization.** Source text is normalized to Unicode NFC before tokenization. Text
literal contents are preserved after normalization; no case folding, accent removal, or width
folding is applied to user data.

**S-172 — Empty text is not null.** `""` is an empty text value and is present; `nothing` is
absent; `[]` is an empty collection and is present. These three are distinct in every context,
including parameter binding (Part V) and result validation.

**S-173 — Character classes.** A letter is a character whose Unicode general category is `L*`.
A digit is `0`–`9` only; non-ASCII digits are not numeric literal characters. Names may contain
letters from any script. Two names in different scripts are different names unless their
character sequences are equal after NFC.

## 7. Statement categories

Natura's central lexical risk is that arbitrary English prose becomes executable. The
prevention is a closed set of statement categories.

**S-174 — Closed statement-category registry.** Every logical line must reduce to exactly one
statement in one of these categories:

| Category | Canonical heads | Purpose | Part |
|---|---|---|---|
| Declaration | `The … is …`, `A … is a …`, `X is a T.` | introduce a name or entity | II |
| Transition | `X becomes …`, `Set the X to …` | change existing state | IV |
| Binding | `Store … as …` | name a produced value | V |
| Fact / assertion | `X's P is V.` | record or assert a property value | III |
| Query | `Find …`, `Which …?`, `How many …?` | obtain information | IX |
| Action | `Run …`, `Create …`, `Send …`, `Add …` | perform an effectful operation | V, VI |
| Directive | `Evaluate …`, `Cache …` | declare a non-executable instruction | II, X |
| Control flow | `If`, `Otherwise`, `For each`, `Repeat`, `While`, `Until`, `Try`, `Return` | alter execution | VII, VIII |

A **body clause** (S-692) is not a statement and is not classified here: it is a logical line that
is legal only inside the construct that owns it. The clauses are `Expect` (S-693) and `Retry`
(S-694). No other line is exempt.

**S-175 — No category, no execution.** A sentence that reduces to no category is
`UnclassifiableStatement`. A sentence that reduces to two categories is `AmbiguousStatement`.
Neither is repaired by choosing the "most likely" reading (AX-4).

**S-176 — No implicit promotion of prose.** A statement may not be reclassified because its
wording resembles a declaration, and a declaration may not be reclassified because its wording
resembles a statement (S-17 preserved). Classification is decided by grammar and name
resolution only.

**S-177 — No implicit execution.** A sentence that merely mentions a Task, Rule, Event, or
collection never executes, invokes, or mutates it (S-37 preserved). Execution requires a
statement from the Action or Control-flow category.

## 8. Quantities and units

0.4 used `25 degrees`, `60%` and `18 years old` without saying what they are. They are
quantities: a number with a dimension.

**S-178 — Quantity.** A *quantity literal* is a numeric literal immediately followed by a unit
word or by `%`: `25 degrees`, `3 days`, `1.5 kilograms`, `60%`. The resulting value has type
`Quantity` (or `Duration`, for time units) carrying both magnitude and unit.

**S-179 — Closed unit registry.** The units available in 0.5 are:

| Dimension | Units | Notes |
|---|---|---|
| Length | `millimetres`, `centimetres`, `metres`, `kilometres` | |
| Mass | `milligrams`, `grams`, `kilograms` | |
| Time | `seconds`, `minutes`, `hours`, `days`, `weeks`, `months`, `years` | `months` and `years` are calendar units |
| Temperature | `degrees Celsius`, `degrees Fahrenheit` | `degrees` alone is *not* a temperature |
| Angle | `degrees`, `radians` | a bare `degrees` is an angle |
| Proportion | `%` | percent |
| Count | *none* (use the dimensionless numeric types) | |

The registry is closed for 0.5. A unit word outside it is `UnknownUnit`. Extending the registry
requires a specification revision (`Reserved`, `Q-026`).

**S-180 — Ambiguity prevention.** `degrees` alone denotes an angle. A temperature must name its
scale. This removes the only known collision inside the registry; no other unit word is
overloaded.

**S-181 — Dimensional checking.** Quantities may be added, subtracted, and compared only when
their dimensions agree. Multiplication and division produce the product or quotient dimension.
A dimension mismatch is `DimensionMismatch` at compile time.

**S-182 — Explicit unit conversion.** Converting between units of one dimension requires an
explicit conversion statement or function (`Convert 3 days into hours.`). There is no implicit
unit conversion, not even between `metres` and `kilometres` (AX-2: a hidden factor is a hidden
operation).

**S-183 — Dimensionless by default.** `Integer` and `Decimal` are dimensionless. A plain
number is never silently treated as a quantity and a quantity is never silently treated as a
plain number; `DimensionMismatch` applies in both directions.

**S-184 — Duration.** `Duration` is the time-dimension quantity. It has two kinds: *exact*
(`seconds` … `weeks`) with a fixed length, and *calendar* (`months`, `years`) whose length
depends on a reference instant. A calendar duration may be added to an instant but not to an
exact duration without a reference instant (`CalendarContextRequired`). Duration arithmetic is
defined in Part XII.

**S-185 — Declared units.** A property, parameter, or result may declare a unit:
`an age in years`, `a temperature in degrees Celsius`, `a share of the whole as a percentage`.
A value assigned to it must carry that unit, and a bare number is accepted only when the
declaration is dimensionless (`UnitMismatch` otherwise).

**S-186 — Quantity equality.** Two quantities are equal when they have the same dimension and
their magnitudes are equal after conversion to a common unit of that dimension. `1 metre` and
`100 centimetres` are equal; `1 metre` and `1 second` are not comparable and not equal.

**S-187 — Quantities in text.** Converting a quantity to text uses its declared unit. The
format is `⟨magnitude⟩ ⟨unit⟩` with a single space (`25 degrees`, `60%`), and the format is
stable so that tests may assert it.

---

# Part II — Declaration System

## 9. The declaration region and canonical forms

**S-188 — Declaration region.** Every source file has one *declaration region*: the sequence
of top-level declarations. Declarations in the region are visible throughout the whole program
(S-21 preserved) and are discovered before any statement is analysed (S-20 preserved).

**S-189 — Canonical declaration forms.** Each structural category has exactly one canonical
form. These are the complete canonical forms of 0.5:

| Category | Canonical form | Introduced name |
|---|---|---|
| Type | `A ⟨Name⟩ is a ⟨noun⟩ with:` followed by a member block | `⟨Name⟩` |
| Entity | `⟨Name⟩ is a ⟨Type⟩.` | `⟨Name⟩` |
| Task | `Task: ⟨name⟩` followed by the task body | `⟨name⟩` |
| Rule | `Rule: ⟨name⟩` followed by the rule body | `⟨name⟩` |
| Event | `Event: ⟨name⟩` followed by trigger and handler | `⟨name⟩` |
| Module | `Module: ⟨name⟩` | `⟨name⟩` |
| Constant | `The ⟨name⟩ is a constant ⟨value⟩.` | `⟨name⟩` |
| Variable | `The ⟨name⟩ is ⟨value⟩.` | `⟨name⟩` |
| Typed variable | `The ⟨name⟩ is ⟨type⟩, initially ⟨value⟩.` | `⟨name⟩` |

Two styles appear here and the difference is deliberate: *types and entities are described*,
because they are things that exist, while *tasks, rules, and events are named*, because they
are things that are invoked, evaluated, or triggered and must be referenceable. The brief's
requirement of consistent descriptive patterns is met within each style.

**S-190 — Declaration heads are unambiguous.** A line beginning with a reserved head (S-156)
opens the corresponding declaration. A line beginning with an article or a declared name opens
a declaration, a statement, or a continuation according to the grammar; it never changes
category because of its content (S-176).

**S-191 — Declaration body extent.** A declaration body contains every following logical line
until one of: a line opening another declaration at the same level (S-01, S-02), an explicit
end marker (S-09), or the end of the file (S-11). Declaration bodies do **not** require
explicit closure; only nested control blocks do (revision R-01).

**S-192 — Explicit end markers.** The canonical end markers of 0.5 are `The task ends.`,
`The rule ends.`, `The event ends.`, `The module ends.`, `The type ends.`, `The condition
ends.`, `The iteration ends.`, `The attempt ends.`, `The transaction ends.`, and `The block
ends.`. An end marker that does not match the innermost open structure is `MisplacedEndMarker`
(S-07). These nouns are a closed set; `Condition ends.` and `End condition.` remain
non-canonical (S-10 preserved).

**S-193 — Approved variants.** A wording that is not canonical but is recognized by the
*approved variant registry* is first rewritten to canonical text and then parsed. The registry
is closed, ordered, and deterministic; it is specified in
`grammar/Approved_Variant_Registry.md`. A rewrite must preserve line structure and must not
introduce or remove declarations.

**S-194 — Variant safety.** A variant may be applied only if its rewrite is unambiguous. If two
variants match the same line, the registry order decides, and the registry must be constructed
so that no two entries can match the same line. A wording that is neither canonical nor
registered is a syntax error; it is never interpreted by a model (S-15, S-16).

**S-195 — Duplicate declarations.** Two declarations of the same name in the same declaration
region are `DuplicateDeclaration`, regardless of category. A type and a task may not share a
name. A local declaration may shadow an outer one only where Part XIV permits shadowing.

## 10. Type declarations

**S-196 — Type declaration form.** A type is declared by a noun phrase ending in `with:`
followed by a member block:

```natura
A Student is a person with:
    a name
    an age
    a score between 0 and 100
    an enrollment status
```

The introduced name is the capitalized head noun (`Student`). The words between `is a` and
`with:` are a documentation noun phrase and carry no semantics beyond naming what kind of thing
the type describes.

**S-197 — Member lines.** Each line of the member block declares one member. The canonical
member forms are:

| Member kind | Canonical form | Declares |
|---|---|---|
| Property | `a ⟨name⟩` | a required, immutable, inferred-type property |
| Typed property | `a ⟨name⟩, which is ⟨type⟩` | a required, immutable property of that type |
| Mutable property | `a ⟨name⟩, which is ⟨type⟩, which may change` | a mutable property |
| Constrained property | `a ⟨name⟩ between ⟨low⟩ and ⟨high⟩` | a property plus a value constraint |
| Relationship | `a ⟨name⟩, which is one ⟨Type⟩` / `which is many ⟨Type⟩` | a relationship |
| Derived property | `a ⟨name⟩, which is derived from ⟨expression⟩` | a computed property |
| Identity key | `a ⟨name⟩, which is the identity key` / `a ⟨name⟩, which is ⟨type⟩, which is the identity key` | the type's identity key (S-236) |

**S-198 — Member block extent.** The member block ends at the first line that is not a member
line: a new declaration, an end marker, or end of file. A member line must be a valid member
form; a sentence inside a member block that is not a member form is `InvalidMember`.

**S-199 — Type membership is nominal.** A declared type is identified by its name, not by its
member list. Two types with identical members are distinct types and are not interchangeable
without an explicit conversion (D-011).

**S-200 — Inheritance.** A type may extend one other type: `A Graduate is a Student with:`
introduces `Graduate` and inherits `Student`'s members. Multiple inheritance is `Reserved`.
An inheritance cycle is `InheritanceCycle`.

**S-201 — Local types.** A type declaration inside a task, rule, event, or control block does
not become a child structure (S-18 preserved). Such a declaration is hoisted to the
declaration region and is diagnosed with `DeclarationRegionOnly` if it names something only
visible locally. Local type declarations are `Reserved` (`Q-010`).

## 11. Entity declarations

**S-202 — Entity declaration form.** `⟨Name⟩ is a ⟨Type⟩.` declares an entity whose name is
`⟨Name⟩` and whose type is `⟨Type⟩`. The type must be a declared type or a built-in type;
otherwise the error is `UnknownType`. An undeclared right-hand noun is **never** turned into an
implicit type (AX-4, C-16).

```natura
Tom is a Student.
```

**S-203 — Entity identity.** An entity has an identity that is independent of its property
values (Part III). Two entities with equal properties are different entities. Identity is
assigned at declaration or creation time and never changes.

**S-204 — Entity declaration is not a statement inside a body.** An entity is declared in the
declaration region or created by a creation action inside a body (Part III). Inside a task or
control block, `⟨Name⟩ is a ⟨Type⟩.` is not a creation; it is `EntityDeclarationInBody`, and
the diagnostic names the creation form to use instead. This prevents implicit creation by
mention (S-177).

**S-205 — Entity facts at declaration.** Properties of an entity may be given after its
declaration by fact statements (Part III), or in the classification line when the variant is
registered:

```natura
Tom is a Student, whose age is 18.
```

is an approved variant of

```natura
Tom is a Student.

Tom's age is 18.
```

**S-206 — The `years old` variant.** `⟨Name⟩ is ⟨N⟩ ⟨time-unit⟩ old.` is an approved variant
of `⟨Name⟩'s age is ⟨N⟩ ⟨time-unit⟩.`, and is legal only when the entity's type declares a
property named `age` whose declared unit is that time unit. Otherwise it is `NoSuchProperty` or
`UnitMismatch`. This closes the 0.4 example `Tom is 18 years old.` without inventing a
measurement system (C-10).

## 12. Properties, relationships, and derived values

**S-207 — Property access.** `⟨Name⟩'s ⟨property⟩` and `the ⟨property⟩ of ⟨Name⟩` are
equivalent; the possessive form is canonical. A property that the type does not declare is
`NoSuchProperty`. Property access is a pure expression with no side effects.

**S-208 — Property mutability.** A property is immutable unless its declaration says
`which may change`. Assigning to an immutable property is `ImmutableProperty`. Immutability is
per-property, not per-type.

**S-209 — Relationship declaration.** A relationship is declared as a member of the owning
type: `a class, which is one Class` (exactly one), `a class, which is one or no Class`
(zero or one), `some classes, which are many Class` (zero or more), `some classes, which are
at least one Class` (one or more). The cardinality words are `one`, `one or no`, `many`,
`at least one`, and `at most one` with an explicit maximum count.

**S-210 — Relationship integrity.** A relationship's cardinality is checked on every write and
on every read of a collection-valued relationship. Assigning a second `one` value when one is
already set is `CardinalityViolation` unless the declared form permits replacement.

**S-211 — Relationship traversal.** `Tom's class's teacher` traverses relationships left to
right. Traversing a `many` relationship yields a collection, so `Tom's classes' teacher` is
`TraversalOnCollection`; the collection-aware form is a query (Part IX): `the teacher of each of
Tom's classes`.

**S-212 — Derived property.** `a ⟨name⟩, which is derived from ⟨expression⟩` declares a
property computed on every read. A derived property may not be assigned (`DerivedProperty`),
may not be stored, and its expression must be pure (Part XVI). Its expression is evaluated
against the current state snapshot of its owner.

**S-213 — Derived property recursion.** A derived property that depends on itself, directly or
through other derived properties, is `DerivedCycle`. Detection uses the declaration dependency
graph (S-29 preserved).

## 13. Task, rule, event, and module declarations

**S-214 — Task declaration.** `Task: ⟨name⟩` opens a task body. The body contains parameter
declarations, result declarations, effect declarations, and statements, in any order except
where a statement depends on another (Part V). The name may be a phrase (`Calculate the
average`) and is referenceable in invocations.

**S-215 — Rule declaration.** `Rule: ⟨name⟩` opens a rule body. The body contains condition
statements and at most one evaluation-mode directive (Part X). A rule body may not contain
actions; an action inside a rule is `ImpureRuleBody` (S-136 preserved).

**S-216 — Event declaration.** `Event: ⟨name⟩` opens an event declaration. It contains exactly
one trigger clause and one handler body (Part XI). A second trigger in one event is
`DuplicateTrigger`.

**S-217 — Module declaration.** `Module: ⟨name⟩` must be the first non-comment line of a file
(Part XIX). A second module declaration in one file is `DuplicateModuleDeclaration`.

**S-218 — Declarations are not executed.** Declaring a task, rule, event, or module performs no
work and produces no result. Only the runtime may evaluate a rule, dispatch an event, or invoke
a task, and only through the forms specified in Parts V, X, XI.

## 14. Constants and variables

**S-219 — Constant declaration.** `The ⟨name⟩ is a constant ⟨value⟩.` declares an immutable
named value. The value expression must be a compile-time constant expression (Part IX); a
non-constant initializer is `NonConstantInitializer`. A constant may not be transitioned
(`ConstantAssignment`).

**S-220 — Variable declaration.** `The ⟨name⟩ is ⟨value⟩.` declares a mutable named value whose
type is inferred from the value. `The ⟨name⟩ are ⟨value⟩.` declares exactly the same variable
with a plural subject; the two forms differ only in wording, and neither the type nor the
lifetime depends on which is written (S-682). `The ⟨name⟩ is ⟨type⟩, initially ⟨value⟩.`
declares it with an explicit type and an initial value; `are` may replace `is` there too.

**S-221 — Declaration without an initializer.** `The ⟨name⟩ is ⟨type⟩.` declares a variable
that must be initialized before any read on every path. Reading it earlier is
`UninitializedRead`. There is no implicit zero, empty, or null initial value (AX-2).

**S-222 — Implicit declaration is still a declaration.** `The temperature is 25 degrees.` in
the declaration region declares a variable named `temperature`. At the top level of a file it
belongs to the declaration region (S-188); inside a body it declares a local (Part IV). In both
cases the name is introduced at that point and is not visible before it, except for region-level
declarations, which are visible throughout (S-21).

**S-223 — Scope level of declarations.** A declaration at file top level has region scope. A
declaration inside a task body, control block, or handler has block scope (Part XIV). Redeclaring
the same name in the same scope is `DuplicateDeclaration` (S-195); redeclaring in an inner scope
is shadowing and is governed by Part XIV.

## 15. Modifiers, attributes, and visibility

**S-224 — Closed modifier registry.** Natura has these declaration modifiers, each with one
canonical surface form:

| Modifier | Surface | Applies to |
|---|---|---|
| Mutable | `which may change` | properties, variables |
| Cacheable | `The result may be cached.` | tasks (directive) |
| Exported | `Export ⟨name⟩.` or `Exports: ⟨name⟩, …` | declarations, modules |
| Evaluation mode | `Evaluate before commit.`, `on change`, `on demand` | rules |
| Parallel | `in parallel` | collection operations, iterations |
| Lazy | `lazy` | collection results and variables |
| Pinned clock | `using the clock ⟨name⟩` | tasks (Part XII) |

A modifier outside this registry is `UnknownModifier`. No attribute syntax with brackets or
decorators exists in 0.5; modifiers are words.

**S-225 — Directive statements.** A directive statement declares an instruction about a
declaration and is not executable. Directives are `The result may be cached.`,
`Evaluate before commit.`, `Evaluate on change.`, `Evaluate on demand.`, `Export ⟨name⟩.`, and
`Use the clock ⟨name⟩.`. A directive is collected during declaration discovery and must appear
inside the body it modifies; elsewhere it is `MisplacedDirective`. Two conflicting directives in
one declaration are `ConflictingDirectives`.

**S-226 — Visibility.** A declaration is private to its module unless exported. Two files may
declare the same name privately without conflict, because the declaration region is per module
(Part XIX). Within one module, `DuplicateDeclaration` still applies.

**S-227 — Export form.** `Export the task Calculate the average.` exports one declaration.
`Exports:` followed by a comma-separated description block exports several at once. Exporting a
name that the module does not declare is `UnknownExport`.

## 16. Order, dependencies, and forward references

**S-228 — Order independence.** Declaration order never affects meaning when no semantic
dependency requires an order (S-21 preserved). This includes the order of members inside a type
and the order of parameters inside a task signature, which is significant only for positional
binding (S-63 preserved).

**S-229 — Initialization dependency.** Constants and region-level variables may refer to one
another only if the reference graph is acyclic. A cycle among initialized declarations is
`InitializationCycle` and reports the participation path.

**S-230 — Forward reference.** A declaration may refer to a declaration that appears later in
the file or in another module (S-23 preserved). Forward references are resolved in pass 3
(S-20 preserved).

**S-231 — Unresolved reference.** A reference that resolves to nothing is `UnresolvedReference`.
The compiler must not synthesize a declaration to satisfy it (S-26 preserved), and the
diagnostic must list the nearest candidate names as *suggestions only* — never as an automatic
repair.

---

# Part III — Semantic Core

Natura's model has six kinds of thing: **entities**, **values**, **properties**,
**relationships**, **rules**, and **events**. Tasks are the only means of performing actions.
This Part defines the first four and their interaction; rules are Part X and events Part XI.

## 17. Entities, identity, and equality

**S-232 — Entity.** An entity is an identifiable thing: a person, object, place, organization,
agreement, software resource, or abstract record. An entity always has exactly one declared
type. An entity is not a value: it is referred to, never copied.

**S-233 — Identity.** Every entity has an identity assigned when it is declared or created and
never reused within a run. Identity is independent of every property value (§7 preserved).

**S-234 — Identity comparison.** `⟨a⟩ is the same as ⟨b⟩` and `⟨a⟩ is not the same as ⟨b⟩`
compare entity identity. Two entities are the same only if they are the same entity, regardless
of their properties.

**S-235 — Value equality.** `⟨a⟩ is equal to ⟨b⟩` compares values structurally. For text,
numbers, booleans, quantities, and collections, equality is defined by their type (S-186 for
quantities, Part VI for collections). For entities, `is equal to` is **not** defined by default;
a type may declare an identity key (S-236) that defines it.

**S-236 — Identity key.** A type may declare one member as its identity key:
`a student number, which is the identity key`. The member's type may be stated before the key phrase —
`a student number, which is Text, which is the identity key` — and stating it changes nothing else. Two
entities of that type with equal identity keys are equal but not the same. A key must be immutable, unique
per type, and non-optional; otherwise `InvalidIdentityKey`.

**S-237 — Kind comparison.** `⟨a⟩ is a ⟨Type⟩` is a Boolean *expression* that is true when the
entity's type is that type or extends it. It never creates an entity (contrast S-202, which is a
declaration).

**S-238 — References versus values.** An entity reference is a value denoting one entity.
Copying a reference copies the reference, not the entity; copying a value type copies the value.
This distinction underlies Part XVIII's memory model and S-119's parameter semantics.

## 18. Facts and state

**S-239 — Fact statement.** `⟨Name⟩'s ⟨property⟩ is ⟨value⟩.` records that the property has
that value. It is a statement, not a declaration, and is legal only when the entity exists and
the property is declared.

**S-240 — Fact statement versus declaration.** In the declaration region `The ⟨name⟩ is ⟨value⟩.`
declares a variable (S-222). Applied to an entity, `⟨Name⟩'s ⟨property⟩ is ⟨value⟩.` states a
fact. The difference is structural: a possessive subject names an existing entity and property,
while a `The …` subject introduces a new name.

**S-241 — Repeating a fact is not assignment.** Stating a fact for an immutable property that
already holds a value is `ImmutableProperty`, unless the new value equals the current value, in
which case the statement is a no-op. Stating a fact for a mutable property is
`ImplicitAssignment`: mutation must use a transition (S-242). This is C-11 applied to entities.

**S-242 — Transition is the only mutation.** State changes only through transition statements
(`X becomes V`, `Set the X to V`) and through explicitly declared mutating actions. Nothing
changes state implicitly — not by mention, not by a fact statement, not by reading a derived
property.

**S-243 — State and snapshot.** The *state* of a program at a point in execution is the set of
all entity property values and all variable values. A *snapshot* is an immutable view of that
state at one instant. Every rule evaluation, derived-property read, and query expression observes
exactly one snapshot (S-133 preserved).

**S-244 — Consistency boundary.** A transition to an entity is applied atomically with its
invariant checks: either all effects of the transition and its `Before commit` validation
succeed, or none becomes visible.

## 19. Creation, lifecycle, and deletion

**S-245 — Creation.** An entity is created by a creation action:
`Create a new ⟨Type⟩ named ⟨name⟩ with …`. It returns a reference to the new entity. Creation
modifies state and must be declared in the enclosing task's effects (Part XVI). The `named`
clause is optional; without it the entity is anonymous and only its reference is usable.

**S-246 — Required members at creation.** Every required property without a declared default
must be supplied at creation; otherwise `MissingRequiredMember`. Properties with a default are
filled from the default; optional properties remain absent (S-73 preserved).

**S-247 — Lifecycle.** An entity is `Alive` from creation until deletion. There is no other
lifecycle state in 0.5. Archived, soft-deleted, and versioned entities are `Reserved`.

**S-248 — Deletion.** `Delete ⟨name⟩.` removes the entity. Deletion is effectful and declared.
Nothing is deleted implicitly — not by scope exit, not by reference counting, and not by removal
from a collection (removing a member from a collection never deletes the entity).

**S-249 — Dangling references.** A reference to a deleted entity remains a value, but reading
through it is `DanglingReference`. An implementation must not silently convert it to `nothing`.
Deletion does not cascade; a relationship pointing at a deleted entity becomes invalid and is
reported when traversed or validated.

**S-250 — No resurrection.** A deleted entity cannot be revived. Re-creating the same data
creates a new identity.

## 20. Semantic invariants

**S-251 — Type invariants.** Every constraint declared on a member (`between`, `at least`,
`which is positive`, cardinality, element constraints, identity-key uniqueness) is an invariant
of the type. Invariants are checked after every transition and before every commit; a violation
is `InvariantViolation` and the transition is rejected (S-244).

**S-252 — Invariant scope.** An invariant may reference only members of its own type and of
types reachable from it through declared relationships. An invariant needing broader data must
be expressed as a rule (Part X).

**S-253 — Invariant purity.** An invariant must be a pure expression over one snapshot; one
that reads a clock, a random source, or an external system is `ImpureInvariant`.

**S-254 — Invariant reporting.** A violation reports the type, the member, the violated
constraint, the offending value, and the entity identity. It never reports a repaired value.

---

# Part IV — Variables, State, and Assignment

## 21. Declarations and initialization

**S-255 — Variable.** A variable is a named storage location holding one value of one declared
or inferred type for the duration of its scope. A variable is mutable unless declared constant
(S-219).

**S-256 — Declared type fixes the variable.** Once a variable has a type, every value written
to it must be assignable to that type (Part XIII). A transition never changes a variable's type;
attempting to do so is `TypeMismatch`, never an implicit widening of the variable.

**S-257 — Initialization is not assignment.** A declaration's initializer establishes the
variable's first value. It is the only write that may set an immutable variable. Every later
write must be a transition (S-259).

**S-258 — Definite assignment.** A variable declared without an initializer must be assigned on
every path before any read. The compiler performs definite-assignment analysis over the control
flow graph; a read on a path that may be unassigned is `UninitializedRead` (S-221).

## 22. Transitions

**S-259 — Transition forms.** Exactly two canonical forms change a variable:

```natura
The age becomes 19.
Set the age to 19.
```

They are equivalent (AX-3). The possessive form extends to properties: `Tom's score becomes 95.`
and `Set Tom's score to 95.`

**S-260 — Evaluation order of a transition.** The right-hand expression is evaluated first,
against the state before the transition. The new value is type-checked and constraint-checked,
then written atomically. A transition never observes its own effect.

**S-261 — Transition preconditions.** The target must be mutable (S-208), initialized, not a
derived property (S-212), and not a constant (S-219). Each violation has its own code:
`ImmutableProperty`, `UninitializedRead`, `DerivedProperty`, `ConstantAssignment`.

**S-262 — Compound transitions.** `Increase ⟨target⟩ by ⟨expression⟩.` and
`Decrease ⟨target⟩ by ⟨expression⟩.` are approved variants of `⟨target⟩ becomes ⟨target⟩ plus
⟨expression⟩.` and `… minus …`. They read better; they introduce no new semantics and no new
evaluation order.

**S-263 — No implicit simultaneous assignment.** `The point becomes (3, 4).` replaces one value.
There is no implicit multi-variable assignment in 0.5; where several variables must change
together, a transaction block is used (Part XV).

**S-264 — Transition failure leaves no trace.** If a transition fails any check, the target
keeps its previous value and no partial effect is observable (S-244).

## 23. Mutability

**S-265 — Immutable by default.** Values are immutable unless their declaration says otherwise.
Text, numbers, booleans, quantities, dates, and collections are immutable values; changing a
collection produces a new collection unless an explicit mutating operation is applied to a
mutable binding (Part VI).

**S-266 — Immutable bindings.** A constant is immutable (S-219). An immutable variable may be
initialized once and never transitioned. Immutability of a binding is independent of the
mutability of the held value: a constant holding a mutable collection still holds the same
collection, and the collection's type decides whether it can change.

**S-267 — Sharing is invisible.** An implementation may share immutable values between bindings.
Sharing must never be observable: two bindings holding equal immutable values behave identically
whether or not storage is shared (S-119 preserved).

## 24. State classes

**S-268 — Local state.** A variable declared inside a task body, control block, or handler is
local. Its lifetime ends when the enclosing scope exits. Local state is private to one invocation
and is never shared between concurrent branches.

**S-269 — Program state.** A variable declared in the declaration region is program state. It
exists once per run, is visible to every task, and lives until the program ends. Writing it is an
effect (S-272).

**S-270 — Shared state.** State that more than one concurrent branch may access must be held in a
`Shared` container: `The counter is a shared Integer, initially 0.` Reads and writes on a
`Shared` value are effectful and linearizable (Part XVII). A plain variable may not be written
from more than one concurrent branch; attempting it is `UnsafeSharedAccess` at compile time.

**S-271 — Persistent state.** State that outlives the run lives outside the language's memory
model, in a declared external store, reached only through declared effects (Part XVI). Natura 0.5
has no built-in persistent store: storage is an effectful standard-library facility (Part XX), and
`Store`-like language built-ins are `Reserved`.

**S-272 — Ownership of state.** A variable is owned by the scope that declares it. A task may
write program state only if its effects include `State modification` for that state (Part XVI). It
may read program state in a pure evaluation without declaring an effect, because a read observes a
snapshot and changes nothing.

## 25. Snapshots, consistency, and lifetime

**S-273 — Snapshot boundary.** A read-only evaluation (rule, query, derived property, invariant)
reads one snapshot (S-243). The snapshot never changes during that evaluation, and no evaluation
observes a partially applied transition.

**S-274 — State version.** The runtime maintains a monotonically increasing state version that
advances on every committed change set. Rules in `on change` mode compare the version to decide
whether to re-evaluate (S-134 preserved).

**S-275 — Consistency of a read.** A single expression reads at most one snapshot. A statement
sequence may observe different snapshots between statements, never inside one expression.

**S-276 — Lifetime of local state.** Local state ends at scope exit and no reference to it may
escape. A lazy collection that would capture local state is `EscapingLocalState` unless the
captured values are immutable and copied (S-122, S-123 preserved).

**S-277 — Restoration and migration.** Saving, restoring, and migrating program state across runs
is `Reserved` (`Q-023`). 0.5 specifies no serialization of program state and therefore no
compatibility obligation for it.

---

# Part V — Tasks

Task rules S-36 … S-75 are confirmed and remain in force. This Part adds the syntax that was
missing, resolves the interactions those rules presuppose, and specifies caching, cancellation,
lifetime, and resource limits.

## 26. Task declaration

**S-278 — Task body sections.** A task body may contain, in any order: parameter declarations
(`The input is …`, `The input includes: …`), result declarations (`The result is …`, `Results:`),
an effect declaration (`Effects:`), directives, and statements. Sections are recognized by their
heads, so order is free (S-228).

**S-279 — Parameter section.** `The input is ⟨parameter⟩.` declares exactly one parameter.
`The input includes:` followed by a description block declares several, one per line.

**S-280 — Result section.** `The result is ⟨expression⟩.` declares the single default result
(S-57 preserved) and returns it. `Results:` followed by a description block declares several
named results (S-58 preserved).

**S-281 — Implicit return.** The final `The result is …` statement is the return point. A task
body with no result declaration returns `nothing`-free *unit*: it produces no value, and using it
as a value is `NoResultValue`.

**S-282 — Task purity.** A task with no effect declaration is `Pure` (S-42 preserved). A task with
an `Effects:` block is `Effectful`. A pure task that performs an effect is `UndeclaredEffect`
(S-44 preserved). Purity is a static property of the declaration, not of a particular call.

## 27. Parameters

**S-283 — Parameter form.** A parameter is declared by a noun phrase optionally followed by
modifier clauses. The complete form is:

```natura
a ⟨name⟩, which is ⟨type⟩, which may be omitted, which may be empty, which is ⟨value⟩ by default
```

Every clause except the name is optional. Canonical examples:

```natura
The input includes:
    a name, which is Text
    a nickname, which is Text, which may be omitted
    a biography, which is Text, which may be empty
    a secondary email, which is Text, which may be omitted and may be empty
    a format, which is Text, which is PDF by default
    scores, which is a collection of Integers containing between 1 and 100 elements
    an age in years
```

**S-284 — Required by default.** A parameter is required unless it says `which may be omitted`
(S-67 preserved). A parameter with a default is omissible; `which may be omitted` plus a default
means "omissible, and the default applies" (S-68, S-70 preserved).

**S-285 — Omission and defaults.** A parameter may be omitted only when it declares
`which may be omitted` or a default. An omitted parameter with a default receives the default; an
omitted parameter without a default is absent and reads as `Missing` inside the body
(S-74 preserved).

**S-286 — Nullability is separate from omission.** `which may be empty` declares that the
parameter accepts `nothing` (S-73 preserved). Omission and null are independent: a required,
nullable parameter must be supplied but may be `nothing`; an optional, non-nullable parameter may
be omitted but may not be `nothing`.

**S-287 — The three binding states.** Inside a task body a parameter is in exactly one of three
states, and each is testable:

| State | Test | Meaning |
|---|---|---|
| `Value` | `the ⟨p⟩ is present` | supplied with a non-null value |
| `Null` | `the ⟨p⟩ is nothing` | supplied as `nothing` |
| `Missing` | `the ⟨p⟩ is missing` | omitted, no default applied |

`missing` is a *predicate*, never a value (C-02). Testing a state that the declaration forbids is
`ImpossibleStateTest`, because it would always be false.

**S-288 — Default evaluation.** A default is evaluated at invocation in the caller's scope and
must be a compile-time constant or a pure expression over already-bound arguments (S-71 preserved
forbids clocks, randomness, and undeclared external state). A default that depends on a later
parameter is `ForwardDefault`.

**S-289 — Parameter constraints.** Type, unit, cardinality, element constraints, and value
constraints declared on a parameter are checked once at entry, before any statement runs. A
violation is `InvalidArgument` naming the parameter and the violated constraint. No partial body
execution occurs.

**S-290 — Parameters are local immutable bindings.** A parameter behaves as a local variable of
its declared type (S-268). Transitioning a parameter rebinds a task-private copy (C-15); it never
affects the caller's value (S-119 preserved) and is not observable outside the task.

**S-291 — Parameter order.** Declaration order is significant only for positional binding
(S-63 preserved); named binding is order-independent (S-64 preserved).

**S-292 — Duplicate parameter names.** Two parameters with the same name are
`DuplicateParameter`. A parameter may not share a name with a result (`NameCollision`).

**S-293 — Variadic parameters.** Natura has no variadic parameter in 0.5; a sequence of arguments
is expressed as a collection parameter (S-76 preserved). Variadic sugar is `Reserved`.

## 28. Invocation

**S-294 — Invocation form.** `Run the task ⟨name⟩.` invokes a task with no arguments.
`Run the task ⟨name⟩ with ⟨arguments⟩.` supplies arguments. `Run ⟨name⟩ with ⟨arguments⟩.` is an
approved variant. An invocation is a statement; the task's result becomes usable only through
binding (S-38 preserved).

**S-295 — No implicit invocation.** Naming a task, mentioning its result, declaring a dependency on
it, or using it as a value never invokes it (S-37 preserved). Only S-294 invokes.

**S-296 — Argument list.** An argument list is a sequence of arguments separated by `,`, `and`, or
a line break. Each argument is either positional (`⟨expression⟩`) or named
(`⟨parameter⟩: ⟨expression⟩`).

**S-297 — Separator rule.** A separator may precede a named argument's parameter name; what it may never
do is become part of that name. The separator is consumed as punctuation by `argList` (S-296), and the
parameter name is then matched by S-154, so `,` is never ambiguous between a list separator and punctuation
(C-14). `with "December" and format: "PDF"` and `with "December", format: "PDF"` are equivalent, and so is
each of them to the same list written with a line break.

**S-298 — Binding algorithm.** Binding is the deterministic procedure of S-65 preserved:

1. Bind positional arguments left to right to parameters in declaration order.
2. Bind named arguments to the named parameters.
3. Reject a parameter that received two bindings (`DuplicateBinding`).
4. Reject a named argument naming an undeclared parameter (`UnknownParameter`).
5. Reject an unnamed, undefaulted parameter that received no binding (`MissingArgument`).
6. Apply defaults to omitted parameters that have one.
7. Leave omitted parameters without defaults in the `Missing` state.

No step may be performed differently, and no step consults types to disambiguate.

**S-299 — Argument typing.** Each argument must be assignable to its bound parameter's type
(S-66 preserved). There is no overload resolution, and no conversion beyond Part XIII's safe
conversions.

**S-300 — Statement result handle.** An invocation produces a result handle (S-294). So does every statement
whose rule defines a result: a creation, which returns a reference to the new entity (S-245); a query (S-428);
and a collection action that produces a new collection — mapping (S-343), sorting (S-346), combining (S-348),
flattening (S-349), grouping (S-350), partitioning (S-351), and materializing (S-376). No other statement has a
result handle: a transition, a fact, a deletion, a mutation, an effect action, a directive, or a control
construct produces no bindable value, and 	he result after one of them names nothing (S-545). The handle is bindable immediately by `Store the result as ⟨name⟩` or usable inline in a
later statement (S-429). It may not be used before the statement that produced it, and no other statement may
stand between the producer and its `Store`.

**S-301 — Invocation ordering.** Invocations execute in statement order, except where a group is
marked `in parallel` (Part XVII). This is S-35 preserved: parallelism is permitted only where it
cannot change observable semantics.

## 29. Results

**S-302 — Single result.** A task declares one default result with `The result is ⟨expression⟩.`
(S-57 preserved). Its type is inferred from the expression and must be determinate (S-61
preserved).

**S-303 — Named results.** `Results:` introduces several named results, one per description line:
`the average is …, the highest score is …`. Each is independently addressable (S-58 preserved).
Binding one uses `Store the ⟨result name⟩ as ⟨name⟩.`

**S-304 — Result identity.** Every result has a distinct identity within its task. Two results with
similar names remain distinct (S-59 preserved); a duplicate name is `DuplicateResult`.

**S-305 — Result availability.** Results become available only after the task completes
successfully (S-60 preserved). A failed task provides no results, only an error.

**S-306 — Result type agreement.** All control-flow paths that reach the result must produce a value
assignable to the declared result type. When inference cannot decide, the declaration must state the
type explicitly; otherwise `IndeterminateResultType` (S-61 preserved).

## 30. Task errors and recovery

**S-307 — Default failure.** An unhandled error stops the task's remaining statements and is
reported to the caller; the task is never reported as successful (S-52 preserved).

**S-308 — Propagation.** An unhandled error in a called task propagates to its caller, which stops
by default (S-54 preserved).

**S-309 — Recovery form.** Recovery is expressed with `Try` and a failure condition:

```natura
Try to run the task Calculate the average with the scores.

If the attempt fails
    Store the error of the attempt as the failure reason.
Otherwise
    Store the result of the attempt as the average score.
The condition ends.

The attempt ends.
```

The attempted action is an Action of the closed S-174 set — the form `Try to ⟨action⟩`, never an
arbitrary verb phrase (S-174, S-309). `the attempt` denotes the outcome; `the result of the
attempt` is available only on success and `the error of the attempt` only on failure. Reading the
wrong one is `ResultNotAvailable`. The binding in the illustration stores the error object itself
(S-703, S-704): it is a reference to that error, not a conversion to a value and not a copy.

**S-310 — Recovery is program text.** Recovery behaviour is part of the program and is never
improvised by a model at runtime (S-53 preserved). A `Try` block with no failure branch is
`UnhandledAttempt` at compile time, because the failure would otherwise be swallowed (AX-4).

**S-311 — Errors are not values.** An error has its own identity and type and is never treated as a
result (S-55 preserved). Converting an error to a value requires explicit construction (Part XV).
Binding the error object itself is not a conversion and is not a value derived from the error
(S-703, S-704).

**S-312 — Recovery determinism.** Given the same error, inputs, program, and state, recovery takes
the same path (S-56 preserved). A recovery branch that inspects a clock or a random source must
declare the corresponding effect.

## 31. Caching

**S-313 — Opt-in.** Results are not cached unless the task declares `The result may be cached.`
(S-39 preserved). Cacheability is a permission, not an obligation.

**S-314 — Cache key.** The key of an invocation is the tuple of the task identity, the values of all
bound arguments, and the state version when the task reads program state (S-40 preserved). Two calls
are equivalent only if every key component is equal under Part XIII's value equality; textual
similarity of the call is irrelevant.

**S-315 — Invalidation.** A cached entry is invalidated when the task's declaration changes, when any
value the task read from program state has changed (detected by state version), or when a declared
cache lifetime elapses. There is no time-based expiry by default; expiry must be declared
(`The cached result expires after ⟨duration⟩.`).

**S-316 — Effectful tasks are not cacheable.** A task that declares effects may not declare
cacheability (`UncacheableTask`) until a future specification defines safe caching for effects
(S-41 preserved).

**S-317 — Cache transparency.** A cache hit must return a value equal to what recomputation would
produce, with the same type, and must not skip a required side effect. Any observable difference
between a hit and a miss is an implementation defect.

**S-318 — Cache scope.** The cache belongs to one program run. A cache that outlives the run is
`Reserved`, because it would reintroduce cross-run state that Part IV does not model.

**S-319 — Cache and purity.** Only a pure task may be cacheable, and the compiler must establish
purity from the effect declaration before accepting the directive (S-46 preserved).

## 32. Lifetime, cancellation, and limits

**S-320 — Task lifetime.** An invocation lives from its `Run` statement until it completes, fails, or
is cancelled. Its local state is released at that point (S-268).

**S-321 — Cancellation.** A task may be cancelled explicitly: `Cancel the task ⟨handle⟩.`
Cancellation stops the task at its next cancellation point, releases its local state, and reports
`Cancelled` to the waiter. Cancellation points are every statement boundary and every collection
traversal step; no statement may be interrupted inside a partially applied transition (S-264).

**S-322 — Cancellation is not failure.** `Cancelled` is distinct from an error and from success. A
cancelled task produces no results. Treating it as failure requires an explicit branch
(`If the attempt was cancelled`).

**S-323 — Effectful cancellation.** Already-performed external effects are not rolled back by
cancellation (S-116 preserved applies to tasks as well as collections). A task that must be
all-or-nothing uses a transaction (Part XV).

**S-324 — Task resource limits.** Each invocation is subject to limits on execution time, memory,
nesting depth, and result size. Exceeding a limit is `ResourceExhausted`, an explicit failure, never
a truncated success (S-115 preserved in scope).

**S-325 — Limit declaration.** Limits may be declared per task and per call site. A declared limit
that the enclosing declaration cannot satisfy is `UnsatisfiableLimit` at compile time.

## 33. Composition and dependency

**S-326 — Task composition.** A task may invoke another task. The callee's effects are added to the
caller's effective effect set, and the caller must declare them (S-51 preserved). Composition never
requires a new syntax.

**S-327 — Dependency graph.** The compiler builds a task dependency graph from static invocations
(S-33 preserved) and rejects cycles among ordinary tasks (S-34 preserved). An invocation whose
target cannot be determined statically is `DynamicInvocation`, because Natura 0.5 has no first-class
task values.

**S-328 — Recursion.** Ordinary tasks may not be recursive (S-32 preserved). Explicit recursion with
declared termination conditions is `Reserved` (`Q-020`).

---

# Part VI — Collections

S-76 … S-137 are confirmed collection semantics and remain in force. This Part supplies the
missing surface forms, resolves the open questions 0.4 recorded (C-06, C-07, C-08), and specifies
mutation atomicity, laziness, limits, and cancellation in full.

## 34. Collection types

**S-329 — Collection type forms.** The canonical collection type forms are:

| Form | Meaning |
|---|---|
| `a collection of ⟨T⟩` | ordered collection of `⟨T⟩`, may be empty (S-76) |
| `a Set of ⟨T⟩` | unordered-by-equality set of `⟨T⟩` (S-83) |
| `a collection of ⟨T⟩ containing ⟨cardinality⟩` | ordered collection with a cardinality constraint (S-77) |
| `a collection of optional ⟨T⟩` | element nullability (S-81) |
| `a collection of nullable ⟨T⟩` | approved variant of `a collection of optional ⟨T⟩` |
| `an optional collection of ⟨T⟩` | collection nullability, distinct from emptiness |
| `a lazy collection of ⟨T⟩` | deferred collection (S-105) |
| `an infinite collection of ⟨T⟩` | explicit infinite collection (S-107) |

`a List of ⟨T⟩` is an approved variant of `a collection of ⟨T⟩`, because 0.4 used both.

**S-330 — Cardinality clauses.** `exactly ⟨n⟩ elements`, `at least ⟨n⟩ elements`,
`at most ⟨n⟩ elements`, `between ⟨n⟩ and ⟨m⟩ elements`, `one or more elements`, and
`no more than ⟨n⟩ elements` are the cardinality surfaces. Cardinality counts elements and is
independent of the element type (S-77 preserved).

**S-331 — Emptiness is not nullness.** `[]`, `nothing`, and "parameter omitted" are three
different situations (S-78, S-81, S-172). `a collection of ⟨T⟩` accepts `[]`; it does not accept
`nothing`; it does not accept omission unless the parameter is omissible.

**S-332 — Element constraints.** Element constraints are stated after the declaration:
`Every score in the scores must be between 0 and 100.` or inline:
`a collection of Integers between 0 and 100`. Both are equivalent (AX-3). A violating element is
`ElementConstraintViolation` naming the position and the value.

**S-333 — Homogeneity.** All elements of one collection instance share one type (S-79, S-85). A
mixed collection must declare the union explicitly: `a collection of (Integer or Text)`. An
implicitly mixed literal is `HeterogeneousCollection`.

**S-334 — Collection equality.** Two ordered collections are equal when they have equal length and
equal elements at every position. Two sets are equal when they contain the same elements, in any
order. This is value equality (S-235), not identity.

**S-335 — Nested collections.** Collections may contain collections to any depth the type system and
resource limits permit (S-84). Nesting is preserved across parameters and results; flattening is
always explicit (S-125 preserved).

## 35. Finding, filtering, and membership

**S-336 — The find family.** The canonical query forms are:

| Form | Result |
|---|---|
| `Find all ⟨X⟩ whose ⟨condition⟩.` | a collection of `⟨X⟩` |
| `Find every ⟨X⟩ whose ⟨condition⟩.` | approved variant of `Find all` |
| `Find the first ⟨X⟩ whose ⟨condition⟩.` | an optional `⟨X⟩` |
| `Find any ⟨X⟩ whose ⟨condition⟩.` | an approved variant of `Find the first` |
| `Find none ⟨X⟩ whose ⟨condition⟩.` | a `Boolean` |
| `Check whether ⟨element⟩ is in ⟨collection⟩.` | a `Boolean` |

**S-337 — Determinism of `Find any`.** `Find any` selects the **first matching element in the
collection's traversal order**, exactly as `Find the first` does (revision R-04 of S-91). It exists
because the wording is natural, not because the result is arbitrary. No implementation may return a
different match, cache differently, or reorder the search. An implementation that wishes to report
"any match will do" must do so through the Boolean forms of S-336, which never return an element.

**S-338 — Traversal order.** The traversal order of an ordered collection is its element order; of a
set, its first-insertion order (S-82, S-86); of a range, ascending; of a lazy collection, the order
of the underlying producer; of a grouped collection, the groups in first-key order with each group in
source order.

**S-339 — Filtering.** `Store all ⟨condition⟩ as ⟨name⟩.` or `the ⟨things⟩ that ⟨condition⟩` produces
a **new** collection and never mutates the source (S-90 preserved). `Find all` and filtering are the
same operation with different wording.

**S-340 — Empty result of a search.** `Find all` over no matches returns `[]`, which is a valid
collection (S-78 preserved). `Find the first` over no matches returns `nothing`, whose type is
optional (S-336). These are different and neither is an error.

**S-341 — Membership.** `⟨element⟩ is in ⟨collection⟩`, `⟨collection⟩ contains ⟨element⟩`, and
`⟨element⟩ is not in ⟨collection⟩` are Boolean. Membership uses the element type's equality
(S-235, S-334); for entities without an identity key it uses identity (S-234).

**S-342 — Existence.** `Some ⟨X⟩ in ⟨collection⟩ ⟨condition⟩`, `No ⟨X⟩ in ⟨collection⟩ ⟨condition⟩`,
and `Every ⟨X⟩ in ⟨collection⟩ ⟨condition⟩` are the quantified Boolean forms, equivalent to the rule
quantifiers of Part X (S-129 … S-132) and subject to the same empty-collection semantics.

## 36. Transformation and ordering

**S-343 — Mapping.** `Apply ⟨task⟩ to each ⟨element⟩ in ⟨collection⟩.` maps a task over the elements
(S-126 preserved). `Create a collection containing ⟨expression⟩ for each ⟨element⟩ in ⟨collection⟩.`
maps an expression. Both preserve input order and leave the source unchanged (S-93, S-94 preserved).
The result's element type is the transformation's result type.

```natura
Apply Calculate square to each number in [2, 3, 4].
```

produces `[4, 9, 16]`.

**S-344 — No implicit distribution.** `Create a collection containing twice each score.` is **not**
canonical and is **not** an approved variant, because it binds no iteration variable and would
require the compiler to invent one (AX-4). The canonical form names the iteration:
`Create a collection containing twice the score for each score in the scores.` This negative entry
is recorded in the variant registry so the decision is explicit and testable.

**S-345 — Map failure.** If one mapped element fails, the whole mapping fails by default and no
partial collection is returned (S-126 preserved). Collecting successes instead is explicit
(`…, skipping failures`) and requires a separate declaration for the failures.

**S-346 — Sorting.** `Sort ⟨collection⟩ from lowest to highest.` and `Sort ⟨collection⟩ from highest
to lowest.` are canonical; ascending is the default when neither is stated. `Sort ⟨collection⟩ by
⟨key⟩ …` sorts on a derived key. Sorting is stable: elements with equal keys keep their input order
(S-95 preserved).

**S-347 — Sortability.** A collection may be sorted only when its element type declares an order
(`which is ordered`) or a key expression is supplied. Sorting a type with no order is `NotOrdered`
at compile time.

**S-348 — Combining.** `Combine ⟨A⟩ and ⟨B⟩.` concatenates ordered collections: all of `A` in `A`'s
order, then all of `B` in `B`'s order (S-96 preserved). Combining sets is union (S-352).

**S-349 — Flattening and distinctness.** `Flatten ⟨collection⟩.` concatenates one level of nesting
and is always explicit (S-125). `the distinct elements of ⟨collection⟩` removes duplicates while
preserving first-occurrence order.

**S-350 — Grouping.** `Group ⟨collection⟩ by ⟨key expression⟩.` produces a collection of groups in
first-key order, each group holding its elements in source order. The key type must have value
equality (S-334).

**S-351 — Partitioning.** `Partition ⟨collection⟩ by ⟨condition⟩.` produces two collections: those
satisfying the condition, then those not satisfying it, each in source order. The fixed ordering of
the two parts is part of the semantics, so the result is deterministic.

## 37. Set operations

**S-352 — Set operation forms.** `the union of ⟨A⟩ and ⟨B⟩`, `the elements common to ⟨A⟩ and ⟨B⟩`
(intersection), and `the elements of ⟨A⟩ that are not in ⟨B⟩` (difference). `A union B`,
`A intersect B`, and `A without B` are approved variants.

**S-353 — Set operation ordering.** Result order is defined **only by the left operand** (C-07):

| Operation | Result order |
|---|---|
| `A union B` | every element of `A` in `A`'s order, then every element of `B` not already present, in `B`'s order |
| `A intersect B` | every element of `A` in `A`'s order that is a member of `B` |
| `A without B` | every element of `A` in `A`'s order that is not a member of `B` |

Because order is a function of the operands alone, results are reproducible and testable, and the
rule composes with S-86's first-insertion order.

**S-354 — Membership semantics of set operations.** Duplicate elimination and membership use the
element type's equality (S-334). For entities, identity is used unless an identity key exists
(S-236).

**S-355 — Set operations are pure.** None of the three mutates either operand (S-99 preserved).

## 38. Aggregation

**S-356 — Aggregate registry.** The aggregates are `the count of`, `the total of` (sum), `the average
of`, `the minimum of`, `the maximum of`, `any`, and `all`. Each has a fixed result type:

| Aggregate | Result type | Empty collection |
|---|---|---|
| `the count of C` | `Integer` | `0` |
| `the total of C` | the element type (numeric or quantity) | `0` of that type |
| `the average of C` | `Decimal` for integer elements, else the element type | **error `EmptyAggregate`** |
| `the minimum of C` / `the maximum of C` | the element type (must be ordered) | **error `EmptyAggregate`** |
| `any ⟨condition⟩ in C` | `Boolean` | `false` |
| `all ⟨condition⟩ in C` | `Boolean` | `true` |

**S-357 — Empty aggregates never invent a value.** `Count` and `Total` return the mathematical
identity of their operation, which is defined. `Average`, `Minimum`, and `Maximum` have no defined
value on an empty collection and therefore **fail explicitly** with `EmptyAggregate` (C-08,
S-98 preserved). An implementation must not return `0`, `nothing`, or a default element.

**S-358 — Optional aggregates.** Appending `, or nothing` to `the average of C`, `the minimum of C`,
or `the maximum of C` yields an optional result and returns `nothing` on an empty collection:

```natura
The average is the average of the scores, or nothing.
```

This is the only sanctioned way to obtain a no-value result from an aggregate, and it makes the
possibility visible at the declaration site.

**S-359 — Numeric aggregate requirements.** `Total` and `Average` require elements supporting
addition and division; a non-numeric element type is `NotSummable` at compile time. `Average` of
integer elements produces `Decimal`, because integer division would silently lose precision.

**S-360 — Aggregate determinism.** Aggregation order is the collection's traversal order (S-338). For
types whose addition is not associative (floating point), the implementation must aggregate in that
order so the result is reproducible; a parallel tree-reduction that changes the result is forbidden
(S-111 preserved in spirit).

## 39. Mutation

**S-361 — Mutation is explicit.** Collections change only through these statements:
`Add ⟨element⟩ to ⟨collection⟩.`, `Insert ⟨element⟩ at position ⟨n⟩ of ⟨collection⟩.`,
`Remove ⟨element⟩ from ⟨collection⟩.`, `Remove every ⟨X⟩ in ⟨collection⟩ that ⟨condition⟩.`,
`Replace ⟨target⟩ in ⟨collection⟩ with ⟨value⟩.`, and `Clear ⟨collection⟩.` Mentioning a collection
never mutates it (S-100 preserved).

**S-362 — Mutation atomicity.** Each of these statements is atomic: either the whole change is
applied or the collection is left exactly as it was (C-09 of the audit, D-043). A failure part-way
through a multi-element removal (for example a constraint violation on the result) restores the
original state; there is no partially mutated collection.

**S-363 — Mutation visibility.** A committed mutation is visible to every subsequent statement. No
mutation is visible inside the evaluation of the statement that performs it, and no concurrent
reader observes a half-applied change (S-273).

**S-364 — Replacement target.** `Replace` requires an unambiguous target: `the first ⟨X⟩`,
`the element at position ⟨n⟩`, or `every ⟨X⟩ that ⟨condition⟩`. A bare `Replace the score with 100.`
when several could match is `AmbiguousTarget` (S-89 preserved).

**S-365 — Adding to a set.** Adding an element already present in a set is a no-op, not an error, and
does not change the set's iteration order (S-86, S-87 preserved). Removing and re-adding places the
element last (S-86 preserved).

**S-366 — Mutation requires a mutable binding.** Mutating a constant is `ConstantAssignment`. Mutating
an immutable variable is `ImmutableBinding`. Mutating a task parameter is legal but local: it rebinds
a task-private copy and is invisible to the caller (S-290, C-15).

## 40. Ranges and slicing

**S-367 — Range.** `the range from ⟨a⟩ to ⟨b⟩` is an inclusive ascending range of integers when
`a ≤ b` and a descending range otherwise. `the range from ⟨a⟩ to ⟨b⟩ by ⟨step⟩` uses an explicit step;
a step of zero is `ZeroStep`, and a step whose sign contradicts the direction is `StepDirection`.
A range is an ordinary (eager) collection unless declared lazy.

**S-368 — Positional access.** Positions are one-based. `the element at position ⟨n⟩ of ⟨C⟩` returns
the element or fails with `IndexOutOfBounds`. `the first ⟨n⟩ of ⟨C⟩` and `the last ⟨n⟩ of ⟨C⟩` return
a collection of at most `n` elements, and never fail when `n` exceeds the size.

**S-369 — Slicing.** `the elements of ⟨C⟩ from position ⟨a⟩ to ⟨b⟩` is inclusive of both ends and
fails with `IndexOutOfBounds` when either end is outside the collection. An empty slice is written
`from position ⟨a⟩ to ⟨a − 1⟩` and requires `a > 0`; there is no implicit empty slice for an
out-of-range request.

**S-370 — Positions versus indices.** Natura uses *positions* (one-based) everywhere and never exposes
zero-based indices. The word `index` is not a Natura keyword; `position` is the canonical term.

## 41. Lazy and infinite collections

**S-371 — Lazy construction.** A collection is lazy only when explicitly declared:
`The passing scores are a lazy collection containing all scores above 60.` A lazy collection is a
deferred computation, not a materialized value (S-105 preserved).

**S-372 — Purity of lazy producers.** A lazy producer must be pure (S-106 preserved). A lazy
collection whose producer would perform an effect is `ImpureLazyCollection` at compile time.
Effects are performed by materializing first and then acting on the materialized collection.

**S-373 — Replayability.** A lazy collection is replayable: repeated traversal yields the same logical
sequence (S-113 preserved). An implementation may cache intermediate values only when doing so cannot
change observable behaviour; the cache must be invisible.

**S-374 — Lazy failure.** If the producer or a pipeline stage fails after some elements have been
emitted, the consuming operation fails with that error, and the partially consumed elements are
discarded — never presented as a complete result (S-115 preserved, D-044). This applies to
`Materialize`, to aggregates, and to iteration.

**S-375 — Lazy cancellation.** Cancelling a consumption stops traversal at the next element boundary
and reports `Cancelled`. A cancelled consumption produces no result, and effects already performed are
not rolled back (S-116 preserved).

**S-376 — Materialization.** `Materialize ⟨lazy collection⟩ as a collection.` produces an eager
collection. Materializing an infinite collection requires a finite bound
(`Materialize the first ⟨n⟩ of ⟨infinite⟩ as a collection.`), otherwise
`UnboundedMaterialization` (S-114 preserved).

**S-377 — Infinite collections.** `an infinite collection beginning at ⟨v⟩, increasing by ⟨step⟩`
declares an infinite collection. It is always lazy (S-107 preserved). Any operation requiring the
whole collection — total count, sum, sort, group, full materialization — is `UnboundedConsumption` at
compile time when statically evident, and fails at run time with `ExecutionLimit` otherwise
(S-109 preserved).

## 42. Parallel collection processing

**S-378 — Explicit parallelism.** Parallel processing is requested with `in parallel`:
`Process each score in parallel by calculating its square.` It is an execution strategy and never
changes the logical result (S-110 preserved).

**S-379 — Order preservation.** A parallel mapping over an ordered collection produces results in the
input order, regardless of completion order (S-111 preserved). Implementations may not return a
completion-ordered result even when it would be faster.

**S-380 — Effect restriction.** Only pure computations may run in parallel without further
declaration (S-112 preserved). An effectful parallel operation requires an isolated worker with
declared channels or a `Shared` container (Part XVII); otherwise it is `UnsafeParallelEffect`.

## 43. Limits, cancellation, and serialization

**S-381 — Resource limits.** Collection processing is bounded by limits on element count, memory,
computation time, and nesting depth (S-115 preserved). Exceeding a limit raises `ResourceExhausted`;
it never yields a short result.

**S-382 — Limit propagation.** A limit declared on a task propagates to the collections it creates
(S-325). A nested collection counts toward its own depth limit and toward its ancestors' element
budgets.

**S-383 — Cancellation.** Any collection computation may be cancelled at an element boundary
(S-375). Cancellation never leaves a half-built eager collection reachable by the program.

**S-384 — Serialization.** A collection is serializable when its element type is serializable.
Serialization is a pure function from a value to text and is provided by the standard library
(Part XX); it is not a language construct. The canonical serialized form of a collection is a JSON
array, of a set a JSON array in traversal order, and of a quantity an object with `value` and `unit`.

**S-385 — Serialization is total or failing.** Serializing a value that contains a non-serializable
element (an open handle, a device, a reference to an entity without a declared key) is
`NotSerializable`; the serializer never emits a placeholder.

---

# Part VII — Conditions and Control Flow

## 44. Conditional statements

**S-386 — If statement.** The canonical form is:

```natura
If the student passes
    Add the student to the successful students.
The condition ends.
```

`If` is followed by a Boolean expression, then a block, then the end marker `The condition ends.` The
block is a scope; declarations inside it do not escape (Part XIV).

**S-387 — Otherwise binding.** `Otherwise` on its own line binds to the nearest enclosing, still-open
conditional that has no `Otherwise` branch (C-04). `Otherwise` with no such conditional is
`MisplacedOtherwise`. `Otherwise` never attaches across an end marker.

```natura
If the student passes
    Add the student to the successful students.
Otherwise
    Record the failure.
The condition ends.
```

**S-388 — Multiple branches.** A chain is written with `Otherwise, if`:

```natura
If the score is at least 90
    Store "excellent" as the grade.
Otherwise, if the score is at least 60
    Store "passing" as the grade.
Otherwise
    Store "failing" as the grade.
The condition ends.
```

`Otherwise, if` and `Otherwise if` are equivalent. The chain is a single conditional with one end
marker; branches are evaluated in order and the first satisfied branch runs alone.

**S-389 — Exhaustiveness.** A conditional used for its value must be exhaustive (S-401). A conditional
used as a statement need not be.

**S-390 — Compound conditions.** Conditions compose with `and`, `or`, and `not` (Part IX) and are
evaluated left to right with short-circuiting: `and` stops at the first false operand, `or` at the
first true operand. Because operands must be pure, short-circuiting cannot change observable behaviour.

**S-391 — Boolean requirement.** A condition must have type `Boolean`. Natura has no truthiness: a
text, number, collection, or optional value is not a condition; using one is `NotBoolean`. The empty
text, `0`, and `[]` are values, not falsehoods.

**S-392 — Nested conditions.** A conditional may contain another. Each requires its own end marker, and
they must close in last-opened, first-closed order (S-07 preserved). An end marker closing the wrong
nesting level is `MisplacedEndMarker`.

**S-393 — Single-statement guard.** `If ⟨condition⟩, ⟨statement⟩.` is an approved variant of a
one-statement conditional and introduces no new semantics.

**S-394 — Evaluation once.** A condition is evaluated exactly once, before its block runs. A condition
whose value could change on re-evaluation would have to declare the effect that makes it so, so a
re-evaluation difference is always a declared effect and never a hidden one.

## 45. Pattern matching

**S-395 — Match statement.** `Match ⟨value⟩ against:` introduces a description block of cases, closed by
`The condition ends.`:

```natura
Match the enrollment status against:
    when active
        Record the attendance.
    when suspended
        Record the suspension.
    otherwise
        Record the unknown status.
The condition ends.
```

**S-396 — Case forms.** A case is `when ⟨pattern⟩` followed by a block. A pattern is a literal, a
declared constant, a type test (`a Student`), a union member, or `nothing`. Duplicate patterns are
`DuplicateCase`. Patterns are tested in written order; the first match runs.

**S-397 — Exhaustiveness of matching.** A `Match` over a union, an optional, or a type hierarchy must
cover every possibility or end with `otherwise`. A non-exhaustive match is `NonExhaustiveMatch` at
compile time — Natura rejects it rather than failing at run time.

**S-398 — Match as an expression.** A `Match` produces a value when every case block ends with a result
expression of a compatible type (S-401).

## 46. Conditional expressions

**S-399 — Conditional expression.** `⟨a⟩ if ⟨condition⟩, otherwise ⟨b⟩` is an expression. It is
right-associative and may not contain an effectful operand.

**S-400 — Fallback.** `⟨expression⟩, or nothing` yields an optional value (S-358). `⟨a⟩, or ⟨b⟩`
requires identical types and is a conditional expression whose condition is "`a` is present".

**S-401 — Branch typing.** The two branches of a conditional expression must have the same type, or must
unify to a single declared union or optional type. Otherwise `IncompatibleBranches`. Natura never
invents a common supertype for unrelated types.

## 47. Early termination

**S-402 — Return.** `Return ⟨expression⟩.` ends the current task and produces that value. `Return.` ends
a unit-returning task. `Return` outside a task is `ReturnOutsideTask`.

**S-403 — Stop.** `Stop the iteration.` ends the innermost enclosing iteration (Part VIII).
`Stop the attempt.` ends the innermost `Try`. Each form names its target, so a `Stop` is never
ambiguous.

**S-404 — Early exit from nested blocks.** `Return` exits every enclosing block up to the task boundary;
`Stop` exits only its named construct. There is no `goto`-like jump in 0.5.

**S-405 — Unreachable statements.** A statement after `Return` or `Stop` in the same block is
`UnreachableCode`, reported as a warning; if the unreachable statement is a declaration it is an error,
because the declaration would be silently unused.

## 48. Control-flow determinism

**S-406 — Deterministic branch selection.** Selection is a pure function of the condition value and the
written order (S-31 preserved). No branch depends on evaluation timing, map ordering, or implementation
preference.

**S-407 — Structured control flow.** Every control construct has one entry and one normal exit, and is
closed by its end marker or by the end of its declaration body; control never enters a block in the
middle. This is what makes scope (Part XIV) and effect checking (Part XVI) decidable.

**S-408 — Exits are named.** The only non-local exits are `Return` and `Stop`, and each names its
target construct (S-403).

---

# Part VIII — Iteration and Repetition

## 49. Iteration forms

**S-409 — Iteration over a collection.** The canonical form is:

```natura
For each student in the class
    Calculate the student's final score.
    Record the student's result.
The iteration ends.
```

`For each ⟨element⟩ in ⟨collection⟩` introduces a block, closed by `The iteration ends.`

**S-410 — Iteration variable.** The iteration variable names one element per step. It is a new,
immutable binding on every step, block-scoped to the iteration body (S-268). Assigning it is
`ImmutableBinding`; the way to transform an element is to produce a new value (S-343).

**S-411 — Position clause.** `For each ⟨element⟩ at position ⟨n⟩ in ⟨collection⟩` also binds the
one-based position (S-370). The position binding is likewise immutable and per-step.

**S-412 — Fixed repetition.** `Repeat ⟨count⟩ times` repeats its block exactly `count` times. `count`
must be a non-negative `Integer`; a negative count is `NegativeRepeat`. `Repeat 0 times` runs the block
zero times, which is legal and is not an error.

**S-413 — Conditional repetition.** `While ⟨condition⟩` repeats while the condition holds, testing before
each step. `Repeat until ⟨condition⟩` repeats until the condition holds, testing after each step, so its
block always runs at least once.

**S-414 — Repetition and state.** A `while` condition is re-evaluated before every step (contrast
S-394, which fixes a conditional's condition to one evaluation). Because re-evaluation is observable,
the condition and the body must together constitute a pure computation or must declare the effects that
make re-evaluation meaningful; a loop that reads a clock must declare it.

**S-415 — Early exit and skip.** `Stop the iteration.` ends the innermost iteration (S-403).
`Skip to the next ⟨element⟩.` abandons the rest of the current step and continues with the next. `Skip`
outside an iteration is `SkipOutsideIteration`.

**S-416 — Named iteration targets.** Where nested iterations need a non-innermost exit, the iteration is
named: `For each student in the class, called the student loop`. `Stop the student loop.` then names its
target explicitly. There is no anonymous non-local exit.

**S-417 — Nested iteration.** Iterations nest to any depth subject to resource limits. Each requires its
own end marker and closes in LIFO order (S-07, S-392).

## 50. Iteration over lazy and infinite sources

**S-418 — Lazy iteration.** Iterating a lazy collection consumes it in traversal order, producing the same
sequence as iterating its materialized form (S-373). The laziness is invisible to the body.

**S-419 — Infinite iteration.** Iterating an infinite collection is legal only when the iteration has a
guaranteed bound: an enclosing `Repeat ⟨n⟩ times`, a `Stop` reachable on every path, or a bounded
`Find`/`Take` form. Otherwise it is `UnboundedIteration` at compile time where statically evident, and
`ExecutionLimit` at run time otherwise (S-377).

**S-420 — Parallel iteration.** `For each … in parallel` runs the body concurrently for different
elements. It is permitted only when the body is pure (S-380). Results that must be collected are
collected in input order (S-379), never in completion order.

**S-421 — Concurrent mutation during iteration.** Mutating the collection being iterated is
`ConcurrentModification`. The fix is to iterate over a copy (`For each student in a copy of the class`)
or to collect changes and apply them after the loop.

## 51. Errors and lifetime in iteration

**S-422 — Error in a step.** An unhandled error in a step stops the iteration and propagates (S-307).
Continuing after a failure requires an explicit `Try` inside the body, so skipping failures is always
written down (AX-4).

**S-423 — Partial results on failure.** A loop that accumulates into a collection and fails mid-way
leaves the accumulated collection unchanged from the last committed statement; there is no partial
append visible from the failing statement (S-362).

**S-424 — Iteration scope.** The iteration variable, the position binding, and any declaration inside the
body are scoped to one step. A value needed after the loop must be declared before it and transitioned
inside it. Declaring a name inside the body and reading it after the loop is `UnresolvedReference`.

## 52. Termination

**S-425 — Termination obligation.** `Repeat ⟨n⟩ times` always terminates because `n` is fixed at entry.
`While` and `Repeat until` terminate only if the program guarantees progress. Natura does not prove
termination; it guarantees (a) that the condition is the only thing that decides continuation, (b) that
every step is observable in the state version, and (c) that execution limits apply (S-324, S-381).

**S-426 — Progress is not inferred.** The compiler never assumes a loop makes progress. A loop whose body
cannot change the condition's inputs is `NoProgress` — a warning, not an error, because the loop may
still be intended to run under an external change that is declared as an effect.

**S-427 — Iteration determinism.** Steps execute in the collection's traversal order (S-338), and a
completed iteration produces the same state and the same collected values on every run with identical
inputs (S-101 preserved).

---

# Part IX — Queries and Expressions

## 53. Queries

**S-428 — Query statements.** A query is a statement that obtains information without changing state:

| Form | Result type |
|---|---|
| `Find all ⟨X⟩ whose ⟨c⟩.` | collection of `⟨X⟩` (S-336) |
| `Find the first ⟨X⟩ whose ⟨c⟩.` | optional `⟨X⟩` |
| `Which ⟨X⟩ has the ⟨property⟩?` | optional `⟨X⟩` |
| `How many ⟨X⟩ ⟨condition⟩?` | `Integer` |
| `What is the ⟨aggregate⟩ of ⟨C⟩?` | the aggregate's type (S-356) |
| `Is ⟨condition⟩?` | `Boolean` |

**S-429 — Query binding.** A query statement must bind its result:
`Store the students who passed as the passing students.` A bare query whose result is unused is
`DiscardedQuery`, because discarding information is almost always a mistake and, when it is intended,
the program can say so by binding and ignoring under an explicit name.

A query statement's result is bound by the immediately following `Store the result as ⟨name⟩`, the handle form
of S-300: `Find the first score whose is greater than 90.` followed by `Store the result as the best score.`
binds the query's result. Between the query and the `Store`, no other statement may appear.

**S-430 — Query purity.** A query is pure: it reads one snapshot (S-273) and changes nothing (S-99
preserved). A query that would need an effect (reading a file, calling a network service) is not a query
but an action, and must be written as a task invocation.

**S-431 — Query result types.** Every query has a determinate result type (S-61 preserved). `Which …?`
and `Find the first` return optional values because a match may not exist; `How many …?` returns `0`
rather than a failure, because zero is a real answer.

**S-432 — Definite queries.** `Which ⟨X⟩ has the ⟨property⟩?` requires the property to exist on the type
and to be ordered or comparable for `highest`/`lowest`: `Which student has the highest score?`. Ties are
resolved by traversal order, so the answer is deterministic (S-338).

**S-433 — Queries inside expressions.** A query may appear where a value is required, but only when its
form is expression-shaped (S-336, S-356). Statement-shaped queries (`How many …?`) bind before use.

## 54. Arithmetic

**S-434 — Arithmetic operators.** The canonical operators are:

| Operator | Words | Symbol |
|---|---|---|
| Addition | `plus` | `+` |
| Subtraction | `minus` | `-` |
| Multiplication | `multiplied by` | `*` |
| Division | `divided by` | `/` |
| Integer quotient | `the quotient of ⟨a⟩ and ⟨b⟩` | — |
| Remainder | `the remainder of ⟨a⟩ divided by ⟨b⟩` | `%` (reserved symbol form) |
| Negation | `minus ⟨a⟩`, `negative ⟨a⟩` | unary `-` |
| Text concatenation | `followed by` | — |

Symbols are approved variants of the words wherever the table lists them (AX-3).

**S-435 — Division semantics.** `divided by` produces `Decimal` for numeric operands: `7 divided by 2`
is `3.5`. Truncating integer division is spelled explicitly as `the quotient of 7 and 2`, which is `3`,
and `the remainder of 7 divided by 2`, which is `1`. This removes silent truncation entirely.

**S-436 — Division by zero.** Any division or remainder by zero is `DivisionByZero` at run time. It is
not `nothing`, not infinity, and not a saturated value.

**S-437 — Overflow.** Integer arithmetic that exceeds the implementation's range is `NumericOverflow`. It
never wraps silently. An implementation must either raise the error or use arbitrary-precision integers,
and must document which; the observable difference is that a wrapping implementation is non-conforming.

**S-438 — Mixed numeric operands.** `Integer` combines with `Decimal` by widening the integer to a
decimal. Combining a number with a quantity is `DimensionMismatch` unless the quantity is converted
explicitly (S-183). Combining texts with `plus` is `TypeMismatch`; use `followed by`.

**S-439 — Arithmetic on quantities.** Quantity arithmetic follows S-181: same dimension for addition and
subtraction, product/quotient dimensions for multiplication and division. Duration arithmetic is Part
XII.

## 55. Comparison

**S-440 — Comparison operators.** `is equal to`, `is not equal to`, `is greater than`, `is less than`,
`is at least`, `is at most`, `is between ⟨a⟩ and ⟨b⟩` (inclusive), `is in` (membership, S-341), and
`is the same as` (identity, S-234). `equals`, `≠`-style forms, and `>=`-style forms are **not** Natura
syntax.

**S-441 — Comparability.** `is greater than`, `is less than`, `is at least`, `is at most`, and `is
between` require operands of a type that declares an order (S-347). Comparing an unordered type is
`NotOrdered`. Comparing values of different types is `Incomparable` unless one of Part XIII's safe
conversions applies.

**S-442 — No chained comparison.** `1 < x < 10` has no Natura form and `⟨a⟩ is less than ⟨b⟩ is less
than ⟨c⟩` is `ChainedComparison`. The correct expression is `⟨x⟩ is between 1 and 10`.

**S-443 — Equality of optionals.** `nothing is equal to nothing` is true. `nothing is equal to ⟨v⟩` is
false for any value. Comparing an optional with a non-optional value is allowed and yields false when the
optional is absent; it is never a type error, because that would make presence tests awkward.

## 56. Logical operators

**S-444 — Logical operators.** `and`, `or`, `not`. Operands must be `Boolean` (S-391). `and` and `or`
short-circuit left to right (S-390).

**S-445 — No bitwise or arithmetic overload.** `and`, `or`, and `not` are logical only. They never operate
on numbers or collections; the collection forms are `any` and `all` (S-356).

**S-446 — De Morgan and formatting.** A formatter must preserve the written operator structure; it must
not rewrite `not (a and b)` into `not a or not b`, because the program text is the program.

**S-447 — Precedence of `not`.** `not` binds tighter than `and` and `or` but looser than comparison, so
`not a is equal to b` means `not (a is equal to b)`. Where this differs from intuition, parentheses are
mandatory by style, and the formatter inserts none.

## 57. Precedence and associativity

**S-448 — Precedence table.** From tightest to loosest:

| Level | Operators | Associativity |
|---|---|---|
| 1 | primary: literal, name, parenthesis, `X's P`, `the P of X`, aggregate heads, `the result of …` | — |
| 2 | postfix modifiers: `converted to ⟨T⟩`, `, or nothing`, `at position ⟨n⟩` | left |
| 3 | unary: `not`, unary `minus`, `negative` | right |
| 4 | `multiplied by`, `divided by`, `the quotient of … and …`, `the remainder of … divided by …` | left |
| 5 | `plus`, `minus`, `followed by` | left |
| 6 | comparisons, `is in`, `is between … and …`, `is the same as` | **non-associative** |
| 7 | `and` | left |
| 8 | `or` | left |
| 9 | conditional expression (`… if …, otherwise …`) | right |

**S-449 — Parentheses override.** `( ⟨expression⟩ )` groups explicitly at any level and is the sanctioned
way to resolve any doubt. A formatter must not remove parentheses. The same rule governs parentheses inside a
type expression (S-524, S-708).

**S-450 — Non-associative comparison.** Because level 6 is non-associative, `a is less than b is less
than c` is a syntax error, not a left-folded expression (S-442).

**S-451 — The `between … and …` exception.** Inside `is between ⟨a⟩ and ⟨b⟩`, the `and` belongs to the
operator and not to a logical conjunction. Therefore `x is between 1 and 10 and y is 5` parses as
`(x is between 1 and 10) and (y is 5)`, and `x is between 1 and (10 and y)` is impossible. To place a
logical `and` inside a bound, parentheses are required.

**S-452 — Unary minus and subtraction.** A `-` is unary when it begins an expression or follows an
operator or `(`; otherwise it is binary. `a - -b` is legal and means `a - (-b)`; `a --b` is
`AmbiguousMinus`.

## 58. Evaluation and typing of expressions

**S-453 — Left-to-right evaluation.** Operands of every binary operator are evaluated left to right, except
where short-circuiting skips the right operand (S-390). Function-like forms (`the count of C`) evaluate
their operand before the operator applies.

**S-454 — Purity of expressions.** An expression may not perform an effect. Any operation that reads a
file, network, clock, random source, database, device, or mutable shared state is a statement, not an
expression (D-012). This is what allows every expression to appear anywhere a value is expected, without
hidden ordering.

**S-455 — Determinism of expressions.** Given the same snapshot and the same operands, an expression yields
the same value (AX-2). The only impure inputs — time and randomness — enter through statements and are
then carried as ordinary values.

**S-456 — Expression type inference.** The type of an expression is computed bottom-up from operand types
and operator signatures, with one top-down step: a literal whose type is not fixed by its form takes the
type required by its context (S-167). Inference never consults a later statement and never guesses between
unrelated types.

**S-457 — No implicit effectful conversion.** Converting between types is either safe and implicit
(Part XIII) or explicit (`converted to`). An expression never triggers an effectful conversion, because
that would be an effect hidden inside a value.

---

# Part X — Rules and Constraints

S-128 … S-137 are confirmed and remain in force. This Part adds composition, entity
quantification, timing, and reporting.

## 59. Rule declarations and bodies

**S-458 — Rule body.** A rule body contains one or more condition sentences and at most one
evaluation-mode directive. A condition sentence is either a quantified statement
(`Every …, ` `Some …, ` `No …`) or a comparison of aggregates.

**S-459 — Condition sentences.** The canonical condition forms are:

| Form | Meaning |
|---|---|
| `Every ⟨X⟩ in ⟨C⟩ must ⟨condition⟩.` | universal over a collection |
| `Some ⟨X⟩ in ⟨C⟩ must ⟨condition⟩.` | existential over a collection |
| `No ⟨X⟩ in ⟨C⟩ may ⟨condition⟩.` | negative over a collection |
| `Every ⟨T⟩ must ⟨condition⟩.` | universal over all entities of a type |
| `The ⟨aggregate⟩ of ⟨C⟩ must ⟨comparison⟩.` | aggregate constraint |
| `⟨a⟩ must ⟨comparison⟩ ⟨b⟩.` | single relational constraint |

`may` in a negative form is a prohibition, not a permission: `No score may be negative` means the
condition `a score is negative` must be false for every score.

**S-460 — Quantifier scope.** The variable introduced by a quantifier is bound inside that sentence
only. Two sentences in one rule body do not share quantified variables; sharing is expressed by
quantifying twice or by referring to a named collection.

**S-461 — Quantifier semantics.** `Every`, `Some`, and `No` follow standard logic, including over empty
collections: `Every` is true, `Some` is false, `No` is true (S-132 preserved). A rule that needs a
non-empty collection states a cardinality constraint separately (S-330).

## 60. Composition and dependency

**S-462 — Conjunction.** Multiple condition sentences in one rule body are conjoined: the rule holds only
if all hold. A violation names the specific sentence that failed.

**S-463 — Rule reference.** A rule may require another rule by name:
`This rule also requires ⟨rule name⟩.` The referenced rule's conditions are conjoined. A rule that
references itself, directly or transitively, is `RuleCycle` (S-28 preserved).

**S-464 — Rule dependency graph.** The compiler records every rule's dependencies — the rules it
requires, the types and collections it reads, and the derived properties it touches — and uses that graph
for `on change` reevaluation (S-134 preserved).

**S-465 — Rule recursion.** Explicit recursive rules are `Reserved` (`Q-021`). Ordinary rules may be
neither directly nor indirectly recursive (S-28 preserved).

## 61. Evaluation

**S-466 — Mode directive.** `Evaluate on demand.` (default), `Evaluate on change.`, `Evaluate before
commit.` (S-134 preserved). A rule without a directive is `on demand`.

**S-467 — On-demand evaluation.** The rule is evaluated when a program explicitly asks for its status:
`Check the rule Valid examination scores.` The result is a rule status value (S-471).

**S-468 — On-change evaluation.** The runtime reevaluates the rule whenever the state version changes in a
way that touches one of its dependencies (S-464). The rule's status is updated; violations are reported
through the enclosing declaration's error channel (S-137 preserved).

**S-469 — Before-commit evaluation.** The rule is evaluated against the proposed change set before it
commits. A violation rejects the change (`RuleRejected`) and leaves state unchanged (S-137, S-244). All
`before commit` rules for the touched declarations are evaluated in a deterministic order: by module,
then by declaration order within the module.

**S-470 — Snapshot.** Every evaluation observes exactly one snapshot (S-133 preserved). A rule never
observes a change set in progress (S-273).

**S-471 — Rule status.** A rule status is one of `Holds`, `Violated`, or `NotEvaluated`, plus, when
violated, a list of violations each naming the quantified sentence, the offending entity or element, and
the offending values. A status is a value of type `RuleStatus` and may be stored and inspected.

**S-472 — Violation is not an error.** A violated rule produces a status, not an exception. Turning a
violation into a failure requires an explicit branch
(`If the rule is violated, Return an error …`). This keeps "the data is invalid" separate from "the
program failed" (S-55 preserved).

## 62. Purity, determinism, and limits

**S-473 — Rule purity.** A rule performs no effects and invokes no effectful task (S-136 preserved). It may
invoke a pure task, because a pure task is a computation.

**S-474 — Determinism.** Given the same snapshot, a rule yields the same status (S-31 preserved).
Traversal order for quantifiers is the collection's traversal order (S-338), and violations are reported
in that order.

**S-475 — Evaluation limits.** Rule evaluation is subject to the same time and memory limits as any other
computation (S-324). Exceeding a limit during a `before commit` evaluation rejects the change with
`EvaluationLimitExceeded`, never by assuming the rule holds.

**S-476 — Interaction with tasks.** A task may check a rule but may not rely on a rule to repair data
(S-136 preserved). Where repair is needed, a task is declared for it, and the rule's violation is what
triggers the decision to call that task.

**S-477 — Interaction with events.** A rule may be evaluated in response to an event handler, but the rule
itself never raises an event (S-136 preserved). Event dispatch is Part XI.

**S-478 — Unnamed rules.** 0.5.1 has no surface for an unnamed rule. A condition sentence outside any `Rule:`
header — the form `A student passes when their score is at least 60.` — has no grammar production, so it is
`UnclassifiableStatement` (S-175) and no example may use it. A rule is written `Rule: ⟨name⟩` followed by its
condition sentence; that is the only accepted form, and it is what the sentence would denote (S-215, S-458).
The unnamed form is deferred rather than guessed at: no rule states what the trailing `when` clause means, what
name the canonical form would take, or how an unnamed rule is referenced by position (Q-045).

---

# Part XI — Events and Reactive Behaviour

Part XI was absent from 0.4 except as an example. It is specified here in full, and it begins by
answering the question 0.4 left open: **a state change is not an event**.

## 63. Event declarations

**S-479 — Event structure.** An event declaration is a name, exactly one trigger clause, and one handler
body:

```natura
Event: Score changed

Whenever a student's score changes

Record the change in the audit log.
```

The trigger clause is recognized by its leading word (`Whenever`, `When`, `Every`, `At`, `After`). The body
ends by S-191 or by `The event ends.`

**S-480 — Trigger kinds.** Natura has exactly three trigger kinds (C-13):

| Kind | Clause | Fires when |
|---|---|---|
| Change trigger | `Whenever ⟨subject⟩'s ⟨property⟩ changes` / `becomes ⟨value⟩` | a committed change set altered that property |
| Occurrence trigger | `Whenever ⟨name⟩ is raised` | a `Raise` statement raised that event |
| Schedule trigger | `Every ⟨time expression⟩` / `At ⟨time expression⟩` | the clock reached a declared point (Part XII) |

**S-481 — Change triggers observe commits, not writes.** A change trigger fires once per committed change
set that altered the observed property, after the commit, against the post-commit snapshot. It never fires
for a rejected or rolled-back transition (S-264, S-469). A change set that alters the property several
times still produces one firing, with the old value and the final new value.

**S-482 — Occurrence triggers are raised explicitly.** `Raise ⟨event name⟩ with ⟨payload⟩.` fires an
occurrence-triggered event. Raising is an effect (`Notifications` category, Part XVI). An occurrence trigger
never fires because of a state change; the two kinds are disjoint.

**S-483 — No implicit events.** A state change does not automatically create an event (C-13). A program
wanting reactive behaviour declares an event whose trigger observes the state; a program wanting an explicit
signal raises an occurrence event. There is no third, automatic mechanism.

**S-484 — Payload.** An event may declare a payload:
`Whenever a student's score changes, carrying the student and the old score and the new score`.
Change triggers always receive `the subject`, `the old value`, and `the new value`, whether or not a payload
is declared. Occurrence triggers receive exactly the raised payload; a mismatch is `PayloadMismatch`.

## 64. Handlers

**S-485 — Handler body.** The handler body is a block scope (Part XIV). It may read the payload, perform
actions, and invoke tasks. Names declared in the handler are local to one firing.

**S-486 — Handler effects.** A handler may perform effects only if the event declares them in an `Effects:`
section. An undeclared effect in a handler is `UndeclaredEffect` (S-45 preserved in scope). There is no
reactive escape from the effect system.

**S-487 — Handlers may act; rules may not.** Unlike rules, handlers may act (S-136 applies to rules only).
This is the intended division of labour: rules decide, handlers and tasks act.

**S-488 — Handler failure.** An unhandled error in a handler does not cancel the change that triggered it —
the commit has already happened (S-481). The error is reported to the event's error channel and remaining
handlers for that event continue unless the event declares `stop on failure`.

**S-489 — Retry.**
*Status: Withdrawn in 0.5.1 (D-079). Not part of the language.*

0.5.1 provides no retry capability for event handlers. This rule declared a bounded retry policy attached to a
handler, but the execution model of such a policy was never stated: which snapshot a repeated attempt observes
(S-481 fixes a post-commit snapshot per firing), whether handler locals are re-created per attempt (S-485 makes
them local to one firing), whether handler writes roll back (S-488 and S-576 give no rollback), and how a repeat
is recognised (S-493 promises `the firing identity`, which no production expresses). A construct whose
behaviour cannot be determined is not accepted (S-690), so `retryClause` is not reachable from `eventDecl`.
Handler retry is a reserved future design question (Q-035). Attempt retry (S-567, S-696 … S-701) is a different
mechanism and is unaffected.

**S-490 — Handler cancellation.** A handler may be cancelled like any task (S-321). Cancellation never rolls
back the triggering commit (S-323).

## 65. Delivery, ordering, and duplication

**S-491 — Delivery guarantee.** Within one run, an event fired once is delivered to each registered handler
at least once, and to a handler that completes successfully exactly once. Delivery never silently drops a
firing; an undeliverable firing caused by a failed handler is reported.

**S-492 — Ordering.** Firings of one event are delivered in the order their triggers occurred: for change
triggers the commit order of the state versions (S-274), for occurrence triggers the order of the `Raise`
statements. Ordering across different events is not guaranteed and must not be relied upon.

**S-493 — Duplicate suppression.** One commit produces at most one firing per (event, handler, subject)
triple. A firing is delivered to a handler once; it is not redelivered after a handler failure, because handler
retry is withdrawn (S-489). The failure is reported instead (S-488, S-491).

**S-494 — Propagation.** An event raised inside a handler does not fire nested events synchronously; it is
queued and delivered after the current handler completes. This prevents unbounded synchronous cascades and is
why ordering is per-event rather than global.

**S-495 — Concurrency.** Handlers of one event run sequentially in ordering order by default. `in parallel`
may be declared for independent handlers; a parallel handler may not write shared state except through
`Shared` (S-270).

## 66. Lifecycle and external events

**S-496 — Lifetime.** An event declaration is active for the whole run. Subscribing and unsubscribing at run
time are `Reserved`; a program needing conditional reactivity branches inside the handler.

**S-497 — External events.** An event may be triggered by an external source:
`Whenever the message queue delivers a message`. Such a trigger requires a declared effect in the `External`
category (Part XVI) and a declared validation schema for the payload. An unvalidated external payload is
`UnvalidatedExternalInput` (S-520).

**S-498 — Collection change triggers.** `Whenever the scores change` observes the whole collection and fires
once per commit that altered it, exposing `the added elements`, `the removed elements`, and
`the old collection`. It does not fire per element.

**S-499 — Events and rules.** An event may check a rule and branch on the status (S-477). A rule never raises
an event (S-136). The canonical combination is: change → event → check rule → act or report.

**S-500 — Events and tasks.** A handler that needs substantial work invokes a task rather than inlining a
long computation, because handler bodies are ordered and would delay other firings of the same event.

---

# Part XII — Time and Scheduling

Time is where descriptive languages usually become ambiguous. Natura's rule is that **every temporal
expression resolves to exactly one instant, interval, or duration, in a named time zone.**

## 67. Time values and literals

**S-501 — Calendar literal forms.** Natura has three calendar literals, all ISO 8601 shaped:

| Form | Example | Type |
|---|---|---|
| Date | `2026-12-04` | `Date` |
| Time of day | `09:00`, `09:00:30.5` | `TimeOfDay` |
| Instant | `2026-12-04T09:00Z`, `2026-12-04T09:00+01:00` | `Instant` |

An instant literal must carry an offset or `Z`. A date or time-of-day literal without a zone is a
*local* value and only becomes an instant through an explicit zone (S-503). Locale formats
(`12/04/2026`, `4 December 2026`) are **not** Natura syntax; a text-to-date parse is a standard-library
call with an explicit format.

**S-502 — Time types.** `Date`, `TimeOfDay`, `Instant`, `Duration`, `TimeZone`, and `Interval`
(two instants). `Instant` is a UTC point in time; `Date` and `TimeOfDay` are zone-free local values.

**S-503 — Zone requirement.** Converting between `Instant` and `Date`/`TimeOfDay` requires a named zone:
`the date of ⟨instant⟩ in the Europe/Berlin zone`. There is no implicit system zone. A conversion without a
zone is `ZoneRequired`.

**S-504 — Zone identity.** A zone is named by its IANA identifier and resolved from the runtime's time zone
database, whose version the implementation must report. A zone name absent from the database is
`UnknownZone`.

**S-505 — Instant arithmetic.** `⟨instant⟩ plus ⟨duration⟩` and `⟨instant⟩ minus ⟨duration⟩` are defined
only for exact durations (S-184). Adding a calendar duration to an instant requires calendar arithmetic
(S-506).

**S-506 — Calendar arithmetic.** `⟨date⟩ plus ⟨calendar duration⟩` adds calendar months or years by calendar
rules, clamping to the last day of the target month (`2026-01-31 plus 1 month` is `2026-02-28`). This is
the only place a duration's length depends on a reference date, and the rule is fixed so it is testable.

**S-507 — Clock changes.** When a local time is nonexistent (spring forward) or ambiguous (fall back):

- A nonexistent local time is `NonexistentLocalTime` unless the expression says `shifting forward` or
  `shifting backward`.
- An ambiguous local time is `AmbiguousLocalTime` unless the expression says `the earlier occurrence` or
  `the later occurrence`.

There is no default. A schedule that could fall into either case must state its policy (C-18).

**S-508 — Ordering.** Instants are totally ordered. Dates are totally ordered. Durations are totally
ordered after conversion within their kind, and an exact duration may not be compared with a calendar
duration (`IncomparableDurations`).

## 68. Clocks

**S-509 — Clock read is a statement.** `Store the current instant as ⟨name⟩.` reads the clock. It is a
statement, not an expression, because S-454 forbids effects inside expressions. Reading the clock requires
the `Time` effect (Part XVI) unless the declaration pins a logical clock (S-511).

**S-510 — Clock sources.** `the system clock` is the default. `⟨name⟩` may name another declared clock:
`using the clock the test clock`. A clock is a declared resource, not an implicit global.

**S-511 — Logical clock.** A logical clock advances only when the program advances it:
`Advance the test clock by ⟨duration⟩.` Under a logical clock, every time-dependent computation is
reproducible, which is how time-dependent behaviour is tested deterministically (S-515). Advancing a
declared clock is not a capability: S-585's operation words name no operation for it, so no `Effects:`
entry can state it and none is required. The clock is itself a declared resource (S-510), and a
declaration that pins it names it explicitly (S-512). Reading a clock is a different matter and still
requires the `Time` effect where S-509 requires one.

**S-512 — Pinned clock.** A task may declare `Use the clock ⟨name⟩.` as a directive (S-225). Every clock
read inside it then reads that clock, including reads inside called tasks unless the callee pins its own.

**S-513 — No cached time.** A clock is read at the statement, never implicitly at the start of a task. Two
reads in one task may return different instants unless a logical clock is pinned; a task that requires one
consistent "now" reads it once and passes the value.

## 69. Scheduling and recurrence

**S-514 — Schedule expression.** A schedule names a recurrence, a zone, and a policy:

```natura
Every day at 09:00 in the Europe/Berlin zone.
```

`Every ⟨period⟩ at ⟨time-of-day⟩` is the canonical recurrence. The zone is mandatory for any recurrence
that names a local time of day.

**S-515 — Deterministic testing.** With a logical clock (S-511), a recurrence produces exactly the
instants that the clock's advancement implies, so a test can assert firing times exactly. With the system
clock, a recurrence still produces the same *sequence* of instants for the same starting point and zone
data, so behaviour is reproducible given the same inputs.

**S-516 — Missed firings.** A recurrence whose firing was missed (because the run was not active) follows a
declared policy: `skipping missed firings` (default) or `catching up on missed firings`. There is no
implicit catch-up.

**S-517 — Delay and deadline.** `after ⟨duration⟩` schedules a one-time firing relative to the current
instant. `at the latest ⟨instant⟩` declares a deadline; missing it raises `DeadlineExceeded`. A delay of a
negative duration is `NegativeDelay`.

**S-518 — Timer.** `Start a timer for ⟨duration⟩, called ⟨name⟩.` and `Wait for ⟨name⟩.` are the primitive
timed statements; they are effectful (`Time`) and cancellation-aware (S-321).

**S-519 — Determinism.** A schedule that depends on the system clock is reproducible only if the clock
values are reproducible. Natura therefore requires that any test of scheduled behaviour either pins a
logical clock or asserts only on ordering and counts (AX-2).

**S-520 — Historical queries.** Querying state as of a past instant is `Reserved`. Natura 0.5 has no
temporal store; historical data must be captured explicitly by the program.

---

# Part XIII — Type System

## 70. Types

**S-521 — Primitive types.** The primitive types are `Integer`, `Decimal`, `Text`, `Boolean`,
`Quantity`, `Duration`, `Date`, `TimeOfDay`, `Instant`, `TimeZone`, and `Interval`. There is no `Null`
type: absence is expressed only through an optional type (S-523). There is no `Any` and no `Object`; a
value whose type is unknown to the compiler cannot exist.

**S-522 — Collection types.** `a collection of T`, `a Set of T`, `a lazy collection of T`,
`an infinite collection of T`, each optionally with cardinality and element constraints (Part VI).

**S-523 — Optional type.** `an optional T` is `T` or `nothing`. It is written canonically as
`an optional T`; `a T, which may be nothing` is an approved variant. An optional value must be unwrapped
before use: reading a `T` from an `optional T` requires presence handling (`if the value is present`,
`, or nothing`, or a `Match`), otherwise `UnwrappedOptional`. 0.5 has no implicit unwrapping and no
`!`-style assertion.

**S-524 — Union type.** `a T or a U` (and `either T or U`) is a union of named types. A union value is
tested with `is a T` or `Match`. A union must have at least two distinct members; a union containing an
optional is flattened; duplicate members are removed and reported as `RedundantUnionMember`.

Type expressions are read by precedence, not by guessing (S-449, S-708): `optional` binds tighter than `or`, and
`or` is left-associative, so `A or B or C` is `(A or B) or C` and `optional A or B` is `(optional A) or B`.
`either A or B` is the same union as `A or B` and does not nest; a parenthesised type expression overrides. In a
position that also accepts the logical `or` — the target of `is a` and of `converted to` — a union must be
parenthesised, because the unparenthesised `or` is the logical operator there (S-708, S-709).

**S-525 — Type declaration.** A named type is declared with the `with:` form (S-196) and is nominal
(S-199). Types may extend one parent (S-200).

**S-526 — Constrained type alias.** `A Score is an Integer between 0 and 100.` declares a named
constrained alias: no new members, one underlying type, and one or more constraints. `A Title is Text.`
declares a plain alias. Aliases are nominal too, so a `Score` is not accepted where a plain `Integer` is
required without an explicit conversion — the alias exists precisely to prevent mixing.

**S-527 — No generic types.** 0.5 has no type parameters. Homogeneous collections, unions, and aliases
cover the initial need (`Q-011`).

**S-528 — Recursive types.** A type may refer to itself and to other types mutually (S-24, S-25
preserved). Recursion through a required, non-optional member with no base case is
`UninhabitableType` and is reported as a warning, because it means no value of the type can exist.

## 71. Compatibility and conversion

**S-529 — Nominal compatibility.** A value of type `A` is compatible with type `B` if and only if `A` is
`B`, or `A` extends `B`, or `B` is an optional of `A`, or `B` is a union that contains `A`. No other
structural rule applies. Two distinct types with identical members are incompatible (S-199).

**S-530 — Safe implicit conversions.** Exactly four implicit conversions exist:

| From | To | Condition |
|---|---|---|
| `Integer` | `Decimal` | always (exact) |
| `T` | `optional T` | always |
| `T` | `union containing T` | always |
| `Integer` literal | `Decimal` target | only as literal typing (S-167) |

Nothing else converts implicitly — not text to number, not decimal to integer, not quantity between units
(S-182), not date to instant (S-503).

**S-531 — Explicit conversion.** `⟨expression⟩ converted to ⟨Type⟩` converts explicitly. A conversion
that cannot succeed at run time raises `ConversionFailed`; it never yields `nothing` and is never silently
skipped. Every explicit conversion is total-or-failing, and the standard library defines the exact rules
for text, number, date, and quantity conversions.

**S-532 — Lossy conversion is visible.** Converting `Decimal` to `Integer` truncates toward zero and must
be written explicitly. Converting a quantity to a different unit of the same dimension is explicit and
exact where the factor is exact, and `InexactUnitConversion` where it is not.

**S-533 — No conversion by mention.** A type name in an expression is never a conversion
(`Integer(x)` does not exist). Conversion is `converted to`, or the creation of a new value through a task.

## 72. Checking

**S-534 — Static checking is mandatory.** Every accepted program is fully type-checked before execution.
There is no dynamic-typing escape, no `dynamic` type, and no unchecked cast. Values arriving from outside
the program are validated at the boundary (S-536).

**S-535 — Inference limits.** Local inference covers declaration initializers, expression types, and
result types (S-456). Inference never crosses a task boundary: a parameter type and a result type are
declared or inferred within the declaration, never from call sites. This keeps a task's contract stable
under changes elsewhere (AX-1).

**S-536 — Boundary validation.** A value read from text, a file, the network, a database, or a device has
type `Unvalidated Text` (or an equivalent unvalidated external type) until it is validated against a
declared schema: `Validate ⟨value⟩ as ⟨Type⟩.` A validated value has the declared type; a failed validation
raises `ValidationFailed` with the failing field path. Untrusted data never flows into a typed position
without a validation step (S-520 in Part XVI).

**S-537 — Runtime validation of results.** A task's returned collection or entity is re-checked against its
declared type, cardinality, and constraints before being accepted as a successful result
(S-120 preserved). A violation is `InvalidResult`, not a silent coercion.

**S-538 — Type errors are compile-time.** `TypeMismatch`, `IncompatibleBranches`, `UnwrappedOptional`,
`NotBoolean`, `NotOrdered`, `NotSummable`, `DimensionMismatch`, `Incomparable` are all reported before
execution. A program that reaches the runtime has no remaining type errors.

---

# Part XIV — Scope and References

S-01 … S-35 are confirmed and remain in force. This Part supplies the formal definition that S-05 and S-18
left implicit, and specifies reference resolution including pronouns.

## 73. Scopes and regions

**S-539 — Scope.** A scope is a region of program text in which a set of names is visible. Every scope has
one entry point and one exit point, is entered only through its construct (S-407), and is closed either by
an end marker or by the end of its enclosing declaration body.

**S-540 — Scope kinds.** Natura has five scope kinds: **module**, **declaration region**, **declaration
body**, **control block**, and **step** (one iteration step or one handler firing). Their nesting order is
module ⊃ declaration region ⊃ declaration body ⊃ control block ⊃ step.

**S-541 — Formal definition of "same semantic level".** Two constructs are at the same semantic level if and
only if their nearest enclosing scope is the same scope. This is the definition that S-01, S-02, and S-11
depend on, and it is determined by structure, never by indentation (S-148).

**S-542 — Declaration body versus nested block.** A declaration body (`Task`, `Rule`, `Event`, `Type`,
`Module`) is closed by a same-level declaration, an end marker, or end of file (S-191). A control block
(`If`, `Otherwise`, `For each`, `Repeat`, `While`, `Try`, `Match`, `Transaction`) is nested and requires an
explicit end marker (S-08, revision R-01).

**S-543 — Independent declaration categories.** A `Type`, `Entity`, `Task`, `Rule`, `Event`, or `Module`
declaration inside another declaration's body is not a child of it; it belongs to the enclosing declaration
region (S-18 preserved). A `Type` written inside a `Task` body is therefore hoisted and visible to the whole
module, and any name it uses must resolve in the region (S-201).

**S-544 — Exit and closure.** Leaving a scope removes its names from visibility immediately. A reference
after exit is `UnresolvedReference`, even if the name still denotes a value at run time (for example a
returned entity reference). Values outlive scopes; *names* do not.

## 74. Name resolution

**S-545 — Resolution order.** A name resolves by searching: the innermost enclosing step, then each enclosing
control block from inner to outer, then the declaration body, then the module's declaration region, then the
exports of modules the current module uses, then the standard library. The first scope containing a matching
name wins.

**S-546 — Ambiguity.** If two names in the same scope match equally — possible only through imports — the
reference is `AmbiguousReference` and the diagnostic lists both. The fix is qualification
(`the ⟨name⟩ from ⟨Module⟩`); the compiler never chooses.

**S-547 — Shadowing.** An inner scope may declare a name that shadows an outer one. Shadowing is permitted
for local declarations and forbidden for declaration-region names shadowing an import (`ImportShadowing`),
because that silently changes unrelated code. A linter must warn on shadowing.

**S-548 — Minimal shadowing distance.** A declaration shadows only names declared *before* it in an enclosing
scope, never names declared later in the same scope (which is `DuplicateDeclaration`, S-195). The rule lets a
reader find a binding by scanning upwards only.

**S-549 — Visibility within a block.** Block-scope declarations are visible from their declaration line onward
(S-222). Region-scope declarations are visible throughout the region (S-21), the single exception, which
exists because declarations are discovered before bodies are analysed.

**S-550 — Symbol table.** The compiler keeps a symbol table per scope containing, for each name: category,
type, mutability, declaration site, and provenance (source, import, standard library). The table is the sole
authority for resolution; no other component may guess a binding.

## 75. Contextual references

**S-551 — Pronoun set.** The pronouns are `it`, `its`, `they`, `them`, `their`, `he`, `him`, `his`, `she`,
`her`, and `hers`. They refer to **entities only**, never to values, collections, or tasks. A pronoun whose
intended referent is a value is `PronounWithoutEntity`.

**S-552 — Deterministic antecedent resolution.** A pronoun resolves to the most recent entity-typed
antecedent introduced in the current statement sequence or an enclosing one, preferring:

1. the subject of the immediately preceding statement in the same block;
2. the most recently introduced entity name in the same block;
3. the most recently introduced entity name in the nearest enclosing block.

If two candidates remain at the same step, the reference is `AmbiguousPronoun`; if none exists, it is
`UnresolvedPronoun`.

**S-553 — Explicit reference wins.** An explicit name always takes precedence and is always available
(S-28 preserved). A pronoun a reader could misread should be replaced by the entity's name. A formatter does
not rewrite pronouns, and an assistant may suggest the replacement but may not perform it (AX-4).

**S-554 — Pronoun scope boundary.** A pronoun never crosses a declaration boundary: inside a task body it
cannot refer to an entity introduced outside the task unless that entity is a declared name in the region.
This prevents a task's meaning from depending on where it is textually placed.

**S-555 — `it` under a quantifier.** Inside `For each ⟨x⟩ in ⟨C⟩` and inside a quantified rule sentence, `it`
and `its` refer to the quantified variable. This binds more tightly than S-552 and removes the most common
instance of pronoun ambiguity.

## 76. References and dependencies

**S-556 — Reference classes.** A reference is a name reference (resolved statically), an entity reference (a
value), a task reference (static, not first-class), a module reference (static), or a standard-library
reference (static).

**S-557 — Reference lifetime.** A static reference is valid throughout its scope. An entity reference is valid
while its target is alive (S-249). A task reference is valid for the whole run.

**S-558 — Cycles.** Cycles among declarations are permitted where Part III and Part X allow them (types,
S-528) and forbidden where they are not (tasks S-328, rules S-465, initialization S-229). A cycle diagnostic
reports the full path, not merely the participants.

**S-559 — Dependency graph.** The compiler builds one dependency graph whose edges are typed: type reference,
inheritance, relationship, task invocation, rule requirement, event trigger, initialization. Each edge class
has its own cycle policy, and the graph is the input to the ordering pass (Part XXII).

---

# Part XV — Errors and Safety

## 77. Error taxonomy

**S-560 — Error classes.** Every error belongs to exactly one class, and the class is visible in diagnostics:

| Class | Raised by | Detected |
|---|---|---|
| `Lexical` | tokenizer | compile time |
| `Syntax` | parser | compile time |
| `Semantic` | declaration and scope analysis | compile time |
| `Type` | type checker | compile time |
| `Resolve` | name and reference resolution | compile time |
| `Runtime` | evaluation (division by zero, index, invariant) | run time |
| `External` | effects (file, network, database, device) | run time |
| `Resource` | limits and exhaustion | run time |
| `Permission` | effect enforcement | run time, and compile time where statically decidable |
| `Cancelled` | cancellation | run time |

**S-561 — Error type.** An error has a declared type and a payload. The standard library declares the
built-in error types; a program may declare its own with
`A NotFoundError is an error with: a key, which is Text.` Error types are nominal and are matched by type,
never by message text.

**S-562 — Error identity.** Each raised error is a distinct value with a type, a payload, and a raising site.
Two errors with the same message are different errors (S-55 preserved).

**S-563 — Errors are not results.** An error is never returned as a normal value. A program wanting a
value-or-error result declares an optional result plus an error channel, or uses the standard library's
`Outcome` type. There is no implicit error-to-value conversion anywhere (S-311). Referencing or binding the
error object itself (S-703, S-704) is neither a return nor a conversion: the error keeps its own type and
identity, and it becomes no task's result (S-302).

**S-564 — Propagation default.** An unhandled error propagates outward and stops the current computation
(S-307, S-308 preserved). Handling is always written.

**S-565 — Handling form.** Handling uses `Try` (S-309). The failure branch may test the error:
`If the attempt fails with a NotFoundError` narrows `the error of the attempt` to that type. A failure branch
naming a type the attempt cannot raise is `ImpossibleErrorTest`. This feasibility judgement is the first of
the two checks of S-705.

**S-566 — Exhaustive handling.** Where the failure branch narrows, the enclosing conditional must handle the
remaining error types or fall through to a general failure branch — `Otherwise, if the attempt fails` with no
narrowing test. A narrowing chain with neither is `IncompleteErrorHandling`. A success `Otherwise` branch is not a
general failure branch: it runs only when no error occurred, so it handles no error. Exhaustiveness is judged after
feasibility, and only over the tests that pass it (S-705).

**S-567 — Retry.** `Retry ⟨n⟩ times.` and `Retry ⟨n⟩ times, waiting ⟨duration⟩.` declare a retry policy for the
attempted action of a `Try`. The `waiting` phrase is optional; when it is absent the next attempt begins as soon
as the previous one ends, and there is no implicit wait (S-701). `⟨n⟩` counts additional attempts, so at most
`⟨n⟩ + 1` attempts are made, and the count is fixed at entry, so a retry sequence always terminates (S-697,
S-706). The execution model is S-696 … S-701. Retry is not available to event handlers (S-489 is withdrawn).

**S-568 — Fallback.**
*Status: Withdrawn in 0.5.1 (D-078). Not part of the language.*

0.5.1 has no fallback clause and no fallback operator. A failure branch is an ordinary block of statements
(S-309, S-310), and anything the branch produces is produced by an ordinary statement of that branch — for
example a binding (S-174, S-300). A value that may be absent is expressed by an optional type and its explicit
presence handling (S-400, S-523). The `Use` form this rule defined was withdrawn because no construct consumed a
branch value, so an accepted `Use` clause had no observable effect.

**S-569 — Cancellation.** `Cancelled` is not an error class and is never caught by an error handler. It is
handled by `If the attempt was cancelled` (S-322). Catching it as an error is `CancellationMisuse`.

**S-570 — Resource exhaustion.** Exceeding a limit raises `ResourceExhausted` (class `Resource`) and is
handled like any other error. It is never swallowed by default. A retry of an exhausted resource is unlikely
to succeed; the standard library documents which resources may be retried.

**S-571 — Partial results.** A computation that fails returns no result. A partially built collection or
partially applied change set is rolled back or discarded (S-362, S-423). No API returns "the part that worked"
unless its type says so explicitly.

## 78. Transactions

**S-572 — Transaction block.** `Begin a transaction` opens a block closed by `The transaction ends.` All
state changes inside the block commit together at the end marker, or not at all.

**S-573 — Commit and abort.** The end marker commits. `Abort the transaction.` discards every change made in
the block and exits it. An unhandled error inside the block also discards every change and propagates.

**S-574 — Validation before commit.** Every `before commit` rule whose dependencies were touched runs against
the proposed change set before the commit (S-469). A rejection aborts the transaction (`RuleRejected`) and the
error names the rule and the violating entity.

**S-575 — Atomic visibility.** No other computation observes a transaction's intermediate state. Reads inside
the transaction observe its own uncommitted changes (read-your-writes); reads outside observe only committed
state (S-273).

**S-576 — Effects and rollback.** State changes and pure computation roll back. External effects — a file
written, a message sent, a notification delivered — do **not** roll back (S-323). A transaction that must not
leave external effects behind performs them after commit, and the standard library provides the after-commit
hook for exactly that pattern.

**S-577 — Nested transactions.** A transaction inside a transaction is `NestedTransaction` and is rejected in
0.5. The unit of atomicity is one transaction; composing two requires the outer one.

**S-578 — Transaction determinism.** The commit order, the order of `before commit` evaluation (S-469), and
the resulting state are deterministic functions of the block's statements and the entry state.

## 79. Diagnostics

**S-579 — Diagnostic content.** Every diagnostic reports the error code, the class, the source location (a
range in the original text), the offending text, a human-readable explanation, and — where a repair exists — a
suggested repair the developer may apply. It never applies the repair.

**S-580 — Multiple diagnostics.** The compiler reports every independent error in a pass rather than stopping
at the first, but suppresses cascades: an error caused only by a previously reported error is not reported
again.

**S-581 — No silent recovery.** The compiler never substitutes a value, drops a declaration, or guesses a type
in order to continue. Recovery exists only inside `Try` blocks, in program text (AX-4).

**S-582 — Determinism of diagnostics.** For one source and one compiler version, the set and order of
diagnostics is fixed. Diagnostics are ordered by source position, then by code.

---

# Part XVI — Effects, Permissions, and Security

S-42 … S-51 are confirmed and remain in force. This Part completes the taxonomy, the capability form, and
the enforcement model.

## 80. Effect declarations

**S-583 — Declaration form.** An effectful declaration carries an `Effects:` block whose entries are grouped
by category:

```natura
Task: Generate a report

Effects:
    File access:
        Read files from the reports folder.
        Create files in the reports folder.
    Notifications:
        Send a notification when the report is ready.
```

**S-584 — Category registry.** The effect categories are `File access`, `Network access`, `Database access`,
`Process execution`, `Device access`, `State modification`, `Notifications`, `External events`, `Time`, and
`Secret access`. The registry is closed for 0.5; a new category is a language change.

**S-585 — Capability.** Every effect entry names a capability: a category, an operation, and a scope. The
canonical operation words are `read`, `create`, `write`, `delete`, `list`, `send`, `receive`, `execute`,
`connect`, `open`, and `acquire`. The scope is a literal: a folder path, a host, a table, a device, a
notification target, or `the program state`. The operation is always one of those words, so a
`State modification` entry is written `Write to the program state.`; `Modify` is not an operation word and a
line beginning with it is not an effect entry (S-672).

**S-586 — Scope narrowing.** A capability is exactly as broad as its scope. `Read files from the reports
folder.` does not permit reading `../config`, the root, or a symbolic link that escapes the folder. A scope
that names no location (`Read files.`) is `UnboundedCapability` and is rejected, because it would permit
everything (S-49 preserved).

**S-587 — Effect set.** The effect set of a declaration is the union of its declared capabilities and the
effect sets of everything it invokes. A declaration that invokes another must declare at least the callee's
capabilities (S-51 preserved).

**S-588 — No implicit acquisition.** A declaration's effect set never grows because of what a callee needs;
the caller must declare it. If the caller does not, the program is `UndeclaredEffect` and is rejected
(AX-5).

**S-589 — Least privilege.** Every declaration is pure until it declares otherwise (S-42, S-44 preserved).
There is no ambient authority: the standard library's effectful facilities grant nothing that the caller has
not declared.

**S-590 — Enforcement time.** An effect is checked statically wherever the capability scope is statically
known, and at the boundary otherwise. Runtime enforcement rejects an operation outside the declared scope
with `PermissionDenied` (S-50 preserved).

**S-591 — Denial is explicit.** A denied operation raises `PermissionDenied` naming the attempted capability
and the declaration that lacked it. It never silently degrades, returns empty data, or falls back to a
default.

**S-592 — No escalation through calls.** Calling another task never widens a caller's authority (S-51
preserved, AX-5). A task may be invoked only by a caller that already declares what it needs; a callee cannot
lend its permissions to a caller.

## 81. Security boundaries

**S-593 — Sandbox default.** A program runs with exactly its declared capabilities. Anything not declared is
denied. The runtime must not provide a "development mode" that silently grants more; a test harness declares
the capabilities it needs like any other program.

**S-594 — Secret values.** A value of type `Secret of Text` (written `a secret text`) may be read only inside
a declaration that declares `Secret access`. A secret is never included in a diagnostic, a log line, a
serialization, or a text conversion; attempting it is `SecretDisclosure`. A secret's text content can be used
only where a secret-taking library operation requires it.

**S-595 — Trust boundary.** External input is untrusted until validated (S-536). The compiler treats
`Unvalidated Text` as a distinct type so that an unvalidated value cannot reach a typed position. Marking a
value as validated requires an explicit `Validate` statement, which is the only conversion out of
`Unvalidated Text`.

**S-596 — Process execution.** `Process execution` is the most dangerous category. A capability for it must
name an exact executable and its permitted arguments; a capability that permits arbitrary arguments is
`UnboundedCapability`. Output of a process is untrusted input (S-595).

**S-597 — Network scope.** A `Network access` capability names a host and a protocol. `Send requests to
api.example.com over HTTPS.` does not permit plain HTTP to that host, another host, or another port.

**S-598 — State modification scope.** A `State modification` capability names what may be modified: `the
program state`, a specific module's state, or a specific declared store. Modifying state outside the declared
scope is `PermissionDenied`.

**S-599 — Effect review.** The compiler must be able to print a declaration's effect set, and the printed set
must be complete: an implementation that omits an inherited capability is non-conforming (S-587).

---

# Part XVII — Concurrency and Asynchronous Execution

The model is the one AD-4 fixed: **structured concurrency over immutable values**, no unprotected shared
mutable state, and no implicit threading.

## 82. Execution model

**S-600 — Sequential by default.** Statements and tasks execute in written order (S-301). A program that
declares no parallelism has exactly one order of execution, and that order is its semantics.

**S-601 — Parallel region.** Concurrency is requested explicitly with a block:

```natura
In parallel
    Apply Calculate square to each score.
    Apply Calculate grade to each student.
The block ends.
```

Branches run concurrently. The region ends when every branch has completed, failed, or been cancelled — no
branch is ever detached from its region.

**S-602 — Isolation.** A parallel branch may read program state but may not write it. Its writable state is
its own local state. Writing program state from a branch is `UnsafeSharedAccess` (S-270) unless the write goes
through a declared `Shared` container (S-603).

**S-603 — Shared containers.** `The counter is a shared Integer, initially 0.` declares a container whose read
and update are atomic. `Increase the counter by 1.` on a `Shared` value is one linearizable operation. A
`Shared` value cannot be read-modify-written non-atomically; a compound update is one declared operation.

**S-604 — Linearizability.** Every `Shared` operation takes effect at a single point between its invocation and
its return, and all observers agree on one total order of those points. This is the entire synchronization
model of 0.5: no locks, no mutexes, and no memory-ordering primitives to get wrong.

**S-605 — Channels.** Where branches must exchange data they use a declared channel:
`The results channel is a channel carrying Integers.` `Send ⟨value⟩ to ⟨channel⟩.` and
`Receive from ⟨channel⟩.` are the only operations. A channel carries one declared type; receive blocks until a
value is available or the channel is closed.

**S-606 — Merge order.** A parallel region that collects results merges them in branch-written order, never in
completion order (S-379, S-111 preserved).

**S-607 — Failure propagation.** If one branch fails, the region's remaining branches are cancelled and the
region raises the first failure **in written order**, not the first to occur, so the reported error is
deterministic.

**S-608 — Cancellation propagation.** Cancelling a region cancels its branches at their next cancellation point
(S-321) and waits for them to stop. No branch outlives its region (S-601).

**S-609 — Race freedom.** Because branches cannot write shared state except through atomic `Shared` operations
and cannot share mutable values, a data race cannot be expressed. This is a guarantee, not a convention
(D-013).

**S-610 — Determinism of observable results.** For the same inputs, a program with parallel regions produces the
same results, the same errors, and the same committed state as the same program with the regions executed
sequentially in written order. Only timing differs (S-35 preserved).

**S-611 — Effectful parallelism.** An effectful branch is permitted only inside a region whose declaration lists
the effect, and only when the effects are order-independent: writes to distinct paths, notifications to distinct
targets, inserts at distinct keys. A branch that could conflict is `ConflictingParallelEffects` at compile time
where detectable, and `ConcurrentEffectConflict` at run time otherwise (S-112 preserved).

**S-612 — Asynchrony is not a separate model.** There is no `async`/`await` pair. Starting concurrent work means
entering a parallel region; awaiting means letting the region end. This removes the detached-task failure mode
from the language entirely.

---

# Part XVIII — Memory and Resource Management

## 83. Value lifetime

**S-613 — Value semantics.** Assignment, argument binding, and result transfer copy *values*. Collections,
text, numbers, quantities, dates, and anonymous shapes are values. Entities are referred to, never copied
(S-238).

**S-614 — Copy is invisible.** An implementation may copy or share; the difference must never be observable
(S-267). Two bindings holding the same immutable value behave identically regardless of representation.

**S-615 — Scope-based release.** Local state is released when its scope exits (S-268, S-276); program state is
released when the run ends. There is no manual `free`, and memory reuse is never observable from the language.

**S-616 — Reference lifetime.** An entity reference is valid while its target is alive (S-249). A reference that
outlives its target is dangling and is a runtime error on use, never a silent `nothing`.

**S-617 — No finalizers.** 0.5 has no user-defined destructor, finalizer, or drop hook. Release order is not
observable, so it cannot become a hidden dependency.

## 84. Resources

**S-618 — Resource handle.** An opened file, connection, or device is a resource handle: a value with a declared
type, released by `Close ⟨handle⟩.` or automatically at the end of the scope that opened it, whichever comes
first. Closing twice is `AlreadyClosed`.

**S-619 — Resource ownership.** A handle is owned by the scope that opened it. Passing a handle to a task grants
a borrow for the duration of the call, and the callee may not store it (S-123 preserved). A task that must
outlive the handle is given the capability to open its own (Part XVI).

**S-620 — Limits.** Every run has limits on total memory, per-collection size, nesting depth, open handles, and
execution time (S-324, S-381). Limits are declared by the harness and enforced by the runtime; exceeding one
raises `ResourceExhausted`.

**S-621 — Streaming.** `a stream of T` is a lazily produced sequence with a declared bound and an explicit close.
It is the sanctioned way to process more data than fits in memory: the stream is consumed lazily and released at
close (S-371 … S-377 apply).

**S-622 — Cleanup on cancellation.** Cancellation follows the same release path as normal exit (S-618). Because
there are no finalizers, cleanup is structural: closing happens at scope exit whether the scope ends by
completion, error, or cancellation.

**S-623 — A leak is an error.** A handle still open when the program ends is `LeakedResource`, and the runtime
reports it with the handle type and the opening site.

---

# Part XIX — Modules, Packages, and Reuse

AD-5 fixed the model: **statically resolved, closed module set; no dynamic loading.**

## 85. Modules

**S-624 — Module declaration.** `Module: ⟨name⟩` must be the first statement of a file (S-139, S-217). All
declarations in that file belong to the module. A file without a module declaration belongs to an implicit
module named after the file.

**S-625 — Module scope.** A module's declaration region is the outermost scope (S-540). Names in it are private
unless exported (S-226).

**S-626 — Module identity.** A module is identified by its name, which must be unique across the program. Two
files declaring the same module name are `DuplicateModuleDeclaration`. Partial modules spanning several files
are reserved for a future version.

**S-627 — Exports.** `Export the task Calculate the average.` exports one declaration. `Exports:` followed by a
description block exports several (S-227). Only exported names are visible outside the module.

**S-628 — Uses.** `Uses: Storage, Formatting` declares static dependencies and brings their exports into scope
(S-545). `Uses` imports exports, never a module's private declarations.

**S-629 — Qualified reference.** `the task Generate a report from Storage` and
`the constant default format from Formatting` name a foreign declaration unambiguously, and are required when two
imports provide the same name (S-546).

**S-630 — Circular modules.** Two modules may not import each other: a cycle in the module dependency graph is
`CircularModuleDependency`, reported with the cycle path. This is stricter than the rule for types, because
module initialization order would otherwise be undefined.

**S-631 — Initialization order.** Module-level declarations initialize in dependency order; an order that cannot
be determined because of a cycle is the error of S-630. Within a module, initialization follows S-229.

**S-632 — No dynamic loading.** A program is a closed set of modules resolved before code generation. Dynamic
loading, plugins, reflection, and hot reload are `Reserved` (`Q-022`), and a program must not be written as if
they existed.

**S-633 — Standard library access.** The standard library is a set of modules used like any other (S-545) and
receives no special privilege: a standard-library function needing an effect declares it, and the caller must
declare it too (S-589).

## 86. Packages

**S-634 — Package.** A package is a named, versioned set of modules distributed together. Its manifest declares
the name, the version, and the dependencies with version constraints.

**S-635 — Version constraint.** Constraints are `major.minor.patch` ranges: `^1.2.0` (compatible with 1.2.0),
`~1.2.0` (patch level), `=1.2.0` (exact), and `>=1.2.0 <2.0.0` (explicit range). The resolved version set is
computed before compilation and is part of the build's identity.

**S-636 — Reproducibility.** Two builds of the same program, package versions, compiler version, and inputs
produce identical results. A build whose dependency resolution is not fixed is not reproducible and is therefore
non-conforming.

**S-637 — Compatibility.** A package version must not change the meaning of a program compiled against an earlier
compatible version (Part XXIV). Adding a declaration, adding an optional parameter, or adding an effect to a new
task are compatible; changing a parameter type, removing an export, or narrowing a capability are not.

---

# Part XX — Standard Library

The standard library is a set of ordinary modules (S-633). This Part defines its architecture and the
minimum required facilities; it does not enumerate every function.

## 87. Architecture

**S-638 — Language versus library.** Anything that changes the meaning of a program is language; anything that
computes from values is library. Hence `converted to`, `is in`, and aggregates are language; `parse`, `format`,
`sort by key`, and `base64` are library.

**S-639 — Module families.** The initial library is organized as: `Text`, `Math`, `Collections`, `Time`, `Files`,
`Serialization`, `Console`, `Network`, `Data`, `Errors`, `Random`, `Logging`, and `Testing`. Each is a module
used with `Uses:`.

**S-640 — Effect declarations.** `Files`, `Network`, `Console` (output), `Logging` (sinks), `Data` (stores), and
`Time` (system clock) are effectful and declare their categories. `Text`, `Math`, `Collections`,
`Serialization`, `Random` (see S-647), and `Testing` are pure.

## 88. Required facilities

**S-641 — Text.** Length in characters, substring by position, split on a literal or pattern, join, trim,
case conversion, search, replace, and comparison. All positions are one-based (S-370).

**S-642 — Math.** Absolute value, rounding (half away from zero), floor, ceiling, power, root, logarithm over
`Decimal`, and finite/infinite/NaN predicates. No function returns an implementation-defined value.

**S-643 — Collections.** The library adds what the language does not: `keyed by`, `zip`, `chunked into ⟨n⟩`,
`windowed over ⟨n⟩`, `interleaved with`, and frequency counting. Each is pure and each documents its ordering.

**S-644 — Time.** Formatting and parsing with an explicit pattern and an explicit zone, zone conversion, and
calendar component extraction. No function uses the system zone implicitly (S-503).

**S-645 — Files.** Open, read all, read lines, write, append, list a folder, and delete — each requiring a
`File access` capability scoped to the path (S-586). Path operations are pure.

**S-646 — Serialization.** JSON, CSV, and line-delimited JSON, with a declared schema for decoding. Decoding
returns `Unvalidated Text`-typed results until validated (S-595).

**S-647 — Randomness.** A random value comes from a declared generator with an explicit seed, or from a declared
system source. `Random` is pure with respect to an explicit generator value; using the system source is an
effect. Two runs with the same seed and the same call sequence produce the same values (AX-2).

**S-648 — Logging.** Structured records with a level, a message, and key/value fields. Logging is an effect. A
secret never reaches a log sink (S-594). A log record is never part of a program's semantics, so a program must
not branch on whether logging is enabled.

**S-649 — Testing.** A test declaration names a task and a set of assertions:
`Test: calculating the average succeeds`. Assertions are `Expect ⟨condition⟩, otherwise ⟨message⟩.` A test may
pin a logical clock (S-511) and declare its own capabilities. Test results are collected, never used to change
program behaviour.

**S-650 — Console and I/O.** Reading a line and writing a line are effectful and declared. Formatted output uses
an explicit format string; there is no implicit conversion of a value to text in a print statement.

---

# Part XXI — AI Assistance

## 89. Role of the assistant

**S-651 — Authoring only.** An AI assistant operates on **source text**, before compilation, and produces
proposed edits. It has no role in parsing, resolution, type checking, code generation, or execution (D-015,
R-02).

**S-652 — No semantic authority.** The assistant may explain, suggest, reformat, translate prose into Natura
proposals, and point out likely ambiguities. It may not decide an ambiguous intention, invent a declaration,
change a type, add an effect, or repair a program silently (S-16 preserved, AX-4).

**S-653 — Confirmation.** Every assistant-proposed edit is a diff that a developer accepts or rejects. Accepted
edits become ordinary source text, compile like hand-written text, and carry no special status at run time.

**S-654 — Proposal, then compile.** A natural-language request is turned into a proposed Natura source change.
The proposal is accepted only if it compiles. If it does not compile, the diagnostic is the answer; the
assistant may not "work around" the diagnostic by weakening a type or dropping a check.

**S-655 — Canonicalization is the formatter's job.** Normalizing an accepted program to canonical form is a
deterministic formatter operation (D-019, S-149), not an assistant operation. Two developers formatting the same
program get the same text without a model in the loop.

**S-656 — Ambiguity reporting.** When the assistant detects that a sentence could be read two ways, it must say
so and ask, or propose both readings as alternatives. It must not pick one and proceed (S-17 preserved).

**S-657 — Provenance.** Where a build tool records that part of a source file was assistant-proposed, that
record is metadata. It never changes compilation, and it may never be used to relax checking.

**S-658 — Failure behaviour.** If the assistant is unavailable, every previously accepted program still compiles
and runs. There is no program whose validity depends on a model being present (S-16, §39 preserved).

**S-659 — Security boundary.** The assistant receives only the text and the context a developer explicitly
provides. It never receives secrets (S-594), capability grants, or runtime state, and it never executes program
code.

---

# Part XXII — Compiler and Runtime Architecture

## 90. Pipeline

**S-660 — Deterministic pipeline.** Compilation is a fixed sequence of stages, each a pure function of its input.
No stage may consult a model, the clock, the network, or any file outside the declared source set (AX-2, R-02).

| Stage | Input → Output | Failure class |
|---|---|---|
| 1. Intake | bytes → normalized text | `Lexical` (encoding) |
| 2. Lexing | text → tokens, logical lines | `Lexical` |
| 3. Variant rewriting | tokens → canonical tokens | `Syntax` (unmatched variant) |
| 4. Parsing | tokens → syntax tree | `Syntax` |
| 5. Declaration discovery | syntax tree → declaration registry | `Semantic` |
| 6. Symbol registration | registry → scoped symbol tables | `Semantic` |
| 7. Resolution | symbol tables → resolved tree | `Resolve` |
| 8. Type and effect checking | resolved tree → typed tree | `Type` |
| 9. Ordering and IR | typed tree → intermediate representation | `Semantic` |
| 10. Optimization | IR → IR | — |
| 11. Code generation | IR → executable | — |

**S-661 — Stage 3 is rewriting, not interpretation.** Approved variants are rewritten by the closed registry
(S-193, S-194) into canonical text before the canonical grammar runs. The rewriter is total, deterministic, and
line-preserving; it has no notion of meaning.

**S-662 — Discovery precedes resolution.** Every declaration is discovered before any body is resolved
(S-20 preserved). This is what makes declaration order independence (S-21) and forward references (S-230) work.

**S-663 — Stage 8 rejects every ill-typed or over-privileged program.** A program passing stage 8 has no type
error and no undeclared effect (S-534, S-588). The runtime performs no type checking beyond boundary validation
(S-536) and result validation (S-537).

**S-664 — Stage 9 fixes order.** Type, task, rule, event, and initialization dependencies are ordered here, and
every cycle policy (S-558) is enforced here. Independent declarations get a deterministic order: by module, then
by declaration site.

**S-665 — Stage 10 preserves meaning.** An optimization may not reorder or eliminate anything with an effect
(S-46 preserved), may not change floating-point association (S-360), may not change merge order in a parallel
region (S-606), and may not change which diagnostics a valid program receives.

**S-666 — IR contract.** The intermediate representation is self-contained: it names every operation, type,
effect, and dependency explicitly, and contains no natural-language text except string literals and diagnostic
metadata. Two sources with the same meaning produce the same IR (AX-3) — an equivalence that is testable and is
part of the conformance suite.

**S-667 — Runtime independence.** Execution requires the IR and the runtime, nothing else. No model, no network
service, and no authoring tool is present at run time (§39 preserved, S-658).

**S-668 — Debug information.** The IR retains, for every operation, its source range and declaration site, so a
runtime error reports the original Natura text rather than an IR position (S-579).

**S-669 — Reproducible builds.** The same inputs produce byte-identical output. Timestamps, absolute paths,
hash-map iteration order, and random identifiers must not appear in generated artifacts (S-636).

**S-670 — Diagnostics are part of the contract.** A release may add diagnostics but must not remove one for a
valid program, and must not change an existing diagnostic's class without a version change (Part XXIV).

---

# Part XXIII — Formal Grammar and Conformance

## 91. The three tiers of accepted input

**S-671 — Tier separation.** Natura has exactly three tiers:

| Tier | Content | Status |
|---|---|---|
| 1. Canonical | the grammar of `grammar/Natura_Formal_Grammar.md` | accepted, normative |
| 2. Approved variants | the closed, ordered rewrite registry | accepted, normative |
| 3. Everything else | any other text that resembles Natura | **rejected**, even if a model understands it |

**S-672 — Grammar is normative for syntax.** Where this document and the grammar disagree about how a program is
read, the grammar wins; where they disagree about what it means, this document wins. A disagreement is a defect
to be fixed in both.

**S-673 — Disambiguation policy.** The grammar must be unambiguous by construction: no production may have two
distinct derivations for one token sequence. Where the natural-language surface would be ambiguous
(`between … and …` versus a logical `and`), the grammar resolves it by a stated rule (S-451), converting a hidden
choice into a documented precedence.

**S-674 — Rejection is a first-class outcome.** An ambiguous or ungrammatical line is rejected with a diagnostic
that names the ambiguity. It is never "repaired" by choosing a reading (AX-4).

## 92. Conformance

**S-675 — Suite structure.** The conformance suite contains, at minimum: valid programs with expected output,
invalid programs with expected diagnostic codes, ambiguous programs with expected rejection, type-error programs,
scope-error programs, reference-error programs, runtime-behaviour tests, equivalent-syntax tests, determinism
tests, and AI-independent execution tests.

**S-676 — Rule coverage.** Every testable normative rule has at least one test referencing its identifier. A rule
with no test is listed as untested in the suite's coverage table, and untested rules are a release blocker.

**S-677 — Equivalence tests.** For every entry in the variant registry, a test asserts that the variant and its
canonical form produce identical IR (S-666).

**S-678 — Determinism tests.** A program with parallel regions, grouped collections, and floating-point
aggregation is run repeatedly and must produce identical output every time (S-610, S-360).

**S-679 — AI-independent tests.** The suite runs with the assistant subsystem absent. A test that requires the
assistant is not a conformance test.

**S-680 — Grammar changes.** A change to the grammar or the variant registry requires a rule identifier, a
compatibility classification (Part XXIV), a conformance test, and a revision entry. No grammar change ships
without all four.

---

# Part XXIV — Versioning and Compatibility

## 93. Versions

**S-681 — Language version declaration.** A program may declare its language version on its first line:
`# Natura 0.5`. Without it, the compiler assumes the latest version it supports and reports that assumption in
its metadata. A declared version the compiler does not support is `UnsupportedLanguageVersion`.

**S-682 — Specification versioning.** The specification uses `major.minor.patch`. A major version may change
meaning; a minor version may add syntax or library surface without changing existing meaning; a patch version
fixes defects only.

**S-683 — Syntax compatibility.** New syntax must be a superset: a program valid under 0.5 that uses no new
construct remains valid, and unchanged in meaning, under any later minor version (S-637).

**S-684 — Semantic compatibility.** A minor version must not change the meaning of an accepted program. If a rule
must change, the old behaviour is retained under the declared language version and the new behaviour under the
next major version.

**S-685 — Reserved-word growth.** Adding a reserved head (S-156) can break a program that used that word as the
first word of a line, so reserved-head additions are major-version changes, and the reserved list is published
with the grammar.

**S-686 — Deprecation.** A construct is deprecated by marking it `Deprecated` in the registry, announcing it in
the release notes, and warning on use. A deprecated construct remains functional for at least one minor version
and is removed only in a major version.

**S-687 — Migration.** Every deprecation ships with a mechanical migration where one exists, expressed as a
formatter rule or a rewrite-registry addition, so migration is deterministic and reviewable.

**S-688 — Compiler compatibility.** A compiler declares the language versions it accepts, its standard-library
version, and its time-zone database version (S-504). Those values identify the build (S-636).

**S-689 — Standard-library versioning.** Library modules version independently within the language version, and
follow S-637: additive changes are minor, breaking changes are major.

**S-690 — Forward-compatibility boundary.** A program must not depend on behaviour the specification leaves
undefined. Where the specification says `implementation-defined`, a program may read the value but must not
branch on it; where it says `Reserved`, a program must not be written as if the feature existed (S-632).

**S-691 — No silent semantic change.** Any change that could alter an existing program's meaning must appear in
the release notes with a rule identifier and a conformance test demonstrating the difference. There is no
"clarification" that quietly changes behaviour.

## 94. Statement categories and body clauses

These rules were added by the 0.5 revision (S-680; revision entries R-07 … R-11) and amended by the 0.5.1
semantic patch (R-12 … R-18). They belong to the statement-category and grammar material of Parts VII and XXIII
and are placed here so that rule numbers stay in document order. None of them changes the meaning of an existing
rule (S-691).

**S-692 — Body clauses.** A *body clause* is a logical line that is legal only inside the construct that owns
it. A body clause is not a statement: it has no category under S-174, it is never classified by S-175 or S-176,
it introduces no name, and it creates no scope (S-145). The set is closed: `Expect` (S-693) and `Retry` (S-694).
`Use` (S-695) was withdrawn in 0.5.1 and is no longer a clause. A clause outside the construct that owns it is
`MisplacedClause` (S-702). Adding a body clause is a grammar change (S-680).

**S-693 — Test assertion.** `Expect ⟨condition⟩, otherwise ⟨message⟩.` (S-649) is a body clause of a test
declaration and of nothing else:

1. it is a dedicated clause of the test declaration, not a ninth category under S-174;
2. it is not an ordinary program logic line, so it may not appear in a task, rule, event, or top-level body;
3. it may not appear outside a `Test:` declaration, where it is `MisplacedClause`;
4. it performs no state change: it binds no name, mutates no state, and performs no effect, so it requires no
   `Effects:` entry;
5. its failure determines only the test result and never changes the execution of the program under test
   (S-649).

**S-694 — Retry policy.** `Retry ⟨n⟩ times.` and `Retry ⟨n⟩ times, waiting ⟨duration⟩.` declare a bounded retry
policy; neither performs an operation (S-567). The clause is a body clause (S-692), legal in exactly one position:
immediately after the attempted action of a `Try`, where it governs that attempt (S-567, S-696). It is not
classified as Action: S-174 names no `Retry` head, and the policy is fixed at entry rather than evaluated at a
point in the statement stream. `⟨n⟩` is an integer literal taken in a numeric-literal position (S-161, S-706), so
the count cannot depend on run-time state; a count that is not an integer literal does not derive as a clause.
Because the count is always a literal, 0.5.1 has no unbounded retry form, and the `UnboundedRetry` diagnostic is
withdrawn with S-489. The `waiting` phrase is optional, and its absence means no wait (S-701). A `Retry` in any
other position, including immediately after an event trigger, is `MisplacedClause` (S-702).

**S-695 — Fallback value.**
*Status: Withdrawn in 0.5.1 (D-078). Not part of the language.*

The `Use ⟨expression⟩.` clause is removed. It declared a branch value that nothing could consume: it created no
name, changed no state, and did not make `the result of the attempt` available on failure (S-309 was unchanged).
`useClause` is neither defined nor reachable, a logical line beginning with `Use` other than the clock directive is
`UnclassifiableStatement`, and the only accepted line beginning with `Use` is the clock directive `Use the clock
⟨name⟩.` (S-512).

## 95. Attempt retry

These seven rules were added by the 0.5.1 semantic patch (S-680; revision entry R-15) to complete the retry
mechanism that S-567 declares. They apply to attempt retry only; handler retry is withdrawn (S-489). None of them
changes the meaning of an existing rule (S-691).

**S-696 — Retry unit.** A `Retry` clause governs exactly the `actionStmt` that follows `Try to` and to which the
clause is attached. Each attempt re-executes that one action statement, including re-evaluation of its argument
expressions against the state at the start of that attempt (S-260). No other line is re-executed: the rest of the
`Try` block, the failure branch, the enclosing `Task`, and the enclosing handler all run once. Retry never becomes
a general block-level repetition; repeated statements are expressed with `Repeat` (S-412).

**S-697 — Retry counting.** `⟨n⟩` counts additional attempts. The sequence makes one initial attempt and then at
most `⟨n⟩` further attempts, so the total is at most `⟨n⟩ + 1`. `Retry 0 times` performs the action once and never
retries. The count is fixed when the `Try` is entered, so it cannot depend on run-time state (S-694) and the
sequence always terminates. The count literal is lexed in a numeric-literal position, so its sign belongs to the
literal (S-706); a negative count is `NegativeRetry`.

**S-698 — Retry outcome.** An attempt succeeds or fails as S-309 defines for the action. A retry happens only
when an attempt fails with an error. Success ends the sequence immediately and the `Otherwise` branch is taken.
Cancellation is not an error and never causes a retry (S-322, S-569). When the sequence ends in failure,
`the attempt` denotes the outcome of the last attempt and `the error of the attempt` is the error raised by that
last attempt. Errors of earlier attempts are not aggregated, not retained, and not observable: `the error of the
attempt` never denotes an earlier attempt's error. `the result of the attempt` remains available only on success
(S-305, S-309).

**S-699 — Retry, state, and effects.** Retry is not a transaction. A failed attempt's partial effects are not
undone by the next attempt: single-statement atomicity applies within each attempt (S-264 for a transition,
S-362 for a collection mutation, S-571 for a computation), and nothing more. State written by a failed attempt
remains visible to the next attempt. External effects already performed are never rolled back (S-323, S-576) and
may therefore be repeated on every attempt; a program that must not repeat an external effect either performs it
after the retry sequence or makes it idempotent. Retry does not make an action transactional, and a `Try` cannot
retry a transaction, because a transaction is a control statement rather than an action.

**S-700 — Retry termination.** The sequence stops at the first success, at cancellation, or when the attempts
permitted by `⟨n⟩` are used. The failure branch runs exactly once, after the sequence ends in failure, and its
execution never restarts the sequence. `Stop the attempt.` (S-403) exits the `Try` and ends the sequence.

**S-701 — Retry wait.** `waiting ⟨duration⟩` is the interval between one attempt's end and the next attempt's
start. The phrase `between attempts` may follow it; it names the position the wait already has and adds no
meaning. A wait is never applied before the first attempt, never after the last attempt, and never after a
success or a cancellation, because the sequence has ended (S-700). When the clause omits the phrase there is no
wait at all: there is no implicit pause and no default interval. The value must be an exact `Duration` (S-184); a
calendar duration is `CalendarContextRequired` (S-184) and a value of another type is `TypeMismatch`. A wait
suspends the `Try` until its deadline. It is a timed operation and therefore requires the `Time` effect (S-509,
S-518), except when the enclosing declaration pins a logical clock (S-512), exactly as S-509 provides for a clock
read; it is cancellation-aware (S-321). A wait never advances a clock by itself (S-511): the deadline is measured
on the governing clock — the system clock by default, or the pinned clock under S-512 — and a logical clock
reaches a deadline only when a time source advances it (S-511, S-515). A deterministic test therefore advances
the pinned logical clock explicitly.

**S-702 — Clause heads.** `Expect` and `Retry` are *clause heads*: words that begin a body clause only in the
construct that owns the clause (S-692). They form a third closed category. They are not reserved heads under
S-156, whose list is unchanged, and they are not contextual words under S-157. A logical line whose first word is
a clause head and that is not inside the owning construct is `MisplacedClause`, not `UnclassifiableStatement`
(S-175) and not `AmbiguousStatement`; a line whose first word is a clause head inside the owning construct but
whose remainder does not derive as that clause is `UnclassifiableStatement`. Head recognition applies only to the
first word of a logical line, so the word may still appear inside a name (`the retry count`).

## 96. Error references and diagnostic order

These four rules were added by the 0.5.1 closure patch (S-680; revision entries R-21 … R-23). S-703 and S-704
belong to the error material of Part XV, S-705 to its diagnostics section, and S-706 to the literal material of
Part I; they are placed here so that rule numbers stay in document order. S-703 and S-704 make explicit what
S-309, S-311 and S-563 already require; S-705 orders two checks that already exist; S-706 names one position in
the single literal grammar. None of them changes the meaning of an existing rule (S-691).

**S-703 — Error reference.** `the error of the attempt` denotes the error object raised by the current attempt.
It is the error itself — not a copy, and not a value derived from it:

1. It is available only while a failure branch of its `Try` is executing (S-309). Reading it in a success
   branch, in a cancellation branch, or outside the `Try` is `ResultNotAvailable`: on success there is no error,
   and a cancelled attempt has neither a result nor an error (S-322, S-569).
2. Its type is the error's declared type (S-561). A failure test that names a type narrows it to that type
   within the branch (S-565); without a narrowing test it has the attempt's error type, which 0.5 has no name
   for, so it can be bound (S-704) but not used where a specific error type is expected (S-529, Q-042).
3. It preserves the error's identity, payload, and raising site (S-562). The reference is read-only: no statement
   form in 0.5 targets an error for mutation, and an error is never edited in place.
4. Evaluating it is **not** an error-to-value conversion (S-311, S-563). It does not make the error a result,
   does not make `the result of the attempt` available, and does not change propagation (S-564).
5. No implicit conversion exists from an error to `Text` or to any other type (S-530, S-533). A conversion is
   always written explicitly (S-311).

S-563 keeps three things apart, and this rule keeps them apart too: an **error object reference** is the error
itself (this rule and S-704); an **ordinary result value** is what a successful task returns (S-302 … S-305); an
**explicit error-to-value conversion** is a written conversion, and nothing else (S-311).

**S-704 — Error-typed binding.** `Store the error of the attempt as the ⟨name⟩.` (S-300) binds the error object:

1. The name denotes the error object, not a value derived from it. The binding is not a conversion (S-703) and
   changes no outcome: the attempt still failed, the failure branch still runs, and propagation is unaffected
   (S-564, S-698).
2. The name has the type of the reference — the error's declared type (S-561), narrowed by the enclosing failure
   test (S-565) — and it preserves the error's identity, payload, and raising site (S-562). Two names bound to
   one error denote one error.
3. A bound error may be passed to a parameter whose declared type is the reference's type — in practice an error
   type named by the enclosing failure test (S-703.2). Passing it passes the error object itself; this is not a
   return and not a conversion (S-563).
4. The binding is an ordinary `Store` in every other respect: it is introduced at its line, and its visibility
   and lifetime are those of the enclosing scope under S-300, S-540, S-544, S-549 and S-707. This rule changes
   neither `Store`'s scoping nor the rebinding question (Q-036).
5. A bound error is not a result: it may not be the result of a task (S-302, S-563), and no conversion from it
   exists (S-703). No expression compares two errors; `is the same as` is defined for entities (S-234), and an
   error is not an entity (Q-044).

The pattern is therefore: **reference** the error object (S-703), **bind** it when a name is wanted (this rule),
and **convert** it only explicitly (S-311). None of the three changes the outcome of the attempt.

**S-705 — Diagnostic order for error tests and exhaustiveness.** Two checks govern a narrowing failure chain:
feasibility (S-565) and exhaustiveness (S-566). Their order is normative, not an implementation preference:

1. **Feasibility is decided first.** Every error test is judged against the attempted action before any
   exhaustiveness judgement is made. A test naming a type the action cannot raise is `ImpossibleErrorTest`
   (S-565). A test naming a type that is not an error type at all (S-561) is also `ImpossibleErrorTest` and not
   `TypeMismatch`: the feasibility judgement covers whether the test can narrow the error reference at all. A
   test naming `Cancelled` is `CancellationMisuse` (S-569), decided before this check, because cancellation is
   not an error.
2. **An impossible test handles nothing.** A branch that cannot be taken removes no error from the remaining
   set, so it does not make the chain exhaustive. This is why the two checks are ordered: the handled set that
   S-566 uses contains only the tests that pass feasibility.
3. **Exhaustiveness is decided second.** S-566's test is applied to the feasible set: a chain is exhaustive if
   its narrowed failure branches handle every remaining error type or if it ends in a general failure branch,
   `Otherwise, if the attempt fails` (S-566). Where the rules in force for an action state the complete set of
   errors it can raise, a test outside that set is `ImpossibleErrorTest`. Where they do not — 0.5 declares no
   error surface for a task, so an invocation's raisable set is not enumerated — feasibility is not established,
   the test is treated as possible, and no `ImpossibleErrorTest` is reported on incomplete information (AX-4;
   Q-042).
4. **Multiple findings.** The two findings rest on different conditions, so one chain can produce both. They are
   independent errors, not a cascade, and both are reported (S-580). When the impossible test is repaired, the
   exhaustiveness judgement is made again on the repaired tests; a chain that still leaves an error unhandled
   still reports `IncompleteErrorHandling`.
5. **No second priority system.** This rule orders two checks and states what counts as handled. It does not
   reorder output: the reported set is ordered by source position and then by code (S-582), and cascade
   suppression remains S-580's.

**S-706 — Numeric-literal positions.** The count of a `Retry` clause is written in a *numeric-literal position*.
The position decides whether a leading `-` belongs to the literal or is the subtraction operator (S-452):

1. The numeric-literal positions are expression operand positions and the count slot of a `Retry` clause. A slot
   that accepts an `intLit` but is neither — a cardinality clause, a recurrence period — is unchanged by this
   rule and does not become a sign-attachment position.
2. In a numeric-literal position the sign belongs to the literal when `-` directly precedes a digit with no
   intervening space: `Retry -1 times` contains one `intLit` whose value is −1, and `Retry 1 times` contains the
   `intLit` 1. The sign is never split into a subtraction operator in this position.
3. A negative count therefore reaches the semantic check and is `NegativeRetry` (S-697).
4. The count slot accepts `intLit` only. `Retry 1.5 times` and `Retry 1 - 1 times` contain no `intLit` in the
   count slot, so the clause does not derive and the line is `UnclassifiableStatement` (S-702). The same holds
   for a count written as a name.
5. A numeric-literal position adds no literal grammar. `intLit`, `decLit`, and their sign rule are those of
   S-161, S-162 and S-452, used once; the position only says where the sign attaches.

## 97. Bindings inside a conditional

**S-707 — Branch-local binding visibility.** A `Store` inside one branch of a conditional is an ordinary binding
of the enclosing control block. A conditional — `If`, `Match`, or the failure conditional of a `Try` — is one
control block (S-540); its branches are not scopes of their own:

1. The name is introduced at its `Store` line, exactly as S-222 and S-549 state for any block-scope declaration.
   It is visible from that line to the end marker of the conditional.
2. It is therefore in scope in a later branch of the same conditional and after the conditional, until the
   enclosing control block's end marker (S-544). Leaving the control block removes it (S-544).
3. Being in scope is not being initialised. On any path where the branch that binds the name did not run, the
   name is uninitialised, and reading it there is `UninitializedRead` (S-221). A branch may not assume that a
   sibling branch ran.
4. This rule adds no scope kind, changes no resolution order (S-545), and does not change `Store`'s rebinding
   question (Q-036). It states what S-540, S-544 and S-549 already imply, so that no example or test depends on
   an unstated derivation.

This rule was added by the 0.5.1 consistency closure (S-680; revision entry R-27). It closes Q-043 and changes
no accepted program (S-691).

## 98. Deterministic parsing

These four rules were added by the Deterministic Parsing audit (S-680; revision entries R-38 … R-41). They fix
how a token sequence is read; they add no syntax, change no type or effect, and accept no program that was
previously rejected except where an ambiguity had two readings and one is now chosen (S-691 records each).

**S-708 — Type-expression precedence.** A type expression is a union of atom types and is read by precedence,
not by trying alternatives. `optional` binds tighter than `or`; `or` is left-associative, so `A or B or C` is
`(A or B) or C` and `an optional A or B` is `(an optional A) or B`; `either A or B` is the same union as
`A or B` and does not nest; `( ⟨type⟩ )` overrides (S-449). The target of `is a` and of `converted to` is one
atom type, so a union there must be parenthesised: `x is a A or B` is `(x is a A) or B`, and `x is a (A or B)`
is the kind test against the union. Before this rule the grammar was directly left-recursive
(`typeExpr = … | typeExpr 'or' typeExpr`) and `A or B or C` had two derivations.

**S-709 — Every overlap has a rule.** For every production, each pair of alternatives whose FIRST sets share a
token is resolved by exactly one rule in the grammar's §7 (the general table) or §7.1 (keyed by production).
An overlap with no rule is a defect in the table, not a licence to choose a reading (S-674, S-673).
`tools/analyze_grammar.ps1` prints every such pair, so a missing row is visible; it also proves that the grammar
has no left recursion and no unit-production cycle. Passing that analysis is necessary but not sufficient for
S-673: FIRST analysis cannot see every possible ambiguity, and no parser has been run.

**S-710 — Continuation is decided at the line boundary.** Whether a logical line continues is decided by
S-142, S-145 and S-146 from the tokens at the boundary, not by a per-production annotation. Consequently no
production carries `⟦CONT⟧` in 0.5.1 (S-144). A trailing unclosed bracket, comma, description colon or binary
operator, and a following continuation opener, each already make termination grammatically impossible, which is
the whole of S-142's condition; a production-level marker would state the same fact twice and could disagree
with it. An implementation must not add a heuristic that continues a line where S-142 would have terminated it,
or terminate one where S-142 forbids it (S-143).

**S-711 — Variant rewrite termination and idempotence.** The registry (S-193) is applied as one pass over the
line, first matching entry wins, so a rewrite cannot loop. Idempotence is a separate obligation: canonical text
must be left unchanged. Therefore no entry's pattern may match text an entry produces, and an entry whose
canonical form still matches its own pattern is a defect. The guard is explicit where it matters: V-006 rewrites
`Run ⟨name⟩ with …` and its pattern excludes a `⟨name⟩` beginning with `the task`, so `Run the task ⟨name⟩ with …`
is left alone. `tools/check_registry.ps1` checks identifier order, uniqueness, and pattern self-match on a fixture

**S-712 — Null-state disambiguation.** A bare `nothing` in any position that accepts `cmpRhs` — `cmpRhs` itself,
`conditionPhrase`, `elementPredicate`, `isStmt`, and `queryExpr` — is the Null state test (S-287), never a null
literal value (S-164). A null literal comparison is written with explicit equality: `is equal to nothing`. In
`pattern` position, `nothing` is the explicit null pattern (S-396), never the `literal → nullLit` path.

**Decision procedure.** S-712 is a *precedence/exclusion* rule, not a grammar change. It defines the canonical
parse relation: in a position that accepts both `expr` and `cmpRhs` (`conditionPhrase`, `elementPredicate`), a
bare `nothing` is parsed as the `cmpRhs → 'nothing'` reading (Null state test), and the independent
`expr → literal → nullLit → 'nothing'` reading is **excluded** from the canonical parse relation. In `cmpRhs`,
`isStmt`, and `queryExpr`, the `cmpRhs → addExpr → nullLit → 'nothing'` reading is likewise excluded. The
original CFG still contains both derivation paths; S-712 selects one as the canonical parse and excludes the
other. This is the same mechanism S-451 uses for `between … and …` (a stated rule converts a hidden choice into
a documented precedence).

This resolves the `nothing`/`nullLit` ambiguity (Q-052, D-P28, R-42): one token sequence, one canonical parse.
It is a stated rule, not a grammar change; the accepted string set is unchanged.
set.

---

**Natura 0.5 — Initial Language Specification**

*Describe the world. Define its rules. Let computation follow.*








































