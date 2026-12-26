# stop-dsh.ps1 - Stop DSH Remote (mobile remote), KEEP dsh web running.
# Stops: start-dsh.ps1 loop, cloudflared tunnel, watchdog scheduled task, logon autostart.
# Does NOT stop: dsh web (so local DSH stays usable). The plugin's auth proxy on port
#   8082 keeps running inside dsh web (password-protected; without the tunnel it is
#   only reachable from the LAN). To close it too, uninstall the plugin and restart dsh web:
#     dsh plugin --profile web remove dsh-plugin-mobile-remote
# Usage: powershell -ExecutionPolicy Bypass -File tools\stop-dsh.ps1
# Safe to run repeatedly; every step tolerates "already removed".
# ASCII-only file (PS 5.1 reads UTF-8-no-BOM as GBK).
$ErrorActionPreference = 'Continue'

Write-Host '[stop] Disabling watchdog and autostart first...' -ForegroundColor Cyan

# 1) Remove scheduled task (watchdog), so it cannot restart start-dsh.ps1 later.
schtasks /Delete /TN "DSH-Remote-Watchdog" /F 2>$null
if ($LASTEXITCODE -eq 0) {
  Write-Host '[stop] Removed scheduled task: DSH-Remote-Watchdog' -ForegroundColor Green
} else {
  Write-Host '[stop] No scheduled task DSH-Remote-Watchdog found (or already removed).' -ForegroundColor DarkGray
}

# 2) Remove logon autostart VBS.
$startup = [Environment]::GetFolderPath('Startup')
$vbs = Join-Path $startup 'dsh-remote-autostart.vbs'
if (Test-Path $vbs) {
  Remove-Item $vbs -Force
  Write-Host "[stop] Removed autostart VBS: $vbs" -ForegroundColor Green
} else {
  Write-Host '[stop] No autostart VBS found.' -ForegroundColor DarkGray
}

# 3) Stop all start-dsh.ps1 PowerShell instances (mobile remote launcher).
Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" -ErrorAction SilentlyContinue |
  Where-Object { $_.CommandLine -match 'start-dsh\.ps1' } |
  ForEach-Object {
    Write-Host ("[stop] Killing start-dsh.ps1 PID " + $_.ProcessId) -ForegroundColor Yellow
    Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue
  }

# 4) Stop cloudflared tunnel (only the one pointing to 8082).
Get-CimInstance Win32_Process -Filter "Name='cloudflared.exe'" -ErrorAction SilentlyContinue |
  Where-Object { $_.CommandLine -match 'tunnel' -and $_.CommandLine -match '8082' } |
  ForEach-Object {
    Write-Host ("[stop] Killing cloudflared PID " + $_.ProcessId) -ForegroundColor Yellow
    Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue
  }

# NOTE: dsh web is intentionally NOT stopped.
Write-Host ''
Write-Host '[stop] Done.' -ForegroundColor Green
Write-Host '[stop] Mobile remote (tunnel / watchdog / autostart) is stopped.' -ForegroundColor Cyan
Write-Host '[stop] dsh web is still running on this computer.' -ForegroundColor Green
Write-Host '[stop] The auth proxy on port 8082 stays up while dsh web runs. To close it:' -ForegroundColor DarkGray
Write-Host '[stop]   dsh plugin --profile web remove dsh-plugin-mobile-remote   (then restart dsh web)' -ForegroundColor DarkGray
Write-Host '[stop] To start the mobile remote again later, run start-dsh.ps1 (same folder as this script).' -ForegroundColor DarkGray
