# Run as Administrator in PowerShell on Windows 11 to:
# 1. Open port 5055 on your local Private network
# 2. Register a Task Scheduler job so bridge.py starts automatically at login

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$PythonExe = Join-Path $ScriptDir ".venv\Scripts\pythonw.exe"
$BridgePy  = Join-Path $ScriptDir "bridge.py"

if (-not (Test-Path $PythonExe)) {
    Write-Error "Virtual environment not found. Run start_bridge.bat once first to create .venv and config.json."
    exit 1
}

# Allow inbound TCP 5055 on Private LAN
New-NetFirewallRule -DisplayName "P1S iPad Bridge (5055)" -Direction Inbound -Protocol TCP -LocalPort 5055 -Action Allow -Profile Private -ErrorAction SilentlyContinue

$Action = New-ScheduledTaskAction -Execute $PythonExe -Argument "`"$BridgePy`"" -WorkingDirectory $ScriptDir
$Trigger = New-ScheduledTaskTrigger -AtLogOn
$Settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -RestartCount 3 -RestartInterval (New-TimeSpan -Minutes 1)

Register-ScheduledTask -TaskName "P1S-iPad-Bridge" -Action $Action -Trigger $Trigger -Settings $Settings -Description "Bambu Lab P1S Cloud MQTT Bridge for iPad" -Force

Write-Host "Installed! P1S-iPad-Bridge will start automatically at login and listen on port 5055."
