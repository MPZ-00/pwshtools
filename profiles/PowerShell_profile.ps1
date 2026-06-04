# PowerShell 7 profile — oblivion-shard (kroli)

$OriginalPromptFunction = $function:prompt

function ShortenPrompt { function global:prompt { "PS ~\" + (Get-Item $pwd).Name + ">" } }
function RestorePrompt  { Set-Item -Path "function:\prompt" -Value $OriginalPromptFunction }

function mda { Set-Location C:\Users\kroli\Documents\Codeing\GitHub\my-discord-api\ }

Set-Alias -Name ngrok -Value "C:\Tools\ngrok.exe"

function mda-ngrok { ngrok http --domain=doberman-keen-mutually.ngrok-free.app 3000 }