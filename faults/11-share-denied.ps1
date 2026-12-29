@{
    Id = 'share-denied'; File = '11-share-denied.ps1'; Area = 'File access'; From = 'Grace, Projects'
    Subject = 'Access denied on the team folder, but I have permission'
    Body = 'My manager gave me full access to the team share yesterday. I still get "access is denied".'
    Cause = 'The share has a Deny entry for the user. Deny wins over every Allow.'
    Hints = 'Getting permission is not enough if something else says no.',
    'Check both places: the Sharing tab (share permissions) and the Security tab (NTFS permissions).',
    'On the server, run: Get-SmbShareAccess -Name <share>'
    FixText = 'On the file server, open the folder properties > Sharing > Advanced Sharing > Permissions.', 'Find the Deny entry for the user or one of their groups.', 'Ask the folder owner if it is still meant to be there.', 'Remove the Deny entry and leave the Allow entries alone.', 'Have the user reconnect to the share and open a file.'
    Careful = 'Get a yes from the folder owner, in writing, before you change access. Someone may have added the Deny on purpose.'
    Reply = 'There was an old block on your account for that folder. The folder owner approved removing it, and you can open the files now.'

    Prepare = {
        $path = Join-Path $env:ProgramData 'FixProof\Team'; $share = 'FP-Team'
        New-Item -ItemType Directory $path -Force | Out-Null
        Set-Content "$path\plan.txt" 'project plan'
        $me = [Security.Principal.WindowsIdentity]::GetCurrent().Name
        if (Get-SmbShare $share -ErrorAction SilentlyContinue) { Remove-SmbShare $share -Force }
        New-SmbShare $share -Path $path -FullAccess $me | Out-Null
        [pscustomobject]@{ Share = $share; Path = $path; Me = $me }
    }
    Break = { param($State) Block-SmbShareAccess $State.Share -AccountName $State.Me -Force | Out-Null }
    Symptom = {
        param($State)
        # Drop the old connection first, or Windows keeps using yesterday's permissions.
        Get-SmbSession -ErrorAction SilentlyContinue | Close-SmbSession -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 1
        $text = Invoke-FreshShell "try { Get-Content '\\localhost\$($State.Share)\plan.txt' -ErrorAction Stop } catch { `$_.Exception.Message }"
        @{ Ok = ($text -eq 'project plan'); Detail = "\\localhost\$($State.Share)\plan.txt: $(if ($text -eq 'project plan') { 'opens' } else { $text })" }
    }
    Diagnose = {
        foreach ($a in Get-SmbShare | Where-Object { -not $_.Special } | Get-SmbShareAccess) {
            if ("$($a.AccessControlType)" -eq 'Deny') { "share $($a.Name) has a Deny entry for $($a.AccountName)" }
        }
    }
    Fix = {
        Get-SmbShare | Where-Object { -not $_.Special } | Get-SmbShareAccess | Where-Object { "$($_.AccessControlType)" -eq 'Deny' } | ForEach-Object { Unblock-SmbShareAccess $_.Name -AccountName $_.AccountName -Force | Out-Null }
    }
    Restore = { param($State) Remove-SmbShare $State.Share -Force; Remove-Item $State.Path -Recurse -Force }
}
