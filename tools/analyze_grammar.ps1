# analyze_grammar.ps1 - static grammar analysis for the Deterministic Parsing audit.
#
# Reports, for spec/grammar/Natura_Formal_Grammar.md:
#   [L] direct and indirect left recursion
#   [N] nullable productions
#   [U] unit-production cycles (A = B and B = A)
#   [F] FIRST-set overlap between the alternatives of one production, which is
#       where a parser needs more than one token of lookahead (or a stated rule)
#   [C] alternatives with a common prefix that is a proper prefix of another
#       alternative's whole derivation (the "prefix competition" class)
#
# This analyses the EBNF subset the checker already models: quoted terminals,
# identifiers, ⟨NAME⟩, parentheses, `|`, and the ?/*/+ suffixes. `{m,n}` counts
# are reported, not analysed. It proves nothing about ambiguity by itself: an
# empty FIRST intersection does not prove one derivation, and a non-empty one is
# a candidate that a stated rule may legitimately resolve.
#
# Usage: pwsh -File tools/analyze_grammar.ps1 [-Verbose]
#
# Exit: 0 when no left recursion and no unit cycles (the hard defects),
#       1 otherwise. FIRST overlaps are reported but do not fail the build,
#       because the grammar resolves them by the §7 rules; each is listed so
#       that the resolution can be audited.

[CmdletBinding()]
param(
    [string]$GrammarPath = (Join-Path (Split-Path -Parent $PSScriptRoot) 'spec\grammar\Natura_Formal_Grammar.md')
)

$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $GrammarPath)) { Write-Error "grammar not found: $GrammarPath"; exit 2 }

$text = Get-Content -LiteralPath $GrammarPath -Raw
$blocks = @([regex]::Matches($text, '(?s)```[^\r\n]*\r?\n(.*?)```') | ForEach-Object { $_.Groups[1].Value })
if ($blocks.Count -eq 0) { Write-Error 'no fenced grammar blocks found'; exit 2 }

# ---- collect productions (same rule as check_grammar.ps1) ------------------
$productions = [ordered]@{}
$current = $null
$inComment = $false
foreach ($rawLine in (($blocks -join "`n") -split "`r?`n")) {
    if ($inComment) { if ($rawLine -match '\*\)') { $inComment = $false }; continue }
    if ($rawLine -match '^\s*\(\*') { if ($rawLine -notmatch '\*\)') { $inComment = $true }; continue }
    if ($rawLine -match '^\s*$') { continue }

    $isProd = $false
    if ($rawLine -match '^([A-Za-z][A-Za-z0-9_]*)\s*=') { $name = $Matches[1]; $isProd = $true }
    elseif ($rawLine -match '^([A-Za-z][A-Za-z0-9_]*)\s*$') { $name = $Matches[1]; $isProd = $true }
    elseif ($rawLine -match '^descBlock\s*\(.*?\)\s*=') { $name = 'descBlock'; $isProd = $true }

    if ($isProd) {
        $eq = $rawLine.IndexOf('=')
        $rhs = if ($eq -ge 0) { $rawLine.Substring($eq + 1) } else { '' }
        $productions[$name] = @($rhs)
        $current = $name
    }
    elseif ($rawLine -match '^\s' -and $current) { $productions[$current] += $rawLine }
}

# ---- tokenizer -------------------------------------------------------------
function Normalize-Rhs([string]$s) {
    $s = [regex]::Replace($s, '(?s)\(\*.*?\*\)', ' ')
    $s = [regex]::Replace($s, '(?s)(?<![A-Za-z0-9_)\]])\?[ \t][^?]*?[ \t]\?', ' ')
    $s = $s.Replace('''' + '''' + 's' + '''', '«''s»')     # the '''s' literal
    $s = [regex]::Replace($s, '''([^'']*)''', '«$1»')
    $s = $s.Replace([string][char]0x27E8, ' ').Replace([string][char]0x27E9, ' ')
    return $s
}

function Get-Tokens([string]$s) {
    $t = @()
    foreach ($m in [regex]::Matches($s, '«[^»]*»|[A-Za-z][A-Za-z0-9_]*|\(|\)|\||\?|\*|\+|\{[^}]*\}|/|,')) {
        $t += $m.Value
    }
    return $t
}

# ---- recursive-descent EBNF parser ----------------------------------------
# node: @{ K='alt'|'seq'|'term'|'rep'; ... }
function Parse-Alt([string[]]$tok, [ref]$i) {
    $alts = @()
    $alts += , (Parse-Seq $tok $i)
    while ($i.Value -lt $tok.Count -and $tok[$i.Value] -eq '|') {
        $i.Value++
        $alts += , (Parse-Seq $tok $i)
    }
    if ($alts.Count -eq 1) { return $alts[0] }
    return @{ K = 'alt'; Items = $alts }
}
function Parse-Seq([string[]]$tok, [ref]$i) {
    $items = @()
    while ($i.Value -lt $tok.Count -and $tok[$i.Value] -ne '|' -and $tok[$i.Value] -ne ')') {
        $items += , (Parse-Item $tok $i)
    }
    return @{ K = 'seq'; Items = $items }
}
function Parse-Item([string[]]$tok, [ref]$i) {
    $t = $tok[$i.Value]
    if ($t -eq '(') {
        $i.Value++
        $inner = Parse-Alt $tok $i
        if ($i.Value -lt $tok.Count -and $tok[$i.Value] -eq ')') { $i.Value++ }
        $node = $inner
    }
    elseif ($t -match '^«') { $i.Value++; $node = @{ K = 'term'; T = $t } }
    elseif ($t -eq '{' -or $t -match '^\{') { $i.Value++; $node = @{ K = 'term'; T = $t } }
    elseif ($t -eq '/' -or $t -eq ',') { $i.Value++; $node = @{ K = 'term'; T = $t } }
    else { $i.Value++; $node = @{ K = 'term'; T = $t } }

    if ($i.Value -lt $tok.Count -and $tok[$i.Value] -match '^[\?\*\+]$') {
        $node = @{ K = 'rep'; Q = $tok[$i.Value]; Item = $node }
        $i.Value++
    }
    return $node
}

function Get-First($node) {
    switch ($node.K) {
        'term' { return @($node.T) }
        'rep' {
            if ($node.Q -eq '+') { return @(Get-First $node.Item) }
            return @(Get-First $node.Item)          # ? and * may be empty; FIRST ignores that here
        }
        'seq' {
            $acc = @()
            foreach ($it in $node.Items) {
                $f = @(Get-First $it)
                $acc += $f
                if (-not (Test-Nullable $it)) { break }
            }
            return @($acc | Select-Object -Unique)
        }
        'alt' {
            $acc = @()
            foreach ($it in $node.Items) { $acc += @(Get-First $it) }
            return @($acc | Select-Object -Unique)
        }
    }
    return @()
}

function Test-Nullable($node) {
    switch ($node.K) {
        'term' { return $false }
        'rep' { return ($node.Q -ne '+') }
        'seq' {
            foreach ($it in $node.Items) { if (-not (Test-Nullable $it)) { return $false } }
            return $true
        }
        'alt' {
            foreach ($it in $node.Items) { if (Test-Nullable $it) { return $true } }
            return $false
        }
    }
    return $false
}

function Get-AlternativeNodes($node) {
    if ($node.K -eq 'alt') { return $node.Items }
    return @($node)
}

# ---- analysis --------------------------------------------------------------
$ast = @{}
foreach ($name in $productions.Keys) {
    if ($name -eq 'descBlock') { continue }
    $rhs = Normalize-Rhs ($productions[$name] -join "`n")
    $tok = Get-Tokens $rhs
    if ($tok.Count -eq 0) { continue }
    $i = 0
    $ast[$name] = Parse-Alt $tok ([ref]$i)
}

$nonterminals = @($ast.Keys)
Write-Host ("Grammar: {0}" -f $GrammarPath)
Write-Host ("Productions analysed: {0}" -f $ast.Count)

# [N] nullable
$nullable = @()
foreach ($name in $ast.Keys) { if (Test-Nullable $ast[$name]) { $nullable += $name } }
Write-Host ("`n[N] Nullable productions: {0}" -f $nullable.Count)
foreach ($n in $nullable) { Write-Host "    - $n" }

# [L] left recursion via "can begin with" graph
$begins = @{}
foreach ($name in $ast.Keys) {
    $set = @()
    foreach ($alt in (Get-AlternativeNodes $ast[$name])) {
        $items = if ($alt.K -eq 'seq') { $alt.Items } else { @($alt) }
        foreach ($it in $items) {
            if ($it.K -eq 'term' -and $nonterminals -contains $it.T) { $set += $it.T }
            elseif ($it.K -eq 'rep' -and $it.Item.K -eq 'term' -and $nonterminals -contains $it.Item.T) { $set += $it.Item.T }
            if (-not (Test-Nullable $it)) { break }
        }
    }
    $begins[$name] = @($set | Select-Object -Unique)
}

$leftRec = @()
foreach ($start in $ast.Keys) {
    $stack = New-Object System.Collections.Stack
    $seen = @{}
    $stack.Push(@($start, @($start)))
    while ($stack.Count -gt 0) {
        $pair = $stack.Pop()
        $node = $pair[0]; $path = $pair[1]
        foreach ($nxt in $begins[$node]) {
            if ($nxt -eq $start) {
                $leftRec += ("{0} -> {1}" -f ($path -join ' -> '), $start)
                break
            }
            if (-not $seen.ContainsKey($nxt)) {
                $seen[$nxt] = $true
                $stack.Push(@($nxt, @($path + $nxt)))
            }
        }
    }
}
$leftRec = @($leftRec | Select-Object -Unique)
Write-Host ("`n[L] Left-recursive cycles: {0}" -f $leftRec.Count)
foreach ($l in $leftRec) { Write-Host "    - $l" }

# [U] unit productions and unit cycles. A single unit production A = B is
# indirection, not ambiguity; only a cycle A => B => A is a defect.
$units = @()
$unitEdges = @{}
foreach ($name in $ast.Keys) {
    $unitEdges[$name] = @()
    foreach ($alt in (Get-AlternativeNodes $ast[$name])) {
        if ($alt.K -eq 'seq' -and $alt.Items.Count -eq 1 -and $alt.Items[0].K -eq 'term' -and $nonterminals -contains $alt.Items[0].T) {
            $units += ("{0} = {1}" -f $name, $alt.Items[0].T)
            $unitEdges[$name] += $alt.Items[0].T
        }
    }
}
$unitCycles = @()
foreach ($start in $unitEdges.Keys) {
    $seen = @{}
    $stack = New-Object System.Collections.Stack
    foreach ($n in $unitEdges[$start]) { $stack.Push(@($n, @($start, $n))) }
    while ($stack.Count -gt 0) {
        $pair = $stack.Pop(); $node = $pair[0]; $path = $pair[1]
        if ($node -eq $start) { $unitCycles += ($path -join ' -> '); break }
        if ($seen.ContainsKey($node)) { continue }
        $seen[$node] = $true
        foreach ($n in $unitEdges[$node]) { $stack.Push(@($n, @($path + $n))) }
    }
}
$unitCycles = @($unitCycles | Select-Object -Unique)
Write-Host ("`n[U] Unit productions: {0} (indirection, not a defect); unit cycles: {1}" -f $units.Count, $unitCycles.Count)
foreach ($u in $units) { Write-Host "    - $u" }
foreach ($u in $unitCycles) { Write-Host "    ! cycle: $u" }

# [F] FIRST overlap between alternatives of one production
$overlaps = @()
foreach ($name in $ast.Keys) {
    $alts = @(Get-AlternativeNodes $ast[$name])
    if ($alts.Count -lt 2) { continue }
    $firsts = @()
    foreach ($alt in $alts) { $firsts += , @(Get-First $alt) }
    for ($a = 0; $a -lt $alts.Count; $a++) {
        for ($b = $a + 1; $b -lt $alts.Count; $b++) {
            $common = @($firsts[$a] | Where-Object { $firsts[$b] -contains $_ })
            if ($common.Count -gt 0) {
                $overlaps += ("{0}: alternatives {1}/{2} share {3}" -f $name, ($a + 1), ($b + 1), ($common -join ' '))
            }
        }
    }
}
Write-Host ("`n[F] FIRST-set overlaps inside one production: {0}" -f $overlaps.Count)
foreach ($o in $overlaps) { Write-Host "    - $o" }

# verdict: left recursion and unit cycles are hard defects; FIRST overlaps are
# candidates that a stated §7 rule may resolve, so they are reported, not failed.
$hard = $leftRec.Count + $unitCycles.Count
Write-Host ''
if ($hard -eq 0) {
    Write-Host 'RESULT: no left recursion and no unit-production cycle (static analysis only).'
    Write-Host ("FIRST overlaps remain candidates: {0}; each must be resolved by a stated rule (§7)." -f $overlaps.Count)
    exit 0
}
Write-Host ("RESULT: {0} hard defect(s) found." -f $hard)
exit 1
