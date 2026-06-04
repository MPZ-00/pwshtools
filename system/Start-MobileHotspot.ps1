<#
.SYNOPSIS
    Starts the Windows Mobile Hotspot programmatically.

.DESCRIPTION
    Uses the Windows Runtime NetworkOperatorTetheringManager API to start
    the mobile hotspot without opening Settings. Configure SSID and password
    in Settings > Mobile Hotspot beforehand.

.EXAMPLE
    .\Start-MobileHotspot.ps1
#>

$connectionProfile = [Windows.Networking.Connectivity.NetworkInformation,
    Windows.Networking.Connectivity, ContentType=WindowsRuntime]::GetInternetConnectionProfile()
$tetheringManager  = [Windows.Networking.NetworkOperators.NetworkOperatorTetheringManager,
    Windows.Networking.NetworkOperators, ContentType=WindowsRuntime]::CreateFromConnectionProfile($connectionProfile)
$tetheringManager.StartTetheringAsync()
