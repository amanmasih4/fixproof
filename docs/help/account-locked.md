# My password is right but I cannot sign in

**Area:** Accounts

## What the user sees

I typed it wrong a few times this morning. Now even the correct password does not work.

## Cause

Too many wrong passwords locked the account.

## How to find it

- The password worked yesterday. Check the account, not the password.
- Look at the account in Local Users and Groups (lusrmgr.msc), or run: net user <name>
- Look for "Account is locked out".

## Fix

1. Confirm who you are talking to before you touch the account.
2. Open lusrmgr.msc > Users and open the account.
3. Clear Account is locked out and click OK.
4. Ask the user to sign in while you wait.

## Before you close the ticket

Do not reset the password if unlocking is enough. If it locks again within minutes, look for an old password saved on a phone, a mapped drive or a scheduled task.

## Reply to the user

> Your account locked itself after several wrong tries. I unlocked it, and your password is the same as before.

Script: [`faults/09-account-locked.ps1`](../../faults/09-account-locked.ps1)
