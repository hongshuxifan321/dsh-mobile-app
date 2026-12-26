# install-watchdog.ps1 - register the DSH-Remote-Watchdog scheduled task.
# The task runs dsh-remote-watchdog.ps1 (same folder) every N minutes (default 5):
# if start-dsh.ps1 is not running, the watchdog relaunches it hidden. start-dsh.ps1
# holds a single-instance Mutex, so extra launches are harmless.
# One-time setup: powershell -ExecutionPolicy Bypass -File install-watchdog.ps1
# Undo:           powershell -ExecutionPolicy Bypass -File stop-dsh.ps1
#                 (or: Unregister-ScheduledTask -TaskName DSH-Remote-Watchdog -Confirm:$false)
# The first run happens N minutes after registration, then every N minutes.
# No admin rights needed; the task runs only while the current user is logged on.
# ASCII-only file (PS 5.1 reads UTF-8-no-BOM as GBK).
param(
  [ValidateRange(1, 1440)]
  [int]$EveryMinutes = 5
)

$ErrorActionPreference = 'Stop'

# stop-dsh.ps1 deletes exactly this name - do not change one without the other.
$TaskName = 'DSH-Remote-Watchdog'
$script = Join-Path $PSScriptRoot 'dsh-remote-watchdog.ps1'

if (-not (Test-Path $script)) {
  Write-Host "[watchdog] NOT FOUND: $script" -ForegroundColor Red
  exit 1
}

# Quote the script path: it may contain spaces and non-ASCII characters.
$arguments = '-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "{0}"' -f $script
$action    = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument $arguments
# No -RepetitionDuration on purpose: on Windows 10+ omitting it means "repeat
# indefinitely". [TimeSpan]::MaxValue is rejected here (task XML error 0x80041318).
$trigger   = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes($EveryMinutes) `
               -RepetitionInterval (New-TimeSpan -Minutes $EveryMinutes)
$settings  = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
               -StartWhenAvailable -ExecutionTimeLimit (New-TimeSpan -Minutes 5)
$description = 'DSH Remote: relaunch start-dsh.ps1 when it is not running. Remove with stop-dsh.ps1.'

Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger `
  -Settings $settings -Description $description -Force | Out-Null

Write-Host "[watchdog] Registered scheduled task: $TaskName (every $EveryMinutes min, first run in $EveryMinutes min)" -ForegroundColor Green
Write-Host "[watchdog] Runs: $script" -ForegroundColor Cyan
Write-Host '[watchdog] Pair with install-autostart.ps1 (logon autostart). Remove both with stop-dsh.ps1.' -ForegroundColor DarkGray
