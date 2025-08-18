param()
. "$PSScriptRoot/lib.ps1"
$Url = "http://localhost:8001/healthz"
Retry-Command -Script { Invoke-WebRequest -UseBasicParsing -Uri $Url | Out-Null } -Retries 20 -Delay 3
Write-Log "Health check passed"
