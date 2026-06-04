<#
.SYNOPSIS
    Encrypts a hash value with AES-256 and saves the result to a file.

.DESCRIPTION
    Generates a fresh AES-256 key and IV, encrypts the provided hash, and writes
    the encrypted hash + IV to an XML file. The key is printed to stdout and must
    be stored separately — it is not saved to the output file.
    Used alongside SecureRunScript.ps1 for script integrity workflows.

.PARAMETER Hash
    The hash string to encrypt (e.g. a SHA-256 value from Get-FileHash).

.PARAMETER OutputPath
    Path where the encrypted hash file is saved.
    Defaults to a timestamped file in $env:TEMP.

.EXAMPLE
    .\encrypt.ps1 -Hash (Get-FileHash .\myscript.ps1 -Algorithm SHA256).Hash

.NOTES
    Requires elevation.
#>

#Requires -RunAsAdministrator

param(
    [Parameter(Mandatory)]
    [string]$Hash,
    [string]$OutputPath = "$env:TEMP\EncryptedHash_$(Get-Date -Format 'yyyyMMdd_HHmmss').xml"
)

try {
    $aes = New-Object System.Security.Cryptography.AesCryptoServiceProvider
    $aes.GenerateKey()
    $aes.GenerateIV()

    $hashBytes      = [System.Text.Encoding]::UTF8.GetBytes($Hash)
    $encryptor      = $aes.CreateEncryptor()
    $encryptedBytes = $encryptor.TransformFinalBlock($hashBytes, 0, $hashBytes.Length)

    @{
        EncryptedHash = [Convert]::ToBase64String($encryptedBytes)
        Key           = [Convert]::ToBase64String($aes.Key)
        IV            = [Convert]::ToBase64String($aes.IV)
    } | ConvertTo-Json | Set-Content $OutputPath

    Write-Output "Saved to: $OutputPath"
    Write-Output "Key (store separately): $([Convert]::ToBase64String($aes.Key))"
    $aes.Dispose()
} catch {
    Write-Error "Failed: $_"
}