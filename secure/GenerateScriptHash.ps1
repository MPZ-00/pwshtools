#Requires -RunAsAdministrator

<#
.SYNOPSIS
  Generates encrypted hash for a provided script to enable integrity verification.

.DESCRIPTION
  Creates the encrypted hash file used by SecureRunScript.ps1 to verify script integrity.
  Run this once initially and whenever you legitimately update a script file.

.EXAMPLE
  .\GenerateScriptHash.ps1
#>

param(
    [Parameter(Mandatory)]
    [string]$scriptPath,
    [string]$outputPath,
    [switch]$outputForTask
)

$ErrorActionPreference = "Stop"

try {
    # Check if script exists
    if (-not (Test-Path $scriptPath)) {
        Write-Error "Script not found: $scriptPath"
        Exit 1
    }

    # Generate encryption key (256-bit for AES)
    $aesProvider = New-Object System.Security.Cryptography.AesCryptoServiceProvider
    $aesProvider.GenerateKey()
    $aesProvider.GenerateIV()

    $encryptionKey = $aesProvider.Key
    $IV = $aesProvider.IV

    # Compute the hash of the script
    $scriptHash = (Get-FileHash -Algorithm SHA256 -Path $scriptPath).Hash
    Write-Host "Script SHA256 Hash: $scriptHash" -ForegroundColor Cyan

    # Encrypt the hash
    $encryptor = $aesProvider.CreateEncryptor()
    $hashBytes = [System.Text.Encoding]::UTF8.GetBytes($scriptHash)
    $encryptedHashBytes = $encryptor.TransformFinalBlock($hashBytes, 0, $hashBytes.Length)

    # Convert to Base64
    $encryptedHashBase64 = [Convert]::ToBase64String($encryptedHashBytes)
    $IVBase64 = [Convert]::ToBase64String($IV)
    $keyBase64 = [Convert]::ToBase64String($encryptionKey)

    # Save encrypted hash and IV (not the key)
    $encryptionDetails = @{
        EncryptedHash = $encryptedHashBase64
        IV = $IVBase64
        ScriptPath = $scriptPath
        CreatedDate = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    }

    if ($outputForTask) {
        Write-Host ""
        Write-Host "=== Task Configuration (add to tasks.json args) ===" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "'-encryptedHash', '$encryptedHashBase64'," -ForegroundColor Green
        Write-Host "'-iv', '$IVBase64'," -ForegroundColor Green
        Write-Host "'-key', '$keyBase64'" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Full task args array:" -ForegroundColor Cyan
        Write-Host "["
        Write-Host "  '-NoProfile', '-ExecutionPolicy', 'Bypass',"
        Write-Host "  '-File', '`${workspaceFolder}\\secure\\SecureRunScript.ps1',"
        Write-Host "  '-scriptPath', '`${workspaceFolder}\\system\\Update-WslPortProxy.ps1',"
        Write-Host "  '-encryptedHash', '$encryptedHashBase64'," -ForegroundColor Green
        Write-Host "  '-iv', '$IVBase64'," -ForegroundColor Green
        Write-Host "  '-key', '$keyBase64'" -ForegroundColor Yellow
        Write-Host "]"
    } else {
        if (-not $outputPath) {
            Write-Error "Either -outputForTask or -outputPath must be specified"
            Exit 1
        }
        $encryptionDetails | ConvertTo-Json | Set-Content -Path $outputPath
        Write-Host "Encrypted hash saved to: $outputPath" -ForegroundColor Green
        Write-Host "Encryption Key (Base64):" -ForegroundColor Yellow
        Write-Host $keyBase64
    }

    $aesProvider.Dispose()
}
catch {
    Write-Error "Failed to generate encrypted hash: $_"
    Exit 1
}
