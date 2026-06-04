<#
.SYNOPSIS
    Tails a file in real time (like `tail -f`).

.PARAMETER Path
    Path to the file to watch.

.PARAMETER Tail
    Number of existing lines to show before following. Defaults to 30.

.EXAMPLE
    .\Trace-File.ps1 -Path "C:\Logs\app.log"
#>

param (
    [Parameter(Mandatory)]
    [string]$Path,
    [int]$Tail = 30
)

Get-Content $Path -Wait -Tail $Tail
