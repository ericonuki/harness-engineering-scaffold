<#
.SYNOPSIS
    Print the headline pilot metrics from the trajectory store.
#>

[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path $PSScriptRoot -Parent
$db = Join-Path $RepoRoot "trajectories\store.duckdb"
$jsonl = Join-Path $RepoRoot "trajectories\store.jsonl"
$latest = Join-Path $RepoRoot "evals\runs\latest.json"

Write-Host "== Latest run summary ==" -ForegroundColor Cyan
if (Test-Path $latest) {
    Get-Content $latest | Write-Host
} else {
    Write-Warning "No eval runs yet. Run: ./scripts/run-evals.ps1 -Capability doc-code-sync -Agent pilot-v0"
}

Write-Host ""
Write-Host "== Headline metrics ==" -ForegroundColor Cyan

if (Get-Command duckdb -ErrorAction SilentlyContinue -and (Test-Path $db)) {
    $sql = @'
SELECT capability, agent, COUNT(*) AS n_tasks,
       ROUND(AVG(CASE WHEN passed THEN 1.0 ELSE 0.0 END) * 100, 1) AS pass_rate_pct,
       ROUND(AVG(cost_usd), 4) AS mean_cost_usd,
       ROUND(AVG(latency_ms)) AS mean_latency_ms,
       ROUND(AVG(CASE WHEN override_applied THEN 1.0 ELSE 0.0 END) * 100, 1) AS override_pct
FROM trajectories
GROUP BY capability, agent
ORDER BY capability, agent;
'@
    duckdb $db -c $sql | Write-Host
} elseif (Test-Path $jsonl) {
    Write-Host "(duckdb CLI not installed — reading JSONL fallback)"
    $rows = Get-Content $jsonl | ForEach-Object { $_ | ConvertFrom-Json }
    $rows | Group-Object capability, agent | ForEach-Object {
        $g = $_.Group
        $passed = ($g | Where-Object { $_.passed } | Measure-Object).Count
        $total  = $g.Count
        $passRate = if ($total -gt 0) { [math]::Round(($passed / $total) * 100, 1) } else { 0 }
        $meanLatency = [math]::Round((($g | Measure-Object latency_ms -Average).Average))
        Write-Host "  $($_.Name) — $passed/$total ($passRate%)  mean_latency=${meanLatency}ms"
    }
} else {
    Write-Warning "No trajectory data yet. Run the evals first."
}

Write-Host ""
Write-Host "For more queries: see dashboard/metrics.sql" -ForegroundColor DarkGray
