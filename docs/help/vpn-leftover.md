# Company site stopped opening after I removed the old VPN

**Area:** Network

## What the user sees

example.org says "server not found" on my laptop. It started after I uninstalled the old VPN app. Everything else works.

## Cause

The VPN left a name resolution rule behind (NRPT). Windows still asks the old VPN DNS server about that domain, and that server is gone.

## How to find it

- The hosts file is clean and nslookup against a public DNS server works. So who is Windows asking?
- Windows can send single domains to a special DNS server. VPN clients use this.
- Run: Get-DnsClientNrptRule

## Fix

1. Run Get-DnsClientNrptRule and find the rule that points at the old VPN DNS server.
2. Confirm the VPN is really uninstalled.
3. Remove it: Remove-DnsClientNrptRule -Name "<name>" -Force
4. Run ipconfig /flushdns and test the site.

## Before you close the ticket

Rules that come from Group Policy will return. If the rule is back after gpupdate, pass it to the team that owns the policy.

## Reply to the user

> The old VPN left a setting behind that sent your PC to a server that no longer exists. I removed it and the site opens again.

Script: [`faults/02-vpn-leftover.ps1`](../../faults/02-vpn-leftover.ps1)
