@{
    Id = 'old-update-server'; File = '08-old-update-server.ps1'; Area = 'Updates'; From = 'Nadia, Finance'
    Subject = 'Windows Update always fails on my laptop'
    Body = 'Check for updates gives an error every time. This laptop came from the office we closed last year.'
    Cause = 'A leftover policy points Windows Update at a company update server (WSUS) that was shut down.'
    Hints = 'Settings says some options are managed by your organization. By which organization?',
    'Find out where this PC looks for updates.',
    'Look at HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate for WUServer.'
    FixText = 'Check that the PC is no longer managed by the old office.', 'In HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate, delete WUServer and WUStatusServer.', 'In the AU key below it, delete UseWUServer.', 'Restart the Windows Update service and check for updates.'
    Careful = 'If the PC is still managed, do not edit the registry. Fix the policy, or the values will come back.'
    Reply = 'Your laptop was asking the old office for updates. I pointed it back to Microsoft, so updates can install again. You may see a restart request tonight.'

    Prepare = {
        $key = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate'
        $had = Test-Path $key; $hadAu = Test-Path "$key\AU"
        New-Item "$key\AU" -Force:(-not $hadAu) -ErrorAction SilentlyContinue | Out-Null
        [pscustomobject]@{
            Key = $key; HadKey = $had; HadAu = $hadAu; Server = (Get-RegValue $key 'WUServer')
            Status = (Get-RegValue $key 'WUStatusServer'); Use = (Get-RegValue "$key\AU" 'UseWUServer')
        }
    }
    Break = {
        param($State)
        Set-ItemProperty $State.Key WUServer 'http://wsus01.contoso.invalid:8530'
        Set-ItemProperty $State.Key WUStatusServer 'http://wsus01.contoso.invalid:8530'
        Set-ItemProperty "$($State.Key)\AU" UseWUServer 1 -Type DWord
    }
    Symptom = {
        param($State)
        # Work out which server Windows Update will use, then try to reach it.
        if ((Get-RegValue "$($State.Key)\AU" 'UseWUServer') -eq 1) { $u = [uri](Get-RegValue $State.Key 'WUServer'); $r = Test-Site $u.Host $u.Port }
        else { $r = Test-Site 'fe2cr.update.microsoft.com' }
        @{ Ok = $r.Ok; Detail = "update source: $($r.Detail)" }
    }
    Diagnose = {
        $key = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate'
        $server = Get-RegValue $key 'WUServer'
        if ($server -and (Get-RegValue "$key\AU" 'UseWUServer') -eq 1) {
            $u = [uri]$server
            if (-not (Test-Site $u.Host $u.Port 3000).Ok) { "policy sends Windows Update to $server, which cannot be reached" }
        }
    }
    Fix = {
        $key = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate'
        Remove-ItemProperty $key WUServer, WUStatusServer
        Remove-ItemProperty "$key\AU" UseWUServer
    }
    Restore = {
        param($State)
        Restore-RegValue $State.Key 'WUServer' $State.Server
        Restore-RegValue $State.Key 'WUStatusServer' $State.Status
        Restore-RegValue "$($State.Key)\AU" 'UseWUServer' $State.Use 'DWord'
        if (-not $State.HadKey) { Remove-Item $State.Key -Recurse } elseif (-not $State.HadAu) { Remove-Item "$($State.Key)\AU" -Recurse }
    }
}
