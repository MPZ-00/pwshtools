<#
.SYNOPSIS
    Watches a folder for changes and triggers Sync-VaultFolder.ps1 on each change.

.DESCRIPTION
    Uses FileSystemWatcher to detect create/change/rename/delete events, debounces
    rapid bursts (500 ms), then calls Sync-VaultFolder.ps1. Designed to run
    as a Task Scheduler job at logon. Logs to a file next to this script.

.PARAMETER WatchPath
    Folder to watch. Defaults to AI-Brain/Projects.

.EXAMPLE
    .\Watch-VaultFolder.ps1

.NOTES
    Task Scheduler: run at logon, no user interaction required.
#>

param(
    [string]$WatchPath = "$env:USERPROFILE\Documents\AI-Brain\Projects"
)

$syncScript = Join-Path $PSScriptRoot "Sync-VaultFolder.ps1"
$logFile    = Join-Path $PSScriptRoot "Sync-VaultFolder.log"

function Write-Log ($msg) {
    "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] $msg" | Tee-Object -FilePath $logFile -Append | Write-Host
}

if (-not (Test-Path $WatchPath)) {
    Write-Log "ERROR: Watch path not found: $WatchPath"
    exit 1
}

$watcher                     = [System.IO.FileSystemWatcher]::new($WatchPath)
$watcher.IncludeSubdirectories = $false
$watcher.EnableRaisingEvents = $true
$watcher.NotifyFilter        = [System.IO.NotifyFilters]'FileName, LastWrite'

# Debounce timer — avoids running the sync on every keystroke during a save
$timer          = [System.Timers.Timer]::new(500)
$timer.AutoReset = $false

$timerAction = { $timer.Stop(); & $syncScript; Write-Log "Sync triggered by file change" }

Register-ObjectEvent $watcher 'Created' -Action { $timer.Stop(); $timer.Start() } | Out-Null
Register-ObjectEvent $watcher 'Changed' -Action { $timer.Stop(); $timer.Start() } | Out-Null
Register-ObjectEvent $watcher 'Renamed' -Action { $timer.Stop(); $timer.Start() } | Out-Null
Register-ObjectEvent $watcher 'Deleted' -Action { $timer.Stop(); $timer.Start() } | Out-Null
Register-ObjectEvent $timer   'Elapsed' -Action $timerAction | Out-Null

Write-Log "Watcher started on $WatchPath"

# Keep the script alive
while ($true) { Start-Sleep -Seconds 30 }
