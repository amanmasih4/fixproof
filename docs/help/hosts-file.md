# One website will not open, everything else is fine

**Area:** Network

## What the user sees

example.com just spins and times out. Other sites work, and it opens on my phone.

## Cause

An old line in the Windows hosts file sends that one site to an address that no longer exists.

## How to find it

- Other sites work, so the connection is fine. Compare the address this PC uses for the site with the address DNS gives.
- Run: ping example.com. Then: nslookup example.com. nslookup skips the hosts file; ping does not.
- Look in C:\Windows\System32\drivers\etc\hosts.

## Fix

1. Open Notepad as administrator and open C:\Windows\System32\drivers\etc\hosts.
2. Delete the line for the site, and only that line.
3. Run ipconfig /flushdns.
4. Reload the site.

## Before you close the ticket

Ask why the line was there. Developers and some VPN tools add entries on purpose.

## Reply to the user

> Your PC had an old saved address for that one site. I removed it and the site opens normally now. You do not need to do anything.

Script: [`faults/01-hosts-file.ps1`](../../faults/01-hosts-file.ps1)
