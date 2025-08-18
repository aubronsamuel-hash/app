function Write-Log {
    param([string]$Message)
    $ts = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Write-Host "[$ts] $Message"
    if ($script:LogFile) { Add-Content -Path $script:LogFile -Value "[$ts] $Message" }
}

function Ensure-Dir {
    param([string]$Path)
    if (-not (Test-Path $Path)) { New-Item -ItemType Directory -Path $Path | Out-Null }
}

function Run {
    param([string]$Cmd)
    Write-Log "Running: $Cmd"
    $proc = Start-Process pwsh -ArgumentList "-NoProfile -Command $Cmd" -NoNewWindow -Wait -PassThru
    if ($proc.ExitCode -ne 0) { Write-Log "Command failed"; Exit 1 }
}

function Run-Timeout {
    param([string]$Cmd, [int]$Seconds = 60)
    Write-Log ("Timeout {0}: {1}" -f $Seconds, $Cmd)
    $job = Start-Job { param($c) Invoke-Expression $c } -ArgumentList $Cmd
    if (-not (Wait-Job $job -Timeout $Seconds)) { Write-Log "Timeout"; Stop-Job $job; Exit 1 }
    $result = Receive-Job $job
    if ($LASTEXITCODE -ne 0) { Write-Log "Command failed"; Exit 1 }
    $result
}

function Retry-Command {
    param([scriptblock]$Script, [int]$Retries = 3, [int]$Delay = 5)
    for ($i=0; $i -lt $Retries; $i++) {
        try {
            & $Script
            return
        } catch {
            Write-Log "Retry $($i+1) failed: $_"
            Start-Sleep -Seconds $Delay
        }
    }
    Write-Log "All retries failed"
    Exit 1
}

function New-Branch { param([string]$Name) Run "git checkout -B $Name" }
function Push-Branch { param([string]$Name) Run "git push -u origin $Name" }

function Open-PR {
    param([string]$Title,[string]$Body="")
    if (Get-Command gh -ErrorAction SilentlyContinue) {
        Run "gh pr create --title '$Title' --body '$Body' --label ready-to-merge"
    } else {
        Write-Log "gh CLI not installed; skipping PR creation"
    }
}

function Http-Check {
    param([string]$Url)
    Retry-Command -Script { Invoke-WebRequest -UseBasicParsing -Uri $Url | Out-Null } -Retries 10 -Delay 3
}

function Get-Json { param($Path) Get-Content $Path | ConvertFrom-Json }
function Set-Json { param($Path,$Object) $Object | ConvertTo-Json -Depth 5 | Set-Content $Path }

