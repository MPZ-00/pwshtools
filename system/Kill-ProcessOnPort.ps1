<#
.SYNOPSIS
    Kills all processes listening on a given TCP port.

.PARAMETER Port
    The TCP port number to free up.

.EXAMPLE
    .\Kill-ProcessOnPort.ps1 -Port 3000
#>

param (
    [Parameter(Mandatory)]
    [int]$Port
)

$pids = netstat -ano | findstr ":$Port" | ForEach-Object {
    if ($_ -match "\s+(\d+)\s*$") { $matches[1] }
} | Select-Object -Unique

if (-not $pids) {
    Write-Output "No process found on port $Port."
    return
}

foreach ($pid in $pids) {
    try {
        Stop-Process -Id $pid -Force
        Write-Output "Killed PID $pid on port $Port."
    } catch {
        Write-Error "Failed to kill PID $pid`: $_"
    }
}
