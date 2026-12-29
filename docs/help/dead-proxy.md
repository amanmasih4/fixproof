# No website opens, but Wi-Fi says connected

**Area:** Network

## What the user sees

Every page says it cannot connect. Wi-Fi shows full bars, and Teams on my phone works on the same Wi-Fi.

## Cause

Windows is set to use a proxy that is not running, so browsers send every request to nothing.

## How to find it

- Test the connection without a browser. Run: ping 1.1.1.1 and Test-NetConnection example.com -Port 443
- The network works and only browsers fail. Browsers follow a Windows setting that ping ignores.
- Settings > Network & internet > Proxy.

## Fix

1. Open Settings > Network & internet > Proxy.
2. Under Manual proxy setup, turn off Use a proxy server.
3. Close and reopen the browser.

## Before you close the ticket

If the company uses a proxy, correct the address instead of turning it off. A proxy the user does not recognize can mean malware: run a scan.

## Reply to the user

> Your PC was trying to go online through a program that is no longer there. I turned that setting off and your websites load again. Please close and reopen your browser.

Script: [`faults/03-dead-proxy.ps1`](../../faults/03-dead-proxy.ps1)
