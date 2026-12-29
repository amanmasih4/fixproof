# Walks through one practice ticket the way a person would.
$ErrorActionPreference = 'Stop'
Import-Module "$PSScriptRoot\..\FixProof.psd1" -Force
$notes = Join-Path $env:TEMP 'fixproof-notes'
$state = "$env:ProgramData\FixProof\ticket.json"

Start-Ticket -Id dead-proxy
Get-TicketHint
Submit-Ticket -NotePath $notes
if (-not (Test-Path $state)) { throw 'The ticket closed before it was fixed.' }

$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
Set-ItemProperty $key ProxyEnable 0
Submit-Ticket -NotePath $notes
if (Test-Path $state) { throw 'The ticket stayed open after the fix.' }
$note = Get-Content (Get-ChildItem $notes -Filter *.md | Select-Object -First 1).FullName -Raw
if ($note -notmatch 'Hints used:\*\* 1') { throw 'The ticket note is wrong.' }

Start-Ticket
Stop-Ticket
if (Test-Path $state) { throw 'Stop-Ticket left the ticket open.' }
'Practice mode works.'
