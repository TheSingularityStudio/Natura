# check_grammar.ps1 - static closure check for spec/grammar/Natura_Formal_Grammar.md
#
# Checks, without a parser:
#   1. every nonterminal referenced by a production is defined;
#   2. every production is reachable from `program`;
#   3. `program` is defined and its right-hand side reaches EOF;
#   4. no nonterminal is defined twice;
#   5. each of the eight S-174 statement categories is reachable from `statement`;
#   6. every production has balanced parentheses;
#   7. the body clauses of S-692 are confined to their owners, and the removed
#      productions (`openStmt`, `retryStmt`, `useClause`, `attemptBranch`) are
#      neither defined nor referenced;
#   8. the grammar does not claim a determinism verification it has not performed,
#      and it keeps S-673 in force;
#   9. no production consumes a line boundary twice: a nonterminal that already
#      ends in NEWLINE is never followed by an explicit NEWLINE (S-147, S-702).
#
# This is a static, textual check. It does not prove that the grammar is
# unambiguous and it does not parse Natura source. A clean run means only that
# the reference graph is closed and the clause/determinism statements are present.
#
# Usage:  pwsh -File tools/check_grammar.ps1            (defaults to ../spec/grammar/...)
#         pwsh -File tools/check_grammar.ps1 -Verbose   (lists every production)

[CmdletBinding()]
param(
    [string]$GrammarPath = (Join-Path (Split-Path -Parent $PSScriptRoot) 'spec\grammar\Natura_Formal_Grammar.md')
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $GrammarPath)) {
    Write-Error "grammar not found: $GrammarPath"
    exit 2
}

$text = Get-Content -LiteralPath $GrammarPath -Raw

# Productions live only inside fenced code blocks.
$blocks = @([regex]::Matches($text, '(?s)```[^\r\n]*\r?\n(.*?)```') | ForEach-Object { $_.Groups[1].Value })
if ($blocks.Count -eq 0) {
    Write-Error 'no fenced grammar blocks found'
    exit 2
}

# Terminals that are written without quotes in the grammar.
$terminals = @('NEWLINE', 'EOF')

# Names that are part of the descBlock(x) production template rather than
# nonterminals of their own.
$templateNames = @('descBlock', 'item')

# Productions applied before parsing (S-168); they are intentionally not
# reachable from `program`.
$prelexical = @('comment')

function ConvertTo-Checkable([string]$s) {
    # EBNF comments, possibly spanning lines.
    $s = [regex]::Replace($s, '(?s)\(\*.*?\*\)', ' ')
    # Prose segments ? ... ?.  The opening ? must not follow a word character,
    # so an optional marker such as `module?` is left alone.
    $s = [regex]::Replace($s, '(?s)(?<![A-Za-z0-9_)\]])\?[ \t][^?]*?[ \t]\?', ' ')
    # Quoted terminals, including '''s'.  Repeat so that '' is consumed first.
    do {
        $before = $s
        $s = [regex]::Replace($s, "'[^']*'", ' ')
    } while ($s -ne $before)
    # Nonterminal brackets.
    $s = $s.Replace([string][char]0x27E8, ' ').Replace([string][char]0x27E9, ' ')
    return $s
}

# ---- collect productions -------------------------------------------------
$productions = [ordered]@{}
$duplicates = @()
$current = $null
$inComment = $false

foreach ($rawLine in (($blocks -join "`n") -split "`r?`n")) {
    if ($inComment) {
        if ($rawLine -match '\*\)') { $inComment = $false }
        continue
    }
    if ($rawLine -match '^\s*\(\*') {
        if ($rawLine -notmatch '\*\)') { $inComment = $true }
        continue
    }
    if ($rawLine -match '^\s*$') { continue }

    $isProduction = $false
    if ($rawLine -match '^([A-Za-z][A-Za-z0-9_]*)\s*=') {
        $name = $Matches[1]
        $isProduction = $true
    }
    elseif ($rawLine -match '^([A-Za-z][A-Za-z0-9_]*)\s*$') {
        # A production whose left-hand side sits on its own line, with `=` at
        # the start of the following indented line.
        $name = $Matches[1]
        $isProduction = $true
    }
    elseif ($rawLine -match '^descBlock\s*\(.*?\)\s*=') {
        $name = 'descBlock'
        $isProduction = $true
    }

    if ($isProduction) {
        $eq = $rawLine.IndexOf('=')
        $rhs = if ($eq -ge 0) { $rawLine.Substring($eq + 1) } else { '' }
        if ($productions.Contains($name)) { $duplicates += $name }
        $productions[$name] = @($rhs)
        $current = $name
    }
    elseif ($rawLine -match '^\s' -and $current) {
        $productions[$current] += $rawLine
    }
    else {
        Write-Warning "unclassified line inside a grammar block: $rawLine"
    }
}

$defined = @{}
foreach ($name in $productions.Keys) { $defined[$name] = $true }
foreach ($t in $terminals) { $defined[$t] = $true }
foreach ($t in $templateNames) { $defined[$t] = $true }

# ---- collect references --------------------------------------------------
$references = @{}   # identifier -> HashSet of referencing productions

foreach ($name in $productions.Keys) {
    $body = ConvertTo-Checkable ($productions[$name] -join "`n")
    foreach ($m in [regex]::Matches($body, '[A-Za-z][A-Za-z0-9_]*')) {
        $id = $m.Value
        if (-not $references.ContainsKey($id)) {
            $references[$id] = New-Object 'System.Collections.Generic.HashSet[string]'
        }
        [void]$references[$id].Add($name)
    }
}

# ---- reachability from program ------------------------------------------
$reachable = New-Object 'System.Collections.Generic.HashSet[string]'
$queue = New-Object 'System.Collections.Generic.Queue[string]'
[void]$reachable.Add('program')
$queue.Enqueue('program')

while ($queue.Count -gt 0) {
    $n = $queue.Dequeue()
    if (-not $productions.Contains($n)) { continue }
    $body = ConvertTo-Checkable ($productions[$n] -join "`n")
    foreach ($m in [regex]::Matches($body, '[A-Za-z][A-Za-z0-9_]*')) {
        $id = $m.Value
        if ($defined.ContainsKey($id) -and -not $reachable.Contains($id)) {
            [void]$reachable.Add($id)
            $queue.Enqueue($id)
        }
    }
}

# ---- checks --------------------------------------------------------------
$failures = 0

Write-Host ''
Write-Host "Grammar: $GrammarPath"
Write-Host ("Productions: {0}" -f $productions.Count)
Write-Host ''

# 1. unresolved references
$unresolved = @($references.Keys | Where-Object { -not $defined.ContainsKey($_) } | Sort-Object)
Write-Host "[1] Undefined nonterminal references: $($unresolved.Count)"
foreach ($u in $unresolved) {
    $owners = (@($references[$u]) | Sort-Object) -join ', '
    Write-Host "    - $u    (referenced from: $owners)"
    $failures++
}

# 2. duplicate definitions
Write-Host "[2] Duplicate production definitions: $($duplicates.Count)"
foreach ($d in ($duplicates | Sort-Object -Unique)) {
    Write-Host "    - $d"
    $failures++
}

# 3. program and EOF
$programOk = $productions.Contains('program')
$eofOk = $programOk -and ((ConvertTo-Checkable ($productions['program'] -join ' ')) -match '\bEOF\b')
Write-Host "[3] program defined: $programOk; program reaches EOF: $eofOk"
if (-not ($programOk -and $eofOk)) { $failures++ }

# 4. reachability
$unreachable = @($productions.Keys | Where-Object { -not $reachable.Contains($_) -and $prelexical -notcontains $_ } | Sort-Object)
Write-Host "[4] Unreachable productions from program: $($unreachable.Count)"
foreach ($u in $unreachable) {
    Write-Host "    - $u"
    $failures++
}

# 5. the eight S-174 statement categories
$categories = @('declaration', 'transition', 'binding', 'fact', 'queryStmt', 'actionStmt', 'directive', 'controlStmt')
Write-Host '[5] Statement categories reachable from `statement`:'
foreach ($c in $categories) {
    $ok = $reachable.Contains('statement') -and $reachable.Contains($c)
    $state = if ($ok) { 'ok' } else { 'MISSING' }
    Write-Host ("    - {0,-12} {1}" -f $c, $state)
    if (-not $ok) { $failures++ }
}

# 6. balanced grouping
$unbalanced = @()
foreach ($name in $productions.Keys) {
    $body = ConvertTo-Checkable ($productions[$name] -join "`n")
    $depth = 0
    $negative = $false
    foreach ($ch in $body.ToCharArray()) {
        if ($ch -eq '(') { $depth++ }
        elseif ($ch -eq ')') { $depth--; if ($depth -lt 0) { $negative = $true } }
    }
    if ($depth -ne 0 -or $negative) { $unbalanced += "$name (depth $depth)" }
}
Write-Host "[6] Productions with unbalanced parentheses: $($unbalanced.Count)"
foreach ($u in $unbalanced) {
    Write-Host "    - $u"
    $failures++
}

# 7. body clauses confined to their owners (S-692); withdrawn forms absent (S-695, S-489)
$clauseOwners = @(
    @{ Clause = 'expectClause'; Owners = @('testDecl') },
    @{ Clause = 'retryClause';  Owners = @('tryStmt') }
)
$removedProductions = @('openStmt', 'retryStmt', 'useClause', 'attemptBranch')

$clauseProblems = @()
foreach ($c in $clauseOwners) {
    $name = $c.Clause
    if (-not $productions.Contains($name)) {
        $clauseProblems += "$name is not defined"
        continue
    }
    $actual = @()
    if ($references.ContainsKey($name)) { $actual = @($references[$name]) }
    foreach ($owner in $c.Owners) {
        if ($actual -notcontains $owner) { $clauseProblems += "$name is not reachable from $owner" }
    }
    foreach ($owner in $actual) {
        if ($c.Owners -notcontains $owner) { $clauseProblems += "$name is referenced from $owner, which does not own it" }
    }
}
foreach ($r in $removedProductions) {
    if ($productions.Contains($r)) { $clauseProblems += "$r is still defined (no rule authorises it)" }
    if ($references.ContainsKey($r)) {
        $owners = (@($references[$r]) | Sort-Object) -join ', '
        $clauseProblems += "$r is still referenced from: $owners"
    }
}
Write-Host "[7] Body-clause confinement problems: $($clauseProblems.Count)"
foreach ($p in $clauseProblems) {
    Write-Host "    - $p"
    $failures++
}

# 8. no unperformed determinism claim (S-673 stays in force)
$prose = [regex]::Replace($text, '(?s)```[^\r\n]*\r?\n.*?```', ' ')
$flat = $prose -replace '\*\*', ''
$forbiddenClaims = @(
    '(?i)\bunambiguous by construction\b',
    '(?i)\bevery production is unambiguous\b',
    '(?i)\bproves\b',
    '(?i)\bhas passed S-673\b',
    '(?i)\bS-673 (?:is )?(?:satisfied|verified|met)\b'
)
$requiredClaims = @(
    '(?i)\bS-673 remains in force\b',
    '(?i)\bdoes\s+not\s+claim\b'
)
$claimProblems = @()
foreach ($pattern in $forbiddenClaims) {
    if ($flat -match $pattern) { $claimProblems += "overstated determinism claim matches /$pattern/" }
}
foreach ($pattern in $requiredClaims) {
    if ($flat -notmatch $pattern) { $claimProblems += "required statement missing: /$pattern/" }
}
Write-Host "[8] Determinism-claim problems: $($claimProblems.Count)"
foreach ($p in $claimProblems) {
    Write-Host "    - $p"
    $failures++
}

# 9. line-boundary consumption (S-147, S-702)
function Get-Alternatives([string]$body) {
    $alts = @(); $depth = 0; $cur = ''
    foreach ($ch in $body.ToCharArray()) {
        if ($ch -eq '(') { $depth++ }
        elseif ($ch -eq ')') { $depth-- }
        if ($ch -eq '|' -and $depth -eq 0) { $alts += $cur; $cur = '' }
        else { $cur += $ch }
    }
    $alts += $cur
    return $alts
}

function Get-AlternativeTokens([string]$alt) {
    $tokens = @()
    foreach ($m in [regex]::Matches($alt, '([A-Za-z][A-Za-z0-9_]*)\s*([?*+])?')) {
        $mark = $m.Groups[2].Value
        $tokens += [pscustomobject]@{
            Name     = $m.Groups[1].Value
            Optional = ($mark -eq '?' -or $mark -eq '*')
        }
    }
    return $tokens
}

# A production "necessarily ends in NEWLINE" when every alternative's last token
# is NEWLINE or a nonterminal that necessarily does. Computed to a fixpoint.
$endsWithNewline = @{}
foreach ($name in $productions.Keys) { $endsWithNewline[$name] = $false }
$changed = $true
while ($changed) {
    $changed = $false
    foreach ($name in $productions.Keys) {
        if ($endsWithNewline[$name]) { continue }
        $body = ConvertTo-Checkable ($productions[$name] -join "`n")
        $allEnd = $true
        foreach ($alt in (Get-Alternatives $body)) {
            $tokens = @(Get-AlternativeTokens $alt)
            if ($tokens.Count -eq 0) { $allEnd = $false; break }
            $last = $tokens[-1]
            if ($last.Optional) { $allEnd = $false; break }
            if ($last.Name -eq 'NEWLINE') { continue }
            if ($endsWithNewline.ContainsKey($last.Name) -and $endsWithNewline[$last.Name]) { continue }
            $allEnd = $false; break
        }
        if ($allEnd) { $endsWithNewline[$name] = $true; $changed = $true }
    }
}

$doubleNewlines = @()
foreach ($name in $productions.Keys) {
    $body = ConvertTo-Checkable ($productions[$name] -join "`n")
    foreach ($alt in (Get-Alternatives $body)) {
        $tokens = @(Get-AlternativeTokens $alt)
        for ($i = 0; $i -lt $tokens.Count - 1; $i++) {
            if ($tokens[$i + 1].Name -eq 'NEWLINE' -and
                $endsWithNewline.ContainsKey($tokens[$i].Name) -and
                $endsWithNewline[$tokens[$i].Name]) {
                $doubleNewlines += "$name consumes NEWLINE twice (after $($tokens[$i].Name))"
                break
            }
        }
    }
}
Write-Host "[9] Double line-boundary consumption problems: $($doubleNewlines.Count)"
foreach ($d in $doubleNewlines) {
    Write-Host "    - $d"
    $failures++
}

if ($VerbosePreference -ne 'SilentlyContinue') {
    Write-Host ''
    Write-Host 'Productions:'
    foreach ($name in ($productions.Keys | Sort-Object)) { Write-Host "    $name" }
}

Write-Host ''
if ($failures -eq 0) {
    Write-Host 'RESULT: reference graph closed (static check only).'
    exit 0
}
else {
    Write-Host "RESULT: $failures issue(s) found."
    exit 1
}
