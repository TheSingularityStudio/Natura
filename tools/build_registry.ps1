# build_registry.ps1 — regenerate spec/registry/Semantic_Rules_Registry.md
# Extracts every rule definition from the 0.4 baseline and the 0.5 specification
# so that the index cannot drift from the normative text.
# Usage:  pwsh -File tools/build_registry.ps1

$root = Split-Path -Parent $PSScriptRoot
$old  = Join-Path $root 'Natura_Language_Specification_0.4_Collection_Update.md'
$new  = Join-Path $root 'spec\Natura_Language_Specification_0.5.md'
$outFile = Join-Path $root 'spec\registry\Semantic_Rules_Registry.md'

function Get-Rules([string]$file, [string]$pattern, [switch]$Baseline) {
    $part = ''
    $rows = @()
    $withdrawn = @()
    $lines = Get-Content -LiteralPath $file
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        if ($line -match '^#\s+(Part\s+[IVX]+.*)$') { $part = $Matches[1].Trim() }
        if ($line -match $pattern) {
            $id = $Matches[1]
            $title = $Matches[2].Trim().TrimEnd('*', ' ', ':')
            $withdrawnHere = $false
            if (-not $Baseline) {
                # The status marker, when present, is the first non-blank line after the heading.
                for ($j = $i + 1; $j -lt [Math]::Min($i + 3, $lines.Count); $j++) {
                    if ($lines[$j] -match '^\*Status:\s*Withdrawn') { $withdrawnHere = $true; break }
                    if ($lines[$j].Trim() -ne '') { break }
                }
            }
            if ($withdrawnHere) {
                $rows += "| $id | $title **(Withdrawn)** | $part |"
                $withdrawn += "| $id | $title | $part |"
            }
            else {
                $rows += "| $id | $title | $part |"
            }
        }
    }
    return [pscustomobject]@{ Rows = $rows; Withdrawn = $withdrawn }
}

$r04 = (Get-Rules $old '^\s*-\s+\*\*(S-\d+)\s+—\s+([^:\*]+)' -Baseline).Rows
$r05result = Get-Rules $new '^\*\*(S-\d+)\s+—\s+(.+?)\*\*'
$r05 = $r05result.Rows
$last05 = ($r05 | Select-Object -Last 1) -replace '^\|\s*(S-\d+).*', '$1'
$partBHeading = "## Part B — 0.5 rules (S-138 … $last05)"

$withdrawnRows = $r05result.Withdrawn
$withdrawnIds = @($withdrawnRows | ForEach-Object { ($_ -split '\|')[1].Trim() })
$withdrawnRow = "| $($withdrawnIds -join ', ') | $($withdrawnIds.Count) | **Withdrawn** (0.5.1) |"

$out = @(
  '# Natura Semantic Rules Registry',
  '',
  "**Generated from:** ``Natura_Language_Specification_0.4_Collection_Update.md`` (S-01 … S-137) and ``Natura_Language_Specification_0.5.md`` (S-138 … $last05).",
  '**Do not edit by hand:** regenerate with `tools/build_registry.ps1` so the index cannot drift from the specification.',
  '',
  '| Range | Count | Status |',
  '|---|---|---|',
  "| S-01 … S-75 | 75 | **Confirmed** |",
  "| S-76 … S-137 | 62 | **Recommended and adopted** (0.4 collection semantics) |",
  "| S-138 … $last05 | $($r05.Count) | **Recommended and adopted** (0.5) |",
  $withdrawnRow,
  '',
  '## Status vocabulary',
  '',
  '| Label | Meaning |',
  '|---|---|',
  '| **Confirmed** | Established by the user or by the accepted 0.4 baseline. Cannot change without an explicit, recorded revision. |',
  '| **Recommended and adopted** | Selected under delegated design authority. May be revised by a recorded revision. |',
  '| **Pending user decision** | Awaits the user. No rule in this registry is in this class. |',
  '| **Reserved for future version** | Stated as out of scope by a rule that says so. |',
  '| **Deprecated** | Still functional; scheduled for removal in a major version (S-686). |',
  '| **Withdrawn** | Appeared in a draft of a revision and was withdrawn before that revision was released. The identifier and text are retained for traceability; a withdrawn rule is not a current language capability, is not derivable from the grammar, and must not be used by an example or a test (D-081, S-691). |',
  '',
  '## Withdrawn rules',
  '',
  'These rules are listed in Part B with a **(Withdrawn)** marker. They keep their identifiers (D-003) but are not',
  'current capabilities.',
  '',
  '| ID | Title | Section |',
  '|---|---|---|'
) + $withdrawnRows + @(
  '',
  '## Revision history',
  '',
  'Every change to a previously published rule is recorded here. Ruled text is never silently rewritten.',
  '',
  '| Revision | Rule(s) | Change | Consequence |',
  '|---|---|---|---|',
  '| R-01 | S-08 | Scope narrowed: S-08 now governs nested control blocks only; declaration bodies close by S-01/S-11. | Makes every 0.4 declaration example legal without weakening nested-closure checking. |',
  '| R-02 | 0.4 §37 pipeline | "AI-assisted interpretation" removed from the pipeline; AI is authoring-time only. | Compilation is deterministic; `compile(source)` contains no model call. |',
  '| R-03 | S-74 | Trailing sentence superseded: the null literal is `nothing`. | All other content of S-74 unchanged. |',
  '| R-04 | S-91 | `Find any` redefined as "first match in traversal order", identical to `Find the first`; Boolean existential forms separated. | Removes the only conflict between S-91 and S-101. |',
  '| R-05 | 0.4 §5 literal table | Literal registry split: seven token-level literal forms plus calendar literals defined in Part XII. | Keeps the 0.4 table authoritative without contradicting the time model. |',
  '| R-06 | S-619 | Passing a handle grants a borrow; the callee may not store it. | No change to observable behaviour; removes an ambiguity. |',
  '| R-07 | S-174 | Scoping sentence added: a body clause (S-692) is not a statement and is not classified by S-174. | Keeps the closed registry literally accurate without opening a ninth category. |',
  '| R-08 | S-309 | Illustrative program canonicalised: `Try to run the task Calculate the average with the scores.` replaces `Try to calculate the average of the scores.` | The illustration now uses a form the grammar derives; no semantic change (S-672). |',
  '| R-09 | S-692 … S-695 | New rules: body clauses, test assertion, retry policy, fallback value. | `Expect`, `Retry` and `Use` are clause-only and confined to their owners; no new statement category. Amended by R-12 and R-15. |',
  '| R-10 | Grammar `actionStmt`, `effectAction` | `retryStmt` removed from Action (S-694); `openStmt` removed because no rule states an opening form (S-618, S-645). | Narrows acceptance of two forms the specification never defined (S-690); no program with defined behaviour changes meaning. |',
  '| R-11 | Grammar §0 | The "unambiguous by construction" claim is replaced by a structural-closure statement; S-673 is no longer claimed. | Removes an unsupported claim; S-673 itself remains in force unchanged. |',
  '| R-12 | S-568, S-695 | `Use` removed from the language; both rules withdrawn (D-078). `useClause` and `attemptBranch` removed from the grammar. | No fallback clause exists and no replacement keyword is introduced. A failure branch is ordinary statements (S-309, S-310). `Use` was never derivable in a released grammar, so no accepted program changes meaning. |',
  '| R-13 | S-489 | Handler retry withdrawn (D-079); `retryClause` is no longer reachable from `eventDecl`. | No retry capability for event handlers; `UnboundedRetry` is no longer reachable. Handler retry recorded as Q-035. No defined program changes meaning. |',
  '| R-14 | S-694 | Retry policy narrowed to the attempt position only. | One legal position, confined by grammar; a `Retry` elsewhere is `MisplacedClause` (S-702). |',
  '| R-15 | S-696 … S-701 | New rules completing attempt retry: retry unit, counting, outcome and error identity, state and effects, termination, wait. | Attempt retry now has a complete, testable execution model. No other rule changes meaning (S-691). |',
  '| R-16 | S-174, S-692 | Closed clause set reduced to `Expect` and `Retry`. | The statement-category registry stays literally accurate; still no ninth category. |',
  '| R-17 | Grammar `eventDecl`, `ifStmt` | `retryClause?` removed from `eventDecl`; a failure branch is `statement*`. | Narrows acceptance of two forms whose semantics were undefined (S-690); no program with defined behaviour changes meaning. |',
  '| R-18 | S-702 (new) | Clause heads classified as a third closed category. | `Expect`/`Retry` are neither reserved heads (S-156) nor contextual words (S-157); both closed lists are unchanged. A misplaced clause is `MisplacedClause`. |',
  '| R-19 | S-493 | The sentence promising `the firing identity` for retried deliveries is removed; a firing is delivered once and a handler failure is reported (S-488, S-491). | No rule expressed `the firing identity` and handler retry is withdrawn. No defined program changes meaning; a promised but unimplementable value is no longer promised. |',
  '| R-20 | Grammar `tryStmt` | The explicit `NEWLINE` after the attempted action and its optional `Retry` clause is removed. `actionStmt` and `retryClause` already consume their own line terminator. | The first body statement may begin on the very next line, as S-147 requires; before the change the production demanded an empty line. `check_grammar.ps1` check [9] now detects any production that consumes a line boundary twice. No defined program changes meaning. |',
  '| R-21 | S-309, S-311, S-563; S-703, S-704 (new) | The error object of a failed attempt is a read-only reference, may be bound as itself, and is neither a conversion nor a result. | Makes the S-309 illustration derivable and non-contradictory: S-311 and S-563 forbid error-to-value conversion, and S-703/S-704 keep the object, its type, and its identity intact. No existing rule changes meaning (S-691). |',
  '| R-22 | S-565, S-566; S-705 (new) | Diagnostic order fixed: feasibility before exhaustiveness; an impossible test handles nothing; both findings may be reported. | Removes the missing precedence between `ImpossibleErrorTest` and `IncompleteErrorHandling` without a second priority system: S-580 still governs cascade suppression and S-582 output order. |',
  '| R-23 | S-694, S-697; S-706 (new); grammar lexical note 4 | The `Retry` count slot is named a numeric-literal position. | `Retry -1 times` lexes as one `intLit` and reaches `NegativeRetry`; there is still exactly one numeric literal grammar. `Retry 1.5 times` does not derive. |',
  '| R-24 | S-567, S-694, S-701; grammar note 13 | The `waiting` phrase is optional in every statement of the retry policy, and no wait occurs outside the gaps between attempts. | Removes the reading that a wait is mandatory or implicit. `Retry ⟨n⟩ times.` performs `n + 1` attempts with no pause; the `between attempts` phrase adds no meaning. |',
  '| R-25 | Grammar `attemptExpr`; expression note 8 | The attempt expression names only `the attempt` (D-089). | `the result of the task` and `the error of the task` lose their attempt meaning and read only as the property access of S-207. No statement whose rule defines a result loses its binding form: S-300 and S-429 carry it. |',
  '| R-26 | Grammar `nameRef`, `genericRef`, `varDecl`, `keyMember`, `mutation`, `deletion`, `notification`, `payloadClause`, `changeTrigger`, `conditionPhrase`, `creation`, `closeStmt`, `channelSend`, `channelReceive`, `clockDirective`, `advanceStmt`; §7 table | The article forms the rules already describe are made derivable, `are` is accepted as a plural declaration subject, and the identity-key member may state its type (D-090). | Widens only the reference shape, not name matching: §7 already fixed a leading `the` as the article (S-155). `are` declares the same variable (S-220). No meaning changes (S-691). |',
  '| R-27 | S-707 (new); S-704.4 | Branch-local binding visibility is stated: one conditional is one control block, a branch binding is visible to the enclosing block''s end marker, and it is never assumed initialised where its branch did not run (D-091). | Closes Q-043. The diagnostic on the unguarded path is `UninitializedRead`, not `UnresolvedReference`. Adds no scope kind and changes no accepted program. |',
  '| R-28 | S-300, S-429 | The statement result handle belongs to every statement whose rule defines a result — invocation, query, and collection action — and is bound by the next `Store the result as ⟨name⟩` (D-092). | S-428 already gave queries a result and S-429 required binding it; S-300 named invocations only. Unifies the form without adding one. |',
  '| R-29 | S-478 | The unnamed-rule surface is not part of 0.5.1: the sentence is `UnclassifiableStatement`, and every rule carries a `Rule:` header (D-093). | No production ever existed for the sentence and its canonical name was undefined. Narrows acceptance under S-690; the deferred design is Q-045. |',
  '| R-30 | S-197, S-236 | The identity-key member may state its type before the key phrase. | Matches the canonical reference and the grammar; the untyped form stays valid. Part of D-090. |',
  '| R-31 | `tools/check_grammar.ps1` checks [9]–[10]; `tools/test_grammar_checker.ps1` (new) | The line-boundary check models optional tokens and optional groups and reports syntax it does not model; check [10] verifies every statement form ends exactly one line; the regression script proves both directions on temporary copies (D-094). | Tools only; no normative consequence. The tracked grammar is never edited by the tests. |',
  '| R-32 | S-297 | The separator sentence is corrected: a separator may precede a named argument''s parameter name but may never become part of it, which is what S-296 and both examples already showed. | Editorial correction of a self-contradicting sentence. No accepted program changes meaning (S-691); closes Q-048. |',
  '| R-33 | S-602, S-603 (reference only) | No rule text changed. The audit entry that called a `Shared` increment inside a parallel branch undefined was wrong: S-602 permits the write through a declared `Shared` container and S-603 names the form as one linearizable operation. | Confirms, and does not widen, the existing concurrency permission. Closes Q-049. No accepted program changes meaning. |',
  '| R-34 | S-511 | States that advancing a declared clock is not a capability, because S-585''s operation words name no operation for it; no `Effects:` entry is required, while a clock read still needs `Time` where S-509 requires it. | Names an existing gap in the effect vocabulary instead of inventing an operation word. No accepted program changes meaning; the module-level effect question stays Q-046. |',
  '| R-35 | Examples 01, 03, 05, 07b; S-583 (reference only) | Examples no longer depend on an unstated rule: 01 and 03 attribute `State modification` to a task, 05 drops a `Raise` whose capability cannot be declared, 07b does not rely on rebinding. | Example-only repair under S-583; no rule text changed and no meaning changed. Q-036, Q-046 and Q-047 stay open. |',
  '| R-36 | S-585 | States that an entry''s operation is always one of the listed words, so a State modification entry reads Write to the program state.; Modify is not an operation word. | The canonical reference and four examples used Modify, which the grammar never accepted. The examples and the reference were corrected rather than the closed operation list widened. Closes an inconsistency between S-585, the grammar, and the canonical reference; no capability changes. |',
  '| R-37 | S-300 | A creation also produces a result handle, because S-245 already says it returns a reference; the rule now states which statements have no handle at all. | Aligns the rule with S-245 and with the grammar: Store the result as ⟨name⟩ may follow a creation. States explicitly that a transition, fact, deletion, mutation, effect action, directive or control construct has no handle. No existing program changes meaning. |',
  '| R-38 | S-708 (new); grammar §2 | Type expressions are layered: `optional` binds tighter than `or`; `or` is left-associative; `either` is a flat prefix and does not nest. The previous `typeExpr = ... | typeExpr ''or'' typeExpr` was directly left-recursive and gave `A or B or C` two derivations. | Removes the only left recursion in the grammar. The accepted string set is unchanged; one of two readings is chosen and stated. No runtime meaning changes. |',
  '| R-39 | S-709 (new); grammar §7.1 | Every FIRST-set overlap between alternatives is resolved by exactly one rule keyed by production; an unlisted overlap is a defect. | Makes the resolution table auditable against `tools/analyze_grammar.ps1` output. States no new meaning; it records the rules a parser already needs. |',
  '| R-40 | Grammar `collectionType` | `List` removed from tier 1: it is a registry spelling (V-011) and its tier-1 production competed with `collection` for the same tokens. | Tier-1 text narrows; the language does not, because V-011 rewrites `a List of T` to `a collection of T`. No accepted program changes meaning. |',
  '| R-41 | S-710, S-711 (new); S-144; registry §0; V-006 | Continuation is stated to be decided at the line boundary, so no production carries ⟦CONT⟧; the rewriter is one pass, and V-006 excludes `the task` so canonical text is not rewritten again. | Removes a declared-but-unused annotation and closes an idempotence hole (`Run the task X` would otherwise become `Run the task the task X`). No meaning changes. |',
  '',
  '## Part A — 0.4 baseline rules (S-01 … S-137)',
  '',
  '| ID | Title | Section |',
  '|---|---|---|'
) + $r04 + @(
  '',
  $partBHeading,
  '',
  '| ID | Title | Section |',
  '|---|---|---|'
) + $r05

Set-Content -LiteralPath $outFile -Value $out -Encoding utf8
Write-Host "0.4 rules: $($r04.Count); 0.5 rules: $($r05.Count); withdrawn: $($withdrawnIds.Count)"
