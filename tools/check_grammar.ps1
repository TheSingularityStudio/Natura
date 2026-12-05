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
#   9. no production consumes a line boundary twice: an item that already ends in
#      NEWLINE is never followed by a required explicit NEWLINE (S-147, S-702).
#      Optional tokens and optional parenthesised groups are modelled, so an
#      optional line break is not mistaken for a required one;
#  10. every statement form (transition, binding, fact, query, action, directive,
#      control) necessarily ends exactly one logical line (S-141, S-147);
#  11. no production both carries ⟦CONT⟧ and ends in NEWLINE: the annotation says
#      a production cannot terminate, a trailing NEWLINE says it does (S-144, S-710).
#
# Modelled EBNF subset: identifier tokens, `?`/`*`/`+` on a token or a
# parenthesised group, `( )` grouping, `|` alternatives, comments, and prose
# segments. `{m,n}` counts and `⟦…⟧` annotations are reported, never guessed at.
#
# This is a static, textual check. It does not prove that the grammar is
# unambiguous and it does not parse Natura source. A clean run means only that
# the reference graph is closed, the clause/determinism statements are present,
# and no production ends a logical line twice.
#
# Usage:  pwsh -File tools/check_grammar.ps1            (defaults to ../spec/grammar/...)
#         pwsh -File tools/check_grammar.ps1 -Verbose   (lists every production)
#         pwsh -File tools/test_grammar_checker.ps1     (negative regression tests)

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
# ---------------------------------------------------------------------------
# EBNF subset modelled by checks [9] and [10]:
#   identifier tokens; `?` `*` `+` on a token or on a parenthesised group;
#   `( )` grouping; `|` alternatives at any depth; `(* ... *)` comments and
#   prose `? ... ?` (both removed before this point); `⟨NAME⟩` brackets (removed).
# Not modelled: `{m,n}` repetition counts and `⟦…⟧` annotations. Productions that
# still contain them are counted and listed rather than guessed at.
# ---------------------------------------------------------------------------

function Split-AtTopLevelPipe([string]$s) {
    $alts = @(); $depth = 0; $cur = ''
    foreach ($ch in $s.ToCharArray()) {
        if ($ch -eq '(') { $depth++ }
        elseif ($ch -eq ')') { $depth-- }
        if ($ch -eq '|' -and $depth -eq 0) { $alts += $cur; $cur = '' }
        else { $cur += $ch }
    }
    $alts += $cur
    return $alts
}

function Read-Sequence([string]$s, [ref]$pos) {
    $items = @()
    while ($pos.Value -lt $s.Length) {
        $ch = $s[$pos.Value]
        if ($ch -eq ')') { break }
        if ($ch -eq '(') {
            $pos.Value++
            $inner = Read-Sequence $s $pos
            if ($pos.Value -lt $s.Length -and $s[$pos.Value] -eq ')') { $pos.Value++ }
            $q = ''
            if ($pos.Value -lt $s.Length -and '?*+'.Contains($s[$pos.Value])) { $q = [string]$s[$pos.Value]; $pos.Value++ }
            $items += [pscustomobject]@{ Kind = 'group'; Name = ''; Quant = $q; Items = $inner }
            continue
        }
        if ([char]::IsLetter($ch)) {
            $start = $pos.Value
            while ($pos.Value -lt $s.Length -and ([char]::IsLetterOrDigit($s[$pos.Value]) -or $s[$pos.Value] -eq '_')) { $pos.Value++ }
            $name = $s.Substring($start, $pos.Value - $start)
            $q = ''
            if ($pos.Value -lt $s.Length -and '?*+'.Contains($s[$pos.Value])) { $q = [string]$s[$pos.Value]; $pos.Value++ }
            $items += [pscustomobject]@{ Kind = 'token'; Name = $name; Quant = $q; Items = @() }
            continue
        }
        $pos.Value++
    }
    return $items
}

function Parse-Alternative([string]$alt) {
    $p = 0
    return @(Read-Sequence $alt ([ref]$p))
}

# True when every path through the item list ends with a line boundary.
function Test-MustEndWithBoundary([object[]]$items) {
    if ($items.Count -eq 0) { return $false }
    $last = $items[-1]
    if ($last.Quant -eq '?' -or $last.Quant -eq '*') { return $false }
    if ($last.Kind -eq 'token') {
        if ($last.Name -eq 'NEWLINE') { return $true }
        if ($script:endsWithNewline.ContainsKey($last.Name)) { return [bool]$script:endsWithNewline[$last.Name] }
        return $false
    }
    return (Test-MustEndWithBoundary $last.Items)
}

# True when the item, if taken, necessarily ends with a line boundary.
function Test-ItemEndsWithBoundary($item) {
    if ($item.Kind -eq 'token') {
        if ($item.Name -eq 'NEWLINE') { return $true }
        if ($script:endsWithNewline.ContainsKey($item.Name)) { return [bool]$script:endsWithNewline[$item.Name] }
        return $false
    }
    return (Test-MustEndWithBoundary $item.Items)
}

$script:parsedAlts = @{}
foreach ($name in $productions.Keys) {
    $body = ConvertTo-Checkable ($productions[$name] -join "`n")
    $script:parsedAlts[$name] = @(foreach ($alt in (Split-AtTopLevelPipe $body)) { , (Parse-Alternative $alt) })
}

$endsWithNewline = @{}
foreach ($name in $productions.Keys) { $endsWithNewline[$name] = $false }
$changed = $true
while ($changed) {
    $changed = $false
    foreach ($name in $productions.Keys) {
        if ($endsWithNewline[$name]) { continue }
        $allEnd = $true
        $alts = $script:parsedAlts[$name]
        if ($alts.Count -eq 0) { $allEnd = $false }
        foreach ($items in $alts) {
            if (-not (Test-MustEndWithBoundary $items)) { $allEnd = $false; break }
        }
        if ($allEnd) { $endsWithNewline[$name] = $true; $changed = $true }
    }
}

$doubleNewlines = @()
foreach ($name in $productions.Keys) {
    foreach ($items in $script:parsedAlts[$name]) {
        for ($i = 0; $i -lt $items.Count - 1; $i++) {
            $a = $items[$i]; $b = $items[$i + 1]
            if (-not ($b.Kind -eq 'token' -and $b.Name -eq 'NEWLINE')) { continue }
            if ($b.Quant -eq '?' -or $b.Quant -eq '*') { continue }
            if (Test-ItemEndsWithBoundary $a) {
                $label = if ($a.Kind -eq 'token') { $a.Name } else { 'a group' }
                $doubleNewlines += "$name consumes NEWLINE twice (after $label)"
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

$unmodelled = @()
foreach ($name in $productions.Keys) {
    $raw = $productions[$name] -join "`n"
    if ($raw -match '\{' -or $raw -match [string][char]0x27E6) { $unmodelled += $name }
}
Write-Host "[9] Productions using syntax this check does not model: $($unmodelled.Count)"
foreach ($u in $unmodelled) { Write-Host "    - $u" }

# 10. every statement form ends its logical line exactly once
$lineForms = @('transition', 'binding', 'fact', 'queryStmt', 'actionStmt', 'directive', 'controlStmt')
$lineProblems = @()
foreach ($form in $lineForms) {
    if (-not $productions.Contains($form)) { $lineProblems += "$form is not defined"; continue }
    if (-not $endsWithNewline[$form]) {
        $lineProblems += "$form does not necessarily end a logical line"
        if ($form -eq 'actionStmt') {
            foreach ($alt in $script:parsedAlts[$form]) {
                if (-not (Test-MustEndWithBoundary $alt)) {
                    $label = (@($alt | Where-Object { $_.Kind -eq 'token' } | ForEach-Object { $_.Name } | Select-Object -First 1))
                    $lineProblems += "    action alternative beginning '$label' does not end a logical line"
                }
            }
        }
    }
}
Write-Host "[10] Statement line-termination problems: $($lineProblems.Count)"
foreach ($p in $lineProblems) {
    Write-Host "    - $p"
    $failures++
}

# 11. continuation annotation consistency (S-144, S-710)
# No production carries ⟦CONT⟧ in 0.5.1 because continuation is decided at the
# logical-line boundary. A production that carries it must not also end in
# NEWLINE, which would say both "cannot terminate" and "ends a line".
$contAnnotated = @()
$contProblems = @()
foreach ($name in $productions.Keys) {
    $raw = $productions[$name] -join "`n"
    if ($raw -match [string][char]0x27E6) {
        $contAnnotated += $name
        if ($endsWithNewline[$name]) { $contProblems += "$name is annotated ⟦CONT⟧ but its alternatives end in NEWLINE" }
    }
}
Write-Host "[11] Continuation annotations: $($contAnnotated.Count) production(s); contradictions: $($contProblems.Count)"
foreach ($c in $contAnnotated) { Write-Host "    - annotated: $c" }
foreach ($p in $contProblems) {
    Write-Host "    - $p"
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
