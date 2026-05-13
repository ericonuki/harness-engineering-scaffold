<#
.SYNOPSIS
    First-run setup for the harness-engineering pilot.
.DESCRIPTION
    - Verifies prerequisites (Python, optionally Docker, optionally duckdb CLI)
    - Initializes the trajectory store
    - Optionally runs graphify over the repo
    - Prints what to do next
#>

[CmdletBinding()]
param(
    [switch]$SkipGraphify,
    [switch]$SkipDockerBuild
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path $PSScriptRoot -Parent
Set-Location $RepoRoot

Write-Host "== Harness Engineering Pilot — bootstrap ==" -ForegroundColor Cyan
Write-Host "Repo: $RepoRoot"

# ---- Python -----------------------------------------------------------
$python = (Get-Command python -ErrorAction SilentlyContinue) ?? (Get-Command python3 -ErrorAction SilentlyContinue)
if (-not $python) {
    Write-Error "Python not found in PATH. Install Python 3.10+ first."
    exit 1
}
Write-Host "Python: $($python.Source)"

# Pip deps (host-side, light — heavy stuff lives in the sandbox)
& $python.Source -m pip install --quiet duckdb pydantic pyyaml jsonschema 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Warning "pip install failed; the runner will fall back to JSONL trajectory storage."
}

# ---- Docker (optional) -------------------------------------------------
if (-not $SkipDockerBuild) {
    if (Get-Command docker -ErrorAction SilentlyContinue) {
        Write-Host "Building sandbox image..."
        docker build -t harness-pilot:latest "$RepoRoot/env/sandbox/" | Out-Host
    } else {
        Write-Warning "Docker not found; sandbox features will be skipped. Install Docker Desktop for full pilot."
    }
} else {
    Write-Host "Skipping docker build (--SkipDockerBuild)"
}

# ---- Trajectory store --------------------------------------------------
$trajDir = Join-Path $RepoRoot "trajectories"
if (-not (Test-Path $trajDir)) { New-Item -ItemType Directory -Path $trajDir | Out-Null }
$schemaPath = Join-Path $trajDir "schema.sql"
$dbPath     = Join-Path $trajDir "store.duckdb"

if (Get-Command duckdb -ErrorAction SilentlyContinue) {
    Write-Host "Initializing DuckDB store at $dbPath"
    duckdb $dbPath -c ".read $schemaPath" | Out-Host
} else {
    Write-Host "duckdb CLI not found — store will be created on first run by evals/run.py"
}

# ---- Graphify (optional) ----------------------------------------------
if (-not $SkipGraphify) {
    Write-Host ""
    Write-Host "NOTE: graphify runs via the Claude Code /graphify skill, not from this script."
    Write-Host "      Open Claude Code in this directory and type:  /graphify"
    Write-Host "      Commit the resulting graphify-out/audit.md."
}

# ---- Done --------------------------------------------------------------
Write-Host ""
Write-Host "Bootstrap complete." -ForegroundColor Green
Write-Host ""
Write-Host "Next:"
Write-Host "  1. ./scripts/run-evals.ps1 -Capability doc-code-sync -Agent pilot-v0"
Write-Host "  2. ./scripts/show-metrics.ps1"
Write-Host "  3. Read docs/PICK-YOUR-TASK.md and pick your real task class"
