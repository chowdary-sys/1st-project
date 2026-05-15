<#
Simple validator for `.agent.md` files. Checks frontmatter presence and required keys.
Run from PowerShell with:

  pwsh -NoProfile -ExecutionPolicy Bypass -File "scripts\validate_agents.ps1"

#>
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Resolve-Path -Path (Join-Path $scriptDir '..') | Select-Object -ExpandProperty Path
Write-Output "Scanning workspace for .agent.md files under: $root"

$files = Get-ChildItem -Path $root -Recurse -Include "*.agent.md" | Where-Object { $_.PSIsContainer -eq $false }
if (-not $files) {
    Write-Output "No agent files found."
    exit 1
}

$required = @('name','scope','mode','tool_preferences')
$errors = @()

foreach ($f in $files) {
    $content = Get-Content -Raw -Path $f.FullName -ErrorAction SilentlyContinue
    if (-not $content) { $errors += "$($f.FullName): cannot read file"; continue }

    $match = [regex]::Match($content, '---\s*([\s\S]*?)\s*---', [System.Text.RegularExpressions.RegexOptions]::Singleline)
    if (-not $match.Success) { $errors += "$($f.FullName): missing YAML frontmatter (--- ... ---)"; continue }

    $fm = $match.Groups[1].Value
    foreach ($k in $required) {
        if ($fm -notmatch "(?m)^\s*$k\s*:") { $errors += "$($f.FullName): missing required key '$k' in frontmatter" }
    }

    # Quick sanity: ensure trigger_phrases or description exists
    if ($fm -notmatch "(?m)^\s*trigger_phrases\s*:|(?m)^\s*description\s*:") {
        $errors += "$($f.FullName): consider adding 'trigger_phrases' or 'description' for clarity"
    }
}

if ($errors.Count -eq 0) {
    Write-Output "OK: All agent files passed basic validation."
    exit 0
} else {
    Write-Output "Validation found issues:"
    $errors | ForEach-Object { Write-Output " - $_" }
    exit 1
}
