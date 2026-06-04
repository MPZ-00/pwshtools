<#
.SYNOPSIS
    Sequentially renames all files across Images/ and Videos/ subfolders with a shared base name and counter.

.DESCRIPTION
    Counts total files across both subfolders to determine leading-zero padding, then
    renames every file to "BaseName (N).ext" using a single shared counter.

.PARAMETER BaseName
    The base name for all renamed files.

.PARAMETER Path
    Root directory containing the subfolders. Defaults to the current directory.

.PARAMETER ImageFolder
    Name of the images subfolder. Defaults to "Images".

.PARAMETER VideoFolder
    Name of the videos subfolder. Defaults to "Videos".

.EXAMPLE
    .\RenameFiles.ps1 -BaseName "Holiday 2024"

.EXAMPLE
    .\RenameFiles.ps1 -BaseName "Shoot" -Path "D:\Projects\MyShoot" -ImageFolder "Photos"
#>

param(
    [Parameter(Mandatory)]
    [string]$BaseName,
    [string]$Path        = ".",
    [string]$ImageFolder = "Images",
    [string]$VideoFolder = "Videos"
)

$root       = Resolve-Path $Path
$imagesPath = Join-Path $root $ImageFolder
$videosPath = Join-Path $root $VideoFolder

foreach ($folder in @($imagesPath, $videosPath)) {
    if (-not (Test-Path $folder)) { Write-Error "Folder not found: $folder"; exit 1 }
}

$totalFiles   = (Get-ChildItem $imagesPath -File).Count + (Get-ChildItem $videosPath -File).Count
$leadingZeros = [Math]::Floor([Math]::Log10($totalFiles)) + 1
$counter      = [ref]1

function Rename-FilesInFolder {
    param([string]$FolderPath)
    foreach ($file in Get-ChildItem $FolderPath -File) {
        $newName = "$BaseName ({0:D$leadingZeros})$($file.Extension)" -f $counter.Value
        Rename-Item $file.FullName $newName
        $counter.Value++
    }
}

Rename-FilesInFolder $imagesPath
Rename-FilesInFolder $videosPath
Write-Host "Renamed $totalFiles files."
