# check_registry.ps1 - static checks for spec/grammar/Approved_Variant_Registry.md
#
# Checks:
#   [1] every entry id is V-nnn, unique, and in ascending order
#   [2] every row has the five columns (id, variant, canonical, rule, test)
#   [3] every Rule column names an S-nnn that exists in the specification
#   [4] every Test column names a T-Vnnn that exists in the conformance suite,
#       and every T-Vnnn in the suite is listed here
#   [5] the rewriter contract states idempotence and one-pass application (S-711)
#   [6] the V-006 guard is present: its pattern excludes `the task`, so canonical
#       `Run the task X with …` is not rewritten (S-711)
#
# This does not execute the rewriter: it cannot prove confluence for arbitrary
# text. It checks the properties that are decidable from the files themselves.
#
# Usage: pwsh -File tools/check_registry.ps1
# Exit: 0 when every check passes, 1 otherwise.

[CmdletBinding()]
param(
    [string]$RegistryPath = (Join-Path (Split-Path -Parent $PSScriptRoot) 'spec\grammar\Approved_Variant_Registry.md'),
    [string]$SpecPath     = (Join-Path (Split-Path -Parent $PSScriptRoot) 'spec\Natura_Language_Specification_0.5.md'),
    [string]$SuitePath    = (Join-Path (Split-Path -Parent $PSScriptRoot) 'spec\tests\Conformance_Test_Suite.md')
)

$ErrorActionPreference = 'Stop'
foreach ($p in @($RegistryPath, $SpecPath, $SuitePath)) {
    if (-not (Test-Path -LiteralPath $p)) { Write-Error "not found: $p"; exit 2 }
}

$reg = Get-Content -LiteralPath $RegistryPath -Raw
$spec = Get-Content -LiteralPath $SpecPath -Raw
$suite = Get-Content -LiteralPath $SuitePath -Raw
$failures = 0

# ---- [1][2] parse the variant table ---------------------------------------
$rows = @()
foreach ($line in ($reg -split "`r?`n")) {
    if ($line -match '^\|\s*(V-\d{3})\s*\|(.+)$') {
        $cells = @($line.Trim().Trim('|').Split('|') | ForEach-Object { $_.Trim() })
        $rows += [pscustomobject]@{
            Id       = $cells[0]
            Variant  = $cells[1]
            Canon    = $cells[2]
            Rule     = $cells[3]
            Test     = $cells[4]
            Cols     = $cells.Count
        }
    }
}

$ids = @($rows | ForEach-Object { $_.Id })
$dupIds = @($ids | Group-Object | Where-Object Count -gt 1 | ForEach-Object Name)
$badCols = @($rows | Where-Object { $_.Cols -ne 5 } | ForEach-Object Id)
$notAscending = @()
for ($i = 1; $i -lt $ids.Count; $i++) { if ([int]$ids[$i].Substring(2) -le [int]$ids[$i - 1].Substring(2)) { $notAscending += $ids[$i] } }

$p = @()
if ($rows.Count -eq 0) { $p += 'no variant rows found' }
if ($dupIds.Count -gt 0) { $p += "duplicate ids: $($dupIds -join ', ')" }
if ($badCols.Count -gt 0) { $p += "rows without five columns: $($badCols -join ', ')" }
if ($notAscending.Count -gt 0) { $p += "ids not ascending: $($notAscending -join ', ')" }
Write-Host ("[1] Variant ids unique and ascending: {0} entries, {1} problem(s)" -f $rows.Count, $p.Count)
foreach ($x in $p) { Write-Host "    - $x"; $failures++ }

# ---- [3] Rule column resolves --------------------------------------------
$ruleHeads = @([regex]::Matches($spec, '(?m)^\*\*S-(\d{2,3}) — ') | ForEach-Object { [int]$_.Groups[1].Value })
$badRules = @()
foreach ($r in $rows) {
    foreach ($m in [regex]::Matches($r.Rule, 'S-(\d{2,3})')) {
        if ($ruleHeads -notcontains [int]$m.Groups[1].Value) { $badRules += "$($r.Id) -> S-$($m.Groups[1].Value)" }
    }
}
Write-Host ("[2] Rule references resolve: {0} problem(s)" -f $badRules.Count)
foreach ($x in $badRules) { Write-Host "    - $x"; $failures++ }

# ---- [4] test cross-reference --------------------------------------------
$suiteTests = @([regex]::Matches($suite, '(?m)^\| (T-V\d{3}) \|') | ForEach-Object { $_.Groups[1].Value })
$tableTests = @($rows | ForEach-Object { $_.Test } | Where-Object { $_ -match '^T-V\d{3}$' })
$missingInSuite = @($tableTests | Where-Object { $suiteTests -notcontains $_ })
$missingInTable = @($suiteTests | Where-Object { $tableTests -notcontains $_ })
$t = @()
if ($missingInSuite.Count -gt 0) { $t += "test not in suite: $($missingInSuite -join ', ')" }
if ($missingInTable.Count -gt 0) { $t += "suite test not in registry: $($missingInTable -join ', ')" }
Write-Host ("[3] Variant/test cross-reference: {0} problem(s)" -f $t.Count)
foreach ($x in $t) { Write-Host "    - $x"; $failures++ }

# ---- [5] contract states idempotence and one pass -------------------------
$c = @()
if ($reg -notmatch '(?i)idempotent') { $c += 'contract does not state idempotence (S-711)' }
if ($reg -notmatch '(?i)one pass') { $c += 'contract does not state one-pass application (S-711)' }
if ($spec -notmatch '\*\*S-711 —') { $c += 'S-711 is not defined in the specification' }
Write-Host ("[4] Rewriter contract: {0} problem(s)" -f $c.Count)
foreach ($x in $c) { Write-Host "    - $x"; $failures++ }

# ---- [6] V-006 guard present ---------------------------------------------
$v6 = $rows | Where-Object { $_.Id -eq 'V-006' }
$g = @()
if (-not $v6) { $g += 'V-006 is not listed' }
elseif ($v6.Variant -notmatch 'the task') { $g += 'V-006 pattern does not exclude `the task` (S-711)' }
Write-Host ("[5] V-006 idempotence guard: {0} problem(s)" -f $g.Count)
foreach ($x in $g) { Write-Host "    - $x"; $failures++ }

Write-Host ''
if ($failures -eq 0) {
    Write-Host 'RESULT: registry structure and cross-references consistent (static check only).'
    exit 0
}
Write-Host ("RESULT: {0} issue(s) found." -f $failures)
exit 1
