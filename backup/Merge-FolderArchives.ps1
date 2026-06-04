<#
.SYNOPSIS
    Merges the newest versions of files from named subfolders across multiple archive directories.

.DESCRIPTION
    Searches recursively within each source archive for subfolders matching FolderName,
    deduplicates by relative path keeping the newest LastWriteTime, and copies (or
    simulates with -DryRun) the winners into TargetFolder. Progress and results are logged.

.PARAMETER SourceArchives
    One or more archive directories to search.

.PARAMETER FolderName
    Name of the data subfolder to look for. Defaults to "Vessels".

.PARAMETER TargetFolder
    Destination for merged files. Defaults to ".\Merged<FolderName>".

.PARAMETER DryRun
    Simulate without copying files.

.PARAMETER LogPath
    Log file path. Defaults to ".\Merge<FolderName>.log".

.EXAMPLE
    .\Merge-FolderArchives.ps1 -SourceArchives @('.\Archive 2022', '.\Archive 2023') -DryRun

.EXAMPLE
    .\Merge-FolderArchives.ps1 -SourceArchives @('D:\GameSaves') -FolderName "GameVault"
#>

param (
    [Parameter(Mandatory)]
    [string[]]$SourceArchives,

    [string]$FolderName   = "Vessels",
    [string]$TargetFolder,
    [switch]$DryRun,
    [string]$LogPath
)

if (-not $TargetFolder) { $TargetFolder = ".\Merged$FolderName" }
if (-not $LogPath)      { $LogPath      = ".\Merge$FolderName.log" }

function Get-NewestFilesFromDataFolder {
    param (
        [string]$ArchivePath,
        [ref]$ExpectedFileCount
    )

    $dataFiles = @{}
    $folders   = Get-ChildItem -LiteralPath $ArchivePath -Recurse -Directory -Filter $FolderName -ErrorAction SilentlyContinue

    foreach ($dir in $folders) {
        $files = Get-ChildItem -LiteralPath $dir.FullName -Recurse -File
        foreach ($file in $files) {
            $relativePath = $file.FullName.Substring($file.FullName.ToLower().IndexOf($FolderName.ToLower()) + $FolderName.Length + 1)
            $key = $relativePath.ToLower()

            if ($dataFiles.ContainsKey($key)) {
                if ($file.LastWriteTime -gt $dataFiles[$key].LastWriteTime) {
                    $dataFiles[$key] = $file
                }
            } else {
                $dataFiles[$key] = $file
            }
        }
    }

    $ExpectedFileCount.Value = $dataFiles.Count
    return $dataFiles
}

function Copy-DataFiles {
    param (
        [hashtable]$Files,
        [string]$TargetRoot,
        [switch]$DryRun,
        [string]$LogPath,
        [string]$Archive
    )

    $count = 0
    $basePath = (Get-Location).ProviderPath.TrimEnd('\')

    $activity = "Copying files from [$Archive]..."

    foreach ($entry in $Files.GetEnumerator()) {
        $count++
        Write-Progress -Activity $activity -Status "$count / $($Files.Count)" -PercentComplete (($count / $Files.Count) * 100)

        $source = $entry.Value.FullName
        $relative = $entry.Key
        $destination = Join-Path -Path $TargetRoot -ChildPath $relative
        $destDir = Split-Path -Path $destination -Parent

        if (-not $DryRun) {
            if (-not (Test-Path -LiteralPath $destDir)) {
                New-Item -ItemType Directory -Path $destDir -Force | Out-Null
            }
            Copy-Item -LiteralPath $source -Destination $destination -Force
        }

        $shortSource = $source.Replace($basePath, '~')
        $logPrefix = if ($DryRun) { '[DryRun] ' } else { '' }
        "[$(Get-Date -Format "MM/dd/yyyy HH:mm:ss")] $logPrefix Copied: '$relative' from $shortSource" | Out-File -FilePath $LogPath -Append -Encoding UTF8
    }
    Write-Progress -Activity "Copying files..." -Completed
    Write-Host "Total $count files processed."
    return $count
}

# Ensure target exists (unless DryRun)
if (-not $DryRun -and -not (Test-Path -LiteralPath $TargetFolder)) {
    New-Item -ItemType Directory -Path $TargetFolder | Out-Null
}

# Ensure log directory exists
$logDir = Split-Path -Path $LogPath -Parent
if (-not (Test-Path -LiteralPath $logDir)) {
    New-Item -ItemType Directory -Path $logDir -Force | Out-Null
}

"[$(Get-Date)] Merge started" | Out-File -FilePath $LogPath -Encoding UTF8

foreach ($archive in $SourceArchives) {
    $normalizedPath = Resolve-Path -LiteralPath $archive -ErrorAction SilentlyContinue
    $basePath = (Get-Location).ProviderPath.TrimEnd('\')
    $archiveShort = $archive.Replace($basePath, '~').TrimEnd('\','/')

    if (-not $normalizedPath) {
        Write-Warning "Archive not found: $archiveShort"
        continue
    }
    $archive = $normalizedPath.ProviderPath.TrimEnd('\','/')
    Write-Host "Processing archive: $archiveShort"

    $expectedCount = 0
    $filesToCopy = Get-NewestFilesFromDataFolder -ArchivePath $archive -ExpectedFileCount ([ref]$expectedCount)
    $actualCount = Copy-DataFiles -Files $filesToCopy -TargetRoot $TargetFolder -DryRun:$DryRun -LogPath $LogPath -Archive $archiveShort

    if ($actualCount -lt $expectedCount) {
        Write-Warning "File count mismatch in $archive. Expected ~$expectedCount, but processed $actualCount."
    }
}

Write-Host "Merge complete. Log written to: $LogPath"
if ($DryRun) {
    Write-Host "Dry run mode: No files were copied."
}
