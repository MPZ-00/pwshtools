param(
    [Parameter(Mandatory)]
    [string]$scriptPath,
    [string]$encryptedHash,
    [string]$iv,
    [string]$key,
    [string]$encryptedHashPath,
    [switch]$help
)

if ($help) {
    Write-Output "This script verifies and runs a PowerShell script securely after integrity check."
    Write-Output ""
    Write-Output "Usage (inline mode):"
    Write-Output "  SecureRunScript.ps1 -scriptPath <path> -encryptedHash <hash> -iv <iv> -key <key>"
    Write-Output ""
    Write-Output "Usage (file mode):"
    Write-Output "  SecureRunScript.ps1 -scriptPath <path> -encryptedHashPath <path> -key <key>"
    Write-Output ""
    Write-Output "  -scriptPath           : Path to the script to verify and run (required)"
    Write-Output "  -encryptedHash        : Base64 encrypted hash (inline mode)"
    Write-Output "  -iv                   : Base64 IV (inline mode)"
    Write-Output "  -key                  : Base64 encryption key (required)"
    Write-Output "  -encryptedHashPath    : Path to file with hash/IV (file mode)"
    Exit
}

try {
    $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")
    
    if (-not $isAdmin) {
        Write-Warning "This script requires administrative privileges. Please run it as an administrator."
        Exit 1
    }

    # Get encrypted hash and IV (from inline params or file)
    if ($encryptedHash -and $iv) {
        # Inline mode (from task)
        $encryptedHashBase64 = $encryptedHash
        $IVBase64 = $iv
    } elseif ($encryptedHashPath) {
        # File mode
        if (-not (Test-Path $encryptedHashPath)) {
            Write-Error "Encrypted hash file not found: $encryptedHashPath"
            Exit 1
        }
        $decryptionDetails = Get-Content -Path $encryptedHashPath | ConvertFrom-Json
        $encryptedHashBase64 = $decryptionDetails.EncryptedHash
        $IVBase64 = $decryptionDetails.IV
    } else {
        Write-Error "Either provide -encryptedHash and -iv, or -encryptedHashPath"
        Exit 1
    }

    # Decode the encryption key and IV from Base64
    if (-not $key) {
        Write-Error "Encryption key (-key) is required"
        Exit 1
    }
    $encryptionKey = [Convert]::FromBase64String($key)
    $IV = [Convert]::FromBase64String($IVBase64)
    
    # Decrypt the hash
    $aesProvider = New-Object System.Security.Cryptography.AesCryptoServiceProvider
    $aesProvider.Key = $encryptionKey
    $aesProvider.IV = $IV
    $decryptor = $aesProvider.CreateDecryptor()

    $encryptedHashBytes = [Convert]::FromBase64String($encryptedHashBase64)
    $expectedHashBytes = $decryptor.TransformFinalBlock($encryptedHashBytes, 0, $encryptedHashBytes.Length)
    $expectedHash = [System.Text.Encoding]::UTF8.GetString($expectedHashBytes)

    # Compute the current hash of the script
    if (-not (Test-Path $scriptPath)) {
        Write-Error "Target script not found: $scriptPath"
        Exit 1
    }

    $currentHash = (Get-FileHash -Algorithm SHA256 -Path $scriptPath).Hash

    if ($currentHash -eq $expectedHash) {
        Write-Host "Script integrity verified. Executing: $scriptPath" -ForegroundColor Green
        & $scriptPath
    }
    else {
        Write-Error "Script integrity check failed. Hash mismatch detected. Aborting execution."
        Write-Error "Expected: $expectedHash"
        Write-Error "Current:  $currentHash"
        Exit 1
    }
}
catch {
    Write-Error "An error occurred: $_"
    Exit 1
}
