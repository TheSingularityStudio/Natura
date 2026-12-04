# build_registry.ps1 — regenerate spec/registry/Semantic_Rules_Registry.md
# Extracts every rule definition from the 0.4 baseline and the 0.5 specification
# so that the index cannot drift from the normative text.
# Usage:  pwsh -File tools/build_registry.ps1

$root = Split-Path -Parent $PSScriptRoot
$old  = Join-Path $root 'Natura_Language_Specification_0.4_Collection_Update.md'
$new  = Join-Path $root 'spec\Natura_Language_Specification_0.5.md'
$outFile = Join-Path $root 'spec\registry\Semantic_Rules_Registry.md'

function Get-Rules([string]$file, [string]$pattern) {
    $part = ''
    $rows = @()
    foreach ($line in Get-Content -LiteralPath $file) {
        if ($line -match '^#\s+(Part\s+[IVX]+.*)$') { $part = $Matches[1].Trim() }
        if ($line -match $pattern) {
            $id = $Matches[1]
            $title = $Matches[2].Trim().TrimEnd('*', ' ', ':')
            $rows += "| $id | $title | $part |"
        }
    }
    return $rows
}

$r04 = Get-Rules $old '^\s*-\s+\*\*(S-\d+)\s+—\s+([^:\*]+)'
$r05 = Get-Rules $new '^\*\*(S-\d+)\s+—\s+(.+?)\*\*'

$out = @(
  '# Natura Semantic Rules Registry',
  '',
  '**Generated from:** `Natura_Language_Specification_0.4_Collection_Update.md` (S-01 … S-137) and `Natura_Language_Specification_0.5.md` (S-138 … S-691).',
  '**Do not edit by hand:** regenerate with `tools/build_registry.ps1` so the index cannot drift from the specification.',
  '',
  '| Range | Count | Status |',
  '|---|---|---|',
  "| S-01 … S-75 | 75 | **Confirmed** |",
  "| S-76 … S-137 | 62 | **Recommended and adopted** (0.4 collection semantics) |",
  "| S-138 … S-691 | $($r05.Count) | **Recommended and adopted** (0.5) |",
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
  '',
  '## Part A — 0.4 baseline rules (S-01 … S-137)',
  '',
  '| ID | Title | Section |',
  '|---|---|---|'
) + $r04 + @(
  '',
  '## Part B — 0.5 rules (S-138 … S-691)',
  '',
  '| ID | Title | Section |',
  '|---|---|---|'
) + $r05

Set-Content -LiteralPath $outFile -Value $out -Encoding utf8
Write-Host "0.4 rules: $($r04.Count); 0.5 rules: $($r05.Count)"
