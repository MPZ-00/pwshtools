<#
.SYNOPSIS
    Embeds metadata from .nfo sidecar files into video files using ffmpeg.

.DESCRIPTION
    Scans a folder for .mp4, .mkv, and .avi files. For each video that has a
    matching .nfo sidecar, reads title/year/plot/genre/studio/certification/
    premiered/tags fields and embeds them via ffmpeg (-map_metadata).
    By default writes re-encoded files to an output/ subfolder; use
    -WriteToOriginal to modify files in place.

.PARAMETER TargetFolder
    Folder to scan. Defaults to the current directory.

.PARAMETER WriteToOriginal
    Embed metadata directly into the source files (overwrites in place).

.PARAMETER DeleteOutput
    Delete the output/ folder before processing (only without -WriteToOriginal).

.PARAMETER DeleteOutputOld
    Delete the output.old/ folder before rotating output/ to output.old/.

.EXAMPLE
    .\EmbedMetadata.ps1 -TargetFolder "D:\Movies\MyShow"

.EXAMPLE
    .\EmbedMetadata.ps1 -WriteToOriginal

.NOTES
    Requires ffmpeg in PATH.
#>
param(
    [string]$TargetFolder = ".",
    [switch]$WriteToOriginal,
    [switch]$DeleteOutput,
    [switch]$DeleteOutputOld
)

$outputFolder    = Join-Path $TargetFolder "output"
$outputOldFolder = Join-Path $TargetFolder "output.old"

if (-not $WriteToOriginal) {
    if ($DeleteOutputOld -and (Test-Path $outputOldFolder)) {
        Remove-Item -Path $outputOldFolder -Recurse -Force
        Write-Host "Deleted existing output.old folder."
    }

    if (Test-Path $outputFolder) {
        Rename-Item $outputFolder "output.old"
        Write-Host "Renamed existing output/ to output.old/."
    }

    if ($DeleteOutput -and (Test-Path $outputFolder)) {
        Remove-Item $outputFolder -Recurse -Force
        Write-Host "Deleted output/."
    }

    New-Item -ItemType Directory -Path $outputFolder | Out-Null
}

function New-MetadataFile {
    param(
        [string]$nfoFile,
        [string]$metadataFile
    )

    $nfoContent = Get-Content $nfoFile -Raw
    $metadata   = ";FFMETADATA1`n"

    if ($nfoContent -match "<title>(.*?)</title>") {
        $metadata += "title=$($matches[1])`n"
    }
    if ($nfoContent -match "<year>(.*?)</year>") {
        $metadata += "year=$($matches[1])`n"
    }
    if ($nfoContent -match "<plot>(.*?)</plot>") {
        $metadata += "description=$($matches[1])`n"
        $metadata += "summary=$($matches[1])`n"
    }
    if ($nfoContent -match "<genre>(.*?)</genre>") {
        $metadata += "genre=$($matches[1])`n"
    }
    if ($nfoContent -match "<studio>(.*?)</studio>") {
        $metadata += "studio=$($matches[1])`n"
    }
    if ($nfoContent -match "<certification>(.*?)</certification>") {
        $metadata += "mpaa=$($matches[1])`n"
    }
    if ($nfoContent -match "<premiered>(.*?)</premiered>") {
        $metadata += "date=$($matches[1])`n"
    }
    if ($nfoContent -match "<tags>(.*?)</tags>") {
        $metadata += "tags=$($matches[1])`n"
    }

    Set-Content $metadataFile $metadata
}

Get-ChildItem $TargetFolder -Recurse -File | Where-Object {
    $_.Extension -match "\.mp4|\.mkv|\.avi"
} | ForEach-Object {
    $videoFile = $_.FullName
    $nfoFile = [System.IO.Path]::ChangeExtension($videoFile, ".nfo")
    $metadataFile = [System.IO.Path]::Combine($TargetFolder, "temp_metadata.txt")
    $outputFile = if ($WriteToOriginal) { $videoFile } else { [System.IO.Path]::Combine($outputFolder, $_.Name) }
    $imageExtensions = @(".jpg", ".jpeg", ".png")

    if (Test-Path $nfoFile) {
        Write-Host "Processing: $videoFile"
        New-MetadataFile -nfoFile $nfoFile -metadataFile $metadataFile
        ffmpeg -i $videoFile -i $metadataFile -map_metadata 1 -codec copy $outputFile
        Remove-Item $metadataFile -Force
        if (-not $WriteToOriginal) {
            Copy-Item $nfoFile $outputFolder -Force
        }
    } else {
        Write-Host "No .nfo found for: $videoFile"
    }

    if (-not $WriteToOriginal) {
        foreach ($ext in $imageExtensions) {
            $imageFile = [System.IO.Path]::ChangeExtension($videoFile, $ext)
            if (Test-Path $imageFile) {
                Copy-Item -Path $imageFile -Destination $outputFolder -Force
            }
        }
    }
}

Write-Host "Processing complete. Check the 'output' folder or original files for results."
