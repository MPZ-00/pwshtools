<#
.SYNOPSIS
    Converts all .png files in a directory to .ico using ffmpeg.

.PARAMETER Path
    Directory containing the .png files. Defaults to the current directory.

.PARAMETER Size
    Output icon size in pixels. Defaults to 48.

.EXAMPLE
    .\ConvertPngToIco.ps1 -Path "C:\MyIcons" -Size 64

.NOTES
    Requires ffmpeg in PATH.
#>

param(
    [string]$Path = ".",
    [int]$Size    = 48
)

$resolved = Resolve-Path $Path
$files    = Get-ChildItem $resolved -Filter "*.png"

if (-not $files) {
    Write-Host "No .png files found in $resolved."
    return
}

foreach ($file in $files) {
    $output = Join-Path $file.DirectoryName "$($file.BaseName).ico"
    Start-Process -NoNewWindow -Wait ffmpeg -ArgumentList "-i `"$($file.FullName)`" -vf scale=${Size}:${Size} -y `"$output`""
    Write-Host "Converted: $($file.Name) -> $($file.BaseName).ico"
}

Write-Host "Done. $($files.Count) file(s) converted."