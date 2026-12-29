@{
    Id = 'dead-proxy'; File = '03-dead-proxy.ps1'; Area = 'Network'; From = 'Elena, HR'
    Subject = 'No website opens, but Wi-Fi says connected'
    Body = 'Every page says it cannot connect. Wi-Fi shows full bars, and Teams on my phone works on the same Wi-Fi.'
    Cause = 'Windows is set to use a proxy that is not running, so browsers send every request to nothing.'
    Hints = 'Test the connection without a browser. Run: ping 1.1.1.1 and Test-NetConnection example.com -Port 443',
    'The network works and only browsers fail. Browsers follow a Windows setting that ping ignores.',
    'Settings > Network & internet > Proxy.'
    FixText = 'Open Settings > Network & internet > Proxy.', 'Under Manual proxy setup, turn off Use a proxy server.', 'Close and reopen the browser.'
    Careful = 'If the company uses a proxy, correct the address instead of turning it off. A proxy the user does not recognize can mean malware: run a scan.'
    Reply = 'Your PC was trying to go online through a program that is no longer there. I turned that setting off and your websites load again. Please close and reopen your browser.'

    Prepare = {
        $key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
        [pscustomobject]@{ Key = $key; Enable = (Get-RegValue $key 'ProxyEnable'); Server = (Get-RegValue $key 'ProxyServer') }
    }
    Break = {
        param($State)
        Set-ItemProperty $State.Key ProxyServer '127.0.0.1:8899'
        Set-ItemProperty $State.Key ProxyEnable 1 -Type DWord
    }
    Symptom = {
        param($State)
        $answer = Invoke-FreshShell '[Net.ServicePointManager]::SecurityProtocol="Tls12"; try { "HTTP " + (Invoke-WebRequest https://example.com -UseBasicParsing -TimeoutSec 15).StatusCode } catch { $_.Exception.Message }'
        @{ Ok = ($answer -eq 'HTTP 200'); Detail = "https://example.com: $answer" }
    }
    Diagnose = {
        $key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
        $server = Get-RegValue $key 'ProxyServer'
        if ((Get-RegValue $key 'ProxyEnable') -eq 1 -and $server -match '^([^:=;]+):(\d+)$') {
            if (-not (Test-Site $Matches[1] ([int]$Matches[2]) 2000).Ok) { "proxy is on and set to $server, but nothing is listening there" }
        }
    }
    Fix = {
        $key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
        Set-ItemProperty $key ProxyEnable 0 -Type DWord
        Remove-ItemProperty $key ProxyServer
    }
    Restore = {
        param($State)
        Restore-RegValue $State.Key 'ProxyEnable' $State.Enable 'DWord'
        Restore-RegValue $State.Key 'ProxyServer' $State.Server
    }
}
