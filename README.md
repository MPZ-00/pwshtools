# pwshtools

Personal PowerShell utility belt. Scripts live in `$env:PATH` and run from anywhere. No hardcoded paths; everything comes from context or params.

## Structure

```
backup/     Incremental and merge-based backup utilities
deploy/     Git-based deployment scripts (Hugo / GitHub Pages)
files/      File renaming, cleaning, and format conversion
media/      Folder scaffolding and video compression
profiles/   PowerShell profile (machine-specific, versioned here)
secure/     Script integrity verification via AES-256 hash encryption
system/     Windows system utilities (WSL, registry, hotspot, port tools)
vault/      Obsidian vault sync helpers
```

## Scripts

### backup

| Script | Description |
|--------|-------------|
| `Merge-NamedFolders.ps1` | Merge named data subfolders from multiple source dirs, keeping newest file per relative path. `-FolderName` param (default `Vessels`). |
| `IncrementalBackup.ps1` | Mirror directories to an external drive identified by a label folder (e.g. `INTENSO`). Uses robocopy, driven by include/exclude text files. |
| `Merge-FolderArchives.ps1` | Same merge logic as above, with `-DryRun`, progress bar, and a log file. |

### deploy

| Script | Description |
|--------|-------------|
| `DeployToPublicBranch.ps1` | Build a Hugo site and force-push `public/` to a GitHub Pages branch. Auto-detects remote URL, site URL (CNAME / hugo.toml), and theme submodule. Supports `-Path` and `-Branch`. |

### files

| Script | Description |
|--------|-------------|
| `CleanFilenames.ps1` | Remove scene/torrent noise from video filenames: dots to underscores, strip tags like REPACK/Dubbed/WS. `-RemoveTitle` strips episode titles too. |
| `ConvertPngToIco.ps1` | Batch-convert `.png` files to `.ico` via ffmpeg. `-Size` param (default 48px). Requires ffmpeg in PATH. |
| `EmbedMetadata.ps1` | Read `.nfo` sidecar files and embed the metadata into the matching video via ffmpeg. Outputs to `output/` by default; `-WriteToOriginal` to modify in place. |
| `Remove-MatchingFiles.ps1` | Delete files in FolderB whose names match any file in FolderA. `-DryRun` supported. |
| `RenameFiles.ps1` | Sequentially rename files across `Images/` and `Videos/` subfolders with a shared base name and zero-padded counter. `-ImageFolder` / `-VideoFolder` params. |

### media

| Script | Description |
|--------|-------------|
| `Compress-VideoHandbrake.ps1` | Batch re-encode `.mp4` files in a directory using HandBrakeCLI. `-Preset` param (default `Fast 1080p30`). |
| `CreateSeasonFolders.ps1` | Create `Season 01` ... `Season N` folders. `-Start`, `-End`, `-TargetPath` params. |

### secure

Hash a script, encrypt the hash, verify at runtime before executing. Useful for scripts running unattended via Task Scheduler where you want to catch accidental or malicious modification.

| Script | Description |
|--------|-------------|
| `encrypt.ps1` | AES-256 encrypt a hash string. Writes an XML file; prints the key to stdout. Store the key separately. |
| `GenerateScriptHash.ps1` | Hash a script file, encrypt the hash, output it ready for use with `SecureRunScript.ps1`. |
| `SecureRunScript.ps1` | Verify a script's hash against an encrypted reference; run it only on match. |
| `VerifyScriptIntegrity.ps1` | Same as `SecureRunScript.ps1` with file-based key input. |

### system

| Script | Description |
|--------|-------------|
| `Kill-ProcessOnPort.ps1` | Kill all processes listening on a given TCP port. |
| `Replace-RegistryPath.ps1` | Find and replace a path string across all HKCU and HKLM registry values. Creates `.reg` backups before each hive. `-OldPath` and `-NewPath` required. |
| `Show-Tree.ps1` | Print a directory tree. `-MaxDepth` param (default 1). |
| `Start-MobileHotspot.ps1` | Start the Windows Mobile Hotspot via the WinRT tethering API. |
| `SystemCustomization.ps1` | Bootstrap a Windows machine: disable UAC Secure Desktop, install Chocolatey, GNU CoreUtils, WSL, and a curated app list. Edit `Install-CommonTools` before running. |
| `Trace-File.ps1` | Tail a file in real time (`tail -f` equivalent). `-Tail` param (default 30 lines). |
| `Update-WslPortProxy.ps1` | Refresh Windows portproxy rules to forward localhost ports into WSL2. `-Ports` param. Built for Task Scheduler at logon. |

### vault

| Script | Description |
|--------|-------------|
| `Sync-VaultFolder.ps1` | Copy a source folder into a destination vault folder, then patch any `.base` file `inFolder()` filter to match the new path. Defaults to AI-Brain -> ObsidianVault. |
| `Watch-VaultFolder.ps1` | Watch a folder with `FileSystemWatcher` and call `Sync-VaultFolder.ps1` on changes. 500ms debounce. Built for Task Scheduler at logon. |

### profiles

Machine-specific profiles, versioned here for reference. Needs editing before use on another machine.

| File | Shell |
|------|-------|
| `WindowsPowerShell_profile.ps1` | PowerShell 5 (`$PROFILE` in `WindowsPowerShell\`) |
| `PowerShell_profile.ps1` | PowerShell 7 (`$PROFILE` in `PowerShell\`) |

## Usage

Put the scripts in a directory on `$env:PATH` (e.g. `C:\Tools\Scripts\`) and call them without a path prefix:

```powershell
DeployToPublicBranch.ps1
CreateSeasonFolders.ps1 -Start 1 -End 6
Kill-ProcessOnPort.ps1 -Port 3000
```

All scripts support `Get-Help`:

```powershell
Get-Help DeployToPublicBranch.ps1 -Full
```

## License

AGPL-3.0 — see [LICENSE](LICENSE).
