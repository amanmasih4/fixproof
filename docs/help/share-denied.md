# Access denied on the team folder, but I have permission

**Area:** File access

## What the user sees

My manager gave me full access to the team share yesterday. I still get "access is denied".

## Cause

The share has a Deny entry for the user. Deny wins over every Allow.

## How to find it

- Getting permission is not enough if something else says no.
- Check both places: the Sharing tab (share permissions) and the Security tab (NTFS permissions).
- On the server, run: Get-SmbShareAccess -Name <share>

## Fix

1. On the file server, open the folder properties > Sharing > Advanced Sharing > Permissions.
2. Find the Deny entry for the user or one of their groups.
3. Ask the folder owner if it is still meant to be there.
4. Remove the Deny entry and leave the Allow entries alone.
5. Have the user reconnect to the share and open a file.

## Before you close the ticket

Get a yes from the folder owner, in writing, before you change access. Someone may have added the Deny on purpose.

## Reply to the user

> There was an old block on your account for that folder. The folder owner approved removing it, and you can open the files now.

Script: [`faults/11-share-denied.ps1`](../../faults/11-share-denied.ps1)
