<#
.SYNOPSIS
    Cleans up video filenames by removing scene/torrent noise tags and optionally stripping episode titles.

.DESCRIPTION
    Replaces dots with underscores in the basename, removes common noise tokens
    (SS, REPACK, Dubbed, Forced, WS, DD51), and normalises GERMAN to German.
    Only processes files whose extension matches a known video format.

.PARAMETER TargetPath
    Directory containing the files to rename. Defaults to the current directory.

.PARAMETER RemoveTitle
    When set, strips the episode title between the SxxExx marker and the language tag.
    Example: Show_S01E01_Some_Title_German -> Show_S01E01_German

.EXAMPLE
    .\CleanFilenames.ps1 -TargetPath "D:\Downloads\MyShow"

.EXAMPLE
    .\CleanFilenames.ps1 -RemoveTitle
#>

param(
    [string]$TargetPath  = (Get-Location).Path,
    [switch]$RemoveTitle
)

if (-not (Test-Path $TargetPath)) {
    Write-Error "Path not found: $TargetPath"
    exit 1
}

$videoExtensions = @('.mp4', '.mkv', '.avi', '.mov', '.wmv', '.flv', '.webm')

Get-ChildItem -Path $TargetPath -File | Where-Object {
    $videoExtensions -contains $_.Extension.ToLower()
} | ForEach-Object {
    $originalName = $_.Name
    $baseName     = [System.IO.Path]::GetFileNameWithoutExtension($originalName)
    $ext          = [System.IO.Path]::GetExtension($originalName)

    $baseName = $baseName -replace '\.', '_'
    $baseName = $baseName -replace '-\w+_SS|REPACK_|_Dubbed|_SS|_Forced|_REPACK|_WS|_DD51', ''
    $baseName = $baseName -replace 'GERMAN', 'German'

    if ($RemoveTitle) {
        $baseName = $baseName -replace '(_S\d+E\d+)_.*?(_German)', '$1$2'
    }

    $newName = $baseName + $ext
    if ($newName -ne $originalName) {
        Rename-Item -LiteralPath $_.FullName -NewName $newName
        Write-Host "Renamed: '$originalName' -> '$newName'"
    }
}
