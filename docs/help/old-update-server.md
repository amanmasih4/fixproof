# Windows Update always fails on my laptop

**Area:** Updates

## What the user sees

Check for updates gives an error every time. This laptop came from the office we closed last year.

## Cause

A leftover policy points Windows Update at a company update server (WSUS) that was shut down.

## How to find it

- Settings says some options are managed by your organization. By which organization?
- Find out where this PC looks for updates.
- Look at HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate for WUServer.

## Fix

1. Check that the PC is no longer managed by the old office.
2. In HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate, delete WUServer and WUStatusServer.
3. In the AU key below it, delete UseWUServer.
4. Restart the Windows Update service and check for updates.

## Before you close the ticket

If the PC is still managed, do not edit the registry. Fix the policy, or the values will come back.

## Reply to the user

> Your laptop was asking the old office for updates. I pointed it back to Microsoft, so updates can install again. You may see a restart request tonight.

Script: [`faults/08-old-update-server.ps1`](../../faults/08-old-update-server.ps1)
