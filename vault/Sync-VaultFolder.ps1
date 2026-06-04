<#
.SYNOPSIS
    Copies a source folder into a destination vault folder, then patches any
    .base file inFolder() filters to match the destination path.

.PARAMETER Source
    Folder to copy from. Defaults to AI-Brain/Projects.

.PARAMETER Destination
    Folder to copy into. Defaults to ObsidianVault/1 - Projects/Projects.

.PARAMETER VaultRoot
    Root of the destination vault, used to compute the relative inFolder() path.
    Defaults to the ObsidianVault folder.

.EXAMPLE
    .\Sync-VaultFolder.ps1

.EXAMPLE
    .\Sync-VaultFolder.ps1 -Source "C:\MyBrain\Notes" -Destination "C:\MyVault\Notes" -VaultRoot "C:\MyVault"
#>

param(
    [string]$Source      = "$env:USERPROFILE\Documents\AI-Brain\Projects",
    [string]$Destination = "$env:USERPROFILE\Documents\ObsidianVault\1 - Projects\Projects",
    [string]$VaultRoot   = "$env:USERPROFILE\Documents\ObsidianVault"
)

foreach ($path in @($Source, $Destination)) {
    if (-not (Test-Path $path)) { Write-Error "Not found: $path"; exit 1 }
}

Copy-Item "$Source\*" $Destination -Force

# Patch any .base file so inFolder() points to the destination relative to vault root
$sourceName  = Split-Path $Source -Leaf
$destRelative = $Destination.Substring($VaultRoot.Length).TrimStart('\').Replace('\', '/')
$baseFile    = Join-Path $Destination "_$sourceName.base"
if (Test-Path $baseFile) {
    $enc     = [System.Text.UTF8Encoding]::new($false)
    $content = [System.IO.File]::ReadAllText($baseFile, $enc)
    $content = $content -replace "file\.inFolder\(`"$sourceName`"\)", "file.inFolder(`"$destRelative`")"
    [System.IO.File]::WriteAllText($baseFile, $content, $enc)
}

$count = (Get-ChildItem $Source | Measure-Object).Count
Write-Host "[$(Get-Date -Format 'yyyy-MM-dd HH:mm')] Synced $count items: $Source -> $Destination"
