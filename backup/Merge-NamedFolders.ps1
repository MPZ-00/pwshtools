<#
.SYNOPSIS
    Merges named data subfolders from multiple source directories, keeping the newest version of each file.

.PARAMETER SourceFolders
    Source directories to search for FolderName subfolders.

.PARAMETER TargetFolder
    Destination for the merged result. Defaults to ".\Merged<FolderName>".

.PARAMETER FolderName
    Name of the subfolder to look for in each source. Defaults to "Vessels".

.EXAMPLE
    .\Merge-NamedFolders.ps1 -SourceFolders @(".\Archive2023", ".\Archive2024")

.EXAMPLE
    .\Merge-NamedFolders.ps1 -SourceFolders @("D:\GameSaves") -FolderName "GameVault"
#>

param (
    [Parameter(Mandatory)] [string[]]$SourceFolders,
    [string]$FolderName  = "Vessels",
    [string]$TargetFolder
)

if (-not $TargetFolder) { $TargetFolder = ".\Merged$FolderName" }
New-Item -ItemType Directory -Force $TargetFolder | Out-Null

$seenFiles = @{}

foreach ($src in $SourceFolders) {
    $dataPath = Join-Path $src $FolderName
    if (-not (Test-Path $dataPath)) { Write-Warning "No '$FolderName' folder in $src"; continue }

    Get-ChildItem $dataPath -Recurse -File | ForEach-Object {
        $rel        = $_.FullName.Substring($dataPath.Length).TrimStart('\')
        $destFile   = Join-Path $TargetFolder $rel
        $existing   = $seenFiles[$rel]
        if (-not $existing -or $_.LastWriteTime -gt $existing.LastWriteTime) {
            New-Item -ItemType Directory -Force (Split-Path $destFile) | Out-Null
            Copy-Item $_.FullName $destFile -Force
            $seenFiles[$rel] = $_
        }
    }
}

Write-Host "Done. Merged files in: $TargetFolder"
