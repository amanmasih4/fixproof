@{
    Id = 'documents-moved'; File = '12-documents-moved.ps1'; Area = 'Profile'; From = 'Omar, Warehouse'
    Subject = 'My Documents folder says the location is not available'
    Body = 'Documents gives an error and apps will not save there. The old network drive was removed last week.'
    Cause = 'The Documents folder still points to a drive that no longer exists.'
    Hints = 'The files may be fine. Find out where Windows thinks Documents is.',
    'Right-click Documents > Properties > Location.',
    'The same setting is in HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders, value Personal.'
    FixText = 'Find out where the files are now, and make sure there is a copy.', 'Right-click Documents > Properties > Location.', 'Click Restore Default, then OK.', 'Copy the files into the folder if they were moved.', 'Save a test file from the app that failed.'
    Careful = 'If OneDrive backs up Documents, fix it in OneDrive settings instead. If Group Policy redirects the folder, the policy has to change.'
    Reply = 'Your Documents folder was still pointing to the drive we removed. I pointed it back to your PC and saving works again.'

    Prepare = {
        $key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders'
        $state = [pscustomobject]@{ Key = $key; Original = (Get-RegValue $key 'Personal') }
        New-Item -ItemType Directory "$env:USERPROFILE\Documents" -Force | Out-Null
        $state
    }
    Break = { param($State) Set-ItemProperty $State.Key Personal "$(Get-FreeDriveLetter):\Users\Documents" -Type ExpandString }
    Symptom = {
        param($State)
        $text = Invoke-FreshShell '$p=[Environment]::GetFolderPath("MyDocuments"); if(-not $p){"no Documents folder found"}else{ try{ $f=Join-Path $p "fixproof.tmp"; [IO.File]::WriteAllText($f,"x"); Remove-Item $f; "saved a file" }catch{ $_.Exception.GetBaseException().Message } }'
        @{ Ok = ($text -eq 'saved a file'); Detail = "saving to Documents: $text" }
    }
    Diagnose = {
        $key = Get-Item 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders'
        foreach ($name in $key.GetValueNames()) {
            $path = "$($key.GetValue($name))"
            if ($path -match '^([A-Z]:)\\' -and -not (Test-Path "$($Matches[1])\")) { return "$(if ($name -eq 'Personal') { 'Documents' } else { $name }) points to $path, and drive $($path.Substring(0, 2)) does not exist" }
        }
    }
    Fix = { Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders' Personal '%USERPROFILE%\Documents' -Type ExpandString }
    Restore = { param($State) Restore-RegValue $State.Key 'Personal' $State.Original 'ExpandString' }
}
