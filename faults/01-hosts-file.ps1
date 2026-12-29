@{
    Id = 'hosts-file'; File = '01-hosts-file.ps1'; Area = 'Network'; From = 'Priya, Accounting'
    Subject = 'One website will not open, everything else is fine'
    Body = 'example.com just spins and times out. Other sites work, and it opens on my phone.'
    Cause = 'An old line in the Windows hosts file sends that one site to an address that no longer exists.'
    Hints = 'Other sites work, so the connection is fine. Compare the address this PC uses for the site with the address DNS gives.',
    'Run: ping example.com. Then: nslookup example.com. nslookup skips the hosts file; ping does not.',
    'Look in C:\Windows\System32\drivers\etc\hosts.'
    FixText = 'Open Notepad as administrator and open C:\Windows\System32\drivers\etc\hosts.', 'Delete the line for the site, and only that line.', 'Run ipconfig /flushdns.', 'Reload the site.'
    Careful = 'Ask why the line was there. Developers and some VPN tools add entries on purpose.'
    Reply = 'Your PC had an old saved address for that one site. I removed it and the site opens normally now. You do not need to do anything.'

    Prepare = {
        $file = "$env:SystemRoot\System32\drivers\etc\hosts"
        [pscustomobject]@{ File = $file; Original = [Convert]::ToBase64String([IO.File]::ReadAllBytes($file)) }
    }
    Break = { param($State) [IO.File]::AppendAllText($State.File, "`r`n192.0.2.10 example.com www.example.com`r`n") }
    Symptom = { param($State) Test-Site 'example.com' }
    Diagnose = {
        # Flag names whose hosts entry disagrees with what DNS says. An entry for this PC itself is fine.
        $mine = @(Get-NetIPAddress -AddressFamily IPv4 | ForEach-Object { $_.IPAddress })
        foreach ($line in Get-Content "$env:SystemRoot\System32\drivers\etc\hosts") {
            if ($line -notmatch '^\s*(\d+\.\d+\.\d+\.\d+)\s+([^\s#]+)') { continue }
            $ip = $Matches[1]; $name = $Matches[2]
            if ($name -notmatch '\.' -or $mine -contains $ip) { continue }
            $real = @(Resolve-DnsName $name -Type A -NoHostsFile -DnsOnly -QuickTimeout -ErrorAction SilentlyContinue | Where-Object { $_.Type -eq 'A' } | ForEach-Object { $_.IPAddress })
            if ($real.Count -and $real -notcontains $ip) { "hosts file sends $name to $ip, but DNS says $($real[0])" }
        }
    }
    Fix = {
        $file = "$env:SystemRoot\System32\drivers\etc\hosts"
        $keep = foreach ($line in [IO.File]::ReadAllLines($file)) { if ($line -notmatch '^\s*[\d.]+\s+example\.com\b') { $line } }
        [IO.File]::WriteAllLines($file, [string[]]@($keep))
        Clear-DnsClientCache
    }
    Restore = { param($State) [IO.File]::WriteAllBytes($State.File, [Convert]::FromBase64String($State.Original)); Clear-DnsClientCache }
}
