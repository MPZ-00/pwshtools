<#
.SYNOPSIS
    Verifies a script's SHA-256 hash against an encrypted reference, then runs it.

.DESCRIPTION
    Decrypts the stored hash using the provided AES key, compares it against
    the current SHA-256 of the target script, and executes the script only if
    they match. Use GenerateScriptHash.ps1 to produce the encrypted hash file.

.PARAMETER ScriptPath
    Path to the script to verify and run.

.PARAMETER EncryptedHashPath
    Path to the encrypted hash file produced by GenerateScriptHash.ps1.

.PARAMETER Key
    Base64-encoded AES encryption key (printed by GenerateScriptHash.ps1).

.EXAMPLE
    .\VerifyScriptIntegrity.ps1 -ScriptPath .\MyScript.ps1 -EncryptedHashPath .\hash.xml -Key "base64key..."

.NOTES
    Requires elevation.
#>

#Requires -RunAsAdministrator

param(
    [Parameter(Mandatory)] [string]$ScriptPath,
    [Parameter(Mandatory)] [string]$EncryptedHashPath,
    [Parameter(Mandatory)] [string]$Key
)

try {
    $details       = Get-Content $EncryptedHashPath | ConvertFrom-Json
    $aes           = New-Object System.Security.Cryptography.AesCryptoServiceProvider
    $aes.Key       = [Convert]::FromBase64String($Key)
    $aes.IV        = [Convert]::FromBase64String($details.IV)
    $decryptor     = $aes.CreateDecryptor()

    $encBytes      = [Convert]::FromBase64String($details.EncryptedHash)
    $expectedHash  = [System.Text.Encoding]::UTF8.GetString($decryptor.TransformFinalBlock($encBytes, 0, $encBytes.Length))
    $currentHash   = (Get-FileHash $ScriptPath -Algorithm SHA256).Hash

    if ($currentHash -eq $expectedHash) {
        Write-Host "Integrity verified. Running: $ScriptPath" -ForegroundColor Green
        & $ScriptPath
    } else {
        Write-Error "Hash mismatch — aborting. Expected: $expectedHash  Got: $currentHash"
        exit 1
    }
} catch {
    Write-Error "Failed: $_"
    exit 1
}