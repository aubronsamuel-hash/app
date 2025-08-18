param()
. "$PSScriptRoot/lib.ps1"
$stages = Get-Content "$PSScriptRoot/../stages.yml" | ConvertFrom-Yaml
$curr = ""
if (Test-Path "$PSScriptRoot/../.stage-current") { $curr = Get-Content "$PSScriptRoot/../.stage-current" }
$index = -1
for ($i=0; $i -lt $stages.Count; $i++) { if ($stages[$i].id -eq $curr) { $index = $i; break } }
$nextIndex = $index + 1
if ($nextIndex -ge $stages.Count) { Write-Log "No more stages"; exit 0 }
$next = $stages[$nextIndex]
Set-Content "$PSScriptRoot/../.stage-current" $next.id
New-Branch $next.branch
Run "git add .stage-current"
Run "git commit -m 'start $($next.id)'"
Push-Branch $next.branch
Open-PR -Title "Stage $($next.id)"
