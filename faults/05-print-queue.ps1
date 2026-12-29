@{
    Id = 'print-queue'; File = '05-print-queue.ps1'; Area = 'Printing'; From = 'Front desk'
    Subject = 'Nothing prints and all my printers disappeared'
    Body = 'I sent a big PDF, it got stuck, and now nothing prints. The printer list is empty too.'
    Cause = 'The Print Spooler service is stopped and disabled, and damaged jobs are still in its folder.'
    Hints = 'Every printer is gone, so it is not one printer. What do all printers on a PC depend on?',
    'Open services.msc and look at Print Spooler. Check the startup type too.',
    'Starting it may not be enough. Look in C:\Windows\System32\spool\PRINTERS for stuck jobs.'
    FixText = 'Open services.msc and stop Print Spooler if it is running.', 'Delete the files inside C:\Windows\System32\spool\PRINTERS. Keep the folder.', 'Set Print Spooler to Automatic and start it.', 'Print a test page.'
    Careful = 'Clearing the folder deletes every waiting job. Tell the user to print again. On a print server this affects everyone.'
    Reply = 'A stuck document had shut down printing on your PC. I cleared it and your printers are back. Please send your documents again, because the waiting ones were removed.'

    Prepare = {
        $svc = Get-CimInstance Win32_Service -Filter "Name='Spooler'"
        $state = [pscustomobject]@{ Mode = $svc.StartMode; Running = $svc.State -eq 'Running'; Folder = "$env:SystemRoot\System32\spool\PRINTERS" }
        Set-Service Spooler -StartupType Automatic
        Start-Service Spooler
        $state
    }
    Break = {
        param($State)
        Stop-Service Spooler -Force
        Set-Content "$($State.Folder)\FP00001.SPL" 'damaged job'
        Set-Content "$($State.Folder)\FP00001.SHD" 'damaged job'
        Set-Service Spooler -StartupType Disabled
    }
    Symptom = {
        param($State)
        try { $n = @(Get-Printer -ErrorAction Stop).Count; $err = '' } catch { $n = 0; $err = $_.Exception.Message.Trim() }
        $stuck = @(Get-ChildItem $State.Folder -Filter 'FP*').Count
        if ($err) { @{ Ok = $false; Detail = "printer list fails to load: $err" } }
        elseif ($stuck) { @{ Ok = $false; Detail = "$stuck stuck job files in the queue" } }
        else { @{ Ok = $true; Detail = "printer list loads ($n installed), queue is empty" } }
    }
    Diagnose = {
        $svc = Get-CimInstance Win32_Service -Filter "Name='Spooler'"
        if ($svc -and $svc.State -ne 'Running') {
            $stuck = @(Get-ChildItem "$env:SystemRoot\System32\spool\PRINTERS" -Include *.SPL, *.SHD -Recurse).Count
            if ($stuck) { "Print Spooler is $($svc.State.ToLower()) ($($svc.StartMode.ToLower())) with $stuck job files stuck in its folder" }
        }
    }
    Fix = {
        Stop-Service Spooler -Force
        Get-ChildItem "$env:SystemRoot\System32\spool\PRINTERS" -Include *.SPL, *.SHD -Recurse | Remove-Item -Force
        Set-Service Spooler -StartupType Automatic
        Start-Service Spooler
    }
    Restore = {
        param($State)
        Stop-Service Spooler -Force
        Remove-Item "$($State.Folder)\FP00001.*" -Force -ErrorAction SilentlyContinue
        Set-Service Spooler -StartupType $(if ($State.Mode -eq 'Auto') { 'Automatic' } else { $State.Mode })
        if ($State.Running) { Start-Service Spooler }
    }
}
