@{
    Id = 'account-locked'; File = '09-account-locked.ps1'; Area = 'Accounts'; From = 'Mei Lee, Reception'
    Subject = 'My password is right but I cannot sign in'
    Body = 'I typed it wrong a few times this morning. Now even the correct password does not work.'
    Cause = 'Too many wrong passwords locked the account.'
    Hints = 'The password worked yesterday. Check the account, not the password.',
    'Look at the account in Local Users and Groups (lusrmgr.msc), or run: net user <name>',
    'Look for "Account is locked out".'
    FixText = 'Confirm who you are talking to before you touch the account.', 'Open lusrmgr.msc > Users and open the account.', 'Clear Account is locked out and click OK.', 'Ask the user to sign in while you wait.'
    Careful = 'Do not reset the password if unlocking is enough. If it locks again within minutes, look for an old password saved on a phone, a mapped drive or a scheduled task.'
    Reply = 'Your account locked itself after several wrong tries. I unlocked it, and your password is the same as before.'

    Prepare = {
        $policy = Join-Path $env:TEMP 'fixproof-policy.inf'
        secedit /export /cfg $policy /areas SECURITYPOLICY | Out-Null
        $limit = if ((Get-Content $policy -Raw) -match 'LockoutBadCount\s*=\s*(\d+)') { [int]$Matches[1] } else { 0 }
        Remove-Item $policy
        $user = 'fp-mlee'; $plain = 'Fp!' + [guid]::NewGuid().ToString('N').Substring(0, 16)
        $secure = New-Object Security.SecureString; $plain.ToCharArray() | ForEach-Object { $secure.AppendChar($_) }
        if (Get-LocalUser $user -ErrorAction SilentlyContinue) { Remove-LocalUser $user }
        New-LocalUser $user -Password $secure -Description 'FixProof practice account' | Out-Null
        Add-LocalGroupMember -SID 'S-1-5-32-545' -Member $user -ErrorAction SilentlyContinue
        if ($limit -eq 0 -or $limit -gt 10) { net accounts /lockoutthreshold:5 | Out-Null }
        [pscustomobject]@{ User = $user; Secret = $plain; Limit = $limit }
    }
    Break = {
        param($State)
        Add-Type -AssemblyName System.DirectoryServices.AccountManagement
        $pc = New-Object DirectoryServices.AccountManagement.PrincipalContext 'Machine'
        foreach ($n in 1..12) { try { $null = $pc.ValidateCredentials($State.User, "wrong$n") } catch { break } } # it throws once the account is locked
        $pc.Dispose()
    }
    Symptom = {
        param($State)
        Add-Type -AssemblyName System.DirectoryServices.AccountManagement
        $pc = New-Object DirectoryServices.AccountManagement.PrincipalContext 'Machine'
        $why = 'refused'
        try { $ok = $pc.ValidateCredentials($State.User, $State.Secret) } catch { $ok = $false; $why = $_.Exception.GetBaseException().Message.Trim() } finally { $pc.Dispose() }
        @{ Ok = $ok; Detail = "signing in as $($State.User) with the correct password: $(if ($ok) { 'accepted' } else { $why })" }
    }
    Diagnose = {
        foreach ($u in Get-CimInstance Win32_UserAccount -Filter 'LocalAccount=True AND Lockout=True') { "local account $($u.Name) is locked out" }
    }
    Fix = {
        foreach ($u in Get-CimInstance Win32_UserAccount -Filter 'LocalAccount=True AND Lockout=True') {
            $a = [ADSI]"WinNT://$env:COMPUTERNAME/$($u.Name),user"
            $a.InvokeSet('IsAccountLocked', $false); $a.SetInfo()
        }
    }
    Restore = {
        param($State)
        Remove-LocalUser $State.User
        net accounts /lockoutthreshold:$($State.Limit) | Out-Null
    }
}
