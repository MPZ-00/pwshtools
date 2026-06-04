<#
.SYNOPSIS
    Prints a simple directory tree.

.PARAMETER Path
    Root directory to display. Defaults to the current directory.

.PARAMETER MaxDepth
    How many levels deep to recurse. Defaults to 1.

.EXAMPLE
    .\Show-Tree.ps1 -Path C:\Projects -MaxDepth 2
#>

param (
    [string]$Path     = ".",
    [int]$MaxDepth    = 1
)

function Show-Level {
    param ([string]$Dir, [int]$Level)
    foreach ($item in Get-ChildItem $Dir) {
        Write-Host ("    " * $Level + "+ $($item.Name)")
        if ($item.PSIsContainer -and $Level -lt $MaxDepth) {
            Show-Level $item.FullName ($Level + 1)
        }
    }
}

Show-Level (Resolve-Path $Path) 0
