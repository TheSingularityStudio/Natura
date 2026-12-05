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
