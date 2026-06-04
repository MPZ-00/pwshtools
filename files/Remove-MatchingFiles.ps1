param (
    [string]$FolderA,
    [string]$FolderB,
    [switch]$DryRun,
    [switch]$Help
)

function Show-Help {
    Write-Output @"
Usage: Remove-MatchingFiles.ps1 -FolderA <path> -FolderB <path> [--dry-run] [--help]

Description:
  Searches for all files in FolderA (recursive), then searches inside FolderB
  for matching filenames (recursive) and removes them.

Parameters:
  -FolderA    Path to source folder containing reference files.
  -FolderB    Path to target folder where matches are searched and removed.
  --dry-run   Shows which files would be removed, without deleting.
  --help      Displays this help message.

Examples:
  .\Remove-MatchingFiles.ps1 -FolderA "C:\A" -FolderB "C:\B"
  .\Remove-MatchingFiles.ps1 -FolderA "C:\A" -FolderB "C:\B" --dry-run
"@
}

if ($Help -or (-not $FolderA) -or (-not $FolderB)) {
    Show-Help
    exit 0
}

# Get all files from FolderA
$FilesA = Get-ChildItem -Path $FolderA -Recurse -File

foreach ($File in $FilesA) {
    # Search for matching files in FolderB
    $Matches = Get-ChildItem -Path $FolderB -Recurse -File -Filter $File.Name

    foreach ($Match in $Matches) {
        if ($DryRun) {
            Write-Output "[Dry-Run] Would remove: $($Match.FullName)"
        } else {
            Remove-Item -Path $Match.FullName -Force
            Write-Output "Removed: $($Match.FullName)"
        }
    }
}
