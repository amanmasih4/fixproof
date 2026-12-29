@{
    Id = 'vpn-leftover'; File = '02-vpn-leftover.ps1'; Area = 'Network'; From = 'Marcus, Sales'
    Subject = 'Company site stopped opening after I removed the old VPN'
    Body = 'example.org says "server not found" on my laptop. It started after I uninstalled the old VPN app. Everything else works.'
    Cause = 'The VPN left a name resolution rule behind (NRPT). Windows still asks the old VPN DNS server about that domain, and that server is gone.'
    Hints = 'The hosts file is clean and nslookup against a public DNS server works. So who is Windows asking?',
    'Windows can send single domains to a special DNS server. VPN clients use this.',
    'Run: Get-DnsClientNrptRule'
    FixText = 'Run Get-DnsClientNrptRule and find the rule that points at the old VPN DNS server.', 'Confirm the VPN is really uninstalled.', 'Remove it: Remove-DnsClientNrptRule -Name "<name>" -Force', 'Run ipconfig /flushdns and test the site.'
    Careful = 'Rules that come from Group Policy will return. If the rule is back after gpupdate, pass it to the team that owns the policy.'
    Reply = 'The old VPN left a setting behind that sent your PC to a server that no longer exists. I removed it and the site opens again.'

    Prepare = { [pscustomobject]@{ Comment = 'FixProof old VPN' } }
    Break = { param($State) Add-DnsClientNrptRule -Namespace 'example.org', '.example.org' -NameServers '192.0.2.53' -Comment $State.Comment; Clear-DnsClientCache }
    Symptom = { param($State) Test-Site 'example.org' }
    Diagnose = {
        foreach ($rule in Get-DnsClientNrptRule) {
            $server = @($rule.NameServers)[0]
            if (-not $server) { continue }
            if (-not (Resolve-DnsName 'example.com' -Server "$server" -DnsOnly -QuickTimeout -ErrorAction SilentlyContinue)) {
                return "lookups for $(@($rule.Namespace)[0]) go to $server, which does not answer"
            }
        }
    }
    Fix = {
        Get-DnsClientNrptRule | Where-Object { @($_.Namespace) -contains 'example.org' } | ForEach-Object { Remove-DnsClientNrptRule -Name $_.Name -Force }
        Clear-DnsClientCache
    }
    Restore = {
        param($State)
        Get-DnsClientNrptRule | Where-Object { $_.Comment -eq $State.Comment } | ForEach-Object { Remove-DnsClientNrptRule -Name $_.Name -Force }
        Clear-DnsClientCache
    }
}
