<#
.SYNOPSIS
    Replaces all registry string values that contain OldPath with NewPath.

.DESCRIPTION
    Searches HKCU and HKLM recursively for string values containing OldPath,
    replaces them with NewPath, and creates a .reg backup before each hive.

.PARAMETER OldPath
    The path string to find in registry values.

.PARAMETER NewPath
    The replacement path string.

.PARAMETER BackupRoot
    Directory where registry backups are written. Defaults to a timestamped
    folder under $env:TEMP.

.EXAMPLE
    .\Replace-RegistryPath.ps1 -OldPath "C:\Python310" -NewPath "D:\Python310"

.NOTES
    Requires elevation (registry writes to HKLM need admin rights).
#>

param(
    [Parameter(Mandatory)] [string]$OldPath,
    [Parameter(Mandatory)] [string]$NewPath,
    [string]$BackupRoot = "$env:TEMP\RegistryBackup_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
)

function Backup-Registry {
    param ([string]$registryPath)
    $backupFile = Join-Path $BackupRoot "$registryPath.reg"
    New-Item -ItemType Directory -Force $BackupRoot | Out-Null
    Write-Host "Backing up $registryPath..."
    try {
        reg export $registryPath $backupFile /y
        Write-Host "Backup saved to $backupFile"
    } catch {
        Write-Error "Backup failed: $_"
        exit 1
    }
}

function Set-RegistryValue {
    param ([string]$keyPath)
    try { $key = Get-Item -Path $keyPath } catch { Write-Warning "Cannot open: $keyPath"; return }
    foreach ($valueName in $key.GetValueNames()) {
        $data = $key.GetValue($valueName)
        if ($data -is [string] -and $data.Contains($OldPath)) {
            Set-ItemProperty -Path $keyPath -Name $valueName -Value ($data -replace [regex]::Escape($OldPath), $NewPath)
            Write-Host "Updated: $keyPath\$valueName"
        }
    }
}

function Search-And-Replace-RegistryValues {
    param ([string]$registryPath)
    Backup-Registry $registryPath
    Write-Host "Scanning $registryPath for '$OldPath'..."
    Get-ChildItem $registryPath -Recurse | ForEach-Object { Set-RegistryValue $_.PSPath }
}

Search-And-Replace-RegistryValues "HKCU:\"
Search-And-Replace-RegistryValues "HKLM:\"
Write-Host "Done."
