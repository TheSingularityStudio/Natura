# test_grammar_checker.ps1 - negative and control regression tests for check_grammar.ps1
#
# Each case copies the real grammar to a temporary file, injects one defect (or
# one control construct), runs the checker against that copy, and asserts on the
# checker's output. The tracked grammar is never modified; the temporary
# directory is removed afterwards.
#
# Usage:  pwsh -File tools/test_grammar_checker.ps1
# Exit:   0 when every case behaves as expected, 1 otherwise.

[CmdletBinding()]
param(
    [string]$GrammarPath = (Join-Path (Split-Path -Parent $PSScriptRoot) 'spec\grammar\Natura_Formal_Grammar.md'),
    [string]$CheckerPath = (Join-Path $PSScriptRoot 'check_grammar.ps1')
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $GrammarPath)) { Write-Error "grammar not found: $GrammarPath"; exit 2 }
if (-not (Test-Path -LiteralPath $CheckerPath)) { Write-Error "checker not found: $CheckerPath"; exit 2 }

$original = Get-Content -LiteralPath $GrammarPath -Raw
$tempRoot = Join-Path ([IO.Path]::GetTempPath()) ("natura-grammar-tests-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tempRoot | Out-Null

$cases = @(
    @{
        Name        = 'C1 known double-NEWLINE defect in tryStmt'
        Pattern     = 'tryStmt\s+=\s+''try'' ''to'' actionStmt retryClause\? statement\*'
        Replacement = "tryStmt        = 'try' 'to' actionStmt retryClause? NEWLINE statement* endMarker"
        ExpectExit  = 1
        MustMatch   = 'tryStmt consumes NEWLINE twice'
        MustNotMatch = ''
    },
    @{
        Name        = 'C2 action alternative loses its line terminator'
        Pattern     = "deletion\s+=\s+'delete' nameRef '\.'\? NEWLINE"
        Replacement = "deletion       = 'delete' nameRef '.'?"
        ExpectExit  = 1
        MustMatch   = 'action alternative beginning ''deletion'' does not end a logical line'
        MustNotMatch = ''
    },
    @{
        Name        = 'C3 undefined nonterminal is reported'
        Pattern     = "deletion\s+=\s+'delete' nameRef"
        Replacement = "deletion       = 'delete' nameRefMissing"
        ExpectExit  = 1
        MustMatch   = '[1] Undefined nonterminal references: 1'
        MustNotMatch = ''
    },
    @{
        Name        = 'C4 duplicate production definition is reported'
        Pattern     = "deletion\s+=\s+'delete' nameRef '\.'\? NEWLINE"
        Replacement = "deletion       = 'delete' nameRef '.'? NEWLINE`ndeletion       = 'delete2' nameRef NEWLINE"
        ExpectExit  = 1
        MustMatch   = '[2] Duplicate production definitions: 1'
        MustNotMatch = ''
    },
    @{
        Name        = 'C5 control: optional group before NEWLINE is not a double'
        Pattern     = "stopStmt\s+=\s+'stop' 'the' ⟨NAME⟩ '\.'\? NEWLINE"
        Replacement = "stopStmt       = 'stop' 'the' ⟨NAME⟩ ( 'now' )? '.'? NEWLINE"
        ExpectExit  = 0
        MustMatch   = '[9] Double line-boundary consumption problems: 0'
        MustNotMatch = 'consumes NEWLINE twice'
    },
    @{
        Name        = 'C6 control: optional prefix token before NEWLINE is not a double'
        Pattern     = "stopStmt\s+=\s+'stop' 'the' ⟨NAME⟩ '\.'\? NEWLINE"
        Replacement = "stopStmt       = 'stop' 'the' ⟨NAME⟩ 'please'? '.'? NEWLINE"
        ExpectExit  = 0
        MustMatch   = '[9] Double line-boundary consumption problems: 0'
        MustNotMatch = 'consumes NEWLINE twice'
    },
    @{
        Name        = 'C7 control: optional trailing NEWLINE is not a double'
        Pattern     = "field\s+=\s+⟨NAME⟩ ':' expr"
        Replacement = "field          = ⟨NAME⟩ ':' expr NEWLINE?"
        ExpectExit  = 0
        MustMatch   = '[9] Double line-boundary consumption problems: 0'
        MustNotMatch = 'consumes NEWLINE twice'
    },
    @{
        Name        = 'C8 a production annotated CONT that also ends in NEWLINE'
        Pattern     = "clockDirective\s+=\s+'use' 'the' 'clock' nameRef '\.'\? NEWLINE"
        Replacement = "clockDirective       = 'use' 'the' 'clock' nameRef '.'? NEWLINE ⟦CONT⟧"
        ExpectExit  = 1
        MustMatch   = '[11] Continuation annotations'
        MustNotMatch = ''
    }
)

$failures = 0
$index = 0
$hostExe = (Get-Process -Id $PID).Path
try {
    foreach ($case in $cases) {
        $index++
        $caseFile = Join-Path $tempRoot ("case$index.md")
        $mutated = [regex]::Replace($original, $case.Pattern, $case.Replacement, 1)
        if ($mutated -eq $original) {
            Write-Host ("FAIL {0}: the case pattern did not match the grammar" -f $case.Name)
            $failures++
            continue
        }
        Set-Content -LiteralPath $caseFile -Value $mutated -NoNewline

        $output = (& $hostExe -NoProfile -File $CheckerPath -GrammarPath $caseFile 2>&1 | Out-String)
        $exit = $LASTEXITCODE
        $ok = $true
        $why = @()

        if ($exit -ne $case.ExpectExit) { $ok = $false; $why += "exit $exit, expected $($case.ExpectExit)" }
        if ($case.MustMatch -and ($output -notmatch [regex]::Escape($case.MustMatch))) {
            $ok = $false; $why += "missing '$($case.MustMatch)'"
        }
        if ($case.MustNotMatch -and ($output -match [regex]::Escape($case.MustNotMatch))) {
            $ok = $false; $why += "unexpected '$($case.MustNotMatch)'"
        }

        if ($ok) {
            Write-Host ("PASS {0} (exit {1})" -f $case.Name, $exit)
        }
        else {
            Write-Host ("FAIL {0}: {1}" -f $case.Name, ($why -join '; '))
            $failures++
        }
    }
}
finally {
    Remove-Item -LiteralPath $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host ''
if ($failures -eq 0) {
    Write-Host ("RESULT: {0} checker cases behaved as expected." -f $cases.Count)
    exit 0
}
else {
    Write-Host ("RESULT: {0} of {1} checker cases failed." -f $failures, $cases.Count)
    exit 1
}
