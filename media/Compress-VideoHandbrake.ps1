<#
.SYNOPSIS
    Batch-compresses all .mp4 files in a folder using HandBrakeCLI.

.DESCRIPTION
    Re-encodes every .mp4 in the source directory in place using the
    "Fast 1080p30" preset. Files are overwritten.

.PARAMETER SourceDir
    Directory containing the .mp4 files to compress.

.PARAMETER HandBrakeCLI
    Path to HandBrakeCLI.exe. Defaults to the standard install location.

.PARAMETER Preset
    HandBrake preset name. Defaults to "Fast 1080p30".

.EXAMPLE
    .\Compress-VideoHandbrake.ps1 -SourceDir "D:\Videos\Raw"
#>

param (
    [Parameter(Mandatory)]
    [string]$SourceDir,
    [string]$HandBrakeCLI = "C:\Program Files\HandBrake\HandBrakeCLI.exe",
    [string]$Preset       = "Fast 1080p30"
)

$files = Get-ChildItem $SourceDir -Filter *.mp4
$total = $files.Count
$done  = 0

foreach ($file in $files) {
    & $HandBrakeCLI -i $file.FullName -o $file.FullName --preset $Preset
    if ($LASTEXITCODE -eq 0) { $done++ } else { Write-Host "Failed: $($file.Name)" }
}

Write-Host "$done/$total converted."
