@{
    Id = 'app-blocked'; File = '04-app-blocked.ps1'; Area = 'Security'; From = 'Tom, Shipping'
    Subject = 'The upload tool cannot connect, but my browser works'
    Body = 'Our upload tool (curl) fails every time. I can open the same site in my browser with no problem.'
    Cause = 'A Windows Firewall outbound rule blocks that one program.'
    Hints = 'One program fails and another reaches the same site. What treats programs differently?',
    'Open Windows Defender Firewall with Advanced Security and look at Outbound Rules. Blocked rules have a red icon.',
    'Sort Outbound Rules by Action.'
    FixText = 'Run wf.msc and open Outbound Rules.', 'Sort by Action and find the Block rule for the program.', 'Check who created it and why.', 'If it is not needed, right-click it and choose Disable Rule.', 'Test the program again.'
    Careful = 'Security may have blocked the program on purpose. Get approval before you disable the rule, and write down who approved it. Disable rather than delete, so it can be put back.'
    Reply = 'Windows Firewall was blocking just the upload tool. The rule is now turned off and uploads work again.'

    Prepare = {
        $off = @(Get-NetFirewallProfile | Where-Object { "$($_.Enabled)" -ne 'True' } | ForEach-Object { $_.Name })
        if ($off.Count) { Set-NetFirewallProfile -Name $off -Enabled True }
        [pscustomobject]@{ Rule = 'FixProof upload tool'; ProfilesOff = $off }
    }
    Break = { param($State) New-NetFirewallRule -DisplayName $State.Rule -Direction Outbound -Program "$env:SystemRoot\System32\curl.exe" -Action Block | Out-Null }
    Symptom = {
        param($State)
        $code = & "$env:SystemRoot\System32\curl.exe" -s -m 15 -o NUL -w '%{http_code}' https://example.com
        if ($code -eq '200') { @{ Ok = $true; Detail = 'curl https://example.com: HTTP 200' } }
        else { @{ Ok = $false; Detail = "curl https://example.com: failed (curl error $LASTEXITCODE)" } }
    }
    Diagnose = {
        foreach ($rule in Get-NetFirewallRule -Direction Outbound -Action Block -Enabled True -ErrorAction SilentlyContinue) {
            $app = ($rule | Get-NetFirewallApplicationFilter).Program
            if ($app -match '\.exe$') { return "outbound rule '$($rule.DisplayName)' blocks $(Split-Path $app -Leaf)" }
        }
    }
    Fix = {
        Get-NetFirewallRule -Direction Outbound -Action Block -Enabled True | Where-Object { ($_ | Get-NetFirewallApplicationFilter).Program -like '*\curl.exe' } | Disable-NetFirewallRule
    }
    Restore = {
        param($State)
        Get-NetFirewallRule -DisplayName $State.Rule -ErrorAction SilentlyContinue | Remove-NetFirewallRule
        $off = @($State.ProfilesOff | Where-Object { $_ })
        if ($off.Count) { Set-NetFirewallProfile -Name $off -Enabled False }
    }
}
