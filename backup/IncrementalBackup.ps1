<#
.SYNOPSIS
    Incremental backup to an external drive identified by a label folder.

.DESCRIPTION
    Detects the backup drive by looking for a folder named DriveName at the root
    of each mounted filesystem drive, then mirrors each directory from the include
    list to <drive>\Backup\ using robocopy.

.PARAMETER IncludeListPath
    Text file with one source path per line. Required.

.PARAMETER ExcludeListPath
    Text file with patterns to exclude (passed to robocopy). Optional.

.PARAMETER DriveName
    Folder name at the drive root used to identify the backup drive. Defaults to "INTENSO".

.EXAMPLE
    .\IncrementalBackup.ps1 -IncludeListPath .\include.txt -ExcludeListPath .\exclude.txt

.EXAMPLE
    .\IncrementalBackup.ps1 -IncludeListPath .\include.txt -DriveName "MyBackup"
#>

param (
    [Parameter(Mandatory)] [string]$IncludeListPath,
    [string]$ExcludeListPath,
    [string]$DriveName = "INTENSO"
)

function Get-BackupDrive {
    $drives = Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Used -gt 0 }
    foreach ($drive in $drives) {
        if (Test-Path "$($drive.Root)$DriveName\") { return $drive.Root }
    }
    throw "'$DriveName' drive not found. Please connect it."
}

$BackupDrive = Get-BackupDrive
$BackupPath  = Join-Path $BackupDrive "Backup"
New-Item -ItemType Directory -Force $BackupPath | Out-Null

$Excludes = if ($ExcludeListPath -and (Test-Path $ExcludeListPath)) { Get-Content $ExcludeListPath } else { @() }
$Includes = Get-Content $IncludeListPath

foreach ($include in $Includes) {
    $src  = Resolve-Path $include
    $dest = Join-Path $BackupPath (Split-Path $src -Leaf)
    Write-Host "Backing up $src -> $dest" -ForegroundColor Green
    $roboArgs = @($src, $dest, '/MIR', '/TEE')
    foreach ($ex in $Excludes) { $roboArgs += "/XD"; $roboArgs += $ex }
    robocopy @roboArgs
}

Write-Host "Backup complete." -ForegroundColor Cyan
