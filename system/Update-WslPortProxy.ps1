<#
.SYNOPSIS
    Refreshes Windows portproxy rules to forward localhost ports into WSL2.

.DESCRIPTION
    Reads the WSL2 interface IP via wsl.exe, then removes and re-adds netsh
    portproxy entries for the specified ports. Also creates one-time inbound
    firewall rules. Designed to run at logon via Task Scheduler with highest
    privileges.

.PARAMETER Ports
    TCP ports to forward. Defaults to 3000 and 3002.

.PARAMETER Iface
    WSL2 network interface to read the IP from. Defaults to eth0.

.PARAMETER ListenAddress
    Local address to listen on. Defaults to 127.0.0.1.

.EXAMPLE
    .\Update-WslPortProxy.ps1 -Ports 8080,8443

.NOTES
    Task Scheduler: run with highest privileges, trigger at logon.
#>

param(
    [int[]]$Ports         = @(3000, 3002),
    [string]$Iface        = "eth0",
    [string]$ListenAddress = "127.0.0.1"
)

$ErrorActionPreference = "Stop"

# Get WSL eth0 IPv4
$ip = (wsl -e sh -lc "ip -4 addr show dev $Iface | grep -oP '(?<=inet\s)\d+(\.\d+){3}' | head -n1" 2>$null).Trim()

if ($ip -notmatch '^\d{1,3}(\.\d+){3}$') {
  throw "No valid WSL IP found on $Iface. Got: [$ip]"
}

# Remove + re-add only our ports
foreach ($p in $Ports) {
  & netsh interface portproxy delete v4tov4 listenaddress=$ListenAddress listenport=$p *> $null
}

foreach ($p in $Ports) {
  & netsh interface portproxy add v4tov4 `
    listenaddress=$ListenAddress listenport=$p `
    connectaddress=$ip connectport=$p | Out-Null
}

# One-time firewall rule for these ports (safe to re-run)
foreach ($p in $Ports) {
  $ruleName = "WSL PortProxy TCP $p"
  if (-not (Get-NetFirewallRule -DisplayName $ruleName -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -DisplayName $ruleName -Direction Inbound -Action Allow -Protocol TCP -LocalPort $p | Out-Null
  }
}

Write-Host "Updated WSL portproxy to $ip for ports: $($Ports -join ', ')"
