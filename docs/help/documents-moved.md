# My Documents folder says the location is not available

**Area:** Profile

## What the user sees

Documents gives an error and apps will not save there. The old network drive was removed last week.

## Cause

The Documents folder still points to a drive that no longer exists.

## How to find it

- The files may be fine. Find out where Windows thinks Documents is.
- Right-click Documents > Properties > Location.
- The same setting is in HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders, value Personal.

## Fix

1. Find out where the files are now, and make sure there is a copy.
2. Right-click Documents > Properties > Location.
3. Click Restore Default, then OK.
4. Copy the files into the folder if they were moved.
5. Save a test file from the app that failed.

## Before you close the ticket

If OneDrive backs up Documents, fix it in OneDrive settings instead. If Group Policy redirects the folder, the policy has to change.

## Reply to the user

> Your Documents folder was still pointing to the drive we removed. I pointed it back to your PC and saving works again.

Script: [`faults/12-documents-moved.ps1`](../../faults/12-documents-moved.ps1)
