param(
    [Parameter(Mandatory=$true)][string]$Stage,
    [switch]$DryRun,
    [switch]$DebugFlag
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot/lib.ps1"

$stages = Get-Content "$PSScriptRoot/../stages.yml" | ConvertFrom-Yaml
$stage = $stages | Where-Object { $_.id -eq $Stage }
if (-not $stage) { Write-Log "Stage not found"; Exit 1 }

Ensure-Dir "$PSScriptRoot/../logs"
$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$script:LogFile = "$PSScriptRoot/../logs/stage-$Stage-$timestamp.log"

foreach ($t in $stage.tasks) {
    $taskType = $t.type
    $retries = $t.retries
    Retry-Command -Retries $retries -Script {
        switch ($taskType) {
            "build_backend" { Run "pip install -e backend" }
            "test_backend" { Run "pytest -q backend" }
            "build_frontend" { Run "npm --prefix frontend ci"; Run "npm --prefix frontend run build" }
            "typecheck_frontend" { Run "npm --prefix frontend run typecheck" }
            "compose_up" { Run "docker compose up -d" }
            "smoke_api" { Run "$PSScriptRoot/smoke.ps1" }
            "git_push_pr" {
                if ($DryRun) { Write-Log "DryRun: skipping git" }
                else {
                    New-Branch "feature/$Stage"
                    Set-Content "$PSScriptRoot/../.stage-ok" $Stage
                    Run "git add .stage-ok"
                    Run "git commit -m 'stage $Stage ok'"
                    Push-Branch "feature/$Stage"
                    Open-PR -Title "Stage $Stage"
                }
            }
            default { Write-Log "Unknown task $taskType"; Exit 1 }
        }
    }
}

Write-Log "Stage $Stage completed"

