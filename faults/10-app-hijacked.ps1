@{
    Id = 'app-hijacked'; File = '10-app-hijacked.ps1'; Area = 'Apps'; From = 'Luis, Billing'
    Subject = 'Invoice app says "cannot find the file", but the file is there'
    Body = 'I click InvoiceApp and Windows says it cannot find it. I can see it right there. Reinstalling did not help.'
    Cause = 'A removed cleaner tool left a Debugger entry in the registry. Windows starts that missing tool instead of the app.'
    Hints = 'Copy the program, rename the copy, and run it. If the copy works, the program is fine and its name is the problem.',
    'Windows can swap one program for another by file name. Debuggers, cleaner tools and malware use this.',
    'Look for a Debugger value under HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\InvoiceApp.exe'
    FixText = 'Rename a copy of the program to confirm the cause.', 'Open regedit and go to HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options.', 'Open the key with the program name and note the Debugger value.', 'Delete only the Debugger value.', 'Start the program.'
    Careful = 'Malware uses this trick too. If you do not recognize the program in the Debugger value, tell security and scan the PC before you clean it up.'
    Reply = 'A cleaner tool that was removed earlier was still blocking InvoiceApp. I cleared the leftover setting and the app opens again.'

    Prepare = {
        $app = Join-Path $env:ProgramData 'FixProof\InvoiceApp\InvoiceApp.exe'
        New-Item -ItemType Directory (Split-Path $app) -Force | Out-Null
        Copy-Item "$env:SystemRoot\System32\hostname.exe" $app -Force
        [pscustomobject]@{ App = $app; Key = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\InvoiceApp.exe' }
    }
    Break = {
        param($State)
        New-Item $State.Key -Force | Out-Null
        Set-ItemProperty $State.Key Debugger 'C:\Program Files\QuickCleaner\guard.exe'
    }
    Symptom = {
        param($State)
        try {
            $p = Start-Process $State.App -PassThru -Wait -WindowStyle Hidden
            @{ Ok = ($null -ne $p); Detail = 'InvoiceApp.exe starts' }
        } catch { @{ Ok = $false; Detail = 'InvoiceApp.exe: ' + $_.Exception.GetBaseException().Message.Trim() } }
    }
    Diagnose = {
        foreach ($k in Get-ChildItem 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options') {
            $debugger = $k.GetValue('Debugger')
            if (-not $debugger) { continue }
            $exe = if ($debugger -match '^"([^"]+)"') { $Matches[1] } else { $debugger -replace '(?i)(\.exe).*$', '$1' }
            if ($exe -match '^[A-Z]:\\' -and -not (Test-Path -LiteralPath $exe)) { return "$($k.PSChildName) is redirected to $exe, which does not exist" }
        }
    }
    Fix = { Remove-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\InvoiceApp.exe' Debugger }
    Restore = { param($State) Remove-Item $State.Key -Recurse -ErrorAction SilentlyContinue; Remove-Item (Split-Path $State.App) -Recurse -Force }
}
