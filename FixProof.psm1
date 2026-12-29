Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

$script:Home_ = Join-Path $env:ProgramData 'FixProof'
$script:StateFile = Join-Path $script:Home_ 'ticket.json'

# --- helpers used by the scenarios -------------------------------------------

function Test-Site {
    # Can this PC open a TCP connection to the site? Uses the normal Windows name lookup.
    param([string]$Name, [int]$Port = 443, [int]$TimeoutMs = 5000)
    Clear-DnsClientCache
    try {
        $ip = [Net.Dns]::GetHostAddresses($Name) | Where-Object { $_.AddressFamily -eq 'InterNetwork' } | Select-Object -First 1
    } catch { $ip = $null }
    if (-not $ip) { return @{ Ok = $false; Detail = "$Name does not resolve to an address" } }
    $client = New-Object Net.Sockets.TcpClient
    try {
        $wait = $client.BeginConnect($ip, $Port, $null, $null)
        $ok = $wait.AsyncWaitHandle.WaitOne($TimeoutMs) -and $client.Connected
    } catch { $ok = $false } finally { $client.Close() }
    if ($ok) { @{ Ok = $true; Detail = "$Name opened on port $Port ($ip)" } }
    else { @{ Ok = $false; Detail = "$Name resolves to $ip, but nothing answers on port $Port" } }
}

function Invoke-FreshShell {
    # Runs a command in a new Windows PowerShell process, the way a newly opened app would see the settings.
    param([string]$Command)
    $bytes = [Text.Encoding]::Unicode.GetBytes('$ProgressPreference="SilentlyContinue";' + $Command)
    $out = & "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -NonInteractive -EncodedCommand ([Convert]::ToBase64String($bytes)) 2>$null
    (@($out) -join ' ').Trim()
}

function Get-RegValue {
    param([string]$Path, [string]$Name)
    $item = Get-Item -LiteralPath $Path -ErrorAction SilentlyContinue
    if ($item) { $item.GetValue($Name, $null, 'DoNotExpandEnvironmentNames') }
}

function Restore-RegValue {
    param([string]$Path, [string]$Name, $Value, [string]$Type = 'String')
    if ($null -eq $Value) { Remove-ItemProperty -LiteralPath $Path -Name $Name -ErrorAction SilentlyContinue }
    else { Set-ItemProperty -LiteralPath $Path -Name $Name -Value $Value -Type $Type }
}

function Get-FreeDriveLetter {
    $used = [IO.DriveInfo]::GetDrives() | ForEach-Object { $_.Name[0] }
    foreach ($l in 'R', 'S', 'T', 'V', 'W', 'X', 'Y') { if ($used -notcontains [char]$l) { return $l } }
    throw 'No free drive letter.'
}

# --- scenarios ----------------------------------------------------------------

$script:Scenarios = @(Get-ChildItem (Join-Path $PSScriptRoot 'faults') -Filter '*.ps1' | Sort-Object Name | ForEach-Object { . $_.FullName })

function Get-Scenario([string]$Id) {
    $s = $script:Scenarios | Where-Object { $_.Id -eq $Id }
    if (-not $s) { throw "No scenario called '$Id'. Run Get-FixProofScenario to see the list." }
    $s
}

function Get-FixProofScenario {
    <# .SYNOPSIS Lists the scenarios. #>
    $script:Scenarios | ForEach-Object { [pscustomobject]@{ Id = $_.Id; Area = $_.Area; Ticket = $_.Subject } }
}

# --- safety -------------------------------------------------------------------

function Assert-TestMachine {
    $admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $admin) { throw 'FixProof changes system settings. Open PowerShell as administrator inside your test VM.' }
    $cs = Get-CimInstance Win32_ComputerSystem
    if ("$($cs.Manufacturer) $($cs.Model)" -notmatch 'Virtual|VMware|VirtualBox|QEMU|KVM|Xen|Parallels') {
        throw "This looks like a real PC ($($cs.Manufacturer) $($cs.Model)). FixProof breaks Windows on purpose, so it only runs in a virtual machine."
    }
}

# --- automatic proof ----------------------------------------------------------

function Invoke-FixProof {
    <#
    .SYNOPSIS
    Breaks, diagnoses, fixes and restores every scenario, and writes a report.
    .DESCRIPTION
    A scenario only counts as proven when all of these are true:
    it worked before, the fault really broke it, the right cause was found,
    no other diagnosis raised a false alarm, and it worked again after the fix.
    #>
    [CmdletBinding()]
    param([string[]]$Id, [string]$OutputPath = 'report')

    Assert-TestMachine
    New-Item -ItemType Directory -Path $script:Home_, $OutputPath -Force | Out-Null
    $run = if ($Id) { $Id | ForEach-Object { Get-Scenario $_ } } else { $script:Scenarios }

    # Anything the diagnoses already report on the untouched machine is not our doing.
    $already = @{}
    foreach ($d in $script:Scenarios) {
        $already[$d.Id] = @(& $d.Diagnose)
        $already[$d.Id] | ForEach-Object { Write-Host "note: already on this machine: $_" }
    }

    $results = foreach ($s in $run) {
        Write-Host ("{0,-20}" -f $s.Id) -NoNewline
        $clock = [Diagnostics.Stopwatch]::StartNew()
        $r = [ordered]@{
            id = $s.Id; area = $s.Area; from = $s.From; subject = $s.Subject; body = $s.Body; cause = $s.Cause
            fix = $s.FixText; reply = $s.Reply; before = ''; broken = ''; found = ''; after = ''
            matrix = @(); proven = $false; error = ''; seconds = 0
        }
        $state = $null
        try {
            $state = & $s.Prepare
            $before = & $s.Symptom $state; $r.before = $before.Detail
            & $s.Break $state | Out-Null
            $broken = & $s.Symptom $state; $r.broken = $broken.Detail
            $hits = @(foreach ($d in $script:Scenarios) {
                    $new = @(& $d.Diagnose | Where-Object { $already[$d.Id] -notcontains $_ })
                    if ($new.Count) {
                        if ($d.Id -eq $s.Id) { $r.found = $new -join '; ' }
                        $d.Id
                    }
                })
            $r.matrix = $hits
            & $s.Fix | Out-Null
            $after = & $s.Symptom $state; $r.after = $after.Detail
            $r.proven = $before.Ok -and -not $broken.Ok -and $hits.Count -eq 1 -and $hits[0] -eq $s.Id -and $after.Ok
        } catch { $r.error = "$($_.Exception.Message) (line $($_.InvocationInfo.ScriptLineNumber))" }
        finally {
            if ($state) { try { & $s.Restore $state | Out-Null } catch { $r.error += " Restore: $($_.Exception.Message)"; $r.proven = $false } }
        }
        $r.seconds = [math]::Round($clock.Elapsed.TotalSeconds, 1)
        Write-Host $(if ($r.proven) { "proven  $($r.seconds)s" } else { "FAILED  before='$($r.before)' broken='$($r.broken)' found='$($r.matrix -join ',')' after='$($r.after)' error='$($r.error)'" })
        [pscustomobject]$r
    }
    $results = @($results)

    $os = Get-CimInstance Win32_OperatingSystem
    $data = [ordered]@{
        generated = (Get-Date).ToUniversalTime().ToString('yyyy-MM-dd HH:mm') + ' UTC'
        os        = "$($os.Caption) (build $($os.BuildNumber))"
        run       = $(if ($env:GITHUB_RUN_ID) { "$env:GITHUB_SERVER_URL/$env:GITHUB_REPOSITORY/actions/runs/$env:GITHUB_RUN_ID" } else { '' })
        order     = @($script:Scenarios | ForEach-Object { $_.Id })
        results   = $results
    }
    $json = $data | ConvertTo-Json -Depth 6
    $utf8 = New-Object Text.UTF8Encoding $false
    $out = (Resolve-Path $OutputPath).Path
    [IO.File]::WriteAllText("$out\results.json", $json, $utf8)
    $html = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'report-template.html')).Replace('/*DATA*/null', $json.Replace('</', '<\/'))
    [IO.File]::WriteAllText("$out\index.html", $html, $utf8)
    $proven = @($results | Where-Object { $_.proven }).Count
    $badge = [ordered]@{ schemaVersion = 1; label = 'fixes proven'; message = "$proven/$($results.Count)"; color = $(if ($proven -eq $results.Count) { '1f8a5b' } else { 'c8352b' }) }
    [IO.File]::WriteAllText("$out\badge.json", ($badge | ConvertTo-Json), $utf8)
    Write-Host "`n$proven of $($results.Count) proven. Report: $out\index.html"
    if ($proven -ne $results.Count) { throw "$($results.Count - $proven) scenario(s) not proven." }
}

# --- practice mode ------------------------------------------------------------

function Get-OpenTicket {
    if (-not (Test-Path $script:StateFile)) { throw 'No open ticket. Run Start-Ticket first.' }
    Get-Content $script:StateFile -Raw | ConvertFrom-Json
}

function Start-Ticket {
    <# .SYNOPSIS Breaks something and shows only what the user would tell you. Leave out -Id for a surprise. #>
    [CmdletBinding()]
    param([string]$Id)
    Assert-TestMachine
    if (Test-Path $script:StateFile) { throw 'A ticket is already open. Finish it with Submit-Ticket or give up with Stop-Ticket.' }
    New-Item -ItemType Directory -Path $script:Home_ -Force | Out-Null
    $s = if ($Id) { Get-Scenario $Id } else { $script:Scenarios | Get-Random }
    $known = @(& $s.Diagnose)
    $state = & $s.Prepare
    try { & $s.Break $state | Out-Null } catch { & $s.Restore $state | Out-Null; throw }
    [pscustomobject]@{ Id = $s.Id; Opened = (Get-Date).ToString('o'); Hints = 0; Tries = 0; Known = $known; State = $state } | ConvertTo-Json -Depth 5 | Set-Content $script:StateFile
    Write-Host "`nNEW TICKET" -ForegroundColor Yellow
    Write-Host "From:    $($s.From)`nSubject: $($s.Subject)`n`n$($s.Body)`n"
    Write-Host 'Find it and fix it any way you like. Then: Submit-Ticket   Stuck: Get-TicketHint   Give up: Stop-Ticket' -ForegroundColor DarkGray
}

function Get-TicketHint {
    <# .SYNOPSIS Gives the next hint for the open ticket. #>
    $t = Get-OpenTicket
    $h = (Get-Scenario $t.Id).Hints
    Write-Host $h[[math]::Min($t.Hints, $h.Count - 1)]
    $t.Hints++
    $t | ConvertTo-Json -Depth 5 | Set-Content $script:StateFile
}

function Submit-Ticket {
    <# .SYNOPSIS Checks your fix. If it works, saves a ticket note for you to complete. #>
    [CmdletBinding()]
    param([string]$NotePath = "$([Environment]::GetFolderPath('Desktop'))\FixProof tickets")
    $t = Get-OpenTicket; $s = Get-Scenario $t.Id; $t.Tries++
    $check = & $s.Symptom $t.State
    if (-not $check.Ok) {
        $t | ConvertTo-Json -Depth 5 | Set-Content $script:StateFile
        Write-Host "Not fixed yet: $($check.Detail)" -ForegroundColor Red; return
    }
    $left = @(& $s.Diagnose | Where-Object { @($t.Known) -notcontains $_ })
    if ($left.Count) { Write-Host "It works, but the cause is still there: $($left -join '; ')" -ForegroundColor Yellow; return }
    $opened = [datetime]$t.Opened; $minutes = [math]::Max(1, [math]::Round(((Get-Date) - $opened).TotalMinutes))
    & $s.Restore $t.State | Out-Null
    Remove-Item $script:StateFile
    New-Item -ItemType Directory -Path $NotePath -Force | Out-Null
    $file = Join-Path $NotePath ("{0:yyyy-MM-dd} {1}.md" -f (Get-Date), $s.Id)
    @"
# $($s.Subject)

- **From:** $($s.From)
- **Opened:** $($opened.ToString('yyyy-MM-dd HH:mm'))
- **Time to fix:** $minutes min
- **Hints used:** $($t.Hints)
- **Checks before it passed:** $($t.Tries)

## What the user said
$($s.Body)

## What I checked, in order


## Cause


## Fix


## Proof it works
$($check.Detail)

## Reply to the user

"@ | Set-Content $file
    Write-Host "Fixed in $minutes min. The test machine is back to normal." -ForegroundColor Green
    Write-Host "Write up your notes: $file"
}

function Stop-Ticket {
    <# .SYNOPSIS Gives up, shows the answer and puts the machine back to normal. #>
    $t = Get-OpenTicket; $s = Get-Scenario $t.Id
    & $s.Restore $t.State | Out-Null
    Remove-Item $script:StateFile
    Write-Host "It was: $($s.Cause)`n"
    $s.FixText | ForEach-Object { Write-Host "  - $_" }
}

# --- help articles ------------------------------------------------------------

function Export-HelpArticle {
    <# .SYNOPSIS Writes one help article per scenario as Markdown. #>
    [CmdletBinding()]
    param([string]$Path = 'docs/help')
    New-Item -ItemType Directory -Path $Path -Force | Out-Null
    foreach ($s in $script:Scenarios) {
        $steps = @($s.FixText); $n = 0
        $text = @("# $($s.Subject)", '', "**Area:** $($s.Area)", '', '## What the user sees', '', $s.Body, '', '## Cause', '', $s.Cause, '', '## How to find it', '')
        $text += $s.Hints | ForEach-Object { "- $_" }
        $text += '', '## Fix', ''
        $text += $steps | ForEach-Object { $n++; "$n. $_" }
        $text += '', '## Before you close the ticket', '', $s.Careful, '', '## Reply to the user', '', "> $($s.Reply)", '', "Script: [``faults/$($s.File)``](../../faults/$($s.File))", ''
        $full = Join-Path (Resolve-Path $Path).Path "$($s.Id).md"
        [IO.File]::WriteAllText($full, ($text -join "`n"), (New-Object Text.UTF8Encoding $false))
    }
}

Export-ModuleMember -Function Get-FixProofScenario, Invoke-FixProof, Start-Ticket, Get-TicketHint, Submit-Ticket, Stop-Ticket, Export-HelpArticle
