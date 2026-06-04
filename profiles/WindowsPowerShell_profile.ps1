# PowerShell 5 profile — oblivion-shard (kroli)
# Machine-specific shortcuts and wrappers. Reusable utilities live in pwshtools/system/ and pwshtools/media/.

$OriginalPromptFunction = $function:prompt

function ShortenPrompt { function global:prompt { "PS ~\" + (Get-Item $pwd).Name + ">" } }
function RestorePrompt  { Set-Item -Path "function:\prompt" -Value $OriginalPromptFunction }

# --- Directory shortcuts ---

function acode  { Set-Location C:\Users\kroli\Documents\Codeing\autocode-workspace\MPZ-00\ }
function sdw    { Set-Location D:\GitHub\stable-diffusion-webui\ }
function gith   { Set-Location C:\Users\kroli\Documents\Codeing\GitHub\; Clear-Host }
function cod    { Set-Location C:\Users\kroli\Documents\Codeing\; Clear-Host }
function obsidian { Set-Location C:\Users\kroli\Documents\ObsidianVault; Clear-Host }
function voe    { Set-Location C:\Users\kroli\Documents\Codeing\GitHub\voe-dl\; Clear-Host; [Console]::Title = "voe-dl" }
function na     { Set-Location C:\Users\kroli\Documents\Codeing\GitHub\nautikin-adventures\ }
function plex   { Set-Location \\192.168.178.135\PlexMedia\; [Console]::Title = "Plex Media Server" }
function gov    { Set-Location "D:\OCN Games\Garden of Venus Dev\"; [Console]::Title = "Garden of Venus"; Clear-Host }

# --- Project shortcuts ---

function mda {
    Set-Location C:\Users\kroli\Documents\Codeing\GitHub\my-discord-api\
    [Console]::Title = "MDA"
}

function mda_na {
    Set-Location C:\Users\kroli\Documents\Codeing\GitHub\nautikin-adventures-bot\
    [Console]::Title = "MDA-NA"
}

function mda-dev  { mda; npm run dev }

function mda-ngrok {
    [Console]::Title = "MDA ngrok"
    ngrok http --domain=doberman-keen-mutually.ngrok-free.app 3000
}

function mda-code {
    param([string]$domain = "doberman-keen-mutually.ngrok-free.app", [int]$port = 3000)
    mda
    code .
    Start-Process powershell -ArgumentList "[Console]::Title='MDA ngrok'; ngrok http --domain=$domain $port"
    [Console]::Title = "MDA Dev"
    npm run dev
}

function mda_na-ngrok {
    param($port = 3002)
    # authtoken intentionally omitted — set NGROK_AUTHTOKEN in env or pass via ngrok config
    [Console]::Title = "MDA-NA ngrok"
    ngrok http --domain=musical-glowing-walleye.ngrok-free.app $port
}

function mda_na-code {
    param($port = 3002)
    mda_na; ShortenPrompt
    Start-Process powershell -ArgumentList "npm run dev" -NoNewWindow
    mda_na-ngrok $port
    code .
    RestorePrompt
}

function ngrok-tunnel {
    [Console]::Title = "ngrok-tunnel"
    ngrok http --domain doberman-keen-mutually.ngrok-free.app http://127.0.0.1:3002
}

# --- Tool wrappers ---

function stable-diffusion-webui { sdw; .\webui-user.bat }
function arduino  { & "C:\Program Files\Arduino IDE\Arduino IDE.exe" $args }
function pio      { & "C:\Users\kroli\.platformio\penv\Scripts\platformio.exe" $args }
function pbc      { & python "C:\Users\kroli\Documents\Codeing\GitHub\precision-bot-clicker\bot.py" -r 1 -e f10 -i 10 -d 15 --move-duration 8 --accel linear -nm los --no-show-radius }
function zellij-ps { $env:SHELL = "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe"; zellij $args }

# --- Log tailers ---

function Trace-File { param([Parameter(Mandatory)][string]$Path, [int]$Tail = 30); Get-Content $Path -Wait -Tail $Tail }
function Trace-Na   { Trace-File "C:\Users\$env:username\AppData\LocalLow\Revmatek\NautikinAdventures\NautikinAdventures.log" }

# --- Starship ---

Invoke-Expression (&starship init powershell)
