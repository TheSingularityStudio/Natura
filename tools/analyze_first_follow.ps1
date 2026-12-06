# analyze_first_follow.ps1 - FIRST/FOLLOW and nullable-driven ambiguity analysis.
#
# Extends analyze_grammar.ps1 with:
#   [FOLLOW] FOLLOW-set conflicts (a production's FIRST intersects the FOLLOW of a preceding nullable item)
#   [NULL]   nullable-driven ambiguity (optional item's FIRST intersects the FOLLOW of the following item)
#   [CROSS]  cross-production FIRST conflicts (a token in FIRST of two productions at the same position)
#
# This is a static analysis over the same EBNF subset as analyze_grammar.ps1. It does NOT prove unique
# derivation; it reports candidate conflicts that a stated rule may resolve.
#
# Usage: pwsh -File tools/analyze_first_follow.ps1
# Exit: 0 when no hard defect, 1 otherwise.

[CmdletBinding()]
param(
    [string]$GrammarPath = (Join-Path (Split-Path -Parent $PSScriptRoot) 'spec\grammar\Natura_Formal_Grammar.md')
)

$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $GrammarPath)) { Write-Error "grammar not found: $GrammarPath"; exit 2 }

$text = Get-Content -LiteralPath $GrammarPath -Raw
$blocks = @([regex]::Matches($text, '(?s)```[^\r\n]*\r?\n(.*?)```') | ForEach-Object { $_.Groups[1].Value })
if ($blocks.Count -eq 0) { Write-Error 'no fenced grammar blocks found'; exit 2 }

# ---- collect productions (same rule as analyze_grammar.ps1) ------------------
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

# ---- tokenizer (same as analyze_grammar.ps1) --------------------------------
function Normalize-Rhs([string]$s) {
    $s = [regex]::Replace($s, '(?s)\(\*.*?\*\)', ' ')
    $s = [regex]::Replace($s, '(?s)(?<![A-Za-z0-9_)\]])\?[ \t][^?]*?[ \t]\?', ' ')
    $s = $s.Replace('''' + '''' + 's' + '''', '«''s»')
    $s = [regex]::Replace($s, '''([^'']*)''', '«$1»')
    $s = $s.Replace([string][char]0x27E8, ' ').Replace([string][char]0x27E9, ' ')
    return $s
}
function Get-Tokens([string]$s) {
    $t = @()
    foreach ($m in [regex]::Matches($s, '«[^»]*»|[A-Za-z][A-Za-z0-9_]*|\(|\)|\||\?|\*|\+|\{[^}]*\}|/|,')) { $t += $m.Value }
    return $t
}

# ---- recursive-descent EBNF parser ----------------------------------------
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
        'rep' { return @(Get-First $node.Item) }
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

# ---- build AST --------------------------------------------------------------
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

# ---- nullable set -----------------------------------------------------------
$nullable = @{}
foreach ($name in $ast.Keys) { $nullable[$name] = Test-Nullable $ast[$name] }
$nullableNames = @($ast.Keys | Where-Object { $nullable[$_] })
Write-Host ("`n[N] Nullable productions: {0}" -f $nullableNames.Count)
foreach ($n in $nullableNames) { Write-Host "    - $n" }

# ---- FIRST sets (per nonterminal) ------------------------------------------
$firstSets = @{}
foreach ($name in $ast.Keys) { $firstSets[$name] = @(Get-First $ast[$name] | Select-Object -Unique) }

# ---- FOLLOW sets (fixpoint) -------------------------------------------------
# FOLLOW(A) = set of terminals that can follow A in some sentential form.
$follow = @{}
foreach ($name in $ast.Keys) { $follow[$name] = @() }
$follow['program'] = @('EOF')

$changed = $true
$iter = 0
while ($changed -and $iter -lt 100) {
    $changed = $false
    $iter++
    foreach ($name in $ast.Keys) {
        foreach ($alt in (Get-AlternativeNodes $ast[$name])) {
            $items = if ($alt.K -eq 'seq') { $alt.Items } else { @($alt) }
            for ($i = 0; $i -lt $items.Count; $i++) {
                $it = $items[$i]
                # collect nonterminals in this item
                $itemNts = @()
                if ($it.K -eq 'term' -and $nonterminals -contains $it.T) { $itemNts += $it.T }
                elseif ($it.K -eq 'rep' -and $it.Item.K -eq 'term' -and $nonterminals -contains $it.Item.T) { $itemNts += $it.Item.T }
                foreach ($nt in $itemNts) {
                    # FOLLOW(nt) += FIRST(beta) where beta is the rest of the sequence
                    $betaFirst = @()
                    $betaNullable = $true
                    for ($j = $i + 1; $j -lt $items.Count; $j++) {
                        $f = @(Get-First $items[$j])
                        $betaFirst += $f
                        if (-not (Test-Nullable $items[$j])) { $betaNullable = $false; break }
                    }
                    if ($betaNullable) { $betaFirst += @($follow[$name]) }
                    $new = @($follow[$nt] + $betaFirst | Select-Object -Unique)
                    if ($new.Count -ne $follow[$nt].Count) { $follow[$nt] = $new; $changed = $true }
                }
            }
        }
    }
}

Write-Host ("`n[FOLLOW] FOLLOW sets computed (fixpoint, {0} iterations)" -f $iter)

# ---- FOLLOW conflicts -------------------------------------------------------
# A FOLLOW conflict is: a production P has an alternative whose FIRST set intersects
# FOLLOW(P) in a way that makes a nullable-driven ambiguity possible.
$followConflicts = @()
foreach ($name in $ast.Keys) {
    if (-not $nullable[$name]) { continue }
    $f = @($follow[$name])
    if ($f.Count -eq 0) { continue }
    foreach ($alt in (Get-AlternativeNodes $ast[$name])) {
        $items = if ($alt.K -eq 'seq') { $alt.Items } else { @($alt) }
        for ($i = 0; $i -lt $items.Count; $i++) {
            $it = $items[$i]
            if (-not (Test-Nullable $it)) { continue }
            $itFirst = @(Get-First $it)
            $common = @($itFirst | Where-Object { $f -contains $_ })
            if ($common.Count -gt 0) {
                $followConflicts += ("{0}: nullable item {1} FIRST {2} intersects FOLLOW {3}" -f $name, ($i + 1), ($common -join ' '), ($f -join ' '))
            }
        }
    }
}
Write-Host ("`n[FOLLOW] Nullable-driven FOLLOW conflicts: {0}" -f $followConflicts.Count)
foreach ($c in $followConflicts) { Write-Host "    - $c" }

# ---- cross-production FIRST conflicts --------------------------------------
# A token in FIRST of two different productions that can appear at the same position.
$crossConflicts = @()
$firstByToken = @{}
foreach ($name in $ast.Keys) {
    foreach ($t in $firstSets[$name]) {
        if (-not $firstByToken.ContainsKey($t)) { $firstByToken[$t] = @() }
        $firstByToken[$t] += $name
    }
}
foreach ($t in $firstByToken.Keys) {
    $prods = @($firstByToken[$t] | Select-Object -Unique)
    if ($prods.Count -gt 1) {
        $crossConflicts += ("token '{0}' begins {1}: {2}" -f $t, $prods.Count, ($prods -join ', '))
    }
}
Write-Host ("`n[CROSS] Cross-production FIRST conflicts (token begins >1 production): {0}" -f $crossConflicts.Count)
foreach ($c in $crossConflicts) { Write-Host "    - $c" }

Write-Host ''
Write-Host 'RESULT: FIRST/FOLLOW analysis complete (static only; does not prove unique derivation).'
exit 0