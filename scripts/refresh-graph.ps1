<#
.SYNOPSIS
    Refresh the graphify knowledge graph for this repo.
.DESCRIPTION
    Graphify is invoked via the Claude Code /graphify skill — it cannot be
    invoked headlessly from PowerShell (yet). This script prints the
    invocation steps and verifies the output lands in graphify-out/.
#>

[CmdletBinding()]
param()

$RepoRoot = Split-Path $PSScriptRoot -Parent
Set-Location $RepoRoot

Write-Host "Graphify must be invoked from inside Claude Code." -ForegroundColor Yellow
Write-Host ""
Write-Host "Steps:"
Write-Host "  1. Open Claude Code in this directory:  claude"
Write-Host "  2. At the prompt, type:                 /graphify"
Write-Host "  3. Confirm the run when prompted"
Write-Host "  4. Re-run this script to verify output"
Write-Host ""

$out = Join-Path $RepoRoot "graphify-out"
if (Test-Path (Join-Path $out "graph.json")) {
    Write-Host "✓ graphify-out/graph.json present" -ForegroundColor Green
    if (Test-Path (Join-Path $out "audit.md")) {
        Write-Host "✓ graphify-out/audit.md present (commit this)" -ForegroundColor Green
    } else {
        Write-Warning "graphify-out/audit.md missing — run /graphify-propagate to generate"
    }
} else {
    Write-Warning "graphify-out/graph.json not yet generated"
}
