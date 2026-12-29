@{
    Id = 'disk-full'; File = '06-disk-full.ps1'; Area = 'Storage'; From = 'Dana, Marketing'
    Subject = 'I cannot save anything to my data drive'
    Body = 'Saving fails with "not enough space". I only keep a few small files there, so it cannot be full.'
    Cause = 'A forgotten log file in a Temp folder filled the drive.'
    Hints = 'Check how full the drive is, then find out what is using the space.',
    'List the biggest files, including hidden ones: Get-ChildItem R:\ -Recurse -Force | Sort-Object Length -Descending | Select-Object -First 10',
    'Look for a Temp folder on that drive.'
    FixText = 'Open This PC and check the free space on the drive.', 'Find the largest files and what created them.', 'Delete only what is safe, such as old logs in Temp.', 'Check that the user files are still there, then save a test file.'
    Careful = 'Never delete a file you cannot identify. If the log fills up again, the program writing it is the real problem.'
    Reply = 'An old log file had filled your drive. I removed it and left your own files alone. You can save again.'

    Prepare = {
        $letter = Get-FreeDriveLetter
        $state = [pscustomobject]@{ Drive = "${letter}:"; Image = Join-Path $env:ProgramData 'FixProof\disk.vhd' }
        Remove-Item $state.Image -Force -ErrorAction SilentlyContinue
        $cmd = "create vdisk file=`"$($state.Image)`" maximum=128 type=expandable", "select vdisk file=`"$($state.Image)`"", 'attach vdisk', 'create partition primary', 'format fs=ntfs label=DATA quick', "assign letter=$letter"
        $cmd | diskpart | Out-Null
        if (-not (Test-Path "$($state.Drive)\")) { throw 'Could not create the practice drive.' }
        New-Item -ItemType Directory "$($state.Drive)\Temp", "$($state.Drive)\Campaigns" | Out-Null
        Set-Content "$($state.Drive)\Campaigns\budget.csv" 'item,cost'
        $state
    }
    Break = {
        param($State)
        $free = ([IO.DriveInfo]$State.Drive).AvailableFreeSpace
        fsutil file createnew "$($State.Drive)\Temp\installer-debug.log" ($free - 512KB) | Out-Null
    }
    Symptom = {
        param($State)
        if (-not (Test-Path "$($State.Drive)\Campaigns\budget.csv")) { return @{ Ok = $false; Detail = 'the user file budget.csv is gone' } }
        $test = "$($State.Drive)\Campaigns\save-test.tmp"
        try { [IO.File]::WriteAllBytes($test, (New-Object byte[] 5MB)); @{ Ok = $true; Detail = 'saved a 5 MB file, and budget.csv is still there' } }
        catch { @{ Ok = $false; Detail = 'saving a 5 MB file fails: ' + $_.Exception.GetBaseException().Message.Trim() } }
        finally { Remove-Item $test -Force -ErrorAction SilentlyContinue }
    }
    Diagnose = {
        foreach ($d in [IO.DriveInfo]::GetDrives() | Where-Object { $_.DriveType -eq 'Fixed' -and $_.IsReady -and $_.TotalSize -gt 0 }) {
            if ($d.AvailableFreeSpace / $d.TotalSize -lt 0.05 -and $d.AvailableFreeSpace -lt 1GB) {
                $big = Get-ChildItem $d.Name -Recurse -File -Force -ErrorAction SilentlyContinue | Sort-Object Length -Descending | Select-Object -First 1
                return "drive $($d.Name) is full; the largest file is $($big.FullName) ($([math]::Round($big.Length / 1MB)) MB)"
            }
        }
    }
    Fix = {
        foreach ($d in [IO.DriveInfo]::GetDrives() | Where-Object { $_.DriveType -eq 'Fixed' -and $_.IsReady -and $_.VolumeLabel -eq 'DATA' }) {
            Get-ChildItem "$($d.Name)Temp" -Filter *.log | Remove-Item -Force
        }
    }
    Restore = {
        param($State)
        "select vdisk file=`"$($State.Image)`"", 'detach vdisk' | diskpart | Out-Null
        Remove-Item $State.Image -Force
    }
}
