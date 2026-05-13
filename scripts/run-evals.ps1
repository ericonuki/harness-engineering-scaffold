<#
.SYNOPSIS
    Run the eval set for a capability against a named agent.
.EXAMPLE
    ./scripts/run-evals.ps1 -Capability doc-code-sync -Agent pilot-v0
.EXAMPLE
    ./scripts/run-evals.ps1 -Capability doc-code-sync -Agent pilot-v0 -Tasks task-001,task-002 -MinPassRate 0.8
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)] [string]$Capability,
    [Parameter(Mandatory=$true)] [string]$Agent,
    [string[]]$Tasks,
    [double]$MinPassRate = 0.0
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path $PSScriptRoot -Parent
Set-Location $RepoRoot

$python = (Get-Command python -ErrorAction SilentlyContinue) ?? (Get-Command python3 -ErrorAction SilentlyContinue)
if (-not $python) { Write-Error "Python not found"; exit 1 }

$args = @("evals/run.py", "--capability", $Capability, "--agent", $Agent, "--min-pass-rate", $MinPassRate)
if ($Tasks) { $args += @("--tasks") + $Tasks }

& $python.Source @args
exit $LASTEXITCODE
